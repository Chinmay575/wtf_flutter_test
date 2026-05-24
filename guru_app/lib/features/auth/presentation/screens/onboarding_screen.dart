import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    if (context.read<AuthRepository>().isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go(AppRoutes.home));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (p) => setState(() => _page = p),
                children: const [
                  _Page(
                    icon: Icons.fitness_center,
                    title: 'Train with the Best',
                    subtitle: 'Connect with certified trainers and transform your fitness journey.',
                  ),
                  _Page(
                    icon: Icons.video_call_rounded,
                    title: 'Live Video Sessions',
                    subtitle: 'Schedule 1-on-1 video calls with your trainer, anytime, anywhere.',
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _page == i ? 24 : 8, height: 8,
                decoration: BoxDecoration(
                  color: _page == i ? AppColors.primary : AppColors.grey200,
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: _page < 1
                  ? OutlinedButton(
                      onPressed: () => _controller.nextPage(
                          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                      child: const Text('Next'),
                    )
                  : ElevatedButton(
                      onPressed: () => context.go(AppRoutes.createProfile),
                      child: const Text('Get Started'),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _Page({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 60, color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.grey900), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        Text(subtitle, style: const TextStyle(fontSize: 15, color: AppColors.grey600), textAlign: TextAlign.center),
      ],
    ),
  );
}
