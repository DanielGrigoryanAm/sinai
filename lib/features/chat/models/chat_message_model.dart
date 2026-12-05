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

  /// Set on a poll; [text] is its question.
  final MessagePoll? poll;

  /// Set on a to-do list; [text] is its title (or its items).
  final MessageTodo? todo;

  /// A file sent in the message (a PDF for now).
  final MessageFile? file;

  /// Set on a blot room: what everyone sees of it, as the server sends it
  /// (see `BlotRoom`); [text] names it.
  final Map<String, dynamic>? blot;

  /// The card of the first link in [text], which the server reads from
  /// the page after the message is sent; null until then, or without one.
  final LinkCard? linkPreview;

  /// A voice message's loudness over its length, 0–31 each, measured
  /// while recording; null for older ones.
  final List<int>? audioWave;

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
    this.poll,
    this.todo,
    this.file,
    this.blot,
    this.linkPreview,
    this.audioWave,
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
        if (poll case final poll?) 'poll': poll.toJson(),
        if (todo case final todo?) 'todo': todo.toJson(),
        if (blot case final blot?) 'blot': blot,
        if (linkPreview case final card?) 'linkPreview': card.toJson(),
        if (audioWave case final wave?) 'audioWave': encodeWave(wave),
        if (file case final file?) ...{
          'fileUrl': file.url,
          'fileName': file.name,
          'fileSize': file.size,
        },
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
        poll: poll,
        todo: todo,
        file: file,
        blot: blot,
        linkPreview: linkPreview,
        audioWave: audioWave,
      );

  bool get isVoice => audioUrl != null && audioUrl!.isNotEmpty;

  bool get isImage => imageUrl != null && imageUrl!.isNotEmpty;

  bool get isCall => call != null;

  bool get isPoll => poll != null;

  bool get isTodo => todo != null;

  bool get isFile => file != null;

  bool get isBlot => blot != null;

  /// Short text describing the message, for reply quotes.
  String get previewText {
    if (isImage) return text.trim().isNotEmpty ? '📷 $text' : l10n.photo;
    if (isVoice) return l10n.voiceMessage;
    if (call case final call?) return call.video ? l10n.videoCall : l10n.call;
    if (isPoll) return '📊 $text';
    if (isTodo) return '☑️ $text';
    if (isBlot) return '🃏 $text';
    if (file case final file? when text.trim().isEmpty) {
      return '📄 ${file.name}';
    }
    return text;
  }
}

/// A poll sent as a message: its options and who voted for which.
class MessagePoll {
  const MessagePoll({
    required this.question,
    required this.options,
    this.votes = const {},
  });

  static MessagePoll? fromJson(Object? json) {
    if (json is! Map) return null;
    return MessagePoll(
      question: '${json['question'] ?? ''}',
      options: [for (final o in (json['options'] as List? ?? const [])) '$o'],
      votes: {
        if (json['votes'] case final Map votes)
          for (final e in votes.entries)
            if (e.value is num) '${e.key}': (e.value as num).toInt(),
      },
    );
  }

  final String question;
  final List<String> options;

  /// User id → the option they voted for.
  final Map<String, int> votes;

  Map<String, dynamic> toJson() =>
      {'question': question, 'options': options, 'votes': votes};
}

/// A file sent in a message: where to load it, its name and size.
class MessageFile {
  const MessageFile({required this.url, required this.name, this.size});

  final String url;
  final String name;

  /// Bytes; null when the sender's app didn't say.
  final int? size;
}

/// A to-do list sent as a message; any member ticks its items.
class MessageTodo {
  const MessageTodo({required this.title, required this.items});

  static MessageTodo? fromJson(Object? json) {
    if (json is! Map) return null;
    return MessageTodo(
      title: '${json['title'] ?? ''}',
      items: [
        for (final it in (json['items'] as List? ?? const []))
          if (it is Map)
            (text: '${it['text'] ?? ''}', done: it['done'] == true),
      ],
    );
  }

  final String title;
  final List<({String text, bool done})> items;

  Map<String, dynamic> toJson() => {
        'title': title,
        'items': [
          for (final it in items) {'text': it.text, 'done': it.done},
        ],
      };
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

/// A link's card: what the page says about itself (Open Graph).
class LinkCard {
  const LinkCard({
    required this.url,
    this.title,
    this.description,
    this.image,
    this.site,
  });

  static LinkCard? fromJson(Object? json) {
    if (json is! Map) return null;
    String? read(String key) {
      final v = json[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final url = read('url');
    if (url == null) return null;
    return LinkCard(
      url: url,
      title: read('title'),
      description: read('description'),
      image: read('image'),
      site: read('site'),
    );
  }

  final String url;
  final String? title;
  final String? description;

  /// The page's picture, loaded from the site itself.
  final String? image;

  /// The site's name, or its address.
  final String? site;

  Map<String, dynamic> toJson() => {
        'url': url,
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (image != null) 'image': image,
        if (site != null) 'site': site,
      };
}

const _waveDigits = '0123456789abcdefghijklmnopqrstuv';

/// A waveform as the backend keeps it: one character per value 0–31.
String encodeWave(List<int> wave) => String.fromCharCodes(
    [for (final v in wave) _waveDigits.codeUnitAt(v.clamp(0, 31))]);

/// The waveform of [text] (see [encodeWave]); null when it isn't one.
List<int>? decodeWave(Object? text) {
  if (text is! String || text.isEmpty) return null;
  final wave = <int>[];
  for (final unit in text.codeUnits) {
    final v = _waveDigits.indexOf(String.fromCharCode(unit));
    if (v < 0) return null;
    wave.add(v);
  }
  return wave;
}
