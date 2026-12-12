import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';

/// Hidden chats: a chat the user hides leaves their list, the folders,
/// the forward list and the usual search; typing its secret word in the
/// chats search shows it again. The backend keeps only [hiddenKeyFor] of
/// the word, never the word, and makes the chat's pushes to the user say
/// nothing about it.

/// The shortest secret word.
const minSecretLength = 4;

/// The same word however it was typed: no spaces around, one between
/// words, small letters.
String _normalize(String word) =>
    word.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// The hash the backend keeps for [word]: SHA-256 in hex, salted with the
/// user's id, so the same word of two people gives two hashes.
String hiddenKeyFor(String word) => sha256
    .convert(utf8.encode('s-kap hidden|${currentUserId()}|${_normalize(word)}'))
    .toString();

/// The key a search for [query] may open; null when it is too short to be
/// a secret word.
String? searchKeyFor(String query) =>
    _normalize(query).length < minSecretLength ? null : hiddenKeyFor(query);

/// Asks for the secret word and hides the chat behind it. True when the
/// chat was hidden.
Future<bool> hideChat(BuildContext context, String code) async {
  final word = await showAppDialog<String>(
    context: context,
    builder: (_) => const _SecretWordDialog(),
  );
  if (word == null) return false;
  try {
    await ChatsApi.instance.setHidden(code, hiddenKeyFor(word));
    HapticFeedback.mediumImpact();
    showToast(l10n.chatHidden, kind: ToastKind.success);
    return true;
  } catch (e) {
    debugPrint('Hiding the chat failed: $e');
    showToast(l10n.couldNotHideChat, kind: ToastKind.error);
    return false;
  }
}

/// Puts a hidden chat back in the list. True when it is back.
Future<bool> unhideChat(String code) async {
  try {
    await ChatsApi.instance.setHidden(code, null);
    HapticFeedback.selectionClick();
    showToast(l10n.chatUnhidden, kind: ToastKind.success);
    return true;
  } catch (e) {
    debugPrint('Showing the chat failed: $e');
    showToast(l10n.couldNotHideChat, kind: ToastKind.error);
    return false;
  }
}

/// Says what hiding does and takes the secret word; pops it, or null.
class _SecretWordDialog extends StatefulWidget {
  const _SecretWordDialog();

  @override
  State<_SecretWordDialog> createState() => _SecretWordDialogState();
}

class _SecretWordDialogState extends State<_SecretWordDialog> {
  final _controller = TextEditingController();

  bool get _ok => _normalize(_controller.text).length >= minSecretLength;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ok) Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: AppIcons.lock,
      title: l10n.hideChatTitle,
      message: l10n.hideChatExplain,
      content: DialogTextField(
        controller: _controller,
        hint: l10n.secretWordHint,
        maxLength: 40,
        secret: true,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        DialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        DialogButton(
          label: l10n.hideChat,
          kind: DialogButtonKind.primary,
          onPressed: _ok ? _submit : null,
        ),
      ],
    );
  }
}
