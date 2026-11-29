import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/features/account/account_options.dart';
import 'package:sinai/gen/assets.gen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// First start: the only way in is signing in. Google makes a SinaiSar
/// account the first time and brings the same one back after that.
@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _busy = false;

  Future<void> _google() async {
    setState(() => _busy = true);
    // On success this replaces the screen with the chats list.
    await signInWithGoogle(context);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.welcome,
      ),
      backgroundColor: colors.backgroundPrimary,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: Assets.images.bgMountain.provider(),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              l10n.onboardingText,
              textAlign: TextAlign.center,
              style: text.bodyLarge.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: 20),
            CustomButton.primary(
              text: l10n.continueWithGoogle,
              isLoading: _busy,
              onTap: _busy ? null : _google,
            ),
            const SizedBox(height: 16),
            const _TermsLine(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

/// "By continuing, you agree to the Terms of use and the Privacy policy",
/// each name opening its page on sinaisar.app.
class _TermsLine extends StatelessWidget {
  const _TermsLine();

  static const _terms = '\u0001', _privacy = '\u0002';

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final style = context.textTheme.bodyLarge.copyWith(
      fontSize: 13,
      color: colors.textSecondary,
    );
    final link = style.copyWith(
      color: colors.secondary,
      decoration: TextDecoration.underline,
      decorationColor: colors.secondary,
    );
    Widget open(String label, String path) => GestureDetector(
          onTap: () => launchUrl(
            Uri.parse('https://sinaisar.app/$path'),
            mode: LaunchMode.externalApplication,
          ),
          child: Text(label, style: link),
        );

    final sentence = l10n.agreeToTerms(_terms, _privacy);
    final spans = <InlineSpan>[];
    var rest = sentence;
    while (rest.isNotEmpty) {
      final i = rest.indexOf(RegExp('[$_terms$_privacy]'));
      if (i < 0) {
        spans.add(TextSpan(text: rest));
        break;
      }
      if (i > 0) spans.add(TextSpan(text: rest.substring(0, i)));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: rest[i] == _terms
            ? open(l10n.termsLink, 'terms')
            : open(l10n.privacyLink, 'privacy'),
      ));
      rest = rest.substring(i + 1);
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: TextAlign.center,
    );
  }
}
