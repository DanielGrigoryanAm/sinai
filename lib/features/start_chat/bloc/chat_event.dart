part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object> get props => [];
}

class CreateChatEvent extends ChatEvent {
  final String name;

  /// Joined only by a request the owner or an admin accepts.
  final bool private;

  const CreateChatEvent(this.name, {this.private = false});

  @override
  List<Object> get props => [name, private];
}

class JoinChatEvent extends ChatEvent {
  final String code;

  const JoinChatEvent(this.code);

  @override
  List<Object> get props => [code];
}

class SendMessageEvent extends ChatEvent {
  final String chatCode;
  final String text;

  /// Message being replied to, if any.
  final ReplyPreview? replyTo;

  /// Members mentioned as "@Name": they hear of it even with the chat
  /// muted.
  final List<String> mentions;

  const SendMessageEvent({
    required this.chatCode,
    required this.text,
    this.replyTo,
    this.mentions = const [],
  });

  @override
  List<Object> get props => [chatCode, text];
}

/// Uploads a picture and posts it to the chat as a message.
class SendImageEvent extends ChatEvent {
  final String chatCode;
  final Uint8List bytes;
  final String contentType;
  final ReplyPreview? replyTo;

  /// Text shown under the photo.
  final String caption;

  const SendImageEvent({
    required this.chatCode,
    required this.bytes,
    this.contentType = 'image/jpeg',
    this.replyTo,
    this.caption = '',
  });

  @override
  List<Object> get props => [chatCode, bytes, contentType];
}

/// Uploads a recorded voice message and posts it to the chat.
class SendVoiceEvent extends ChatEvent {
  final String chatCode;

  /// Local path of the recording; deleted once it has been sent.
  final String filePath;
  final Duration duration;
  final ReplyPreview? replyTo;

  /// Loudness measured while recording, 0–31 a bar (see [encodeWave]).
  final List<int>? wave;

  const SendVoiceEvent({
    required this.chatCode,
    required this.filePath,
    required this.duration,
    this.replyTo,
    this.wave,
  });

  @override
  List<Object> get props => [chatCode, filePath, duration];
}

/// Replaces the text of the user's own message.
class EditMessageEvent extends ChatEvent {
  final String chatCode;
  final String messageId;
  final String text;

  const EditMessageEvent({
    required this.chatCode,
    required this.messageId,
    required this.text,
  });

  @override
  List<Object> get props => [chatCode, messageId, text];
}

/// Deletes the user's own message for everyone.
class DeleteMessageEvent extends ChatEvent {
  final String chatCode;
  final String messageId;

  /// Only for the user; otherwise for everyone in the chat.
  final bool forMe;

  const DeleteMessageEvent({
    required this.chatCode,
    required this.messageId,
    this.forMe = false,
  });

  @override
  List<Object> get props => [chatCode, messageId, forMe];
}

/// Someone was blocked: their messages leave the open chat at once (the
/// backend no longer sends them).
class HideSenderEvent extends ChatEvent {
  final String userId;

  const HideSenderEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

/// Leaves, changes or removes the user's reaction on a message.
class ToggleReactionEvent extends ChatEvent {
  final String chatCode;
  final String messageId;
  final String reaction;

  const ToggleReactionEvent({
    required this.chatCode,
    required this.messageId,
    required this.reaction,
  });

  @override
  List<Object> get props => [chatCode, messageId, reaction];
}

class MessagesSubscribeEvent extends ChatEvent {
  final String chatCode;

  /// A group the user hasn't joined yet: only its messages are read,
  /// nothing is marked read.
  final bool guest;

  const MessagesSubscribeEvent(this.chatCode, {this.guest = false});

  @override
  List<Object> get props => [chatCode, guest];
}

/// Asks for one more page of older messages in the open chat.
class LoadMoreMessagesEvent extends ChatEvent {
  const LoadMoreMessagesEvent();
}

class SetUserNameEvent extends ChatEvent {
  final String name;

  const SetUserNameEvent(this.name);

  @override
  List<Object> get props => [name];
}

class GetChatsEvent extends ChatEvent {
  const GetChatsEvent();
}

class DeleteChatEvent extends ChatEvent {
  final String code;

  const DeleteChatEvent(this.code);

  @override
  List<Object> get props => [code];
}
