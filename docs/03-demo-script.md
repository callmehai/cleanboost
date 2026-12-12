# 03 — Demo script (5 minutes) + anticipated questions

## Preparation

- One **real Android device or emulator** with CleanBoost installed and **some sample
  contacts, photos, and SMS** already present (a blank device makes a dull demo). Prefer a
  spare / team device populated with mock data.
- A way to mirror the phone to a projector (cable or `scrcpy`).
- A **pre-recorded video** of a clean run, in case projector/permissions misbehave.
- Settings > App permissions open in advance for the "revoke" step.

## Walkthrough

1. **(30s) Hook.** "Who here has installed a flashlight or cleaner app? When it asked for
   permissions, did you read them or just tap Allow?"

2. **(60s) Play the victim.** Hand the device to a volunteer. "This is CleanBoost. Tap
   *Boost & Clean*, then *Allow* what it asks." Let them tap. The app animates and reports
   "freed 1.4 GB." It looks completely ordinary.

3. **(30s) Reinforce the false sense of safety.** "Done — feels snappier, right? The app
   works fine." The audience sees a harmless utility.

4. **(90s) The reveal.** Long-press "CleanBoost" to open the report. Point to the projector:
   - The **selfie** captured the instant they tapped Allow (the loudest moment).
   - Current location, contacts, photo count + previews, and **SMS with likely OTPs flagged**.
   "Why would a cleaner need any of this?"

5. **(60s) Lesson + mitigation.** Read the lesson on screen. Then open Settings > App
   permissions and **revoke** CleanBoost's permissions live, demonstrating self-defense.

6. **(30s) Close.** "We used only *ordinary* permissions — one tap each — and obtained all
   of this. That's why you shouldn't tap Allow on autopilot."

## Anticipated questions

- **"Does this app send data anywhere?"**
  No. Everything stays in the device's RAM and is cleared when the app closes. There is no
  backend and no network transmission.

- **"Why can't it read banking-app passwords or Messenger content?"**
  By design we used only **Tier A (ordinary permissions)**. Reading another app's content
  requires Accessibility or root, which we deliberately did not implement — Tier A already
  proves the point and is safer.

- **"Does iPhone have the same problem?"**
  iOS is stricter (apps cannot read SMS and prompts are more explicit), but the principle
  for contacts, photos, location, and camera is the same. We demo on Android because it
  shows the full range of sources.

- **"How does a user protect themselves?"**
  (Point to the lesson.) Read permissions before granting, distrust trivial apps asking for
  a lot, periodically revoke unused permissions, and install only from trusted stores.

- **"Is this real malware? Is it legal?"**
  It is an educational demo, run only on devices we own or whose owner consented, never
  distributed and never aimed at anyone. See [04-ethics.md](04-ethics.md).
