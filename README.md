# Koru

> A minimalist Android launcher and mindful app blocker, built to give you
> back the most expensive thing you own — your attention.

**Koru** (Māori, the unfurling spiral of the silver fern frond — a symbol of
new life and inner growth) replaces the busy, dopamine-driven home screen
of a modern phone with something quieter: a clock, the apps you actually
want, and a soft layer of friction in front of the ones you don't.

It's not a productivity timer. It's not an app that yells at you. It's a
small change to the surface of your phone that makes the next compulsive
unlock just a little harder, and the next intentional one just a little
easier.

<p align="center">
  <img src="screenshots/koru_home_dashboard.png" width="280" alt="Koru home dashboard"/>
</p>

---

## Why

The average phone is engineered to be picked up 80+ times a day. Most apps
on it are engineered to keep you there once you arrive. Koru takes the
opposite stance: every screen is designed to push you *out* of the phone
once you've done what you came to do.

Instead of generic screen-time limits buried three menus deep, Koru lets
you build **profiles** — context-aware rules that say *"between 9 and 17
on weekdays, Instagram is closed, and if I try to open it I have to wait
before I can go in — and only so many times."* The profile turns itself on and off
without you having to think about it.

## What's inside

### A launcher that gets out of the way

- **A quiet home**: the time, the date, and the apps you chose.
- **A–Z app drawer** with a haptic fast-scroller and search.
- **Reorderable favorites** so the four or five apps you actually use are
  one tap away — everything else is one swipe further.
- **No icons, no ads, no notification bubbles, no widgets you didn't ask
  for.**

### Mindful blocking, not punitive blocking

- **Profiles** turn on by themselves: *time windows*, *days of the week*
  and *Wi-Fi network*, plus a manual toggle and a timed pause.
- **Daily limits** per app, and a daily cap on reels that closes Reels
  and Shorts while leaving the rest of the app open.
- **Blocklist or allowlist** per profile. Block five apps, or allow only
  three (calls, alarms, keyboard and Settings are never blocked).
- **Block screen designer.** For each app in a profile you choose the
  color, the message ("Is this worth your next ten minutes?"), the
  countdown length, and whether it can be bypassed at all.
- **Per-profile extras**: mute the notifications of blocked apps, block
  the best-known adult sites, block browsers Koru can't read.
- **Unlock challenge.** Loosening a protection means rebuilding a short
  sequence of symbols from memory. Tightening one is always free.

<p align="center">
  <img src="screenshots/koru_profiles_new.png" width="280" alt="Profiles list"/>
</p>

### In-app content blocking

Sometimes you don't want to block *Instagram* — you want to block the
**Reels** tab and leave DMs alone. Koru detects in-app sections using
the Accessibility service and hides the parts of the UI that pull you in:

- Instagram **Reels**, **Stories**, **Explore**
- YouTube **Shorts**
- Configurable per profile

### Browser URL blocking

Blocks distracting domains across **30+ browsers** (Chrome, Firefox, Brave,
Samsung Internet, Opera, Edge, DuckDuckGo, Vivaldi, Kiwi, Mi Browser…) by
reading the URL bar through the Accessibility service. No DNS hack, no VPN,
no certificate install — and it works inside private/incognito tabs.

### Strict Mode (the "I really mean it" switch)

For when you know you'll try to wriggle out:

- Locks the Settings app, Recent Apps, and Koru's own uninstall flow
  using Android **Device Admin**.
- The bypass code rotates **weekly** and is shown only after a cooling-off
  period — so disabling Koru in a moment of weakness takes long enough
  for the impulse to pass.
- Emergency backdoor available, but deliberately friction-heavy.

### Dashboard

<p align="center">
  <img src="screenshots/koru_home_round.png" width="280" alt="Home with stats"/>
</p>

A weekly view of:

- **Interventions** — how many times an overlay caught you
- **Skipped blocks** — how many times you bypassed
- **Top distractions** of the week
- **Reels scrolled** today, against your average

### Three ready-made presets

For people who don't want to design profiles from scratch, three are
shipped in `assets/presets/`:

