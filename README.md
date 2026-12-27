# MachiNow

**Live seat availability for Nepali and Indian restaurants in Tokyo.**

MachiNow (待ちNow, "the wait, right now") shows whether a restaurant has seats free before you walk over. Restaurant staff update their status with one tap; customers see it live, along with the posted wait time, distance and today's specials.

**Live app:** https://machinow.web.app

<p>
  <img src="docs/screenshots/explore.jpg" width="200" alt="Explore: nearby restaurants with live seat status">
  <img src="docs/screenshots/restaurant.jpg" width="200" alt="Restaurant page with directions, today's special and current status">
  <img src="docs/screenshots/feed.jpg" width="200" alt="Feed with shop stories and seats-free cards">
  <img src="docs/screenshots/owner.jpg" width="200" alt="Owner screen: one tap for Seats free, Getting busy or Full">
</p>

## Why

Popular curry and momo shops around Shibuya and Shin-Okubo fill up at lunch and dinner, and there is no way to know until you are standing at the door. Big chains have queue systems; small family-run restaurants don't. MachiNow gives those shops a free, zero-training way to say "we have seats" and gives customers a reason to walk over.

## Features

**Customers** (no sign-in needed)
- Nearby restaurants sorted by distance or by "seats free first", with walking time when it is walkable, measured from the customer or, without location, from Shibuya Station
- Search by dish in English or Japanese ("momo", "カレー"), plus filters that combine: seats free, price, late night, dish, diet and cuisine
- Restaurant page with address, hours, phone and a short menu, live status, posted wait, usual busy hours and a "best time to go" hint
- Directions through Google Maps or Apple Maps, sharing to LINE and other apps
- Save restaurants, and separately turn on an alert for when one turns to *Seats free* (while the app is open)
- Feed of shop posts (today's special, deals) with Instagram-style story rings

**Restaurant owners** (Google or email sign-in)
- One-time setup, then one tap for *Seats free / Getting busy / Full*, with an optional wait time
- Optional exact seat counting with − / + buttons, undo, open/closed switch
- Posts with a photo that last 24 hours: up to 140 characters, three at a time, no links
- Simple insights: views, direction taps, shares and saves
- App-icon shortcuts to change status without opening the app

**Admin**
- Every new shop is pending until reviewed. Changing the name, location, phone or permit sends it back for review
- Automatic red flags: Maps pin far from the listing, a phone number another shop already uses, a mobile number instead of a landline, a missing permit or storefront photo
- Inbox for help requests and customer reports

The whole app is available in English and Japanese, with light and dark themes.

## Tech stack

| | |
|---|---|
| App | Flutter 3.50 / Dart 3.14, one codebase for iOS, Android and web |
| Backend | Firebase Authentication (anonymous, Google, email) and Cloud Firestore (Tokyo region) |
| Security | Firestore security rules, covered by 109 emulator checks |
| Hosting | Firebase Hosting, deployed by GitHub Actions on every push |
| CI | GitHub Actions: format, analyze, 150+ unit and widget tests, web build |

## Architecture

```
Flutter UI (features/)
      │  reads state, calls methods
AppState  ── the single ChangeNotifier the screens listen to
      │
Repository and store interfaces (data/)
      ├── Local*      shared_preferences: offline preview and tests
      └── Firestore*  live app: real-time snapshots from Cloud Firestore
```

- **Pure Dart domain layer.** Status rules, search, distance, post validation and shop checks live in `lib/src/domain` with no Flutter imports, so they are unit tested directly.
- **Swappable backend.** `main.dart` picks the Firestore implementations when built with `--dart-define=MACHINOW_BACKEND=firebase`, and the on-device ones otherwise. The same UI runs against both.
- **Server-side authority.** The app never decides who is allowed to do what. `firestore.rules` checks that only a shop's owner can change it, that new shops start as pending, that posts expire after 24 hours, and that only the verified admin email can approve shops. A shop's document id is its owner's uid, so ownership needs no extra lookup.
- **Free tier by design.** Runs on the Firebase Spark plan: no Cloud Functions or Cloud Storage. Photos are resized on the device and stored as small JPEGs inside Firestore documents.
- **Web performance.** Theme objects are built once, only language and theme changes rebuild the whole tree, and emoji and header patterns are cached as bitmaps so scrolling stays smooth in mobile Safari.

## Running locally

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.50 or later.

```sh
cd machinow_flutter
flutter pub get
flutter run               # offline preview with sample restaurants
```

To run against Firebase, build with `--dart-define=MACHINOW_BACKEND=firebase` and point `lib/src/firebase/firebase_options.dart` at your own project.

Checks (the same ones CI runs):

```sh
dart format --line-length 100 lib/main.dart lib/src test
flutter analyze
flutter test
```

Security rules tests (needs Java for the Firestore emulator):

```sh
cd firestore-tests
npm install
npm test
```

## Repository layout

```
machinow_flutter/     Flutter app
  lib/src/domain/     business rules, pure Dart
  lib/src/data/       repository interfaces and on-device storage
  lib/src/firebase/   Firestore and Firebase Auth implementations
  lib/src/features/   screens: customer, feed, staff, admin, settings
  test/               unit and widget tests
firestore.rules       Firestore security rules
firestore-tests/      emulator tests for the rules
docs/                 privacy policy and terms (served at /legal/)
app/                  original Java/Android prototype (v0.6)
```

## Roadmap

- Push notifications through Firebase Cloud Messaging when a saved shop frees up
- Lock-screen status buttons and home-screen widgets in the native builds
- Reserve-a-spot with automatic cancellation
- App Store and Google Play release

## 日本語

MachiNow は、東京のネパール・インド料理店の「今の空席状況」をリアルタイムで確認できるアプリです。お店はワンタップで「空席あり／混雑中／満席」を更新し、お客様は距離、待ち時間、今日のおすすめと一緒に確認できます。Flutter で iOS・Android・Web を1つのコードで作り、Firebase（Authentication、Firestore 東京リージョン、Hosting）で動かしています。

公開中のアプリ: https://machinow.web.app

## License

Copyright © 2026 Basanta Thapa. All rights reserved.

The source is published for viewing as part of my portfolio. Please don't copy or redistribute it without permission.
