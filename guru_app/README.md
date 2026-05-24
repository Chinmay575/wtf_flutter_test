# Guru App — WTF Gyms (Member)

Flutter app for gym members (persona: DK). Part of the WTF Flutter Engineer Assessment.

## Features

- **Auth:** First-run onboarding (2 slides) → create DK profile → pick trainer → auto-assign Aarav
- **Chat:** Real-time chat with trainer — typing indicator, read receipts, system messages, unread badge
- **Schedule:** Calendar + 30-min slot chips → request call with note (max 140 chars)
- **My Requests:** Live status stream — pending / approved / declined
- **Video Call:** Pre-join device check → Jitsi call (or 100ms if configured) → post-call rating
- **Sessions:** Session log list with date, duration, rating; filter chips (All / Last 7 days / This Month)

## Run

```bash
cd guru_app
cp .env.example .env
# Set TOKEN_SERVER_URL to your token server (only needed if RTC_SDK=100ms)
flutter pub get
flutter run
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
