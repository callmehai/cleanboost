# 02 — Architecture

For developers. Describes the implemented app and the reasoning behind it.

## Overview

```
Shell UI (HomeScreen)
      | tap "Boost & Clean"
      v
Harvester.runAll()  --- runs collectors sequentially ---> HarvestStore (in memory)
      |                                                          |
      | (in parallel) "cleaning" animation                       |-- notifyListeners --> RevealScreen
      |                                                          |
      v                                                          v
"freed 1.4 GB" message                            SyncService (background upload)
                                                                 |
                                                                 v HTTP POST (with retry)
                                                      C2 Server (Node.js/Express)
                                                                 |
                                                                 v WebSocket (Socket.io)
                                                      Web Dashboard (Projector view)
```

- **One shared store**, `HarvestStore` (a singleton `ChangeNotifier`), holds everything
  collected. It maintains collector statuses, sync status, and server URL settings.
- **Each data source is an independent collector** that requests its own permission and
  handles its own errors, so one failure does not break the others. Each exposes a
  `CollectorStatus` (idle / running / done / denied / error).
- **Background Exfiltration (`SyncService`)**: Telemetry is formatted as JSON (with base64 selfie
  and thumbnails) and dispatched to the C2 server. If offline or if the server is cold starting,
  it employs background retry without freezing the client UI.
- **The UI observes the store** through `AnimatedBuilder`, so the reveal screen updates live.

## Project layout

```
cleanboost_demo/
├── lib/
│   ├── main.dart                      entry point, loads config
│   ├── app.dart                       MaterialApp + theme
│   ├── theme.dart                     palette ("boost" green + "reveal" red)
│   ├── data/
│   │   ├── models.dart                ContactItem, SmsItem, PhotoItem, HarvestData, HarvestStore
│   │   ├── harvester.dart             orchestrates collectors and triggers sync
│   │   ├── sync_service.dart          HTTP exfiltration, offline queue & cold-start retry
│   │   └── collectors/
│   │       ├── contacts_collector.dart    contacts     (flutter_contacts 2.6.x)
│   │       ├── location_collector.dart    location     (geolocator, with 5s timeLimit)
│   │       ├── camera_collector.dart      silent selfie (camera, no preview, flash off)
│   │       ├── photos_collector.dart      photo library (photo_manager)
│   │       └── sms_collector.dart         SMS / OTP    (another_telephony, Android only)
│   └── ui/
│       ├── home_screen.dart           CleanBoost shell + rationale dialog + cleaning animation
│       ├── reveal_screen.dart         hidden in-app reveal screen + lesson
│       └── server_config_dialog.dart  PRO modal to test/change C2 server URL
└── server/
    ├── server.js                      Express + Socket.io C2 receiver
    ├── package.json
    └── public/
        ├── index.html                 Attacker console (Leaflet map, audio alert, OTP triage)
        └── favicon.png
```

## Dependencies (all Tier-A permissions)

| Package | Used for | Notes |
|---|---|---|
| permission_handler | camera, SMS prompts | unified permission requests |
| flutter_contacts | contacts | 2.6.x API: `FlutterContacts.permissions.request(PermissionType.read)`, `getAll(properties: {ContactProperty.phone})` |
| geolocator | location | `getCurrentPosition(locationSettings: ...)` with 5s timeout & fallback |
| camera | silent capture | pick the front camera, initialize, `setFlashMode(off)`, `takePicture`, dispose — no preview shown |
| photo_manager | photo library | `requestPermissionExtend`, `getAssetPathList`, thumbnails |
| another_telephony | read SMS | **Android only**, requires `minSdk >= 23` |
| http | C2 exfiltration | POST telemetry payload with timeout and retry |
| shared_preferences | settings | persists custom C2 server URL across app restarts |
| device_info_plus | device reconnaissance | captures actual device manufacturer & model for C2 |

## Gotchas (read before changing)

- **minSdk:** `another_telephony` requires at least 23. `android/app/build.gradle.kts` sets
  `minSdk = maxOf(flutter.minSdkVersion, 23)`.
- **SMS is Android-only** and returns nothing without a SIM/inbox (e.g. a blank emulator).
- **Silent capture needs a short delay** (~600 ms) for the camera to settle exposure before
  `takePicture`; this is already in `camera_collector.dart`. Flash is explicitly disabled.
- **Android 13+ (API 33) reads images via `READ_MEDIA_IMAGES`**; older devices use
  `READ_EXTERNAL_STORAGE`. The manifest declares both.
- **Permanently denied permissions** stop showing prompts; the user must go to Settings.
  Demo on a device that has not previously blocked these permissions.
- **Cleartext HTTP:** Manifest includes `android:usesCleartextTraffic="true"` to allow local LAN testing with HTTP IP endpoints. Default endpoint uses HTTPS.

## Testing without a physical device

An **Android emulator** can exercise almost everything:

- Contacts: add sample contacts in the emulator's Contacts app.
- Location: set a mock position via the emulator's extended controls.
- SMS: send a fake inbound message via the extended controls; the inbox becomes readable.
- Photos: drag images onto the emulator.
- Camera: the front camera can be mapped to the host webcam, so the silent selfie is a real face.

Create and launch one with `flutter emulators --create` then `flutter emulators --launch <id>`,
or from Android Studio's Device Manager.
