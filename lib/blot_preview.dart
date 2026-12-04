import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/blot_screen.dart';
import 'package:sinai/l10n/l10n.dart';

/// The blot table alone, against bots, without Firebase or the backend:
/// to try the screen in a browser.
///
///   flutter build web -t lib/blot_preview.dart --no-web-resources-cdn
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The language: ?lang=hy / ru / en … in the page's address, else Armenian.
  final lang = Uri.base.queryParameters['lang'];
  await LocaleStore.instance
      .set(appLanguages.any((l) => l.code == lang) ? lang : 'hy');
  await BlotSettings.instance.load();
  runApp(const _Preview());
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: l10n.blotTitle,
        locale: LocaleStore.instance.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Inter has no Armenian letters: they come from Noto Sans Armenian,
        // bundled with the web build.
        theme: ThemeData(
          fontFamily: 'Inter',
          fontFamilyFallback: const ['NotoSansArmenian'],
        ),
        // A phone-wide column on a wide screen.
        builder: (context, child) => ColoredBox(
          color: const Color(0xFF0A0F14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: child,
            ),
          ),
        ),
        home: const BlotScreen(),
      );
}
