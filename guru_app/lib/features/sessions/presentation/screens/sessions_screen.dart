import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sessions/domain/repositories/session_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/empty_state_widget.dart';

enum _Filter { all, last7, thisMonth }

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  _Filter _filter = _Filter.all;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = context.read<AuthRepository>().getCurrentUserId();
  }

  ({DateTime? from, DateTime? to}) get _dateRange {
    final now = DateTime.now();
    return switch (_filter) {
      _Filter.last7 => (from: now.subtract(const Duration(days: 7)), to: null),
      _Filter.thisMonth => (from: DateTime(now.year, now.month, 1), to: null),
      _ => (from: null, to: null),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final range = _dateRange;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('My Sessions'),
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                for (final f in _Filter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(_filterLabel(f)),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SessionLogEntity>>(
              stream: context.read<SessionRepository>().sessionsStream(
                userId: _userId!,
                filterField: 'memberId',
                from: range.from,
                to: range.to,
              ),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final sessions = snap.data ?? [];
                if (sessions.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.bar_chart_rounded,
                    message: 'No sessions yet.',
                    ctaLabel: 'Schedule your first call',
                    onCta: () => context.go(AppRoutes.schedule),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: sessions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (ctx, i) => _SessionTile(session: sessions[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(_Filter f) => switch (f) {
    _Filter.all => 'All',
    _Filter.last7 => 'Last 7 days',
    _Filter.thisMonth => 'This Month',
  };
}

class _SessionTile extends StatelessWidget {
  final SessionLogEntity session;
  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
                child: const Icon(Icons.video_call, color: AppColors.success, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEE, MMM d • HH:mm').format(session.startedAt),
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 2),
                    Text(session.durationFormatted, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              if (session.rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.warning, size: 16),
                    Text('${session.rating}', style: AppTextStyles.bodySmall),
                  ],
                ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: AppColors.grey400, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SessionDetailModal(session: session),
    );
  }
}

class _SessionDetailModal extends StatelessWidget {
  final SessionLogEntity session;
  const _SessionDetailModal({required this.session});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      builder: (_, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(child: Container(width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.grey200, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: AppSpacing.md),
          Text('Session Details', style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.md),
          _detailRow('Date', DateFormat('EEE, MMM d, yyyy • HH:mm').format(session.startedAt)),
          _detailRow('Duration', session.durationFormatted),
          if (session.rating != null)
            _detailRow('Your Rating', '⭐ ${session.rating}/5'),
          if (session.memberNotes?.isNotEmpty == true)
            _detailRow('Your Notes', session.memberNotes!),
          if (session.trainerNotes?.isNotEmpty == true)
            _detailRow('Trainer Notes', session.trainerNotes!),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 110, child: Text(label, style: AppTextStyles.bodySmall)),
        Expanded(child: Text(value, style: AppTextStyles.body)),
      ],
    ),
  );
}
