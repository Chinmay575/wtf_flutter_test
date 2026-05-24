abstract final class AppRoutes {
  static const login    = '/login';
  static const home     = '/home';
  static const members  = '/members';
  static const chat     = '/chat';
  static const chatDetail  = '/chat/:chatId';
  static const requests = '/requests';
  static const preJoin  = '/pre-join/:requestId';
  static const inCall   = '/in-call/:roomId';
  static const sessions = '/sessions';

  // Helpers
  static String chatDetailPath(String chatId)  => '/chat/$chatId';
  static String preJoinPath(String requestId)  => '/pre-join/$requestId';
  static String inCallPath(String roomId)      => '/in-call/$roomId';
}
