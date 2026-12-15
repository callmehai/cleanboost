# CleanBoost — A Permission-Awareness Demonstration

> ⚠️ **This is a security-education project, not a real utility.**
> CleanBoost deliberately disguises itself as a harmless "phone cleaner" to show how
> much private data an app can read after the user taps **Allow** a few times — contacts,
> location, photos, SMS (including one-time passwords), and a silent front-camera selfie.

## What it demonstrates

People grant permissions by reflex. Attackers exploit exactly that: ship a trivial-looking
app (a flashlight, a cleaner, a wallpaper changer), request many permissions with
plausible-sounding reasons, and quietly read the user's data. The weakness is **human**,
not cryptographic — the user hands the access over.

CleanBoost reproduces that flow on a single device and then **exposes it**, turning the
trick into a lesson.

## Architecture & Dual View

1. **Victim Mobile App (Flutter):**
   - A convincing "Phone Booster & Cleaner" shell with system metrics and boost animation.
   - Fabricated permission rationale dialog.
   - Sequential silent collectors for Contacts, Location, Photos, SMS (with OTP detection), and silent front-camera capture.
   - Hidden in-app **Reveal Screen** (triggered by long-pressing the "CleanBoost" logo) showing everything collected and defense guidance.
   - Background **Sync Service** that exfiltrates telemetry to the C2 Server with offline queueing and cold-start retry handling.

2. **Attacker C2 Console (Node.js + Web Dashboard):**
   - Real-time command-and-control server with Socket.io.
   - Live interactive dashboard featuring Leaflet GPS mapping, selfie previews, thumbnail carousels, SMS triage, audio alerts, and JSON export.
   - Can run locally via LAN (`http://<LAN-IP>:3000`) or hosted in the cloud (default: `https://cleanboost.onrender.com`).

## How it works

1. A working "boost & clean" screen (progress animation, "freed 1.4 GB").
2. When the user taps **Boost & Clean**, a dialog requests permissions with fabricated
   justifications (e.g. *"needs Contacts to merge duplicates"*).
3. While a fake cleaning animation plays, the app silently reads:

   | Data | Fabricated justification | Does a cleaner actually need it? |
   |---|---|---|
   | Contacts | "merge duplicate contacts" | No |
   | Location | "optimize for your region" | No |
   | Photos | "find blurry / duplicate photos" | No |
   | SMS (incl. OTP) | "delete spam messages" | No |
   | Silent selfie | "scan a QR code to share results" | No |

4. Telemetry is transmitted in the background to the C2 Server and reflected live on the projector dashboard.
5. A hidden **reveal screen** in the mobile app shows the user everything that was collected, with likely OTP messages highlighted, followed by defensive tips.

## Screens / how to use

- Tap **BOOST & CLEAN**, then allow the requested permissions.
- Tap **PRO** (top-right) to configure or test the C2 server endpoint.
- **Long-press** the "CleanBoost" title (top-left) to open the in-app reveal report.
- The reveal screen has a **wipe** button that clears all collected data.

## Requirements & run

### Mobile App (Flutter)
- Flutter 3.29+ / Dart 3.7+
- A **real Android device or emulator** (contacts/SMS return nothing on web or a blank desktop target).

```bash
flutter pub get
flutter run
```

### C2 Monitoring Server (Optional for local projection)
The mobile app defaults to the cloud endpoint (`https://cleanboost.onrender.com`). To run your own local server:

```bash
cd server
npm install
npm start
# Open http://localhost:3000 in your browser
```

> All persisted demo data lives on Cloudflare R2: videos are uploaded directly
> with presigned PUT URLs, while thumbnails/selfies/screens and the complete
> device state (SMS, contacts, GPS, history, media references) are saved by the
> server and restored on startup. Video bytes never pass through Render. See
> [server/R2_SETUP.md](server/R2_SETUP.md) for the required environment
> variables, bucket CORS, cold-start behavior and auto-expiry setup.

## Documentation

| Doc | Audience | Contents |
|---|---|---|
| [docs/01-concept.md](docs/01-concept.md) | Everyone | The idea, the threat it reproduces, the lesson |
| [docs/02-architecture.md](docs/02-architecture.md) | Developers | Code structure, data model, collectors, C2 server, gotchas |
| [docs/03-demo-script.md](docs/03-demo-script.md) | Presenters | 5-minute walkthrough + anticipated questions |

## Scope & Ethics

- **Implemented:** Flutter client app + Node.js C2 monitoring dashboard; collects contacts, location, photos, SMS, and silent selfie; in-app reveal screen + lesson; real-time exfiltration to C2 server for projector display.
- **Ethics & Authorized Use:** For education and authorized demonstrations only, on devices you own or whose owner has given explicit consent. Never distributed to app stores or used against unconsenting individuals. Data is kept in volatile memory or transient demonstration stores only.
