import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/onboarding_prefs.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/router/app_router.dart';

/// Invite links on sinaisar.app: `/u/<person code>` opens that person's
/// profile (its Message button opens or makes the chat), `/c/<chat code>`
/// joins that chat. Android opens them in the app (App Links,
/// `assetlinks.json` on the site); without the app the site's page sends
/// to Google Play with the link in the install referrer, which the app
/// reads on its first start, so the chat opens after install + sign-in.
/// iPhones open them in the app too (Universal Links,
/// `apple-app-site-association`); without it the page copies the link
/// before sending to the App Store, and the first start reads it from the
/// clipboard.
class InviteLinks {
  InviteLinks._();

  static final instance = InviteLinks._();

  static const host = 'sinaisar.app';

  static String personUrl(String code) => 'https://$host/u/$code';
  static String chatUrl(String code) => 'https://$host/c/$code';

  late AppRouter _router;
  _Invite? _pending;
  bool _running = false;

  /// Google Play's install referrer, read natively (MainActivity).
  static const _referrer = MethodChannel('sinai/referrer');

  /// Set once the referrer's invite was acted on, or there was none.
  static const _referrerDoneKey = 'installReferrerDone';

  /// The waiting link came from the install referrer.
  bool _fromReferrer = false;

  /// The pasteboard, read natively (AppDelegate).
  static const _clipboard = MethodChannel('sinai/clipboard');

  /// Set once the first start on an iPhone looked at the clipboard.
  static const _clipboardDoneKey = 'clipboardInviteDone';

  /// Starts listening; a link that opened the app comes first.
  void start(AppRouter router) {
    _router = router;
    AppLinks().uriLinkStream.listen(_take, onError: (Object e) {
      debugPrint('Invite link failed: $e');
    });
    // Signed in later (onboarding, or the session came back online).
    AuthApi.instance.current.addListener(run);
    unawaited(_checkReferrer());
    unawaited(_checkClipboard());
  }

  /// First start on an iPhone: an invite page copied its link before
  /// sending to the App Store. Looked at once (the first one asks to allow
  /// pasting, and only when it holds a web address).
  Future<void> _checkClipboard() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_clipboardDoneKey) ?? false) return;
    await prefs.setBool(_clipboardDoneKey, true);
    // A link that opened the app comes first.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_pending != null) return;
    String? text;
    try {
      text = await _clipboard.invokeMethod<String>('inviteLink');
    } catch (e) {
      debugPrint('Clipboard invite failed: $e');
      return;
    }
    final uri = text == null ? null : Uri.tryParse(text.trim());
    if (uri == null || _pending != null) return;
    _take(uri);
  }

  /// Installed from an invite page: Google Play kept "invite=u/<code>"
  /// (or c/) for the app. Read until acted on, so quitting during
  /// onboarding doesn't lose it; Play keeps it for 90 days.
  Future<void> _checkReferrer() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_referrerDoneKey) ?? false) return;
    String? value;
    try {
      value = await _referrer.invokeMethod<String>('get');
    } catch (e) {
      debugPrint('Install referrer failed: $e');
      return;
    }
    final invite = _Invite.fromReferrer(value);
    // None, or a link opened the app anyway: nothing more to wait for.
    if (invite == null || _pending != null) {
      await prefs.setBool(_referrerDoneKey, true);
      return;
    }
    _pending = invite;
    _fromReferrer = true;
    await run();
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
    if (_fromReferrer) {
      _fromReferrer = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_referrerDoneKey, true);
    }
    try {
      if (invite.isPerson) {
        // Their own link: nothing to open.
        if (invite.code == me.code.toUpperCase()) return;
        // Their profile first; its Message button makes the chat.
        final person = await ChatsApi.instance.person(invite.code);
        await CodeProfileScreen.open(await _navigator(), person);
        return;
      }
      // A group: its chat opens with a Join button where the field is,
      // so a link tapped in a message never puts the user (name, photo)
      // in a stranger's group by itself.
      final group = await ChatsApi.instance.groupPreview(invite.code);
      if (group['removed'] == true) {
        showToast(l10n.removedFromChat, kind: ToastKind.error);
        return;
      }
      final name = (group['name'] as String?)?.trim() ?? '';
      await _navigator();
      await _router.push(ChatRoute(
        chatCode: invite.code,
        chatName: name.isEmpty ? null : name,
        guest: group['member'] != true,
        members: (group['members'] as num?)?.toInt(),
        private: group['private'] == true,
        photoUrl: ChatsApi.fileUrl(group['photoUrl']),
      ));
    } on ApiException catch (e) {
      showToast(
        e.isNotFound
            ? (invite.isPerson ? l10n.noOneHasCode : l10n.chatNotFoundGeneric)
            : e.readable,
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

  /// From the install referrer: "invite=u/<code>" (Play may leave it
  /// URL-encoded); null for anything else, e.g. organic installs.
  static _Invite? fromReferrer(String? referrer) {
    if (referrer == null || referrer.isEmpty) return null;
    final String? path;
    try {
      path = Uri.splitQueryString(referrer)['invite'];
    } catch (_) {
      return null;
    }
    if (path == null) return null;
    return parse(Uri.https(InviteLinks.host, '/$path'));
  }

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
