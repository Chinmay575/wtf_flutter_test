import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/error_snackbar.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'DK');
  List<UserEntity> _trainers = [];
  UserEntity? _selectedTrainer;
  bool _loadingTrainers = true;

  @override
  void initState() {
    super.initState();
    _loadTrainers();
  }

  Future<void> _loadTrainers() async {
    try {
      final trainers = await context.read<AuthRepository>().getTrainers();
      if (mounted) {
        setState(() {
        _trainers = trainers;
        if (trainers.isNotEmpty) _selectedTrainer = trainers.first;
        _loadingTrainers = false;
      });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingTrainers = false);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _selectedTrainer == null) return;
    context.read<AuthBloc>().add(AuthMemberProfileCreated(
      name: _nameController.text.trim(),
      trainerId: _selectedTrainer!.id,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthAuthenticated) ctx.go(AppRoutes.home);
        if (state is AuthError) ErrorSnackbar.show(ctx, state.message);
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (ctx, state) => Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: () => context.go(AppRoutes.onboarding)),
            title: const Text('Create Your Profile'),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Center(
                  child: CircleAvatar(radius: 48,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: const Icon(Icons.person, size: 48, color: AppColors.primary)),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Your Name', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(hintText: 'Enter your name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name required' : null,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Choose Your Trainer', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                if (_loadingTrainers)
                  const Center(child: CircularProgressIndicator())
                else
                  ..._trainers.map((t) => _TrainerTile(
                    trainer: t,
                    selected: _selectedTrainer?.id == t.id,
                    onTap: () => setState(() => _selectedTrainer = t),
                  )),
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton(
                  onPressed: state is AuthLoading ? null : _submit,
                  child: state is AuthLoading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Start Training'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() { _nameController.dispose(); super.dispose(); }
}

class _TrainerTile extends StatelessWidget {
  final UserEntity trainer;
  final bool selected;
  final VoidCallback onTap;
  const _TrainerTile({required this.trainer, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: selected ? AppColors.primary : AppColors.grey200, width: selected ? 2 : 1),
      ),
      child: Row(children: [
        CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: Text(trainer.name[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(trainer.name, style: AppTextStyles.label),
          const Text('Lead Trainer', style: AppTextStyles.bodySmall),
        ])),
        if (selected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
      ]),
    ),
  );
}
