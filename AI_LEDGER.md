# AI Ledger

AI-native workflow evidence. All prompts, outputs, and commit references.

---

## Prompt #1

**Tool:** Claude Code  
**Intent:** Generate complete shared data models with Hive type adapters and Firestore serialization  
**Output snippet:**

```dart
@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String role;
  // ... factory fromFirestore, toFirestore, copyWith
}
```

**Commit:** `feat(shared): add data models with Hive adapters and Firestore serialization`

---

## Prompt #2

**Tool:** Claude Code  
**Intent:** Generate Firestore-backed ChatService with stream subscriptions, typing indicator, and read receipts  
**Output snippet:**

```dart
Future<void> setTyping(String chatId, String userId, bool isTyping) async {
  await _db.collection('chats').doc(chatId).set(
    {'typingBy': isTyping ? userId : null},
    SetOptions(merge: true),
  );
}
```

**Commit:** `feat(shared): add ChatService with typing indicator and read receipt support`

---

## Prompt #3

**Tool:** Claude Code  
**Intent:** Generate conflict-checking call scheduler with 30-min slot validation  
**Output snippet:**

```dart
Future<bool> _checkConflict(String trainerId, DateTime scheduledFor) async {
  final windowStart = scheduledFor.subtract(const Duration(minutes: 29));
  // Firestore query for overlapping approved slots
}
```

**Commit:** `feat(shared): add CallService with conflict detection and room lifecycle`

---

## Prompt #4

**Tool:** Claude Code  
**Intent:** Generate MessageCubit with Firestore stream + typing indicator + auto mark-read  
**Output snippet:**

```dart
class MessageCubit extends Cubit<MessageState> {
  void init() {
    _msgSub = chatService.messagesStream(chatId).listen(
      (msgs) { emit(MessageLoaded(msgs)); _markRead(); },
    );
  }
}
```

**Commit:** `feat(chat): add MessageCubit with stream subscription and auto read receipts`

---

## Prompt #5 — Debugging with AI

**Tool:** Claude Code  
**Error:** `hive_generator >=1.0.1 is incompatible with build_runner >=2.4.14` (version solve failure)  
**AI diagnosis:** Analyzer version conflict between hive_generator (needs analyzer <7.0.0) and build_runner (needs analyzer >=8.0.0). Solution: downgrade build_runner constraint to ^2.4.13  
**Fix applied:** Updated all three pubspec.yaml files  
**Commit:** `fix(deps): resolve hive_generator vs build_runner analyzer version conflict`

---

## Prompt #6

**Tool:** Claude Code  
**Intent:** Generate 100ms InCallScreen implementing HMSUpdateListener with peer tracking, video tiles, reconnect handler, and session log write on end  
**Output snippet:**

```dart
@override
void onReconnecting() {
  setState(() => _isReconnecting = true);
  logger.rtc('Reconnecting...');
}
@override
void onReconnected() {
  setState(() => _isReconnecting = false);
}
```

**Commit:** `feat(call): add InCallScreen with 100ms HMSUpdateListener and session log write`

---

## Prompt #7 — Debugging with AI

**Tool:** Claude Code  
**Error:** `There's no constant named 'roomEnded' in 'HMSRoomUpdate'` + missing `onHMSError`, `onRoleChangeRequest`  
**AI diagnosis:** `HMSRoomUpdate` has no `roomEnded` value — room termination is handled via `onRemovedFromRoom`. Also `onError` should be `onHMSError` in this SDK version.  
**Fix applied:** Renamed callbacks, moved room-end logic to `onRemovedFromRoom`  
**Commit:** `fix(call): correct HMSUpdateListener API — onHMSError, onRoleChangeRequest, onRemovedFromRoom`

---

## Prompt #8

**Tool:** Claude Code  
**Intent:** Generate TableCalendar-based ScheduleScreen with 30-min slot chips, past-time validation, and note field  
**Output snippet:**

```dart
List<DateTime> _slotsForDay(DateTime day) {
  var t = DateTime(day.year, day.month, day.day, 7, 0);
  while (t.isBefore(end)) {
    slots.add(t);
    t = t.add(const Duration(minutes: 30));
  }
}
```

**Commit:** `feat(schedule): add ScheduleScreen with slot picker and conflict validation`

---

## Prompt #9 — Refactor with AI

