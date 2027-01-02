import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/api_config.dart';
import 'package:sinai/api/local_cache.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/features/chats/models/chat_summary.dart';
import 'package:sinai/l10n/l10n.dart';

/// Someone found by their personal code.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.code,
    this.photoUrl,
    this.about = '',
  });

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        name: ((json['name'] as String?) ?? '').trim(),
        code: json['code'] as String,
        photoUrl: ChatsApi.fileUrl(json['photoUrl']),
        about: ((json['about'] as String?) ?? '').trim(),
      );

  final String id;
  final String name;
  final String code;
  final String? photoUrl;

  /// A few words they wrote about themselves; '' when none.
  final String about;
}

/// A group chat the user shares with someone, listed on their profile.
class CommonGroup {
  const CommonGroup({
    required this.code,
    required this.name,
    this.photoUrl,
    this.members = 0,
  });

  factory CommonGroup.fromJson(Map<String, dynamic> json) => CommonGroup(
        code: json['code'] as String,
        name: ((json['name'] as String?) ?? '').trim(),
        photoUrl: ChatsApi.fileUrl(json['photoUrl']),
        members: (json['members'] as num?)?.toInt() ?? 0,
      );

  final String code;
  final String name;
  final String? photoUrl;
  final int members;
}

/// What the user shares with someone: the groups they are both in and
/// their one-to-one chat, if there is one the user is in.
class Together {
  const Together({this.groups = const [], this.direct});

  factory Together.fromJson(Map<String, dynamic> json) => Together(
        groups: [
          for (final g in (json['groups'] as List?) ?? const [])
            CommonGroup.fromJson(g as Map<String, dynamic>),
        ],
        direct: json['direct'] as String?,
      );

  final List<CommonGroup> groups;
  final String? direct;
}

/// Chats and messages on the backend, turned into the app's models.
class ChatsApi {
  ChatsApi([ApiClient? client]) : _api = client ?? ApiClient.instance;

  static final instance = ChatsApi();

  final ApiClient _api;

  static String _chat(String code) => '/v1/chats/${code.toUpperCase()}';

  // Chats

  Future<List<ChatSummary>> chats() async {
    final list = await _api.get('/v1/chats') as List;
    // Kept as the backend sent it, for the next start (see cachedChats).
    unawaited(LocalCache.instance.write(_chatsCache, list));
    return _summaries(list);
  }

  static const _chatsCache = 'chats';
  static String _messagesCache(String code) => 'messages_${code.toUpperCase()}';

  List<ChatSummary> _summaries(List list) {
    final me = _api.userId;
    return [
      for (final raw in list) _summary(raw as Map<String, dynamic>, me),
    ];
  }

  /// The chats list as last loaded; null when there is none on this phone.
  Future<List<ChatSummary>?> cachedChats() async {
    final list = await LocalCache.instance.read(_chatsCache);
    if (list is! List) return null;
    try {
      return _summaries(list);
    } catch (_) {
      return null;
    }
  }

  /// Takes a chat out of the cached list at once (deleted or left), so it
  /// doesn't come back on the next start before the backend has heard.
  Future<void> forgetCachedChat(String code) async {
    final list = await LocalCache.instance.read(_chatsCache);
    if (list is List) {
      await LocalCache.instance.write(_chatsCache, [
        for (final c in list)
          if (c is Map && c['code'] != code.toUpperCase()) c,
      ]);
    }
    await LocalCache.instance.remove(_messagesCache(code));
  }

  /// A chat's newest messages as last shown, oldest first.
  Future<List<ChatMessage>?> cachedMessages(String code) async {
    final list = await LocalCache.instance.read(_messagesCache(code));
    if (list is! List) return null;
    try {
      return [for (final raw in list) message(raw as Map<String, dynamic>)];
    } catch (_) {
      return null;
    }
  }

  /// Keeps up to the newest [keep] of [messages] for the next opening.
  Future<void> cacheMessages(
    String code,
    List<ChatMessage> messages, {
    int keep = 60,
  }) {
    final sent = [
      for (final m in messages)
        if (!m.isLocal) m
    ];
    final newest = sent.length > keep ? sent.sublist(sent.length - keep) : sent;
    return LocalCache.instance.write(
      _messagesCache(code),
      [for (final m in newest) m.toJson()],
    );
  }

  /// Chats open on screen now: their own bloc keeps their cache, so
  /// [prefetchUnread] leaves them alone.
  static final openChats = <String>{};

  /// Each chat's last activity already fetched by [prefetchUnread], so a
  /// list reload doesn't fetch the same again.
  static final _prefetched = <String, DateTime?>{};

