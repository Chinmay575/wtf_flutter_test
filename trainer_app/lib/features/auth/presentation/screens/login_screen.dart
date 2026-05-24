import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/error_snackbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (context.read<AuthRepository>().isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go(AppRoutes.home));
    }
  }

  Future<void> _loginAsAarav() async {
    setState(() => _loading = true);
    try {
      await context.read<AuthRepository>().loginAsTrainer('trainer_aarav_001');
      if (mounted) context.go(AppRoutes.home);
    } catch (e) {
      if (mounted) ErrorSnackbar.show(context, 'Login failed', technical: e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.fitness_center, size: 52, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text('WTF Gyms', style: AppTextStyles.h1),
              const SizedBox(height: AppSpacing.xs),
              Text('Trainer Portal', style: AppTextStyles.body.copyWith(color: AppColors.grey600)),
              const SizedBox(height: AppSpacing.xxl),
              _TrainerCard(
                name: 'Aarav',
                subtitle: 'Lead Trainer',
                onTap: _loginAsAarav,
                loading: _loading,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Select your profile to continue',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainerCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final VoidCallback onTap;
  final bool loading;

  const _TrainerCard({
    required this.name,
    required this.subtitle,
    required this.onTap,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppSpacing.md),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text(name[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 20)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTextStyles.h2),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            if (loading)
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            else
              const Icon(Icons.arrow_forward_ios, color: AppColors.primary, size: 16),
          ],
        ),
      ),
    );
  }
}
