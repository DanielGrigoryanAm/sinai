import 'package:flutter/widgets.dart';
import 'package:sinai/l10n/l10n.dart';

/// Blot speaks Armenian whatever the app's language, for now (Daniel,
/// 2026-12-04): the table, its sheet and the room in the chat. Use it in
/// `features/blot/` instead of [l10n].
final AppLocalizations blotL10n = lookupAppLocalizations(const Locale('hy'));

/// The game's name stays in English, in every language.
final String blotName = lookupAppLocalizations(const Locale('en')).blotTitle;
