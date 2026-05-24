import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../call/domain/repositories/call_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/error_snackbar.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  int? _selectedSlot; // index into 30-min slots
  final _noteController = TextEditingController();
  bool _loading = false;
  UserEntity? _trainer;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = context.read<AuthRepository>().getCurrentUserId();
    if (uid == null) return;
    _currentUserId = uid;
    final user = await context.read<AuthRepository>().getUserById(uid);
    if (user?.assignedTrainerId != null) {
      final trainer = await context.read<AuthRepository>().getUserById(user!.assignedTrainerId!);
      if (mounted) setState(() => _trainer = trainer);
    }
  }

  List<DateTime> _slotsForDay(DateTime day) {
    final slots = <DateTime>[];
    var t = DateTime(day.year, day.month, day.day, 7, 0);
    final end = DateTime(day.year, day.month, day.day, 21, 0);
    while (t.isBefore(end)) {
      slots.add(t);
      t = t.add(const Duration(minutes: 30));
    }
    return slots;
  }

  bool _isPast(DateTime slot) => slot.isBefore(DateTime.now());

  Future<void> _debugScheduleNow() async {
    if (_trainer == null || _currentUserId == null) {
      ErrorSnackbar.show(context, 'No trainer assigned');
      return;
    }
    setState(() => _loading = true);
    try {
      final scheduledFor = DateTime.now().add(const Duration(minutes: 1));
      await context.read<CallRepository>().requestCall(
        memberId: _currentUserId!,
        trainerId: _trainer!.id,
        scheduledFor: scheduledFor,
        note: '[DEBUG] Instant call',
      );
      if (mounted) {
        ErrorSnackbar.showSuccess(context, '[DEBUG] Request sent for now — approve in trainer app');
        context.go(AppRoutes.myRequests);
      }
    } catch (e) {
      if (mounted) ErrorSnackbar.show(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestCall() async {
    if (_selectedDay == null || _selectedSlot == null) {
      ErrorSnackbar.show(context, 'Please pick a date and time slot');
      return;
    }
    if (_trainer == null || _currentUserId == null) {
      ErrorSnackbar.show(context, 'No trainer assigned');
      return;
    }

    final slots = _slotsForDay(_selectedDay!);
    final scheduledFor = slots[_selectedSlot!];

    if (_isPast(scheduledFor)) {
      ErrorSnackbar.show(context, 'Cannot schedule in the past');
      return;
    }

    setState(() => _loading = true);
    try {
      await context.read<CallRepository>().requestCall(
        memberId: _currentUserId!,
        trainerId: _trainer!.id,
        scheduledFor: scheduledFor,
        note: _noteController.text.trim(),
      );
      if (mounted) {
        ErrorSnackbar.showSuccess(context, 'Call requested. Waiting for trainer approval.');
        context.go(AppRoutes.myRequests);
      }
    } catch (e) {
      if (mounted) ErrorSnackbar.show(context, e.toString().replaceFirst('Exception: ', ''), technical: e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lastDay = now.add(const Duration(days: 3));
    final slots = _selectedDay != null ? _slotsForDay(_selectedDay!) : <DateTime>[];

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
        title: const Text('Schedule a Call'),
        actions: [
          if (kDebugMode)
            TextButton(
              onPressed: _loading ? null : _debugScheduleNow,
              child: const Text('Now', style: TextStyle(color: Colors.orange)),
            ),
        ],
      ),
      body: Column(
        children: [
          // Calendar
          TableCalendar(
            firstDay: now,
            lastDay: lastDay,
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
            onDaySelected: (sel, foc) => setState(() {
              _selectedDay = sel;
              _focusedDay = foc;
              _selectedSlot = null;
            }),
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
          ),
          const Divider(),
          // Time slots
          if (_selectedDay != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Align(alignment: Alignment.centerLeft, child: Text('Select a time', style: AppTextStyles.label)),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: slots.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (ctx, i) {
                  final slot = slots[i];
                  final past = _isPast(slot);
                  final selected = _selectedSlot == i;
                  return FilterChip(
                    label: Text(
                      '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 13,
                        color: past ? AppColors.grey400 : selected ? Colors.white : AppColors.grey900,
                      ),
                    ),
                    selected: selected,
                    onSelected: past ? null : (_) => setState(() => _selectedSlot = i),
                    backgroundColor: AppColors.grey100,
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    showCheckmark: false,
                  );
                },
              ),
            ),
          ],
          // Note field
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text('Note for trainer', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _noteController,
                  maxLength: 140,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Macros review, form check...',
                    counterText: '',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('${_noteController.text.length}/140', style: AppTextStyles.caption),
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: _loading ? null : _requestCall,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Request Call'),
                ),
              ],
            ),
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
