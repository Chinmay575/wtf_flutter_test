import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../call/domain/repositories/call_repository.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import 'requests_event.dart';
import 'requests_state.dart';

class RequestsBloc extends Bloc<RequestsEvent, RequestsState> {
  final CallRepository _callRepo;
  final ChatRepository _chatRepo;

  RequestsBloc({required CallRepository callRepo, required ChatRepository chatRepo})
      : _callRepo = callRepo,
        _chatRepo = chatRepo,
        super(RequestsInitial()) {
    on<RequestsStarted>(_onStarted);
    on<RequestApproved>(_onApproved);
    on<RequestDeclined>(_onDeclined);
  }

  Future<void> _onStarted(RequestsStarted e, Emitter<RequestsState> emit) async {
    emit(RequestsLoading());
    await emit.forEach(
      _callRepo.pendingRequestsStream(e.trainerId),
      onData:  RequestsLoaded.new,
      onError: (_, __) => RequestsError('Failed to load requests'),
    );
  }

  Future<void> _onApproved(RequestApproved e, Emitter<RequestsState> emit) async {
    try {
      final roomId = await _callRepo.createHmsRoom('wtf-${e.requestId.substring(0, 8)}');
      await _callRepo.approveRequest(requestId: e.requestId, hmsRoomId: roomId);

      // Send system message into chat
      final chatId = _chatRepo.chatId(e.requestMemberId, e.trainerId);
      // We need the scheduledFor to build the message — fetch from the pending list in current state
      final reqs = state is RequestsLoaded ? (state as RequestsLoaded).requests : [];
      final req  = reqs.where((r) => r.id == e.requestId).firstOrNull;
      final dt   = req != null ? DateFormat('MMM d • HH:mm').format(req.scheduledFor) : '—';
      await _chatRepo.sendMessage(
        chatId: chatId, senderId: e.trainerId,
        receiverId: e.requestMemberId,
        text: 'Call approved for $dt', isSystemMessage: true,
      );

      emit(RequestActionSuccess('Call approved for $dt'));
    } catch (ex) {
      emit(RequestsError(ex.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onDeclined(RequestDeclined e, Emitter<RequestsState> emit) async {
    try {
      await _callRepo.declineRequest(requestId: e.requestId, reason: e.reason);
      emit(RequestActionSuccess('Request declined'));
    } catch (ex) {
      emit(RequestsError(ex.toString()));
    }
  }
}
