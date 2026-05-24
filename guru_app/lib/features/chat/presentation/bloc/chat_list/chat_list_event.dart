sealed class ChatListEvent {}

class ChatListStarted  extends ChatListEvent { final String userId; ChatListStarted(this.userId); }
class ChatListRefreshed extends ChatListEvent {}
