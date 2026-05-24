sealed class ChatListState {}

class ChatListInitial extends ChatListState {}
class ChatListLoading extends ChatListState {}
class ChatListLoaded  extends ChatListState {
  final List<Map<String, dynamic>> chats;
  ChatListLoaded(this.chats);
}
class ChatListError extends ChatListState {
  final String message;
  ChatListError(this.message);
}
