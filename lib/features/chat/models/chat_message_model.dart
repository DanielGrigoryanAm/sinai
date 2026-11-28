import 'package:sinai/l10n/l10n.dart';

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final DateTime? createdAt;

  /// Download URL of the attached picture; null for text messages.
  final String? imageUrl;

  /// Pixel size of the picture, so its bubble can be laid out before the
  /// picture has loaded.
  final int? imageWidth;
  final int? imageHeight;

  /// Download URL of the voice recording; null for other messages.
  final String? audioUrl;
  final int? audioDurationMs;

  /// Reaction id by the id of the user who left it; one per user.
  final Map<String, String> reactions;

  /// The message this one replies to; null when it is not a reply.
  final ReplyPreview? replyTo;

  /// The sender changed the text after sending.
  final bool isEdited;

  /// Name of the original author when this message was forwarded.
  final String? forwardedFrom;

  /// The id this app gave the message before sending it (`local-…`), so
  /// its "sending" copy is swapped for it exactly.
  final String? clientId;

  /// Set on the message a finished call leaves in its chat.
  final CallRecord? call;

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.createdAt,
    this.imageUrl,
    this.imageWidth,
    this.imageHeight,
    this.audioUrl,
    this.audioDurationMs,
    this.reactions = const {},
    this.replyTo,
    this.isEdited = false,
    this.forwardedFrom,
    this.clientId,
    this.call,
  });

  /// Not on the backend yet: shown while it waits to be sent.
  bool get isLocal => id.startsWith('local-');

  /// The message in the backend's shape, so the cache reads it back the
  /// same way as a fresh one (`ChatsApi.message`).
  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'senderId': senderId,
        'senderName': senderName,
        'createdAt': createdAt?.toUtc().toIso8601String(),
        'imageUrl': imageUrl,
        'imageWidth': imageWidth,
        'imageHeight': imageHeight,
        'audioUrl': audioUrl,
        'audioMs': audioDurationMs,
        'reactions': reactions,
        if (replyTo case final reply?)
          'replyTo': {
            'id': reply.messageId,
            'senderName': reply.senderName,
            'text': reply.text,
          },
        'editedAt':
            isEdited ? createdAt?.toUtc().toIso8601String() ?? '' : null,
        'forwardedFrom': forwardedFrom,
        'clientId': clientId,
        if (call case final call?) 'call': call.toJson(),
      };

  /// The same message with some fields changed.
  ChatMessage copyWith({
    String? text,
    Map<String, String>? reactions,
    bool? isEdited,
  }) =>
      ChatMessage(
        id: id,
        text: text ?? this.text,
        senderId: senderId,
        senderName: senderName,
        createdAt: createdAt,
        imageUrl: imageUrl,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        audioUrl: audioUrl,
        audioDurationMs: audioDurationMs,
        reactions: reactions ?? this.reactions,
        replyTo: replyTo,
        isEdited: isEdited ?? this.isEdited,
        forwardedFrom: forwardedFrom,
        clientId: clientId,
        call: call,
      );

  bool get isVoice => audioUrl != null && audioUrl!.isNotEmpty;

  bool get isImage => imageUrl != null && imageUrl!.isNotEmpty;

  bool get isCall => call != null;

  /// Short text describing the message, for reply quotes.
  String get previewText {
    if (isImage) return text.trim().isNotEmpty ? '📷 $text' : l10n.photo;
    if (isVoice) return l10n.voiceMessage;
    if (call case final call?) return call.video ? l10n.videoCall : l10n.call;
    return text;
  }
}

/// How a call went, as its message in the chat tells it. The message is
/// sent in the caller's name.
class CallRecord {
  const CallRecord({
    required this.video,
    required this.status,
    this.durationMs = 0,
  });

  static CallRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    return CallRecord(
      video: json['video'] == true,
      status: (json['status'] as String?) ?? 'ended',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
    );
  }

  final bool video;

  /// ended (answered), missed or declined.
  final String status;
  final int durationMs;

  bool get answered => status == 'ended';

  Map<String, dynamic> toJson() => {
        'video': video,
        'status': status,
        if (durationMs > 0) 'durationMs': durationMs,
      };
}

/// What a reply shows of the message it answers. Copied into the reply when
/// it is sent, so the quote stays readable even if the original is gone.
class ReplyPreview {
  const ReplyPreview({
    required this.messageId,
    required this.senderName,
    required this.text,
  });

  factory ReplyPreview.of(ChatMessage message) => ReplyPreview(
        messageId: message.id,
        senderName: message.senderName,
        text: message.previewText,
      );

  final String messageId;
  final String senderName;
  final String text;

  Map<String, dynamic> toMap() => {
        'messageId': messageId,
        'senderName': senderName,
        // Long texts are cut; the quote shows a single line anyway.
        'text': text.length > 200 ? text.substring(0, 200) : text,
      };

  static ReplyPreview? fromMap(Object? data) {
    if (data is! Map) return null;
    final messageId = data['messageId'];
    if (messageId is! String) return null;
    return ReplyPreview(
      messageId: messageId,
      senderName: (data['senderName'] as String?) ?? '',
      text: (data['text'] as String?) ?? '',
    );
  }
}
