abstract final class AppRoutes {
  static const onboarding    = '/onboarding';
  static const createProfile = '/create-profile';
  static const home          = '/home';
  static const chat          = '/chat';
  static const chatDetail    = '/chat/:chatId';
  static const schedule      = '/schedule';
  static const myRequests    = '/my-requests';
  static const preJoin       = '/pre-join/:requestId';
  static const inCall        = '/in-call/:roomId';
  static const sessions      = '/sessions';

  // Helpers to build parameterised paths
  static String chatDetailPath(String chatId) => '/chat/$chatId';
  static String preJoinPath(String requestId) => '/pre-join/$requestId';
  static String inCallPath(String roomId)     => '/in-call/$roomId';
}
