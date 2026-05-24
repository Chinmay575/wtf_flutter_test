import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/session_log_entity.dart';
import '../models/session_log_model.dart';
import '../../utils/app_logger.dart';

class SessionDatasource {
  final FirebaseFirestore db;
  final _uuid = const Uuid();

  const SessionDatasource({required this.db});

  static const _col = 'session_logs';

  Future<SessionLogEntity> createSession({
    required String memberId,
    required String trainerId,
    required DateTime startedAt,
    required DateTime endedAt,
    String? callRequestId,
  }) async {
    final id  = _uuid.v4();
    final sec = endedAt.difference(startedAt).inSeconds;
    final model = SessionLogModel(
      id: id, memberId: memberId, trainerId: trainerId,
      startedAt: startedAt, endedAt: endedAt,
      durationSec: sec, callRequestId: callRequestId,
    );
    await db.collection(_col).doc(id).set(model.toFirestore());
    logger.rtc('Session created $id (${sec}s)');
    return model;
  }

  Future<void> updateMemberRating({
    required String sessionId,
    required int rating,
    String? memberNotes,
  }) async {
    await db.collection(_col).doc(sessionId).update({
      'rating': rating,
      if (memberNotes != null) 'memberNotes': memberNotes,
    });
    logger.rtc('Rated $sessionId: $rating★');
  }

  Future<void> updateTrainerNotes({
    required String sessionId,
    required String trainerNotes,
  }) async {
    await db.collection(_col).doc(sessionId)
        .update({'trainerNotes': trainerNotes});
    logger.rtc('Trainer notes saved for $sessionId');
  }

  Stream<List<SessionLogEntity>> sessionsStream({
    required String userId,
    required String filterField,
    DateTime? from,
    DateTime? to,
  }) =>
      db.collection(_col)
          .where(filterField, isEqualTo: userId)
          .orderBy('startedAt', descending: true)
          .snapshots()
          .map((s) {
        final all = s.docs
            .map((d) => SessionLogModel.fromFirestore(d.data()))
            .toList();
        if (from == null && to == null) return all;
        return all.where((log) {
          if (from != null && log.startedAt.isBefore(from)) return false;
          if (to != null && log.startedAt.isAfter(to)) return false;
          return true;
        }).toList();
      });
}
