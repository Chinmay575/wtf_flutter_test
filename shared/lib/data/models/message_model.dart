import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/message_entity.dart';

part 'message_model.g.dart';

@HiveType(typeId: 1)
class MessageModel extends HiveObject implements MessageEntity {
  @HiveField(0) @override final String id;
  @HiveField(1) @override final String chatId;
  @HiveField(2) @override final String senderId;
  @HiveField(3) @override final String receiverId;
  @HiveField(4) @override final String text;
  @HiveField(5) @override final DateTime createdAt;
  @HiveField(6) final String statusStr;
  @HiveField(7) @override final bool isSystemMessage;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.createdAt,
    this.statusStr = 'sending',
    this.isSystemMessage = false,
  });

  @override
  MessageStatus get status => switch (statusStr) {
    'sent'  => MessageStatus.sent,
    'read'  => MessageStatus.read,
    _       => MessageStatus.sending,
  };

  @override
  MessageEntity copyWith({MessageStatus? status}) => MessageModel(
    id: id, chatId: chatId, senderId: senderId, receiverId: receiverId,
    text: text, createdAt: createdAt, isSystemMessage: isSystemMessage,
    statusStr: (status ?? this.status).name,
  );

  factory MessageModel.fromFirestore(Map<String, dynamic> d) => MessageModel(
    id: d['id'] as String,
    chatId: d['chatId'] as String,
    senderId: d['senderId'] as String,
    receiverId: d['receiverId'] as String,
    text: d['text'] as String,
    createdAt: (d['createdAt'] as Timestamp).toDate(),
    statusStr: d['status'] as String? ?? 'sent',
    isSystemMessage: d['isSystemMessage'] as bool? ?? false,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id, 'chatId': chatId, 'senderId': senderId, 'receiverId': receiverId,
    'text': text, 'createdAt': Timestamp.fromDate(createdAt),
    'status': statusStr, 'isSystemMessage': isSystemMessage,
  };
}