  /// Brings the cache of chats with unread messages up to date, a few at a
  /// time, so opening one shows the new messages at once instead of the
  /// old ones and then, a moment later, the new.
  Future<void> prefetchUnread(List<ChatSummary> chats, {int most = 8}) async {
    final todo = [
      for (final c in chats)
        if (c.hasUnread &&
            !openChats.contains(c.code) &&
            (!_prefetched.containsKey(c.code) ||
                _prefetched[c.code] != c.lastActivityAt))
          c,
    ]..sort((a, b) => (b.lastActivityAt ?? DateTime(0))
        .compareTo(a.lastActivityAt ?? DateTime(0)));
    final chosen = todo.take(most).toList();
    for (final c in chosen) {
      _prefetched[c.code] = c.lastActivityAt;
    }
    // Two at a time: quick, without crowding the requests of the screen.
    for (var i = 0; i < chosen.length; i += 2) {
      await Future.wait([
        for (final c in chosen.skip(i).take(2)) _prefetch(c.code),
      ]);
    }
  }

  Future<void> _prefetch(String code) async {
    try {
      final latest = await messages(code, limit: 30);
      if (openChats.contains(code) || latest.isEmpty) return;
      final cached = await cachedMessages(code) ?? const <ChatMessage>[];
      if (openChats.contains(code)) return;
      // The cached ones are kept only when they reach the new page; with
      // a gap between, the page alone, as the chat itself would show.
      final oldestNew = latest.first.createdAt;
      final newestOld = cached.lastOrNull?.createdAt;
      final joins = oldestNew != null &&
          newestOld != null &&
          !newestOld.isBefore(oldestNew);
      final ids = {for (final m in latest) m.id};
      await cacheMessages(code, [
        if (joins)
          for (final m in cached)
            if (!ids.contains(m.id) &&
                m.createdAt != null &&
                m.createdAt!.isBefore(oldestNew))
              m,
        ...latest,
      ]);
    } catch (e) {
      // Tried again on the next list load.
      _prefetched.remove(code);
      debugPrint('Prefetching $code failed: $e');
    }
  }

  /// Lays messages that came in pushes (`data.message`, JSON as from
  /// /messages) into [code]'s cache, so the chat opened from the
  /// notification shows them at once; its newest page replaces them a
  /// moment later as usual. Never throws.
  Future<void> addToCache(String code, Iterable<String> raws) async {
    try {
      final added = <ChatMessage>[];
      for (final raw in raws) {
        final json = jsonDecode(raw);
        if (json is Map<String, dynamic>) added.add(message(json));
      }
      if (added.isEmpty) return;
      final ids = {for (final m in added) m.id};
      final cached = await cachedMessages(code) ?? const <ChatMessage>[];
      final all = [
        for (final m in cached)
          if (!ids.contains(m.id)) m,
        ...added,
      ]..sort((a, b) =>
          (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));
      await cacheMessages(code, all);
    } catch (e) {
      debugPrint('Could not keep the pushed messages: $e');
    }
  }

  /// Creates a chat; returns its code. A [private] group is joined only
  /// by a request the owner or an admin accepts.
  Future<String> create(String name, {bool private = false}) async {
    final chat = await _api
        .post('/v1/chats', {'name': name, if (private) 'private': true}) as Map;
    return chat['code'] as String;
  }

  /// Asks to join the private group with this code; returns its preview
  /// as the user now sees it (`request: pending`). Throws [ApiException]
  /// 403 `declined` within a day of a decline.
  Future<Map<String, dynamic>> askToJoin(String code) async =>
      await _api.post('${_chat(code)}/requests') as Map<String, dynamic>;

  /// Takes the user's waiting request to join back.
  Future<void> cancelJoinRequest(String code) =>
      _api.delete('${_chat(code)}/requests/me');

  /// Owner and admins: who asks to join (`[{userId, name, photoUrl,
  /// createdAt}]`), oldest first.
  Future<List<Map<String, dynamic>>> joinRequests(String code) async => [
        for (final r in await _api.get('${_chat(code)}/requests') as List)
          Map<String, dynamic>.from(r as Map),
      ];

  /// Owner and admins: lets the asker in, or declines (they may ask again
  /// in a day).
  Future<void> answerJoinRequest(String code, String userId,
          {required bool accept}) =>
      _api.post(
          '${_chat(code)}/requests/$userId/${accept ? 'accept' : 'decline'}');

  /// Owner only: makes the group private or open again.
  Future<void> setPrivate(String code, bool private) =>
      _api.patch(_chat(code), {'private': private});

