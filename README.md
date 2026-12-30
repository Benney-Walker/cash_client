# Cash Client

Flutter mobile app for credit union collectors (the Penco system). Collectors use it in the field to record members' daily savings deposits and share purchases, and submit the day's collections to the office.

The app is a client of the `bankingbackend` Spring Boot API. It holds no business rules of its own; the backend enforces permissions and records every transaction.

## Status

| Area | State |
|---|---|
| Light and dark theme (yellow, black and white, Inter font; replaced Indigo Aurora 15 Dec 2026) | Done |
| Redesign in yellow, black and white (chosen 14–15 Dec 2026, project doc "Mobile Redesign — Screen Choices") | Done for all 13 screens; analyzed, tested and built by CI |
| Backend paths under `/api/v1` and the new error body (bankingbackend master, 22 Dec 2026) | Done |
| Device setup on the company backend's approved paths (its branch D, not merged yet) | Done in the app; works once that branch is merged |
| Home screen layout and bottom bar (Home, History, Settings) | Done. Record deposit and Submit work; today's totals and the 5 latest payments are live (design T1, 24 Nov 2026) |
| Settings: profile, theme choice (system / light / dark), app version and sign-out | Done |
| Sign-in (collectors only) and sign-out | Done. Tokens kept in secure storage |
| Automatic token refresh; back to sign-in when the backend ends the session | Done |
| One device per collector | Done: the phone's device ID at sign-in and refresh (backend, 23 Nov 2026, D36) |
| Member lookup: branch members' names and savings/shares accounts, saved for offline | Done (backend PR #14) |
| Savings deposits and share purchases | Done: held 1 minute on the phone (5 until 28 Dec 2026), then sent; sync in the background and the Outbox (backend, 23 Nov 2026) |
| Corrections within the minute | Done in the app (design C1): amount and account; no cancelling |
| Withdrawal requests | Removed (owner decision, 15 Nov 2026). Members withdraw at a branch office |
| Location tracking | Done (designs L1 and H-B, 24 Nov 2026): a point every 5 minutes while signed in, even with the app closed, and one with each payment; sent before payments (backend D34) |
| Transaction history | Done (design Y1 with the day switcher Y-A, 24 Nov 2026): the last 7 days' payments from the server, with each day's submission |
| Daily cash submission and session ending | Done (backend PR #14, decision D35). No rejection step: the approver records the cash counted |
| One app for many credit unions | Done (design M1, 4 Dec 2026): set up once with the credit union's code; the signed config gives its name and backend. Waiting for the company backend's production address and public key |

## Requirements

- Flutter SDK with Dart `^3.12.0` (see `pubspec.yaml`)
- Android SDK for device builds. Android package: `com.bynexlabs.cash_client`. Minimum Android 7.0 (API 24), required by `shared_preferences` (`flutter_secure_storage` needs 6.0)
- Each credit union has its own database on the phone, `cash_client_<creditUnionId>.db`, at version 5: member list (1), outbox (2), shared locks (3), outbox correction times (4), location points (5). The first credit union set up takes over the old `cash_client.db`
- Credit union setup: `cryptography` (Ed25519, pure Dart) checks the company backend's signed config
- Location: `geolocator` and `battery_plus`. The app asks for location "while using the app" only; a foreground service (with its notification) keeps the readings going while the app is closed. Google Play asks apps that use location in a foreground service to fill in a declaration and show a prominent disclosure (the L1 screen) before asking
- Android builds use core library desugaring (`android/app/build.gradle.kts`), which `flutter_local_notifications` needs
- A running `bankingbackend` with backend PR #14 at `0a3a68b` or later (23 Nov 2026): device ID at sign-in, payments final on arrival with `createdAt`/`updatedAt`, rotating refresh tokens, logout and the daily submission. Older backends don't accept what this app sends

## Run and test

```bash
flutter pub get
# normal: set up with a code; needs the company backend's address and public key
flutter run --dart-define=COMPANY_BACKEND_URL=https://company.example.com \
            --dart-define=CONFIG_PUBLIC_KEY=<the company backend's CONFIG_SIGNING_PUBLIC_KEY>
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080        # straight at one credit union's backend, no setup
flutter test
flutter analyze
```

**CI:** every push and pull request runs `.github/workflows/build.yml` on GitHub Actions (Flutter 3.44.0, JDK 17): `flutter pub get`, `flutter analyze` (infos count too), `flutter test` and `flutter build apk --debug`. A red run means the branch doesn't build or a test fails; the log names the file and line. Nothing is signed or deployed.

Normal builds get the credit union's backend from the signed config (see "Credit union setup"). The company backend's address and public key are passed when the app is built (Ben, 28 Dec 2026), all listed in `lib/config/app_config.dart`: `COMPANY_BACKEND_URL` (no trailing slash), `CONFIG_PUBLIC_KEY` (base64: the raw 32-byte key, or the X.509 form the company backend keeps in `CONFIG_SIGNING_PUBLIC_KEY`, so you can copy that value as it is) and, only if the company backend changed it, `CONFIG_KEY_ID` (default `bynex-config-1`). A build without the address or a valid key shows the setup screen saying it can't set up phones. The key must be the one the company backend you use signs with. `API_BASE_URL` is for developers only: it skips setup and talks straight to that backend, using the old `cash_client.db`. `10.0.2.2` is how the Android emulator reaches the computer it runs on; use the computer's LAN address for a real phone.

Debug builds may use plain `http` so a local backend works. Release builds use Android's default, which allows only `https`.

`test/theme/app_theme_test.dart` checks every text/background colour pairing in both modes against WCAG AA (4.5:1), plus the input outline (3:1) and the 48dp touch target. If you change a colour and a test fails, the colour is the problem, not the test.

## Code layout

One type per file (owner rule): every class, enum, mixin and interface has its own file, with nothing nested. Where a screen or model has helpers, they are `part` files of it (`part of 'home_screen.dart';`, named `home_screen_today_card.dart` and so on), so private helpers stay private to that screen and its imports stay in one place. Every `if`, `for` and `while` body has braces.

## Credit union setup

Each credit union has its own backend; every credit union uses this app (project doc "New feature", owner decisions 4 Dec 2026). Code in `lib/provisioning/` and `lib/app/`.

- **First launch**: the app makes its own ID (a UUID, kept for good) and reads the phone's ID. With no config it shows **Set up this phone**, design M1 laid out like sign-in (14 Dec 2026): the header band, then the setup code the credit union was given (typed as `K7MQ-3XWP-9HDA`; case, spaces and dashes don't matter) and the warning that the phone will only work with that credit union and only Bynex Labs can change it.
- **Setup refused because the credit union is deactivated** (`403 CREDIT_UNION_INACTIVE`): "This credit union's access is suspended. Contact Bynex Labs."
- **Set up**: the app registers with the company backend (`POST /api/v1/device-registrations` with the app ID, the phone's ID, its maker and model as `deviceName`, e.g. "samsung SM-A155F", and `ANDROID`; the token is kept in memory), then sends the code (`POST /api/v1/device-activations`). An expired token (401) is renewed and the code sent again once. Answers are told apart by the company backend's error code (28 Dec 2026): `INVALID_SETUP_CODE` wrong code, `INVALID_REGISTRATION_TOKEN` expired token, `CREDIT_UNION_INACTIVE` credit union not active, `DEVICE_ALREADY_TIED` phone set up for another credit union (only Bynex Labs can release it), `INVALID_CONFIG` on a status check releases the phone; an unknown code is a general error; an answer without a code goes by its status as before; 5xx or no connection is "can't reach the setup server". These are the approved device paths (Ben, 23 Dec 2026), in the company backend's master since its PR #1 was merged (24 Dec; checked: same paths, bodies and statuses). A config may also carry `passwordResetUrl` (company backend PR #2); the app's check ignores claims it doesn't use, and the app doesn't read it yet.
- **Signed config**: the answer is a compact JWS signed with Ed25519. The app checks it against the public key in the build before keeping it and at every start: algorithm `EdDSA` only, the key ID, the signature, issuer `bynexlabs`, version 1, and that it was issued to this app ID and this phone's ID. The backend address must be `https` (plain `http` only in debug builds). A config that fails is deleted and setup shown again.
- **Storage** (owner decision): the app ID, the config exactly as received and a copy of the phone's ID (for the background sync, which can't read it) are in Android's secure storage, next to the sign-in session. Uninstalling removes them; setting up again with the same credit union's code gives a fresh config.
- **Using it**: sign-in, every API call and the background sync use the config's backend. The credit union's name shows on sign-in (under "Cash Client") and in Settings > About.
- **Status checks** (`POST /api/v1/device-status-checks`, company backend session log Part C.1.4, `status_check_schedule.dart`): at start, when the app comes back to the foreground (skipped if one succeeded in the last 5 minutes), every 30 minutes plus a random 0–5 minutes while it's in the foreground, and from Try again on the suspended screen. One at a time; failures wait for the next moment, with nothing shown. Released (or the config refused with a 401): the collector is signed out, the config deleted, and setup shown. Not reachable: the app carries on. An updated config (the credit union's name or backend changed) is checked and used.
- **Suspended** (company backend doc Part 3.4 and 3.7, owner decisions 5 Dec 2026): when Bynex Labs deactivates the credit union, the status check answers `SUSPENDED`, and the credit union's own backend answers every call with `403 SERVICE_SUSPENDED` (`SuspensionAwareClient` watches sign-in, refresh and every call, so it takes effect at once, even if the company backend can't be reached). The collector is signed out and the **suspended screen** (design B, "centred notice", 14 Dec 2026) shows: the app mark and the credit union's name in a slim header, a red stop icon, "This credit union's access is suspended. Contact Bynex Labs.", how many payments are waiting on the phone, and Try again. The config and app ID stay. Payments aren't marked refused; they wait and go once access is back. The app remembers the suspension, so it reopens on this screen, and the background sync skips while suspended. When the status check says `ACTIVE` again, the app returns to sign-in.
- **Payments after a release** (owner decision): each credit union's payments, members and location points live in its own database, so a phone moved to another credit union never sends them there. They stay on the phone and go only if it's set up for that credit union again; the setup screen says how many are waiting and for which credit union.
- **Before release**: build with the company backend's production address and public key (`COMPANY_BACKEND_URL`, `CONFIG_PUBLIC_KEY`). Until then the setup screen says the build can't set up phones.

