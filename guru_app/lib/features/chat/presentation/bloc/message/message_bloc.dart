import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/chat_repository.dart';
import 'message_event.dart';
import 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final ChatRepository _chatRepo;
  final String currentUserId;

  String? _chatId;
  String? _peerId;
  Timer?  _typingTimer;

  MessageBloc({required ChatRepository chatRepo, required this.currentUserId})
      : _chatRepo = chatRepo,
        super(MessageInitial()) {
    on<MessageStarted>(_onStarted);
    on<MessageSendRequested>(_onSend);
    on<MessageTypingStarted>(_onTyping);
    on<MessageReadRequested>(_onRead);
  }

  Future<void> _onStarted(MessageStarted e, Emitter<MessageState> emit) async {
    _chatId = e.chatId;
    _peerId = e.peerId;
    emit(MessageLoading());

    // Merge messages + meta streams
    await emit.forEach(
      _chatRepo.messagesStream(e.chatId),
      onData: (msgs) {
        final peerTyping = state is MessageLoaded
            ? (state as MessageLoaded).peerTyping
            : false;
        add(MessageReadRequested());
        return MessageLoaded(msgs, peerTyping: peerTyping);
      },
      onError: (_, __) => MessageError('Failed to load messages'),
    );
  }

  Future<void> _onSend(MessageSendRequested e, Emitter<MessageState> emit) async {
    if (_chatId == null || _peerId == null || e.text.trim().isEmpty) return;
    await _chatRepo.sendMessage(
      chatId: _chatId!, senderId: currentUserId,
      receiverId: _peerId!, text: e.text.trim(),
    );
    await _chatRepo.setTyping(_chatId!, currentUserId, false);
    _typingTimer?.cancel();
  }

  Future<void> _onTyping(MessageTypingStarted e, Emitter<MessageState> emit) async {
    if (_chatId == null) return;
    await _chatRepo.setTyping(_chatId!, currentUserId, true);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 3), () {
      if (_chatId != null) _chatRepo.setTyping(_chatId!, currentUserId, false);
    });
  }

  Future<void> _onRead(MessageReadRequested e, Emitter<MessageState> emit) async {
    if (_chatId == null) return;
    _chatRepo.markRead(_chatId!, currentUserId);
  }

  @override
  Future<void> close() {
    _typingTimer?.cancel();
    return super.close();
  }
}
