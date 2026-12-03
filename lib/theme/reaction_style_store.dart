import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The chats where this user wants reactions as small round chips under
/// the message instead of emoji filling the bubble (chat → Chat colors).
/// Only on this device: the others see reactions their own way.
class ReactionStyleStore extends ValueNotifier<Set<String>> {
  ReactionStyleStore._() : super(const {});

  static final instance = ReactionStyleStore._();

  static const _key = 'reaction_chips_chats';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = {...?prefs.getStringList(_key)};
    } catch (e) {
      debugPrint('Reaction style: could not load: $e');
    }
  }

  /// [chat] shows reactions as chips under the messages.
  bool chips(String chat) => value.contains(chat.toUpperCase());

  Future<void> setChips(String chat, bool chips) async {
    final code = chat.toUpperCase();
    value = chips ? {...value, code} : ({...value}..remove(code));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, value.toList());
  }
}