- **Mindful Morning** — social apps locked until 09:00
- **Deep Work** — distractors blocked weekdays 09:00 – 17:00
- **No Screen Evening** — social, video and chat apps closed 22:00 – 07:00

---

## How it works

Koru is a **Flutter app with a substantial Kotlin native layer**. The
UI, persistence, and orchestration are in Dart; the parts that need
deep Android integration are in Kotlin and talk to Flutter through
`MethodChannel` / `EventChannel`.

```
lib/                                Dart side
├── core/         theme, router, DI, constants
├── data/         Drift (SQLite) + Hive (KV)
├── domain/       entities, use-cases
├── platform/     facades over MethodChannels
└── presentation/ Riverpod providers, screens, widgets

android/app/src/main/kotlin/com/dev/koru/   Kotlin side
├── service/      AccessibilityService + foreground blocking engine
├── browser/      URL extraction across 30+ browsers
├── content/      Instagram / YouTube in-app section detection
├── strictmode/   Device Admin enforcer + rotating backdoor codes
├── notification/ NotificationListener filter
└── channels/     MethodChannel + EventChannel bridges
```

The blocking engine is event-driven (Accessibility events), with a
foreground-service polling loop as a backup for OEMs that throttle
Accessibility. State the engine needs at any moment (limits, bypasses,
notification filters) lives in small file-backed stores, so the overlay
can decide what to do without waking the Flutter isolate.

## Tech stack

- **Flutter 3.41 / Dart 3.11**
- **Riverpod 2.6** — state management
- **GoRouter 14.8** — navigation
- **Drift 2.22** — typed SQLite
- **hive_ce 2.10** — fast KV storage
- **Jetpack Compose** — native overlay UI
- **AndroidX Security Crypto** — Keystore-backed encrypted prefs for
  Strict Mode state

## Build

Requires Flutter 3.41+, JDK 17, Android SDK 36.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build apk --debug
```

Install with `flutter install`, then walk through the onboarding —
Koru will ask you to grant Accessibility, Usage Access, Display-over-other-apps,
and (optionally) Battery Optimization exemption.

<p align="center">
  <img src="screenshots/koru_01.png" width="280" alt="Permissions onboarding"/>
</p>

## Privacy

Everything Koru does happens on-device.

- **No account.** No sign-up, no email, no cloud.
- **No analytics, no telemetry, no crash reporters.**
- **No network calls.** There is no networking code anywhere in this
  repository — no HTTP client, no sockets, no SDK that phones home. The
  release build doesn't even ask for the `INTERNET` permission, so you can
  check the claim from the manifest alone.
- **No ads, ever. No tracking. No subscription.** Koru is funded, if at
  all, by an optional one-time Pro unlock. Everything that makes the
  launcher a launcher stays free.

Your blocklists, your overlays, your statistics: all of it lives in a SQLite file and a few Hive boxes inside the app's
private storage. Uninstall the app and it is gone — unless you saved a
backup file, which goes only where you put it.

## License

Koru is **source-available, not open source**. The distinction is
deliberate and worth stating plainly rather than blurring.

Licensed under [**PolyForm Noncommercial 1.0.0**](LICENSE) —
Copyright 2026 Matteo Preda.

**You may**, for any noncommercial purpose: read every line, build it,
run it, modify it, publish your changes, and use it in a school, a
charity, a public research body or a government institution — the licence
covers those explicitly, whatever their funding.

**You may not** sell it, or redistribute it commercially, without
permission.

The source stays public on purpose. Koru asks for AccessibilityService,
Device Admin and Usage Access — the same permission set a piece of spyware
would ask for. The only honest answer to *"why should I trust this?"* is
**"read the code."** Closing the repository would remove the one thing
that makes the request defensible.

The name is handled separately: see [`TRADEMARK.md`](TRADEMARK.md).
Bundled fonts keep their own SIL Open Font Licence — see
[`assets/fonts/LICENSES.md`](assets/fonts/LICENSES.md).

> **On the previous licence.** Until this commit, this README stated an
> Apache-2.0 grant. That grant stands for the code as it was published at
> the time and is not withdrawn retroactively; it does not extend to this
> or any later commit.
