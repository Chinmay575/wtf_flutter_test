# Architecture

## Clean Architecture Layer Diagram

```html
┌─────────────────────────────────────────────────────────────┐
│                  Presentation Layer                          │
│  features/*/presentation/                                   │
│    bloc/  {event, state, bloc} — full Bloc pattern          │
│    screens/ — BlocBuilder/BlocListener, context.read<Repo>  │
│  core/                                                      │
│    constants/  app_colors, app_strings, app_spacing,        │
│                app_text_styles, app_routes                  │
│    router/     AppRoutes + GoRouter + BlocProvider wiring   │
│    theme/      references core/constants only               │
│    widgets/    dev_panel, error_snackbar, empty_state       │
└──────────────────────┬──────────────────────────────────────┘
                       │  depends on
┌──────────────────────▼──────────────────────────────────────┐
│                   Domain Layer                               │
│  features/*/domain/                                         │
│    entities/   pure Dart — no Hive/Firebase deps            │
│    repositories/  abstract interfaces                       │
└──────────────────────┬──────────────────────────────────────┘
                       │  implemented by
┌──────────────────────▼──────────────────────────────────────┐
│                    Data Layer                                │
│  features/*/data/repositories/  impl wraps datasource      │
│  shared/data/                                               │
│    models/       Hive + Firestore models; extend entities   │
│    datasources/  Firebase I/O — no business logic           │
└──────────────────────┬──────────────────────────────────────┘
                       │  uses
          ┌────────────┴────────────┐
          ▼                         ▼
    Firebase Firestore           Hive (local)
    (real-time streams)          (offline cache)
```

## DI: Constructor Injection

No global singletons, no service locator, no get_it.

```dart
// main.dart — wire all dependencies
final authDs    = AuthDatasource(db: FirebaseFirestore.instance);
final authRepo  = AuthRepositoryImpl(authDs);

runApp(GuruApp(authRepo: authRepo, chatRepo: ..., callRepo: ..., sessionRepo: ...));

// GuruApp — expose via flutter_bloc RepositoryProvider
MultiRepositoryProvider(
  providers: [RepositoryProvider<AuthRepository>.value(value: authRepo), ...],
  child: MaterialApp.router(...),
)

// Router — create Bloc with repo from context
BlocProvider(
  create: (ctx) => MessageBloc(chatRepo: ctx.read<ChatRepository>(), ...)
      ..add(MessageStarted(chatId, peerId)),
  child: ConversationScreen(...),
)
```

## State Management — Full Bloc

Separate files per feature: `*_event.dart`, `*_state.dart`, `*_bloc.dart`.

```dart
// Sealed event + state
sealed class MessageEvent {}
class MessageStarted       extends MessageEvent { final String chatId; final String peerId; }
class MessageSendRequested extends MessageEvent { final String text; }
class MessageTypingStarted extends MessageEvent {}

sealed class MessageState {}
class MessageLoading extends MessageState {}
class MessageLoaded  extends MessageState { final List<MessageEntity> messages; final bool peerTyping; }
class MessageError   extends MessageState { final String message; }

// Bloc uses emit.forEach — no manual StreamSubscription
class MessageBloc extends Bloc<MessageEvent, MessageState> {
  FutureOr<void> _onStarted(MessageStarted e, Emitter<MessageState> emit) async {
    emit(MessageLoading());
    await emit.forEach(
      _chatRepo.messagesStream(e.chatId),
      onData: (msgs) => MessageLoaded(msgs),
    );
  }
}
```

## Constants — Single Source of Truth

```html
core/constants/
  app_colors.dart       # all Color values
  app_strings.dart      # all UI copy (spec-required + app labels)
  app_text_styles.dart  # all TextStyle constants
  app_spacing.dart      # 8pt grid spacing doubles
  app_routes.dart       # all route paths + builder helpers
```

No string literals in screens — all use `AppRoutes.*` and `AppStrings.*`.

## shared/ Structure

```html
shared/lib/
  domain/entities/     pure Dart — UserEntity, MessageEntity, CallRequestEntity, ...
  data/models/         Hive + Firestore — UserModel extends UserEntity, ...
  data/datasources/    Firebase I/O — AuthDatasource, ChatDatasource, ...
  utils/               AppLogger (tagged, 20-entry buffer), registerHiveAdapters
```

## Firestore Schema

```html
users/{userId}
  id, role, name, email, avatarUrl?, assignedTrainerId?

chats/{chatId}
  chatId, participants[], lastMessage, lastMessageAt, unreadBy?, typingBy?

chats/{chatId}/messages/{msgId}
  id, chatId, senderId, receiverId, text, createdAt, status, isSystemMessage

call_requests/{requestId}
  id, memberId, trainerId, requestedAt, scheduledFor, note,
  status (pending|approved|declined|cancelled), declineReason?, roomMetaId?

room_meta/{roomMetaId}
  id, callRequestId, hmsRoomId, hmsRoleMember, hmsRoleTrainer

session_logs/{sessionId}
  id, memberId, trainerId, startedAt, endedAt, durationSec,
  rating?, trainerNotes?, memberNotes?, callRequestId?
```

## RTC Call Flow

SDK is selected via `RTC_SDK` env var in each app's `.env`. Default: `jitsi`.

### Jitsi Mode (RTC_SDK=jitsi) — default, no credentials needed

```text
Trainer approves request
  → createHmsRoom() returns room name directly (no HTTP call)
  → hmsRoomId stored in Firestore as Jitsi room name

Member/Trainer taps "Join Call"
  → PreJoinScreen loads room name from Firestore
  → JitsiMeet().join(room: hmsRoomId, server: meet.jit.si)
  → Jitsi native overlay launches (no custom InCallScreen)
  → conferenceTerminated callback → session log written → navigate to sessions
```

**Why Jitsi as default:** 100ms free tier requires credit card for account creation, which was unavailable during this assessment. Jitsi is zero-cost, no account, no API key. 100ms SDK remains installed and fully wired — switch by changing one env var. See ADR-6.

### 100ms Mode (RTC_SDK=100ms) — requires HMS credentials

```text
Member                    Token Server              100ms Cloud
  │── POST /room ────────▶│── POST rooms API ──────▶│
  │◀─ { roomId } ─────────│◀─ { id } ───────────────│
  │── GET /token?role=member ▶│                      │
  │◀─ { token } ──────────│                          │
  │── HMSSDK.join(token) ───────────────────────────▶│
  │◀─ onJoin → InCallScreen renders ────────────────│

Trainer (same flow, role=host; can call endRoom)
```

## Security

- `.env` files hold credentials — never committed (`.gitignore`)
- `AppLogger` masks env var values in DevPanel display
- Token server reads credentials from `process.env` only
- Firestore: dev = open rules; prod = scope to authenticated users
