import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether panels are see-through glass or plain white ones (profile →
/// Appearance). Glass blurs what is behind it on every frame, too dear for
/// some Android phones: plain there until switched on, glass on iPhones.
/// Only on this device.
class GlassStore extends ValueNotifier<bool> {
  GlassStore._() : super(_initial);

  static final instance = GlassStore._();

  static const _key = 'glass_design';

  static bool get _initial => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = prefs.getBool(_key) ?? _initial;
    } catch (e) {
      debugPrint('Glass design: could not load: $e');
    }
  }

  Future<void> set(bool on) async {
    value = on;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, on);
  }
}
