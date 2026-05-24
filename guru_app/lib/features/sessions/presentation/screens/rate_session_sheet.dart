import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sessions/domain/repositories/session_repository.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';

class RateSessionSheet extends StatefulWidget {
  final String? sessionLogId;
  final bool isMember;
  final VoidCallback onDone;

  const RateSessionSheet({
    super.key,
    required this.sessionLogId,
    required this.isMember,
    required this.onDone,
  });

  @override
  State<RateSessionSheet> createState() => _RateSessionSheetState();
}

class _RateSessionSheetState extends State<RateSessionSheet> {
  int _rating = 0;
  final _noteController = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (widget.sessionLogId == null) {
      widget.onDone();
      return;
    }
    setState(() => _saving = true);
    try {
      if (widget.isMember) {
        await context.read<SessionRepository>().updateMemberRating(
          sessionId: widget.sessionLogId!,
          rating: _rating > 0 ? _rating : 5,
          memberNotes: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        );
      } else {
        await context.read<SessionRepository>().updateTrainerNotes(
          sessionId: widget.sessionLogId!,
          trainerNotes: _noteController.text.trim(),
        );
      }
    } catch (_) {} finally {
      if (mounted) {
        setState(() => _saving = false);
        widget.onDone();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.grey200, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(widget.isMember ? 'Rate your session' : 'Add session notes',
              style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.md),

          if (widget.isMember) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) => GestureDetector(
                onTap: () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 40,
                    color: i < _rating ? AppColors.warning : AppColors.grey200,
                  ),
                ),
              )),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Notes (optional)', style: AppTextStyles.label),
          ] else
            Text('Quick notes', style: AppTextStyles.label),

          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: widget.isMember ? 'How was the session?' : 'e.g. Great form today, work on...',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (!widget.isMember)
            OutlinedButton(
              onPressed: widget.onDone,
              child: const Text('Skip'),
            ),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(widget.isMember ? 'Save Rating' : 'Mark as Complete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }
}
