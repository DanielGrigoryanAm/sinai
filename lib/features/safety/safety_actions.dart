import 'package:flutter/material.dart';
import 'package:sinai/common/glass_switch.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

const _red = Color(0xFFDC2626);

/// Reports a message ([messageId]) or a person in [chatCode]: asks why,
/// sends it, and blocks [userId] too when the user leaves that on.
Future<void> reportFlow(
  BuildContext context, {
  required String chatCode,
  String? messageId,
  required String userId,
  required String name,
}) async {
  final picked = await showAppSheet<(ReportReason, bool)>(
    context: context,
    wide: true,
    isScrollControlled: true,
    builder: (_) => _ReportSheet(
      name: name,
      canBlock: !SafetyApi.instance.blockedIds.value.contains(userId),
    ),
  );
  if (picked == null) return;
  final (reason, alsoBlock) = picked;
  try {
    await SafetyApi.instance.report(
      chatCode: chatCode,
      messageId: messageId,
      userId: messageId == null ? userId : null,
      reason: reason,
    );
  } catch (e) {
    debugPrint('Report failed: $e');
    showToast(
      e is ApiException && e.isRateLimited
          ? l10n.errTooManyAttempts
          : l10n.couldNotReport,
      kind: ToastKind.error,
    );
    return;
  }
  if (alsoBlock && !SafetyApi.instance.blockedIds.value.contains(userId)) {
    try {
      await SafetyApi.instance.block(userId);
    } catch (e) {
      debugPrint('Block after report failed: $e');
    }
  }
  showToast(l10n.reportSent, kind: ToastKind.success);
}

/// Asks to block [userId] and blocks them. True when blocked.
Future<bool> blockFlow(
  BuildContext context, {
  required String userId,
  required String name,
}) async {
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.blockTitle(name),
    message: l10n.blockBody,
    confirmLabel: l10n.block,
    destructive: true,
    icon: AppIcons.block,
  );
  if (!confirmed) return false;
  try {
    await SafetyApi.instance.block(userId);
  } catch (e) {
    debugPrint('Block failed: $e');
    showToast(l10n.couldNotBlock, kind: ToastKind.error);
    return false;
  }
  showToast(l10n.blockedToast(name), kind: ToastKind.success);
  return true;
}

/// Unblocks [userId]. True when done.
Future<bool> unblockFlow({required String userId, required String name}) async {
  try {
    await SafetyApi.instance.unblock(userId);
  } catch (e) {
    debugPrint('Unblock failed: $e');
    showToast(l10n.couldNotUnblock, kind: ToastKind.error);
    return false;
  }
  showToast(l10n.unblockedToast(name), kind: ToastKind.success);
  return true;
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.name, required this.canBlock});

  final String name;

  /// False when the person is blocked already: no switch then.
  final bool canBlock;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  late bool _alsoBlock = widget.canBlock;

  static final _reasons = {
    ReportReason.spam: () => l10n.reasonSpam,
    ReportReason.harassment: () => l10n.reasonHarassment,
    ReportReason.hate: () => l10n.reasonHate,
    ReportReason.sexual: () => l10n.reasonSexual,
    ReportReason.violence: () => l10n.reasonViolence,
    ReportReason.selfHarm: () => l10n.reasonSelfHarm,
    ReportReason.illegal: () => l10n.reasonIllegal,
    ReportReason.other: () => l10n.reasonOther,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(l10n.reportTitle, style: text.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 8),
              child: Text(
                l10n.reportNote,
                style: text.bodyLarge.copyWith(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
            ),
            for (final entry in _reasons.entries)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(entry.value()),
                trailing: Icon(
                  AppIcons.arrowRight,
                  size: 16,
                  color: colors.textSecondary,
                ),
                onTap: () => Navigator.pop(context, (entry.key, _alsoBlock)),
              ),
            if (widget.canBlock)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(
                  l10n.alsoBlock(widget.name),
                  style: const TextStyle(color: _red),
                ),
                trailing: GlassSwitch(
                  value: _alsoBlock,
                  color: _red,
                  onChanged: (v) => setState(() => _alsoBlock = v),
                ),
                onTap: () => setState(() => _alsoBlock = !_alsoBlock),
              ),
          ],
        ),
      ),
    );
  }
}
