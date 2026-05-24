import 'package:shared/shared.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatDatasource _ds;
  const ChatRepositoryImpl(this._ds);

  @override String chatId(String uid1, String uid2) => _ds.chatId(uid1, uid2);
  @override Stream<List<MessageEntity>> messagesStream(String chatId) => _ds.messagesStream(chatId);
  @override Stream<Map<String, dynamic>> chatMetaStream(String chatId) => _ds.chatMetaStream(chatId);
  @override Stream<List<Map<String, dynamic>>> chatListStream(String userId) => _ds.chatListStream(userId);
  @override Future<MessageEntity> sendMessage({
    required String chatId, required String senderId,
    required String receiverId, required String text, bool isSystemMessage = false,
  }) => _ds.sendMessage(chatId: chatId, senderId: senderId, receiverId: receiverId,
                         text: text, isSystemMessage: isSystemMessage);
  @override Future<void> markRead(String chatId, String readerId) => _ds.markRead(chatId, readerId);
  @override Future<void> setTyping(String chatId, String userId, bool isTyping) =>
      _ds.setTyping(chatId, userId, isTyping);
}
