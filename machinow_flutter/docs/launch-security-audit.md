# Launch security and readiness audit

Checked 2026-12-11 against the live setup: Flutter web on Firebase Hosting
(machinow.web.app), Firebase Auth (Google, email, anonymous), Firestore in
Tokyo, free Spark plan. Rules tests: `cd firestore-tests && npm install && npm test`
(68/68 pass in the Firestore emulator).

## 1. Secrets and environment

| Check | Result |
|---|---|
| API keys in code | Only the Firebase **web config** (`firebase_options.dart`). Google designs this to be public: it names the project, it does not unlock data. The Firestore rules do that. |
| `.env` files | None exist and none are needed. |
| Git history | Searched every commit for private keys, service-account JSON, GitHub/OpenAI tokens, client secrets: none. |
| Real secret | One: the `FIREBASE_SERVICE_ACCOUNT` deploy key. It lives in GitHub Secrets only, never in the repo. |
| Exposed files | Hosting serves only `machinow_flutter/build/web` plus `legal/`, and skips dot-files. Source, rules and workflows are not served. |

**Owner action:** in Google Cloud console > APIs & Services > Credentials, restrict
the "Browser key" to websites `machinow.web.app/*`, `machinow.firebaseapp.com/*`.

## 2. Authentication and access

- Passwords are stored and hashed by Firebase Auth (scrypt). The app never sees or
  stores them.
- Admin "routes" are not hidden URLs: every admin action is checked by the database
  rules (`isAdmin()`: real sign-in, verified email, on the allowlist). Someone who
  opens the admin screen without being admin sees nothing and can change nothing.
- Roles enforced in rules: guests read approved shops and live posts; owners write
  only their own shop, can't approve themselves, and any change to name, place,
  phone, Maps link or permit sends the shop back to review; reports and support
  messages are admin-only.
- Auth errors are shown as friendly messages, never raw error text.

**Fixed in this PR:** any Google account could store unlimited "post" photos
(500 KB each) and fill the free 1 GiB. Post photos now need an approved shop.

## 3. Input, XSS and rate limiting

- No HTML is ever rendered from user text (Flutter draws text, it doesn't
  interpret markup), so script injection has nothing to inject into.
- No SQL: Firestore has no query language to inject into. Every write is
  type- and length-checked in the rules; unknown fields are refused.
- Links: shop names and posts refuse URLs; the Maps link must be `https://` on a
  Google Maps host before it is ever opened.
- Rate limiting: Firestore has no per-user rate limit on Spark. The real fix is
  **App Check** (free), which makes Firebase refuse requests that don't come from
  the real app. Needs a reCAPTCHA Enterprise key and a small app change.

## 4. Configuration and headers

- HTTPS only (Firebase Hosting). CORS: the app has no API server of its own;
  Firebase services handle CORS, nothing to configure.
- **Added:** HSTS, a Content-Security-Policy that blocks framing, plugins and
  `<base>` tricks, and a Permissions-Policy (no camera, mic or payment; location
  only for this site). Already had nosniff, Referrer-Policy, X-Frame-Options.
- Debug: CI builds `--release`. The admin-preview flag is off in the live build.

## 5. Database and dependencies

- All 12 app packages are at their latest version (checked against pub.dev
  2026-12-11) and all are used. Dependabot checks weekly.
- **Fixed:** the deploy workflow used movable tags for third-party actions that
  receive the deploy key. They are now pinned to exact commits. The old feature
  branch no longer deploys to the live site.
- `app/` (old Java prototype) is unused by the live app. Kept on purpose as
  portfolio history.

## 6. Load: what happens with 10,000 users

Firestore itself handles 10k users easily (1M connections per database). The
limit is the **free plan quota**, which resets at 17:00 Tokyo time:

| Free quota (Spark) | Rough use per customer visit (50 shops) | Free plan lasts for |
|---|---|---|
| 50,000 reads / day | ~100 reads (shops + posts) + ~10 photos | ~400 visits / day |
| 20,000 writes / day | 1 per shop opened (view counter) | ~10,000 shop opens |
| 10 GiB Firestore download / month | ~1-2 MB of photos | ~5,000-10,000 visits / month |
| Hosting 360 MB / day | ~4-5 MB app download on a first visit | ~70-90 new visitors / day |

When a quota runs out, the app stops loading data until 17:00 JST. Also, every
seat update by a shop is re-sent to every open app (1 read each).

**10,000 users in one day therefore needs the pay-as-you-go Blaze plan.** Estimated
cost at that scale (Tokyo prices): roughly 1-2M reads + photo and app downloads,
about **$5-15 per day**. Set a budget alert (e.g. ¥3,000/month) the day you switch.

No load test was run against production: on Spark it would only burn the day's
quota and take the app down. Firestore's own scaling isn't the bottleneck.

## 7. Backups and disaster recovery

- Spark: no scheduled backups and no point-in-time recovery. Data is replicated
  inside the Tokyo region by Google (survives disk/machine failure), but an
  accidental delete or a bad rules change that wipes data is not recoverable.
- Blaze: turn on **daily scheduled backups** (keep 7 days, a few yen per month at
  this size) and **point-in-time recovery** (any minute in the last 7 days).
- Until then: the admin can export from the console only on Blaze, so the
  practical safety net is keeping the rules tight (deletes are owner/admin only).
- Code and rules are in GitHub; the site can be redeployed from `main` at any time.

## Still open (owner actions)

1. Restrict the browser API key (section 1).
2. Turn on App Check with reCAPTCHA Enterprise (section 3), then enforce for Firestore.
3. In Auth settings: keep email enumeration protection on; set a password policy
   (min 8 chars).
4. Move to Blaze + budget alert before promoting the app widely (section 6).
5. Then enable daily backups + PITR (section 7).
6. Replace the full-admin deploy key with a key that has only the
   "Firebase Hosting Admin" role.
