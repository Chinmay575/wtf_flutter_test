enum MessageStatus { sending, sent, read }

class MessageEntity {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime createdAt;
  final MessageStatus status;
  final bool isSystemMessage;

  const MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.createdAt,
    this.status = MessageStatus.sending,
    this.isSystemMessage = false,
  });

  MessageEntity copyWith({MessageStatus? status}) => MessageEntity(
    id: id, chatId: chatId, senderId: senderId, receiverId: receiverId,
    text: text, createdAt: createdAt,
    status: status ?? this.status,
    isSystemMessage: isSystemMessage,
  );
}

class ChatMetaEntity {
  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String? unreadBy;
  final String? typingBy;

  const ChatMetaEntity({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    this.lastMessageAt,
    this.unreadBy,
    this.typingBy,
  });
}
