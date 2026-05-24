import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/dev_panel.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/call/data/repositories/call_repository_impl.dart';
import 'features/call/domain/repositories/call_repository.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/sessions/data/repositories/session_repository_impl.dart';
import 'features/sessions/domain/repositories/session_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  await Hive.initFlutter();
  registerHiveAdapters();
  await Hive.openBox<String>('auth');
  await Firebase.initializeApp();

  final db             = FirebaseFirestore.instance;
  final tokenServerUrl = dotenv.get('TOKEN_SERVER_URL', fallback: 'http://10.0.2.2:3000');
  final rtcSdk         = dotenv.get('RTC_SDK', fallback: 'jitsi');

  final AuthRepository    authRepo    = AuthRepositoryImpl(AuthDatasource(db: db));
  final ChatRepository    chatRepo    = ChatRepositoryImpl(ChatDatasource(db: db));
  final CallRepository    callRepo    = CallRepositoryImpl(CallDatasource(db: db, tokenServerUrl: tokenServerUrl, rtcSdk: rtcSdk));
  final SessionRepository sessionRepo = SessionRepositoryImpl(SessionDatasource(db: db));

  await authRepo.seedInitialData();

  runApp(GuruApp(
    authRepo:    authRepo,
    chatRepo:    chatRepo,
    callRepo:    callRepo,
    sessionRepo: sessionRepo,
  ));
}

class GuruApp extends StatefulWidget {
  final AuthRepository    authRepo;
  final ChatRepository    chatRepo;
  final CallRepository    callRepo;
  final SessionRepository sessionRepo;

  const GuruApp({
    super.key,
    required this.authRepo,
    required this.chatRepo,
    required this.callRepo,
    required this.sessionRepo,
  });

  @override
  State<GuruApp> createState() => _GuruAppState();
}

class _GuruAppState extends State<GuruApp> {
  final _navKey = GlobalKey<NavigatorState>();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildAppRouter(widget.authRepo, navigatorKey: _navKey);
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: widget.authRepo),
        RepositoryProvider<ChatRepository>.value(value: widget.chatRepo),
        RepositoryProvider<CallRepository>.value(value: widget.callRepo),
        RepositoryProvider<SessionRepository>.value(value: widget.sessionRepo),
      ],
      child: MaterialApp.router(
        title: 'Guru — WTF Gyms',
        theme: guruAppTheme(),
        routerConfig: router,
        builder: (ctx, child) => DevPanelOverlay(navigatorKey: _navKey, child: child!),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
