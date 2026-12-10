import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One-time hints about things the app hides behind gestures. Each is
/// shown until the user dismisses it or does the thing it explains.
enum Tip {
  /// Pull the chat's notch down: calls, games, YouTube.
  notch,

  /// Swipe a message to reply to it.
  reply,

  /// Double tap a message to like it.
  like,

  /// Hold a message for its menu.
  menu;

  /// The message tips, shown one per chat opening, in this order.
  static const gestures = [reply, like, menu];
}

/// Which tips were already shown and done, kept on the phone.
class Tips {
  Tips._();

  static const _prefix = 'tip_done_';

  /// The tips done so far; null until read from the phone.
  static final done = ValueNotifier<Set<Tip>?>(null);

  static Future<void>? _loading;

  /// Reads the done tips once; later calls wait for the same read.
  static Future<void> load() => _loading ??= () async {
        final prefs = await SharedPreferences.getInstance();
        done.value = {
          for (final tip in Tip.values)
            if (prefs.getBool('$_prefix${tip.name}') ?? false) tip,
        };
      }();

  /// Whether [tip] should still be shown (false until loaded).
  static bool due(Tip tip) {
    final seen = done.value;
    return seen != null && !seen.contains(tip);
  }

  /// [tip] was shown and understood, or the user did what it explains.
  static void finish(Tip tip) {
    final seen = done.value;
    if (seen == null || seen.contains(tip)) return;
    done.value = {...seen, tip};
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setBool('$_prefix${tip.name}', true));
  }
}
