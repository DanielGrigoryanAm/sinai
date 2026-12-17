import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/api/local_cache.dart';
import 'package:sinai/api/outbox.dart';
import 'package:sinai/auth/repository/auth_repository.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/onboarding_prefs.dart';
import 'package:sinai/features/chat/draft_store.dart';
import 'package:sinai/features/chat/quick_reactions_store.dart';
import 'package:sinai/notifications/notification_service.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:sinai/l10n/l10n.dart';

/// What adding a way of signing in ended with.
enum LinkOutcome {
  /// Added to this account; it keeps its chats and name.
  linked,

  /// It belonged to another account, and the app moved to that one.
  switched,

  /// The user changed their mind.
  cancelled,
}

/// Adds [credential] to the current account. When it already belongs to
/// another account, offers to sign in to that one instead, explaining with
/// [inUseMessage] ([restore]: on a fresh install, without asking), and
/// replaces the navigation.
///
/// Throws [PhoneAuthFailure] with a readable message.
Future<LinkOutcome> linkOrSwitch(
  BuildContext context,
  AuthCredential credential, {
  required bool restore,
  required String inUseMessage,
}) async {
  final auth = AuthRepository();
  try {
    await auth.link(credential);
    return LinkOutcome.linked;
  } on CredentialInUse catch (e) {
    if (!context.mounted) return LinkOutcome.cancelled;
    final confirmed = restore ||
        await showConfirmDialog(
          context,
          title: l10n.switchAccountTitle,
          message: inUseMessage,
          confirmLabel: l10n.signIn,
        );
    if (!confirmed || !context.mounted) return LinkOutcome.cancelled;
    await signInWith(context, e.credential);
    return LinkOutcome.switched;
  }
}

/// Signs in to the account [credential] belongs to (Google makes one the
/// first time), moves the backend session, notifications and live socket
/// over to it, and opens the chats list.
///
/// The backend finds the account by its Firebase uid, or makes a new one.
/// Throws [PhoneAuthFailure] with a readable message.
Future<void> signInWith(
  BuildContext context,
  AuthCredential credential,
) =>
    _signInVia(context, () => AuthRepository().signIn(credential));

/// [signInWith] for the iPhone's Apple account. Throws [SignInCancelled]
/// when Apple's window was closed.
Future<void> signInWithAppleAccount(BuildContext context) =>
    _signInVia(context, AuthRepository().signInWithApple);

Future<void> _signInVia(
  BuildContext context,
  Future<void> Function() firebaseSignIn,
) async {
  final hadAccount = FirebaseAuth.instance.currentUser != null;
  try {
    // This phone's notifications belong to the account being left.
    if (hadAccount) {
      await NotificationService.instance.removeTokenFromCurrentUser();
    }
    await firebaseSignIn();
    // The backend session follows the Firebase account.
    await AuthApi.instance.switchToFirebaseAccount();
    await NotificationService.instance.addTokenToCurrentUser();
    QuickReactionsStore.instance.start();
    // This account's own cache and waiting messages.
    await Outbox.instance.load();
  } on PhoneAuthFailure {
    // Put this phone's notifications back on the current account.
    if (hadAccount) await NotificationService.instance.addTokenToCurrentUser();
    rethrow;
  } on SignInCancelled {
    if (hadAccount) await NotificationService.instance.addTokenToCurrentUser();
    rethrow;
  } catch (e) {
    debugPrint('Sign-in failed: $e');
    if (e is ApiException && e.isBanned) {
      // Not let in: leave nothing signed in that the next start would
      // try again with.
      await FirebaseAuth.instance.signOut();
      throw PhoneAuthFailure(l10n.accountBanned);
    }
    if (hadAccount) await NotificationService.instance.addTokenToCurrentUser();
    throw PhoneAuthFailure(l10n.couldNotSignIn);
  }

  await OnboardingPrefs.setSignedIn();

  if (!context.mounted) return;
  await context.router.replaceAll([const ChatsRoute()]);
  // A link that opened the app before sign-in.
  unawaited(InviteLinks.instance.run());
}

/// Signs out of this account on this phone: its notifications stop, the
/// backend session ends, its drafts go, and onboarding asks to sign in
/// again (with the same account or another).
Future<void> signOut(BuildContext context) async {
  try {
    // While still signed in, so the backend can forget this phone.
    await NotificationService.instance.removeTokenFromCurrentUser();
    await LiveSocket.instance.stop();
    await AuthApi.instance.signOut();
    await NotificationService.instance.discardToken();
    await FirebaseAuth.instance.signOut();
  } catch (e) {
    // Signed out here either way; the next sign-in replaces the rest.
    debugPrint('Signing out: $e');
  }
  await _clearPhone();
  if (!context.mounted) return;
  context.router.replaceAll([const OnboardingRoute()]);
}

/// Deletes the account on the backend (profile, own and one-to-one chats,
/// everything it sent), then clears the phone as signing out does.
/// Throws, leaving everything as it was, if the backend refused, or
/// [SignInCancelled] if the user backed out in Apple's window.
Future<void> deleteAccount(BuildContext context) async {
  // Before the backend, which deletes the Firebase account too.
  await AuthRepository().revokeApple();
  await AuthApi.instance.deleteAccount();
  try {
    await LiveSocket.instance.stop();
    await FirebaseAuth.instance.signOut();
  } catch (e) {
    debugPrint('Deleting the account: $e');
  }
  await _clearPhone();
  if (!context.mounted) return;
  context.router.replaceAll([const OnboardingRoute()]);
}

/// Leaves nothing of the account on the phone.
Future<void> _clearPhone() async {
  await OnboardingPrefs.clear();
  await DraftStore.instance.clear();
  // Nothing of this account stays on the phone; unsent messages go too.
  await Outbox.instance.clear();
  await LocalCache.instance.clear();
}