**Tool:** Claude Code  
**Before:** RadioListTile with deprecated `groupValue`/`onChanged` props (Flutter 3.32+)  
**After:** Custom `_TrainerTile` widget using `GestureDetector` + `AnimatedContainer` for selection state  
**Commit:** `refactor(auth): replace deprecated RadioListTile with custom animated trainer selector`

---

## Prompt #10

**Tool:** Claude Code  
**Intent:** Generate Node.js Express token server with JWT signing for 100ms, Management API room creation, and health endpoint  
**Output snippet:**

```js
const payload = {
  access_key: HMS_ACCESS_KEY,
  room_id: roomId || '',
  user_id: userId,
  role: role,
  type: 'app',
  version: 2,
};
const token = jwt.sign(payload, HMS_SECRET, { algorithm: 'HS256', expiresIn: '24h' });
```

**Commit:** `feat(token-server): add 100ms JWT token server with room creation endpoint`

---

## Prompt #11

**Tool:** Claude Code  
**Intent:** Generate structured AppLogger with circular 20-entry buffer and LogTag enum for DevPanel  
**Output snippet:**

```dart
void log(LogTag tag, String message) {
  _entries.insert(0, LogEntry(tag: tag, message: message, timestamp: DateTime.now()));
  if (_entries.length > _maxEntries) _entries.removeLast();
}
```

**Commit:** `feat(core): add AppLogger with tagged structured logging for DevPanel`

---

## Prompt #12 — Refactor with AI

**Tool:** Claude Code

**Intent:** Migrate from global service singletons + Cubit to Clean Architecture (domain/data/presentation), full Bloc with sealed Event+State, and constructor injection via RepositoryProvider

**Output snippet:**

```dart
// Before (global singleton)
authService.getCurrentUserId();

// After (constructor injection)
context.read<AuthRepository>().getCurrentUserId();
```

**Commit:** `refactor(arch): clean architecture — entities, domain repos, full Bloc, constructor injection`

---

## Prompt #13 — Debugging with AI

**Tool:** Claude Code

**Error:** `hive_generator >=1.0.1 is incompatible with bloc_test >=8.0.0` (analyzer version conflict in app pubspec)

**AI diagnosis:** `hive_generator` needs `analyzer <7.0.0`; `bloc_test` needs `analyzer >=8.0.0`. Apps don't define Hive models — remove `hive_generator` from app-level `pubspec.yaml`, keep only in `shared/`.

**Fix applied:** Removed `hive_generator` + `build_runner` from both app pubspecs

**Commit:** `fix(deps): remove hive_generator from app pubspecs — only needed in shared/`

---

## Prompt #14

**Tool:** Claude Code

**Intent:** Generate 5 domain entity classes (pure Dart, no Hive/Firestore) as the clean architecture domain layer

**Output snippet:**

```dart
class CallRequestEntity {
  bool get canJoinNow {
    final diff = scheduledFor.difference(DateTime.now()).inMinutes;
    return isApproved && diff <= 10 && diff >= -60;
  }
}
```

**Commit:** `feat(shared): add domain entities — pure Dart, no framework deps`

---

## Prompt #15 — Refactor with AI

**Tool:** Claude Code

**Before:** `MessageCubit.init()` + manual `StreamSubscription` management

**After:** `MessageBloc` with `emit.forEach` — Firestore stream auto-cancels on Bloc close

**Output snippet:**

```dart
await emit.forEach(
  _chatRepo.messagesStream(e.chatId),
  onData: (msgs) => MessageLoaded(msgs),
  onError: (_, __) => MessageError('Failed to load messages'),
);
```

**Commit:** `refactor(chat): MessageCubit → MessageBloc with emit.forEach`

---

## Prompt #16

**Tool:** Claude Code

**Intent:** Generate centralized constants files replacing duplicated theme constants

**Output snippet:**

```dart
abstract final class AppRoutes {
  static const chatDetail = '/chat/:chatId';
  static String chatDetailPath(String chatId) => '/chat/$chatId';
}

abstract final class AppStrings {
  static const emptyChat = 'No messages yet. Start the conversation.';
  static String callApproved(String dt) => 'Call approved for $dt.';
}
```

**Commit:** `feat(core): add AppRoutes, AppStrings, AppColors, AppSpacing, AppTextStyles constants`

---

## Prompt #17 — Debugging with AI

**Tool:** Claude Code

**Error:** `Navigator operation requested with a context that does not include a Navigator` — DevPanel `showModalBottomSheet` called from `MaterialApp.router`'s `builder`, which runs above the Navigator.