  Future<void> join(String code) => _api.post('${_chat(code)}/join');

  /// What the group with this code is, before joining: `{code, name,
  /// members, member, removed, photoUrl, private, request, askAgainAt}`
  /// (`request`: `pending`, `declined` or empty); throws [ApiException] 404 for a wrong
  /// code.
  Future<Map<String, dynamic>> groupPreview(String code) async =>
      await _api.get('${_chat(code)}/preview') as Map<String, dynamic>;

  /// Owner only: who was removed from the chat (`[{userId, name,
  /// photoUrl, removedAt}]`); they can't join again by the code.
  Future<List<Map<String, dynamic>>> removedMembers(String code) async => [
        for (final r in await _api.get('${_chat(code)}/bans') as List)
          Map<String, dynamic>.from(r as Map),
      ];

  /// Owner only: lets someone removed join again by the code.
  Future<void> letBack(String code, String userId) =>
      _api.delete('${_chat(code)}/bans/$userId');

  /// The person with this personal code; throws [ApiException] 404 when
  /// there is no one.
  Future<Person> person(String code) async => Person.fromJson(await _api
          .get('/v1/users/${Uri.encodeComponent(code.trim().toUpperCase())}')
      as Map<String, dynamic>);

  /// Someone's profile by their user id (opened from a chat).
  Future<Person> personById(String id) async =>
      Person.fromJson(await _api.get('/v1/people/${Uri.encodeComponent(id)}')
          as Map<String, dynamic>);

  /// The groups and the direct chat the user shares with person [id].
  Future<Together> together(String id) async => Together.fromJson(
      await _api.get('/v1/people/${Uri.encodeComponent(id)}/chats')
          as Map<String, dynamic>);

  /// Opens the one-to-one chat with the person with this personal code
  /// (making it the first time); returns its code.
  Future<String> openDirect(String personCode) async {
    final chat = await _api.post('/v1/chats/direct', {'code': personCode})
        as Map<String, dynamic>;
    return chat['code'] as String;
  }

  /// The chat with its members and their read marks.
  Future<Map<String, dynamic>> chat(String code) async =>
      await _api.get(_chat(code)) as Map<String, dynamic>;

  /// Owners delete the chat for everyone; others leave it.
  Future<void> deleteOrLeave(String code, {required bool isOwner}) => isOwner
      ? _api.delete(_chat(code))
      : _api.delete('${_chat(code)}/members/me');

  Future<void> markRead(String code) => _api.post('${_chat(code)}/read');

  /// Owner only.
  Future<void> rename(String code, String name) =>
      _api.patch(_chat(code), {'name': name});

  /// Owner only: uploads [bytes] and makes them the chat's picture.
  Future<void> setPhoto(
      String code, Uint8List bytes, String contentType) async {
    final key = await upload(code,
        kind: 'avatar', contentType: contentType, bytes: bytes);
    await _api.patch(_chat(code), {'photoUrl': key});
  }

  /// Owner and admins: takes a member out of the chat.
  Future<void> removeMember(String code, String userId) =>
      _api.delete('${_chat(code)}/members/$userId');

  /// Owner only: makes a member an admin of the group, or no longer one.
  Future<void> setAdmin(String code, String userId, bool admin) => admin
      ? _api.put('${_chat(code)}/admins/$userId', const {})
      : _api.delete('${_chat(code)}/admins/$userId');

  /// Owner and admins: the group's description.
  Future<void> setDescription(String code, String description) =>
      _api.patch(_chat(code), {'description': description});

  /// Turns the chat's notifications off for the user until [until], or
  /// for good when it is null.
  Future<void> mute(String code, {DateTime? until}) =>
      _api.put('${_chat(code)}/mute', {
        if (until == null) 'forever': true,
        if (until != null) 'until': until.millisecondsSinceEpoch,
      });

  /// Turns the chat's notifications back on.
  Future<void> unmute(String code) => _api.delete('${_chat(code)}/mute');

  /// Pins the chat to the top of the user's list (up to 5), or unpins it.
  Future<void> setPinned(String code, bool pinned) => pinned
      ? _api.put('${_chat(code)}/pinned', const {})
      : _api.delete('${_chat(code)}/pinned');

  /// Hides the chat from the user's list behind [key] (the hash of their
  /// secret word), or shows it again when [key] is null.
  Future<void> setHidden(String code, String? key) => key != null
      ? _api.put('${_chat(code)}/hidden', {'key': key})
      : _api.delete('${_chat(code)}/hidden');

  // Messages

