sealed class RequestsEvent {}

class RequestsStarted  extends RequestsEvent { final String trainerId; RequestsStarted(this.trainerId); }
class RequestApproved  extends RequestsEvent {
  final String requestId;
  final String requestMemberId;
  final String trainerId;
  RequestApproved({required this.requestId, required this.requestMemberId, required this.trainerId});
}
class RequestDeclined  extends RequestsEvent {
  final String requestId;
  final String reason;
  RequestDeclined({required this.requestId, required this.reason});
}
