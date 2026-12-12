import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// A ready set of the app's three colors: accent, background, cards.
@immutable
class ColorPreset {
  const ColorPreset(this.id, this.accent, this.background, this.cards);

  final String id;
  final Color accent;
  final Color background;
  final Color cards;

  ColorTheme get theme => lightColorTheme.copyWith(
        secondary: accent,
        backgroundPrimary: background,
        backgroundSecondary: cards,
      );

  /// The first one is the default and matches the app icon.
  static const all = [
    ColorPreset(
        'tiffany', Color(0xFF0ABAB5), Color(0xFFE2EDEC), Color(0xFFFFFFFF)),
    ColorPreset(
        'sand', Color(0xFFE1B866), Color(0xFFF2ECDF), Color(0xFFFFFFFF)),
    ColorPreset(
        'ocean', Color(0xFF4A90D9), Color(0xFFE3E9F0), Color(0xFFFFFFFF)),
    ColorPreset(
        'rose', Color(0xFFE86A8E), Color(0xFFF1E4E8), Color(0xFFFFFFFF)),
    ColorPreset(
        'lavender', Color(0xFF8E7CC3), Color(0xFFE8E5EF), Color(0xFFFFFFFF)),
    ColorPreset(
        'sage', Color(0xFF5FA777), Color(0xFFE3EBE5), Color(0xFFFFFFFF)),
    ColorPreset(
        'coral', Color(0xFFF08A5D), Color(0xFFF4E7DF), Color(0xFFFFFFFF)),
    ColorPreset(
        'graphite', Color(0xFF5B6270), Color(0xFFE7E8EA), Color(0xFFFFFFFF)),
  ];

  static ColorPreset get initial => all.first;
}

/// The app's colors, which the user can change. Saved on the device:
/// either a [ColorPreset] id, or "custom" with each slot's color.
class ThemeStore extends ValueNotifier<ColorTheme> {
  ThemeStore._() : super(ColorPreset.initial.theme);

  static final instance = ThemeStore._();

  static const _prefix = 'theme_color_';
  static const _presetKey = 'theme_preset';
  static const _custom = 'custom';

  /// The picked set, or null when the user picks the colors themself.
  final preset = ValueNotifier<ColorPreset?>(ColorPreset.initial);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_presetKey);
    final saved = {
      for (final slot in ColorSlot.app)
        if (prefs.getInt('$_prefix${slot.name}') case final v?) slot: Color(v)
    };
    // Builds before sets saved only slot colors: those are custom.
    if (id == _custom || (id == null && saved.isNotEmpty)) {
      var theme = ColorPreset.initial.theme;
      saved.forEach((slot, c) => theme = slot.apply(theme, c));
      preset.value = null;
      value = theme;
      return;
    }
    final p = ColorPreset.all
        .firstWhere((p) => p.id == id, orElse: () => ColorPreset.initial);
    preset.value = p;
    value = p.theme;
  }

  Future<void> setPreset(ColorPreset p) async {
    preset.value = p;
    value = p.theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetKey, p.id);
  }

  /// Switches to own colors, starting from the current ones.
  Future<void> startCustom() async {
    preset.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetKey, _custom);
    for (final slot in ColorSlot.app) {
      await prefs.setInt('$_prefix${slot.name}', slot.of(value).toARGB32());
    }
  }

  Future<void> set(ColorSlot slot, Color color) async {
    if (preset.value != null) await startCustom();
    value = slot.apply(value, color);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_prefix${slot.name}', color.toARGB32());
  }

  /// Back to the app's own colors. Chats keep the colors set in them.
  Future<void> reset() => setPreset(ColorPreset.initial);
}

/// The colors the user can pick: the app's own (profile → App colors)
/// and a chat's (chat → Chat colors), see [isChat].
enum ColorSlot {
  accent,
  background,
  surface,
  chatBackground,
  myBubble,
  theirBubble;

  String get label => switch (this) {
        accent => l10n.slotAccent,
        background => l10n.slotBackground,
        surface => l10n.slotCards,
        myBubble => l10n.slotMyMessages,
        theirBubble => l10n.slotTheirMessages,
        chatBackground => l10n.slotChatBackground,
      };

  String get hint => switch (this) {
        accent => l10n.slotAccentHint,
        background => l10n.slotBackgroundHint,
        surface => l10n.slotCardsHint,
        myBubble => l10n.slotMyMessagesHint,
        theirBubble => l10n.slotTheirMessagesHint,
        chatBackground => l10n.slotChatBackgroundHint,
      };

  /// Set per chat, in that chat only (see ChatColorsStore); the others
  /// are the app's, everywhere.
  bool get isChat =>
      this == myBubble || this == theirBubble || this == chatBackground;

  static List<ColorSlot> get app => [
        for (final s in values)
          if (!s.isChat) s
      ];
  static List<ColorSlot> get chat => [
        for (final s in values)
          if (s.isChat) s
      ];

  Color of(ColorTheme t) => switch (this) {
        accent => t.secondary,
        background => t.backgroundPrimary,
        surface => t.backgroundSecondary,
        myBubble => t.myBubble,
        theirBubble => t.theirBubble,
        chatBackground => t.chatBackground,
      };

  ColorTheme apply(ColorTheme t, Color c) => switch (this) {
        accent => t.copyWith(secondary: c),
        background => t.copyWith(backgroundPrimary: c),
        surface => t.copyWith(backgroundSecondary: c),
        myBubble => t.copyWith(myBubble: c),
        theirBubble => t.copyWith(theirBubbleOverride: c),
        chatBackground => t.copyWith(chatBackgroundOverride: c),
      };
}
