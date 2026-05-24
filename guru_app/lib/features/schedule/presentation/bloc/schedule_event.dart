sealed class ScheduleEvent {}

class ScheduleStarted extends ScheduleEvent { final String memberId; ScheduleStarted(this.memberId); }
class ScheduleRequestsLoaded extends ScheduleEvent {}
class ScheduleCallRequested extends ScheduleEvent {
  final String memberId;
  final String trainerId;
  final DateTime scheduledFor;
  final String note;
  ScheduleCallRequested({required this.memberId, required this.trainerId, required this.scheduledFor, required this.note});
}