  /// Up to [limit] messages older than [before] (newest ones if null),
  /// oldest first.
  Future<List<ChatMessage>> messages(
    String code, {
    String? before,
    int limit = 30,
  }) async {
    final list = await _api.get('${_chat(code)}/messages', {
      'limit': '$limit',
      if (before != null) 'before': before,
    }) as List;
    return [
      for (final raw in list.reversed) message(raw as Map<String, dynamic>),
    ];
  }

  Future<ChatMessage> send(
    String code, {
    String text = '',
    String? replyTo,
    String? imageKey,
    int? imageWidth,
    int? imageHeight,
    String? audioKey,
    int? audioMs,
    String? forwardedFrom,
    String? clientId,
    List<int>? audioWave,
    List<String>? mentions,
  }) async =>
      message(await _api.post('${_chat(code)}/messages', {
        'text': text,
        // The app's own id: sending it again returns the same message.
        if (clientId != null) 'clientId': clientId,
        if (replyTo != null) 'replyTo': replyTo,
        if (imageKey != null) 'imageUrl': imageKey,
        if (imageWidth != null) 'imageWidth': imageWidth,
        if (imageHeight != null) 'imageHeight': imageHeight,
        if (audioKey != null) 'audioUrl': audioKey,
        if (audioMs != null) 'audioMs': audioMs,
        if (forwardedFrom != null) 'forwardedFrom': forwardedFrom,
        if (audioWave != null && audioWave.isNotEmpty)
          'audioWave': encodeWave(audioWave),
        // Notified even with the chat muted.
        if (mentions != null && mentions.isNotEmpty) 'mentions': mentions,
      }) as Map<String, dynamic>);

  /// The chat's photos (`image`) or voice messages (`voice`), newest
  /// first.
  Future<List<ChatMessage>> media(String code, String kind) async {
    final list = await _api
        .get('${_chat(code)}/media', {'kind': kind, 'limit': '300'}) as List;
    return [for (final raw in list) message(raw as Map<String, dynamic>)];
  }

  /// The chat's photos, newest first.
  Future<List<String>> photoUrls(String code) async => [
        for (final m in await media(code, 'image'))
          if (m.isImage) m.imageUrl!,
      ];

  /// Messages whose text contains [query], newest first.
  Future<List<ChatMessage>> search(String code, String query) async {
    final list = await _api.get(
        '${_chat(code)}/messages/search', {'q': query, 'limit': '100'}) as List;
    return [for (final raw in list) message(raw as Map<String, dynamic>)];
  }

  /// Copies a message of [fromChat] into [toChat], its file included.
  Future<void> forward({
    required String fromChat,
    required String messageId,
    required String toChat,
  }) =>
      _api.post('${_chat(toChat)}/forward', {
        'chat': fromChat.toUpperCase(),
        'messageId': messageId,
      });

  Future<void> edit(String code, String id, String text) =>
      _api.patch('${_chat(code)}/messages/$id', {'text': text});

  /// Pins message [id] in the chat for everyone.
  Future<void> pin(String code, String id) =>
      _api.put('${_chat(code)}/pins/$id', const {});

  /// Takes message [id] off the chat's pinned ones.
  Future<void> unpin(String code, String id) =>
      _api.delete('${_chat(code)}/pins/$id');

  /// Deletes message [id] for everyone, or with [forMe] only for the
  /// user.
  Future<void> deleteMessage(String code, String id, {bool forMe = false}) =>
      _api.delete('${_chat(code)}/messages/$id', forMe ? {'for': 'me'} : null);

  /// Sets the user's reaction, or clears it when [emoji] is null.
  Future<void> react(String code, String id, String? emoji) => emoji == null
      ? _api.delete('${_chat(code)}/messages/$id/reaction')
      : _api.put('${_chat(code)}/messages/$id/reaction', {'emoji': emoji});

  /// Uploads a photo, voice message or chat picture straight to storage
  /// and returns its key, to send in a message or set as the chat photo.
  Future<String> upload(
    String code, {
    required String kind,
    required String contentType,
    required Uint8List bytes,
  }) async {
    final upload = await _api.post('${_chat(code)}/uploads', {
      'kind': kind,
      'contentType': contentType,
      // Signed into the upload URL: storage refuses any other size.
      'size': bytes.length,
    }) as Map;
    final response = await http.put(
      Uri.parse(upload['uploadUrl'] as String),
      headers: {'Content-Type': contentType},
      body: bytes,
    );
    if (response.statusCode >= 300) {
      throw ApiException(response.statusCode, 'upload', 'Upload failed');
    }
    return upload['key'] as String;
  }

