import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sinai/l10n/l10n.dart';

/// Result of asking Firebase to verify a phone number.
sealed class PhoneCodeResult {
  const PhoneCodeResult();
}

/// An SMS code was sent; the user types it in.
class SmsCodeSent extends PhoneCodeResult {
  const SmsCodeSent(this.verificationId, this.resendToken);

  final String verificationId;
  final int? resendToken;
}

/// Android read the SMS by itself; no code to type.
class PhoneAutoVerified extends PhoneCodeResult {
  const PhoneAutoVerified(this.credential);

  final PhoneAuthCredential credential;
}

/// A readable reason phone verification failed.
class PhoneAuthFailure implements Exception {
  const PhoneAuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The number or Google account already belongs to another
/// account. [credential] signs in to that account.
class PhoneNumberInUse implements Exception {
  const PhoneNumberInUse(this.credential);

  final AuthCredential credential;
}

/// The same thing for any way of signing in.
typedef CredentialInUse = PhoneNumberInUse;

/// The user closed the Google or Apple window without signing in.
class SignInCancelled implements Exception {
  const SignInCancelled();
}

/// Ways to sign in: Google and, on iPhones, Apple (on onboarding), and a
/// phone number that can be added to the account (off for now).
///
/// The number lives only in Firebase Authentication. It is never written to
/// Firestore, so other users have no way to see it.
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// The current user's number, or null when none is linked.
  String? get phoneNumber {
    final number = _auth.currentUser?.phoneNumber;
    return number == null || number.isEmpty ? null : number;
  }

  /// The Google account's email linked to this account, if any.
  String? get googleEmail => _provider(GoogleAuthProvider.PROVIDER_ID)?.email;

  /// Whether an Apple account signs in to this account.
  bool get hasApple => _provider(AppleAuthProvider.PROVIDER_ID) != null;

  UserInfo? _provider(String id) {
    for (final info in _auth.currentUser?.providerData ?? const <UserInfo>[]) {
      if (info.providerId == id) return info;
    }
    return null;
  }

  static bool _googleReady = false;
  static const _setup = MethodChannel('sinai/setup');

  /// Asks the user to pick a Google account and returns its credential.
  Future<AuthCredential> googleCredential() async {
    final google = GoogleSignIn.instance;
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        await _setup.invokeMethod<bool>('googleSignInReady') != true) {
      throw PhoneAuthFailure(l10n.googleNotSetUp);
    }
    try {
      if (!_googleReady) {
        await google.initialize();
        _googleReady = true;
      }
      // Always ask which account, rather than reusing the last one.
      await google.signOut();
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw PhoneAuthFailure(l10n.googleDidNotConfirm);
      }
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const SignInCancelled();
      }
      throw PhoneAuthFailure(e.description ?? l10n.googleNotSetUp);
    }
  }

  /// Signs in with the iPhone's Apple account, in Apple's own window. The
  /// name comes only the first time, and only if the user shares it.
  Future<void> signInWithApple() async {
    try {
      await _auth.signInWithProvider(
        AppleAuthProvider()
          ..addScope('email')
          ..addScope('name'),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'canceled') throw const SignInCancelled();
      throw PhoneAuthFailure(_describe(e));
    }
  }

  /// Takes back the app's access to the Apple account, which Apple asks
  /// for when an account is deleted. Apple's window asks to confirm;
  /// closing it throws [SignInCancelled]. Any other failure is only
  /// logged, so that the account can still be deleted.
  Future<void> revokeApple() async {
    final user = _auth.currentUser;
    if (user == null ||
        !hasApple ||
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      final result = await user.reauthenticateWithProvider(AppleAuthProvider());
      final code = result.additionalUserInfo?.authorizationCode;
      if (code != null) await _auth.revokeTokenWithAuthorizationCode(code);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'canceled') throw const SignInCancelled();
      debugPrint('Could not revoke Apple access: $e');
    } catch (e) {
      debugPrint('Could not revoke Apple access: $e');
    }
  }

  /// Sends an SMS code to [phoneNumber] (international format, with +).
  Future<PhoneCodeResult> sendCode(String phoneNumber, {int? resendToken}) {
    final completer = Completer<PhoneCodeResult>();

    _auth
        .verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) {
        if (!completer.isCompleted) {
          completer.complete(PhoneAutoVerified(credential));
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          completer.completeError(PhoneAuthFailure(_describe(e)));
        }
      },
      codeSent: (verificationId, token) {
        if (!completer.isCompleted) {
          completer.complete(SmsCodeSent(verificationId, token));
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    )
        .catchError((Object e) {
      if (!completer.isCompleted) {
        completer.completeError(
          PhoneAuthFailure(
            e is FirebaseAuthException ? _describe(e) : l10n.couldNotSendCode,
          ),
        );
      }
    });

    return completer.future;
  }

  PhoneAuthCredential credentialFor(String verificationId, String code) =>
      PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      );

  /// Adds the number to the current account, keeping its chats and name.
  /// Throws [PhoneNumberInUse] when the number has an account already.
  Future<void> link(AuthCredential credential) async {
    final user = _auth.currentUser;
    if (user == null) throw PhoneAuthFailure(l10n.notSignedIn);

    try {
      await user.linkWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use' ||
          e.code == 'account-exists-with-different-credential') {
        throw PhoneNumberInUse(e.credential ?? credential);
      }
      throw PhoneAuthFailure(_describe(e));
    }
  }

  /// Switches to the account the number belongs to.
  Future<void> signIn(AuthCredential credential) async {
    try {
      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw PhoneAuthFailure(_describe(e));
    }
  }

  static String _describe(FirebaseAuthException e) => switch (e.code) {
        'invalid-phone-number' => l10n.errInvalidPhone,
        'invalid-verification-code' => l10n.errWrongCode,
        'invalid-verification-id' || 'session-expired' => l10n.errCodeExpired,
        'too-many-requests' => l10n.errTooManyAttempts,
        'quota-exceeded' => l10n.errSmsLimit,
        'network-request-failed' => l10n.errNoInternet,
        'operation-not-allowed' => l10n.errSignInNotEnabled,
        'user-disabled' => l10n.errAccountDisabled,
        'account-exists-with-different-credential' => l10n.errUseGoogle,
        'provider-already-linked' => l10n.errAlreadyLinked,
        _ => e.message ?? l10n.errSomethingWrong,
      };
}
