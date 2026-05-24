import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/session_log_entity.dart';

part 'session_log_model.g.dart';

@HiveType(typeId: 3)
class SessionLogModel extends HiveObject implements SessionLogEntity {
  @HiveField(0) @override final String id;
  @HiveField(1) @override final String memberId;
  @HiveField(2) @override final String trainerId;
  @HiveField(3) @override final DateTime startedAt;
  @HiveField(4) @override final DateTime endedAt;
  @HiveField(5) @override final int durationSec;
  @HiveField(6) @override final int? rating;
  @HiveField(7) @override final String? trainerNotes;
  @HiveField(8) @override final String? memberNotes;
  @HiveField(9) @override final String? callRequestId;

  SessionLogModel({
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

  @override
  String get durationFormatted {
    final m = durationSec ~/ 60;
    final s = durationSec % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  SessionLogEntity copyWith({int? rating, String? trainerNotes, String? memberNotes}) =>
      SessionLogModel(
        id: id, memberId: memberId, trainerId: trainerId,
        startedAt: startedAt, endedAt: endedAt, durationSec: durationSec,
        callRequestId: callRequestId,
        rating: rating ?? this.rating,
        trainerNotes: trainerNotes ?? this.trainerNotes,
        memberNotes: memberNotes ?? this.memberNotes,
      );

  factory SessionLogModel.fromFirestore(Map<String, dynamic> d) => SessionLogModel(
    id: d['id'] as String,
    memberId: d['memberId'] as String,
    trainerId: d['trainerId'] as String,
    startedAt: (d['startedAt'] as Timestamp).toDate(),
    endedAt: (d['endedAt'] as Timestamp).toDate(),
    durationSec: d['durationSec'] as int? ?? 0,
    rating: d['rating'] as int?,
    trainerNotes: d['trainerNotes'] as String?,
    memberNotes: d['memberNotes'] as String?,
    callRequestId: d['callRequestId'] as String?,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id, 'memberId': memberId, 'trainerId': trainerId,
    'startedAt': Timestamp.fromDate(startedAt),
    'endedAt': Timestamp.fromDate(endedAt),
    'durationSec': durationSec, 'rating': rating,
    'trainerNotes': trainerNotes, 'memberNotes': memberNotes,
    'callRequestId': callRequestId,
  };
}
