# 03 — Demo script (5 minutes) + anticipated questions

## Preparation

- One **real Android device or emulator** with CleanBoost installed and **some sample
  contacts, photos, and SMS** already present (a blank device makes a dull demo). Prefer a
  spare / team device populated with mock data.
- **The C2 Web Dashboard open on the projector** (open `https://cleanboost.onrender.com` or
  `http://localhost:3000` on a laptop connected to the room projector).
- Settings > App permissions open in advance for the "revoke" step.

## Walkthrough

1. **(30s) Hook.** "Who here has installed a flashlight or cleaner app? When it asked for
   permissions, did you read them or just tap Allow?"

2. **(60s) Play the victim.** Hand the device to a volunteer. "This is CleanBoost. Tap
   *Boost & Clean*, then *Allow* what it asks." Let them tap. The app animates and reports
   "freed 1.4 GB." It looks completely ordinary.

3. **(30s) Reinforce the false sense of safety.** "Done — feels snappier, right? The app
   works fine." The audience sees a harmless utility on the volunteer's phone.

4. **(90s) The C2 reveal & mobile report.**
   - Look at the projector screen: an audible alarm sounds and the C2 Dashboard instantly
     flashes a new target capture!
   - Highlight the items on the projector:
     - The **selfie** captured silently the instant they tapped Allow (the loudest moment of the talk).
     - The volunteer's actual **device model** and **live GPS location** pinned on an interactive map.
     - Contacts list, photo library thumbnails, and **SMS with OTP verification codes flagged in red**.
   - On the phone, long-press "CleanBoost" to show the in-app Reveal Screen.
   - Ask the audience: *"Why would a phone cleaner need any of this?"*

5. **(60s) Lesson + mitigation.** Read the defensive guidelines on screen. Then open
   Settings > App permissions and **revoke** CleanBoost's permissions live, demonstrating self-defense.

6. **(30s) Close.** "We used only *ordinary* runtime permissions — one tap each — and obtained all
   of this. That's why you shouldn't tap Allow on autopilot."

## Anticipated questions

- **"Does this app send data anywhere?"**
  Yes. In this live demonstration, the app exfiltrates the collected telemetry via HTTPS/LAN
  to our C2 Web Dashboard to illustrate how real trojans operate in real-time. All data is kept
  in temporary in-memory stores and can be wiped instantly with the wipe button.

- **"Why can't it read banking-app passwords or Messenger content?"**
  By design we used only **Tier A (ordinary runtime permissions)**. Reading another app's content
  requires Accessibility services or root, which we deliberately did not implement — Tier A already
  proves the point and is safer.

- **"Does iPhone have the same problem?"**
  iOS is stricter (apps cannot read SMS and prompts are more explicit), but the principle
  for contacts, photos, location, and camera is the same. We demo on Android because it
  shows the full range of sources.

- **"How does a user protect themselves?"**
  (Point to the lesson.) Read permissions before granting, distrust trivial apps asking for
  a lot, periodically revoke unused permissions, and install only from trusted stores.

- **"Is this real malware? Is it legal?"**
  It is an educational security demonstration, run only on devices we own or whose owner consented,
  never distributed to public app stores and never aimed at unconsenting users.
