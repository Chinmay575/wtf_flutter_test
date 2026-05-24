import 'package:shared/shared.dart';
import '../../domain/repositories/call_repository.dart';

class CallRepositoryImpl implements CallRepository {
  final CallDatasource _ds;
  const CallRepositoryImpl(this._ds);

  @override Stream<List<CallRequestEntity>> pendingRequestsStream(String trainerId) =>
      _ds.pendingRequestsStream(trainerId);
  @override Stream<List<CallRequestEntity>> upcomingCallsStream(String userId) =>
      _ds.upcomingCallsStream(userId);
  @override Future<RoomMetaEntity> approveRequest({required String requestId, required String hmsRoomId}) =>
      _ds.approveRequest(requestId: requestId, hmsRoomId: hmsRoomId);
  @override Future<void> declineRequest({required String requestId, required String reason}) =>
      _ds.declineRequest(requestId: requestId, reason: reason);
  @override Future<RoomMetaEntity?> getRoomMeta(String roomMetaId) => _ds.getRoomMeta(roomMetaId);
  @override Future<String> getHmsToken({required String userId, required String role, required String roomId}) =>
      _ds.getHmsToken(userId: userId, role: role, roomId: roomId);
  @override Future<String> createHmsRoom(String roomName) => _ds.createHmsRoom(roomName);
}
