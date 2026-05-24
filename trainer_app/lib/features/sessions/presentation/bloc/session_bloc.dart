import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/session_repository.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final SessionRepository _sessionRepo;
  String? _userId;
  String? _filterField;

  SessionBloc({required SessionRepository sessionRepo})
      : _sessionRepo = sessionRepo,
        super(SessionInitial()) {
    on<SessionStarted>(_onStarted);
    on<SessionFilterChanged>(_onFilterChanged);
    on<SessionRatingSubmitted>(_onRatingSubmitted);
  }

  Future<void> _onStarted(SessionStarted e, Emitter<SessionState> emit) async {
    _userId = e.userId;
    _filterField = e.filterField;
    emit(SessionLoading());
    await emit.forEach(
      _sessionRepo.sessionsStream(userId: e.userId, filterField: e.filterField),
      onData:  SessionLoaded.new,
      onError: (_, __) => SessionError('Failed to load sessions'),
    );
  }

  Future<void> _onFilterChanged(SessionFilterChanged e, Emitter<SessionState> emit) async {
    if (_userId == null || _filterField == null) return;
    emit(SessionLoading());
    await emit.forEach(
      _sessionRepo.sessionsStream(
        userId: _userId!, filterField: _filterField!, from: e.from, to: e.to),
      onData:  SessionLoaded.new,
      onError: (_, __) => SessionError('Failed to load sessions'),
    );
  }

  Future<void> _onRatingSubmitted(SessionRatingSubmitted e, Emitter<SessionState> emit) async {
    try {
      await _sessionRepo.updateMemberRating(
        sessionId: e.sessionId, rating: e.rating, memberNotes: e.notes,
      );
    } catch (_) {}
  }
}
