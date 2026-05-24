import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../call/domain/repositories/call_repository.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

// schedule feature depends on CallRepository for requests
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final CallRepository _callRepo;

  ScheduleBloc({required CallRepository callRepo})
      : _callRepo = callRepo,
        super(ScheduleInitial()) {
    on<ScheduleStarted>(_onStarted);
    on<ScheduleCallRequested>(_onRequested);
  }

  Future<void> _onStarted(ScheduleStarted e, Emitter<ScheduleState> emit) async {
    emit(ScheduleLoading());
    await emit.forEach(
      _callRepo.memberRequestsStream(e.memberId),
      onData:  ScheduleLoaded.new,
      onError: (_, __) => ScheduleError('Failed to load requests'),
    );
  }

  Future<void> _onRequested(ScheduleCallRequested e, Emitter<ScheduleState> emit) async {
    try {
      await _callRepo.requestCall(
        memberId: e.memberId,
        trainerId: e.trainerId,
        scheduledFor: e.scheduledFor,
        note: e.note,
      );
      emit(ScheduleRequestSuccess());
    } catch (ex) {
      emit(ScheduleError(ex.toString().replaceFirst('Exception: ', '')));
    }
  }
}
