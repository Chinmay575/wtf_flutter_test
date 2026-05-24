sealed class MessageEvent {}

class MessageStarted       extends MessageEvent { final String chatId; final String peerId; MessageStarted(this.chatId, this.peerId); }
class MessageSendRequested extends MessageEvent { final String text; MessageSendRequested(this.text); }
class MessageTypingStarted extends MessageEvent {}
class MessageReadRequested extends MessageEvent {}
