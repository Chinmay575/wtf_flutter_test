# Trainer App — WTF Gyms (Trainer)

Flutter app for trainers (persona: Aarav). Part of the WTF Flutter Engineer Assessment.

## Features

- **Auth:** Mock login → home with 4 tiles: Members, Chats, Requests, Sessions
- **Members:** CRM list of assigned gym members
- **Chat:** Real-time chat with members — typing indicator, read receipts, unread badge
- **Requests:** Pending call requests from members — Approve (creates room) / Decline (reason modal)
- **Video Call:** Pre-join device check → Jitsi call (or 100ms if configured) → end room → session log
- **Sessions:** Session log list with trainer notes; filter chips (All / Last 7 days / This Month)

## Run

```bash
cd trainer_app
cp .env.example .env
# Set TOKEN_SERVER_URL to your token server (only needed if RTC_SDK=100ms)
flutter pub get
flutter run --device-id <second_device_or_emulator>
```

## Environment

```env
TOKEN_SERVER_URL=http://10.0.2.2:3000   # emulator; use LAN IP for physical device
RTC_SDK=jitsi                            # or '100ms' if you have HMS credentials
HMS_ACCESS_KEY=...                       # only if RTC_SDK=100ms
HMS_SECRET=...                           # only if RTC_SDK=100ms
```

## State Management

Full Bloc pattern — separate `*_event.dart` / `*_state.dart` / `*_bloc.dart` per feature. See `DECISIONS.md` ADR-1.
