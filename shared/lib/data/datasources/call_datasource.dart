import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../domain/entities/call_request_entity.dart';
import '../../domain/entities/room_meta_entity.dart';
import '../models/call_request_model.dart';
import '../models/room_meta_model.dart';
import '../../utils/app_logger.dart';

class CallDatasource {
  final FirebaseFirestore db;
  final String tokenServerUrl;
  final String rtcSdk;
  final _uuid = const Uuid();

  const CallDatasource({required this.db, required this.tokenServerUrl, this.rtcSdk = 'jitsi'});

  static const _reqCol  = 'call_requests';
  static const _metaCol = 'room_meta';

  Future<CallRequestEntity> createRequest({
    required String memberId,
    required String trainerId,
    required DateTime scheduledFor,
    required String note,
  }) async {
    final conflict = await _hasConflict(trainerId, scheduledFor);
    if (conflict) throw Exception('Slot already booked. Pick another time.');
    final id = _uuid.v4();
    final model = CallRequestModel(
      id: id, memberId: memberId, trainerId: trainerId,
      requestedAt: DateTime.now(), scheduledFor: scheduledFor, note: note,
    );
    await db.collection(_reqCol).doc(id).set(model.toFirestore());
    logger.schedule('Request created: $id for ${scheduledFor.toIso8601String()}');
    return model;
  }

  Future<bool> _hasConflict(String trainerId, DateTime scheduledFor) async {
    final start = scheduledFor.subtract(const Duration(minutes: 29));
    final end   = scheduledFor.add(const Duration(minutes: 29));
    final snap = await db.collection(_reqCol)
        .where('trainerId', isEqualTo: trainerId)
        .where('status', isEqualTo: 'approved')
        .get();
    return snap.docs.any((d) {
      final sf = (d.data()['scheduledFor'] as Timestamp).toDate();
      return sf.isAfter(start) && sf.isBefore(end);
    });
  }

  Stream<List<CallRequestEntity>> pendingRequestsStream(String trainerId) =>
      db.collection(_reqCol)
          .where('trainerId', isEqualTo: trainerId)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .map((s) {
            final list = s.docs.map((d) => CallRequestModel.fromFirestore(d.data())).toList();
            list.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
            return list;
          });

  Stream<List<CallRequestEntity>> memberRequestsStream(String memberId) =>
      db.collection(_reqCol)
          .where('memberId', isEqualTo: memberId)
          .snapshots()
          .map((s) {
            final list = s.docs.map((d) => CallRequestModel.fromFirestore(d.data())).toList();
            list.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
            return list;
          });

  Stream<List<CallRequestEntity>> upcomingCallsStream(String userId) =>
      db.collection(_reqCol)
          .where('status', isEqualTo: 'approved')
          .orderBy('scheduledFor')
          .snapshots()
          .map((s) => s.docs
              .map((d) => CallRequestModel.fromFirestore(d.data()))
              .where((r) =>
                  (r.memberId == userId || r.trainerId == userId) &&
                  r.scheduledFor.isAfter(DateTime.now().subtract(const Duration(hours: 1))))
              .toList());

  Future<RoomMetaEntity> approveRequest({
    required String requestId,
    required String hmsRoomId,
  }) async {
    final metaId = _uuid.v4();
    final meta = RoomMetaModel(
      id: metaId, callRequestId: requestId, hmsRoomId: hmsRoomId,
      hmsRoleMember: 'member', hmsRoleTrainer: 'host',
    );
    final batch = db.batch();
    batch.set(db.collection(_metaCol).doc(metaId), meta.toFirestore());
    batch.update(db.collection(_reqCol).doc(requestId),
        {'status': 'approved', 'roomMetaId': metaId});
    await batch.commit();
    logger.schedule('Approved $requestId → room $hmsRoomId');
    return meta;
  }

  Future<void> declineRequest({required String requestId, required String reason}) async {
    await db.collection(_reqCol).doc(requestId)
        .update({'status': 'declined', 'declineReason': reason});
    logger.schedule('Declined $requestId');
  }

  Future<RoomMetaEntity?> getRoomMeta(String roomMetaId) async {
    final doc = await db.collection(_metaCol).doc(roomMetaId).get();
    return doc.exists ? RoomMetaModel.fromFirestore(doc.data()!) : null;
  }

  Future<String> getHmsToken({
    required String userId,
    required String role,
    required String roomId,
  }) async {
    if (rtcSdk == 'jitsi') {
      logger.rtc('Jitsi mode: skipping token fetch');
      return '';
    }
    logger.rtc('Fetching token userId=$userId role=$role');
    final uri = Uri.parse('$tokenServerUrl/token')
        .replace(queryParameters: {'userId': userId, 'role': role, 'roomId': roomId});
    final resp = await http.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) throw Exception('Token server ${resp.statusCode}');
    return (json.decode(resp.body) as Map<String, dynamic>)['token'] as String;
  }

  Future<String> createHmsRoom(String roomName) async {
    if (rtcSdk == 'jitsi') {
      logger.rtc('Jitsi mode: room name is $roomName');
      return roomName;
    }
    logger.rtc('Creating HMS room: $roomName');
    final resp = await http.post(
      Uri.parse('$tokenServerUrl/room'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': roomName}),
    ).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) throw Exception('Room creation ${resp.statusCode}');
    return (json.decode(resp.body) as Map<String, dynamic>)['roomId'] as String;
  }
}
