# MachiNow (Flutter)

See how busy Indian and Nepali restaurants nearby are before you go. One codebase
for **iPhone, Android and the web**.

- **Find a table (customers):** nearby restaurants, nearest first, with search and
  filter chips (Seats free, Curry, Momo, Biryani…). Customers can only look.
  Each restaurant has **Directions** (opens Google Maps, or Apple Maps on iPhone;
  no API key needed) and **Notify me**, which alerts the customer when that
  restaurant turns to *Seats free*.
- **Restaurant staff:** set up once, then one tap for *Seats free / Getting busy /
  Full*, an optional wait time, optional exact seat counts, Undo, Open/Closed.
  Owners can add a **cover photo** and **share their live status** (e.g. to LINE).
- **Feed** (Instagram style): shops post today's special, a deal or a new dish
  with a photo. Saved shops come first, then everything nearby, nearest first.
  Posts last 24 hours. Automatic "seats free now" cards keep it lively. Double-tap
  to like. Shops that posted today get a **story ring** on Explore and their page;
  tap it for full-screen stories.
- **Bottom tabs:** Explore, Feed, Saved (hearted places, with seats-free alerts),
  Settings (profile, light/dark/phone theme, English/日本語, alerts, location,
  "Delete my data", licenses, version).
- **Share** any restaurant (status + Google Maps link) through the phone's share
  sheet; the web build copies it. Places that haven't joined have **Invite them**.
- **Japanese** throughout, following the phone's language.

This is a **preview**: data lives on the phone only. The next step is Firebase, so
every phone sees the same live data.

## Run it

1. Install Flutter: <https://docs.flutter.dev/get-started/install> (Android Studio users:
   add the *Flutter* plugin in Settings → Plugins).
2. In this folder: `flutter pub get`
3. `flutter run` and pick a device (Android emulator, iPhone simulator on a Mac, or
   Chrome).

Checks (the same ones GitHub runs on every push):

```sh
dart format --line-length 100 lib test
flutter analyze
flutter test
```

## How the code is laid out

```
lib/
  main.dart                    starts the app, picks the storage
  src/
    domain/                    rules, pure Dart, fully unit tested
      restaurant.dart          the Restaurant model and every status rule
      best_time.dart           "quieter from 14:00" hints
      cuisines.dart            cuisine tags, Japanese names, cover emoji/colors
      formatters.dart          distance and walk time
    data/
      restaurant_repository.dart   storage interface (swap in Firebase here)
      local_restaurant_repository.dart  on-phone storage
      session_store.dart       name, saved places, theme, language, alerts
      photo_store.dart         cover photos (Firebase Storage later)
      sample_restaurants.dart  made-up demo restaurants
    services/
      location_service.dart    GPS, with clear error reasons
      maps_links.dart          Google / Apple Maps directions links
      push_notifications.dart  phone push interface (Firebase later)
      share_service.dart       share sheet (copies on the web)
      photo_picker.dart        gallery pick, resized
    text/texts.dart            status words and sentences (EN/JA via lib/l10n)
    state/app_state.dart       the one place app state lives
    theme/app_theme.dart       light/dark palettes, spacing, status styles
    widgets/                   shared pieces (StatusPill, cover, heart, actions)
    features/
      home/                    bottom tabs and seat alerts
      customer/                explore, saved, card, detail
      staff/                   live screen, photo, setup
      settings/                settings tab
test/                          unit and widget tests
```

## Product rules (decided)

- Only a restaurant's own staff change its status. Customers never edit counts.
- Count **people**, not groups.
- The wait time is posted by the manager, not calculated.
- Restaurants that haven't joined show *No live data*.
- A status with no update for **3 hours** shows *Not updated lately* instead of an
  old "Full" (guess, easy to change in `Restaurant.outdatedAfter`).

## Before going live

See also [docs/security-review.md](docs/security-review.md) (draft Firestore rules included).

1. **Firebase**: Firestore for live data, Firebase Auth for restaurant logins,
   security rules so only a shop's owner can write its status.
2. **Phone notifications**: implement `PushNotifications` with Firebase Cloud
   Messaging (topic per restaurant) plus a Cloud Function that sends when a
   status turns to Seats free. Today the alert shows inside the app only.
3. **Shop verification**: approve restaurants by hand at first; only approved shops are shown, so no extra badge is needed.
4. **Japanese** text (Flutter `gen-l10n`), privacy policy, store listings.
5. **Release signing**: Android upload key (Play Console), Apple Developer account
   ($99/year) and a Mac or a cloud build service for iOS.

Font: Plus Jakarta Sans (SIL Open Font License, see `assets/fonts/LICENSE.txt`).

## Performance notes

- Theme objects are built once (`lightTheme` / `darkTheme`). Building a new
  `ThemeData` on each state change made `MaterialApp` animate between themes on
  every update, which caused most of the lag in the first preview.
- Only language and theme rebuild the whole app (`AppState.appearance`); live
  updates rebuild just the tab on screen.
- Photos are decoded at the size they are shown (`cacheWidth`).
- The web preview is built with `flutter build web --wasm --dart-define=MACHINOW_ADMIN_PREVIEW=true` (that flag shows the admin tools in the preview only) (Skwasm renderer),
  which falls back to CanvasKit on browsers without WebAssembly GC.
