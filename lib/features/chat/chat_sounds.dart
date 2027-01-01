import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart' show videoHold;

/// Short sounds in the open app: a message sent, a message come in, and
/// someone starting to type. Each can be turned off in the profile (sent
/// and received are on by default, typing off).
///
/// Played natively as notification/system sounds (`sinai/sounds` in
/// `MainActivity.kt` and `AppDelegate.swift`), so the phone's silent mode
/// keeps them quiet and they don't touch the app's audio session. Never
/// during a call or while a voice message is recorded.
class ChatSounds {
  ChatSounds._();

  static final instance = ChatSounds._();

  static const _native = MethodChannel('sinai/sounds');

  static const sendAsset = 'assets/sounds/send.wav';
  static const receiveAsset = 'assets/sounds/receive.wav';
  static const typingAsset = 'assets/sounds/typing.wav';
  static const dropAsset = 'assets/sounds/drop.wav';
  static const landAsset = 'assets/sounds/drop_land.wav';

  // All off until turned on in Profile → Appearance: the app stays as
  // quiet as it was before these sounds came.
  final sent = ValueNotifier<bool>(false);
  final received = ValueNotifier<bool>(false);
  final typing = ValueNotifier<bool>(false);

  static const _sentKey = 'sound_sent';
  static const _receivedKey = 'sound_received';
  static const _typingKey = 'sound_typing';

  DateTime _lastReceived = DateTime(0);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    sent.value = prefs.getBool(_sentKey) ?? false;
    received.value = prefs.getBool(_receivedKey) ?? false;
    typing.value = prefs.getBool(_typingKey) ?? false;
  }

  Future<void> setSent(bool on) => _set(sent, _sentKey, on, sendAsset);
  Future<void> setReceived(bool on) =>
      _set(received, _receivedKey, on, receiveAsset);
  Future<void> setTyping(bool on) => _set(typing, _typingKey, on, typingAsset);

  Future<void> _set(
      ValueNotifier<bool> flag, String key, bool on, String asset) async {
    flag.value = on;
    // Turned on: heard once, so one knows what it is.
    if (on) await _play(asset);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, on);
  }

  /// The user sent a message (text, photo, voice, file).
  void messageSent() {
    if (sent.value) _play(sendAsset);
  }

  /// Someone else's message came into a chat the user follows. A burst of
  /// them (a forwarded batch, a reconnect) sounds once.
  void messageReceived() {
    if (!received.value) return;
    final now = DateTime.now();
    if (now.difference(_lastReceived) < const Duration(seconds: 2)) return;
    _lastReceived = now;
    _play(receiveAsset);
  }

  /// Someone started typing in the open chat.
  void startedTyping() {
    if (typing.value) _play(typingAsset);
  }

  /// The chats list's + button tore off the screen edge. Has no switch of
  /// its own: it answers the user's own touch.
  void drop() => _play(dropAsset);

  /// The same button melted into the edge again: one small
  /// bubble.
  void dropLanded() => _play(landAsset);

  static bool get _busy =>
      CallService.instance.busy ||
      videoHold.value ||
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;

  Future<void> _play(String asset) async {
    if (_busy) return;
    try {
      await _native.invokeMethod<void>('play', {'asset': asset});
    } catch (e) {
      debugPrint('Chat sound failed: $e');
    }
  }
}
