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

## Stopping fake shops (launch plan)

The preview runs on one phone, so anyone can set up a "shop" there and only
they see it. Before launch, a fake shop must never reach other customers:

1. **Owner accounts.** Choosing "I run a restaurant" on the welcome screen leads to sign-in (Firebase
   Auth: Google, Apple, email). Customers never need an account.
2. **New shops start as `pending`.** Firestore rules let an owner create a shop
   only with `status: 'pending'` and `verified: false`; only an admin can change
   either. The customer list queries `status == 'approved'` only, so pending
   shops are invisible to everyone but their owner.
3. **Manual approval.** An admin screen lists pending shops. Each is checked
   once: call the shop's public phone number, or match its Google Maps listing
   (name, address, phone). Only approved shops are shown to customers, so the app shows no separate badge.
4. **One shop per account** at first (more on request), and the pin must be
   within ~100 m of the Google Maps listing.
5. **Reports.** Customers tap ⋯ → *Report this shop* (built in v0.8). Reports go
   to an admin-only `reports` collection; 3+ reports from different accounts
   hide the shop until an admin looks.
6. **Rate limits.** App Check on every request; status updates capped (e.g.
   1 per 10 s per shop); shop creation capped per account per day (Cloud
   Function).
7. **Audit trail.** Each status change stores the owner's uid and time, so a
   shop posting false "Seats free" can be warned or removed.

Draft rules (reviewed in v0.9, see below).

## Security review v0.9 (2026-12-10)

Scope: everything added since the first review: cover photos, sharing,
reports, the welcome role choice, shop sign-up details (phone, Maps link),
the admin approval screen, and the Firebase rules draft.

**Checked and fine**
- No secrets, keys or tokens in the code or git history (grep).
- Logs never print customer or owner data.
- Phone numbers are checked (digits, 9–15 long) and Maps links must be
  `https` Google Maps links (`maps.app.goo.gl`, `google.com/maps`,
  `goo.gl/maps`). The admin screen re-checks both before making a link, so
  it never opens an arbitrary website or a `javascript:` URL.
- Photos: resized on pick, 900 KB cap, decoded at display size.
- Shared messages hold only public shop info and a Google Maps link.
- Saved data is read defensively; an unknown review value now counts as
  *pending* (hidden), not approved.

**Found and fixed**
- *Phishing through shop names.* A shop name like "Free food at evil.com"
  would be shown to customers and copied into shared messages. Names and
  areas containing links are now refused.
- *Unknown review value counted as approved.* Now treated as pending.
- *Bait and switch after approval.* Changing an approved shop's name, area,
  pin, phone or Maps link now sends it back to pending review.
- *Unapproved shops leaking to customers.* Alerts, the restaurant page and
  the Saved badge now skip shops that are pending or rejected.
- *Guest becoming an owner without an account.* Switching to owner now
  requires signing in first.
- *Delete my data* now also clears this phone's report history.

**Preview-only, must change at launch** (cannot be fixed without a server)
- The "MachiNow team" section (Review new shops) is hidden in normal builds;
  only the web preview is built with `MACHINOW_ADMIN_PREVIEW=true` so the
  owner can try it. At launch it shows only when the signed-in account has
  the `admin` custom claim (set with the Admin SDK, never from the app), and
  Firestore rules check the same claim, so a modified app still can't
  approve shops or read pending ones.
- The role choice is on the phone. At launch the server decides: owner
  actions need a signed-in owner, and admin actions need an `admin` custom
  claim checked by Firestore rules. The app hiding a button is never the
  security.
- Reports are stored on the phone. At launch they go to Firestore.
- Dependency advisories: the online advisory database was not reachable
  from this sandbox; Dependabot (weekly) covers this on GitHub.

### Firestore / Storage rules draft (v0.9)

```
function isAdmin() { return request.auth != null && request.auth.token.admin == true; }
function isOwner(d) { return request.auth != null && request.auth.uid == d.ownerUid; }
// Fields an owner can never change; changing name, place or phone after
// approval also needs a new review (a Cloud Function resets status).
function lockedFieldsSame() {
  return request.resource.data.diff(resource.data).affectedKeys()
    .hasNone(['ownerUid', 'status', 'verified', 'createdAt']);
}

match /restaurants/{id} {
  allow read: if resource.data.status == 'approved' || isOwner(resource.data) || isAdmin();
  allow create: if request.auth != null
    && request.resource.data.ownerUid == request.auth.uid
    && request.resource.data.status == 'pending'
    && request.resource.data.verified == false
    && request.resource.data.name is string && request.resource.data.name.size() <= 60
    && request.resource.data.phone is string && request.resource.data.phone.size() <= 20
    && request.resource.data.keys().hasOnly(['ownerUid','status','verified','createdAt',
         'name','area','cuisines','lat','lng','phone','mapsUrl','seats','priceLevel',
         'busyHours','isOpen','level','countsSeats','seatsTaken','peopleWaiting',
         'waitMinutes','updatedAt']);
  allow update: if (isOwner(resource.data) && lockedFieldsSame()) || isAdmin();
  allow delete: if isAdmin();
}

// One report per account per shop: the document id is "<shopId>_<uid>".
match /reports/{reportId} {
  allow create: if request.auth != null
    && reportId == request.resource.data.shopId + '_' + request.auth.uid
    && request.resource.data.reason in ['fake','wrongPlace','wrongStatus','other'];
  allow read, update, delete: if isAdmin();
}
```

