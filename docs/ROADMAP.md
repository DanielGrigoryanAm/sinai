# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2026-11-29 — Onboarding: the 200 pt circle shows the app icon's Tiffany circle instead of the mountain photo (`assets/icon/logo.svg` → `assets/images/logo.png` 600 px via headless Chrome; `onboarding_screen.dart`, `lib/gen/assets.gen.dart` regenerated). Removed unused `bg-mountain.png`, `mountain.png`, `mountain_resized.png`. Seen in the iOS simulator.
- 2026-11-29 — Messages screen: title 32 → 24 pt, profile button 48 → 43 pt (person icon 24 → 22) (`chats_screen.dart`). Seen in the iOS simulator.
- 2026-11-29 — One look for empty and error states, as in Search messages: `common/state_message.dart` (`StateMessage`: icon in a round badge in the accent, title, softer subtitle, optional text button). Used in Search messages (search / nothing found / offline), chats list (no chats with Refresh, nothing found), a chat with no messages, chat media (no photos / no voice / could not load), Blocked people (none / could not load with Try again). New icon `AppIcons.offline` (Material wifi_off); new texts noMessagesHint, noPhotosHint, noVoiceHint, noBlockedPeopleHint, tryAgain in 7 languages; 'You haven't blocked anyone' lost its period. Not checked on a phone.
- 2026-11-29 — Fix: closing the profile photo viewer focused Your name and opened the keyboard. A tap on empty space unfocused with `FocusScope.of(context).unfocus()`, which leaves the field in the route's focus history, so the route gave it focus back on return; now `FocusManager.instance.primaryFocus?.unfocus()` (clears that history) in profile, chats list, new chat, create chat, new message, phone; the viewer also unfocuses before it opens. Not checked on a phone.
- 2026-11-29 — Profile → Your code: the code sits in a small rounded box (background colour, thin border), like inline code, so it reads as not editable next to Your name (`profile_screen.dart`). Not checked on a phone.
- 2026-11-29 — Fix: Chat colors → My messages did not change the bubbles in the chat — `message_bubble.dart` read the app's colour (`ThemeStore`), now the chat's (`context.colorTheme` under `ChatColorsScope`). Not checked on a phone.
- 2026-11-29 — Profile code row: Share is a plain icon right next to Copy at the row's edge (no IconButton padding, `profile_screen.dart`). Chat info sheet icons follow the app accent (row icons, media, rename pencil, copy/share code, remove member; chevrons stay grey, delete stays red; `chat_info_sheet.dart`). Not checked on a phone.
- 2026-11-29 — Invite links, Android: Share buttons send `https://sinaisar.app/u/<my code>` (Profile → Your code, next to copy) and `/c/<chat code>` (chat-ready screen, group info sheet next to copy); texts `sharePersonText`, `shareChatText` now with `{link}` (7 languages). The app opens them (`app_links`, `features/invite/invite_links.dart`: `/u/` → `openDirect` → chat, own link ignored; `/c/` → join → chat; before sign-in the link waits and runs after `linkOrSwitch`); `AndroidManifest.xml` intent-filter `autoVerify` for `/u/`, `/c/`, `flutter_deeplinking_enabled=false`. Site (deployed, Caddy restarted): `deploy/site/invite.html` for `/u/…`, `/c/…` (Caddyfile rewrite; code shown, Android tries the app by `intent://` and falls back to Google Play with `referrer=invite=u/CODE`; iPhone: 'coming soon'), `.well-known/assetlinks.json` with the debug key's SHA-256 (what release APKs are signed with now; Google's Digital Asset Links API sees it), `icon.png`. Not done: reading the Play referrer after install, iOS. Not checked on a phone.
- 2026-11-29 — Profile button on Messages has the chats' white 1.5 pt ring (as `ChatAvatar`), with a photo and with the person icon (`chats_screen.dart`). Not checked on a phone.
- 2026-11-29 — Default (Tiffany) background is now a light teal `#EDF8F7` instead of cream `#FFF8EC`, also first in the background picker (`theme_store.dart`, `color_theme.dart`, `app_colors_screen.dart`). Saved custom colors and other sets unchanged. Not checked on a phone.
- 2026-11-29 — App colors as sets: Profile → App colors shows 8 circles (Tiffany — default, matches the icon: accent `#0ABAB5`, background `#FFF8EC`, cards white; Sand — the old default; Ocean, Rose, Lavender, Sage, Coral, Graphite), one tap changes accent, background and cards together; a 9th rainbow circle switches to own colors and shows the three old pickers (Tiffany/cream added to them). `ColorPreset` + `ThemeStore.preset` (saved as `theme_preset`: a set id or `custom`; builds that saved only slot colors load as custom), Reset → Tiffany; `lightColorTheme` accent/background now the icon's. 3 new texts in 7 languages. Files: `theme_store.dart`, `color_theme.dart`, `app_colors_screen.dart`, `app_*.arb`. Not built, not checked on a phone.
- 2026-11-29 — New app icon: a Tiffany (`#0ABAB5`) circle with a cream speech bubble, the S cut through it (its ends run past the bubble into the background; the tail is drawn above the S, the S clipped 2 units wider than the bubble so no light seam shows). Sources `assets/icon/icon.svg` (full square, cream `#FFF8EC` plate: iOS, older Android, Play), `foreground.svg` (Android adaptive layer, circle fills the 72 dp mask), `icon_round.svg`; rendered to 1024 PNG with headless Chrome; `play_store_512.png` for Google Play. `pubspec.yaml` `flutter_launcher_icons` now uses them (adaptive background `#FFF8EC`, `adaptive_icon_foreground_inset: 0` since the layer is already sized to the mask); generated Android mipmaps/drawables/`colors.xml` and the iOS AppIcon set. Run the generator with `flutter pub run flutter_launcher_icons` (`dart run` fails on native assets). Not built, not seen on a phone.
- 2026-11-29 — Report and block (store rules: Google Play UGC, App Store 1.2). Backend (`../sinai-go/internal/safety/`, migration 0010 `blocks`/`reports`, deployed): block/unblock/list, reports of a message or a person (message copied), push to `MODERATORS` (Daniel's id in the server `.env`); a blocker no longer gets the blocked person's messages (pages, search, media, live events, pushes, list preview, unread) or calls ("busy"); smoke +16 checks, all 126 pass. App: message menu Report / Block on others' messages (`message_menu.dart`, `message_bubble.dart`, `chat_screen.dart`), person profile Report / Block / Unblock (`person_profile_screen.dart`), report sheet with 8 reasons and "also block" (`features/safety/safety_actions.dart`), Profile → Blocked people (`blocked_people_screen.dart`) and Terms of use, onboarding line "By continuing, you agree to the Terms of Use and the Privacy Policy"; `SafetyApi` (`api/safety_api.dart`) keeps `blockedIds`, chat and chats screens follow it (`HideSenderEvent`); new texts in 7 languages; icons report/block are Material (`app_icons.dart`). Site: https://sinaisar.app/terms (no tolerance for abuse, 24 h review), policy and deletion pages mention reports. Checked by Daniel on his phone 2026-11-29: all works.
- 2026-11-29 — White screen at start of the SinaiSar APK fixed: `Firebase.initializeApp` threw `duplicate-app` because the new `google-services.json` lists two API keys and Android takes the first, while `firebase_options.dart` had the second; Android `apiKey` now matches (`firebase_options.dart`). Seen in logcat on Daniel's phone; after the fix the APK opens the welcome screen there. Sign-in and the rest then checked by Daniel.
- 2026-11-29 — Account deletion: backend `DELETE /v1/me` (`../sinai-go/internal/account/`: one transaction deletes the user, chats they own, their one-to-one chats, every message they sent elsewhere, reactions/memberships/sessions/push tokens by cascade; then `chat.deleted`/`message.deleted`/`chat.updated` events, R2 files of those chats/messages/profile, and the Firebase user via Identity Toolkit with the FCM service account — `auth/firebase_admin.go`, permission checked on the server); `chats.Handler.Changed` exported; smoke test +9 checks (all pass), deployed. App: Profile → Delete account (confirm dialog, red row under Sign out) → `AuthApi.deleteAccount` + `deleteAccount()` in `account_link.dart` (clears the phone like sign-out, back to onboarding); Profile → Privacy policy opens https://sinaisar.app/privacy; 5 new texts in all 7 languages. /delete-account page now names the in-app button. Not checked on a phone.

## Done

- 2026-11-29 (from Recent changes): Public pages live: https://sinaisar.app/privacy (privacy policy, English) and https://sinaisar.app/delete-account (deletion by email to support@sinaisar.app within 30 days; deletes profile, sessions,…
- 2026-11-29 (from Recent changes): Domain sinaisar.app (Cloudflare Registrar, DNS only): backend at `https://api.sinaisar.app`, the old sslip.io address still served for earlier builds (Caddy `OLD_API_DOMAINS`), public site `https://si…
- 2026-11-29 (from Recent changes): App renamed Sinai → SinaiSar ("Sinai" is taken in the App Store; SinaiSar and sinaisar.com/.app are free): name under the icon (`AndroidManifest.xml`, `Info.plist`), camera/mic/photo permission texts,…
- 2026-11-28 (from Recent changes): Hint lines under settings sections removed everywhere (profile: code, name, appearance, account; language; new chat: join / make your own; create a chat; new message): `SettingsSection` has no `captio…
- 2026-11-28 (from Recent changes): Localization checked in the iOS simulator against the local backend (callbot test user) in hy, it, uk, de, ru: chats list, chat with call messages, notch menu and games, YouTube, message menu and reac…
- 2026-11-28 (from Recent changes): Localization: English (base), Russian, Ukrainian, German, Italian, Spanish, Armenian. Flutter gen-l10n (`l10n.yaml`, `lib/l10n/app_*.arb`, generated `lib/l10n/gen/`), ~300 strings moved out of ~45 fil…
- 2026-11-28 (from Recent changes): App bars clear beside the notch, as in a chat: `CustomAppBar` has no background of its own (tabs under it, as in Media, stay solid), and Profile, someone's profile, New chat, Create a chat, New messag…
- 2026-11-28 (from Recent changes): App bars in the chat's style everywhere: `CustomAppBar` is now a static notch (title in a white notch hanging from the top, not pullable; a droplet when there is no title) with the back tab on the lef…
- 2026-11-28 (from Recent changes): Calls, from Daniel's test logs: (1) answering a video call on a locked phone gave no camera — it opened while Android still took the app for hidden; now turning the camera off really closes it and on…
- 2026-11-28 (from Recent changes): Messages search after coming back from the profile: every tap's focus was dropped (keyboard flashed and closed). The screen took 'am I on top' from the router's notice, which may not come after the pr…
- 2026-11-28 (from Recent changes): Calls: the keyboard popped up on both phones when a call started. Likely the chat's message field kept focus with the keyboard hidden, and the window changes at call start (call service, lock screen,…
- 2026-11-28 (from Recent changes): Calls: answering on a locked phone dropped the call (server log: no accept, an end 4 s later). Causes: the Telecom call ended after answering and the app took that as a hang-up (fixed with the speaker…
- 2026-11-28 (from Recent changes): Calls: the speaker button did nothing (sound stayed in the earpiece, also in video calls, on both phones). Cause: `flutter_callkit_incoming.startCall` made every call a self-managed Telecom call (CallKit on iOS), and the…
- 2026-11-28 (from Recent changes): Calls tested by me: `sinai-go/cmd/callbot` (Pion WebRTC stand-in phone + Firebase stand-in, local server) against the app in the iOS simulator with a debug-only sign-in (`DEV_AUTH_URL` in `main.dart`,…
- 2026-11-28 (from Recent changes): calls step 7 — reconnect on network change (ICE restart, 'Reconnecting…'), 'bye' over a data channel, ringback on Android, proximity screen-off, video on headphones when connected (`call_service.dart`, `call_screen.dart`, `MainActivity.kt`, `AppDelegate.swift`); calls step 5 — Android rings with the app closed: silent high-priority FCM `call`/`call.answered`/`call.ended`, decline token without a session, `system_call.dart` with `flutter_callkit_incoming`; notch menu Games opens a second row (`notch_menu.dart`).
- 2026-11-28 (from Recent changes): notch text smaller (18→14, 13→11); notch menu Call icon first (`notch_menu.dart`); calls steps 2–3 — backend signalling (`internal/calls`, migration 0009 call messages, deployed) and voice calls in the open app (`call_service.dart`, `call_screen.dart`, call messages `_CallBubble`); incoming calls ring via own `sinai/ringtone` channel.
- 2026-11-27…28 (from Recent changes): calls step 1: own coturn TURN/STUN + `GET /v1/calls/ice` (details in `../sinai-go/deploy/DEPLOY.md`); security work deployed, build 1.0.0+2 (raise Remote Config `min_build` to 2 once installed); Firebase leftovers removed (functions deleted, Firestore/RTDB emptied, deny-all rules); server takes SSH keys only, Vimeo player stays on player.vimeo.com (`link_player.dart`); security work — Redis rate limits, code-guess limits, signed uploads with sweep, game/watch checks (`internal/ratelimit`, migration 0008); own profile photo full screen, photo menu on the camera badge (`profile_screen.dart`); Messages search no longer grabs focus on return (`chats_screen.dart`); profile button on Messages shows the user's photo, own profile cached (`auth_api.dart`); New chat and Create a chat screens in the profile's style (`start_chat_screen.dart`, `create_chat_screen.dart`); chat's photo menu icons in the accent colour (`message_field.dart`); deleted chats no longer flash back (`chat_bloc_backend.dart` `_gone`); chat colors split from app colors (`chat_colors_store.dart`); direct chats' info sheet without the member list, photo opens the profile (`chat_info_sheet.dart`); other people's profiles (`PersonProfileScreen`); message field icons from Flaticon UIcons 3.3.1 (`app_icons.dart`); profile tidied into sections (`common/settings_section.dart`); the New message screen's search top (`EdgeFieldBar`); one back button everywhere (`CustomAppBar` edge tab); the Messages search field is `RoundField`; Google-only sign-in, no anonymous
  accounts (app and backend), sign out; personal 8-character codes and
  direct chats (migrations 0005–0006); profile photos and the photo crop
  editor; offline cache and outbox with `clientId` against double
  messages (migration 0007); message search screen, shared `EdgeTab` /
  `RoundField`; colour emoji font; chess pieces kept in release builds;
  CLAUDE.md and this roadmap.
- Moved from Firebase (Firestore) to the own Go backend (`../sinai-go`):
  chats, messages, photos and voice (R2), online status and typing, games,
  push, quick reactions. Old and new app versions don't see each other.
- Notch: icon menu (games, YouTube), game boards, YouTube watch-together
  synced through the server, pull-to-full-screen with a progress bar.
- YouTube/Vimeo players inside messages; "Watch together" under YouTube
  links; paste button reads copied URLs natively on iOS.
- White bottom toasts (`showToast`) instead of snack bars.
- Update banner / blocking screen via Firebase Remote Config.
- Keep the account with Google (profile → Account).
- Gradle 9.1 / AGP 9.0.1 / Kotlin 2.3.20.

## Decisions

- Account deletion removes everything the person sent (messages, photos, voice, reactions in every chat) and the chats they created, not only the profile (2026-11-29, Daniel). Today the schema keeps messages of deleted users (`sender_id` SET NULL, `sender_name` kept), so the deletion code must delete them explicitly.
- Name: SinaiSar (2026-11-29). "Sinai" is taken in the App Store (a food app) and crowded in search; *sar* is Armenian for mountain. Ids `app.sinaisar.chat` (domain sinaisar.app).
- **No Apple sign-in**: an account made with Apple can't be restored after
  moving to Android.
- **No email + password**: anyone could make endless accounts with made-up
  emails. Only real identities (Google, later Telegram).
- **No phone sign-in for now**: every SMS costs money (`FeatureFlags.phoneSignIn`).
- **No WhatsApp sign-in**: there is no "Sign in with WhatsApp"; codes via
  WhatsApp Business API are paid.
- **Signing in is the gate**: no account without Google (later Telegram),
  no anonymous accounts in the app or the backend. The same Google
  account always brings the same Sinai account back. Anonymous accounts
  left from older versions are signed out; their data stays in the DB.
- The backend went live before the app release (almost no users yet):
  old app versions can no longer make accounts or sign in anonymously.

## Planned / ideas

- Invite links (Daniel's plan, 2026-11-29). Android done except the
  Play referrer (see Recent changes); left: read the Install Referrer on
  first start, iOS (Associated Domains), add Play's app-signing SHA-256
  and the own release key to `assetlinks.json`.
  - Personal: Profile → Your code gets a Share button next to Copy
    (`share_plus`, as in `chat_ready_screen.dart`), sharing
    `https://sinaisar.app/u/<user code>`. Group: the Share button on the
    chat-ready screen (and in the chat's info) shares
    `https://sinaisar.app/c/<chat code>` instead of the bare code.
  - App installed: the link opens the app (Android App Links: intent-filter
    with `autoVerify` + `assetlinks.json` on the site with the signing key's
    SHA-256 — the own release key and Play's app-signing key; iOS
    Universal Links need Associated Domains = Apple Developer account).
    `/u/` opens the existing direct chat with that person or creates it
    (same as New message by code); `/c/` joins the group by code (or opens
    it if already a member). Not signed in yet: keep the link, act after
    sign-in.
  - App not installed: the site page `/u/…`, `/c/…` sends Android to
    Google Play (`…/details?id=app.sinaisar.chat&referrer=u%3D<code>`),
    iPhone to the App Store, a computer sees the code and both store links.
  - After install + sign-in the chat is already there (deferred link):
    Android reads the Play Install Referrer on first start (works only when
    installed from that Play link, so testable from Play's internal testing
    track, not with a sideloaded APK). iOS has no referrer: options are the
    clipboard (the page copies the link, the app asks to paste on first
    start) or the site keeping the code for the visitor's IP for ~1 h and
    the app asking the backend once (best effort). Firebase Dynamic Links
    is shut down; no Branch/AppsFlyer. Daniel, 2026-11-29: on iPhone it is
    enough if the second tap on the link (after install) opens the chat.
- Moderation tools: today reports are read and acted on by hand in the database (see `../sinai-go/CLAUDE.md`, internal/safety); later a small admin screen to delete a message, suspend an account, mark a report resolved.
- Before the release: register `app.sinaisar.chat` in Firebase (Android with SHA-1/256, iOS with the APNs key), replace `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart` (`flutterfire configure`); link https://sinaisar.app/privacy in the stores, https://sinaisar.app/delete-account in Google Play's Data safety; Sign in with Apple (App Store rule 4.8); report/block for user content (rule 1.2); `PrivacyInfo.xcprivacy`.
- Calls, one to one (groups later, would need an SFU such as self-hosted
  LiveKit and a bigger server). Own WebRTC, no Agora-like services. Done:
  steps 1–5 and 7 (coturn, signalling, voice, video, Android ringing with
  the app closed, reconnects/ringback/proximity; contract in
  `../sinai-go/README.md`). Put off: 6) iOS CallKit + PushKit — needs the
  Apple Developer Program, a Team in the Xcode project, push
  entitlements, an APNs `.p8` key (Daniel) and a real iPhone; the backend
  then sends VoIP pushes straight to APNs. Also left: TURN over TLS on
  443 (shared with Caddy), camera glare, asking for Android 14's
  full-screen permission.
- Security, left from the 2026-11-28 review: database backups copied off
  the server (Daniel: not now); maybe the owner approving new members.
- Firebase App Check, at the release (needs Google Play and the own
  signing key; App Attest on iPhone). Plan agreed 2026-11-28: the app turns
  it on only with `--dart-define=APP_CHECK=true` (plain builds don't), the
  token goes in a header from `ApiClient`; the backend checks it (Google's
  keys, like sign-in) under `APP_CHECK=off|log|enforce` in `.env`, `off` by
  default. Rollout: register the apps in the console (Daniel), try the
  debug provider, build with the flag, `log` first, then `enforce`.
  After the release with signed uploads, raise `min_build`.
- Profiles, next: more than photo and name (bio, a Message button for
  group members, shared media), maybe opened straight from a direct
  chat's header.
- Direct chats, next: what "Delete chat" means there (now the one who
  opened it deletes it for both, the other only leaves).
- Firebase console (Daniel): turn off the Anonymous provider.
- Telegram sign-in: bot + Login Widget, verified by the Go backend, which
  issues a Firebase custom token; link it like Google.
- Check Google sign-in end to end on both phones (configs are in place;
  Android needs the release key's SHA-1 once there is a real signing key).
- Own release signing key for Android (now signed with the debug key).
  Then add its SHA-1 (and Play's app signing SHA-1) to the restricted
  Android API key in Google Cloud Credentials, or sign-in and pushes break;
  same for new package / bundle IDs.
- Real bundle/package IDs instead of `com.example.sinai` / `com.example.sinay`.
- Move app plugins to AGP's built-in Kotlin once Firebase and other
  plugins support it (now `android.builtInKotlin=false`).
- More link players (Twitch, Rutube…), if wanted.

## Not verified yet

- `test/live/chat_bloc_backend_test.dart` still signs in through the removed `/v1/auth/guest`; needs the fake-Firebase sign-in the smoke test uses.

- Red heart emoji on Android, chess pieces in the release APK (fixed,
  waiting for Daniel's phone check).
- Pausing video while recording voice; the game-starts-while-menu-open fix
  (needs a second person).
