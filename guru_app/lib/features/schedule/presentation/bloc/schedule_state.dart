import 'package:shared/shared.dart';

sealed class ScheduleState {}

class ScheduleInitial  extends ScheduleState {}
class ScheduleLoading  extends ScheduleState {}
class ScheduleLoaded   extends ScheduleState {
  final List<CallRequestEntity> requests;
  ScheduleLoaded(this.requests);
}
class ScheduleRequestSuccess extends ScheduleState {}
class ScheduleError extends ScheduleState {
  final String message;
  ScheduleError(this.message);
}
