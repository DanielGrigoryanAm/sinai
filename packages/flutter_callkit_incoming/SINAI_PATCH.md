# flutter_callkit_incoming 3.1.6, patched for S-Kap

A copy of the pub.dev package (MIT, see LICENSE) with two changes:

1. `CallkitSoundPlayerManager.getRingtoneUri` (Android) plays a `content://`
   or `file://` ringtone path as it is, so the incoming-call screen rings
   with the melody picked in Profile → Call ringtone. Upstream only plays
   `res/raw` names or the phone's default ringtone.
2. `AppUtils.getAppIntent` (Android) adds `FLAG_ACTIVITY_NEW_TASK`, so
   answering on the call screen brings up the app's existing task.
   Upstream opens a second MainActivity (and Flutter engine) inside
   `TransparentActivity`'s task when the app was already running; both
   engines then answered the call (2026-12-21).

To update: copy the new version's `android`, `ios`, `lib`, `pubspec.yaml`
here and apply the same changes again.
