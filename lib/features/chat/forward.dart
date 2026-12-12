import 'package:flutter/material.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/l10n/l10n.dart';

/// A chat picked in [pickChat].
typedef PickedChat = ({String code, String title});

/// Asks which of the user's chats to send something to; null when the
/// sheet was closed.
Future<PickedChat?> pickChat(BuildContext context, {String? title}) async {
  final target = await showAppSheet<_ChatOption>(
    context: context,
    wide: true,
    isScrollControlled: true,
    builder: (_) => _ForwardSheet(title: title ?? l10n.forwardTo),
  );
  return target == null ? null : (code: target.code, title: target.title);
}

/// Asks which chat to forward [message] to and sends a copy there.
Future<void> forwardMessage(
  BuildContext context,
  ChatMessage message, {
  required String fromChat,
}) =>
    forwardMessages(context, [message], fromChat: fromChat);

/// Asks which chat to forward [messages] to and sends copies there, in
/// their order.
Future<void> forwardMessages(
  BuildContext context,
  List<ChatMessage> messages, {
  required String fromChat,
}) async {
  final target = await pickChat(context);
  if (target == null) return;

  showToast(l10n.forwardingTo(target.title));
  try {
    // The server copies each message, its photo or voice file included.
    for (final message in messages) {
      await ChatsApi.instance.forward(
        fromChat: fromChat,
        messageId: message.id,
        toChat: target.code,
      );
    }
    showToast(l10n.forwardedTo(target.title), kind: ToastKind.success);
  } catch (e) {
    debugPrint('Forwarding failed: $e');
    showToast(l10n.couldNotForward, kind: ToastKind.error);
  }
}

class _ChatOption {
  const _ChatOption(this.code, this.title, this.photoUrl);

  final String code;
  final String title;
  final String? photoUrl;
}

class _ForwardSheet extends StatelessWidget {
  const _ForwardSheet({required this.title});

  final String title;

  /// The user's chats to forward to, by name.
  static Future<List<_ChatOption>> _chats() async {
    final chats = [
      for (final chat in await ChatsApi.instance.chats())
        if (!chat.hidden) _ChatOption(chat.code, chat.title, chat.photoUrl),
    ];
    return chats..sort((a, b) => a.title.compareTo(b.title));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(title, style: context.textTheme.titleLarge),
            const SizedBox(height: 8),
            Flexible(
              child: FutureBuilder<List<_ChatOption>>(
                future: _chats(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final chats = snapshot.data!;

                  return ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final chat = chats[index];
                      return ListTile(
                        leading: ChatAvatar(
                          title: chat.title,
                          photoUrl: chat.photoUrl,
                          size: 44,
                        ),
                        title: Text(
                          chat.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).pop(chat),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
