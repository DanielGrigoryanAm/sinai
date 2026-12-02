import 'package:flutter/material.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The pin's color in the notch's menu.
const pinnedColor = Color(0xFF0EA5A4);

/// The chat's pinned messages in the notch's menu, newest pin first: who
/// wrote each and its start. Tapping one goes to it in the chat; the
/// cross unpins it for everyone.
class PinnedPanel extends StatelessWidget {
  const PinnedPanel({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.width,
    required this.onOpen,
  });

  final String chatCode;

  /// The chat as last loaded, with its `pinned`.
  final Map<String, dynamic>? chat;
  final double width;

  /// Goes to the message with this id.
  final ValueChanged<String> onOpen;

  static String _preview(Map pinned) {
    final text = '${pinned['text'] ?? ''}'.replaceAll('\n', ' ').trim();
    if (text.isNotEmpty) return text;
    return switch (pinned['kind']) {
      'image' => l10n.photo,
      'voice' => l10n.voiceMessage,
      'call' => l10n.call,
      _ => '',
    };
  }

  Future<void> _unpin(String id) async {
    try {
      await ChatsApi.instance.unpin(chatCode, id);
    } catch (e) {
      debugPrint('Unpinning failed: $e');
      showToast(l10n.pinFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final pins = [
      for (final p in (chat?['pinned'] as List? ?? const []))
        if (p is Map && p['id'] is String) p,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: width - 12,
        child: pins.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.pinnedEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final p in pins) _row(p, colors),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _row(Map pinned, ColorTheme colors) {
    final id = pinned['id'] as String;
    final sender = '${pinned['senderName'] ?? ''}'.trim();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onOpen(id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(AppIcons.pin, size: 16, color: pinnedColor),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (sender.isNotEmpty)
                    Text(
                      sender,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  Text(
                    _preview(pinned),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: colors.textPrimary),
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _unpin(id),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 0, 6),
                child: Icon(
                  AppIcons.close,
                  size: 14,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
