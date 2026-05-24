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

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  String? _memberId;

  @override
  void initState() {
    super.initState();
    _memberId = context.read<AuthRepository>().getCurrentUserId();
  }

  Color _statusColor(CallRequestStatus status) => switch (status) {
    CallRequestStatus.approved  => AppColors.success,
    CallRequestStatus.declined  => AppColors.error,
    CallRequestStatus.cancelled => AppColors.grey400,
    _                           => AppColors.warning,
  };

  @override
  Widget build(BuildContext context) {
    if (_memberId == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('My Requests'),
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.schedule),
            child: const Text('+ New'),
          ),
        ],
      ),
      body: StreamBuilder<List<CallRequestEntity>>(
        stream: context.read<CallRepository>().memberRequestsStream(_memberId!),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snap.data ?? [];
          if (requests.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.calendar_today,
              message: 'No requests yet.',
              ctaLabel: 'Schedule your first call',
              onCta: () => context.go(AppRoutes.schedule),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (ctx, i) {
              final r = requests[i];
              return _RequestCard(request: r, statusColor: _statusColor(r.status));
            },
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final CallRequestEntity request;
  final Color statusColor;

  const _RequestCard({required this.request, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 16, color: AppColors.grey600),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  DateFormat('EEE, MMM d • HH:mm').format(request.scheduledFor),
                  style: AppTextStyles.label,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.xl),
                  ),
                  child: Text(
                    request.status.name.toUpperCase(),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                  ),
                ),
              ],
            ),
            if (request.note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(request.note, style: AppTextStyles.bodySmall),
            ],
            if (request.isPending) ...[
              const SizedBox(height: AppSpacing.xs),
              Text('Pending approval by trainer', style: AppTextStyles.caption),
            ],
            if (request.status.name == 'declined' && request.declineReason != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text('Declined: ${request.declineReason}',
                  style: AppTextStyles.caption.copyWith(color: AppColors.error)),
            ],
            if (request.canJoinNow) ...[
              const SizedBox(height: AppSpacing.sm),
              ElevatedButton.icon(
                icon: const Icon(Icons.video_call, size: 18),
                label: const Text('Join Call'),
                onPressed: () => context.go(AppRoutes.preJoinPath(request.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
