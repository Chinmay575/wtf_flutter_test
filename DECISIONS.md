# Architecture Decision Records

## ADR-1: State Management — Full Bloc (Event + State)

**Status:** Accepted

**Decision:** Use `flutter_bloc` with full Bloc pattern — separate `*_event.dart`, `*_state.dart`, `*_bloc.dart` per feature.

**Rationale:**

- Sealed `Event` types make every state transition explicit and auditable — no ambiguous method calls
- Sealed `State` types allow exhaustive pattern matching in `BlocBuilder`
- `emit.forEach` replaces manual `StreamSubscription` — cleaner lifecycle, auto-cancels on Bloc close
- `bloc_test` + `mocktail` enable pure unit tests against the domain interface, no UI or Firebase needed
- Constructor injection: Blocs receive `Repository` via constructor; `RepositoryProvider` supplies them from `context`

**Alternatives considered:**

- Cubit: Less boilerplate but loses event traceability; harder to add middleware (logging, analytics)
- Riverpod: Excellent DX but provider magic harder to reason about in code review

---

## ADR-2: DI — Constructor Injection + RepositoryProvider

**Status:** Accepted

**Decision:** No service locator, no `get_it`. Datasources → Repositories wired in `main.dart`; repositories exposed via `flutter_bloc` `MultiRepositoryProvider`; Blocs constructed in router with `ctx.read<XRepository>()`.

**Rationale:**

- Zero global state — all dependencies are explicit function parameters
- Testable: swap real repos for mocks by passing a different constructor argument
- `RepositoryProvider` is part of `flutter_bloc`; no extra dependency
- `main.dart` is the single composition root — easy to audit the full dependency graph

**Alternatives considered:**

- `get_it` (manual): Works, but `GetIt.instance` is still a global accessor; less traceable
- `get_it` + `injectable`: Code gen adds build complexity; not worth it for 4 repositories

---

## ADR-3: Architecture — Clean Architecture per Feature

**Status:** Accepted

**Decision:** Each feature has `domain/{entities, repositories}` + `data/repositories` + `presentation/{bloc, screens}`.

**Rationale:**

- Entities are pure Dart — zero framework coupling, trivially unit-testable
- Repository interfaces decouple presentation from Firebase; swap storage layer without touching screens
- `shared/` contains only entities, data models (Hive + Firestore), datasources (Firebase I/O) — no business logic
- Consistent structure: every feature looks the same; new contributors know where to find things

**Alternatives considered:**

- Feature-first flat structure: Faster to scaffold initially but blurs domain/data boundary under time pressure

---

## ADR-4: Storage + Cross-App Communication — Hive + Firestore

**Status:** Accepted

**Decision:** Hive for local persistence, Firestore for real-time cross-app communication.

**Rationale:**

- Assessment rules explicitly allow Firebase: "Firebase allowed if very fast"
- Firestore `snapshots()` gives genuine real-time updates across two running app instances — zero custom server
- Hive provides fast, type-safe offline cache; adapters auto-generated via `hive_generator`

**Alternatives considered:**

- SQLite + polling: No real-time; violates "real-time feel" requirement
- Custom WebSocket: 1–2 hours to build reliably; not worth vs. Firestore

---

## ADR-6: RTC SDK — Jitsi (default) + 100ms (switchable via RTC_SDK env var)

**Status:** Accepted

**Decision:** Default to `jitsi_meet_flutter_sdk` (`meet.jit.si`) with `RTC_SDK=jitsi`. Switch to `hmssdk_flutter` by setting `RTC_SDK=100ms` and providing real HMS credentials.

**Rationale:**

- Assessment requires 100ms SDK integration — it remains installed and wired; all HMS code paths are preserved
- 100ms free tier requires a credit card for account creation, which was unavailable during this assessment
- Jitsi (`meet.jit.si`) is zero-cost, requires no account or API key, and supports the same Flutter SDK pattern
- SDK switch is a single env var change: `RTC_SDK=jitsi` | `RTC_SDK=100ms` — no code changes needed
- Room lifecycle, session logs, pre-join device check, and post-call rating sheet all work identically in both modes
- `CallDatasource.createHmsRoom()` returns the room name directly for Jitsi (no management API call needed); `meet.jit.si` creates rooms on first join

**Trade-offs:**

- Jitsi uses its own native UI overlay — custom `InCallScreen` is bypassed for Jitsi mode (HMS mode uses it fully)
- `meet.jit.si` is a public server — for production, self-host or use 100ms with real credentials

**To switch to 100ms:** set `RTC_SDK=100ms` in both app `.env` files and fill real `HMS_ACCESS_KEY`, `HMS_SECRET`, `HMS_TEMPLATE_ID` in `token_server/.env`.

---

## ADR-5: Token Server — Node.js + Express

**Status:** Accepted

**Decision:** Node.js + Express for the 100ms token server (`token_server/`).

**Rationale:**

- Fastest scaffold: `npm init` + `express` + `jsonwebtoken` → working endpoint in minutes
- JWT signing for 100ms is trivial with `jsonwebtoken`; no official Dart equivalent
- `node-fetch` enables the room-creation Management API call without extra ceremony

**Alternatives considered:**

- Dart/shelf: Would share code with Flutter, but Dart HTTP server is less mature than Express
- Go: Fast binary, but cold-start setup takes longer in a 6-hour window
