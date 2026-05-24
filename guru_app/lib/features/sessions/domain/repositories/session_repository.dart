import 'package:shared/shared.dart';

abstract interface class SessionRepository {
  Future<SessionLogEntity> createSession({
    required String memberId,
    required String trainerId,
    required DateTime startedAt,
    required DateTime endedAt,
    String? callRequestId,
  });
  Future<void> updateMemberRating({required String sessionId, required int rating, String? memberNotes});
  Future<void> updateTrainerNotes({required String sessionId, required String trainerNotes});
  Stream<List<SessionLogEntity>> sessionsStream({
    required String userId,
    required String filterField,
    DateTime? from,
    DateTime? to,
  });
}
