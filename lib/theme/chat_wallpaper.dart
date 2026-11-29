import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/common/emoji_text.dart';

/// A chat's background pattern: its emoji scattered over the background
/// colour in different sizes and turns. [seed] fixes the layout, so the
/// same pattern comes back every time.
@immutable
class ChatWallpaper {
  const ChatWallpaper(this.emojis, this.seed);

  final List<String> emojis;
  final int seed;

  /// The ready patterns offered first.
  static const presets = [
    ChatWallpaper(['❤️', '💬', '✨', '🌸', '💌'], 11),
    ChatWallpaper(['🌿', '🍃', '🌼', '🐝', '🦋'], 23),
    ChatWallpaper(['🎮', '♟️', '🎬', '🎵', '🎲', '🍿'], 37),
  ];

  /// At most this many different emoji in one pattern.
  static const maxEmojis = 12;

  bool get isPreset => presets.contains(this);

  Map<String, dynamic> toJson() => {'e': emojis, 's': seed};

  static ChatWallpaper? fromJson(Object? json) {
    if (json is! Map) return null;
    final emojis = [for (final e in json['e'] as List? ?? const []) '$e'];
    if (emojis.isEmpty) return null;
    return ChatWallpaper(emojis, (json['s'] as num?)?.toInt() ?? 0);
  }

  @override
  bool operator ==(Object other) =>
      other is ChatWallpaper &&
      other.seed == seed &&
      other.emojis.length == emojis.length &&
      Iterable.generate(emojis.length)
          .every((i) => other.emojis[i] == emojis[i]);

  @override
  int get hashCode => Object.hash(seed, Object.hashAll(emojis));
}

/// Each chat's background pattern (chat → Chat colors), saved on the
/// device. A chat without one shows the plain background colour.
class ChatWallpaperStore extends ValueNotifier<Map<String, ChatWallpaper>> {
  ChatWallpaperStore._() : super(const {});

  static final instance = ChatWallpaperStore._();

  static const _key = 'chat_wallpapers';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      value = {
        for (final e in json.entries)
          if (ChatWallpaper.fromJson(e.value) case final w?) e.key: w,
      };
    } catch (e) {
      debugPrint('Chat wallpapers: could not load: $e');
    }
  }

  ChatWallpaper? of(String chat) => value[chat.toUpperCase()];

  /// Sets [chat]'s pattern; null takes it away.
  Future<void> set(String chat, ChatWallpaper? wallpaper) async {
    final code = chat.toUpperCase();
    final next = {...value};
    if (wallpaper == null) {
      next.remove(code);
    } else {
      next[code] = wallpaper;
    }
    value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key,
        jsonEncode({for (final e in value.entries) e.key: e.value.toJson()}));
  }
}

/// [chat]'s pattern filling the space behind the messages; nothing when
/// the chat has none.
class ChatWallpaperView extends StatelessWidget {
  const ChatWallpaperView({super.key, required this.chatCode});

  final String chatCode;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ChatWallpaperStore.instance,
      builder: (context, _, __) {
        final wallpaper = ChatWallpaperStore.instance.of(chatCode);
        if (wallpaper == null) return const SizedBox.shrink();
        return IgnorePointer(
          // Drawn once and kept while the messages scroll over it.
          child: RepaintBoundary(
            child: CustomPaint(
              painter: WallpaperPainter(wallpaper),
              size: Size.infinite,
            ),
          ),
        );
      },
    );
  }
}

/// Scatters a pattern's emoji: one per cell of a staggered grid, moved a
/// little inside it, of a random size and turn, some cells left empty.
/// Each cell draws from its own random numbers, so a change of size
/// (the keyboard) only shows or hides cells and never reshuffles them.
class WallpaperPainter extends CustomPainter {
  const WallpaperPainter(this.wallpaper, {this.scale = 1, this.opacity = 0.2});

  final ChatWallpaper wallpaper;

  /// 1 in the chat; smaller for the circles in the picker.
  final double scale;

  /// How strongly the emoji show over the background.
  final double opacity;

  static const _cell = 58.0;

  @override
  void paint(Canvas canvas, Size size) {
    final emojis = wallpaper.emojis;
    if (emojis.isEmpty || size.isEmpty) return;
    final cell = _cell * scale;
    final painters = <String, TextPainter>{};
    final rect = Offset.zero & size;

    canvas.save();
    canvas.clipRect(rect);
    canvas.saveLayer(
        rect, Paint()..color = Colors.black.withValues(alpha: opacity));
    final rows = (size.height / cell).ceil() + 1;
    final cols = (size.width / cell).ceil() + 1;
    for (var row = -1; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        final r = math.Random(
            wallpaper.seed * 1000003 + (row + 7) * 7919 + (col + 7) * 104729);
        if (r.nextDouble() < 0.12) continue; // room to breathe
        final emoji = emojis[r.nextInt(emojis.length)];
        // Mostly small, now and then a big one.
        final big = r.nextDouble() < 0.15;
        final fontSize =
            (big ? 30 + r.nextDouble() * 10 : 15 + r.nextDouble() * 13);
        final px = fontSize.roundToDouble() * scale;
        final tp = painters.putIfAbsent(
          '$emoji@$px',
          () => TextPainter(
            text: TextSpan(
              text: emoji,
              style: TextStyle(fontFamily: emojiFontFamily, fontSize: px),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
        );
        final stagger = row.isOdd ? cell / 2 : 0.0;
        final x = col * cell +
            stagger +
            cell / 2 +
            (r.nextDouble() - 0.5) * cell * 0.35;
        final y = row * cell + cell / 2 + (r.nextDouble() - 0.5) * cell * 0.35;
        final angle = (r.nextDouble() - 0.5) * math.pi * 0.45;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(angle);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }
    canvas.restore();
    canvas.restore();
    for (final tp in painters.values) {
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(WallpaperPainter old) =>
      old.wallpaper != wallpaper ||
      old.scale != scale ||
      old.opacity != opacity;
}
