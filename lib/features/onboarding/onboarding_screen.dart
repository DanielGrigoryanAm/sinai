import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/features/account/account_options.dart';
import 'package:sinai/features/onboarding/liquid_drop.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// First start: the only way in is signing in. Google makes a S-Kap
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
    final lightBg = colors.backgroundPrimary.computeLuminance() > 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightBg ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        // The app icon as a drop: pulled up, it pops and the sign-in shows.
        body: LiquidDropIntro(
          headline: Text(
            l10n.onboardingHeadline,
            textAlign: TextAlign.center,
            style: text.titleLarge.copyWith(
              fontSize: 28,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          hint: l10n.onboardingPullHint,
          content: Padding(
            // Above the system bar (Android buttons cover the terms otherwise).
            padding: EdgeInsets.fromLTRB(
              30,
              0,
              30,
              MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              children: [
                Text(
                  l10n.welcome,
                  textAlign: TextAlign.center,
                  style: text.titleLarge.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.onboardingText,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge.copyWith(color: colors.textSecondary),
                ),
                const Spacer(),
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
