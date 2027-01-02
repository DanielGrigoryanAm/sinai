# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2027-01-02: Release script (Daniel): `tool/release.sh` builds and verifies the AAB and the IPA, uploads them to Play internal testing and TestFlight (`test`), and on a separate command sends the build to production review in both stores (`submit --yes`); `tool/store_api.py` (Play and App Store Connect APIs, no dependencies), notes in `docs/store/release_notes.json`, guide to the keys `docs/RELEASE.md`. Shorebird left out for now. Not verified: the real store APIs (no keys yet; the logic was tested on fake answers), an upload through the script.
- 2027-01-02: Photo viewer (Daniel): a photo opened from a chat swipes to the chat's other photos, older to the left, newer to the right; it starts with those loaded in the chat and adds the older ones from `/media` (the latest 300), also from the Media screen. Zoom now uses the whole screen: a wide photo grows over the black above and below (before, it was cut to its own frame); it stays centred while smaller than the screen and its edges can't be pulled inside (`PhotoZoomController`). While zoomed, a drag moves the photo, not the pages. Files: `image_viewer_screen.dart`, `message_bubble.dart` (`chatPhotos`), `chat_screen.dart`, `chat_media_screen.dart`, `chats_api.dart` (`photoUrls`), test `test/chat/image_viewer_test.dart`. Not verified on a phone.
- 2027-01-02: The chats list's + button can be moved (Daniel): held for 0.5 s, or pulled at once (a quick throw too), it vibrates, tears off the edge as a drop (neck, tail, a drop sound `drop.wav`, silent with the phone's silent mode; no switch of its own in Profile) and follows the finger; let go, it flies to the nearer side edge at that height and melts into it with a sound of its own (`drop_land.wav`: one small bubble, higher than the first; other variants in `make_chat_sounds.py`). The place (edge, height as a share) is kept on the phone (`PlusPlace`: `plus_on_left`, `plus_height`). The tab is round, with a curve into the edge both above and below (the other edge tabs: rounded corners, one curve). The menu mirrors on the left edge and opens down near the top. Files: `widgets/drop_tab.dart` (new: shapes, springs), `plus_place.dart` (new), `new_chat_menu.dart`, `chats_screen.dart`, `chat_sounds.dart`, `main.dart`, `make_chat_sounds.py`; tests `test/chats/`. Checked by tests and on the iOS simulator (Daniel), not on a phone: vibration and smoothness (glass on) still to try.
- 2026-12-29: Build 19 (1.0.1+19) for both platforms, with the fixes below made after 18 (video from 0:00, no false "Tap to join", notch back to the chat name after X, the full-screen panel). iOS uploaded to TestFlight, AAB built. Build 18 (iOS in TestFlight, AAB built) is superseded.
- 2026-12-28 (after build 18): a video started with "Watch together" no longer begins at 5–7 s: the shared clock ran while the player loaded; the phone that started it now restarts it from 0:00 for everyone at its first frame (`_restartIfStartedHere`). "Tap to join" no longer shows while the player page is still loading (state unknown), only when the loaded player won't start. Full screen: the chat panel closes before the screen turns upright and shows only with 400 px left for the video; controls narrower than 400 go into two rows (was an overflow when leaving with the panel open). `watch_together.dart`. Checked on the iOS simulator; in build 19.
- 2026-12-28: Build 18 (1.0.1+18) for both platforms (build 17 went to TestFlight only, its AAB was stopped; Android skips 17). Fixes before it: the player showed plain black for the 3–6 s the player page takes to answer (the plugin's loading layer lies above ours and has no picture until then) — its color is now clear, so our cover (picture + spinner) shows; the close button returns the notch to the chat name and activity instead of leaving Paste/Search (`_Notch.didUpdateWidget`). Both checked on the iOS simulator. Files: `watch_together.dart`, `chat_header.dart`, `pubspec.yaml`.
- 2026-12-28: YouTube player opens smoothly (Daniel): black background instead of the theme's pale pink surface while the page loads (`backgroundColor`); our own cover (black, the video's picture fading in, a spinner when it plays) over the video until its first frame, instead of YouTube's title screen; going full screen: the small video fades to black, the black screen fades in (no more scale), then takes the player and turns sideways, and the video fades in after the turn; leaving the same way back (`_curtain` in `_WatchPlayerState`, `WatchFullscreen.onTakeOver`). Files: `watch_together.dart`, `chat_header.dart`. Not tested on a device or the simulator; the timings (800 ms after entering, 380 ms after leaving) may need tuning.
- 2026-12-28: Groups show who has read, as in Viber (Daniel): small photos (a coloured letter without one) at the right under the last message each member has read, moving down live as they read on; more than 8 end in "+N". Not shown under one's own message, for people who left or whom the user blocked, in direct chats (checks as before) or to a guest. The backend already sent each member's `readAt` and `chat.read`; now `MessagesLoaded.readAt` passes them on. Files: `widgets/seen_by.dart` (`readersByMessage`, `SeenByRow`), `chat_screen.dart` (`_readers`), `chat_state.dart`, `chat_bloc_backend.dart`; test `test/chat/seen_by_test.dart`. Not verified on a phone.
- 2026-12-28: Chat in full-screen video (Daniel picked mockups 4 + 1): a chat button with an unread count at the screen's top right corner; a new message from someone else shows 4 s at the screen's top left corner (both in an overlay entry of their own, above the video), swiped up or left to put it away, tapped to open the chat; the chat opens as a panel beside the video (latest 100 messages, field; a guest only reads). Found why nothing showed over the video: `youtube_player_iframe` draws it in the app's overlay above every screen, so widgets over it go through its `controlsBuilder` ("Tap to join" was hidden under the video for the same reason, now visible). `watch_chat.dart` (new), `watch_together.dart`, `chat_header.dart`. Checked on the iOS simulator by Daniel (button, panel, corner message with a test long press since removed, "Tap to join"); not on Android, and not with a real message from another person.
- 2026-12-28: Build 16 (1.0.1+16) with everything since build 15 (YouTube search, player buttons, boards that resize, live socket reconnect, Android ringback): iOS uploaded to App Store Connect (TestFlight), not submitted for review; Android AAB built and signed (`build/app/outputs/bundle/release/app-release.aab`), not uploaded to Play. Not tested on a phone. iOS way: `flutter build ipa` can't sign (no devices in the Apple team), so archive with `CODE_SIGNING_ALLOWED=NO`, ad-hoc `codesign` with `Runner.entitlements`, then `xcodebuild -exportArchive` with `destination` `upload`.
- 2026-12-27: Search of all YouTube, to watch together. YouTube in the notch menu unfolds two buttons (`WatchStartButtons`): Paste (a copied link) and Search (`youtube_search_sheet.dart`, `youtube_api.dart`; searches on the keyboard's Search, not while typing). When the day's searches run out, the search goes on by itself on YouTube's mobile site in a web view (`youtube_site_screen.dart`, no limit; opening a video starts it for everyone, a Short by a button, one its owner keeps to YouTube says so; when iOS's web engine crashes the page, seen once on a playlist, it loads again by itself, and after a second crash within 15 s or without internet offers "Try again"). Search also opens from a button by the player's seek bar; the player shows hours past 59:59. backend `internal/youtube`: `GET /v1/youtube/search` (100 a day for the whole app, answers kept a day, 15 a day per user, then `site: true`) and `/v1/youtube/videos/{id}`, `YOUTUBE_API_KEY`. A film catalogue from 12 channels came first the same day and was removed: too little worth watching (migration 0031 drops its tables). Deployed 2026-12-27; checked in the simulator: search, starting from it, the site, its search, an ordinary video and a Short from it. "Nothing found" offers the site with the same search. By relevance YouTube answers nothing to words it takes for adult ones ("топлес", a science channel), so the backend tries an empty search again by views with `safeSearch=strict` (a second of the 100): 44 of 50 are then that channel. Undocumented, found by trying; the mobile site has the same block, the desktop one doesn't. Open: a Short stays black on the site itself in the simulator (plays once started together), check on a phone; not verified: two phones, Android, a real quota refusal (going over to the site was checked by setting `yt:spent` in Redis), a video kept to YouTube.
- 2026-12-27: Calls (Android): the ringback now follows Speaker. Before, it kept playing at the earpiece after Speaker was pressed while it rang (a ToneGenerator already playing doesn't follow the route). Now it starts again 300 ms after each change of `speaker` while ringing (also when a video call moves to the speaker by itself), on `STREAM_MUSIC` when on the speaker and `STREAM_VOICE_CALL` at the ear (`MainActivity.startRingback(speaker)`, `CallService._startRingback`, `_followState`). Files: `call_service.dart`, `MainActivity.kt`. Not tested on a phone; Kotlin not compiled (no build).
- 2026-12-27: backend: `TestGoneKeepsCallWhileAlive` (calls) failed since it was added in b0d0b71: the test service's clock is frozen while `Gone` looks again on real timers, so alice's last alive never got old and the call never ended as lost. The test now uses the real clock; the code was right. `go test ./...` all green (also `-race -count=5` for that test). Files: sinai-go `internal/calls/service_test.go`.
- 2026-12-27: Live socket no longer stays dead after a backend restart. Seen after the deploy: the simulator's socket looked open but got nothing for 3 min, with no reconnect tries (exact cause in prod not reproduced: locally Caddy passed the close through). Fixes: the app pings every 20 s and drops a socket with no pong (`pingInterval`), a handshake gives up after 15 s, a failed token fetch no longer ends the retry loop, `start()` on coming back reconnects at once if down, stale tries/sockets can't clobber the live one (`_generation`); backend: on shutdown `Hub.CloseAll` closes every socket with 1012 before `Shutdown`. Checked locally (real API image behind Caddy, app in the simulator): recreate → `closed (1012)`, back in ~2 s; `docker pause` → dropped after 32 s, back after unpause. Files: `lib/api/live_socket.dart`, sinai-go `internal/realtime/hub.go` (+test), `cmd/server/main.go`. Phones on old builds still wait until the 1012 close or a relaunch.
- 2026-12-27: YouTube player: under the seek bar ±10 s buttons around play/pause, speed (tap steps 1→1.25→1.5→2→0.5→0.75×, shared by the chat as `watch.rate`, `WatchState.now` counts with it) and a subtitles switch (per phone, IFrame `captions` module, the app's language if the video has it, else a toast `noSubtitles`); full screen keeps them in one row. The notch's video resizes with the pull like the boards: down grows it to the notch's full width (`chat_watch_scale`, starts at the old size), pulling on past that fills the full-screen bar. backend: `cleanWatch` accepts optional `rate` 0.25–2 (at 1× the app doesn't send it); deployed 2026-12-27, speed checked on the simulator in Test chat. Builds before this ignore `rate` and will keep re-seeking while a sped-up video plays. Files: `watch_together.dart`, `chat_header.dart`, `app_icons.dart`, `app_*.arb`, sinai-go `internal/chats/validate.go`. Not tested on a phone (subtitles via JS untested on iOS/Android).
- 2026-12-24: Game boards in the notch (chess, checkers, tic-tac-toe) resize with the pull: with the board open, pulling down grows it up to the notch's full width (capped so ~140 px of chat stays under it), pushing up shrinks it to the old size, pushing on past that folds it away as before. Starts halfway between; the size is kept for all chats and between launches (`chat_board_scale`). Tic-tac-toe grows only halfway to that width. Battleship unchanged. Files: `chat_header.dart` (`_NotchState._resize`, `boardMax`), `chat_games.dart` (`maxSize`, `scale`), `tic_tac_toe.dart` (`size`). Not tested on a phone.
- 2026-12-24: Chat sounds (sent, received, typing) are now all off by default (`ChatSounds`, `chat_sounds.dart`), as the app was before them; on only after the switch in Profile → Appearance. The call ringtone and the message sound already defaulted to the phone's own. Test updated. Not in a build yet.
- 2026-12-21: Build 15 (1.0.1+15, for App Store version 1.0.1) with everything since build 14 (renamed SKap, call fixes, invite clipboard): iOS uploaded to App Store Connect (TestFlight), not submitted for review; Android AAB built and signed (`build/app/outputs/bundle/release/app-release.aab`), not uploaded to Play. Not tested on a phone.
- 2026-12-21: Renamed the app S-Kap → SKap everywhere it is shown: Android label, iOS display name and permission texts, call screens (CallKit, Android call notification), all 7 arb files, push title (sinai-go `internal/push/service.go`), the site (`deploy/site`), store texts, README/CLAUDE.md. Kept: the Android folder `Notifications/S-Kap` for one's own message sound (renaming would orphan the file picked earlier). Still to do by hand: the name in App Store Connect (new version) and Play Console, the Google sign-in consent screen. `test/widget_test.dart` (the Flutter template counter test) fails, before this change too.
- 2026-12-21: Fixed (Android): a call answered on the system screen was taken by two app screens at once (12:35 call: the second got 409 and ended the call on its side). Answering opened a second MainActivity in TransparentActivity's task beside the running one. Patched plugin `AppUtils.getAppIntent` adds FLAG_ACTIVITY_NEW_TASK (the app's task is brought up; `SINAI_PATCH.md`); `MainActivity` keeps the newest instance (`isLatest` on `sinai/ringtone`), and `CallService._acceptFromSystem` leaves the call to it when its own screen isn't shown (`SystemCall.isLatestScreen`). Not verified on a phone: answer from the lock screen, with the app in the background and after it was closed.
- 2026-12-21: Fixed (backend): an answered call was cut when one phone's socket dropped though the call itself went on (Daniel: Oleg's iPhone → Daniel's Android, voice, cut at 2:15, 12:35 Yerevan; the iPhone's socket closed at 2:03 with the screen off at the ear, the server ended the call as "lost" 12 s later while both phones still sent alive). `calls.Service.Gone` now keeps the call while that phone's last alive/signal is under 20 s old (`Call.CallerSeen/CalleeSeen`), and looks again until it is back, quiet or the call is over; test `TestGoneKeepsCallWhileAlive`. Needs deploying. Not looked into: why iOS dropped the socket; Android logged a second "incoming" for the same call (409, harmless).
- 2026-12-19: Video calls (Daniel's friend: the iPhone's screen went dark mid-call; nothing kept it on, on Android neither): the screen stays on through a video call, ringing to end (`CallService._keepScreenOn`); `lib/common/screen_awake.dart` holds it by reason (call, voice recording), so the end of one doesn't let the screen sleep under the other (`message_field.dart` uses it). A tap on the video hides the buttons at the bottom (and their shade), another brings them back; not while ringing or ended (`_CallScreen` is now stateful). Test in `call_window_test.dart`. Not verified on a phone.
- 2026-12-19: Invite links on iPhones (Daniel). Backend site (sinai-go, needs deploying): `deploy/site/.well-known/apple-app-site-association` (`7DTULDR3B2.app.sinaisar.chat`, `/u/*`, `/c/*`; Caddy serves it as JSON) so an installed S-Kap opens the links itself (the app's `applinks:sinaisar.app` entitlement was already there); `invite.html` on an iPhone: "Download on the App Store" (id6848311431) instead of "coming soon", Safari's app banner with the link (`apple-itunes-app`, app-argument), and the button copies the link before going to the store; `deploy.sh` restarts Caddy when the Caddyfile changed (a mounted file isn't re-read). App: on the first start on an iPhone `InviteLinks._checkClipboard` asks `sinai/clipboard` `inviteLink` (AppDelegate: reads only when the pasteboard holds a web address, so others aren't asked to paste) and opens a `sinaisar.app/u|c/` link after sign-in. Not verified: anything on an iPhone; iOS fetches the association file when the app is installed or updated, so phones with 1.0 may open links in the app only after the next update.
- 2026-12-19: Build 14 (1.0.0+14) with the ringtone, message sound, chat sounds and call window: iOS uploaded to App Store Connect (TestFlight), not submitted for review; the Android AAB (101 MB, signed, `build/app/outputs/bundle/release/app-release.aab`) for internal testing, not uploaded to Google Play. The backend with the push sound (sinai-go f9eb762) is not deployed: until then iPhones play the default message sound. Nothing run on a device.
- 2026-12-19: A folded video call is a small window over the app (Daniel): the other person's video (their photo while the camera is off), the time, mute and end buttons; dragged or thrown, it settles in the nearest corner (starts top right, keeps above the keyboard); a tap opens the call. Voice calls keep the green bar, which no longer pushes the app down for video calls. `_CallWindow` in `lib/features/call/call_screen.dart`, test `test/call/call_window_test.dart`. Not verified on a phone: the video in the window, dragging, and that on iPhone the YouTube player in the notch (a web view, drawn above Flutter) may hide the window.
- 2026-12-19: Chat sounds (Daniel picked them): "whoosh" on sending (text, photo, voice, file), "di-dum" on someone else's message in any unmuted chat of the list (a burst sounds once per 2 s), key clicks once when someone starts typing in the open chat. Profile → Appearance: three switches (sent and received on, typing off; turning one on plays it). `lib/features/chat/chat_sounds.dart`, hooks in `chat_bloc_backend.dart` and `chat_file.dart`; sounds `assets/sounds/*.wav`, synthesized by `tool/chat_sounds/make_chat_sounds.py` (no rights holder). Played natively on channel `sinai/sounds` — Android SoundPool as notification events, iPhone system sounds — so silent mode mutes them and the audio session (voice messages, calls, video) is untouched; never during a call, voice recording or in the background. 3 texts in 7 languages, `test/chat/chat_sounds_test.dart`. Not verified on a phone: loudness, that Android reads the uncompressed wav asset (`openFd`), the silent switch.
- 2026-12-19: Message sound (Daniel): Profile → Appearance → Message sound, next to Call ringtone (same `RingtoneScreen`, `Ringtones.messages`, prefs `message_sound*`). Android: the phone's notification sound, "Phone's notification sounds" (Android's picker, TYPE_NOTIFICATION) or "Own file" — copied among the phone's notification sounds (`Notifications/S-Kap`, MediaStore, Android 10+) or, on 9 and older, kept in the app behind a FileProvider (`<app id>.sounds`, `res/xml/sound_paths.xml`) with read granted to SystemUI; each pick makes a new notification channel `messages_<time>` and deletes the last (`MessageNotifications.useSound`), since a channel's sound can't change. Only chat messages (shown by the app) use it; reactions, games, polls and join requests still come on the `messages` channel with the phone's sound. iPhone: "Own file" only — converted to 16-bit CAF ≤29 s into Library/Sounds/skap_message.caf (`AppDelegate.importMessageSound`); backend `internal/push/fcm.go` now sends `aps.sound = "skap_message.caf"` (iOS plays its default when the file is missing) — needs deploying, test `fcm_test.go`. 5 texts in 7 languages, tests in `test/call/ringtones_test.dart`. Checked: analyze, tests, go test, Kotlin compiles, Swift typechecks. Not verified on a phone: the pickers, the sound of a message push with the app closed (Android 10+ and older, iPhone), a file longer than 30 s on iPhone.
- 2026-12-18: Call ringtone (Daniel): Profile → Appearance → Call ringtone. Android: the phone's ringtone, "Phone's ringtones" (Android's own ringtone picker, a `content://` URI) or "Own file" (an audio file, copied into the app's `files/ringtones/`, a `file://` URI); a pick plays once. iPhone: only the phone's ringtone, with a note that Settings → Sounds sets it (CallKit plays nothing but files of the app; our own melodies were dropped — six synthesized ones and many FluidSynth/AOSP tries didn't please Daniel). Saved as `call_ringtone`/`call_ringtone_title` (`lib/features/call/ringtones.dart`); rings in the app's own ringing (`MainActivity.kt` `start`, plus `pickSystem`/`pickFile`/`preview`) and on the system call screen: `flutter_callkit_incoming` is now a patched copy in `packages/flutter_callkit_incoming` (plays a `content://`/`file://` ringtonePath; see its `SINAI_PATCH.md`). Screen `lib/features/settings/ringtone_screen.dart`, 6 texts in 7 languages, `test/call/ringtones_test.dart`. Alarms keep the phone's ringtone. Checked: analyze, tests, Kotlin compiles (app + plugin). Not verified: anything on a phone — the pickers, a call with the app closed ringing the picked melody, an external (SD/user-added) ringtone without media permission.
- 2026-12-18: Blot room card in the chat, three fixes (Daniel's screenshot): with random places the four circles ran past the card's right edge on a narrow chat — now four equal shares that shrink (`_Lobby` in `blot_online.dart`); the hint in the middle of the picked-places table was squeezed tiny by a `FittedBox` — now 13 px, wraps up to three lines; no bubble tail under a Blot card (`_Ear` `show` in `message_bubble.dart`). Test `on a narrow chat the four places stay inside the card` (`test/blot/blot_room_test.dart`, fails without the fix). Not verified on a phone.
- 2026-12-18: Blot rules, three changes (Daniel). Քուանշ can be said at any moment of the bazar, not only in turn, against the opponents' bid only: a red Քուանշ button in the middle of the table under the bid (`_BidCenter`), `BlotTable.contra()`; an open bid dialog closes when the bazar moves on under it (a contra) and is asked again. When the other three pass on a bid, the bidder speaks again: raise it, or the same number with another trump (the dialog's `own`), and the round goes on until the bidder passes (four passes in a row end the bazar). Without the suit led, over an opponent's trump: a higher trump must be played if held, with only lower trumps any card. Backend sinai-go `internal/blot/bazar.go`, `cards.go` (+ tests), app `engine/blot_bazar.dart`, `engine/blot_rules.dart`, `blot_table.dart`, `blot_server_table.dart`, `blot_screen.dart`, `widgets/blot_bid_dialog.dart`, `test/blot/blot_engine_test.dart`. Go and Dart tests pass, analyze clean. Not verified: backend not deployed (old servers end the bazar after three passes and refuse an out-of-turn contra), not played on a phone.

## Done

- 2026-12-17 (from Recent changes): Google Play screenshots, five screens in English and Russian, 1080×1920: `docs/store/googleplay/{en,ru}/`. Not uploaded.
- 2026-12-17 (from Recent changes): Google Play approved production access (Daniel). AAB 1.0.0+13 rebuilt and signed (`build/app/outputs/bundle/release/app-releas…
- 2026-12-17 (from Recent changes): Privacy policy and account deletion pages updated and live (sinai-go `deploy/site/privacy.html`, `delete-account.html`): Apple…
- 2026-12-17 (from Recent changes): App Store screenshots, 5 in English and 5 in Russian, 1320×2868 (6.9" iPhone): `docs/store/appstore/{en,ru}/`, and 1206×2622 i…
- 2026-12-17 (from Recent changes): Fixed: a call answered on an iPhone's system screen never connected, the caller saw "ringing" (Daniel, bui…
- 2026-12-17 (from Recent changes): Build 12 (1.0.0+12): iOS uploaded to TestFlight, Android AAB built.
- 2026-12-17 (from Recent changes): To-do lists and polls are written in bottom sheets from the paperclip (Photos, File, To-do list, Poll), no longer in the notch.
- 2026-12-17 (from Recent changes): Enter a code: the "Scan QR" button sits above the keyboard.
- 2026-12-17 (from Recent changes): Four fixes: buttons keep their size while loading; the onboarding drop hops until touched; a canceled game folds back to the notch menu; the Glass design switch in Profile → Appearance.
- 2026-12-17 (from Recent changes): iPhones ring for calls with the app closed or locked: VoIP pushes (`internal/push/apns.go`) + CallKit (`AppDelegate.swift`).
- 2026-12-17 (from Recent changes): Build 11 (1.0.0+11), iPhone only; Daniel tested it from TestFlight, all fine.
- 2026-12-17 (from Recent changes): App Store Connect no longer asks about encryption for each build.
- 2026-12-16 (from Recent changes): "Continue with Apple" on iPhones (Daniel; App Store rule 4.8), above Google on onboarding.
- 2026-12-16 (from Recent changes): iOS signing set up (Daniel's Apple Developer account, App ID `app.sinaisar.chat`).
- 2026-12-12 (from Recent changes): Color palette: a transparency strip under the hue strip.
- 2026-12-12 (from Recent changes): Chat colors: "Their messages" slot and text that reads on any fill.
- 2026-12-12 (from Recent changes): Every chat shows the first ready pattern until its own is picked.
- 2026-12-12 (from Recent changes): One glass switch (`GlassSwitch`) on both platforms.
- 2026-12-12 (from Recent changes): Lighter dialogs, sheets and the message menu (`Glass.overlayTint`).
- 2026-12-12 (from Recent changes): Hidden chats: a chat leaves the list and shows only when its secret word is typed in the search.
- 2026-12-11 (from Recent changes): A direct chat has the green call tab only, no search; groups keep search.
- 2026-12-11 (from Recent changes): Group messages as in Telegram (Daniel picked variant A of the four drawn).
- 2026-12-11 (from Recent changes): Join requests seen in the chats list (Daniel).
- 2026-12-11 (from Recent changes): Calls only in a one-to-one chat.
- 2026-12-10 (from Recent changes): Private groups in the app (Daniel's plan in "Planned").
- 2026-12-10 (from Recent changes): backend: private groups.
- 2026-12-10 (from Recent changes): The create screen is titled "New group", as its + menu item.
- 2026-12-10 (from Recent changes): + menu: item circles 12 px further from the right edge.
- 2026-12-10 (from Recent changes): One screen for any code (Daniel picked variant A of https://claude.ai/artifact/Fks4qtNLEaTcxFSnUe26Zn, page "Экран кода").
- 2026-12-10 (from Recent changes): backend: a group's messages readable with its code before joining.
- 2026-12-10 (from Recent changes): Clearer app: one-time hints (`common/tips.dart`, `tip_bubble.dart`).
- 2026-12-10 (from Recent changes): Opened from a notification, the chat shows the new message at once.
- 2026-12-10 (from Recent changes): backend: a new message's push carries the message as `/messages` returns it.
- 2026-12-10 (from Recent changes): New messages are in a chat as soon as it opens.
- 2026-12-10 (from Recent changes): Lag in chats.
- 2026-12-10 (from Recent changes): Direct chat: a tap on the notch opens the chat's sheet.
- 2026-12-10 (from Recent changes): Android "Share" from other apps no longer shows the chat picker again when S-Kap is reopened hours later: reopened from Recents or restored after Android killed it, the activity got the old SEND….
- 2026-12-07 (from Recent changes): The chat's notch and tabs are back to the earlier glass fill.
- 2026-12-07 (from Recent changes): Messages: a chat without a photo shows its letter on a circle of the notch's clear white glass, a touch lighter.
- 2026-12-07 (from Recent changes): Live tests sign in again: `test/live/fake_firebase.dart` stands in for Firebase like the backend's smoke test.
- 2026-12-07 (from Recent changes): Any colour from a palette.
- 2026-12-07 (from Recent changes): Grey glass for dialogs, sheets and the message menu; Chat colors got a Background colour section instead of Text; denser clear glass (`edge_tab.dart`, `message_menu.dart`, `app_colors_screen.dart`).
- 2026-12-07 (from Recent changes): Dialogs, sheets and the message menu in the notch's clear glass (`app_dialog.dart`, `app_sheet.dart`).
- 2026-12-07 (from Recent changes): Chat background darker than its notches (`ColorTheme.chatBackground`).
- 2026-12-07 (from Recent changes): Site sinaisar.app renamed to S-Kap (backend `deploy/site/`).
- 2026-12-07 (from Recent changes): S-Kap name on web, macOS and the remaining platforms.
- 2026-12-07 (from Recent changes): Onboarding drop-of-water animation (`shaders/drop.frag`).
- 2026-12-07 (from Recent changes): Sea battle and tic-tac-toe boards on an opaque card.
- 2026-12-07 (from Recent changes): Poll form in the notch: Start no longer goes past the right edge (Add option shrinks with an ellipsis, 8 gap above the buttons) — `poll.dart`.
- 2026-12-06 (from Recent changes): S-Kap name under the icon and in all app texts (store titles planned).
- 2026-12-06 (from Recent changes): Profile top: full-width photo cover (`ProfileCover`) in own and others' profiles.
- 2026-12-06 (from Recent changes): + menu: "Share my code" item; stagger shrinks with item count.
- 2026-12-06 (from Recent changes): Empty chats list: how-to text and a hand-drawn arrow to the + tab (`empty_chats.dart`).
- 2026-12-06 (from Recent changes): Play install referrer opens the invite (profile or group) after install (`sinai/referrer`).
- 2026-12-06 (from Recent changes): Live typing on by default (migration 0026) with a one-time notice toast.
- 2026-12-06 (from Recent changes): Live typing is now a mutual switch (Daniel's rule): Profile → "Live typing" (off by default, hint text under it);
- 2026-12-06 (from Recent changes): Live typed text in direct chats (Daniel decided: always on in direct chats, no setting;
- 2026-12-06 (from Recent changes): Person's page: Message, Call and Video side by side (`DialogButton` gained `stacked`: a white glass button, the icon in a round accent badge over a short dark label;
- 2026-12-06 (from Recent changes): Notch menu lines: the top line takes four, the rest go in as few lines of four as they need, shared out evenly with the longer lines on top and every line centred (3 → 3, 4 → 4, 5 → 3 over 2, 6 → 3 over 3), instead of four and three by…
- 2026-12-06 (from Recent changes): A game of two (tic-tac-toe, chess, checkers, battleship) with both seats taken is the players' own: for a third member the notch shows no board (pulling opens the menu, a board left open folds away) and the four games of two in the games…
- 2026-12-06 (from Recent changes): Settings cards (`SettingsSection`) are glass like the notches instead of white: `GlassShape` + `Glass.tint` fill (blur, polished rim, shadow) — Profile, a person's page, language, create chat, find person, start chat, blocked people,…
- 2026-12-06 (from Recent changes): Light buttons read better: `DialogButton` soft (accent) and destructiveSoft (light red) are now half white (~55%) with a stronger tint (were a thin see-through tint that went dark under a sheet's barrier;
- 2026-12-06 (from Recent changes): Profiles: "About you" (150 characters) in Profile under the name, saved with Save (`_AboutSection` in `profile_screen.dart`, `AuthApi.setAbout`);
- 2026-12-06 (from Recent changes): Confirms that delete nothing no longer show the red bin (`showConfirmDialog` puts it on every destructive confirm unless given an icon): sign out → exit icon (`profile_screen.dart`), block → block icon (`safety_actions.dart`), remove a…
- 2026-12-06 (from Recent changes): App Links `sinaisar.app/u/`, `/c/` failed in Play Console (Android 12+ opened them in the browser): `assetlinks.json` had only the debug key.
- 2026-12-06 (from Recent changes): Build 1.0.0+7 AAB (100 MB, versionCode 7: +6 was already used in Play, `build/app/outputs/bundle/release/app-release.aab`, signed with the upload key).
- 2026-12-05 (from Recent changes): Committed and pushed (app `56dcaff` on `development`, backend `a7e583e` on `main`);
- 2026-12-05 (from Recent changes): The message menu (long press: quick reactions and actions) is glass like the sheets and dialogs: blur, polished rim, 40% fill, light "+" circle, darker icons (`message_menu.dart`;
- 2026-12-05 (from Recent changes): Chat info: tapping the members card (its title, arrow or empty space) opens a sheet with everyone in a vertical list (avatar with role and online marks, name, role · last seen);
- 2026-12-05 (from Recent changes): Folder editor: the icons are one line that scrolls sideways like the colours (was a 3-line grid), opening at the folder's own icon, so the notch stays short with the keyboard up (`folder_menu.dart`).
- 2026-12-05 (from Recent changes): One button style across the app: `DialogButton` (`common/app_dialog.dart`) gained `large`, `loading`, `trailingIcon` and `color`;
- 2026-12-05 (from Recent changes): Chat info sheet tidied: the code card and rows (Notifications, Chat colors, Photos & voice) are the light glass of the Close button, small grey texts darker so they read on the glass;
- 2026-12-05 (from Recent changes): Sheet buttons match the dialogs (`DialogButton` gained `icon`, `compact`, `iconOnly` and the `soft` kind): chat info sheet ends with a red Delete/Leave chat button with an icon and a light glass Close, Let back is a small soft pill…
- 2026-12-05 (from Recent changes): Dialogs are glass like the sheets instead of the system AlertDialog: a rounded card over a blur of the screen with the polished rim, grows in (`showAppDialog`, `AppDialog` in `common/app_dialog.dart`);
- 2026-12-05 (from Recent changes): WhatsApp/Telegram basics (app;
- 2026-12-05 (from Recent changes): backend (sinai-go, not deployed): migration `0024_messenger_basics.sql` (`chat_members.muted_until/pinned_at/admin`, `chats.description`, `message_hidden`, `messages.link_preview/audio_wave`);
- 2026-12-05 (from Recent changes): Firebase Crashlytics (no Analytics, per Daniel): crash reports from release builds only — Flutter errors and uncaught async ones (`main.dart`), `firebase_crashlytics` in `pubspec.yaml`;
- 2026-12-05 (from Recent changes): The glass of the notches, edge tabs and sheets is clearer: the fill is 40% opaque instead of 55% (`Glass.opacity` in `edge_tab.dart`).
- 2026-12-05 (from Recent changes): Audit, alarms/reports/limits (app + backend, not deployed;
- 2026-12-05 (from Recent changes): Audit, next three (app + backend, not deployed;
- 2026-12-05 (from Recent changes): Security fixes from the pre-release audit (app + backend: not deployed).
- 2026-12-05 (from Recent changes): Blot ends by itself when nobody plays: 12 turns in a row (three rounds) played by the clock set the room's status to "ended" — no clock, no words, cards, phrases or Ready, no hands;
- 2026-12-05 (from Recent changes): Blot: announced combinations (on the second trick) and the blot (king and queen of trumps) come up by the seat as small cards under their name for 2 s, growing in and fading out (`BlotTable.reveal`, `BlotReveal`, `_RevealBubble`;
- 2026-12-05 (from Recent changes): Blot combinations: from the deal until the first card the cards of one's Թերզ / 50 / 100 / 4 թուղթ get a gold ring and a gold hint "Ունեք՝ Թերզ" sits above the hand (`heldComboCards`, `heldCombos`, `_ComboHint`);
- 2026-12-05 (from Recent changes): Blot: in the bazar the 8 cards overlap a little and are bigger (up to 54 wide instead of ~39) (`blot_screen.dart` `_Hand`);
- 2026-12-04 (from Recent changes): Light glass on the notches and the edge tabs: the fill is 55% opaque over a 14 px blur of what is behind with colours 1.6× more saturated, as on iOS (`BackdropFilter`;
- 2026-12-04 (from Recent changes): Video calls, the one who answers often saw black instead of the caller: the connection's listeners (onTrack…) are set before its tracks are added, and the connection counts as made (`_pc`) only when whole, so an offer coming meanwhile…
- 2026-12-04 (from Recent changes): Profile code in the notch: the code, Copy and Share row shrinks to the QR code's width, so Share is no longer cut off at the edge (`profile_screen.dart`).
- 2026-12-04 (from Recent changes): The one who opened a Blot room can delete it: tap or long-press the room → Delete (`chat_screen.dart`);
- 2026-12-04 (from Recent changes): Build 1.0.0+5 (`pubspec.yaml`, AAB and APK of 3a18254+profile links;
- 2026-12-04 (from Recent changes): A person's link or QR code (`/u/<code>`) opens their profile instead of the chat: `CodeProfileScreen` (photo, name, Message button that opens or makes the one-to-one chat, Block;
- 2026-12-04 (from Recent changes): Profile → your code (QR in the notch): a Share icon next to Copy, back from the old field;
- 2026-12-04 (from Recent changes): The folded call bar: no more yellow underlined text (no Material above the navigator), and it pushes the app down by its full height with the status bar, so the chat's buttons and notch sit under it, not behind it;
- 2026-12-04 (from Recent changes): The paperclip's bubbles no longer close the keyboard (they stayed mid-screen while the field dropped): the menu's dialog doesn't take the focus (`requestFocus: false`, `attach_menu.dart`).
- 2026-12-04 (from Recent changes): Battleship shots play out for 1 s: a miss splashes (ring + dot), a hit bursts red and the cross draws itself, a sunk ship turns red and the cells around it fade in;
- 2026-12-04 (from Recent changes): Blot rooms, third pass (Daniel): after 301 the next game starts when all four press Ready on the table (the pill shows "Ready · n/4" with a check;
- 2026-12-04 (from Recent changes): backend: Blot, third pass (sinai-go): `Room.Clock/Timeout` (15 s + the app's pauses), `blot_deadline` column with an index in `0020_message_blot.sql` (not deployed yet, so edited in place), `RunBlotClock` ticks every second in `cmd/server`;
- 2026-12-04 (from Recent changes): Blot rooms in the chat, served by sinai-go (Daniel): Blot in the notch opens two icons, picked places and random places;
- 2026-12-04 (from Recent changes): backend: Blot rooms (sinai-go): the rules ported to Go in `internal/blot` (cards, combinations, bazar, deal and score by Daniel's rules, `Room` with seats, ready, random draw, deals to 301, `View` without hands), migration…
- 2026-12-04 (from Recent changes): Blot goes round clockwise (Daniel): `Seat` is now me → left → partner → right (`blot_models.dart`), so the bazar, the play and the dealer all move that way;
- 2026-12-04 (from Recent changes): Blot: the next deal starts by itself 5 s after the result (also after four passes;
- 2026-12-04 (from Recent changes): Blot screen plays real deals against bots (`blot_mock.dart` on the engine): random hands, dealer moves round, the bazar by `Bazar` (bots bid a suit with J or 9 and 3 trumps, Քուանշ with J+9 of the opponents' trump, Սուր when safe;
- 2026-12-04 (from Recent changes): Blot rules engine, plain Dart without UI (to port to sinai-go): `lib/features/blot/engine/` — `blot_rules.dart` (deck, deal, card points 162/130, trick winner, legal cards: follow suit, trump unless the partner takes, beat a trump on the…
- 2026-12-04 (from Recent changes): Blot, second pass on the mock: the taken trick flies to the winner (`_Trick` in `blot_screen.dart`);
- 2026-12-04 (from Recent changes): Bazar Blot, first look with mock data (no backend, not reachable from a chat yet): a screen of its own `lib/features/blot/` (`blot_screen.dart`: top bar with the contract, score bars to 301, the table with partner on top and opponents at…
- 2026-12-04 (from Recent changes): Build 1.0.0+4 (AAB, 97 MB) with battleship;
- 2026-12-03 (from Recent changes): Battleship ("Морской бой"), first version, in the notch's games row (boat icon, 4th after checkers).
- 2026-12-03 (from Recent changes): Chat colors → Background pattern: the 3 ready emoji patterns replaced by 4 line-drawing ones (chatting, games, nature, food;
- 2026-12-03 (from Recent changes): Profile → "Your name": a pencil (`AppIcons.edit`) at the end of the field shows the name can be changed;
- 2026-12-03 (from Recent changes): The + menu on Messages says "New group" instead of "New chat" (also the title of the screen it opens);
- 2026-12-03 (from Recent changes): A waiting timer or alarm shows in the closed notch for everyone: orange "⏱ 4:32" (live countdown, `formatLeft`) or "⏰ 07:30" before the status line ("⏱ 4:32 · 3 members") and alone in the droplet;
- 2026-12-03 (from Recent changes): Per-chat, this-device-only reaction style: Chat colors → "Reactions" with two pictured options, "Fill the message" (the emoji backdrop, default) or "Under the message" (round chips under text and voice bubbles, as images already had).
- 2026-12-03 (from Recent changes): The paperclip opens bubbles instead of a sheet: new `lib/common/attach_menu.dart` (`showAttachMenu`, `AttachOption`): white pills with a coloured circle icon (Photos in the accent, PDF red) rise one after another from the paperclip (scale…
- 2026-12-03 (from Recent changes): One "Photos" item instead of gallery + camera in the paperclip sheet: opens `CameraGalleryScreen` (new `camera_gallery_screen.dart`, like WhatsApp): the live camera on the whole screen (`camera` 0.12: shutter, flash off/auto, front/back),…
- 2026-12-03 (from Recent changes): PDF files in chats: the composer's photo icon is a paperclip (`AppIcons.attach`);
- 2026-12-03 (from Recent changes): Bottom sheets look like the notch turned over: new `lib/common/app_sheet.dart` (`showAppSheet`, `AppSheet`, `BottomNotchShape` with concave curves into the bottom edge, the notch's grabber bar on top, `SheetAction` rows).
- 2026-12-03 (from Recent changes): Own messages are light blue #EAF5FF by default (was #9CC4F0) in every preset;
- 2026-12-03 (from Recent changes): To-do lists are messages now, like polls: the notch to-do panel is a form (optional title, items added with the field and +, Send);
- 2026-12-03 (from Recent changes): Polls are messages now: the notch poll panel is only the form (question, 2–6 options);
- 2026-12-03 (from Recent changes): Notch menu opens one thing at a time: a row (games, YouTube paste), a panel (to-do, pinned, poll, timer) or a game board closes whatever else is open.
- 2026-12-03 (from Recent changes): Chat notch menu in two steps: the first pull shows only the top line of four icons with a small down chevron under it;
- 2026-12-03 (from Recent changes): Build 1.0.0+3 for the closed test (Alpha): `pubspec.yaml` version bump, AAB built with the chat folders work (uncommitted at build time).
- 2026-12-03 (from Recent changes):  Folder editor: the chats list shows 4 rows at most, the rest scroll, with a scroll thumb on the right while there are more than 4.
- 2026-12-03 (from Recent changes):  Messages notch: the live chats are gone from it (no list of your-turn games / videos, no count pill under the title, no hop, no game played in the notch) — the folders took their place;
- 2026-12-03 (from Recent changes):  Quick folder switching: a left/right swipe on the folded Messages notch goes to the next / previous list (Main, then the folders in their order;
- 2026-12-03 (from Recent changes):  The Messages notch opened is as wide as what it shows: no more forced two-thirds width with empty sides around the folder icons;
- 2026-12-03 (from Recent changes):  Chat folders on Messages (Daniel's design): pulling the notch down shows round icons in lines of 4 and 3 — Main (chats in no folder), the user's folders (unread badge), + ("New folder" under it while there are none).
- 2026-12-03 (from Recent changes):  Messages: the chat rows' side padding halved, 24 → 12 (`chats_screen.dart`, `_ChatTile`).
- 2026-12-03 (from Recent changes):  App Colors: every background a little darker (each RGB channel × 0.955): the 8 presets' backgrounds (`theme_store.dart`), the 11 background swatches (`app_colors_screen.dart`), the default theme's (`color_theme.dart`, tiffany EDF8F7 →…
- 2026-12-03 (from Recent changes):  Messages: the + button is now a tab out of the right screen edge, like the search/profile tabs at the top but bigger (62×54 vs 53×45), in the accent colour with a white +, curve below it;
- 2026-12-03 (from Recent changes):  Notch menu icons can be rearranged: a long press on any icon but the calls picks it up (bigger, with a shadow), the others wobble and hop to show they make room, dragging over one takes its place (the lines reflow with the glide);
- 2026-12-02 (from Recent changes):  Notch menu panels one at a time: the to-do list, pinned messages, poll and timer now open under all the icon lines (one `_Panel` in `notch_menu.dart`), so no icon moves when one opens;
- 2026-12-02 (from Recent changes):  Timer & alarm in the notch menu (line 3): one per chat, any member sets a timer (three wheels hours:minutes:seconds, `_TimerWheels`) or an alarm (time of day, next occurrence) with an optional label, sees the countdown, cancels it;
- 2026-12-02 (from Recent changes):  Poll in the notch menu: one current poll per chat (a new one replaces it), any member starts it (question + 2–6 options), votes for one option (tap again takes it back), sees the counts, a bar per option and who voted for what;
- 2026-12-02 (from Recent changes):  Pinned messages: any member pins/unpins a message from its menu (Pin / Unpin), several per chat (up to 30).
- 2026-12-02 (from Recent changes):  Game board inside the notch menu: picking a game shows its board under the menu's top row (calls, games, YouTube stay;
- 2026-12-02 (from Recent changes):  Crosses and the to-do plus from the icon font: `UiconsRegular.ttf` got two glyphs from Uicons Regular rounded 3.3.1 (`fi-rr-cross` 0xf4f7, `fi-rr-plus` 0xfaac, copied in with fontTools from the npm package's .woff).
- 2026-12-02 (from Recent changes):  Shared to-do list in the chat notch.
- 2026-12-01 (from Recent changes):  Google Play closed testing (Alpha) published: build `2 (1.0.0)`, 177 countries, testers list `closed` (14), store listing (en), content rating, data safety, foreground-service and full-screen-intent declarations (calls), no ads / no…
- 2026-12-01 (from Recent changes):  Google Play feature graphic 1024×500: logo, «SinaiSar», tagline and four sample bubbles (game, YouTube, photo, voice) on the cream background;
- 2026-12-01 (from Recent changes):  Google Play: app `app.sinaisar.chat` created in Play Console;
- 2026-12-01 (from Recent changes):  Chats list notch narrower: the open list takes about two thirds of the screen (`(width − 24) × 0.65`, was nearly all);
- 2026-12-01 (from Recent changes):  One rubber for every pull-down notch: `common/notch_stretch.dart` (new) — `NotchStretch` (the stretch past the open notch, harder towards half the screen, elastic spring back in 0.7 s;
- 2026-12-01 (from Recent changes):  Profile QR hint: the first time the profile opens (once its code is known), the notch opens by itself, shows the QR code half a second and folds;
- 2026-12-01 (from Recent changes):  Play from the chats list: in the notch's live list a tap on a game's icon plays it right in the notch (the chat's name and photo above the board, kept current through `watchChat`;
- 2026-12-01 (from Recent changes):  Game buttons: restart and cancel are under the board from the start while a game is on (before: only after pulling the board further), as round icons without labels (`NotchMenuIcon`: refresh in the accent, ✕ in red;
- 2026-12-01 (from Recent changes):  Group chat QR: in the chat info sheet the chat code box has a QR icon (before copy and share) that unfolds a 200 pt QR code of `sinaisar.app/c/<code>` under the code (a camera or the app's scanner joins the chat);
- 2026-11-30 (from Recent changes):  QR scanner: + menu on the chats list → «Scan QR code» (`features/invite/qr_scanner_screen.dart`, new;
- 2026-11-30 (from Recent changes):  Profile notch with your code: the header is a `PullNotchBar`, folded at first;
- 2026-11-30 (from Recent changes):  Chats list notch: the header is a notch like a chat's (`features/chats/widgets/chats_notch.dart`, new `ChatsNotch`) with edge tabs at the chat's level (`ChatHeader.tabsBottom`, new) and its bottom level with theirs: search on the left…
- 2026-11-30 (from Recent changes):  A plain tap on a message opens its menu (before: only a long press).
- 2026-11-29 (from Recent changes):  Fix: after an incoming call the app showed 'No connection', 'No messages yet', 'Only you' and a nameless info sheet: every request got 401.
- 2026-11-29 (from Recent changes):  Chat media: no Photos/Voice tabs;
- 2026-11-29 (from Recent changes):  Reaction backdrop: every change of reactions scatters anew (random seed: other places, cell size 30–44 pt and 15–45% empty cells, so the count changes too);
- 2026-11-29 (from Recent changes): Chat background patterns (Chat colors → Background pattern: ready ones or own emoji, staggered grid; replaced by line drawings 2026-12-03).
- 2026-11-29 (from Recent changes): Reactions on text and voice messages fill the bubble's background (scattered emoji, pour-in animation).
- 2026-11-29 (from Recent changes): Notch haptics: a small tick (`selectionClick`) when the pull opens the notch fully, when it folds to the droplet (also when let go and it settles there) and when a swipe up folds the me…
- 2026-11-29 (from Recent changes): Folded notch: the voice mini player and typing dots sat in the status bar (the name's top padding folds away with it); `NotchExtras` now keeps the status bar's height + 4 above it while…
- 2026-11-29 (from Recent changes): App icon: the cream bubble (with the S and tail) is centred in the Tiffany circle and scaled ×1.128 so the tail's tip touches the circle's edge; the cream ring around the icon stays. `a…
- 2026-11-29 (from Recent changes): Notch swipe up is one step back, whatever its length: with the menu, a board, the video or game buttons shown, it only folds them away and the notch stays open with the name; the next s…
- 2026-11-29 (from Recent changes): Notch menu: YouTube (while the chat watches nothing) works like Games: the icons stay, YouTube is marked, and a row below holds the paste button the size of the menu icons (38, red tint…
- 2026-11-29 (from Recent changes): Notch mini player (voice playing): the pause mark is centred in its circle (`PlayPauseIcon` instead of the raw glyph, which sits left in the font; `notch_extras.dart`). Not checked on a…
- 2026-11-29 (from Recent changes): The screen stays on while a voice message is recorded (`wakelock_plus`: on when recording starts, off on send, cancel or leaving the chat; `message_field.dart`). Not checked on a phone.
- 2026-11-29 (from Recent changes): Room for the system bar at the bottom (Android 3-button navigation covered the onboarding terms): bottom padding + `MediaQuery.paddingOf(context).bottom` on onboarding, chats list, Lang…
- 2026-11-29 (from Recent changes): Onboarding: the 200 pt circle shows the app icon's Tiffany circle instead of the mountain photo (`assets/icon/logo.svg` → `assets/images/logo.png` 600 px via headless Chrome; `onboardin…
- 2026-11-29 (from Recent changes): Messages screen: title 32 → 24 pt, profile button 48 → 43 pt (`chats_screen.dart`).
- 2026-11-29 (from Recent changes): One look for empty and error states, as in Search messages: `common/state_message.dart` (`StateMessage`: icon in a round badge in the accent, title, softer subtitle, optional text button). Used in Sea…
- 2026-11-29 (from Recent changes): Fix: closing the profile photo viewer focused Your name and opened the keyboard. A tap on empty space unfocused with `FocusScope.of(context).unfocus()`, which leaves the field in the route's focus his…
- 2026-11-29 (from Recent changes): Profile → Your code: the code sits in a small rounded box (background colour, thin border), like inline code, so it reads as not editable next to Your name (`profile_screen.dart`). Not checked on a ph…
- 2026-11-29 (from Recent changes): Fix: Chat colors → My messages did not change the bubbles in the chat — `message_bubble.dart` read the app's colour (`ThemeStore`), now the chat's (`context.colorTheme` under `ChatColorsScope`). Not c…
- 2026-11-29 (from Recent changes): Profile code row: Share is a plain icon right next to Copy at the row's edge (no IconButton padding, `profile_screen.dart`). Chat info sheet icons follow the app accent (row icons, media, rename penci…
- 2026-11-29 (from Recent changes): Invite links, Android: Share buttons send `https://sinaisar.app/u/<my code>` (Profile → Your code, next to copy) and `/c/<chat code>` (chat-ready screen, group info sheet next to copy); texts `sharePe…
- 2026-11-29 (from Recent changes): Profile button on Messages has the chats' white 1.5 pt ring (as `ChatAvatar`), with a photo and with the person icon (`chats_screen.dart`). Not checked on a phone.…
- 2026-11-29 (from Recent changes): Default (Tiffany) background is now a light teal `#EDF8F7` instead of cream `#FFF8EC`, also first in the background picker (`theme_store.dart`, `color_theme.dart`, `app_colors_screen.dart`). Saved cus…
- 2026-11-29 (from Recent changes): App colors as sets: Profile → App colors shows 8 circles (Tiffany — default, matches the icon: accent `#0ABAB5`, background `#FFF8EC`, cards white; Sand — the old default; Ocean, Rose, Lavender, Sage,…
- 2026-11-29 (from Recent changes): New app icon: a Tiffany (`#0ABAB5`) circle with a cream speech bubble, the S cut through it (its ends run past the bubble into the background; the tail is drawn above the S, the S clipped 2 units wide…
- 2026-11-29 (from Recent changes): Report and block (store rules: Google Play UGC, App Store 1.2). Backend (`../sinai-go/internal/safety/`, migration 0010 `blocks`/`reports`, deployed): block/unblock/list, reports of a message or a per…
- 2026-11-29 (from Recent changes): White screen at start of the SinaiSar APK fixed: `Firebase.initializeApp` threw `duplicate-app` because the new `google-services.json` lists two API keys and Android takes the first, while `firebase_o…
- 2026-11-29 (from Recent changes): Account deletion: backend `DELETE /v1/me` (`../sinai-go/internal/account/`: one transaction deletes the user, chats they own, their one-to-one chats, every message they sent elsewhere, reactions/membe…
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

- Private groups (2026-12-10, Daniel): two kinds, open (default, as before) and private; only owner and admins let people in (a member's link or code leads to a request too); making a group private keeps every member; a declined person may ask again after 24 hours; only the owner switches privacy.
- Bazar Blot (2026-12-04, Daniel): to 301; 2×2 only; trump only when the opponents take the trick; contra ×2, recontra ×4; bids 8–56, capot is a flag with the number (alone from 25); English deck by default, French and the drawn one in the settings, no four-colour option. Armenian words: Քուանշ (contra), Սուր (recontra), Խոսալ (bid), A (no trumps), ԿՊ (capot), Թերզ (terz, not Տերց), 50, 100, 4 թուղթ, Բլոտ. Combinations: offered on the first card, shown to all on the second; equal ones: the one announced first counts. Score: made — the bid + own points (8 and 11 → 19), the others their own; lost — the others 16 + the bid; under Քուանշ/Սուր only the bid is multiplied (8×2 + 16, 8×4 + 16) and the other side gets 0; the bid is reached on raw points (bid 9 with 89 is lost), points in tens round a half up (45 → 5, 44 → 4); no trumps (Бой): aces 19 (deal still 162), the bid counts double; a capot bid over 25 needs a higher number (26 capot); a trump on the table must be beaten when possible. Combinations and blot count toward the bid; on a lost bid or a contra they go to the side that wins. Capot: 25 instead of 16 (bid 25 capot made: 25 + 25 + combinations; bid 8 with every trick: 8 + 25 + combinations). Бой: bid ×2, under Քուանշ ×3, under Սուր ×5; shown as A. Only the team with the strongest combination shows it (2026-12-04). The game is in Armenian only for now, its name "Bazar Blot" in English (2026-12-04). A player who lets their time run out gets 5 s turns until they move in time again; three rounds with nobody moving end the game for good, the room then only shows the score (2026-12-05). Քուանշ at any moment of the bazar, only against the opponents; three passes on a bid give the bidder another word (raise, or the same number with another trump) until they pass; over an opponent's trump with only lower trumps, any card (2026-12-18).
- Battleship (2026-12-03, Daniel): ships placed at random with Shuffle (no hand placing at first); a hit shoots again; one field at a time, switching itself with the turn. The server keeps the fleets (`chats.sea`) and answers hits, so no one can peek.
- Account deletion removes everything the person sent (messages, photos, voice, reactions in every chat) and the chats they created, not only the profile (2026-11-29, Daniel). Today the schema keeps messages of deleted users (`sender_id` SET NULL, `sender_name` kept), so the deletion code must delete them explicitly.
- Name: SinaiSar (2026-11-29). "Sinai" is taken in the App Store (a food app) and crowded in search; *sar* is Armenian for mountain. Ids `app.sinaisar.chat` (domain sinaisar.app).
- **Apple sign-in only on iPhones** (2026-12-16, was "none"): the App
  Store asks for a private way in next to Google (rule 4.8). Such an
  account opens on Android only after adding Google to it in the profile.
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

- Call video over other apps, picture-in-picture (Daniel, 2026-12-19, later): the folded video call's window (`_CallWindow`) stays on screen when the app is left. Android: the system PiP mode (`android:supportsPictureInPicture`, `enterPictureInPictureMode` on leaving during a video call, the call screen drawn small). iPhone: `AVPictureInPictureController` with a video-call source (iOS 15+) fed from WebRTC's frames — native work beside `flutter_webrtc`, bigger.
- Message translator (Daniel, 2026-12-12, later): "Translate" in the message menu (`message_menu.dart`), the translation under the text with "Show original". Options weighed: (a) unofficial free Google Translate endpoint (the one Chrome uses) called from the phone — no key, all 7 app languages incl. Armenian, but against Google's terms and may break any day; per-user IPs avoid rate limits; (b) Azure Translator F0 via the backend (`POST /translate`, key and region in sinai-go's env, translations cached per message) — ~2M chars/month free, has Armenian, needs an Azure account with a card; (c) Google Cloud Translation, ~500k chars/month free, card; (d) on-device ML Kit (`google_mlkit_translation`) — free and offline, ~30 MB per language, but no Armenian. Yandex: official API is paid, unofficial one breaks often — not used. Leaning to (a) with the UI kept so it can switch to (b) if it breaks; not decided.
- Private groups (built 2026-12-10, see Recent changes): left — deploy the backend, try on two phones; maybe a push tap for owner/admins opening the requests sheet, and showing "Private" to members in the chat's sheet.
- Premium and live typing (Daniel, 2026-12-06, later): maybe tie the Live typing switch to premium. For now it is a free mutual switch (see Recent changes). If it becomes paid, weigh GDPR (privacy by default; turning one's own off must stay possible) and store rules on what may be paid.
- Battleship: first version built 2026-12-03 (see Recent changes); left:
  deploy the backend, try it on two phones, maybe placing ships by hand
  (drag, tap to turn), a hit/sink animation and sound.
- Invite links (Daniel's plan, 2026-11-29). Android done, the Play
  referrer too (2026-12-06, to try from the internal testing track);
  left: iOS done 2026-12-19 (see Recent changes), to deploy and try on an iPhone.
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
- Before the release: register `app.sinaisar.chat` in Firebase (Android with SHA-1/256, iOS with the APNs key), replace `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart` (`flutterfire configure`); link https://sinaisar.app/privacy in the stores, https://sinaisar.app/delete-account in Google Play's Data safety; report/block for user content (rule 1.2); `PrivacyInfo.xcprivacy`.
- Calls, one to one (groups later, would need an SFU such as self-hosted
  LiveKit and a bigger server). Own WebRTC, no Agora-like services. Done:
  steps 1–5 and 7 (coturn, signalling, voice, video, Android ringing with
  the app closed, reconnects/ringback/proximity; contract in
  `../sinai-go/README.md`). Step 6, iOS
  CallKit + PushKit, is written (2026-12-17), not tried on an iPhone yet.
  Also left: TURN over TLS on
  443 (shared with Caddy), camera glare, asking for Android 14's
  full-screen permission.
- Security, left from the 2026-12-05 audit (the files and sessions fixes
  are done): database backups copied off the server; iOS push
  entitlements (`aps-environment`, Associated Domains); maybe
  the owner approving new members or changing a group's code;
  smaller ones: client-written game state, 500 on a non-UUID message id,
  names with control/RTL characters, blocked person re-opening a direct
  chat, permanent personal code, `DeclineKey` = `JWT_SECRET`,
  `allowBackup`, release falling back to the debug key.
- Firebase App Check, at the release (needs Google Play and the own
  signing key; App Attest on iPhone). Plan agreed 2026-11-28: the app turns
  it on only with `--dart-define=APP_CHECK=true` (plain builds don't), the
  token goes in a header from `ApiClient`; the backend checks it (Google's
  keys, like sign-in) under `APP_CHECK=off|log|enforce` in `.env`, `off` by
  default. Rollout: register the apps in the console (Daniel), try the
  debug provider, build with the flag, `log` first, then `enforce`.
  After the release with signed uploads, raise `min_build`.
- Profiles, next: maybe more fields (status, birthday, links). Decided 2026-12-06: profile fields are seen by everyone who opens the profile.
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

- Red heart emoji on Android, chess pieces in the release APK (fixed,
  waiting for Daniel's phone check).
- Pausing video while recording voice; the game-starts-while-menu-open fix
  (needs a second person).
