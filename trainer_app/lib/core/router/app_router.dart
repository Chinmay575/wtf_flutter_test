import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/home_screen.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_list/chat_list_bloc.dart';
import '../../features/chat/presentation/bloc/chat_list/chat_list_event.dart';
import '../../features/chat/presentation/bloc/message/message_bloc.dart';
import '../../features/chat/presentation/bloc/message/message_event.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/conversation_screen.dart';
import '../../features/call/domain/repositories/call_repository.dart';
import '../../features/call/presentation/screens/pre_join_screen.dart';
import '../../features/call/presentation/screens/in_call_screen.dart';
import '../../features/requests/presentation/bloc/requests_bloc.dart';
import '../../features/requests/presentation/bloc/requests_event.dart';
import '../../features/requests/presentation/screens/requests_screen.dart';
import '../../features/sessions/domain/repositories/session_repository.dart';
import '../../features/sessions/presentation/bloc/session_bloc.dart';
import '../../features/sessions/presentation/bloc/session_event.dart';
import '../../features/sessions/presentation/screens/sessions_screen.dart';
import '../../features/members/presentation/screens/members_screen.dart';

GoRouter buildAppRouter(AuthRepository authRepo, {GlobalKey<NavigatorState>? navigatorKey}) => GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: AppRoutes.login,
  redirect: (ctx, state) {
    final loggedIn = authRepo.isLoggedIn;
    if (loggedIn && state.matchedLocation == AppRoutes.login) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(path: AppRoutes.login,
        builder: (ctx, _) => BlocProvider(
          create: (_) => AuthBloc(authRepo: ctx.read<AuthRepository>()),
          child: const LoginScreen(),
        )),
    GoRoute(path: AppRoutes.home,
        builder: (ctx, _) => BlocProvider(
          create: (_) => AuthBloc(authRepo: ctx.read<AuthRepository>())..add(AuthCheckStarted()),
          child: const HomeScreen(),
        )),
    GoRoute(path: AppRoutes.members,
        builder: (_, __) => const MembersScreen()),
    GoRoute(path: AppRoutes.chat,
        builder: (ctx, _) => BlocProvider(
          create: (_) => ChatListBloc(chatRepo: ctx.read<ChatRepository>())
              ..add(ChatListStarted(ctx.read<AuthRepository>().getCurrentUserId() ?? '')),
          child: const ChatListScreen(),
        )),
    GoRoute(
      path: AppRoutes.chatDetail,
      builder: (ctx, state) {
        final chatId = state.pathParameters['chatId']!;
        final extra  = state.extra as Map<String, dynamic>?;
        final uid    = ctx.read<AuthRepository>().getCurrentUserId() ?? '';
        return BlocProvider(
          create: (_) => MessageBloc(chatRepo: ctx.read<ChatRepository>(), currentUserId: uid)
              ..add(MessageStarted(chatId, extra?['otherUserId'] as String? ?? '')),
          child: ConversationScreen(
            chatId: chatId,
            otherUserName: extra?['otherUserName'] as String? ?? 'Member',
            otherUserId: extra?['otherUserId'] as String? ?? '',
          ),
        );
      },
    ),
    GoRoute(path: AppRoutes.requests,
        builder: (ctx, _) => BlocProvider(
          create: (_) => RequestsBloc(
            callRepo: ctx.read<CallRepository>(),
            chatRepo: ctx.read<ChatRepository>(),
          )..add(RequestsStarted(ctx.read<AuthRepository>().getCurrentUserId() ?? '')),
          child: const RequestsScreen(),
        )),
    GoRoute(
      path: AppRoutes.preJoin,
      builder: (ctx, state) => PreJoinScreen(
        requestId: state.pathParameters['requestId']!,
        callRepo: ctx.read<CallRepository>(),
        authRepo: ctx.read<AuthRepository>(),
        sessionRepo: ctx.read<SessionRepository>(),
      ),
    ),
    GoRoute(
      path: AppRoutes.inCall,
      builder: (ctx, state) {
        final extra = state.extra as Map<String, dynamic>;
        return InCallScreen(
          roomId: state.pathParameters['roomId']!,
          token: extra['token'] as String,
          userName: extra['userName'] as String,
          role: extra['role'] as String,
          callRequestId: extra['callRequestId'] as String?,
          sessionRepo: ctx.read<SessionRepository>(),
          authRepo: ctx.read<AuthRepository>(),
        );
      },
    ),
    GoRoute(path: AppRoutes.sessions,
        builder: (ctx, _) => BlocProvider(
          create: (_) => SessionBloc(sessionRepo: ctx.read<SessionRepository>())
              ..add(SessionStarted(
                userId: ctx.read<AuthRepository>().getCurrentUserId() ?? '',
                filterField: 'trainerId',
              )),
          child: const SessionsScreen(),
        )),
  ],
);
