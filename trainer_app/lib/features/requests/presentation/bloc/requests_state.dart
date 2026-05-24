import 'package:shared/shared.dart';

sealed class RequestsState {}

class RequestsInitial extends RequestsState {}
class RequestsLoading extends RequestsState {}
class RequestsLoaded  extends RequestsState {
  final List<CallRequestEntity> requests;
  RequestsLoaded(this.requests);
}
class RequestActionSuccess extends RequestsState { final String message; RequestActionSuccess(this.message); }
class RequestsError extends RequestsState { final String message; RequestsError(this.message); }
