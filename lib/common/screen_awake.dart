import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen from going dark while any reason holds it: a video
/// call, a voice message being recorded. Each says why, so ending one
/// doesn't let the screen sleep under the other.
class ScreenAwake {
  ScreenAwake._();

  static final _reasons = <String>{};

  static void hold(String reason) {
    if (!_reasons.add(reason) || _reasons.length > 1) return;
    _set(true);
  }

  static void release(String reason) {
    if (!_reasons.remove(reason) || _reasons.isNotEmpty) return;
    _set(false);
  }

  static Future<void> _set(bool on) async {
    try {
      await (on ? WakelockPlus.enable() : WakelockPlus.disable());
    } catch (e) {
      debugPrint('Keeping the screen on failed: $e');
    }
  }
}
