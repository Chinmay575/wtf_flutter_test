import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthUnauthenticated) ctx.go(AppRoutes.onboarding);
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (ctx, state) {
          if (state is AuthAuthenticated) return _HomeContent(user: state.user);
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        },
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  final UserEntity user;
  const _HomeContent({required this.user});

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  UserEntity? _trainer;

  @override
  void initState() {
    super.initState();
    _loadTrainer();
  }

  Future<void> _loadTrainer() async {
    if (widget.user.assignedTrainerId == null) return;
    final trainer = await context.read<AuthRepository>().getUserById(widget.user.assignedTrainerId!);
    if (mounted) setState(() => _trainer = trainer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hey, ${widget.user.name} 👋'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Chip(
              label: const Text('Member'),
              avatar: const Icon(Icons.person, size: 14, color: AppColors.primary),
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              labelStyle: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
              side: BorderSide.none, padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_trainer != null) ...[
            _TrainerCard(trainer: _trainer!),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text('Quick Actions', style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.md),
          _ActionCard(
            icon: Icons.chat_bubble_rounded, title: 'Chat with Trainer',
            subtitle: _trainer != null ? 'Message ${_trainer!.name}' : 'Send a message',
            color: AppColors.primary,
            onTap: () {
              if (_trainer == null) return;
              final chatId = context.read<ChatRepository>().chatId(widget.user.id, _trainer!.id);
              context.go(AppRoutes.chatDetailPath(chatId), extra: {'otherUserName': _trainer!.name, 'otherUserId': _trainer!.id});
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ActionCard(icon: Icons.calendar_month_rounded, title: 'Schedule Call',
              subtitle: 'Book a video session', color: const Color(0xFF7C3AED),
              onTap: () => context.go(AppRoutes.schedule)),
          const SizedBox(height: AppSpacing.md),
          _ActionCard(icon: Icons.bar_chart_rounded, title: 'My Sessions',
              subtitle: 'View past sessions & progress', color: AppColors.success,
              onTap: () => context.go(AppRoutes.sessions)),
        ],
      ),
    );
  }
}

class _TrainerCard extends StatelessWidget {
  final UserEntity trainer;
  const _TrainerCard({required this.trainer});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.7)]),
      borderRadius: BorderRadius.circular(AppSpacing.md),
    ),
    child: Row(children: [
      CircleAvatar(radius: 28, backgroundColor: Colors.white.withValues(alpha: 0.3),
          child: Text(trainer.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your Trainer', style: TextStyle(color: Colors.white70, fontSize: 12)),
        Text(trainer.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        const Text('Lead Trainer', style: TextStyle(color: Colors.white70, fontSize: 13)),
      ])),
      const Icon(Icons.chevron_right, color: Colors.white70),
    ]),
  );
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppSpacing.sm)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTextStyles.label),
            Text(subtitle, style: AppTextStyles.bodySmall),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.grey400),
        ]),
      ),
    ),
  );
}
