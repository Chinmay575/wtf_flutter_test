import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../call/domain/repositories/call_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserEntity? _trainer;

  @override
  void initState() {
    super.initState();
    _loadTrainer();
  }

  Future<void> _loadTrainer() async {
    final uid = context.read<AuthRepository>().getCurrentUserId();
    if (uid == null) {
      if (mounted) context.go(AppRoutes.login);
      return;
    }
    final trainer = await context.read<AuthRepository>().getUserById(uid);
    if (mounted) setState(() => _trainer = trainer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_trainer != null ? 'Hey, ${_trainer!.name} 👋' : 'Loading...'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Chip(
              label: const Text('Trainer'),
              avatar: const Icon(Icons.fitness_center, size: 14, color: AppColors.primary),
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              labelStyle: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_trainer != null)
            StreamBuilder<List<CallRequestEntity>>(
              stream: context.read<CallRepository>().upcomingCallsStream(_trainer!.id),
              builder: (ctx, snap) {
                final joinable = (snap.data ?? []).where((r) => r.canJoinNow).toList();
                if (joinable.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Active Calls', style: AppTextStyles.h2),
                    const SizedBox(height: AppSpacing.sm),
                    ...joinable.map((r) => Card(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        child: Row(
                          children: [
                            const Icon(Icons.video_call, color: AppColors.primary),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(DateFormat('EEE, MMM d • HH:mm').format(r.scheduledFor),
                                      style: AppTextStyles.label),
                                  if (r.note.isNotEmpty)
                                    Text(r.note, maxLines: 1, overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySmall),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            SizedBox(
                              width: 90,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.video_call, size: 16),
                                label: const Text('Join'),
                                onPressed: () => context.go(AppRoutes.preJoinPath(r.id)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                    const SizedBox(height: AppSpacing.md),
                  ],
                );
              },
            ),
          Text('Dashboard', style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.md),
          _TileGrid(trainerId: _trainer?.id ?? ''),
        ],
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  final String trainerId;
  const _TileGrid({required this.trainerId});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _TileData('Members', Icons.people_rounded, const Color(0xFF7C3AED), '/members'),
      _TileData('Chats', Icons.chat_bubble_rounded, AppColors.primary, '/chat'),
      _TileData('Requests', Icons.pending_actions_rounded, AppColors.warning, '/requests'),
      _TileData('Sessions', Icons.bar_chart_rounded, AppColors.success, '/sessions'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.2,
      children: tiles.map((t) => _DashTile(tile: t)).toList(),
    );
  }
}

class _TileData {
  final String label;
  final IconData icon;
  final Color color;
  final String route;
  _TileData(this.label, this.icon, this.color, this.route);
}

class _DashTile extends StatelessWidget {
  final _TileData tile;
  const _DashTile({required this.tile});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(tile.route),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: tile.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.sm),
                  ),
                  child: Icon(tile.icon, color: tile.color, size: 28),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(tile.label, style: AppTextStyles.label),
            ],
          ),
        ),
      ),
    );
  }
}
