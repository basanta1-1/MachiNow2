# MachiNow app (Flutter)

The iOS, Android and web app. See the [main README](../README.md) for what it does and how it is built.

## Run

```sh
flutter pub get
flutter run                                              # offline preview, sample data
flutter run -d chrome --dart-define=MACHINOW_BACKEND=firebase   # live Firebase backend
```

Build flags:

| Flag | Effect |
|---|---|
| `MACHINOW_BACKEND=firebase` | Use Firebase Auth and Firestore instead of on-device storage |
| `MACHINOW_ADMIN_PREVIEW=true` | Show the admin tools in the offline preview (ignored by the live build) |

## Checks

```sh
dart format --line-length 100 lib/main.dart lib/src test
flutter analyze
flutter test
```

`lib/l10n/` is generated from the `.arb` files by `flutter gen-l10n` and is not formatted by hand.

## Layout

```
lib/
  main.dart              picks the backend and starts the app
  src/
    domain/              status rules, search, distance, post and shop checks (pure Dart)
    data/                repository interfaces and on-device implementations
    firebase/            Firestore and Firebase Auth implementations
    services/            location, maps links, sharing, photo picking, app shortcuts
    state/app_state.dart the one ChangeNotifier the screens listen to
    text/texts.dart      status wording (EN/JA strings live in lib/l10n)
    theme/               palettes, spacing, header patterns
    widgets/             shared pieces: status pill, cover art, avatars
    features/            customer, feed, staff, admin, help, settings, welcome
test/                    unit and widget tests
docs/                    security review, plan for lock-screen quick updates
```

## Product rules

- Only a restaurant's own staff change its status. Customers never edit counts.
- Count people, not groups. The wait time is what the manager posts, not a calculation.
- A status with no update for 90 minutes shows *Not updated lately* rather than an old "Full" (`Restaurant.outdatedAfter`).
- New shops stay hidden until the admin approves them.

## Fonts

Plus Jakarta Sans, Noto Sans JP and a subset of Noto Color Emoji are bundled, so nothing is downloaded at runtime. All are under the SIL Open Font License (`assets/fonts/`).
