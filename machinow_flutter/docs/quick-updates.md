# Updating the status without opening the app

Staff are busy at the counter. Opening the app, waiting for it and finding the
right button is too slow in a rush. The goal: **one tap from wherever the
phone already is**.

## Done now

- **App-icon shortcuts** (iPhone and Android): press and hold the MachiNow icon
  on the home screen and pick *Seats free*, *Getting busy* or *Full*. The app
  opens straight to the update; nothing else to tap. Uses the `quick_actions`
  plugin and is set up as soon as an owner opens their shop screen.

## Next, with the native store builds

| Where | Android | iPhone |
| --- | --- | --- |
| Lock screen / notification shade | An ongoing notification with three buttons (*Free · Busy · Full*). Tapping a button updates the status in the background, without unlocking the app screen. (`flutter_local_notifications` action buttons + a background handler that writes to Firestore.) | A **Live Activity** on the lock screen and Dynamic Island with the three buttons (iOS 17+ interactive Live Activities, App Intents). Needs a small Swift widget extension. |
| Home screen | A home-screen widget with three buttons (`home_widget` package, Glance on Android). | An interactive widget (iOS 17+, App Intents) with three buttons. |
| Watch / voice | Later | Siri Shortcut: "Hey Siri, MachiNow full" (App Intents). |

Rules for all of them:

- The button sends the same update as the app, signed in as the owner, so
  Firestore rules still check that only this shop's staff can change it.
- If the phone is offline, the update waits and is sent when it reconnects;
  the notification shows "Sending…".
- The ongoing notification can be turned off in Settings, for staff who don't
  want it.

These need native code (Kotlin/Swift) and a real device to test, so they come
with the first store build, after Firebase.
