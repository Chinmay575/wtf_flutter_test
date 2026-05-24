import 'package:shared/shared.dart';

abstract interface class CallRepository {
  Stream<List<CallRequestEntity>> pendingRequestsStream(String trainerId);
  Stream<List<CallRequestEntity>> upcomingCallsStream(String userId);
  Future<RoomMetaEntity>  approveRequest({required String requestId, required String hmsRoomId});
  Future<void>            declineRequest({required String requestId, required String reason});
  Future<RoomMetaEntity?> getRoomMeta(String roomMetaId);
  Future<String>          getHmsToken({required String userId, required String role, required String roomId});
  Future<String>          createHmsRoom(String roomName);
}
