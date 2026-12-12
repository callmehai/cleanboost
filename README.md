# CleanBoost — A Permission-Awareness Demonstration

> ⚠️ **This is a security-education project, not a real utility.**
> CleanBoost deliberately disguises itself as a harmless "phone cleaner" to show how
> much private data an app can read after the user taps **Allow** a few times — contacts,
> location, photos, SMS (including one-time passwords), and a silent front-camera selfie.
> Everything it reads **stays in memory on the same device** and is shown back to that
> same user as a teaching moment. Nothing is uploaded or transmitted anywhere.
> Read [docs/04-ethics.md](docs/04-ethics.md) before running or presenting it.

## What it demonstrates

People grant permissions by reflex. Attackers exploit exactly that: ship a trivial-looking
app (a flashlight, a cleaner, a wallpaper changer), request many permissions with
plausible-sounding reasons, and quietly read the user's data. The weakness is **human**,
not cryptographic — the user hands the access over.

CleanBoost reproduces that flow on a single device and then **exposes it**, turning the
trick into a lesson.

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

4. A hidden **reveal screen** shows the user everything that was collected, with likely
   OTP messages highlighted, followed by a short set of defensive tips.

## Screens / how to use

- Tap **BOOST & CLEAN**, then allow the requested permissions.
- **Long-press** the "CleanBoost" title (top-left) to open the reveal report.
- The reveal screen has a **wipe** button that clears all collected data.

## Requirements & run

- Flutter 3.50+
- A **real Android device or emulator** (contacts/SMS return nothing on web or a blank desktop target).

```bash
flutter pub get
flutter run
```

## Documentation

| Doc | Audience | Contents |
|---|---|---|
| [docs/01-concept.md](docs/01-concept.md) | Everyone | The idea, the threat it reproduces, the lesson |
| [docs/02-architecture.md](docs/02-architecture.md) | Developers | Code structure, data model, collectors, gotchas |
| [docs/03-demo-script.md](docs/03-demo-script.md) | Presenters | 5-minute walkthrough + anticipated questions |
| [docs/04-ethics.md](docs/04-ethics.md) | Everyone | Ethical and legal boundaries (required reading) |

## Scope

- **Implemented:** one app; collects contacts, location, photos, SMS and a silent selfie;
  reveal screen + lesson. Runs on a single device, **no backend, no network**.
- **Deliberately out of scope:** any mechanism that transmits collected data off the
  device or aggregates data from multiple devices. See [docs/04-ethics.md](docs/04-ethics.md).

## License / use

For education and authorized demonstrations only, on devices you own or whose owner has
consented. Not for distribution to app stores. See the ethics document.
