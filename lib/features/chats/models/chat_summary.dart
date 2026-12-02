import 'package:equatable/equatable.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';

/// A chat as shown in the chats list.
class ChatSummary extends Equatable {
  const ChatSummary({
    required this.code,
    this.name,
    this.lastMessage,
    this.lastKind,
    this.lastSenderId,
    this.lastSenderName,
    this.lastActivityAt,
    this.hasUnread = false,
    this.isOwner = false,
    this.typingName,
    this.unreadCount,
    this.photoUrl,
    this.direct = false,
    this.turnGame,
    this.watching = false,
    this.folder,
  });

  final String code;

  /// Null for chats created before chats had names.
  final String? name;

  /// Null when the chat has no messages yet.
  final String? lastMessage;

  /// What the last message is ('image', 'voice', 'call'), so a message
  /// without text is named in the current language when shown.
  final String? lastKind;
  final String? lastSenderId;
  final String? lastSenderName;

  /// Time of the last message, or of chat creation when there are none.
  final DateTime? lastActivityAt;

  /// The last message is from someone else and newer than the user's last
  /// visit to the chat.
  final bool hasUnread;

  /// Owners delete the chat for everyone; other participants only leave.
  final bool isOwner;

  /// Someone else typing in the chat right now, by name.
  final String? typingName;

  /// Messages after the user's last visit; null while still counting.
  final int? unreadCount;

  /// Chat photo set by the owner (for a direct chat, the other person's);
  /// null shows the first letter instead.
  final String? photoUrl;

  /// A one-to-one chat; [name] is then the other person's name.
  final bool direct;

  /// The game in this chat that waits on the user's move; null when none
  /// does.
  final ChatGameType? turnGame;

  /// The chat is watching a YouTube video together.
  final bool watching;

  /// The user's folder the chat is in; null in the main list.
  final String? folder;

  /// Something in the chat is going on now: a move to make or a video.
  bool get isLive => turnGame != null || watching;

  String get title => name ?? code;

  @override
  List<Object?> get props => [
        code,
        name,
        lastMessage,
        lastKind,
        lastSenderId,
        lastSenderName,
        lastActivityAt,
        hasUnread,
        isOwner,
        typingName,
        unreadCount,
        photoUrl,
        direct,
        turnGame,
        watching,
        folder,
      ];
}
