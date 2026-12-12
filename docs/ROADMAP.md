# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2026-12-17: Build 11 (1.0.0+11): iOS is iPhone only for now (`TARGETED_DEVICE_FAMILY` = 1, so no iPad screenshots or review), uploaded to App Store Connect, not submitted; the Android AAB is built and signed, not uploaded to Google Play. Neither was run on a device.
- 2026-12-17: App Store Connect no longer asks about encryption for each build: `ITSAppUsesNonExemptEncryption` = false in `ios/Runner/Info.plist` (only standard algorithms: TLS, WebRTC). Holds while the app is not offered in France, which wants its own declaration. From the next build on; not checked yet.
- 2026-12-16: "Continue with Apple" on iPhones (Daniel; App Store rule 4.8), above Google on onboarding: Firebase's own `signInWithProvider(AppleAuthProvider)`, no new package, no backend change; Profile → Account shows Apple and, for an account made with it, "Add a Google account" (`linkOrSwitch`, now with `inUseMessage`) so that it opens on Android; deleting an account first takes back Apple's access (`revokeApple`). Also iPhone push: `NotificationService.init` waits for Apple's token before Firebase's, and listens for taps and new tokens first. Files: `auth_repository.dart`, `account_link.dart`, `account_options.dart`, `onboarding_screen.dart`, `notification_service.dart`. Analyzer only, not run; left: the Apple provider in Firebase (with a key, for revoking), Apple in the privacy policy on sinaisar.app.
- 2026-12-16: iOS signing set up (Daniel's Apple Developer account, App ID `app.sinaisar.chat`): Team `7DTULDR3B2`, automatic signing, `ios/Runner/Runner.entitlements` with push, Associated Domains (`applinks:sinaisar.app`) and Sign in with Apple — `project.pbxproj`. Built and signed for the App Store (1.0.0+10, `build/ios/ipa/S-Kap.ipa`) and uploaded to App Store Connect on 2026-12-17 (fit for TestFlight and review, not submitted); the next upload needs a higher build number, and from April 2027 Xcode 27. `flutter build ipa` fails while the team has no devices: archive with `CODE_SIGNING_ALLOWED=NO`, `codesign -s - --entitlements Runner.entitlements` the app in the archive, then `xcodebuild -exportArchive -allowProvisioningUpdates`; the APNs key is in Firebase; left: `apple-app-site-association` on sinaisar.app.
- 2026-12-12: Color palette: a transparency strip under the hue strip (Daniel) — `_AlphaStrip` over a checkerboard, the preview circle shows the checkerboard too; the palette now keeps the picked colour's alpha (was forced opaque) — `lib/common/color_palette.dart`. Applies to every slot that opens the palette (app and chat colors). Not verified on a device.
- 2026-12-12: Chat colors: "Their messages" (`ColorSlot.theirBubble`, `ColorTheme.theirBubbleOverride`/`theirBubble`; default = app cards colour, swatches incl. dark ones) and text that reads on any fill (Daniel: dark colours hid the text): `readableOn` / `insideBubble` + `ColorThemeScope` in `color_theme.dart` — each bubble's subtree gets light text on a dark bubble, meta/ticks/`myAccent` follow; sender name, forwarded label, wallpaper lines and the live-typing bubble follow the chat background — `message_bubble.dart`, `typed_bubble.dart`, `chat_wallpaper.dart`, `app_colors_screen.dart`, `theme_store.dart`, arb ×7. Not verified on a device (polls, files, voice on a dark bubble worth a look).
- 2026-12-12: Every chat shows the first ready pattern ("chat" doodles: hearts, smileys, bubbles) until its own is picked (Daniel): `ChatWallpaper.fallback`; `ChatWallpaperStore` now keeps "none" as null (picker's ⊘ still gives the plain colour) and `reset` (Chat colors → reset) brings the default back — `lib/theme/chat_wallpaper.dart`, `app_colors_screen.dart`. Chats that had none before now show the pattern. Not verified on a phone.
- 2026-12-12: One glass switch on both platforms (Daniel: Android's Material switch looked bad): `GlassSwitch` (`lib/common/glass_switch.dart`) — a 52×32 pill, clear dark glass off / accent gradient on, white rim and a gloss on its top half, a glossy white knob with a shadow sliding with a small overshoot; tap or swipe, haptic tick, faded when disabled, RTL aware. Replaces `Switch.adaptive` in the chat info sheet (private group, hide chat), New group (private), Profile (live typing) and the report sheet's "also block" (red, was `SwitchListTile`). Checked: iPhone simulator (on in Profile, off in the chat sheet). Not verified: Android.
- 2026-12-12: Lighter dialogs, sheets and the message menu (Daniel: the grey glass was too dark to read): `Glass.overlayTint` 0xFFA9B0B4 → 0xFFE8ECEE at 90% (was 85%), `chatOverlayTint` now the same (`edge_tab.dart`); every `showAppSheet`, `AppDialog`, the Blot settings sheet and the message menu use it. `AppIcons.lock` is Material's `lock_outline_rounded` (the Uicons lock sat left of its circle; used in the chat menu, hidden chats, chat info, join request, phone and create group). Checked: simulator (chat menu, Hide chat dialog). Not verified: the message menu over a chat, Android, the dark wallpapers.
- 2026-12-12: Hidden chats (Daniel: only "secret word in the search"): a long press on a chat opens a sheet with everything the swipes had (pin, mute, folder, delete/leave) plus "Hide chat"; the swipes and `flutter_slidable` are gone. "Hide chat" opens a dialog explaining the password / secret word (at least 4 letters, field with no suggestions or keyboard learning); the chat leaves the list, folders (and their unread counts), the forward list and the usual search, and shows (with a lock) only when the chats search is exactly its word; its menu then has "Show in list". The app sends only SHA-256 of `s-kap hidden|<user id>|<word, trimmed, lower case>` (`crypto`), so the backend never sees the word. Backend (sinai-go): migration 0028 `chat_members.hidden_key`, `PUT/DELETE /v1/chats/{code}/hidden {key}` (64 hex), `hiddenKey` in the chat and the list (own only, left out of `chat.updated`, in `chat.mine`); `push.Service` sends who hid the chat a bare "S-Kap / New message" with no chat code (only opens the app) for every push of that chat, and Android call pushes without the caller name. Files: `hidden_chats.dart`, `chats_screen.dart`, `chat_summary.dart`, `chats_api.dart`, `forward.dart`, `app_dialog.dart` (`DialogTextField.secret`), arb ×7; backend `internal/chats/store.go`, `handler.go`, `internal/push/service.go`, smoke, README. Checked: `flutter analyze`, `go test ./...`, smoke against a local server (237 PASS). Backend deployed 2026-12-12 (migration 0028 applied, API up). Not verified on a phone; a forgotten word: the chat still opens without the list (+ → Enter a code → the person's code → their profile → Message, which asks the backend for the direct chat; a group by its code), and its info sheet (tap on the notch) has a "Hide chat" switch under Notifications for every chat (on asks for the word, off shows it in the list again; hint "Shown only when its secret word is typed…" while on) (`chat_watch.dart` keeps `hiddenKey`, from `chat.mine` too; `chat_info_sheet.dart`); iOS VoIP call pushes still carry the caller's name; the search field no longer suggests words.
- 2026-12-11: A direct chat's right tab is the call only, a green phone (`0xFF34C759`, iOS call green), no search (Daniel); groups keep search; neither shows before the chat is loaded, so a direct chat doesn't flash search. Search in a direct chat is gone for now (it has no other way in). File: `chat_header.dart`. Checked in the simulator (chat with Bot).
- 2026-12-11: Group messages as in Telegram (Daniel picked variant A of the four drawn): others' messages have a 38 px photo column on the left (a tap opens the person's profile, `PersonProfileScreen.open`), the photo (or a letter in the name's colour, glass avatar) by the last message of a run; the sender's name is inside the run's first text bubble in their colour (`avatarColorFor`, the letter avatars' palette; above other kinds of bubble, coloured); in groups every bubble's tail (corner + ear) is at the bottom of a run's last message, mine too; direct chats keep the top tail and the name over the bubble, now black (was grey). Files: `message_bubble.dart` (`showAvatar`, `endsGroup`, `senderPhotoUrl`, `_withAvatar`, `_withName`, `_Ear.below`), `chat_screen.dart` (`_endsRun`, `_memberPhoto`), `chat_avatar.dart` (`avatarColorFor`). Checked in the simulator ("Моя открытая": Carol ×2, Bot). Not verified: photos, voice/poll/image bubbles in a group, reactions chips under a last bubble, a guest of an open group (no live chat → direct-chat look), Android.
- 2026-12-11: Join requests seen in the chats list (Daniel): owner and admins of a private group get an outlined "person+ N" pill next to the unread count; Decline in the requests sheet is red (`destructiveSoft`). A banner in the chat was tried and removed (Daniel: it looked bad). Backend: `GET /v1/chats` has `requests` (owner/admins of a private group, else 0), and `GET /v1/chats/{code}` now gives the count only to them. Files: `chats_screen.dart` (`_RequestsBadge`), `chat_summary.dart`, `chats_api.dart`, `join_requests_sheet.dart`, `app_icons.dart` (`personAdd`); sinai-go `internal/chats/store.go`, smoke, README. Checked: smoke 232 PASS; in the simulator the pill "2", red Decline. Not verified: the pill updating in the list without reopening, Android, a release build (Material icon kept by tree-shaking). Backend deployed 2026-12-11.
- 2026-12-11: Calls only in a one-to-one chat (Daniel: never in a group, even one of two): the notch's call tab and "call back" on a call message show only when the chat is `direct`; backend `calls.Service.Start` refuses a group with 400 (`Direct` hook → `chats.Store.IsDirect`). A private group's guest cover has the app's plain background (`backgroundPrimary`, as the chats list) without the chat wallpaper, so its grey text reads (Daniel). Files: `chat_header.dart`, `chat_screen.dart`; sinai-go `internal/calls/service.go`, `internal/chats/store.go`, `cmd/server/main.go`, smoke, README. Checked: smoke 231 PASS, in the simulator (group of two without the call tab, the cover's background). Deployed 2026-12-11 (migration 0027 applied, API up).
- 2026-12-10: Private groups in the app (Daniel's plan in "Planned"): New group has a "Who can join" switch "Private group" (open by default, the hint under it says what each means); in the chat's sheet the owner switches it and owner/admins of a private group get a "Join requests · N waiting" row opening a sheet with Accept / Decline per person (`join_requests_sheet.dart`, reloads on `chat.updated`). A guest of a private group (code screen, `/c/` link, QR) sees its photo, name, member count and "This group is private…" instead of messages (no messages are loaded) and "Request to join" where Join is (`join_request.dart`: `PrivateGroupCover`, `RequestToJoinBar`); after it "Request sent · Cancel"; declined: "ask again in a day" with the button off; accepted (live `chat.request`) the chat builds again as a member, as after Join. The code screen's card says "Private group · N members". Files: `chats_api.dart`, `chat_watch.dart` (`private`, `requests`), `chat_screen.dart`, `chat_info_sheet.dart`, `create_chat_screen.dart`, `start_chat_screen.dart`, `invite_links.dart`, `chat_event.dart`, `chat_bloc_backend.dart`, `app_router.gr.dart`, arb ×7 (14 keys). Also `main.dart`: a debug build with `DEV_AUTH_URL` signs in as the callbot's test user first, even with a Google account left signed in (it used to skip the dev sign-in then). Checked in the simulator against a local backend: create switch, owner sheet (switch, "2 waiting", Accept → toast and count drops live), guest cover and Request → "Request sent · Cancel", accepted by Bot → the chat rebuilds as a member with the messages. Not verified: Decline/"ask again in a day" and Cancel on screen, Android, a real push.
- 2026-12-10: backend: private groups. Migration 0027: `chats.private` (default false, old groups stay open) and `join_requests` (chat, user, `pending`/`declined`, created/decided). `POST /v1/chats {private}`, `PATCH {private}` (owner; made open, waiting requests are dropped); chat JSON has `private` and `requests` (pending count); `/preview` adds `private`, `request`, `askAgainAt`. A private group: `/join` 403 `private`, a guest's `/messages` 403 `private`; `POST …/requests` (Guess-limited; push "X asks to join the group" to owner and admins; 403 `declined` for 24 h after a decline), `DELETE …/requests/me`, `GET …/requests`, `POST …/requests/{userId}/accept|decline` (owner and admins; accept = member, push to them). Live: `chat.request {status}` to the asker, `chat.updated` to members. Files: `internal/chats/requests.go`, `requests_handler.go`, `store.go`, `handler.go`, `internal/messages/handler.go`, `internal/push/notify.go`, README; smoke: a private-group block, ports settable (`SMOKE_API`, `SMOKE_CERTS_PORT`), the stale "can't read before joining" check now expects a guest read of an open group. Checked: `go test ./...`, full smoke against a local server on :8091 (230 PASS). Deployed 2026-12-11 (migration 0027 applied, API up).
- 2026-12-10: The create screen is titled "New group", as its + menu item (Daniel: it said "Create a chat"); `createChat` text removed from the 7 arbs — `create_chat_screen.dart`. Checked in the simulator.
- 2026-12-10: + menu: the item circles sit 12 px further from the right edge (Daniel: they hugged it) — `new_chat_menu.dart` (`_edgeRoom`). Checked in the simulator.
- 2026-12-10: One screen for any code (Daniel picked variant A of https://claude.ai/artifact/Fks4qtNLEaTcxFSnUe26Zn, page "Экран кода"): + menu → "Enter a code" (`StartChatRoute`, `start_chat_screen.dart` rewritten) takes a group's code (6) or a person's (8; looked up at once, 6 after a 0.7 s pause so a half-typed person's code isn't a wrong guess); a card under the field opens the person's profile or the group's chat; Paste also takes the code out of an invite link; Scan QR at the bottom. A group not joined opens as a guest (`ChatRoute(guest: true, members:)`): its messages read-only (no reactions, menus, notch, search, call, hints, read marks), a Join button for the field; Join builds the chat again in place as a member (no navigation). `/c/` links and QR codes open the same way instead of the "Join?" dialog. "New message" and `FindPersonScreen` removed; + menu: Enter a code, New group (→ `CreateChatRoute`), Scan QR, Share my code. Unused texts removed. Files: `start_chat_screen.dart`, `chat_screen.dart`, `chat_header.dart`, `chat_bloc_backend.dart`, `chat_event.dart`, `invite_links.dart`, `chats_screen.dart`, `settings_section.dart`, `app_router.dart`, arb ×7. Checked: `flutter analyze`. Not verified: on a phone; needs the backend change below deployed (else a guest chat shows no messages).

## Done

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
- Bazar Blot (2026-12-04, Daniel): to 301; 2×2 only; trump only when the opponents take the trick; contra ×2, recontra ×4; bids 8–56, capot is a flag with the number (alone from 25); English deck by default, French and the drawn one in the settings, no four-colour option. Armenian words: Քուանշ (contra), Սուր (recontra), Խոսալ (bid), A (no trumps), ԿՊ (capot), Թերզ (terz, not Տերց), 50, 100, 4 թուղթ, Բլոտ. Combinations: offered on the first card, shown to all on the second; equal ones: the one announced first counts. Score: made — the bid + own points (8 and 11 → 19), the others their own; lost — the others 16 + the bid; under Քուանշ/Սուր only the bid is multiplied (8×2 + 16, 8×4 + 16) and the other side gets 0; the bid is reached on raw points (bid 9 with 89 is lost), points in tens round a half up (45 → 5, 44 → 4); no trumps (Бой): aces 19 (deal still 162), the bid counts double; a capot bid over 25 needs a higher number (26 capot); a trump on the table must be beaten when possible. Combinations and blot count toward the bid; on a lost bid or a contra they go to the side that wins. Capot: 25 instead of 16 (bid 25 capot made: 25 + 25 + combinations; bid 8 with every trick: 8 + 25 + combinations). Бой: bid ×2, under Քուանշ ×3, under Սուր ×5; shown as A. Only the team with the strongest combination shows it (2026-12-04). The game is in Armenian only for now, its name "Bazar Blot" in English (2026-12-04). A player who lets their time run out gets 5 s turns until they move in time again; three rounds with nobody moving end the game for good, the room then only shows the score (2026-12-05).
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

- Message translator (Daniel, 2026-12-12, later): "Translate" in the message menu (`message_menu.dart`), the translation under the text with "Show original". Options weighed: (a) unofficial free Google Translate endpoint (the one Chrome uses) called from the phone — no key, all 7 app languages incl. Armenian, but against Google's terms and may break any day; per-user IPs avoid rate limits; (b) Azure Translator F0 via the backend (`POST /translate`, key and region in sinai-go's env, translations cached per message) — ~2M chars/month free, has Armenian, needs an Azure account with a card; (c) Google Cloud Translation, ~500k chars/month free, card; (d) on-device ML Kit (`google_mlkit_translation`) — free and offline, ~30 MB per language, but no Armenian. Yandex: official API is paid, unofficial one breaks often — not used. Leaning to (a) with the UI kept so it can switch to (b) if it breaks; not decided.
- Private groups (built 2026-12-10, see Recent changes): left — deploy the backend, try on two phones; maybe a push tap for owner/admins opening the requests sheet, and showing "Private" to members in the chat's sheet.
- Premium and live typing (Daniel, 2026-12-06, later): maybe tie the Live typing switch to premium. For now it is a free mutual switch (see Recent changes). If it becomes paid, weigh GDPR (privacy by default; turning one's own off must stay possible) and store rules on what may be paid.
- Battleship: first version built 2026-12-03 (see Recent changes); left:
  deploy the backend, try it on two phones, maybe placing ships by hand
  (drag, tap to turn), a hit/sink animation and sound.
- Invite links (Daniel's plan, 2026-11-29). Android done, the Play
  referrer too (2026-12-06, to try from the internal testing track);
  left: iOS (Associated Domains, needs the Apple Developer account).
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
  `../sinai-go/README.md`). Put off: 6) iOS CallKit + PushKit — needs the
  Apple Developer Program, a Team in the Xcode project, push
  entitlements, an APNs `.p8` key (Daniel) and a real iPhone; the backend
  then sends VoIP pushes straight to APNs. Also left: TURN over TLS on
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
