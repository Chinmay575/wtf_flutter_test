sealed class AuthEvent {}

class AuthCheckStarted        extends AuthEvent {}
class AuthMemberProfileCreated extends AuthEvent {
  final String name;
  final String trainerId;
  AuthMemberProfileCreated({required this.name, required this.trainerId});
}
class AuthLogoutRequested extends AuthEvent {}
