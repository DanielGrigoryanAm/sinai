import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/onboarding_prefs.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/router/app_router.dart';

/// Invite links on sinaisar.app: `/u/<person code>` opens that person's
/// profile (its Message button opens or makes the chat), `/c/<chat code>`
/// joins that chat. Android opens them in the app (App Links,
/// `assetlinks.json` on the site); without the app the site's page sends
/// to Google Play.
class InviteLinks {
  InviteLinks._();

  static final instance = InviteLinks._();

  static const host = 'sinaisar.app';

  static String personUrl(String code) => 'https://$host/u/$code';
  static String chatUrl(String code) => 'https://$host/c/$code';

  late AppRouter _router;
  _Invite? _pending;
  bool _running = false;

  /// Starts listening; a link that opened the app comes first.
  void start(AppRouter router) {
    _router = router;
    AppLinks().uriLinkStream.listen(_take, onError: (Object e) {
      debugPrint('Invite link failed: $e');
    });
    // Signed in later (onboarding, or the session came back online).
    AuthApi.instance.current.addListener(run);
  }

  /// Whether [uri] is an invite link (`/u/…` or `/c/…` on the site).
  static bool isInvite(Uri uri) => _Invite.parse(uri) != null;

  /// Whether [uri] is the user's own personal link.
  static bool isOwn(Uri uri) {
    final invite = _Invite.parse(uri);
    final me = AuthApi.instance.current.value;
    return invite != null &&
        invite.isPerson &&
        me != null &&
        invite.code == me.code.toUpperCase();
  }

  /// Opens a link that didn't come from the system, e.g. a scanned QR
  /// code, the same way.
  void open(Uri uri) => _take(uri);

  void _take(Uri uri) {
    final invite = _Invite.parse(uri);
    if (invite == null) return;
    _pending = invite;
    run();
  }

  /// Acts on the waiting link once the user is signed in and past
  /// onboarding; called again when that happens.
  Future<void> run() async {
    final invite = _pending;
    final me = AuthApi.instance.current.value;
    if (invite == null || me == null || _running) return;
    if (!await OnboardingPrefs.isSignedIn()) return;
    _pending = null;
    _running = true;
    try {
      if (invite.isPerson) {
        // Their own link: nothing to open.
        if (invite.code == me.code.toUpperCase()) return;
        // Their profile first; its Message button makes the chat.
        final person = await ChatsApi.instance.person(invite.code);
        await CodeProfileScreen.open(await _navigator(), person);
        return;
      }
      // A group: say what it is and ask first, so a link tapped in a
      // message doesn't put the user (name, photo) in a stranger's group.
      final group = await ChatsApi.instance.groupPreview(invite.code);
      if (group['removed'] == true) {
        showToast(l10n.removedFromChat, kind: ToastKind.error);
        return;
      }
      if (group['member'] != true) {
        final navigator = await _navigator();
        if (!navigator.mounted) return;
        final name = (group['name'] as String?)?.trim() ?? '';
        final join = await showConfirmDialog(
          navigator.context,
          title: l10n.joinGroupTitle(name.isNotEmpty ? name : invite.code),
          message: l10n.joinGroupBody((group['members'] as num?)?.toInt() ?? 0),
          confirmLabel: l10n.join,
        );
        if (!join) return;
        await ChatsApi.instance.join(invite.code);
      }
      await _navigator();
      await _router.push(ChatRoute(chatCode: invite.code));
    } on ApiException catch (e) {
      showToast(
        e.isNotFound
            ? (invite.isPerson ? l10n.noOneHasCode : l10n.chatNotFoundGeneric)
            : e.code == 'removed'
                ? l10n.removedFromChat
                : e.message,
        kind: ToastKind.error,
      );
    } catch (e) {
      debugPrint('Opening invite ${invite.code} failed: $e');
      showToast(l10n.couldNotOpenChat, kind: ToastKind.error);
    } finally {
      _running = false;
    }
  }
}

extension on InviteLinks {
  /// The root navigator; at start the router may not be on screen yet.
  Future<NavigatorState> _navigator() async {
    while (_router.navigatorKey.currentState == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    return _router.navigatorKey.currentState!;
  }
}

class _Invite {
  const _Invite(this.isPerson, this.code);

  final bool isPerson;
  final String code;

  static _Invite? parse(Uri uri) {
    if (uri.host != InviteLinks.host && uri.host != 'www.${InviteLinks.host}') {
      return null;
    }
    final parts = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (parts.length != 2 || (parts[0] != 'u' && parts[0] != 'c')) return null;
    final code = parts[1].replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (code.isEmpty) return null;
    return _Invite(parts[0] == 'u', code);
  }
}

/// Opens the share sheet with [text]; [anchor] places the iPad popover.
Future<void> shareText(BuildContext anchor, String text) async {
  final box = anchor.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      sharePositionOrigin:
          box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    ),
  );
}
