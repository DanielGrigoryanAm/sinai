import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The app's language: the phone's or one picked here. Opened from the
/// profile; the app switches right away, nothing restarts.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final barBottom = CustomAppBar.extentOf(context);
    return ValueListenableBuilder<String?>(
      valueListenable: LocaleStore.instance,
      builder: (context, picked, _) {
        Widget row(String? code, String name) => SettingsRow(
              onTap: () => LocaleStore.instance.set(code),
              trailing: picked == code
                  ? Icon(AppIcons.check, size: 18, color: colors.secondary)
                  : null,
              child: Text(name),
            );
        return Scaffold(
          backgroundColor: colors.backgroundPrimary,
          extendBodyBehindAppBar: true,
          appBar: CustomAppBar(title: l10n.language, showBackButton: true),
          body: ListView(
            padding: EdgeInsets.fromLTRB(16, barBottom + 20, 16,
                32 + MediaQuery.paddingOf(context).bottom),
            children: [
              SettingsSection(
                rows: [
                  row(null, l10n.languageSystem),
                  for (final lang in appLanguages) row(lang.code, lang.name),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
