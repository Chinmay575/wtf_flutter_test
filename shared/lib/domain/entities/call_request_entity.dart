enum CallRequestStatus { pending, approved, declined, cancelled }

class CallRequestEntity {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime requestedAt;
  final DateTime scheduledFor;
  final String note;
  final CallRequestStatus status;
  final String? declineReason;
  final String? roomMetaId;

  const CallRequestEntity({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.requestedAt,
    required this.scheduledFor,
    required this.note,
    this.status = CallRequestStatus.pending,
    this.declineReason,
    this.roomMetaId,
  });

  bool get isPending  => status == CallRequestStatus.pending;
  bool get isApproved => status == CallRequestStatus.approved;
  bool get isDeclined => status == CallRequestStatus.declined;

  bool get canJoinNow {
    final diff = scheduledFor.difference(DateTime.now()).inMinutes;
    return isApproved && diff <= 10 && diff >= -60;
  }

  CallRequestEntity copyWith({
    CallRequestStatus? status,
    String? declineReason,
    String? roomMetaId,
  }) => CallRequestEntity(
    id: id, memberId: memberId, trainerId: trainerId,
    requestedAt: requestedAt, scheduledFor: scheduledFor, note: note,
    status: status ?? this.status,
    declineReason: declineReason ?? this.declineReason,
    roomMetaId: roomMetaId ?? this.roomMetaId,
  );
}
