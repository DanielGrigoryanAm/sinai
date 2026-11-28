# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2026-11-28 — App bars clear beside the notch, as in a chat: `CustomAppBar` has no background of its own (tabs under it, as in Media, stay solid), and Profile, someone's profile, New chat, Create a chat, New message, Chat/App colors and Phone scroll under it (`extendBodyBehindAppBar`, content starts at `CustomAppBar.extentOf`). Search messages, Media and Welcome keep their content below the bar. Files: `custom_app_bar.dart`, `profile_screen.dart`, `person_profile_screen.dart`, `start_chat_screen.dart`, `create_chat_screen.dart`, `find_person_screen.dart`, `app_colors_screen.dart`, `phone_screen.dart`. Not built, not checked on a phone.
- 2026-11-28 — App bars in the chat's style everywhere: `CustomAppBar` is now a static notch (title in a white notch hanging from the top, not pullable; a droplet when there is no title) with the back tab on the left and an optional action tab on the right (`actionIcon`/`onAction`; Chat/App colors' Reset is now a refresh tab); the notch shape moved to `edge_tab.dart` (`NotchShape`) and is shared with `chat_header.dart`. New message is laid out like New chat (title in the bar, code field in a section row with Paste/Clear); Search messages has the bar with the field under it; `EdgeFieldBar` removed. Files: `custom_app_bar.dart`, `edge_tab.dart`, `chat_header.dart`, `round_field.dart`, `find_person_screen.dart`, `message_search_screen.dart`, `app_colors_screen.dart`. Messages list and the image viewer left as they were. Not built, not checked on a phone.
- 2026-11-28 — Calls, from Daniel's test logs: (1) answering a video call on a locked phone gave no camera — it opened while Android still took the app for hidden; now turning the camera off really closes it and on opens it fresh (`replaceTrack`, no new offer), it is reopened when the app comes back on screen during a video call, and 2 s after a lock-screen answer; the double handling of a system-screen answer (event + start-up check) is guarded (`_takingSystem`). (2) Killing the app mid-call left the other side with a frozen picture for ~45 s and the killer 'busy' (409): `OngoingCallService.onTaskRemoved` now posts `/end` with the call's URL and a fresh token (refreshed each alive) and kills the process; backend backup: an answered call ends 12 s after one side's last socket closes (`calls.Service.Gone` from presence; unit test; deployed). Not built, not checked on phones.
- 2026-11-28 — Messages search after coming back from the profile: every tap's focus was dropped (keyboard flashed and closed). The screen took 'am I on top' from the router's notice, which may not come after the profile's `Navigator.maybePop`, so it kept thinking it was covered. Now it asks the navigator (`ModalRoute.isCurrent`, followed from build); the 0.7 s guard against focus given back on return stays (`chats_screen.dart`). Not checked on a device.
- 2026-11-28 — Calls: the keyboard popped up on both phones when a call started. Likely the chat's message field kept focus with the keyboard hidden, and the window changes at call start (call service, lock screen, proximity) brought it back. Now a call unfocuses everything and hides the keyboard (`CallService._begin`), and the call screen takes the focus while shown (`FocusScope` in `CallLayer`). Not reproduced or checked: the simulator build ran out of disk (needs ~6 GB free; free now 6.5 GB).
- 2026-11-28 — Calls: answering on a locked phone dropped the call (server log: no accept, an end 4 s later). Causes: the Telecom call ended after answering and the app took that as a hang-up (fixed with the speaker change: the app leaves Telecom itself and ignores that end), and the app opened hidden behind the lock screen, where Android allows no microphone or call service. Now the app shows over the lock screen during a call (`MainActivity.kt` `overLockScreen`: setShowWhenLocked/TurnScreenOn, set at once when opened with ACTION_CALL_ACCEPT and by `CallService` while a call is on, cleared when it ends); answering from the system screen waits until the app is on screen before the mic. Not built, not checked on a phone.
- 2026-11-28 — Calls: the speaker button did nothing (sound stayed in the earpiece, also in video calls, on both phones). Cause: `flutter_callkit_incoming.startCall` made every call a self-managed Telecom call (CallKit on iOS), and then the system owns audio routing. Now the plugin is only the incoming ringing screen; a call answered there is ended in Telecom at once (`_leftSystem`, before the mic opens); the ongoing notification + foreground service (microphone, camera when granted) is our own `OngoingCallService.kt` via `sinai/ringtone` `ongoingStart/Stop` (manifest: service + FOREGROUND_SERVICE_MICROPHONE/CAMERA); the sound route is applied again when connected (`_applyRoute`; video starts on the speaker unless headphones, the Speaker button always forces it). Not built, not checked on phones.
- 2026-11-28 — Calls tested by me: `sinai-go/cmd/callbot` (Pion WebRTC stand-in phone + Firebase stand-in, local server) against the app in the iOS simulator with a debug-only sign-in (`DEV_AUTH_URL` in `main.dart`, never in release); phones log call states to `POST /v1/calls/log` (backend, deployed; `call_log.dart`). Checked: app↔bot calls both ways, accept/decline/cancel/hang up, audio flows, call messages, renegotiation on camera on, call survives the backend forgetting it (Redis wiped) and ends by 'bye'. Bugs found and fixed: call timer stuck at 00:00 (`late` timer never started, `call_screen.dart`); white status bar stayed after a call (dark region under `CallLayer`); calling from the notch menu collapsed the notch to the droplet and saved it (`chat_header.dart`); mic/camera/connection left open when hung up during setup (`_still` checks); caller stuck on 'Ringing…' when the answer event was missed (`_recheck`); 'bye' dropped by closing at once (400 ms delay); the side receiving 'bye' now also ends the call on the backend. Not checkable in the simulator: video frames (no camera), Android push/full screen/foreground service, proximity, ringback, network switch.
- 2026-11-28 — Calls, step 7 (polish; step 6 iOS CallKit/PushKit put off: no Apple Developer account / Team in the project yet): reconnect on network change (disconnected 3 s or failed → the caller restarts ICE and offers again, screen says 'Reconnecting…', gives up after 20 s); a negotiated data channel 'control' (id 0) carries 'bye' on hang-up, so a call ends on both phones even when the backend doesn't know it; if the backend forgets an answered call (restart: Redis has no persistence) the call goes on, alive pings stop; ringback for the caller (Android `ToneGenerator` TONE_SUP_RINGTONE on the voice stream, iOS none); proximity sensor turns the screen off at the ear in voice calls (Android PROXIMITY_SCREEN_OFF_WAKE_LOCK, iOS `isProximityMonitoringEnabled`); video calls start on Bluetooth/wired headphones when connected (`setSpeakerphoneOnButPreferBluetooth`). Files: `call_service.dart`, `call_screen.dart`, `MainActivity.kt`, `AppDelegate.swift`, manifest WAKE_LOCK. Not built, not checked on phones. Left: TURN over TLS (443 is Caddy's), glare when both turn cameras on at once.
- 2026-11-28 — Calls, step 5 — Android rings with the app closed: backend sends silent high-priority FCM pushes to Android/unknown devices (`push.Notification` `DataOnly/TTL/Platform`): `call` (caller name, video, deadline, `declineToken` = HMAC with JWT_SECRET), `call.answered`, `call.ended` (only while ringing); `POST /v1/calls/{id}/decline {token}` without a session; unit tests + smoke 103, deployed. App: `flutter_callkit_incoming` 3.1.6; `system_call.dart` (FCM background handler shows the full-screen incoming call with the system ringtone, stops it on answered/ended; decline from the system screen posts the token, also from the background isolate); `CallService` takes calls answered on the system screen (also on cold start via `activeCalls`), waits for the socket before answering, skips its own ringing when the system screen rings, starts the plugin's ongoing-call notification (foreground service: phone call + microphone/camera when granted) once the mic is open, Hang up there ends the call. Not built, not checked on phones. Open: answering on a locked phone opens the app behind the lock screen; Android 14+ may show a heads-up instead of full screen until 'full-screen notifications' is allowed for the app; iOS untouched (step 6).
- 2026-11-28 — Notch menu: Games opens a second row below (chess, tic-tac-toe, checkers fade and slide down) instead of swapping in from the side, which got cut off once Call and Video call were added; YouTube stays in the top row (`notch_menu.dart`). Not checked on a device.
- 2026-11-28 — Notch text smaller: chat/person name 18 → 14, status line 13 → 11 (in two goes); the side tabs moved up to match the shorter notch (`chat_header.dart`). Not checked on a device.
- 2026-11-28 — Calls, step 4 — video: `CallService` opens the front camera for video calls (also while ringing), its track joins the voice's stream; turning the camera on mid-call adds it and offers again (either side; glare not handled), later on/off is `track.enabled` + a `media` signal `{video}` (backend: new signal kind, deployed); flip camera (`Helper.switchCamera`), video calls start on the speaker; renderers `localVideo`/`remoteVideo`. `call_screen.dart`: their video full screen, ours full screen until theirs comes then a small window (tap flips), Mute / Camera / Flip / Speaker, End below. Notch menu: Call and Video call icons first; a call message calls back with video if it was video. Android CAMERA permission (+ camera feature optional; image_picker now asks for the camera before taking a photo); iOS camera text. Not built, not checked on phones.
- 2026-11-28 — Notch menu: the Call icon comes first, before Games, and stays while the games row is open (`notch_menu.dart`). Not checked on a device.
- 2026-11-28 — Calls: incoming calls ring. Own channel `sinai/ringtone` (`MainActivity.kt`: the phone's default ringtone, looping, ringtone usage so silent/vibrate modes keep it quiet; `AppDelegate.swift`: system sound 1005, repeated every 3 s by `CallService._startRinging`), stopped on answer/decline/end. `flutter_ringtone_player` was tried and dropped: compiles against SDK 33, AGP 9 refuses it. Calls checked by Daniel on phones (work; no ringtone was the only issue). Release APK builds. Ringtone not checked on a phone; iOS not built.
- 2026-11-28 — Calls, step 3 — voice calls in the open app: `flutter_webrtc` 1.7.0; `lib/features/call/call_service.dart` (`CallService`: start/accept/hang up over `/v1/calls`, `call.*` events, caller offers after `call.accepted`, ICE in 150 ms batches, alive every 15 s, 30 s connect timeout, earpiece by default, mute/speaker, recheck `/v1/calls/current` on socket reconnect; holds `videoHold` and keeps `LiveSocket` open in the background (`keepOpen`) during a call) and `call_screen.dart` (`CallLayer` above the navigator in `main.dart`: full-screen call, folds into a green bar; incoming buzzes, no ringtone yet). Call button (Material `call_rounded`) in the notch menu for chats of two (`notch_menu.dart`, `chat_header.dart`); call messages: `CallRecord` on `ChatMessage`, `_CallBubble` (outgoing/incoming/missed/declined/cancelled, duration, tap calls back), no edit/forward, list preview 'Call'; voice recording refused during a call. Android: MODIFY_AUDIO_SETTINGS, BLUETOOTH_CONNECT, network state; iOS: mic text + `UIBackgroundModes: audio`. Release APK builds (99.4 MB, was smaller: WebRTC adds its native libs). Not checked on phones; iOS not built (`pod install` pulls WebRTC-SDK); Android may cut the mic when the app goes to background (needs a foreground service, step 5); incoming only while the app is open.
- 2026-11-28 — backend: calls, step 2 — signalling: `internal/calls` (`service.go`: state in Redis, ring 45 s → missed, answered call ends 40 s after the last signal/alive → lost, busy/in_call 409, chats of two only, sweeper every 2 s; `handler.go`: `POST /v1/chats/{code}/calls`, `GET /v1/calls/current`, `POST /v1/calls/{id}/accept|end|signal|alive`, start/accept answer with the ICE servers), events `call.incoming/accepted/signal/ended`; migration 0009 `messages.call` jsonb — the call's trace from the caller (`ended|missed|declined`, duration), can't be edited or forwarded, list kind `call`; rate limit 30 calls/h. Unit tests on local Redis + smoke (103 pass; also fixed the smoke's two readers on Bob's socket). Deployed, migration applied. Not checked with real phones (no app side yet); current app builds would show a call message as an empty bubble (none exist until step 3).

## Done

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
