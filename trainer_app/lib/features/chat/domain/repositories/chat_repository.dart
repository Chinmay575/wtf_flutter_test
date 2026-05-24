import 'package:shared/shared.dart';

abstract interface class ChatRepository {
  String chatId(String uid1, String uid2);
  Stream<List<MessageEntity>>       messagesStream(String chatId);
  Stream<Map<String, dynamic>>      chatMetaStream(String chatId);
  Stream<List<Map<String, dynamic>>> chatListStream(String userId);
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    bool isSystemMessage,
  });
  Future<void> markRead(String chatId, String readerId);
  Future<void> setTyping(String chatId, String userId, bool isTyping);
}
