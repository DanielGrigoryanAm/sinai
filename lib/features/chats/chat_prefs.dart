import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The user's own settings of a chat: notifications off for a while, and
/// the chat pinned to the top of their list.

/// Muted for good: the backend keeps it as a date far ahead.
bool isMutedForever(DateTime until) => until.year >= 9000;

/// "Off until 18:30" / "Off until 12 Dec, 9:00" / "Off".
String muteStatus(BuildContext context, DateTime? until) {
  if (until == null || !until.isAfter(DateTime.now())) {
    return l10n.notificationsOn;
  }
  if (isMutedForever(until)) return l10n.mutedForever;
  final local = until.toLocal();
  final m = MaterialLocalizations.of(context);
  final time = m.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  final now = DateTime.now();
  final sameDay = local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  return l10n.mutedUntil(
    sameDay ? time : '${m.formatShortMonthDay(local)}, $time',
  );
}

enum _Mute { hour, eight, week, forever, off }

/// Asks how long to mute the chat for (or turns its notifications back
/// on) and tells the backend. True when something changed.
Future<bool> pickChatMute(
  BuildContext context,
  String code, {
  DateTime? mutedUntil,
}) async {
  final muted = mutedUntil != null && mutedUntil.isAfter(DateTime.now());
  final choice = await showAppSheet<_Mute>(
    context: context,
    builder: (context) => _MuteSheet(muted: muted),
  );
  if (choice == null) return false;
  final now = DateTime.now();
  try {
    switch (choice) {
      case _Mute.hour:
        await ChatsApi.instance
            .mute(code, until: now.add(const Duration(hours: 1)));
      case _Mute.eight:
        await ChatsApi.instance
            .mute(code, until: now.add(const Duration(hours: 8)));
      case _Mute.week:
        await ChatsApi.instance
            .mute(code, until: now.add(const Duration(days: 7)));
      case _Mute.forever:
        await ChatsApi.instance.mute(code);
      case _Mute.off:
        await ChatsApi.instance.unmute(code);
    }
    return true;
  } catch (e) {
    debugPrint('Muting the chat failed: $e');
    showToast(l10n.couldNotMute, kind: ToastKind.error);
    return false;
  }
}

/// Mutes for good, or turns the notifications back on: the quick switch
/// of the chats list.
Future<bool> toggleChatMute(String code, {required bool muted}) async {
  HapticFeedback.selectionClick();
  try {
    if (muted) {
      await ChatsApi.instance.unmute(code);
    } else {
      await ChatsApi.instance.mute(code);
    }
    return true;
  } catch (e) {
    debugPrint('Muting the chat failed: $e');
    showToast(l10n.couldNotMute, kind: ToastKind.error);
    return false;
  }
}

/// Pins the chat to the top of the list (up to 5) or unpins it.
Future<bool> setChatPinned(String code, bool pinned) async {
  HapticFeedback.selectionClick();
  try {
    await ChatsApi.instance.setPinned(code, pinned);
    return true;
  } on ApiException catch (e) {
    showToast(
      e.code == 'too_many_pinned' ? l10n.tooManyPinned : l10n.couldNotPinChat,
      kind: ToastKind.error,
    );
    return false;
  } catch (e) {
    debugPrint('Pinning the chat failed: $e');
    showToast(l10n.couldNotPinChat, kind: ToastKind.error);
    return false;
  }
}

class _MuteSheet extends StatelessWidget {
  const _MuteSheet({required this.muted});

  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    Widget option(_Mute value, String label, {IconData? icon}) => ListTile(
          leading: Icon(icon ?? AppIcons.bellOff, color: colors.secondary),
          title: Text(label, style: text.bodyLarge),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onTap: () => Navigator.of(context).pop(value),
        );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(l10n.notifications, style: text.titleSmall),
            ),
            if (muted) option(_Mute.off, l10n.unmute, icon: AppIcons.bell),
            option(_Mute.hour, l10n.muteFor1Hour),
            option(_Mute.eight, l10n.muteFor8Hours),
            option(_Mute.week, l10n.muteFor1Week),
            option(_Mute.forever, l10n.muteForever),
          ],
        ),
      ),
    );
  }
}