Storage: `shops/{shopId}/cover.jpg` writable only by that shop's owner,
`contentType` matching `image/(jpeg|png|webp)`, size under 1 MB.

New sign-ups reach the admin by a Cloud Function on `restaurants` create
that emails the admin (Firebase "Trigger Email" extension) with the shop's
name, area, phone and Maps link, and a link to the review screen.

## Customer accounts (decided 2026-12-10)

Customers never sign in. They browse, save, get alerts, share and report
right away. At launch the app quietly uses Firebase **anonymous auth**, so
each phone has an id for alerts, one-report-per-shop and rate limits,
without asking for anything. An optional "Sign in to sync across phones"
can come later in Settings. Owners and admins always sign in.

## Feed posts (v0.9)

Shops can post a short update (today's special, a deal, a new dish, news) with
an optional photo. Customers can like, share and report, but not post, so
there is nothing from strangers to moderate.

- **Only approved shops are seen.** Posts from pending or rejected shops are
  stored but never shown, in the Feed, the story ring or the restaurant page.
- **No links.** Post text can't contain URLs, so a post can't send people to a
  phishing page. 140 characters at most.
- **No flooding.** Three live posts per shop at a time. Posts expire after
  24 hours and are deleted from storage (with their photos) on the next save.
- **Bad data never crashes the Feed.** Malformed or tampered entries are
  dropped; unknown post kinds become "News"; negative like counts become 0.
- **Likes stay on the phone** in the preview and are wiped by *Delete my data*.

At launch (Firestore):

```
match /posts/{postId} {
  allow read: if get(/databases/$(database)/documents/restaurants/$(resource.data.shopId)).data.status == 'approved'
              && resource.data.createdAt > request.time - duration.value(24, 'h');
  allow create: if isOwnerOf(request.resource.data.shopId)
    && request.resource.data.keys().hasOnly(['shopId','kind','text','createdAt','photoPath'])
    && request.resource.data.kind in ['special','offer','newDish','news']
    && request.resource.data.text is string
    && request.resource.data.text.size() > 0 && request.resource.data.text.size() <= 140
    && !request.resource.data.text.matches('(?i).*(https?:|www\\.|://).*')
    && request.resource.data.createdAt == request.time;
  allow delete: if isOwnerOf(resource.data.shopId) || isAdmin();
  allow update: if false;
}
```

The three-posts limit and like counts are enforced by a Cloud Function (rules
can't count documents), and expired posts are removed by a scheduled
function or a Firestore TTL policy on `createdAt`.


## Stronger shop checks (v0.9)

A phone number and a Maps link alone can be faked (a throwaway number, a link
to someone else's shop). Sign-up now collects more proof, and the admin
screen shows red flags so the reviewer knows where to look.

Collected at sign-up (only the MachiNow team sees these):

- **Business permit**: number and/or photo of the 飲食店営業許可証. Every
  restaurant in Japan must display one.
- **Storefront photo**: the shop's entrance, ideally with the sign.
- **Exact pin**: from GPS at the shop or from the long Google Maps link.

Red flags on the admin screen:

- No Google Maps link, or a short link nobody has opened yet.
- The pin is more than 150 m from the place in the Maps link.
- The phone number is already used by another shop.
- A mobile number (070/080/090): real shops usually list a landline. Call it.
- No permit (number or photo), no storefront photo.
- Same name as another shop within 1 km (copycat).

At launch, in this order of value:

1. **Google Business Profile check**: the owner signs in with the Google
   account that manages their Maps listing; the Business Profile API confirms
   they own it. This is the strongest automatic proof and takes seconds.
2. **Call or SMS code to the number on the Maps listing** (not the number
   they typed): proves they answer the shop's real phone.
3. Permit photo matched against the shop name and address (manual, or OCR
   later). Some prefectures publish permit lists to cross-check.
4. Short Maps links are resolved by a Cloud Function, so the pin check works
   for them too.
5. Shops reported several times are hidden until someone checks again.

## Live backend (Firebase, Spark plan)

- `firestore.rules` (repo root) is the real gate. Customers are anonymous Firebase users and can read approved shops and posts younger than 24 hours. A shop's document id is its owner's uid; a new shop and any change to name, area, pin, phone, Maps link or permit forces `review: pending`. Only admin emails with a verified address (Google sign-in) can approve.
- The app never keeps its own admin list: it asks the server by reading the admin-only `support` collection.
- `firestore-tests/` runs 56 rule checks against the Firestore emulator (`npm i && npm test`).
- No Cloud Functions on Spark, so there is no server-side rate limit yet. Firestore's free quota caps damage; App Check is the next step once the phone apps exist.
