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
      customer_text.dart       sentences customers read
      formatters.dart          distance, wait, "5m ago"
    data/
      restaurant_repository.dart   storage interface (swap in Firebase here)
      local_restaurant_repository.dart  on-phone storage
      session_store.dart       customer name, this phone's restaurant
      sample_restaurants.dart  made-up demo restaurants
    services/
      location_service.dart    GPS, with clear error reasons
      maps_links.dart          Google / Apple Maps directions links
      push_notifications.dart  phone push interface (Firebase later)
    state/app_state.dart       the one place app state lives
    theme/app_theme.dart       colors, spacing, status styles
    widgets/common.dart        shared pieces (StatusPill, Tag, Panel…)
    features/
      home/                    header and Customer / Staff switch
      customer/                list, card, detail
      staff/                   live screen, setup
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
3. **Shop verification**: approve restaurants by hand at first, show a Verified badge.
4. **Japanese** text (Flutter `gen-l10n`), privacy policy, store listings.
5. **Release signing**: Android upload key (Play Console), Apple Developer account
   ($99/year) and a Mac or a cloud build service for iOS.

Font: Plus Jakarta Sans (SIL Open Font License, see `assets/fonts/LICENSE.txt`).
