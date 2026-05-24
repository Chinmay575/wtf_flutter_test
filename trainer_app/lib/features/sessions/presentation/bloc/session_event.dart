sealed class SessionEvent {}

class SessionStarted extends SessionEvent {
  final String userId;
  final String filterField;
  SessionStarted({required this.userId, required this.filterField});
}
class SessionFilterChanged extends SessionEvent {
  final DateTime? from;
  final DateTime? to;
  SessionFilterChanged({this.from, this.to});
}
class SessionRatingSubmitted extends SessionEvent {
  final String sessionId;
  final int rating;
  final String? notes;
  SessionRatingSubmitted({required this.sessionId, required this.rating, this.notes});
}
