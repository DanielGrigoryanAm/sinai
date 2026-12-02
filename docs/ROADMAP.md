# Sinai roadmap

Keep this short: what is done, what is planned, what was decided and why.
Update it when a feature lands or a plan changes.

## Recent changes

Newest first, one line per task (see the rule in `CLAUDE.md`).

- 2026-12-03: Build 1.0.0+3 for the closed test (Alpha): `pubspec.yaml` version bump, AAB built with the chat folders work (uncommitted at build time). Not verified: Play review and install on a tester phone.
- 2026-12-03 — Folder editor: the chats list shows 4 rows at most, the rest scroll, with a scroll thumb on the right while there are more than 4. The open Messages notch no longer folds on a tap inside it (a stray tap in the editor closed it): it folds by a tap outside, a swipe up, or Cancel, which now folds the whole notch. `folder_menu.dart` (`onClose`), `chats_notch.dart`, `chats_screen.dart`. Seen in the iOS simulator with 7 chats.

- 2026-12-03 — Messages notch: the live chats are gone from it (no list of your-turn games / videos, no count pill under the title, no hop, no game played in the notch) — the folders took their place; `ChatsNotch` lost `live`/`onOpenLive`/`onOpenChat` and `_LiveRow`/`_LiveCount`/`_InlineGame`, `chats_screen.dart` `_openLive`/`_live`. Folder editor: the colour row and the chats list no longer cut off the picked colour's ring and the photos' shadows (`_bleeding`: 6 pt room round the lists, reaching past the sides so items stay aligned). `chats_notch.dart`, `folder_menu.dart`, `chats_screen.dart`. Seen in the iOS simulator.

- 2026-12-03 — Quick folder switching: a left/right swipe on the folded Messages notch goes to the next / previous list (Main, then the folders in their order; at either end it stays with a light buzz); the title slides in from the side swiped to. With two or more lists, small page dots sit over the title (the current one a wider accent pill). `chats_notch.dart` (`pages`, `page`, `onSwipe`, `_PageDots`), `chats_screen.dart` (`_pages`, `_swipeFolder`). Seen in the iOS simulator with Main + 1 folder, both ways.

- 2026-12-03 — The Messages notch opened is as wide as what it shows: no more forced two-thirds width with empty sides around the folder icons; only the live chats' rows keep it (names need room), the folder editor and wide boards nearly the full width. The other notches (chat, CustomAppBar, PullNotchBar) already hugged their content. `chats_notch.dart`. Seen in the iOS simulator (folder icons only); with live chats not looked at.

