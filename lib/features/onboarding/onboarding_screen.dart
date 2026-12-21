import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/common/feature_flags.dart';
import 'package:sinai/features/account/account_options.dart';
import 'package:sinai/features/onboarding/liquid_drop.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// First start: the only way in is signing in. Google (or Apple, on
/// iPhones) makes an SKap account the first time and brings the same one
/// back after that.
@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _google = false;
  bool _apple = false;
  bool get _busy => _google || _apple;

  static bool get _offersApple =>
      FeatureFlags.appleSignIn && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _signInGoogle() async {
    setState(() => _google = true);
    // On success this replaces the screen with the chats list.
    await signInWithGoogle(context);
    if (mounted) setState(() => _google = false);
  }

  Future<void> _signInApple() async {
    setState(() => _apple = true);
    await signInWithApple(context);
    if (mounted) setState(() => _apple = false);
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
                if (_offersApple) ...[
                  // Black with Apple's logo, as its guidelines ask.
                  DialogButton(
                    label: l10n.continueWithApple,
                    icon: AppIcons.apple,
                    kind: DialogButtonKind.primary,
                    color: Colors.black,
                    large: true,
                    loading: _apple,
                    onPressed: _busy ? null : _signInApple,
                  ),
                  const SizedBox(height: 12),
                ],
                CustomButton.primary(
                  text: l10n.continueWithGoogle,
                  isLoading: _google,
                  onTap: _busy ? null : _signInGoogle,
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
