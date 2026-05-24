# WTF Flutter Engineer Assessment

Guru ↔ Trainer Chat + Video Call System.

Two Flutter apps sharing a common `shared/` package, backed by Firestore for real-time cross-app communication.

## Quick Start

### 1. Firebase Setup
- Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
- Enable Firestore (Native mode)
- Download `google-services.json` → place in `guru_app/android/app/` and `trainer_app/android/app/`
- Firestore rules (dev): `allow read, write: if true`

### 2. Guru App (Member — DK)
```bash
cd guru_app
cp .env.example .env
flutter pub get
flutter run
```

### 3. Trainer App (Aarav)
```bash
cd trainer_app
cp .env.example .env
flutter pub get
flutter run --device-id <second_device_or_emulator>
```

### 4. Token Server (only needed if RTC_SDK=100ms)

```bash
cd token_server
npm install
cp .env.example .env   # Fill HMS credentials + set RTC_SDK=100ms in app .env files
npm start              # Runs on http://localhost:3000
```

## Environment Variables (both app .env files)

| Key | Description | Default |
| --- | ----------- | ------- |
| `TOKEN_SERVER_URL` | Token server URL (`http://10.0.2.2:3000` emulator, `http://<LAN_IP>:3000` physical device) | `http://10.0.2.2:3000` |
| `RTC_SDK` | RTC backend: `jitsi` (no account needed) or `100ms` (requires HMS credentials) | `jitsi` |
| `HMS_ACCESS_KEY` | 100ms Access Key — only needed if `RTC_SDK=100ms` | — |
| `HMS_SECRET` | 100ms Secret — only needed if `RTC_SDK=100ms` | — |

## RTC SDK

**Default: Jitsi** (`RTC_SDK=jitsi`) — zero setup, no account, no API key. Uses `meet.jit.si`.

**Switch to 100ms:** Set `RTC_SDK=100ms` in both app `.env` files, fill credentials in `token_server/.env`, run token server. See `DECISIONS.md` ADR-6.

> **Note:** 100ms SDK is installed and fully wired in both apps. Jitsi is the default because the 100ms free tier requires a credit card, which was unavailable during this assessment. Both code paths are preserved — one env var switches between them.

## Project Structure

```
wtf_flutter_test/
├── README.md
├── AI_LEDGER.md       # AI-native workflow evidence (required by spec)
├── ARCHITECTURE.md    # Layer diagram, Firestore schema, call flow
├── DECISIONS.md       # ADRs: state mgmt, storage, RTC SDK choice
├── token_server/      # Node.js Express — JWT tokens + 100ms room creation
├── shared/            # Dart package: entities, models, datasources, utils
├── guru_app/          # Guru (Member — DK) Flutter app
└── trainer_app/       # Trainer (Aarav) Flutter app
```

## Manual Test Flow (9-step spec)

1. Launch **Trainer App** → login as Aarav (seeded)
2. Launch **Guru App** → onboard DK → pick Aarav as trainer
3. DK sends "Hi Coach" → Trainer sees unread badge → opens chat → replies → typing indicator visible
4. DK schedules call → picks slot → adds note "Macros review" → **Request Call**
5. Trainer **Approves** → DK sees system message "Call approved for..." + Upcoming Call card
6. Both tap **Join Call** → PreJoin device check → **Join** → Jitsi call starts (`meet.jit.si`)
7. Trainer toggles mute/video → visible on both sides
8. End call → session log written → DK rates 5★ + note → Trainer adds notes
9. Both open **Sessions** → latest on top with rating + duration
