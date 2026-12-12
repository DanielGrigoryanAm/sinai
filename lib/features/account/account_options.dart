import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:sinai/auth/account_link.dart';
import 'package:sinai/auth/repository/auth_repository.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/feature_flags.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// Onboarding: signs in with a Google account. The first time it makes a
/// S-Kap account; after that it brings the same one back, chats included.
Future<void> signInWithGoogle(BuildContext context) async {
  final auth = AuthRepository();
  try {
    final credential = await auth.googleCredential();
    if (!context.mounted) return;
    await signInWith(context, credential);
  } on SignInCancelled {
    // Closed the Google window: nothing to say.
  } on PhoneAuthFailure catch (e) {
    showToast(e.message, kind: ToastKind.error);
  }
}

/// Onboarding on iPhones: the same with the phone's Apple account.
Future<void> signInWithApple(BuildContext context) async {
  try {
    await signInWithAppleAccount(context);
  } on SignInCancelled {
    // Closed Apple's window: nothing to say.
  } on PhoneAuthFailure catch (e) {
    showToast(e.message, kind: ToastKind.error);
  }
}

/// How the user signs in, on their own profile: the Apple and Google
/// accounts, with a button to add Google to an account made with Apple,
/// or it can't be opened on Android (and, once phone sign-in is on, a
/// button to add a number).
class AccountSection extends StatefulWidget {
  const AccountSection({super.key});

  /// Whether there is anything to show.
  static bool get enabled =>
      FeatureFlags.googleSignIn || FeatureFlags.phoneSignIn;

  @override
  State<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<AccountSection> {
  final _auth = AuthRepository();
  bool _addingGoogle = false;

  Future<void> _addGoogle() async {
    setState(() => _addingGoogle = true);
    try {
      final credential = await _auth.googleCredential();
      if (!mounted) return;
      await linkOrSwitch(
        context,
        credential,
        restore: false,
        inUseMessage: l10n.googleInUseMessage,
      );
    } on SignInCancelled {
      // Closed the Google window: nothing to say.
    } on PhoneAuthFailure catch (e) {
      showToast(e.message, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _addingGoogle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final google = _auth.googleEmail;
    final hasApple = _auth.hasApple;
    // An account made with Apple has no Google until it is added.
    final canAddGoogle = google == null && hasApple;
    final phone = _auth.phoneNumber;

    return SettingsSection(
      label: l10n.account,
      rows: [
        if (hasApple)
          SettingsRow(
            leading: Icon(AppIcons.apple, size: 24, color: colors.textPrimary),
            trailing: Icon(AppIcons.check, size: 18, color: colors.secondary),
            child: const Text('Apple'),
          ),
        if (FeatureFlags.googleSignIn)
          SettingsRow(
            leading: const GoogleMark(),
            trailing: _addingGoogle
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.secondary,
                    ),
                  )
                : canAddGoogle
                    ? null
                    : Icon(AppIcons.check, size: 18, color: colors.secondary),
            onTap: canAddGoogle && !_addingGoogle ? _addGoogle : null,
            child: Text(
              canAddGoogle ? l10n.addGoogleAccount : google ?? 'Google',
            ),
          ),
        if (FeatureFlags.phoneSignIn)
          SettingsRow(
            leading: const Icon(AppIcons.phone),
            trailing: phone == null
                ? null
                : Icon(AppIcons.check, size: 18, color: colors.secondary),
            onTap: phone != null
                ? null
                : () async {
                    await context.router.push(PhoneRoute());
                    if (mounted) setState(() {});
                  },
            child: Text(phone ?? l10n.addPhoneNumber),
          ),
      ],
    );
  }
}

/// Google's "G", in its blue.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});

  @override
  Widget build(BuildContext context) => const Text(
        'G',
        style: TextStyle(
          fontSize: 20,
          height: 1,
          fontWeight: FontWeight.w800,
          color: Color(0xFF4285F4),
        ),
      );
}
