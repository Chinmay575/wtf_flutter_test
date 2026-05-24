import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepo;

  AuthBloc({required AuthRepository authRepo})
      : _authRepo = authRepo,
        super(AuthInitial()) {
    on<AuthCheckStarted>(_onCheckStarted);
    on<AuthMemberProfileCreated>(_onProfileCreated);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheckStarted(AuthCheckStarted e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final uid = _authRepo.getCurrentUserId();
    if (uid == null) { emit(AuthUnauthenticated()); return; }
    try {
      final user = await _authRepo.getUserById(uid);
      if (user == null) { emit(AuthUnauthenticated()); return; }
      emit(AuthAuthenticated(user));
    } catch (ex) {
      emit(AuthError(ex.toString()));
    }
  }

  Future<void> _onProfileCreated(AuthMemberProfileCreated e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _authRepo.createMemberProfile(
        name: e.name, assignedTrainerId: e.trainerId,
      );
      emit(AuthAuthenticated(user));
    } catch (ex) {
      emit(AuthError(ex.toString()));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested e, Emitter<AuthState> emit) async {
    await _authRepo.logout();
    emit(AuthUnauthenticated());
  }
}
