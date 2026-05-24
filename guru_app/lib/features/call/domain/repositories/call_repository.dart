import 'package:shared/shared.dart';

abstract interface class CallRepository {
  Future<CallRequestEntity>  requestCall({
    required String memberId,
    required String trainerId,
    required DateTime scheduledFor,
    required String note,
  });
  Stream<List<CallRequestEntity>> memberRequestsStream(String memberId);
  Stream<List<CallRequestEntity>> upcomingCallsStream(String userId);
  Future<RoomMetaEntity?>    getRoomMeta(String roomMetaId);
  Future<String>             getHmsToken({required String userId, required String role, required String roomId});
}
