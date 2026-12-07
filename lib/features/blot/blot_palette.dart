import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// The colours of the blot table. Cards stay white in every palette.
@immutable
class BlotPalette {
  const BlotPalette({
    required this.id,
    required this.felt,
    required this.inner,
    required this.accent,
    required this.onAccent,
  });

  final String id;

  /// The screen's ground, around the table.
  final Color felt;

  /// The table itself.
  final Color inner;

  /// Our team, playable cards, the timer.
  final Color accent;

  /// Text on [accent].
  final Color onAccent;

  String get name => switch (id) {
        'felt' => blotL10n.blotPaletteFelt,
        'night' => blotL10n.blotPaletteNight,
        _ => blotL10n.blotPaletteTiffany,
      };

  /// Continues the app icon's Tiffany blue.
  static const tiffany = BlotPalette(
    id: 'tiffany',
    felt: Color(0xFF0B4F4C),
    inner: Color(0xFF0F6B67),
    accent: Color(0xFF7EEAE4),
    onAccent: Color(0xFF063331),
  );

  /// The classic green card table with gold.
  static const classic = BlotPalette(
    id: 'felt',
    felt: Color(0xFF163F2B),
    inner: Color(0xFF1E5A3C),
    accent: Color(0xFFE8C873),
    onAccent: Color(0xFF3A2A05),
  );

  /// Dark blue, easy on the eyes in the evening.
  static const night = BlotPalette(
    id: 'night',
    felt: Color(0xFF141B29),
    inner: Color(0xFF1E2940),
    accent: Color(0xFF3FD3CD),
    onAccent: Color(0xFF062A29),
  );

  static const all = [tiffany, classic, night];
}

/// The look of the card faces. [english] and [french] are pictures in
/// `assets/blot/<name>/`, [simple] is drawn.
enum BlotDeck {
  english,
  french,
  simple;

  String get title => switch (this) {
        english => blotL10n.blotDeckEnglish,
        french => blotL10n.blotDeckFrench,
        simple => blotL10n.blotDeckSimple,
      };

  /// The picture of [card], null for the drawn deck.
  String? asset(BlotCard card) => this == simple
      ? null
      : 'assets/blot/$name/${card.rank.label.toLowerCase()}'
          '${card.suit.name[0]}.webp';
}

/// Adds the licences of the card pictures to the app's licence page.
void registerBlotLicenses() {
  for (final deck in ['english', 'french']) {
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString('assets/blot/LICENSE-$deck.txt');
      yield LicenseEntryWithLineBreaks(['S-Kap: blot cards ($deck)'], text);
    });
  }
}

/// The player's own look of the table, kept on the device.
class BlotSettings extends ChangeNotifier {
  BlotSettings._();

  static final instance = BlotSettings._();

  static const _paletteKey = 'blot_palette';
  static const _deckKey = 'blot_deck';

  BlotPalette palette = BlotPalette.tiffany;
  BlotDeck deck = BlotDeck.english;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_paletteKey);
    palette = BlotPalette.all.firstWhere(
      (p) => p.id == id,
      orElse: () => BlotPalette.tiffany,
    );
    final deckName = prefs.getString(_deckKey);
    deck = BlotDeck.values.firstWhere(
      (d) => d.name == deckName,
      orElse: () => BlotDeck.english,
    );
    notifyListeners();
  }

  Future<void> setPalette(BlotPalette value) async {
    palette = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, value.id);
  }

  Future<void> setDeck(BlotDeck value) async {
    deck = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deckKey, value.name);
  }
}
