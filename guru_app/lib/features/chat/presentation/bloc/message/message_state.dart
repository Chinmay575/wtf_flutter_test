import 'package:shared/shared.dart';

sealed class MessageState {}

class MessageInitial extends MessageState {}
class MessageLoading extends MessageState {}
class MessageLoaded  extends MessageState {
  final List<MessageEntity> messages;
  final bool peerTyping;
  MessageLoaded(this.messages, {this.peerTyping = false});
}
class MessageError extends MessageState {
  final String message;
  MessageError(this.message);
}
