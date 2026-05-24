import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../call/domain/repositories/call_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_snackbar.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String? _trainerId;

  @override
  void initState() {
    super.initState();
    _trainerId = context.read<AuthRepository>().getCurrentUserId();
  }

  @override
  Widget build(BuildContext context) {
    if (_trainerId == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('Requests'),
      ),
      body: StreamBuilder<List<CallRequestEntity>>(
        stream: context.read<CallRepository>().pendingRequestsStream(_trainerId!),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snap.data ?? [];
          if (requests.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.pending_actions,
              message: 'No pending requests.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (ctx, i) => _RequestCard(request: requests[i], trainerId: _trainerId!),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatefulWidget {
  final CallRequestEntity request;
  final String trainerId;

  const _RequestCard({required this.request, required this.trainerId});

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  bool _loading = false;

  Future<void> _approve() async {
    final callRepo = context.read<CallRepository>();
    final chatRepo = context.read<ChatRepository>();
    setState(() => _loading = true);
    try {
      String roomId;
      try {
        roomId = await callRepo.createHmsRoom('wtf-${widget.request.id.substring(0, 8)}');
      } catch (e) {
        if (mounted) ErrorSnackbar.show(context, 'Room creation failed: ${e.toString().replaceFirst('Exception: ', '')}');
        return;
      }

      try {
        await callRepo.approveRequest(requestId: widget.request.id, hmsRoomId: roomId);
      } catch (e) {
        if (mounted) ErrorSnackbar.show(context, 'Failed to save approval: ${e.toString().replaceFirst('Exception: ', '')}');
        return;
      }

      final chatId = chatRepo.chatId(widget.request.memberId, widget.trainerId);
      final dt = DateFormat('MMM d • HH:mm').format(widget.request.scheduledFor);
      try {
        await chatRepo.sendMessage(
          chatId: chatId,
          senderId: widget.trainerId,
          receiverId: widget.request.memberId,
          text: 'Call approved for $dt',
          isSystemMessage: true,
        );
      } catch (_) {}

      if (mounted) ErrorSnackbar.showSuccess(context, 'Call approved for $dt');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decline() async {
    final reason = await _showDeclineSheet();
    if (reason == null) return;

    setState(() => _loading = true);
    try {
      await context.read<CallRepository>().declineRequest(requestId: widget.request.id, reason: reason);
      if (mounted) ErrorSnackbar.showSuccess(context, 'Request declined');
    } catch (e) {
      if (mounted) ErrorSnackbar.show(context, 'Failed to decline', technical: e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _showDeclineSheet() async {
    final ctrl = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Decline reason', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'e.g. Unavailable at this time'),
              maxLength: 120,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Decline Request'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<UserEntity?>(
              future: context.read<AuthRepository>().getUserById(r.memberId),
              builder: (ctx, snap) {
                final member = snap.data;
                return Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.memberBlue.withValues(alpha: 0.15),
                      child: Text(member?.name[0] ?? '?',
                          style: const TextStyle(color: AppColors.memberBlue, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(member?.name ?? 'Member', style: AppTextStyles.label),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: AppColors.grey400),
                const SizedBox(width: 4),
                Text(
                  DateFormat('EEE, MMM d • HH:mm').format(r.scheduledFor),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
            if (r.note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                ),
                child: Text('"${r.note}"', style: AppTextStyles.bodySmall),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _decline,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _approve,
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            if (r.canJoinNow) ...[
              const SizedBox(height: AppSpacing.sm),
              ElevatedButton.icon(
                icon: const Icon(Icons.video_call, size: 18),
                label: const Text('Join Call'),
                onPressed: () => context.go(AppRoutes.preJoinPath(r.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
