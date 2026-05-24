import 'package:shared/shared.dart';
import '../../domain/repositories/session_repository.dart';

class SessionRepositoryImpl implements SessionRepository {
  final SessionDatasource _ds;
  const SessionRepositoryImpl(this._ds);

  @override Future<SessionLogEntity> createSession({
    required String memberId, required String trainerId,
    required DateTime startedAt, required DateTime endedAt, String? callRequestId,
  }) => _ds.createSession(memberId: memberId, trainerId: trainerId,
                          startedAt: startedAt, endedAt: endedAt, callRequestId: callRequestId);

  @override Future<void> updateMemberRating({
    required String sessionId, required int rating, String? memberNotes,
  }) => _ds.updateMemberRating(sessionId: sessionId, rating: rating, memberNotes: memberNotes);

  @override Future<void> updateTrainerNotes({
    required String sessionId, required String trainerNotes,
  }) => _ds.updateTrainerNotes(sessionId: sessionId, trainerNotes: trainerNotes);

  @override Stream<List<SessionLogEntity>> sessionsStream({
    required String userId, required String filterField, DateTime? from, DateTime? to,
  }) => _ds.sessionsStream(userId: userId, filterField: filterField, from: from, to: to);
}