## Sign-in

The screen is design A, "big header" (14 Dec 2026): the app mark, "Cash Client" and "Daily collections", then **Sign in** and the credit union's name in the header band; on the page, the hint, Staff ID and Password (labels above the fields, Show/Hide on the password), any message, and the **Sign in** button at the bottom, with nothing under it. Ben removed "Collectors only · Protected" (managers and agents sign in too) and "Version … · Powered by Bynex Labs" (Settings shows both) on 30 Dec 2026.

- Calls `POST /api/v1/auth/collector/login` with `staffId`, `password` and `deviceId` (the mobile sign-in endpoint since 14 Nov 2026; the desktop app uses `staff/login`, which refuses collectors). The backend returns `staffName`, `roles`, `authToken` and `refreshToken`. A wrong ID or password, or an inactive account, returns 401.
- **Managers and agents** (banking backend PR #44, 29 Dec 2026): collectors, agents and managers all sign in on the phone and record payments; only collectors are tied to one phone and only collectors submit a day. An account with none of those roles is refused ("This account can't use the mobile app.") and its tokens aren't kept. For a manager or agent, Home has an **Outbox** tile where Submit today was (Ben's design B; the Outbox row goes) and a black role badge by the name; Settings says "Manager · Staff ID …" or "Agent · Staff ID …". A manager chooses the branch with a **branch chip** under the member search, "Tarkwa branch ▾" (Ben's design A): it opens every branch (`GET /api/v1/branches`), their own first and marked "your branch" (from `GET /api/v1/staff/me`), and the list reloads with `GET …/members?branchId=`. Only the own branch's list is kept on the phone; another branch's needs a connection. The backend accepts a manager's payment for any branch's member.
- `deviceId` is the phone's own device ID, Android's `Settings.Secure.ANDROID_ID`, read through a platform channel in `MainActivity.kt` (`lib/auth/device_id.dart`). It needs no permission and survives reinstalling the app. The backend registers one phone per collector (owner decision 23 Nov 2026, D36): the first sign-in registers it, and another phone is refused (403) until the branch's agent or an administrator releases it. The ID is saved with the session and sent with every refresh, because the backend binds each session to its phone; that also lets the background sync refresh. If the phone gives no ID, sign-in says so and sends nothing.
- A 403 shows the backend's own message: "Only collector accounts can sign in here"; "This account is registered to another phone…"; "This account is locked after 5 wrong passwords…" (backend, 24 Nov 2026); or, once the collector's day has been approved, "…You can sign in again tomorrow" (backend, 15 Nov 2026). A response without a mobile role (collector, agent or manager) says the account can't use the mobile app. Either way any tokens are discarded, not stored. The backend still enforces permissions on every endpoint.
- The session (tokens, staff ID, name, roles) is stored with `flutter_secure_storage`, backed by the Android Keystore. The password is never stored. App backup is turned off so tokens never leave the phone.
- On launch, a stored session skips sign-in, so a collector stays signed in until they sign out or the backend ends the session.
- Signing out forgets the tokens on the phone at once, then calls `POST /api/v1/auth/logout` with the refresh token, so the backend ends the session and its tokens stop working (always 204). If that call can't get through, the session on the server runs out when its refresh token expires. Token lifetimes are set by the backend's `JWT_ACCESS_EXPIRATION` and `JWT_REFRESH_EXPIRATION`.

- **Server keep-alive** (Ben, 28 Dec 2026): while a collector is signed in, the app calls the credit union backend's public `GET /actuator/health` every 8 minutes (`ServerKeepAlive`), so a host that sleeps idle servers (Render's free plan sleeps after 15 minutes) doesn't stop it mid-day. It stops at sign-out and when approval of the day ends the session. It runs on the app's clock, so it continues with the app closed while location tracking keeps the app running (not after the day is submitted). A failed call (no connection) is skipped. The company backend isn't pinged.
- **Messages in the header** (Ben's design, 29 Dec 2026): sign-in errors, the backend's answers, the Forgot password? notes and the session-ended notice show in the yellow (dark: black) header band, not in the form, so the page never grows and Sign in stays where it is. With a message, "Cash Client / Sign in" slides up and out and the message (a round "!" for an error, "i" for a notice, in the header's big text) slides up into its place; when it goes, they slide back. The band keeps its height (a message longer than it makes it taller). Normal messages stay 6 seconds; the session-ended notice stays 2 minutes, so a collector whose day was approved sees that they can sign in again tomorrow. Tapping a message closes it; a new attempt replaces it. Field checks ("Enter your staff ID") stay under their fields.
- **Forgot password?** (design A, 28 Dec 2026): an underlined link, right-aligned under the password field. It opens the credit union's password reset website in the phone's browser, with `?staffId=` when a staff ID is typed (added alongside any query the address has). The address comes only from the signed config's optional `passwordResetUrl` claim (company backend PR #2: `https://`, any path, no query or fragment; left out for a credit union without one). An address that isn't `https://` (`http://` is accepted only in debug builds) counts as none, and the config still works. Without an address the header shows "Your credit union hasn't set up password reset yet. Ask your office to reset your password."; if no browser opens it, the header says so. Developer builds (`API_BASE_URL`) have no config, so no address. A config refreshed by the status check updates the address. Opened with `url_launcher`; the manifest's `<queries>` lists https links for Android 11+.

Code: `lib/auth/` (`auth_api.dart`, `session_manager.dart`, `session_store.dart`, `login_screen.dart`, and the sign-in messages in `sign_in.dart`), the error mapping in `lib/api/api_exception.dart`, and the sign-in/home switch in `lib/main.dart`.

## Token refresh

Calls to protected endpoints go through `AuthenticatedClient` (`lib/api/authenticated_client.dart`). Future features use it instead of a plain `http.Client`.

- It adds `Authorization: Bearer <access token>` to every request.
- On a 401 it calls `POST /api/v1/auth/collector/refresh` with `{"refreshToken": …}`, saves both new tokens and replays the request once, body included. That endpoint accepts only collector refresh tokens. Requests that hit a 401 at the same moment share one refresh call.
- The saved `deviceId` goes with every refresh; a different or missing one gets a 401 for a session bound to a phone. Sessions saved by builds before 24 Nov 2026 have no ID and refresh without one.
- Refresh tokens rotate (backend PR #14, 15 Nov 2026): the response is `{ "authToken", "refreshToken" }` and the refresh token sent is used up. The access token must have the shape of the backend's signed JWTs (three dot-separated parts) and the refresh token must be present; anything else, such as a proxy error page, is an unexpected response and nothing is saved.
- Spending a used refresh token again ends the whole session on the backend, so the app is careful never to:
  - The open app and the background sync each have a session manager, in separate isolates. Only one refreshes at a time, through a lock row (`app_locks`) in the app's SQLite database with a 40-second lease (`lib/auth/refresh_lock.dart`). Each first re-reads the stored session: if the other already refreshed, it takes those tokens instead of refreshing; if the other found the session ended, it ends here too.
  - A refresh that doesn't get through is retried once, straight away, with the same token. The backend accepts that token again for 30 seconds after a refresh whose response was lost, and refresh requests time out after 10 seconds so the retry lands inside that grace.
- When the refresh gets a 401 (refresh token expired, revoked or reused, collector deactivated, or the day's submission approved), the session ends: the tokens are cleared and the app returns to sign-in with "Your session has ended. … If today's collections were approved, you can sign in again tomorrow."
- If the refresh can't reach the server, the session is kept, so a collector isn't signed out for being offline.
- A 403 is passed straight through. It means the role isn't allowed, and a new token wouldn't change that.
- Multipart and streamed requests can't be replayed: on a 401 they still trigger a refresh, but the caller gets the 401 and has to retry.

## Home screen

After sign-in, a bottom bar switches between Home, History and Settings (`lib/home/home_shell.dart`). The tabs stay alive, so switching keeps each tab's scroll position.

Home (`lib/home/home_screen.dart`) is design B, "today card and action tiles" (14 Dec 2026):

- The header band, running under the status bar: a greeting for the time of day and the collector's name, shown in normal case (the backend sends it in upper case).
- Today's collections on a grey card (design T1, 24 Nov 2026): the total, Savings and Shares tiles side by side, "14 payments · 2 on this phone", and, when the server couldn't be reached, "Updated 10:44 · offline".
- Two square tiles: **Record deposit** (the screen's one main button) and **Submit today**. (Collector withdrawal requests were removed, owner decision 15 Nov 2026.)
- Under them, an **Outbox** row, only when payments are waiting on the phone or were refused: "3 waiting · 1 refused", opening the Outbox (design R2, 15 Nov 2026).
- **Recent**: the 5 latest payments, newest first, with **See all** opening the History tab. Each row shows the member's initials and name, Savings or Shares, the account number and the time, the amount, and where it stands: "Can correct · 4:12" or "Sends when online" (on the phone; tapping opens the Outbox), Refused, Completed or Failed.

While location is off or not allowed, the **Record deposit** tile becomes **Turn on location to record**, with "Location is off. Payments can't be recorded." beneath it (design H-B, 24 Nov 2026; see Location tracking).

**Record deposit** opens the payment flow (below), and **Submit today** the Submit today screen (see Submitting the day). Once the day is submitted, Record deposit says no more payments can be recorded until it's approved, with a View link back to the submission.

Today's figures (`lib/home/today.dart`, owner decisions 24 Nov 2026):

- They're the server's day summary (`GET /api/v1/collectors/me/payments`) **plus the payments still on the phone**, because that cash is already collected and it's what Submit hands in. A payment both lists is counted once. Refused payments show in the list but aren't counted: the server didn't take them. Failed payments count in the number but not the money, as on the server.
- Downloaded when home opens, after every sync that sent a payment (or that got through after a failed download), and on pull-down, which syncs first.
- Each download is saved on the phone (`sync_meta`). Offline, the one from today is used with "Updated 10:44 · offline"; with none, only the phone's payments count ("Only payments on this phone · offline"). A server error says "couldn't update" instead.
- Only today's payments, by the phone's recording time (Accra time, which is UTC). Cleared at sign-out and when the session ends.

History (`lib/home/history_screen.dart`), design Y1 with the day switcher Y-A (owner decisions, 24 Nov 2026), laid out as design A, "day switcher in the header" (14 Dec 2026):

- The header band with the title and round arrows to step between **today and the 6 days before it** (7 days in all, owner decision) around "Today · Tue 24 Nov" and that day's total and payment count.
- Filter pills: All, Deposits, Shares (Withdrawals was dropped with collector withdrawal requests, 15 Nov 2026). A filter narrows the list, the count and the total. The selected pill is in the main-button colours (the theme's `chipTheme`).
- The day's payments as the server has them (`GET /api/v1/collectors/me/payments?date=`), newest first, in the same rows as home's Recent; failed ones show the server's reason. **Payments still on the phone aren't in History** (owner decision, 15 Nov 2026, confirmed 24 Nov): home and the Outbox show them.
- Above them, on a grey card, the day's submission if there was one (`GET /api/v1/collectors/me/submissions`, the latest ten): "Waiting for approval" with the cash to hand in, or "Approved 17:40" with the cash counted.
- A day is downloaded the first time it's shown and kept while signed in; opening the tab downloads the shown day again, and pulling down refreshes it. Offline, it says so with **Try again**. Nothing is saved on the phone, so History is gone once the session ends (approval ends it).

If the session ends while a screen is open on top of the tabs (such as the payment screens), the app closes it and goes back to sign-in.

## Recording a payment

Design P1, "two screens" (15 Nov 2026), in `lib/collector/`. Collectors record two kinds of payment, matching the backend's `CollectorPaymentType`: a **savings deposit** (into the member's savings account) and a **share purchase** (into their shares account).

1. **Choose member** (`member_picker_screen.dart`), design B (14 Dec 2026). The branch member list from `GET /api/v1/collectors/me/members`: names and savings/shares account numbers only, never other member details. The search box (name or account number) sits in the header band; each row shows the member's initials, name and a chip per account ("Savings 1002345678"), which also tells apart members with the same name.
2. **Record payment** (`record_payment_screen.dart`), design B (14 Dec 2026). The member in the header; "Savings deposit" or "Share purchase" as cards with their account numbers (only the types the member has an account for), the amount in GH₵, large in the middle, and an optional note (up to 500 characters). Amounts are cedis and pesewas, 2 decimal places (owner decision, 15 Nov 2026), up to GH₵ 999,999,999.99.
3. **Confirm payment** (`confirm_payment_screen.dart`). Member, account and amount are checked before the payment is kept; only this screen records it. Edit goes back. **Record payment** first takes the payment's location point (see Location tracking); if there's no location to be had, the payment isn't saved and the screen says why.
4. **Saved on this phone** (`payment_saved_screen.dart`), design C1 (24 Nov 2026). Every payment is held on the phone for **1 minute** (owner decision, 23 Nov 2026: 5 minutes; Ben cut it to 1 on 28 Dec 2026), shown as "Can correct · 0:42". **Correct** reopens the Record payment form filled in, titled "Correct payment", where the collector changes the amount or moves it to the member's other account (savings or shares). The note can't change, the minute doesn't restart, and there's no cancelling (owner decisions, 24 Nov 2026). After the minute it's sent once there's a connection; when the server has it, the chip says **Sent**. Done (or back) goes home, never to the confirm screen.

Corrections (`correct_payment.dart`): the member's accounts come from the branch list saved on the phone (if the member isn't in it any more, only the amount can change). A correction made too late, because the minute ran out or the payment is already being sent, is refused on the phone with "The time to correct it is up, so this payment can't be changed. It's sent as it was." The backend has no correction endpoint any more: what arrives is final.

Sending (`collector_api.dart`, from the sync):

- `POST /api/v1/collectors/me/payments` with `idempotencyKey`, `type` (SAVINGS or SHARES), `accountNumber`, `amount`, optional `description`, and the phone's `createdAt` (when it was recorded) and `updatedAt` (its last correction, the same if never corrected), through the authenticated client. The backend applies it on arrival: `COMPLETED`, or `FAILED` if the account was frozen meanwhile (backend, 23 Nov 2026). The phone's `createdAt` decides the collector's day. A new payment answers 201 and a resend of the same key 200 (backend PR #33, 24 Dec 2026); the app takes any 2xx as success.
- The amount is held as whole pesewas (`lib/common/money.dart`) and written into the JSON as an exact decimal literal such as `50.50`, so it reaches the backend's `BigDecimal` without passing through a floating-point number.
- Each payment gets a random UUID idempotency key when the confirm screen opens. Every attempt to send it uses the same key, so the backend never records it twice. A correction keeps the key: it happens before the payment is ever sent.
- When the backend refuses a payment, it moves to the Outbox's refused list with the backend's own message, word for word, for example "This member's first deposit must be made at the office" (409), "This member isn't in your branch" (403), or an account that isn't active (409).

Member list on the phone (`member_cache.dart`, `member_directory.dart`):

- Saved in SQLite through `sqflite` (owner decision, 15 Nov 2026), in `cash_client.db`: tables `members`, `member_accounts` and `sync_meta` (when the list was downloaded). Each download replaces the whole list in one transaction.
- The picker shows the saved list straight away and downloads a fresh one in the background. Offline, the saved list still works, with a notice saying when it was saved; with nothing saved, it offers Try again.
- The list is cleared when the collector signs out or the session ends.
- The SQLite code itself isn't covered by tests (that needs a native SQLite library on the test machine); the logic around it is tested with an in-memory cache.

History (above) lists the payments the server has, by day.

## Submitting the day

- **One submission per day** (banking PR #46, 30 Dec 2026): each submission covers one day (`collectionDate`), and a missed day can be submitted later. Only a waiting submission of **today** closes the day; a missed earlier day waiting doesn't stop recording. The app looks for today's among the latest 5 submissions, and History shows a submission on the day it covers. From a backend without `collectionDate`, everything works as before.

Design D1, "Submit screen" (16 Nov 2026), in `lib/submission/`, against backend PR #14 (decision D35, 15 Nov 2026).

- **Before submitting** (`submit_day_screen.dart`): the screen first sends whatever is ready in the outbox, then loads today's totals (`GET /api/v1/collectors/me/payments`: count, savings, shares, total) and the latest submission. It is design B, "total in the header" (14 Dec 2026): the total and count in the header band, savings and shares as rows below, and a check on the phone's payments as a coloured note: nothing on this phone ✓; "2 payments on this phone (GH₵ 70.00) · sent when you submit"; or refused payments, "call your admin", which opens the Outbox. (The 10-minute window check went with the backend's window, 23 Nov 2026.)
- **Refused payments block Submit** until the admin sorts them out (owner decision, 16 Nov 2026), because the backend doesn't know about them and the submission's expected cash would leave them out. Tapping it says why instead of sending.
- **Submitting** asks for confirmation ("You'll hand in GH₵ …", including the payments still on the phone, which "are sent first, so they can't be corrected after this"), then **sends every payment still on the phone, held ones too** (the backend asks for this, 23 Nov 2026), and only once the server has them all sends `POST /api/v1/collectors/me/submissions`. If any couldn't be sent, nothing is submitted and the screen says so. The backend's refusals are shown word for word, for example "…You can submit after 17:50". Sending it again while waiting returns the same submission (201 the first time, 200 after, since backend PR #33), so a retry after a lost response is safe.
- **Waiting for approval**: the same screen shows a "Waiting for approval" chip, the cash to hand in (the backend's `expectedAmount`), when it was submitted, the payment count, and any failed payments counted separately. It checks the latest submission every 30 seconds.
- **Approval** (by the branch's agent or an administrator, with the cash counted; there's no rejection) ends all the collector's sessions at once. The next request gets a 401, the refresh is refused, and the app returns to sign-in. Signing in is refused (403) for the rest of the day, with the backend's message.
- **The day closed on the phone** (`day_closure.dart`): the app keeps a note in `sync_meta` while a submission waits, so Record deposit can explain the day is closed instead of taking a payment offline that the server would refuse. The note is updated from the backend at sign-in and on the submit screen, and cleared when the session ends.

## Payments on the phone and sync

Owner decisions of 15 and 23 Nov 2026, built in `lib/outbox/` and `lib/sync/`.

On the phone:

- Every confirmed payment is saved in the `outbox` table of `cash_client.db` with the phone's `createdAt` (in UTC), its `updatedAt` and its idempotency key, and held for its minute (see Recording a payment). Online or not makes no difference to that.
- After the minute it's sent with `createdAt` and `updatedAt`; without a connection it waits longer. The backend accepts phone times up to 5 minutes ahead of its clock.
- Times go to the backend as Accra time, which is UTC all year.
- The database is at version 5: version 4 added `updated_at` to the outbox, version 5 the `location_points` table.

Sync (`payment_sync.dart`):

- The phone's location points go first (`lib/location/location_sync.dart`), because the backend refuses a payment without a point within 15 minutes of it. If they don't all get through, no payment is sent that time, so none is refused for a point still on the phone.
- Each payment is sent on its own. A refusal (400, 403, 404, 409 or another 4xx) never stops the others: the payment stays in the outbox with the backend's reason, and the collector gets one phone notification ("Payment refused … Report it to your admin").
- Refused payments are tried again automatically on every sync (owner decision, 15 Nov 2026), without notifying again. Once the office fixes the cause, the next sync sends it.
- No connection, a timeout, a 5xx or an ended session isn't a refusal: the payment just waits for the next sync, with no notification. No connection or an ended session stops the sync; a 5xx on one payment doesn't stop the rest.
- Sent payments are removed from the outbox.
- The app and the background sync can run at once. Each payment is claimed in the database for 2 minutes before it's sent, so the two never send the same one at the same moment, and a correction can't land while it's being sent.
- Before submitting, the sync sends held payments early too (`run(includeHeld: true)`).

When it syncs (`sync_scheduler.dart`, `background_sync.dart`):

- While the app is open: at sign-in and launch, when the app returns to the foreground, when the phone gets a connection (`connectivity_plus`), when a held payment's 5 minutes are up, when the collector taps **Try again now** in the Outbox, and before submitting.
- While the app is closed: Android's WorkManager (`workmanager`) runs a sync about every 15 minutes whenever there's a connection, plus one when each payment's 5 minutes are up. Android may run these a little late, so a closed app can send a payment some minutes after its 5 minutes.
- Only the signed-in collector's payments are sent. Signing out, or the session ending, keeps them on the phone; they go after the same collector signs in again (owner decision, 15 Nov 2026). Sign out warns when payments haven't been sent.
- A payment created before the collector's latest submission is refused by the backend (409), so the app stops Record deposit while a submission waits (see Submitting the day).

The Outbox (`outbox_screen.dart`), design R2 (15 Nov 2026), laid out as design B, "count tiles and cards" (14 Dec 2026): counts in the header band, then the payments as cards.

- Refused payments first, as red-outlined cards with the backend's reason and when they were recorded and refused, and **Try again now** at the bottom. They can't be changed or removed on the phone (owner decision, 15 Nov 2026); the admin sorts out the cause.
- Then the payments on the phone: "Can correct · 4:12" with **Correct** during their 5 minutes, or "Sends when online" after.
- Tapping a refused-payment notification opens the Outbox. The notification permission (Android 13+) is asked for when the first payment is saved.

The outbox SQLite code, WorkManager and notifications aren't covered by tests; the sync rules, the screens and the flow are, with in-memory stand-ins.

## Location tracking

Backend D34 (23 Nov 2026) and owner decisions of 24 Nov 2026, in `lib/location/`.

- **What's recorded**: a point every 5 minutes while a collector is signed in and their day isn't submitted, and one with each payment, carrying the payment's idempotency key. **Only the payment points go to the server** (Ben, 30 Dec 2026): the 5-minute points stay on the phone, the latest 3 only, so a payment that can't get a fresh reading (indoors) uses the most recent one. Older 5-minute points are deleted as new ones come. Each point has latitude, longitude, the phone's accuracy in metres, the battery level and the phone's time (`location_tracker.dart`).
- **With the app closed**: tracking keeps going through a foreground service with a notification that stays showing, "Penco Collector · Recording your location while you collect" (owner decision). It stops at sign-out, when the session ends (approval ends it) and when the day is submitted.
- **Accuracy** (Ben, 30 Dec 2026): Android often hands over the 5-minute reading from the cell tower (500 m or worse; of the first 59 tracked points, 39 were over 100 m, while payment points were 8–9 m). A reading worse than 30 m now asks for a fresh GPS reading, as payments do: up to 3 tries within 30 seconds, stopping at one within 30 m, and the most accurate is kept. If none comes (indoors), the best reading is still sent with its accuracy, so the trail has no gap.
- **Keeping it going** (29 Dec 2026, after Ben's map showed 2 points in 2½ hours): an error from the location stream no longer stops tracking; only location switched off or permission taken away does, through the access check. When the collector comes back to the app, tracking the phone ended starts again, and tracking with no point for 15 minutes is restarted (Android only lets the location service start while the app is on screen). A phone's battery saver can still stop the app in the background.
- **Before Android's prompt**: the disclosure screen, design L1 (`location_disclosure_screen.dart`), says what's recorded, that the branch sees it with the payments, that the battery level goes with it, when it stops and that a notification shows. **Turn on location** shows Android's prompt; **Sign out** is the other way out. If the collector says no, the screen stays and says payments can't be recorded without it; if they said no for good, the button becomes **Open settings**. The screen isn't shown once the day is submitted.
- **No recording without location** (owner decision): while location is off or not allowed, home shows **Turn on location to record** (design H-B), which shows Android's prompt, the app's settings or the phone's location switch, whichever is needed. The app notices when the collector comes back.
- **The payment's point** (save first, read after; Ben, 28 Dec 2026): with a point from the last 5 minutes (tracking takes one every 5; Ben cut the window from 10 on 28 Dec 2026), the payment saves at once and its own fresh reading is taken and saved in the background. Every payment gets its own point (Ben, 29 Dec 2026: the office map showed no payment pins): without a fresh reading (indoors), a copy of the most recent point on the phone, usually the latest 5-minute point (Ben, 30 Dec 2026), at the time it was taken; else the phone's last known position if taken within 5 minutes. Without a recent point, Record payment waits for a fresh reading, up to 20 seconds, then takes a last known position from the last 5 minutes; if neither, the payment isn't saved: "Can't find your location. Step outside and try again."
- **Sending** (`location_sync.dart`): `POST /api/v1/collectors/me/locations` with the payment points, up to 500 a call, oldest first, before any payment, on every sync (each 5-minute point also starts a sync, which sends any waiting payments and their points). Offline points wait on the phone (`location_points` table) and go with the next sync, in the app or the background one. The backend stores a point sent twice only once. A point it rejects as invalid (400, such as a phone time in the future) is dropped so it can't block the rest; any other refusal keeps them all. Sent points are kept a day, only so the app knows when it last had a location.
- Points belong to the collector who was signed in, and like payments they're kept through a sign-out until that collector signs in again.
- The office sees where each payment was recorded (since 30 Dec 2026 there is no 5-minute trail between payments) (backend, administrators and the branch's agents); the backend keeps points 90 days.

The geolocator and battery code isn't covered by tests (it needs a phone); the tracking rules, the sync, the screens and the flow are, with stand-ins.

## Settings

The Settings tab (`lib/settings/`), design A, "grouped list" (Ben, 29 Dec 2026; it replaced the 14 Dec "profile in the header" page):

- **Header band:** the collector's initials (in the mark colours, like the "CC" mark), name and "Collector · Staff ID …".
- **Your work:** the credit union the phone is set up for; Location (Recording, On, or Off in red); Waiting to send (All sent, how many payments are on the phone, and how many were refused, in red).
- **Display:** Theme shows the choice; tapping it opens a chooser with System (follow the phone, the default), Light or Dark and what each means. The change applies straight away and is saved on the phone with `shared_preferences`, then read before the first frame at launch so the app doesn't flash the wrong theme. It's a phone setting, not tied to the collector, so it stays after sign-out.
- **About:** the version alone, such as "1.0.0", without the build number (Ben, 29 Dec 2026), with "Powered by Bynex Labs" in small grey text, right-aligned just under it (Ben, option A of three, 29 Dec 2026). It's the part of `pubspec.yaml`'s `version:` before the "+", which the build makes the app's version; the app reads it with `package_info_plus`. The sign-in, setup and suspended footers show the same.
- Rows sit in rounded groups with yellow icon tiles; **Sign out** stands apart at the bottom, outlined in red.

## Theme

Code lives in `lib/theme/`:

- `app_colors.dart`: the raw palette (yellow #FFCC00, black #111111, white, greys, status colours). Widgets shouldn't use it directly.
- `app_theme.dart`: `AppTheme.light` and `AppTheme.dark`, plus button, field, switch, pill, bottom bar and app bar styling.
- `app_brand.dart`: `AppBrand.of(context)` for the header band (yellow in light mode, black with a thin yellow line in dark mode), the "CC" mark colours and the soft yellow note.
- `app_status_colors.dart`: `AppStatusColors.of(context)` for status colours, which have no place in Material's `ColorScheme`.

Shared pieces built on them, in `lib/common/`: `BrandHeader` (the header band, under the status bar), `ScreenHeader` (back, title, subtitle and anything below them in the band), `PrimaryButton` (the main button: black in light mode, yellow in dark mode), `QuietCard` (flat grey panel), `AppMark` ("CC" tile), `InfoNote` (soft yellow or red note with an icon), `InitialsAvatar` and `MemberHeaderLine`. No gradients, glass or decorative shadows.

**The phone's status and bottom bars** (Ben, 28 Dec 2026) stay on screen but have no colour or shade of their own (`AppTheme.systemBars`: transparent, no contrast scrim), so they take the app's colours: the header band shows through the status bar, and the page, or the bottom tab bar, through the bottom bar. Icons on them are dark on light colours and light on dark ones. The app draws behind both bars on every Android version (`SystemUiMode.edgeToEdge` in `main.dart`, as Android 15 always does), and every screen keeps its content between them: the header pads below the status bar, the tab bar and button bars sit above the bottom bar, and forms and lists end above it. On Android 7 (API 24–25) Android can't make the bottom bar's buttons dark, so they stay white.

The chosen designs and every colour are in the project doc "Mobile Redesign — Screen Choices" and on the design canvas it links.

App name and icon: "Cash Client" under the icon (24 Dec 2026, as the desktop app), and a yellow map pin with the cedi sign, standing on a small ring, on black (chosen 15 Dec 2026). It is an adaptive icon with a themed (monochrome) layer for Android 13+, plus round PNGs for older launchers. The splash screen shows it in the middle of the page colour. The source artwork, the 512 px store icon and how to regenerate everything are in `assets/icon/README.md`.

Font: Inter, bundled in `assets/fonts/inter/` (licence in `OFL.txt` there), so the app matches the desktop app on every phone.

Surface roles, used the same way in both modes:

| Role | Use |
|---|---|
| `colorScheme.surface` | Page background |
| `colorScheme.surfaceContainerLow` | Cards on the page, the bottom bar |
| `colorScheme.surfaceContainer` | Grey panels (`QuietCard`) |
| `colorScheme.surfaceContainerHigh` | Chips and initials on a grey panel |
| `colorScheme.outlineVariant` | Hairline borders |
| `colorScheme.outline` | Text field edges (3:1, for sunlight) |
| `colorScheme.onSurfaceVariant` | Secondary text |

Status colours map to the backend's `TransactionStatus` and the app's sync state:

| Status | Colour |
|---|---|
| COMPLETED, SMS sent | `success` |
| PENDING, not yet synced | `warning` |
| FAILED, rejected | `danger` |
| REVERSED, inactive | `neutral` |

Design rules:

- Green means success only. It's never used as a brand colour.
- A status always shows an icon and a label, not colour alone.
- Every main button is a `PrimaryButton`. Everything is flat: no gradients, glass or decorative shadows.
- Amounts are neutral, not green or red: GH₵ with 2 decimals and tabular figures.
- One primary button per screen.
- A deposit shows success only after the backend confirms it.
- Anything tappable is at least 48dp.
