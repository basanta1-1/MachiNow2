# Security review: Flutter preview (0.7)

Reviewed 2026-12-10 against the ECC security checklist. The app has no server
yet, so most server items (auth, rate limits, CSRF) don't apply *today*. They
become blocking the day Firebase is added.

## Checked and fine now

| Area | Result |
|---|---|
| Secrets | None in code, config or git history. No API keys are needed yet. |
| Input validation | Name ≤ 60, area ≤ 40, customer name ≤ 40 chars; seats 1–500; cuisines from a fixed list. Saved data is re-validated on load (`Restaurant.fromJson` clamps every field and skips bad entries). |
| Injection / XSS | No SQL, no HTML rendering. Flutter `Text` never interprets markup. |
| IDs | Restaurant ids are 128-bit `Random.secure()` values, not guessable. |
| Logging | Only error types are logged (`debugPrint`), never names or locations. |
| Followed restaurants | Only restaurant ids, kept on the phone (max 50). Nothing is sent anywhere yet. |
| Map links | Built with `Uri.https` from stored numbers only, so no user text ends up in a URL. |
| Location | Customers: low accuracy, never saved. Restaurants: precise, asked only at setup, with an explanation in the iOS permission text. |
| Dependencies | Lock file committed; Dependabot checks pub packages and GitHub Actions weekly. CI has read-only permissions. |

## Known gaps (accepted for the preview)

1. **Anyone holding the phone can use the staff side.** Fine while data is
   local; must be fixed with real restaurant accounts.
2. **No proof a restaurant is real.** Anyone could set up "Spice Garden".
3. **CI uses version tags for actions** (`actions/checkout@v4`), not commit
   SHAs. Pin to SHAs before adding any secrets to CI.
4. **Web build has no Content-Security-Policy.** Add one when the web version is
   hosted publicly (Flutter needs `'wasm-unsafe-eval'` for CanvasKit).

## Must-haves before real users (Firebase phase)

- Firebase Auth for staff (email link, Google or Apple). Customers can stay anonymous.
- Firestore rules: anyone may **read** restaurants; only the owner may **write**
  their own, and only the live fields. Draft:

  ```
  match /restaurants/{id} {
    allow read: if true;
    allow create: if request.auth != null
      && request.resource.data.ownerUid == request.auth.uid
      && request.resource.data.verified == false;
    allow update: if request.auth.uid == resource.data.ownerUid
      && request.resource.data.ownerUid == resource.data.ownerUid
      && request.resource.data.verified == resource.data.verified
      && request.resource.data.seats is int
      && request.resource.data.seats > 0 && request.resource.data.seats <= 500;
  }
  ```
- A `verified` flag that only an admin can set (Firebase console or an admin
  function). Unverified shops stay hidden or are clearly labelled.
- Firebase App Check, so only the real app can write.
- Privacy policy (location use, what is stored) for both stores.

## v0.8 additions (photos, sharing, settings)

- **Cover photos** are picked from the gallery, shrunk to 1200 px / quality 75 before saving, and refused above 900 KB. They are stored on the phone only. When they move to Firebase Storage: Storage rules must allow writes only by the shop's owner, only `image/jpeg|png|webp`, and under 1 MB; serve them through a resized URL.
- **Sharing** sends only the restaurant's name, area, public status and a Google Maps link. No customer data is in a shared message.
- **Delete my data** (Settings) removes the customer's name, saved restaurants and settings from the phone. It keeps the shop the phone manages, because that is the shop's data.
- **Bundled fonts** (Noto Sans JP and Noto Color Emoji subsets) mean the app makes no font requests at runtime.
