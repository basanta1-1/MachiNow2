# MachiNow (version 0.6, Indian & Nepali restaurants)

See how busy your favorite Indian or Nepali restaurant is before you go. Two sides in one app:

- **For customers:** sign in with your name, see nearby restaurants (nearest first) and search
  ("curry", "momo", "biryani", "Nepali"). Open one to see if there are seats, the wait the
  restaurant posted and its usual busy hours.
- **For restaurants (made to be effortless):** set up once (name, kind of food, area, seats, busy
  hours). Then one tap: **Seats free / Getting busy / Full**, plus an optional wait time chip
  (10, 20, 30, 45 min, 1 h). Restaurants that want more can turn on **Count seats exactly** for
  − / + buttons. Undo, Open/Closed switch, Edit setup.

Only a restaurant's own staff can change its status. Customers can only look.
Holding a spot (reservations) was removed for now; it can come back later as an opt-in setting.

## How to open and run it

1. Open Android Studio → **Open** → pick the `MachiNow` folder (the one with `settings.gradle`).
2. Wait for "Gradle sync" to finish (bottom bar). The first time can take 5–10 minutes.
   If it offers to install a missing SDK or upgrade the Android Gradle Plugin, accept.
3. Pick a phone in the top toolbar (an emulator from Device Manager, or your own Android phone
   with USB debugging on) and press the green ▶ **Run** button.

**Try both sides on one phone:** choose "For restaurants", set one up and tap a status, then go back and
choose "For customers" and find your restaurant. (Until there is a server, the two sides only
meet on the same phone.)

**Emulator location:** ⋯ (Extended controls) → Location → set a place in Tokyo, then reopen the app.
Without a location, distances are measured from Shibuya Station.

## What is in it

- `StartActivity` — the two big choices. `SignInActivity` — name-only sign-in (local).
- `MainActivity` + `PlaceAdapter` — customer list and search.
- `PlaceDetailActivity` — restaurant details for customers.
- `SetupActivity` — restaurant setup. `StaffActivity` — the live screen: 3 big buttons, optional counts.
- `Place` — all the rules (no Android code, easy to test). `StatusUi` — shared status text and colors.
- `PlaceStore` — saves everything on this phone; sample restaurants live here.
- `LocationHelper` — phone location (free, built into Android).

## Guesses to know about

- Sample restaurants, names and numbers are all made up.
- All screen text is in `res/values/strings.xml`, so a Japanese version can be added as `values-ja`.
- Walking time = straight-line distance × 1.3 ÷ 80 m per minute.
- Quick mode: status is whatever staff tapped. Count mode: Full = every seat taken, Busy = anyone
  waiting or 80%+ taken, Normal = 40%+, Seats free = less.
- Wait time is whatever the restaurant posts. If customers can't sit and no wait is posted, it says
  "ask at the restaurant".
- Banks, hospitals and offices were removed for now; they can come back later.
