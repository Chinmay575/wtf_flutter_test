import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../bloc/message/message_bloc.dart';
import '../bloc/message/message_event.dart';
import '../bloc/message/message_state.dart';

class ConversationScreen extends StatelessWidget {
  final String chatId;
  final String otherUserName;
  final String otherUserId;

  const ConversationScreen({
    super.key,
    required this.chatId,
    required this.otherUserName,
    required this.otherUserId,
  });

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthRepository>().getCurrentUserId() ?? '';
    return BlocProvider(
      create: (_) => MessageBloc(
        chatRepo: context.read<ChatRepository>(),
        currentUserId: uid,
      )..add(MessageStarted(chatId, otherUserId)),
      child: _ConversationView(
        chatId: chatId,
        otherUserName: otherUserName,
        currentUserId: uid,
      ),
    );
  }
}

class _ConversationView extends StatefulWidget {
  final String chatId;
  final String otherUserName;
  final String currentUserId;

  const _ConversationView({
    required this.chatId,
    required this.otherUserName,
    required this.currentUserId,
  });

  @override
  State<_ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<_ConversationView> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _send() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    context.read<MessageBloc>().add(MessageSendRequested(text));
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.chat)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.otherUserName),
            BlocBuilder<MessageBloc, MessageState>(
              builder: (_, state) {
                if (state is MessageLoaded && state.peerTyping) {
                  return const Text('typing...', style: TextStyle(fontSize: 12, color: AppColors.grey400));
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<MessageBloc, MessageState>(
              listener: (_, state) { if (state is MessageLoaded) _scrollToBottom(); },
              builder: (_, state) {
                if (state is MessageLoading) return const Center(child: CircularProgressIndicator());
                if (state is MessageError) return Center(child: Text(state.message));
                if (state is! MessageLoaded) return const SizedBox();
                if (state.messages.isEmpty) return const Center(child: Text(AppStrings.emptyChat));
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  itemCount: state.messages.length + (state.peerTyping ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (state.peerTyping && i == state.messages.length) return _TypingIndicator();
                    final msg = state.messages[i];
                    return _MessageBubble(message: msg, isMe: msg.senderId == widget.currentUserId);
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              itemCount: AppStrings.quickReplies.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) => ActionChip(
                label: Text(AppStrings.quickReplies[i], style: const TextStyle(fontSize: 12)),
                onPressed: () {
                  _textController.text = AppStrings.quickReplies[i];
                  _send();
                },
              ),
            ),
          ),
          _InputBar(
            controller: _textController,
            onSend: _send,
            onChanged: (_) => context.read<MessageBloc>().add(MessageTypingStarted()),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() { _textController.dispose(); _scrollController.dispose(); super.dispose(); }
}

class _MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;
  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: message.isSystemMessage ? AppColors.grey100
                    : isMe ? AppColors.memberBlue : AppColors.grey200,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppSpacing.md),
                  topRight: const Radius.circular(AppSpacing.md),
                  bottomLeft: Radius.circular(isMe ? AppSpacing.md : 4),
                  bottomRight: Radius.circular(isMe ? 4 : AppSpacing.md),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message.text,
                      style: TextStyle(fontSize: 15,
                          fontStyle: message.isSystemMessage ? FontStyle.italic : FontStyle.normal,
                          color: isMe && !message.isSystemMessage ? Colors.white : AppColors.grey900)),
                  const SizedBox(height: 2),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(DateFormat('HH:mm').format(message.createdAt),
                        style: TextStyle(fontSize: 10,
                            color: isMe ? Colors.white70 : AppColors.grey400)),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      Icon(
                        message.status == MessageStatus.read ? Icons.done_all : Icons.done,
                        size: 12,
                        color: message.status == MessageStatus.read ? Colors.lightBlueAccent : Colors.white70,
                      ),
                    ],
                  ]),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() { super.initState(); _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(); }
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.md, bottom: AppSpacing.sm),
    child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) => AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final phase = (_ctrl.value - i * 0.2).clamp(0.0, 1.0);
        return Container(width: 7, height: 7, margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(color: AppColors.grey400.withValues(alpha: 0.4 + 0.6 * phase), shape: BoxShape.circle));
      },
    ))),
  );
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String> onChanged;
  const _InputBar({required this.controller, required this.onSend, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.white,
    padding: EdgeInsets.only(
      left: AppSpacing.md, right: AppSpacing.sm, top: AppSpacing.sm,
      bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm,
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: 4, minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Message...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.xl), borderSide: const BorderSide(color: AppColors.grey200)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.xl), borderSide: const BorderSide(color: AppColors.grey200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.xl), borderSide: const BorderSide(color: AppColors.primary)),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          filled: true, fillColor: AppColors.grey50,
        ),
      )),
      const SizedBox(width: AppSpacing.xs),
      GestureDetector(
        onTap: onSend,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
        ),
      ),
    ]),
  );
}
