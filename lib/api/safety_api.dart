import 'package:flutter/foundation.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';

/// Someone the user has blocked.
class BlockedUser {
  const BlockedUser({required this.id, required this.name, this.photoUrl});

  factory BlockedUser.fromJson(Map<String, dynamic> json) => BlockedUser(
        id: json['userId'] as String,
        name: ((json['name'] as String?) ?? '').trim(),
        photoUrl: ChatsApi.fileUrl(json['photoUrl']),
      );

  final String id;
  final String name;
  final String? photoUrl;
}

/// Why something is reported; the backend's names for them.
enum ReportReason {
  spam,
  harassment,
  hate,
  sexual,
  violence,
  selfHarm,
  illegal,
  other
}

extension on ReportReason {
  String get wire => this == ReportReason.selfHarm ? 'self_harm' : name;
}

/// Blocking people and reporting messages or people. A blocked person's
/// messages, pushes and calls no longer reach the user (the backend
/// filters them); they are not told.
class SafetyApi {
  SafetyApi([ApiClient? client]) : _api = client ?? ApiClient.instance;

  static final instance = SafetyApi();

  final ApiClient _api;

  /// Ids of the people the user has blocked, once [load] has run.
  final blockedIds = ValueNotifier<Set<String>>(const {});

  /// The blocked people, newest first; also refreshes [blockedIds].
  Future<List<BlockedUser>> load() async {
    final list = [
      for (final raw in await _api.get('/v1/blocks') as List)
        BlockedUser.fromJson(raw as Map<String, dynamic>),
    ];
    blockedIds.value = {for (final b in list) b.id};
    return list;
  }

  Future<void> block(String userId) async {
    await _api.put('/v1/blocks/$userId', const {});
    blockedIds.value = {...blockedIds.value, userId};
  }

  Future<void> unblock(String userId) async {
    await _api.delete('/v1/blocks/$userId');
    blockedIds.value = {...blockedIds.value}..remove(userId);
  }

  /// Reports a message (with [messageId]) or a person ([userId]) seen in
  /// the chat [chatCode].
  Future<void> report({
    required String chatCode,
    String? messageId,
    String? userId,
    required ReportReason reason,
    String note = '',
  }) =>
      _api.post('/v1/reports', {
        'chatCode': chatCode,
        if (messageId != null) 'messageId': messageId,
        if (userId != null) 'userId': userId,
        'reason': reason.wire,
        'note': note,
      });
}
