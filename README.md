# ☕ Brew — Coffee Chat CRM

A mobile-first networking CRM for students and young professionals recruiting
into competitive industries. Track every cold message, visualize your
internship funnel, and get nudged at exactly the right moment to follow up —
so you never drop the ball on the outreach that lands the offer.

Built with **Flutter** — one codebase, native iOS **and** Android.

## The experience

- **Espresso-midnight design language** — deep dark canvas, warm amber/gold
  light, frosted-glass cards, and a living aurora background that drifts
  behind every screen.
- **3D everywhere** — cards tilt in perspective toward your finger and spring
  back on release; buttons compress with haptic feedback.
- **Animated from the first frame** — pouring splash logo with rising steam,
  staggered entrances, rolling stat counters, glowing funnel bars, and
  confetti when you go Pro.

## Features (MVP per PRD)

| Feature | Where |
| --- | --- |
| **The Rolodex** — add contacts (name, company, role, LinkedIn URL), five pipeline stages, stage filters | Rolodex tab |
| **Funnel Dashboard** — total outreach, response rate, animated funnel, upcoming coffee chats | Home tab |
| **Smart Alerts** — Rule 1: cold message + 5 quiet days → "Time to circle back" with copyable script. Rule 2: chat completed + 24h → thank-you nudge | Alerts tab (badge on the nav bar) |
| **Script Vault** — proprietary templates with one-tap copy; 3 free, the rest Pro | Vault tab |
| **Onboarding "aha!" moment** — enter your dream company, get an instant personalized cold-outreach script | First launch |
| **Freemium paywall** — 5 free contacts; the 6th triggers the Pro screen ($4.99/mo or $39.99/yr) | Adding a 6th contact / locked scripts |

Contacts, tier, and onboarding state persist locally (`shared_preferences`)
— the app works fully offline.

## Project layout

```
lib/
├── main.dart                  # App entry, splash → onboarding → home routing
├── theme.dart                 # Colors, gradients, motion constants
├── utils.dart                 # Date formatting, copy-to-clipboard
├── models/
│   ├── contact.dart           # Contact + pipeline stages
│   └── script_template.dart   # The Script Vault content
├── services/
│   └── app_state.dart         # State store, persistence, smart-alert engine
├── widgets/                   # TiltCard, GlassCard, aurora, counters, logo…
└── screens/                   # Dashboard, Rolodex, Alerts, Vault, Paywall…
test/
├── app_state_test.dart        # Paywall limit, funnel math, alert rules
└── app_flow_test.dart         # Splash → onboarding → home shell flows
```

## Run it

```bash
flutter pub get
flutter run            # on a connected device or simulator
flutter test           # 14 tests: alert rules, paywall, funnel math, UI flows
flutter analyze        # zero issues
```

## Production wiring (next steps)

The MVP is intentionally self-contained so it runs with zero setup. To ship:

1. **Auth + cloud sync** — add Firebase (`firebase_auth`, `cloud_firestore`)
   and swap `AppState`'s `shared_preferences` persistence for Firestore.
2. **Real push notifications** — the alert rules already live in
   `AppState.smartAlerts`; schedule them with `flutter_local_notifications`
   or move the triggers to Cloud Functions + FCM.
3. **Payments** — replace the simulated unlock in `paywall_screen.dart`
   (`_upgrade()`) with RevenueCat's `purchases_flutter`.
4. **Calendar sync** — wire "Upcoming coffee chats" to the device calendar
   with `add_2_calendar`.
