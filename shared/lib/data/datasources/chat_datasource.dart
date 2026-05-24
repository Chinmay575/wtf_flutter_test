import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/message_entity.dart';
import '../models/message_model.dart';
import '../../utils/app_logger.dart';

class ChatDatasource {
  final FirebaseFirestore db;
  final _uuid = const Uuid();

  const ChatDatasource({required this.db});

  String chatId(String uid1, String uid2) {
    final s = [uid1, uid2]..sort();
    return '${s[0]}_${s[1]}';
  }

  Stream<List<MessageEntity>> messagesStream(String chatId) =>
      db.collection('chats').doc(chatId).collection('messages')
          .orderBy('createdAt')
          .snapshots()
          .map((s) => s.docs.map((d) => MessageModel.fromFirestore(d.data())).toList());

  Stream<Map<String, dynamic>> chatMetaStream(String chatId) =>
      db.collection('chats').doc(chatId).snapshots()
          .map((s) => s.data() ?? {});

  Stream<List<Map<String, dynamic>>> chatListStream(String userId) =>
      db.collection('chats')
          .where('participants', arrayContains: userId)
          .snapshots()
          .map((s) {
            final docs = s.docs.map((d) => d.data()).toList();
            docs.sort((a, b) {
              final aTs = a['lastMessageAt'];
              final bTs = b['lastMessageAt'];
              if (aTs == null && bTs == null) return 0;
              if (aTs == null) return 1;
              if (bTs == null) return -1;
              return (bTs as Timestamp).compareTo(aTs as Timestamp);
            });
            return docs;
          });

  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    bool isSystemMessage = false,
  }) async {
    final id = _uuid.v4();
    final model = MessageModel(
      id: id, chatId: chatId, senderId: senderId, receiverId: receiverId,
      text: text, createdAt: DateTime.now(), statusStr: 'sending',
      isSystemMessage: isSystemMessage,
    );
    final batch = db.batch();
    final msgRef = db.collection('chats').doc(chatId).collection('messages').doc(id);
    batch.set(msgRef, model.toFirestore());
    batch.set(db.collection('chats').doc(chatId), {
      'chatId': chatId, 'lastMessage': text,
      'lastMessageAt': Timestamp.fromDate(model.createdAt),
      'participants': [senderId, receiverId],
      'unreadBy': receiverId, 'typingBy': null,
    }, SetOptions(merge: true));
    await batch.commit();
    await msgRef.update({'status': 'sent'});
    logger.chat('Sent in $chatId: ${text.substring(0, text.length.clamp(0, 30))}');
    return model.copyWith(status: MessageStatus.sent);
  }

  Future<void> markRead(String chatId, String readerId) async {
    final snap = await db.collection('chats').doc(chatId).collection('messages')
        .where('receiverId', isEqualTo: readerId)
        .where('status', isNotEqualTo: 'read')
        .get();
    if (snap.docs.isEmpty) return;
    final batch = db.batch();
    for (final doc in snap.docs) batch.update(doc.reference, {'status': 'read'});
    batch.update(db.collection('chats').doc(chatId), {'unreadBy': null});
    await batch.commit();
    logger.chat('Marked ${snap.docs.length} read in $chatId');
  }

  Future<void> setTyping(String chatId, String userId, bool isTyping) async =>
      db.collection('chats').doc(chatId).set(
        {'typingBy': isTyping ? userId : null}, SetOptions(merge: true));
}
