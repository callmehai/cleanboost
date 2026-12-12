# 02 — Architecture

For developers. Describes the implemented app and the reasoning behind it.

## Overview

```
Shell UI (HomeScreen)
      | tap "Boost & Clean"
      v
Harvester.runAll()  --- runs collectors sequentially ---> HarvestStore (in memory)
      |                                                          |
      | (in parallel) "cleaning" animation                       | notifyListeners
      v                                                          v
"freed 1.4 GB" message                                   RevealScreen (reveal + lesson)
```

- **One shared store**, `HarvestStore` (a singleton `ChangeNotifier`), holds everything
  collected. In this build it lives **only in RAM and is never sent anywhere**.
- **Each data source is an independent collector** that requests its own permission and
  handles its own errors, so one failure does not break the others. Each exposes a
  `CollectorStatus` (idle / running / done / denied / error).
- **The UI observes the store** through `AnimatedBuilder`, so the reveal screen updates live.

## Project layout

```
lib/
  main.dart                      entry point
  app.dart                       MaterialApp + theme
  theme.dart                     palette ("boost" green + "reveal" red)
  data/
    models.dart                  ContactItem/SmsItem/PhotoItem, HarvestData, HarvestStore
    harvester.dart               orchestrates the collectors
    collectors/
      contacts_collector.dart    contacts     (flutter_contacts 2.6.x)
      location_collector.dart    location     (geolocator)
      camera_collector.dart      silent selfie (camera, no preview)
      photos_collector.dart      photo library (photo_manager)
      sms_collector.dart         SMS / OTP    (another_telephony, Android only)
  ui/
    home_screen.dart             CleanBoost shell + rationale dialog + cleaning animation
    reveal_screen.dart           reveal screen + lesson
```

## Dependencies (all Tier-A permissions)

| Package | Used for | Notes |
|---|---|---|
| permission_handler | camera, SMS prompts | unified permission requests |
| flutter_contacts | contacts | 2.6.x API: `FlutterContacts.permissions.request(PermissionType.read)`, `getAll(properties: {ContactProperty.phone})` |
| geolocator | location | `getCurrentPosition(locationSettings: ...)` |
| camera | silent capture | pick the front camera, initialize, `takePicture`, dispose — no preview shown |
| photo_manager | photo library | `requestPermissionExtend`, `getAssetPathList`, thumbnails |
| another_telephony | read SMS | **Android only**, requires `minSdk >= 23` |
| torch_light, intl | spare / utility | not used in the current build |

## Gotchas (read before changing)

- **minSdk:** `another_telephony` requires at least 23. `android/app/build.gradle.kts` sets
  `minSdk = maxOf(flutter.minSdkVersion, 23)`.
- **SMS is Android-only** and returns nothing without a SIM/inbox (e.g. a blank emulator).
- **Silent capture needs a short delay** (~600 ms) for the camera to settle exposure before
  `takePicture`; this is already in `camera_collector.dart`.
- **Android 13+ (API 33) reads images via `READ_MEDIA_IMAGES`**; older devices use
  `READ_EXTERNAL_STORAGE`. The manifest declares both.
- **Permanently denied permissions** stop showing prompts; the user must go to Settings.
  Demo on a device that has not previously blocked these permissions.

## Testing without a physical device

An **Android emulator** can exercise almost everything:

- Contacts: add sample contacts in the emulator's Contacts app.
- Location: set a mock position via the emulator's extended controls.
- SMS: send a fake inbound message via the extended controls; the inbox becomes readable.
- Photos: drag images onto the emulator.
- Camera: the front camera can be mapped to the host webcam, so the silent selfie is a real face.

Create and launch one with `flutter emulators --create` then `flutter emulators --launch <id>`,
or from Android Studio's Device Manager.
