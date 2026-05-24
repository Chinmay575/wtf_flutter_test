import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/chat_repository.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRepository _chatRepo;

  ChatListBloc({required ChatRepository chatRepo})
      : _chatRepo = chatRepo,
        super(ChatListInitial()) {
    on<ChatListStarted>(_onStarted);
    on<ChatListRefreshed>(_onRefreshed);
  }

  String? _userId;

  Future<void> _onStarted(ChatListStarted e, Emitter<ChatListState> emit) async {
    _userId = e.userId;
    emit(ChatListLoading());
    await emit.forEach(
      _chatRepo.chatListStream(e.userId),
      onData:  ChatListLoaded.new,
      onError: (_, __) => ChatListError('Failed to load chats'),
    );
  }

  Future<void> _onRefreshed(ChatListRefreshed e, Emitter<ChatListState> emit) async {
    if (_userId == null) return;
    add(ChatListStarted(_userId!));
  }
}
