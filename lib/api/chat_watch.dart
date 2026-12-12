import 'dart:async';

import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/api/live_socket.dart';

/// A chat as the info sheet and the chat header show it, kept current by
/// the live socket: renames, new photos, members coming and going, and
/// members going online or offline.
///
/// Shaped like the Firebase chat document (`name`, `ownerId`, `photoUrl`,
/// `participantIds`, `game`) so screens read it the same way, plus
/// `members`: user id → `{name, online, lastSeen}`.
Stream<Map<String, dynamic>?> watchChat(String code) {
  final api = ApiClient.instance;
  final chat = code.toUpperCase();
  late StreamController<Map<String, dynamic>?> out;
  StreamSubscription<LiveEvent>? live;
  Map<String, dynamic>? current;

  /// [mine]: the reader's own settings (mute, pin) come with it; the
  /// chat's updates for everyone leave them out, so the last ones stay.
  void show(Map<String, dynamic> raw, {bool mine = true}) {
    final before = current;
    current = _shape(raw);
    if (!mine && before != null) {
      current!['mutedUntil'] = before['mutedUntil'];
      current!['pinnedAt'] = before['pinnedAt'];
      current!['hiddenKey'] = before['hiddenKey'];
    }
    if (!out.isClosed) out.add(current);
  }

  Future<void> load() async {
    try {
      show(await api.get('/v1/chats/$chat') as Map<String, dynamic>);
    } on ApiException catch (e) {
      // Removed from the chat, or it was deleted.
      if (e.isNotFound && !out.isClosed) out.add(null);
    } catch (_) {
      // Keeps what it has; the next event or reconnect tries again.
    }
  }

  out = StreamController<Map<String, dynamic>?>(
    onListen: () {
      load();
      live = LiveSocket.instance.events.listen((e) {
        if (e.type == LiveEvent.reconnected) {
          load();
        } else if (e.type == 'chat.updated' && e.chat == chat) {
          show(e.data as Map<String, dynamic>, mine: false);
        } else if (e.type == 'chat.mine' && e.chat == chat && current != null) {
          final data = e.data as Map<String, dynamic>;
          current!['mutedUntil'] = _time(data['mutedUntil']);
          current!['pinnedAt'] = _time(data['pinnedAt']);
          current!['hiddenKey'] = data['hiddenKey'] as String?;
          out.add(current);
        } else if ((e.type == 'chat.removed' || e.type == 'chat.deleted') &&
            e.chat == chat) {
          out.add(null);
        } else if (e.type == 'presence' && current != null) {
          _presence(current!, e.data as Map<String, dynamic>);
          out.add(current);
        }
      });
    },
    onCancel: () => live?.cancel(),
  );
  return out.stream;
}

Map<String, dynamic> _shape(Map<String, dynamic> raw) {
  final members = <String, Map<String, dynamic>>{};
  for (final m in (raw['members'] as List? ?? const [])) {
    members[m['userId'] as String] = {
      'name': ((m['name'] as String?) ?? '').trim(),
      'photoUrl': ChatsApi.fileUrl(m['photoUrl']),
      'online': m['online'] == true,
      'lastSeen': DateTime.tryParse('${m['lastSeen']}')?.toLocal(),
      'admin': m['admin'] == true,
    };
  }
  final direct = raw['direct'] == true;
  final peer = direct ? _peer(members) : null;
  return {
    // A direct chat has no name of its own: it is the other person's.
    'name': direct ? (peer?['name']) : raw['name'],
    'direct': direct,
    'ownerId': raw['ownerId'],
    'photoUrl':
        direct ? (peer?['photoUrl']) : ChatsApi.fileUrl(raw['photoUrl']),
    'game': raw['game'],
    'watch': raw['watch'],
    'todo': raw['todo'],
    // {id, question, options, votes {userId: index}, by, at}, or null.
    'poll': raw['poll'],
    // {id, kind, label, at, by, firedAt?}, or null.
    'alarm': raw['alarm'],
    // [{id, text, kind, senderName, by}], newest pin first.
    'pinned': raw['pinned'],
    // The server's clock and ours when this arrived, to read the server's
    // clock later (see WatchState).
    'serverTime': raw['serverTime'],
    'receivedAt': DateTime.now().millisecondsSinceEpoch,
    'participantIds': members.keys.toList(),
    'members': members,
    'description': ((raw['description'] as String?) ?? '').trim(),
    // A private group: joined only by a request owner or admins accept.
    'private': raw['private'] == true,
    // How many ask to join (shown to owner and admins).
    'requests': (raw['requests'] as num?)?.toInt() ?? 0,
    // The reader's own: notifications off until (null: on), pinned when.
    'mutedUntil': _time(raw['mutedUntil']),
    'pinnedAt': _time(raw['pinnedAt']),
    // Hidden from the reader's list (the hash of their secret word).
    'hiddenKey': raw['hiddenKey'] as String?,
  };
}

DateTime? _time(Object? value) =>
    value == null ? null : DateTime.tryParse('$value')?.toLocal();

/// Whether [userId] may manage the chat as [chat] (from [watchChat])
/// says: its owner, or an admin of a group.
bool managesChat(Map<String, dynamic>? chat, String? userId) {
  if (chat == null || userId == null) return false;
  if (chat['ownerId'] == userId) return true;
  if (chat['direct'] == true) return false;
  final members = chat['members'] as Map<String, Map<String, dynamic>>?;
  return members?[userId]?['admin'] == true;
}

/// The other person in a direct chat; null when they left.
Map<String, dynamic>? _peer(Map<String, Map<String, dynamic>> members) {
  final me = currentUserId();
  for (final entry in members.entries) {
    if (entry.key != me) return entry.value;
  }
  return null;
}

/// Applies a member going online or offline.
void _presence(Map<String, dynamic> chat, Map<String, dynamic> data) {
  final member =
      (chat['members'] as Map<String, Map<String, dynamic>>)[data['userId']];
  if (member == null) return;
  member['online'] = data['online'] == true;
  final lastSeen = DateTime.tryParse('${data['lastSeen']}');
  if (lastSeen != null) member['lastSeen'] = lastSeen.toLocal();
}