  // Models

  /// A stored file's address as the app loads it.
  static String? fileUrl(Object? path) {
    if (path is! String || path.isEmpty) return null;
    return path.startsWith('http') ? path : '${ApiConfig.baseUrl}$path';
  }

  static ChatMessage message(Map<String, dynamic> m) {
    final reply = m['replyTo'];
    return ChatMessage(
      id: m['id'] as String,
      text: (m['text'] as String?) ?? '',
      senderId: (m['senderId'] as String?) ?? '',
      senderName: (m['senderName'] as String?) ?? 'Guest',
      createdAt: DateTime.tryParse('${m['createdAt']}')?.toLocal(),
      imageUrl: fileUrl(m['imageUrl']),
      imageWidth: (m['imageWidth'] as num?)?.toInt(),
      imageHeight: (m['imageHeight'] as num?)?.toInt(),
      audioUrl: fileUrl(m['audioUrl']),
      audioDurationMs: (m['audioMs'] as num?)?.toInt(),
      reactions: {
        if (m['reactions'] case final Map reactions)
          for (final e in reactions.entries) e.key as String: '${e.value}',
      },
      replyTo: reply is Map
          ? ReplyPreview(
              messageId: reply['id'] as String,
              senderName: (reply['senderName'] as String?) ?? '',
              text: preview(reply['text'] as String?, reply['kind'] as String?),
            )
          : null,
      isEdited: m['editedAt'] != null,
      forwardedFrom: m['forwardedFrom'] as String?,
      clientId: m['clientId'] as String?,
      call: CallRecord.fromJson(m['call']),
      poll: MessagePoll.fromJson(m['poll']),
      todo: MessageTodo.fromJson(m['todo']),
      blot:
          m['blot'] is Map ? Map<String, dynamic>.from(m['blot'] as Map) : null,
      file: switch (fileUrl(m['fileUrl'])) {
        final url? => MessageFile(
            url: url,
            name: (m['fileName'] as String?) ?? 'file.pdf',
            size: (m['fileSize'] as num?)?.toInt(),
          ),
        null => null,
      },
      linkPreview: LinkCard.fromJson(m['linkPreview']),
      audioWave: decodeWave(m['audioWave']),
    );
  }

  /// The text shown for a message: its own, else what it is (photo,
  /// voice, call) in the current language.
  static String preview(String? text, String? kind) {
    if (text != null && text.isNotEmpty) return text;
    return switch (kind) {
      'image' => l10n.photo,
      'voice' => l10n.voiceMessage,
      'call' => l10n.call,
      'poll' => l10n.poll,
      'todo' => l10n.todoList,
      'file' => l10n.fileMessage,
      'blot' => l10n.blotTitle,
      _ => '',
    };
  }

  static ChatSummary _summary(Map<String, dynamic> c, String? me) {
    final last = c['lastMessage'] as Map<String, dynamic>?;
    final direct = c['direct'] == true;
    final peer = c['peer'] as Map<String, dynamic>?;
    // A direct chat is called after the other person.
    final rawName = direct ? (peer?['name']) : c['name'];
    final name = ((rawName as String?) ?? '').trim();
    final unread = (c['unread'] as num?)?.toInt() ?? 0;
    final lastAt = DateTime.tryParse('${last?['createdAt']}')?.toLocal();
    return ChatSummary(
      code: c['code'] as String,
      name: name.isEmpty ? null : name,
      isOwner: c['ownerId'] == me,
      photoUrl: fileUrl(direct ? (peer?['photoUrl']) : c['photoUrl']),
      direct: direct,
      lastMessage: last == null ? null : (last['text'] as String?) ?? '',
      lastKind: last?['kind'] as String?,
      lastSenderId: last?['senderId'] as String?,
      lastSenderName: last?['senderName'] as String?,
      lastActivityAt:
          lastAt ?? DateTime.tryParse('${c['createdAt']}')?.toLocal(),
      hasUnread: unread > 0,
      unreadCount: unread,
      turnGame: ChatGames.waitsOnMe(c) ? ChatGames.playing(c) : null,
      // The list sends `watch` from backend builds of 2026-11-30 on.
      watching: WatchState.fromChat(c) != null,
      folder: c['folder'] as String?,
      pinned: c['pinnedAt'] != null,
      mutedUntil: DateTime.tryParse('${c['mutedUntil']}')?.toLocal(),
      requests: (c['requests'] as num?)?.toInt() ?? 0,
      hiddenKey: c['hiddenKey'] as String?,
    );
  }
}
