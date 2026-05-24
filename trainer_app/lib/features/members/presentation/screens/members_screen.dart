import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trainerId = context.read<AuthRepository>().getCurrentUserId() ?? '';
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('Members'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'member')
            .where('assignedTrainerId', isEqualTo: trainerId)
            .snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final members = snap.data?.docs
              .map((d) => UserModel.fromFirestore(d.data() as Map<String, dynamic>))
              .toList() ?? [];

          if (members.isEmpty) {
            return const Center(
              child: Text('No members assigned yet.', style: AppTextStyles.body),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: members.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (ctx, i) {
              final m = members[i];
              return _MemberTile(member: m, trainerId: trainerId);
            },
          );
        },
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final UserEntity member;
  final String trainerId;

  const _MemberTile({required this.member, required this.trainerId});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.memberBlue.withValues(alpha: 0.15),
          child: Text(member.name[0], style: const TextStyle(color: AppColors.memberBlue, fontWeight: FontWeight.bold)),
        ),
        title: Text(member.name, style: AppTextStyles.label),
        subtitle: Text(member.email, style: AppTextStyles.caption),
        trailing: IconButton(
          icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
          onPressed: () {
            final chatId = context.read<ChatRepository>().chatId(member.id, trainerId);
            context.go(AppRoutes.chatDetailPath(chatId), extra: {
              'otherUserName': member.name,
              'otherUserId': member.id,
            });
          },
        ),
      ),
    );
  }
}
