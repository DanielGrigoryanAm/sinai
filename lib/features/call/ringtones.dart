import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/notifications/message_notifications.dart';

/// What a sound is picked for.
enum SoundKind { call, message }

/// A sound picked in the profile: the phone's own (the default) or one
/// the user picked — from the phone's sounds (Android's own picker, a
/// `content://` URI) or a file of their own (a `file://` or, for Android
/// notifications, a `content://` URI the system can read).
///
/// - [Ringtones.instance], incoming calls: Android only. iPhones ring
///   with the ringtone set in Settings → Sounds (CallKit plays nothing
///   else but files of the app). Read by the app's own ringing
///   (`CallService` → `MainActivity.kt`) and by the system call screen
///   (`SystemCall.showIncoming`, also in the background isolate; the
///   patched `flutter_callkit_incoming` plays the URI).
/// - [Ringtones.messages], message notifications: on Android the phone's
///   sounds or a file (a notification channel of its own,
///   [MessageNotifications.useSound]); on iPhone only a file, kept in
///   Library/Sounds under the name the backend puts in every push.
///
/// Kept in shared preferences: the URI or [system], and its name.
class Ringtones extends ValueNotifier<String> {
  Ringtones._(this.kind) : super(system);

  /// The incoming-call melody.
  static final instance = Ringtones._(SoundKind.call);

  /// The sound of message notifications.
  static final messages = Ringtones._(SoundKind.message);

  final SoundKind kind;

  /// The phone's own sound.
  static const system = 'system';

  static const _native = MethodChannel('sinai/ringtone');

  static bool get _android => defaultTargetPlatform == TargetPlatform.android;
  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  String get _key => kind == SoundKind.call ? 'call_ringtone' : 'message_sound';
  String get _titleKey => '${_key}_title';
  String get _kindArg => kind == SoundKind.call ? 'call' : 'message';

  /// Whether this phone lets the app pick the sound at all.
  bool get canPick => _android || (kind == SoundKind.message && _ios);

  /// Whether the phone's own sound list can be offered (Android only).
  bool get canPickFromPhone => _android;

  /// The picked sound's name, empty for [system].
  String title = '';

  /// From the user's own file rather than the phone's sounds (Android
  /// keeps a message sound of one's own among the phone's notification
  /// sounds, so the URI alone doesn't tell).
  bool get ownFile => value != system && _own;

  bool _own = false;

  String get name => value == system
      ? (kind == SoundKind.call ? l10n.ringtoneSystem : l10n.messageSoundSystem)
      : title.isEmpty
          ? l10n.ringtoneFromFile
          : title;

  static String _valid(String? id) =>
      id != null && (id.startsWith('content://') || id.startsWith('file://'))
          ? id
          : system;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    title = prefs.getString(_titleKey) ?? '';
    _own = prefs.getBool('${_key}_own') ?? false;
    value = canPick ? _valid(prefs.getString(_key)) : system;
  }

  Future<void> _save(String id, String name, {required bool own}) async {
    title = id == system ? '' : name;
    _own = id != system && own;
    value = _valid(id);
    // Same value, new title: still tell the screens.
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value);
    await prefs.setString(_titleKey, title);
    await prefs.setBool('${_key}_own', _own);
    if (kind == SoundKind.message) {
      await MessageNotifications.useSound(value, title);
    }
  }

  Future<void> useSystem() async {
    if (kind == SoundKind.message && _ios) {
      await _native.invokeMethod<void>('clearMessageSound').catchError((_) {});
    }
    await _save(system, '', own: false);
  }

  /// The phone's own sound list (Android's picker). False when closed
  /// without a pick.
  Future<bool> pickFromPhone() => _pick(
      'pickSystem',
      {
        'current': value == system ? null : value,
        'title': kind == SoundKind.call ? l10n.ringtone : l10n.messageSound,
        'kind': _kindArg,
      },
      own: false);

  /// A sound file of the user's own, copied where it can be played. False
  /// when closed without a pick or the file could not be read.
  Future<bool> pickFile() async {
    if (!_ios) return _pick('pickFile', {'kind': _kindArg}, own: true);
    // iPhone: the Files app's picker, then the app makes a notification
    // sound of it (CAF, at most 29 s) in Library/Sounds.
    try {
      final file = await FilePicker.pickFile(type: FileType.audio);
      final path = file?.path;
      if (file == null || path == null) return false;
      final uri = await _native
          .invokeMethod<String>('importMessageSound', {'path': path});
      if (uri == null) return false;
      final name = file.name;
      final dot = name.lastIndexOf('.');
      await _save(uri, dot > 0 ? name.substring(0, dot) : name, own: true);
      return true;
    } catch (e) {
      debugPrint('Picking a message sound failed: $e');
      return false;
    }
  }

  Future<bool> _pick(String method, Map<String, Object?> args,
      {required bool own}) async {
    try {
      final r = await _native.invokeMapMethod<String, Object?>(method, args);
      final uri = r?['uri'] as String?;
      if (uri == null) return false;
      await _save(uri, '${r?['title'] ?? ''}', own: own);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The choice as saved, read anew: the background isolate has its own
  /// copy of the preferences, maybe older than the user's last pick.
  Future<String> saved() async {
    if (!canPick) return system;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return _valid(prefs.getString(_key));
    } catch (_) {
      return system;
    }
  }

  /// What `flutter_callkit_incoming` wants on Android: the URI, or its
  /// word for the phone's ringtone.
  static String androidPath(String id) =>
      id == system ? 'system_ringtone_default' : id;

  /// Plays [id] once to hear it; null stops it. The phone's own sound is
  /// played on Android only (iOS doesn't let apps play it).
  Future<void> preview(String? id) async {
    if (!canPick) return;
    if (id == system && !_android) return;
    await _native
        .invokeMethod<void>(
          id == null ? 'stopPreview' : 'preview',
          id == null ? null : {'ringtone': id, 'kind': _kindArg},
        )
        .catchError((Object _) {});
  }
}
