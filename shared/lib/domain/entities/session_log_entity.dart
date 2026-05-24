class SessionLogEntity {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSec;
  final int? rating;
  final String? trainerNotes;
  final String? memberNotes;
  final String? callRequestId;

  const SessionLogEntity({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    this.rating,
    this.trainerNotes,
    this.memberNotes,
    this.callRequestId,
  });

  String get durationFormatted {
    final m = durationSec ~/ 60;
    final s = durationSec % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  SessionLogEntity copyWith({int? rating, String? trainerNotes, String? memberNotes}) =>
      SessionLogEntity(
        id: id, memberId: memberId, trainerId: trainerId,
        startedAt: startedAt, endedAt: endedAt, durationSec: durationSec,
        callRequestId: callRequestId,
        rating: rating ?? this.rating,
        trainerNotes: trainerNotes ?? this.trainerNotes,
        memberNotes: memberNotes ?? this.memberNotes,
      );
}
