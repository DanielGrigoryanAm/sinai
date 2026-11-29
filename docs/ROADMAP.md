# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2026-11-29 — New app icon: a Tiffany (`#0ABAB5`) circle with a cream speech bubble, the S cut through it (its ends run past the bubble into the background; the tail is drawn above the S, the S clipped 2 units wider than the bubble so no light seam shows). Sources `assets/icon/icon.svg` (full square, cream `#FFF8EC` plate: iOS, older Android, Play), `foreground.svg` (Android adaptive layer, circle fills the 72 dp mask), `icon_round.svg`; rendered to 1024 PNG with headless Chrome; `play_store_512.png` for Google Play. `pubspec.yaml` `flutter_launcher_icons` now uses them (adaptive background `#FFF8EC`, `adaptive_icon_foreground_inset: 0` since the layer is already sized to the mask); generated Android mipmaps/drawables/`colors.xml` and the iOS AppIcon set. Run the generator with `flutter pub run flutter_launcher_icons` (`dart run` fails on native assets). Not built, not seen on a phone.
- 2026-11-29 — Report and block (store rules: Google Play UGC, App Store 1.2). Backend (`../sinai-go/internal/safety/`, migration 0010 `blocks`/`reports`, deployed): block/unblock/list, reports of a message or a person (message copied), push to `MODERATORS` (Daniel's id in the server `.env`); a blocker no longer gets the blocked person's messages (pages, search, media, live events, pushes, list preview, unread) or calls ("busy"); smoke +16 checks, all 126 pass. App: message menu Report / Block on others' messages (`message_menu.dart`, `message_bubble.dart`, `chat_screen.dart`), person profile Report / Block / Unblock (`person_profile_screen.dart`), report sheet with 8 reasons and "also block" (`features/safety/safety_actions.dart`), Profile → Blocked people (`blocked_people_screen.dart`) and Terms of use, onboarding line "By continuing, you agree to the Terms of Use and the Privacy Policy"; `SafetyApi` (`api/safety_api.dart`) keeps `blockedIds`, chat and chats screens follow it (`HideSenderEvent`); new texts in 7 languages; icons report/block are Material (`app_icons.dart`). Site: https://sinaisar.app/terms (no tolerance for abuse, 24 h review), policy and deletion pages mention reports. Checked by Daniel on his phone 2026-11-29: all works.
- 2026-11-29 — White screen at start of the SinaiSar APK fixed: `Firebase.initializeApp` threw `duplicate-app` because the new `google-services.json` lists two API keys and Android takes the first, while `firebase_options.dart` had the second; Android `apiKey` now matches (`firebase_options.dart`). Seen in logcat on Daniel's phone; after the fix the APK opens the welcome screen there. Sign-in and the rest then checked by Daniel.
- 2026-11-29 — Account deletion: backend `DELETE /v1/me` (`../sinai-go/internal/account/`: one transaction deletes the user, chats they own, their one-to-one chats, every message they sent elsewhere, reactions/memberships/sessions/push tokens by cascade; then `chat.deleted`/`message.deleted`/`chat.updated` events, R2 files of those chats/messages/profile, and the Firebase user via Identity Toolkit with the FCM service account — `auth/firebase_admin.go`, permission checked on the server); `chats.Handler.Changed` exported; smoke test +9 checks (all pass), deployed. App: Profile → Delete account (confirm dialog, red row under Sign out) → `AuthApi.deleteAccount` + `deleteAccount()` in `account_link.dart` (clears the phone like sign-out, back to onboarding); Profile → Privacy policy opens https://sinaisar.app/privacy; 5 new texts in all 7 languages. /delete-account page now names the in-app button. Not checked on a phone.
- 2026-11-29 — Public pages live: https://sinaisar.app/privacy (privacy policy, English) and https://sinaisar.app/delete-account (deletion by email to support@sinaisar.app within 30 days; deletes profile, sessions, push tokens, every message/photo/voice/reaction the person sent, chats they created, membership; backups 14 days). Files: `../sinai-go/deploy/site/` (`index.html`, `privacy.html`, `delete-account.html`, `style.css`), uploaded to the server. support@sinaisar.app forwards to Daniel's Gmail (Cloudflare Email Routing, checked 2026-11-29). Owner in the policy: Daniel Grigoryan, Armenia (data controller). Not done: translations, server log rotation (the policy says logs are kept only as long as needed).
- 2026-11-29 — Domain sinaisar.app (Cloudflare Registrar, DNS only): backend at `https://api.sinaisar.app`, the old sslip.io address still served for earlier builds (Caddy `OLD_API_DOMAINS`), public site `https://sinaisar.app` from `../sinai-go/deploy/site/` (placeholder page for now; privacy and account-deletion pages next). App default `ApiConfig.baseUrl` → api.sinaisar.app (`api_config.dart`). Server: `.env` API_DOMAIN/OLD_API_DOMAINS/SITE_DOMAIN, Caddyfile + compose (`../sinai-go/deploy/`), certificates obtained, health/WS checked over both addresses. TURN host is now api.sinaisar.app (same IP). Not checked from a phone.
- 2026-11-29 — App renamed Sinai → SinaiSar ("Sinai" is taken in the App Store; SinaiSar and sinaisar.com/.app are free): name under the icon (`AndroidManifest.xml`, `Info.plist`), camera/mic/photo permission texts, system call screen (`system_call.dart`, `OngoingCallService.kt`), all 7 `app_*.arb`. Ids `com.example.sinai`/`com.example.sinay` → `app.sinaisar.chat` (Android `build.gradle`, Kotlin moved to `kotlin/app/sinaisar/chat/`, iOS `project.pbxproj`). Android registered in Firebase as `app.sinaisar.chat` (new `google-services.json` with the debug SHA-1, Android `appId` in `firebase_options.dart`); iOS too (new `GoogleService-Info.plist`, iOS options, Google sign-in URL schemes in `Info.plist`); iOS push still needs the APNs key (no Apple Developer account yet). macOS left on the old ids. Channels `sinai/...` and the backend unchanged. Not built, not checked on a phone.
- 2026-11-28 — Hint lines under settings sections removed everywhere (profile: code, name, appearance, account; language; new chat: join / make your own; create a chat; new message): `SettingsSection` has no `caption` any more, the 9 caption keys left the ARB files. Files: `settings_section.dart`, `profile_screen.dart`, `account_options.dart`, `language_screen.dart`, `start_chat_screen.dart`, `create_chat_screen.dart`, `find_person_screen.dart`. Kept: the hint under each color in Chat/App colors, texts on the phone screen (flag off). Not checked on a phone.
- 2026-11-28 — Localization checked in the iOS simulator against the local backend (callbot test user) in hy, it, uk, de, ru: chats list, chat with call messages, notch menu and games, YouTube, message menu and reactions, info sheet (group and direct), rename/delete dialogs, chat/app colors, media, search, new chat, create chat, chat ready, call screens, profile, language. Fixed: call bubbles wrap a long title instead of pushing the time out (`message_bubble.dart`); 'Messages' title shrinks to one line with a gap to the profile button (`chats_screen.dart`); copy/share labels shrink in their buttons (`chat_ready_screen.dart`); call screen labels shrink to 84 pt (`call_screen.dart`); list previews of photo/voice/call are named when shown, not when loaded (`ChatSummary.lastKind`, `ChatsApi.preview`); 'owner' and 'edited' translated; notch hints centred when they wrap; rename dialog owns its controller (red screen in debug when closing). Not checked: es, en after the changes, recording UI, update banner, phone screens (flag off), onboarding in other languages. Seen, not fixed: iOS 26 simulator shows emoji as '?' boxes (Apple Color Emoji by name); Armenian on iOS falls back to a heavy system font.
- 2026-11-28 — Localization: English (base), Russian, Ukrainian, German, Italian, Spanish, Armenian. Flutter gen-l10n (`l10n.yaml`, `lib/l10n/app_*.arb`, generated `lib/l10n/gen/`), ~300 strings moved out of ~45 files; global `l10n` getter (`lib/l10n/l10n.dart`) so blocs/toasts/call service can use it; `LocaleStore` saves the pick (or follows the phone) and switches at once without a restart (rebuilds every widget, state kept); `MaterialApp` gets the Material/Cupertino delegates (dates, date pills localized; 'last seen' dates via `intl`); iOS `CFBundleLocalizations`. Profile → Appearance → Language opens `LanguageScreen` (`features/settings/language_screen.dart`). Not translated: backend error texts and push texts (server side), system call screens in a background isolate follow the phone language. Texts computed earlier (chat status line, list previews from cache) refresh on the next update. Translations are mine, not checked by native speakers; not built, not checked on a phone.
- 2026-11-28 — App bars clear beside the notch, as in a chat: `CustomAppBar` has no background of its own (tabs under it, as in Media, stay solid), and Profile, someone's profile, New chat, Create a chat, New message, Chat/App colors and Phone scroll under it (`extendBodyBehindAppBar`, content starts at `CustomAppBar.extentOf`). Search messages, Media and Welcome keep their content below the bar. Files: `custom_app_bar.dart`, `profile_screen.dart`, `person_profile_screen.dart`, `start_chat_screen.dart`, `create_chat_screen.dart`, `find_person_screen.dart`, `app_colors_screen.dart`, `phone_screen.dart`. Not built, not checked on a phone.
- 2026-11-28 — App bars in the chat's style everywhere: `CustomAppBar` is now a static notch (title in a white notch hanging from the top, not pullable; a droplet when there is no title) with the back tab on the left and an optional action tab on the right (`actionIcon`/`onAction`; Chat/App colors' Reset is now a refresh tab); the notch shape moved to `edge_tab.dart` (`NotchShape`) and is shared with `chat_header.dart`. New message is laid out like New chat (title in the bar, code field in a section row with Paste/Clear); Search messages has the bar with the field under it; `EdgeFieldBar` removed. Files: `custom_app_bar.dart`, `edge_tab.dart`, `chat_header.dart`, `round_field.dart`, `find_person_screen.dart`, `message_search_screen.dart`, `app_colors_screen.dart`. Messages list and the image viewer left as they were. Not built, not checked on a phone.
- 2026-11-28 — Calls, from Daniel's test logs: (1) answering a video call on a locked phone gave no camera — it opened while Android still took the app for hidden; now turning the camera off really closes it and on opens it fresh (`replaceTrack`, no new offer), it is reopened when the app comes back on screen during a video call, and 2 s after a lock-screen answer; the double handling of a system-screen answer (event + start-up check) is guarded (`_takingSystem`). (2) Killing the app mid-call left the other side with a frozen picture for ~45 s and the killer 'busy' (409): `OngoingCallService.onTaskRemoved` now posts `/end` with the call's URL and a fresh token (refreshed each alive) and kills the process; backend backup: an answered call ends 12 s after one side's last socket closes (`calls.Service.Gone` from presence; unit test; deployed). Not built, not checked on phones.
- 2026-11-28 — Messages search after coming back from the profile: every tap's focus was dropped (keyboard flashed and closed). The screen took 'am I on top' from the router's notice, which may not come after the profile's `Navigator.maybePop`, so it kept thinking it was covered. Now it asks the navigator (`ModalRoute.isCurrent`, followed from build); the 0.7 s guard against focus given back on return stays (`chats_screen.dart`). Not checked on a device.
- 2026-11-28 — Calls: the keyboard popped up on both phones when a call started. Likely the chat's message field kept focus with the keyboard hidden, and the window changes at call start (call service, lock screen, proximity) brought it back. Now a call unfocuses everything and hides the keyboard (`CallService._begin`), and the call screen takes the focus while shown (`FocusScope` in `CallLayer`). Not reproduced or checked: the simulator build ran out of disk (needs ~6 GB free; free now 6.5 GB).

## Done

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
