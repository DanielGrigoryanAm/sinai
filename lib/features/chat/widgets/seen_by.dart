import 'package:flutter/material.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// Where each reader of a group got to: message id → who read up to it, the
/// earliest reader first. Everyone is under one message only, the last they
/// have read. [readAt] is when each person last read the chat.
///
/// Someone whose last read message is their own is left out (of course they
/// have seen it), and so is one who stopped above the loaded [messages].
Map<String, List<String>> readersByMessage(
  List<ChatMessage> messages,
  Map<String, DateTime> readAt,
) {
  final readers = readAt.entries.toList()
    ..sort((a, b) => a.value.compareTo(b.value));
  final byMessage = <String, List<String>>{};
  for (final MapEntry(key: userId, value: at) in readers) {
    for (final m in messages.reversed) {
      // Writing in the chat is reading it, even before the mark arrives.
      if (m.senderId == userId) break;
      final sentAt = m.createdAt;
      if (sentAt == null || sentAt.isAfter(at)) continue;
      (byMessage[m.id] ??= []).add(userId);
      break;
    }
  }
  return byMessage;
}

/// Small photos of those who have read a group up to the message above.
class SeenByRow extends StatelessWidget {
  const SeenByRow({super.key, required this.people});

  final List<({String name, String? photoUrl})> people;

  static const _size = 18.0;

  /// More people than this end in "+N".
  static const _most = 8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final hidden = people.length - _most;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topRight,
      clipBehavior: Clip.none,
      child: people.isEmpty
          ? const SizedBox(width: double.infinity)
          : Semantics(
              label: '${l10n.seen}: ${people.map((p) => p.name).join(', ')}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: 3,
                  children: [
                    if (hidden > 0)
                      Text(
                        '+$hidden',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors
                              .readableOn(colors.chatBackground)
                              .textSecondary,
                        ),
                      ),
                    // The latest readers are the ones kept.
                    for (final p in people.skip(hidden > 0 ? hidden : 0))
                      _photo(p.name, p.photoUrl),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _photo(String name, String? url) {
    if (url != null && url.isNotEmpty) {
      return ChatAvatar(title: name, photoUrl: url, size: _size);
    }
    // ChatAvatar's letter is too small to read at this size.
    final trimmed = name.trim();
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: avatarColorFor(name),
        shape: BoxShape.circle,
      ),
      child: Text(
        trimmed.isEmpty ? '#' : trimmed.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          fontSize: 10,
          height: 1,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
