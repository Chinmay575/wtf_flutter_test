import 'package:shared/shared.dart';
import '../../domain/repositories/call_repository.dart';

class CallRepositoryImpl implements CallRepository {
  final CallDatasource _ds;
  const CallRepositoryImpl(this._ds);

  @override Future<CallRequestEntity> requestCall({
    required String memberId, required String trainerId,
    required DateTime scheduledFor, required String note,
  }) => _ds.createRequest(memberId: memberId, trainerId: trainerId,
                           scheduledFor: scheduledFor, note: note);

  @override Stream<List<CallRequestEntity>> memberRequestsStream(String memberId) =>
      _ds.memberRequestsStream(memberId);
  @override Stream<List<CallRequestEntity>> upcomingCallsStream(String userId) =>
      _ds.upcomingCallsStream(userId);
  @override Future<RoomMetaEntity?> getRoomMeta(String roomMetaId) =>
      _ds.getRoomMeta(roomMetaId);
  @override Future<String> getHmsToken({required String userId, required String role, required String roomId}) =>
      _ds.getHmsToken(userId: userId, role: role, roomId: roomId);
}
