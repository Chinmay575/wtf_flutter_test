abstract final class AppStrings {
  // Spec-required exact copy
  static const emptyChat    = 'No messages yet. Start the conversation.';
  static const requestSent  = 'Call requested. Waiting for trainer approval.';
  static const joinPrompt   = 'Ready to join? Check mic and camera.';
  static const sessionEnded = 'Session saved to your logs.';
  static const noSessions   = 'Schedule your first call';

  // Dynamic copy
  static String callApproved(String dt) => 'Call approved for $dt.';
  static String callDeclined(String reason) => 'Call request declined. Reason: $reason.';

  // Quick replies
  static const List<String> quickReplies = ['Got it 👍', 'Can we talk at 6?', 'Share plan?'];

  // App
  static const appName      = 'Guru — WTF Gyms';
  static const roleLabel    = 'Member';

  // Navigation / labels
  static const titleHome      = 'Home';
  static const titleChats     = 'Chats';
  static const titleSchedule  = 'Schedule a Call';
  static const titleRequests  = 'My Requests';
  static const titleSessions  = 'My Sessions';

  // Filters
  static const filterAll       = 'All';
  static const filterLast7     = 'Last 7 days';
  static const filterThisMonth = 'This Month';

  // Errors / empty states
  static const errorGeneric    = 'Something went wrong. Please try again.';
  static const emptyChats      = 'Say hi';
  static const sayHi           = 'Say hi';
}