- 2026-12-03 — Chat folders on Messages (Daniel's design): pulling the notch down shows round icons in lines of 4 and 3 — Main (chats in no folder), the user's folders (unread badge), + ("New folder" under it while there are none). A tap shows that folder's chats instead of the list (title = folder name, back → Main); a chat in a folder is gone from Main; one chat, one folder; search looks through all chats. + opens an editor right in the widened notch: preview, name, 45 Material icons (`folderIcons`, keys kept by the backend), 12 colours (next unused picked), chats with ticks (one in another folder shows its icon), Create. Long press on a folder: drag to reorder (others wobble), let go in place → the same editor with Save/Delete (confirm; its chats go back to Main). A chat's long press or swipe → "Move to folder" sheet (Main, folders, New folder → editor with the chat ticked). App: `features/chats/folders.dart` (`ChatFolder`, `FolderStore`: cache, live `folders.updated`, moves shown at once), `widgets/folder_menu.dart`, `chats_notch.dart` (`menu`, always opens), `chats_screen.dart`, `ChatSummary.folder`, 11 l10n keys. backend: `folders` table + `chat_members.folder_id` (migration `0015_folders.sql`), package `internal/folders`, `GET/POST /v1/folders`, `PATCH/DELETE /v1/folders/{id}`, `PUT /v1/folders/order`, `PUT /v1/chats/{code}/folder`, `folder` in the chats list; test `TestClean`, smoke checks added (not run: callbot held :9098), API tried by curl. Tried in the iOS simulator against a local backend: create with chats, Main/folder switching, move sheet, New folder from a chat, edit icon, reorder. Not verified: unread badges, delete from the app, Android, another phone getting `folders.updated`. Backend deployed 2026-12-03.

- 2026-12-03 — Messages: the chat rows' side padding halved, 24 → 12 (`chats_screen.dart`, `_ChatTile`). Seen in the iOS simulator.

- 2026-12-03 — App Colors: every background a little darker (each RGB channel × 0.955): the 8 presets' backgrounds (`theme_store.dart`), the 11 background swatches (`app_colors_screen.dart`), the default theme's (`color_theme.dart`, tiffany EDF8F7 → E2EDEC). Presets apply at once (saved by id); a custom background picked before keeps its old value. Cards, accent, bubbles unchanged. Seen in the iOS simulator (tiffany); other presets and Android not looked at.

- 2026-12-03 — Messages: the + button is now a tab out of the right screen edge, like the search/profile tabs at the top but bigger (62×54 vs 53×45), in the accent colour with a white +, curve below it; the menu's small buttons rise over it as before, + still turns into ×. `EdgeTab` got optional `size` and `color`; the menu moved from `floatingActionButton` into the screen's `Stack` so the tab sits flush on the edge. `new_chat_menu.dart`, `edge_tab.dart`, `chats_screen.dart`. Seen in the iOS simulator (closed and open menu); not checked on Android or a phone.

- 2026-12-03 — Notch menu icons can be rearranged: a long press on any icon but the calls picks it up (bigger, with a shadow), the others wobble and hop to show they make room, dragging over one takes its place (the lines reflow with the glide); letting go drops it and the others stop wobbling. The order is this phone's (SharedPreferences `notch_menu_order`), calls always first. `notch_menu.dart`. Daniel tried it in the simulator. Not verified yet: Android.

- 2026-12-02 — Notch menu panels one at a time: the to-do list, pinned messages, poll and timer now open under all the icon lines (one `_Panel` in `notch_menu.dart`), so no icon moves when one opens; opening another closes the open one. Games / YouTube rows still open under the first line and push the lines down. Tried in the simulator.

- 2026-12-02 — Timer & alarm in the notch menu (line 3): one per chat, any member sets a timer (three wheels hours:minutes:seconds, `_TimerWheels`) or an alarm (time of day, next occurrence) with an optional label, sees the countdown, cancels it; after ringing it shows "Rang at …" until taken down. When due it rings everyone in the chat: open apps get the `alarm` live event → `AlarmLayer` full-screen (gradient, pulsing rings, label, Turn off / Open chat) with the phone's ringtone + buzz for up to a minute; Android with the app closed/in background gets a silent push → the callkit incoming screen (label as caller, Open chat / Turn off); iPhones get a plain push with a sound (real ringing needs PushKit, put off). App: `chat_alarm.dart` (`ChatAlarm`, `AlarmStore`, `AlarmPanel`), `alarm_ringer.dart` (`AlarmRinger`, `showSystemAlarm`, `AlarmLayer`), `system_call.dart` (background `alarm`), `main.dart`, `notch_menu.dart`, `chat_header.dart`, `chat_watch.dart`, l10n `alarm*`/`timer`. backend: `chats.alarm` + `alarm_due` (migration `0014_alarm.sql`), `PUT/DELETE /v1/chats/{code}/alarm`, `RunAlarms` (every second, `FOR UPDATE SKIP LOCKED`), `push.Alarm`; test `TestNewAlarm`. Tried in the simulator (local backend): 1-min timer counted down, rang with the in-app screen, Daniel turned it off. Backend deployed 2026-12-02. Not verified: Android ringing with the app killed (callkit), iPhone push, alarm (time-of-day) mode.

- 2026-12-02 — Poll in the notch menu: one current poll per chat (a new one replaces it), any member starts it (question + 2–6 options), votes for one option (tap again takes it back), sees the counts, a bar per option and who voted for what; New poll / End poll. The others get a push ("📊 X started a poll: …") and the notch hops until they vote; the menu then opens on the poll. App: `poll.dart` (`ChatPoll`, `PollStore`, `PollPanel`), `notch_menu.dart`, `chat_header.dart`, `chat_watch.dart` (`poll`), l10n `poll*`. backend: `chats.poll` jsonb (migration `0013_poll.sql`), `POST/DELETE /v1/chats/{code}/poll`, `PUT /v1/chats/{code}/poll/vote {id, option}` under a row lock, `push.Poll`; tests `TestPoll`. Tried in the simulator (local backend): start, vote, names. Backend deployed 2026-12-02. Not verified: the push and the hop (needs a second person), another member's vote showing live.

- 2026-12-02 — Pinned messages: any member pins/unpins a message from its menu (Pin / Unpin), several per chat (up to 30). A pin icon in the notch menu (second line, after the to-do list) opens the list under it, newest pin first: sender, start of text or Photo/Voice/Call; tap scrolls to the message, the cross unpins. App: `pinned_list.dart` (`PinnedPanel`), `notch_menu.dart`, `chat_header.dart`, `chat_screen.dart`, `message_menu.dart`, `message_bubble.dart`, `chats_api.dart` (`pin`/`unpin`), `chat_watch.dart` (`pinned`), `AppIcons.pin` (Material push_pin), l10n `pin/unpin/pinFailed/pinned/pinnedEmpty`. backend: table `chat_pins` (migration `0012_pinned_message.sql`, cascade on message delete), `PUT/DELETE /v1/chats/{code}/pins/{messageId}`, GET returns `pinned: [{id,text,kind,senderName,by}]`; editing or deleting a pinned message sends `chat.updated`. Tried in the simulator (local backend): pin two, list shows, unpin. Not verified: backend not deployed, tap-to-jump on an old message, editing/deleting a pinned message; no push or service message on pin.

- 2026-12-02 — Game board inside the notch menu: picking a game shows its board under the menu's top row (calls, games, YouTube stay; the lines below give way); the games icon then folds the board away and brings it back as it was; pulling while a game is on opens the menu with the board, so the to-do list and YouTube are reachable during a game. Cancel leaves the menu open. Chess board 48 pt smaller to leave room for the top row. Files: `notch_menu.dart` (`board`, `playing`, `onToggleBoard`), `chat_header.dart`. Tried in the simulator with tic-tac-toe (local backend); chess/checkers sizes and the "Your turn" link from the chats list not looked at.

- 2026-12-02 — Crosses and the to-do plus from the icon font: `UiconsRegular.ttf` got two glyphs from Uicons Regular rounded 3.3.1 (`fi-rr-cross` 0xf4f7, `fi-rr-plus` 0xfaac, copied in with fontTools from the npm package's .woff). `AppIcons.close` is now the Regular cross everywhere (the Thin one read as a letter), new `AppIcons.plus` (no circle) on the to-do add button; tic-tac-toe's ✕ text and the Material crosses on the update banner and the call screen use `AppIcons.close`. The circled `AppIcons.add` stays elsewhere; the Thin cross glyph is left unused in `UiconsThin.ttf`. Seen in the simulator (to-do list); update banner, call screen and tic-tac-toe not looked at.

- 2026-12-02 — Shared to-do list in the chat notch. Notch menu icons now flow in lines of 4 and 3 by turns (a line of 3 sits between the icons of the 4, partial lines start from the left); what an icon opens (games row, YouTube paste, the to-do list) takes the next line and the rest reflow: to-do sits between the calls, under the first call once games open. Icons glide to their new places (`_Glide`: GlobalKey per icon, position read at paint, slide 260 ms); the glide itself seen only in the simulator's end states, judge on the phone. The notch's outer `AnimatedSize` (chat_header) is now top-aligned: centred, it snapped when the menu's rows animated inside it and the whole notch content jumped. `TodoPanel` is as wide as a line of four, so the notch doesn't widen; tick, remove, add; shows at once, server copy wins. Tried in the simulator against the local backend. App: `lib/features/chat/widgets/todo_list.dart`, `notch_menu.dart`, `chat_header.dart`, `api/chat_watch.dart` (`todo`), l10n `todoList/todoHint/todoEmpty/todoFailed`. backend: column `chats.todo` (migration `0011_todo.sql`), `POST /v1/chats/{code}/todo` `{add}` / `{id, done}` / `{id, remove}` under a row lock, ≤100 items × 200 chars, sends `chat.updated`; unit test `TestApplyTodo`. Backend deployed 2026-12-02. Not verified: no smoke run, not tried on a phone; no push for new items; while a game is played the pull shows the board, so the menu (and the list) can't be reached.

- 2026-12-01 — Google Play closed testing (Alpha) published: build `2 (1.0.0)`, 177 countries, testers list `closed` (14), store listing (en), content rating, data safety, foreground-service and full-screen-intent declarations (calls), no ads / no advertising ID. Firebase Android app has 8 SHA fingerprints: debug, upload, Play app signing (classic, `31:F1…`) and the key Play actually signs installs with (`EC:A0:06…`, shown as "previous app signing key"; found by pulling the APK from the phone, `apksigner verify --print-certs`). Without it Google sign-in failed silently (`UNREGISTERED_ON_API_CONSOLE` → `[16] Account reauth failed`, which google_sign_in reports as "canceled", so the app shows nothing). Sign-in from the Play install works on Daniel's POCO X7 Pro (Android 16). Personal account: 12+ testers opted in for 14 days in a row, then apply for production (not before ~2026-12-15). Open: the app still says nothing when Google refuses sign-in.

- 2026-12-01 — Google Play feature graphic 1024×500: logo, «SinaiSar», tagline and four sample bubbles (game, YouTube, photo, voice) on the cream background; source `docs/store/feature_graphic.html` (rendered with headless Chrome), image `docs/store/feature_graphic_1024x500.jpg`. Store listing texts (en) given in chat, not in the repo. Not yet uploaded. Phone screenshots (4, 1080×1920, `docs/store/screenshots/`, frame `docs/store/screenshot.html`): real app screens from the iOS simulator against the local backend, made-up people and chats seeded by `../sinai-go/cmd/demoseed` (not committed there; stands in for Firebase on :9098, so stop the callbot first); no emoji in them because the iOS 26 simulator draws emoji as boxes.

- 2026-12-01 — Google Play: app `app.sinaisar.chat` created in Play Console; upload key `~/sinai-upload.jks` (alias `upload`, outside the repo). Release builds are signed with it when `android/key.properties` exists (gitignored; passwords filled in by Daniel), else with the debug key as before (`android/app/build.gradle`). Not built yet; still to do: `flutter build appbundle`, internal testing, add Play's app-signing + upload SHA-1/SHA-256 to Firebase (else Google Sign-In fails for Play installs), 12 testers × 14 days of closed testing before production.
- 2026-12-01 — Chats list notch narrower: the open list takes about two thirds of the screen (`(width − 24) × 0.65`, was nearly all); chess/checkers played in it stay wide. A chat name too long for its row runs: waits 1.2 s, slides to its end at 30 pt/s, waits, back, again; the edge where text is hidden fades (`common/marquee_text.dart`, new `MarqueeText`). The «Your turn · …» line under it runs the same way. Seen in the iOS simulator; not checked on a phone.
- 2026-12-01 — One rubber for every pull-down notch: `common/notch_stretch.dart` (new) — `NotchStretch` (the stretch past the open notch, harder towards half the screen, elastic spring back in 0.7 s; was only in the chat) and `SimpleNotchPull` (down opens then stretches, up takes the stretch back then folds). The chat's notch (`chat_header.dart`) now uses `NotchStretch` (same feel, its board/menu/video steps unchanged); `PullNotchBar` (profile, media) and `ChatsNotch` (chats list; only with live chats) use both, so they now stretch like the chat. Still separate widgets: each screen's content and steps; `CustomAppBar` (other screens) can't be pulled. Seen in the iOS simulator: chats list opens and springs back, chat long pull opens the board; the stretch mid-drag can't be captured there; not checked on a phone.
- 2026-12-01 — Profile QR hint: the first time the profile opens (once its code is known), the notch opens by itself, shows the QR code half a second and folds; `profile_qr_hint_shown` in SharedPreferences keeps it to once per install (`profile_screen.dart`, `_showQrHint`). Seen in the iOS simulator: shown once, not again on reopening.
- 2026-12-01 — Play from the chats list: in the notch's live list a tap on a game's icon plays it right in the notch (the chat's name and photo above the board, kept current through `watchChat`; the notch is as wide as tic-tac-toe's board, full width for chess and checkers); once the user has moved (the game no longer waits on them) it stays a second and goes back to the list, or folds the notch if nothing is left. The notch's grabber bar is drawn only when there is something to pull down (live chats, not searching); its room stays, so the notch keeps level with the tabs. A tap on the photo or name opens the chat as it is; a video's icon still opens the chat on its video. `chats_notch.dart` (`_InlineGame`, `_LiveRow` with two tap areas, `onOpenChat`), `chats_screen.dart`. Seen in the iOS simulator (local backend): tic-tac-toe move, auto-close, name opens the chat; chess and checkers in the notch not tried; not checked on a phone.
- 2026-12-01 — Game buttons: restart and cancel are under the board from the start while a game is on (before: only after pulling the board further), as round icons without labels (`NotchMenuIcon`: refresh in the accent, ✕ in red; names in tooltips); `_showActions` is gone (`chat_header.dart`). Seen in the iOS simulator on tic-tac-toe; not checked on a phone.
- 2026-12-01 — Group chat QR: in the chat info sheet the chat code box has a QR icon (before copy and share) that unfolds a 200 pt QR code of `sinaisar.app/c/<code>` under the code (a camera or the app's scanner joins the chat); direct chats have no code box, so no QR. `features/invite/invite_qr.dart` (new `InviteQr`, also used by the profile), `chat_info_sheet.dart`, 1 text (`qrCode`) in all arb. Seen in the iOS simulator; not scanned with a phone.
- 2026-11-30 — QR scanner: + menu on the chats list → «Scan QR code» (`features/invite/qr_scanner_screen.dart`, new; `mobile_scanner` 7.5, new dependency): the camera on the whole screen with a frame to aim, back tab at the chat's level, a hint at the bottom. A SinaiSar invite link (`/u/<code>` opens the direct chat, `/c/<code>` joins the group) closes the scanner and goes through `InviteLinks` like an opened link (`InviteLinks.isInvite`/`isOwn`/`open`, new); your own code or another QR says so in a toast (once per 4 s per code) and keeps scanning; no camera or no permission shows a message. iOS camera text now mentions QR codes (`Info.plist`). 5 texts in all arb. Seen in the iOS simulator up to the camera permission prompt (no camera there); scanning, the frame and the no-camera message not checked; needs a phone.
- 2026-11-30 — Profile notch with your code: the header is a `PullNotchBar`, folded at first; pulled down it lies over the profile (dimmed; a tap or swipe up there folds it) and shows a big QR code (210 pt, `qr_flutter`, new dependency, pure Dart) of the invite link `sinaisar.app/u/<code>`, under it the code in a small box and a copy icon (✓ for 2 s; a tap on the code copies too). The «Your code» section in the body is gone, and with it the profile's Share button (Daniel's layout: code + copy). `profile_screen.dart` (`_CodeMenu`), `PullNotchBarState.set` (now public), `PullNotchBar`'s back tab at the chat's level and its folded notch ending level with it (`PullNotchBar.height` = `ChatHeader.tabsBottom` − grabber; the media screen too). Seen in the iOS simulator (local backend): open, QR, copy, fold; the QR not scanned with a phone yet.
- 2026-11-30 — Chats list notch: the header is a notch like a chat's (`features/chats/widgets/chats_notch.dart`, new `ChatsNotch`) with edge tabs at the chat's level (`ChatHeader.tabsBottom`, new) and its bottom level with theirs: search on the left (the notch's title turns into the search field, autofocus; the tab becomes ✕ and closes it, back closes it too), profile on the right (`EdgeTab.child`, new: the photo, 30 pt). The old search field and the filter pills (All/Unread/Groups/Direct) are gone; the list runs under the notch. Folded: the title and under it a pill counting live chats (under, so long titles and numbers don't crowd), hopping every 10 s while there are any. Tap or pull down (only with something live): live chats in rows of 50 pt (your turn in chess/checkers/tic-tac-toe first, then chats watching YouTube), three in view, the rest scroll, with a thin thumb on the right; a tap opens the chat right on its board (`boardOpenRequests`, new, in `chat_games.dart`, handled in `chat_header.dart`) or video (`watchOpenRequests`, now also read when the chat opens). Dim behind it, swipe up / tap / back folds it. `ChatSummary.turnGame`/`watching` (from the list's `game` and `watch`); backend `chats.Store.List` now sends `watch` (deployed 2026-11-30). `StateMessage.subtitle` optional; 1 text (`watchingYouTube`) in all arb. The ongoing call is left out: the call bar above the app already shows it. Seen in the iOS simulator against the local backend (callbot sign-in, seeded chats): tabs, count, list, scroll, search; not checked on a phone.
- 2026-11-30 — A plain tap on a message opens its menu (before: only a long press). Long press still opens it and still turns into the reaction strip when the finger moves; double tap still likes. Links, photos, the voice player, reply quotes and buttons inside the bubble keep their own taps. The tap waits for the double-tap window (~300 ms) before the menu appears (`message_bubble.dart`, `_DoubleTapLike._onTap`). Not checked on a phone.
- 2026-11-29 — Fix: after an incoming call the app showed 'No connection', 'No messages yet', 'Only you' and a nameless info sheet: every request got 401. Server log + `refresh_tokens`: at 16:43:17 UTC (the call coming in) a refresh token already spent at 16:37:09 was sent again, so the backend's reuse check ended all of Daniel's sessions (also one from 06:35); the app dropped its session silently (`onSignedOut` was never set). Likely a second Flutter engine with the old token in memory (not proven). `ApiClient._renew` now re-reads the saved session before refreshing and after a refused refresh, and takes a newer one saved by another copy instead of sending a spent token; if the backend still ended the session, `ApiClient.recover` (set in `main.dart`) starts a new one from the Firebase account without asking. 2 new tests in `test/api_client_test.dart` (7 pass). Not checked on a phone; the reuse itself not reproduced.
- 2026-11-29 — Chat media: no Photos/Voice tabs; the header's notch is pullable like a chat's (`common/pull_notch_bar.dart`, new `PullNotchBar`: title, a menu row under it, down shows / up folds / tap toggles, a tick each time, grabber bar) and opens with two icons (photos, voice; `NotchMenuIcon`, now public in `notch_menu.dart`, in the accent) that switch the content; open by default, the content starts below it and follows (`chat_media_screen.dart`). Seen in the iOS simulator (switching, swipe up); not checked on a phone.
- 2026-11-29 — Reaction backdrop: every change of reactions scatters anew (random seed: other places, cell size 30–44 pt and 15–45% empty cells, so the count changes too); the scatter is kept per message while the app runs, so scrolling doesn't reshuffle it (a message's first scatter comes from its id). Emoji less faint (55% instead of 30%); the bubble's text gets a white glow (two `Shadow`s: 0xE6FFFFFF blur 4 and 0x99FFFFFF blur 10) while there are reactions (`reaction_backdrop.dart`). Seen in the iOS simulator against the local backend (emoji as '?' boxes there); not checked on a phone.
- 2026-11-29 — Chat background patterns (chat → Chat colors → Background pattern): none, three ready ones (hearts, nature, games) or the user's own — type emoji (up to 12 different) and tap Generate, each tap a new random layout. Emoji scattered over the background colour on a staggered ~58 pt grid, 15–40 pt, turned up to ±40°, 20% opacity; per-cell randomness so the keyboard never reshuffles them. Saved per chat on the device (`chat_wallpapers`), Reset clears it too; previews show it. `theme/chat_wallpaper.dart` (new), `app_colors_screen.dart`, `chat_screen.dart`, `main.dart`, `emoji_text.dart` (`emojisIn`), 5 texts in all arb. Seen in the iOS simulator (closed and open menu); not checked on Android or a phone.yet.
- 2026-11-29 — Reactions on text and voice messages fill the bubble's background instead of chips under it: the emoji scattered behind the content (a jittered grid of ~36 pt cells, a quarter left empty), 13–26 pt, turned up to ±40°, at 30% opacity, mixed by how many left each; a newly added emoji pours in from the top (1.1 s, upper ones first). Same pattern for the same message and emoji set. Images and calls keep the chips. `reaction_backdrop.dart` (new), `message_bubble.dart`. Seen in the iOS simulator against the local backend (emoji draw as '?' boxes there, the iOS 26 simulator issue); not checked on a phone. Lost with the chips: who reacted and tapping a chip to toggle (double tap and the menu still set reactions).

## Done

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

- Battleship ("Морской бой") as a game in the notch's games row (Daniel,
  2026-12-03): two players place their ships, then shoot by turns; each
  sees their own field and the shots on the other's. Ships stay secret,
  so the backend keeps the layouts and answers hit/miss (unlike chess,
  where the whole state is shared). New `ChatGameType`, board in the
  notch like checkers, icon as a `const IconData`.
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