**AI diagnosis:** `builder` in `MaterialApp.router` executes before GoRouter's Navigator is mounted — no Navigator in that context. Fix: attach `GlobalKey<NavigatorState>` to GoRouter's `navigatorKey`, pass key reference down to `DevPanelOverlay`, use `key.currentContext` instead of the builder context.

**Fix applied:** Converted `GuruApp` and `TrainerApp` from `StatelessWidget` to `StatefulWidget`; moved `GoRouter` and `GlobalKey<NavigatorState>` into `State.initState()` to prevent recreation on rebuild; passed key to `DevPanelOverlay` and `_DevPanelButton`.

**Output snippet:**

```dart
class _GuruAppState extends State<GuruApp> {
  final _navKey = GlobalKey<NavigatorState>();
  late final GoRouter _router;
  @override
  void initState() {
    super.initState();
    _router = buildAppRouter(widget.authRepo, navigatorKey: _navKey);
  }
  // builder: DevPanelOverlay(navigatorKey: _navKey, child: child!)
}
```

**Commit:** `fix(core): resolve Navigator context error in DevPanel — GlobalKey passed through GoRouter`

---

## Prompt #18 — Debugging with AI

**Tool:** Claude Code

**Error:** Firestore streams returning empty lists — chat list and call requests not appearing despite data existing in Firestore.

**AI diagnosis:** Firestore requires composite indexes for compound queries (`where` + `orderBy` on different fields). Without the index, the SDK silently errors and `snap.data ?? []` returns empty. Fix: remove `orderBy` from all compound queries; sort in Dart instead.

**Fix applied:** Removed `orderBy` from `chatListStream`, `pendingRequestsStream`, `memberRequestsStream`. Applied `list.sort(...)` in Dart after mapping. Also simplified `_hasConflict` to fetch approved requests and filter date range in Dart.

**Output snippet:**

```dart
Stream<List<CallRequestEntity>> pendingRequestsStream(String trainerId) =>
    db.collection(_reqCol)
        .where('trainerId', isEqualTo: trainerId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) {
          final list = s.docs.map((d) => CallRequestModel.fromFirestore(d.data())).toList();
          list.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
          return list;
        });
```

**Commit:** `fix(data): remove compound orderBy queries — sort in Dart to avoid Firestore index requirement`

---

## Prompt #19 — Debugging with AI

**Tool:** Claude Code

**Error:** Approve button showed generic "Approval failed" — could not determine whether room creation or Firestore write was failing.

**AI diagnosis:** Single try-catch wrapped both steps; any failure produced same message. Fix: split into two granular try-catch blocks — one for `createHmsRoom`, one for `approveRequest` — each showing a distinct error message. Also extracted `callRepo`/`chatRepo` before async gaps to satisfy `use_build_context_synchronously` linter.

**Output snippet:**

```dart
try {
  roomId = await callRepo.createHmsRoom('wtf-${widget.request.id.substring(0, 8)}');
} catch (e) {
  if (mounted) ErrorSnackbar.show(context, 'Room creation failed: ...');
  return;
}
try {
  await callRepo.approveRequest(requestId: widget.request.id, hmsRoomId: roomId);
} catch (e) {
  if (mounted) ErrorSnackbar.show(context, 'Failed to save approval: ...');
  return;
}
```

**Commit:** `fix(requests): granular error handling in approve flow — pinpoint room vs Firestore failure`

---

## Prompt #20

**Tool:** Claude Code

**Intent:** Add Jitsi as default RTC SDK switchable via `RTC_SDK` env var, keeping 100ms fully wired as alternative. Reason: 100ms free tier requires credit card which was unavailable.

**Output snippet:**

```dart
Future<void> _joinJitsi() async {
  final jitsi = JitsiMeet();
  final options = JitsiMeetConferenceOptions(
    serverURL: 'https://meet.jit.si',
    room: _roomMeta!.hmsRoomId,
    userInfo: JitsiMeetUserInfo(displayName: _currentUser!.name),
  );
  await jitsi.join(options, JitsiMeetEventListener(
    conferenceTerminated: (url, error) => _writeJitsiSessionLog(DateTime.now()),
  ));
}
```

**Decision documented in:** `DECISIONS.md` ADR-6, `ARCHITECTURE.md` RTC Call Flow section.

**Commit:** `feat(call): add Jitsi as default RTC SDK — switchable via RTC_SDK env var, 100ms preserved`
