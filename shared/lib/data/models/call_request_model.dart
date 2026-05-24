import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/call_request_entity.dart';

part 'call_request_model.g.dart';

@HiveType(typeId: 2)
class CallRequestModel extends HiveObject implements CallRequestEntity {
  @HiveField(0) @override final String id;
  @HiveField(1) @override final String memberId;
  @HiveField(2) @override final String trainerId;
  @HiveField(3) @override final DateTime requestedAt;
  @HiveField(4) @override final DateTime scheduledFor;
  @HiveField(5) @override final String note;
  @HiveField(6) final String statusStr;
  @HiveField(7) @override final String? declineReason;
  @HiveField(8) @override final String? roomMetaId;

  CallRequestModel({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.requestedAt,
    required this.scheduledFor,
    required this.note,
    this.statusStr = 'pending',
    this.declineReason,
    this.roomMetaId,
  });

  @override
  CallRequestStatus get status => switch (statusStr) {
    'approved'  => CallRequestStatus.approved,
    'declined'  => CallRequestStatus.declined,
    'cancelled' => CallRequestStatus.cancelled,
    _           => CallRequestStatus.pending,
  };

  @override bool get isPending  => status == CallRequestStatus.pending;
  @override bool get isApproved => status == CallRequestStatus.approved;
  @override bool get isDeclined => status == CallRequestStatus.declined;

  @override
  bool get canJoinNow {
    final diff = scheduledFor.difference(DateTime.now()).inMinutes;
    return isApproved && diff <= 10 && diff >= -60;
  }

  @override
  CallRequestEntity copyWith({
    CallRequestStatus? status,
    String? declineReason,
    String? roomMetaId,
  }) => CallRequestModel(
    id: id, memberId: memberId, trainerId: trainerId,
    requestedAt: requestedAt, scheduledFor: scheduledFor, note: note,
    statusStr: (status ?? this.status).name,
    declineReason: declineReason ?? this.declineReason,
    roomMetaId: roomMetaId ?? this.roomMetaId,
  );

  factory CallRequestModel.fromFirestore(Map<String, dynamic> d) => CallRequestModel(
    id: d['id'] as String,
    memberId: d['memberId'] as String,
    trainerId: d['trainerId'] as String,
    requestedAt: (d['requestedAt'] as Timestamp).toDate(),
    scheduledFor: (d['scheduledFor'] as Timestamp).toDate(),
    note: d['note'] as String? ?? '',
    statusStr: d['status'] as String? ?? 'pending',
    declineReason: d['declineReason'] as String?,
    roomMetaId: d['roomMetaId'] as String?,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id, 'memberId': memberId, 'trainerId': trainerId,
    'requestedAt': Timestamp.fromDate(requestedAt),
    'scheduledFor': Timestamp.fromDate(scheduledFor),
    'note': note, 'status': statusStr,
    'declineReason': declineReason, 'roomMetaId': roomMetaId,
  };
}
