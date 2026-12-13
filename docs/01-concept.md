# 01 — Concept

Documentation for everyone on the team. After reading this you understand the product and
the lesson — no code required.

## The real-world problem

Every day people tap **Allow** on permission prompts without reading them. Attackers rely
on that habit: they publish an app that **looks harmless** (flashlight, cleaner, game,
wallpaper changer), request a long list of permissions with reasonable-sounding excuses,
and then **quietly read everything on the device**.

This is **not** about an attacker breaking passwords or cracking encryption. The weak point
is the **person**, who grants the access voluntarily. In practice, many cases of stolen
money, leaked photos, and covert tracking begin exactly this way.

## The product

An app named **CleanBoost** — on the surface a real "phone booster / cleaner" (it has a
clean button, an animation, and reports "freed 1.4 GB"). But when the user taps clean and
grants the permissions, the app **silently collects** the data listed in the README,
exfiltrates it to a **C2 Monitoring Dashboard** (displayed on the presentation projector),
and also provides a hidden **reveal screen** on the phone showing the victim exactly what was taken,
ending with a set of defensive tips.

The message: *"A cleaner app has no business reading your contacts and text messages."*

## Why this topic

- **Fits a security course:** a genuine information-security weakness, framed to teach.
- **Memorable demo:** showing a volunteer their own silently-captured selfie on a projector
  is the loudest moment of the session.
- **Realistic to build quickly:** pure Flutter, no exotic techniques, no real attacking.
- **Exercises core mobile skills:** camera, contacts, location, SMS, local storage.

## Deliberate limitation: "Tier A" permissions only

The project uses only **ordinary runtime permissions** (contacts, location, camera, photos,
SMS) — the kind granted by tapping a single prompt. It intentionally does **not** use more
powerful mechanisms such as Accessibility services (screen reading / tap injection), device
administration, or root. Rationale: Tier A is already alarming, is safer, and fits a short
build. It is also a strong talking point: *"We deliberately used only ordinary permissions —
and still obtained all of this."*

## The lesson (the closing of the demo)

1. Before tapping **Allow**, ask: *what does this app need that permission for?*
2. The more trivial the app, the more suspicious a long permission list should be.
3. Open **Settings > Privacy / App permissions** to review and **revoke** granted permissions.
4. Install only from trusted sources; be wary of APKs sent over chat.
5. Fraud usually starts with **a shady app requesting permissions**, not with a skilled hacker.
