# flutter_callkit_incoming 3.1.6, patched for S-Kap

A copy of the pub.dev package (MIT, see LICENSE) with one change:
`CallkitSoundPlayerManager.getRingtoneUri` (Android) plays a `content://`
or `file://` ringtone path as it is, so the incoming-call screen rings
with the melody picked in Profile → Call ringtone. Upstream only plays
`res/raw` names or the phone's default ringtone.

To update: copy the new version's `android`, `ios`, `lib`, `pubspec.yaml`
here and apply the same change again.
