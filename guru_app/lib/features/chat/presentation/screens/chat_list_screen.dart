import '../../../../core/constants/app_routes.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/empty_state_widget.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = context.read<AuthRepository>().getCurrentUserId();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('Chats'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: context.read<ChatRepository>().chatListStream(_currentUserId!),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snap.data ?? [];
          if (chats.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.chat_bubble_outline,
              message: 'No messages yet. Start the conversation.',
              ctaLabel: 'Say hi',
              onCta: () {
                // Navigate to trainer chat if assigned
              },
            );
          }
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) => _ChatTile(chat: chats[i], currentUserId: _currentUserId!),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'new_chat',
        onPressed: () => context.go(AppRoutes.home),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final Map<String, dynamic> chat;
  final String currentUserId;

  const _ChatTile({required this.chat, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final chatId = chat['chatId'] as String? ?? '';
    final lastMsg = chat['lastMessage'] as String? ?? '';
    final unreadBy = chat['unreadBy'] as String?;
    final hasUnread = unreadBy == currentUserId;
    final lastAt = (chat['lastMessageAt'] != null)
        ? (chat['lastMessageAt'] as dynamic).toDate() as DateTime
        : null;

    final participants = List<String>.from(chat['participants'] as List? ?? []);
    final otherUserId = participants.firstWhere((p) => p != currentUserId, orElse: () => '');

    return FutureBuilder<UserEntity?>(
      future: context.read<AuthRepository>().getUserById(otherUserId),
      builder: (ctx, snap) {
        final other = snap.data;
        return ListTile(
          onTap: () => context.go(AppRoutes.chatDetailPath(chatId), extra: {
            'otherUserName': other?.name ?? 'Trainer',
            'otherUserId': otherUserId,
          }),
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              other?.name.isNotEmpty == true ? other!.name[0] : '?',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          title: Row(
            children: [
              Expanded(child: Text(other?.name ?? 'Loading...', style: AppTextStyles.label)),
              if (lastAt != null)
                Text(timeago.format(lastAt), style: AppTextStyles.caption),
            ],
          ),
          subtitle: Text(
            lastMsg.isEmpty ? 'No messages yet. Start the conversation.' : lastMsg,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
              color: hasUnread ? AppColors.grey900 : AppColors.grey600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: hasUnread
              ? Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                )
              : null,
        );
      },
    );
  }
}
