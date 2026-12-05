import 'package:flutter/material.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';

/// Asks the user to confirm an action. Resolves to `true` only when they
/// tapped the confirm button. A destructive one shows a red bin (or
/// [icon]) over the title and a red button.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showAppDialog<bool>(
    context: context,
    builder: (context) => AppDialog(
      icon: icon ?? (destructive ? AppIcons.trash : null),
      iconColor: destructive ? const Color(0xFFDC2626) : null,
      title: title,
      message: message,
      actions: [
        DialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        DialogButton(
          label: confirmLabel,
          kind: destructive
              ? DialogButtonKind.destructive
              : DialogButtonKind.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Confirms removing a chat: deleting it for everyone when [isOwner], or
/// just leaving it otherwise.
Future<bool> confirmRemoveChat(
  BuildContext context, {
  required String chatTitle,
  required bool isOwner,
}) {
  return showConfirmDialog(
    context,
    title: isOwner ? l10n.deleteChatTitle : l10n.leaveChatTitle,
    message: isOwner
        ? l10n.deleteChatBody(chatTitle)
        : l10n.leaveChatBody(chatTitle),
    confirmLabel: isOwner ? l10n.delete : l10n.leave,
    destructive: true,
    icon: isOwner ? AppIcons.trash : AppIcons.logout,
  );
}
