import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/l10n/gen/app_localizations.dart';

export 'package:sinai/l10n/gen/app_localizations.dart';

/// The app's texts in the current language. Usable anywhere, also outside
/// widgets (blocs, toasts, the call service): a language change rebuilds
/// every widget, see [LocaleStore.set].
AppLocalizations get l10n => LocaleStore.instance.strings;

/// A language the user can pick, with its name written in itself.
typedef AppLanguage = ({String code, String name});

const appLanguages = <AppLanguage>[
  (code: 'en', name: 'English'),
  (code: 'ru', name: 'Русский'),
  (code: 'uk', name: 'Українська'),
  (code: 'de', name: 'Deutsch'),
  (code: 'it', name: 'Italiano'),
  (code: 'es', name: 'Español'),
  (code: 'hy', name: 'Հայերեն'),
];

/// The language picked in the profile, or null to follow the phone.
/// Saved on the device.
class LocaleStore extends ValueNotifier<String?> with WidgetsBindingObserver {
  LocaleStore._() : super(null);

  static final instance = LocaleStore._();

  static const _key = 'app_language';

  late AppLocalizations strings = lookupAppLocalizations(locale);

  /// The language in use: the picked one, else the phone's when the app
  /// has it, else English. Background isolates (calls ringing while the
  /// app is closed) never [load], so they follow the phone.
  Locale get locale => Locale(value ?? _systemLanguage());

  static String _systemLanguage() {
    final supported = {for (final l in appLanguages) l.code};
    for (final l in PlatformDispatcher.instance.locales) {
      if (supported.contains(l.languageCode)) return l.languageCode;
    }
    return 'en';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (appLanguages.any((l) => l.code == saved)) value = saved;
    _apply();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Changes the language right away, without a restart. [code] null
  /// follows the phone.
  Future<void> set(String? code) async {
    value = code;
    _apply();
    _rebuildAll();
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, code);
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (value != null) return;
    _apply();
    _rebuildAll();
  }

  void _apply() {
    strings = lookupAppLocalizations(locale);
    Intl.defaultLocale = locale.languageCode;
  }

  /// Texts read through [l10n] don't depend on the Localizations widget,
  /// so every widget is rebuilt once; their state stays.
  static void _rebuildAll() {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }
}
