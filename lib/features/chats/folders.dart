import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/api/local_cache.dart';
import 'package:sinai/features/chats/models/chat_summary.dart';

/// A folder of chats the user made: a chat moved into it leaves the main
/// list. Each user files chats for themselves, one folder per chat.
class ChatFolder {
  const ChatFolder({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  factory ChatFolder.fromJson(Map<String, dynamic> json) => ChatFolder(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        color: Color(int.parse('FF${json['color']}', radix: 16)),
      );

  final String id;
  final String name;

  /// A key of [folderIcons].
  final String icon;
  final Color color;

  IconData get iconData => folderIcons[icon] ?? Icons.folder_rounded;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': colorHex(color),
      };

  static String colorHex(Color c) =>
      (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
}

/// The icons a folder can have, by the key the backend keeps. Each one a
/// `const` so release builds keep its glyph.
const folderIcons = <String, IconData>{
  'work': Icons.work_rounded,
  'home': Icons.home_rounded,
  'family': Icons.family_restroom_rounded,
  'favorite': Icons.favorite_rounded,
  'star': Icons.star_rounded,
  'group': Icons.groups_rounded,
  'person': Icons.person_rounded,
  'chat': Icons.forum_rounded,
  'school': Icons.school_rounded,
  'book': Icons.menu_book_rounded,
  'idea': Icons.lightbulb_rounded,
  'code': Icons.code_rounded,
  'computer': Icons.computer_rounded,
  'phone': Icons.phone_iphone_rounded,
  'building': Icons.apartment_rounded,
  'build': Icons.build_rounded,
  'money': Icons.payments_rounded,
  'savings': Icons.savings_rounded,
  'shopping': Icons.shopping_cart_rounded,
  'gift': Icons.card_giftcard_rounded,
  'celebration': Icons.celebration_rounded,
  'food': Icons.restaurant_rounded,
  'coffee': Icons.local_cafe_rounded,
  'travel': Icons.flight_rounded,
  'beach': Icons.beach_access_rounded,
  'car': Icons.directions_car_rounded,
  'sports': Icons.sports_soccer_rounded,
  'fitness': Icons.fitness_center_rounded,
  'games': Icons.sports_esports_rounded,
  'music': Icons.music_note_rounded,
  'movie': Icons.movie_rounded,
  'camera': Icons.photo_camera_rounded,
  'art': Icons.palette_rounded,
  'child': Icons.child_care_rounded,
  'pets': Icons.pets_rounded,
  'health': Icons.local_hospital_rounded,
  'nature': Icons.park_rounded,
  'sun': Icons.wb_sunny_rounded,
  'moon': Icons.nightlight_round,
  'fire': Icons.local_fire_department_rounded,
  'bolt': Icons.bolt_rounded,
  'rocket': Icons.rocket_launch_rounded,
  'flag': Icons.flag_rounded,
  'bookmark': Icons.bookmark_rounded,
  'lock': Icons.lock_rounded,
};

/// The colors a folder's icon can have.
const folderColors = <Color>[
  Color(0xFF0ABAB5),
  Color(0xFF2F8CE0),
  Color(0xFF7C4DFF),
  Color(0xFFBA68C8),
  Color(0xFFF06292),
  Color(0xFFE53935),
  Color(0xFFFF8A65),
  Color(0xFFE1B866),
  Color(0xFF81C784),
  Color(0xFF2FB463),
  Color(0xFF8D5524),
  Color(0xFF5B6270),
];

/// The user's folders, kept in step with the backend and with the
/// user's other phones (live `folders.updated`). Moves of chats show at
/// once: they lie over the chats list until it is read again.
class FolderStore {
  FolderStore._();

  static final instance = FolderStore._();

  final ApiClient _api = ApiClient.instance;

  /// In the user's order.
  final folders = ValueNotifier<List<ChatFolder>>(const []);

  /// Chats moved here and not yet seen so in a fresh list: code → folder
  /// id ('' for the main list).
  final moved = ValueNotifier<Map<String, String>>(const {});

  static const _cache = 'folders';
  StreamSubscription<LiveEvent>? _live;

  /// Reads the folders (the cached ones first) and follows changes;
  /// another account signed in starts from nothing.
  void start() {
    final user = _api.userId;
    if (user != _user) {
      _user = user;
      folders.value = const [];
      moved.value = const {};
      LocalCache.instance.read(_cache).then((list) {
        if (list is List && folders.value.isEmpty && _user == user) {
          folders.value = _parse(list);
        }
      });
    }
    _live ??= LiveSocket.instance.events.listen((e) {
      if (e.type == 'folders.updated') load();
    });
    load();
  }

  String? _user;

  List<ChatFolder> _parse(List list) => [
        for (final raw in list)
          if (raw is Map<String, dynamic>) ChatFolder.fromJson(raw),
      ];

  Future<void> load() async {
    try {
      final list = await _api.get('/v1/folders') as List;
      folders.value = _parse(list);
      unawaited(LocalCache.instance.write(_cache, list));
    } catch (_) {
      // Kept as they were; the next change or start tries again.
    }
  }

  ChatFolder? byId(String? id) {
    if (id == null) return null;
    for (final f in folders.value) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// The folder [chat] is in now (with the user's own moves laid over),
  /// or null for the main list. A folder deleted meanwhile is the main
  /// list too.
  String? folderOf(ChatSummary chat) {
    final over = moved.value[chat.code.toUpperCase()];
    final id = over == null ? chat.folder : (over.isEmpty ? null : over);
    return byId(id)?.id;
  }

  /// A fresh chats list came: the moves it shows need no laying over.
  void seen(List<ChatSummary> chats) {
    if (moved.value.isEmpty) return;
    final left = {...moved.value};
    for (final c in chats) {
      final over = left[c.code.toUpperCase()];
      if (over != null && (c.folder ?? '') == over) {
        left.remove(c.code.toUpperCase());
      }
    }
    if (left.length != moved.value.length) moved.value = left;
  }

  void _move(Iterable<String> codes, String? folder) {
    moved.value = {
      ...moved.value,
      for (final c in codes) c.toUpperCase(): folder ?? '',
    };
  }

  Future<ChatFolder> create(ChatFolder f, List<String> chats) async {
    final json = await _api.post('/v1/folders', {
      'name': f.name,
      'icon': f.icon,
      'color': ChatFolder.colorHex(f.color),
      'chats': chats,
    }) as Map<String, dynamic>;
    final made = ChatFolder.fromJson(json);
    folders.value = [...folders.value, made];
    _move(chats, made.id);
    return made;
  }

  /// Saves [f]'s look, and moves chats in ([add]) and out ([remove]).
  Future<void> update(
    ChatFolder f, {
    List<String> add = const [],
    List<String> remove = const [],
  }) async {
    folders.value = [
      for (final old in folders.value) old.id == f.id ? f : old,
    ];
    _move(add, f.id);
    _move(remove, null);
    await _api.patch('/v1/folders/${f.id}', {
      'name': f.name,
      'icon': f.icon,
      'color': ChatFolder.colorHex(f.color),
    });
    await Future.wait([
      for (final c in add) _put(c, f.id),
      for (final c in remove) _put(c, null),
    ]);
  }

  Future<void> delete(ChatFolder f) async {
    folders.value = [
      for (final old in folders.value)
        if (old.id != f.id) old,
    ];
    await _api.delete('/v1/folders/${f.id}');
  }

  Future<void> order(List<String> ids) async {
    final byId = {for (final f in folders.value) f.id: f};
    folders.value = [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    await _api.put('/v1/folders/order', {'ids': ids});
  }

  /// Moves a chat into [folder], or back to the main list when null.
  Future<void> move(String code, String? folder) async {
    _move([code], folder);
    await _put(code, folder);
  }

  Future<void> _put(String code, String? folder) =>
      _api.put('/v1/chats/${code.toUpperCase()}/folder', {'folder': folder});
}
