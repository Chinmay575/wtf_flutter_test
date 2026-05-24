import 'package:shared/shared.dart';

sealed class SessionState {}

class SessionInitial extends SessionState {}
class SessionLoading extends SessionState {}
class SessionLoaded  extends SessionState {
  final List<SessionLogEntity> sessions;
  SessionLoaded(this.sessions);
}
class SessionError extends SessionState {
  final String message;
  SessionError(this.message);
}
