import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/doodle_paths.dart';

/// A chat's background pattern: its emoji scattered over the background
/// colour in different sizes and turns, or, for a ready one, line
/// drawings ([doodle], a set in `doodle_paths.dart`) packed close
/// together. [seed] fixes the layout, so the same pattern comes back
/// every time.
@immutable
class ChatWallpaper {
  const ChatWallpaper(this.emojis, this.seed, {this.doodle});

  final List<String> emojis;
  final int seed;
  final String? doodle;

  /// The ready patterns offered first: chatting, games, nature, food.
  static const presets = [
    ChatWallpaper([], 11, doodle: 'chat'),
    ChatWallpaper([], 23, doodle: 'games'),
    ChatWallpaper([], 37, doodle: 'nature'),
    ChatWallpaper([], 41, doodle: 'food'),
  ];

  /// The emoji patterns that were ready ones before; chats that had one
  /// go back to none.
  static const _retired = [
    ChatWallpaper(['❤️', '💬', '✨', '🌸', '💌'], 11),
    ChatWallpaper(['🌿', '🍃', '🌼', '🐝', '🦋'], 23),
    ChatWallpaper(['🎮', '♟️', '🎬', '🎵', '🎲', '🍿'], 37),
  ];

  /// What a chat shows until its pattern is picked: the first ready one.
  static const fallback = ChatWallpaper([], 11, doodle: 'chat');

  /// At most this many different emoji in one pattern.
  static const maxEmojis = 12;

  bool get isPreset => presets.contains(this);

  Map<String, dynamic> toJson() =>
      {'e': emojis, 's': seed, if (doodle != null) 'd': doodle};

  static ChatWallpaper? fromJson(Object? json) {
    if (json is! Map) return null;
    final seed = (json['s'] as num?)?.toInt() ?? 0;
    final doodle = json['d'];
    if (doodle is String) {
      return doodleSets.containsKey(doodle)
          ? ChatWallpaper(const [], seed, doodle: doodle)
          : null;
    }
    final emojis = [for (final e in json['e'] as List? ?? const []) '$e'];
    if (emojis.isEmpty) return null;
    final wallpaper = ChatWallpaper(emojis, seed);
    return _retired.contains(wallpaper) ? null : wallpaper;
  }

  @override
  bool operator ==(Object other) =>
      other is ChatWallpaper &&
      other.seed == seed &&
      other.doodle == doodle &&
      other.emojis.length == emojis.length &&
      Iterable.generate(emojis.length)
          .every((i) => other.emojis[i] == emojis[i]);

  @override
  int get hashCode => Object.hash(seed, doodle, Object.hashAll(emojis));
}

/// Each chat's background pattern (chat → Chat colors), saved on the
/// device. A chat never set shows [ChatWallpaper.fallback]; one set to
/// none is kept as null and shows the plain background colour.
class ChatWallpaperStore extends ValueNotifier<Map<String, ChatWallpaper?>> {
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
          if (e.value == null)
            e.key: null
          else if (ChatWallpaper.fromJson(e.value) case final w?)
            e.key: w,
      };
    } catch (e) {
      debugPrint('Chat wallpapers: could not load: $e');
    }
  }

  ChatWallpaper? of(String chat) {
    final code = chat.toUpperCase();
    return value.containsKey(code) ? value[code] : ChatWallpaper.fallback;
  }

  /// Sets [chat]'s pattern; null leaves the plain background colour.
  Future<void> set(String chat, ChatWallpaper? wallpaper) =>
      _save({...value, chat.toUpperCase(): wallpaper});

  /// Takes [chat]'s own choice away: it shows the default pattern again.
  Future<void> reset(String chat) =>
      _save({...value}..remove(chat.toUpperCase()));

  Future<void> _save(Map<String, ChatWallpaper?> next) async {
    value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key,
        jsonEncode({for (final e in value.entries) e.key: e.value?.toJson()}));
  }
}

/// [chat]'s pattern filling the space behind the messages; nothing when
/// the chat has none.
///
/// Shown as a picture drawn once ([_WallpaperImages]): drawn as it was,
/// hundreds of turned emoji or outlines, the phone drew them all again
/// on every frame anything moved (opening the chat, scrolling, the
/// keyboard), as Impeller keeps no picture of a painting.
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
          child: _WallpaperImage(
            wallpaper: wallpaper,
            lineColor: context.colorTheme
                .readableOn(context.colorTheme.chatBackground)
                .textPrimary,
          ),
        );
      },
    );
  }
}

/// The pattern's picture, the size of the whole screen, laid from the
/// top left: a smaller space (the keyboard up, the preview in Chat
/// colors) shows its top part, the same cells the painter would draw.
class _WallpaperImage extends StatefulWidget {
  const _WallpaperImage({required this.wallpaper, required this.lineColor});

  final ChatWallpaper wallpaper;
  final Color lineColor;

  @override
  State<_WallpaperImage> createState() => _WallpaperImageState();
}

class _WallpaperImageState extends State<_WallpaperImage> {
  _WallpaperKey? _key;

  /// This view's own handle on the cached picture.
  ui.Image? _image;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_WallpaperImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update() {
    final size = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (size.isEmpty) return;
    final key = _WallpaperKey(
      widget.wallpaper,
      widget.lineColor,
      (size.width * ratio).ceil(),
      (size.height * ratio).ceil(),
      ratio,
    );
    if (key == _key) return;
    _key = key;
    _image?.dispose();
    _image = _WallpaperImages.of(key).clone();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawImage(
      image: _image,
      scale: _key?.ratio ?? 1,
      // Pixel for pixel, cut to the space from the top left.
      fit: BoxFit.none,
      alignment: Alignment.topLeft,
      filterQuality: FilterQuality.none,
    );
  }
}

@immutable
class _WallpaperKey {
  const _WallpaperKey(
      this.wallpaper, this.lineColor, this.width, this.height, this.ratio);

  final ChatWallpaper wallpaper;
  final Color lineColor;

  /// In pixels.
  final int width;
  final int height;
  final double ratio;

  @override
  bool operator ==(Object other) =>
      other is _WallpaperKey &&
      other.wallpaper == wallpaper &&
      other.lineColor == lineColor &&
      other.width == width &&
      other.height == height &&
      other.ratio == ratio;

  @override
  int get hashCode => Object.hash(wallpaper, lineColor, width, height, ratio);
}

/// The patterns' pictures, drawn once and kept for the last few chats, so
/// opening one again costs nothing.
abstract final class _WallpaperImages {
  /// A screen-sized picture is ~10 MB on a sharp screen.
  static const _keep = 2;

  /// Oldest used first.
  static final _cache = <_WallpaperKey, ui.Image>{};

  static ui.Image of(_WallpaperKey key) {
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    final image = _draw(key);
    _cache[key] = image;
    while (_cache.length > _keep) {
      // Views showing it hold their own handles; this only lets go of ours.
      _cache.remove(_cache.keys.first)!.dispose();
    }
    return image;
  }

  static ui.Image _draw(_WallpaperKey key) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(key.ratio);
    WallpaperPainter(key.wallpaper, lineColor: key.lineColor).paint(
      canvas,
      Size(key.width / key.ratio, key.height / key.ratio),
    );
    final picture = recorder.endRecording();
    // Drawn on the GPU when first shown, then kept as a texture.
    final image = picture.toImageSync(key.width, key.height);
    picture.dispose();
    return image;
  }
}

/// Scatters a pattern's emoji: one per cell of a staggered grid, moved a
/// little inside it, of a random size and turn, some cells left empty.
/// Line drawings fill every cell, close together. Each cell draws from
/// its own random numbers, so a change of size (the keyboard) only shows
/// or hides cells and never reshuffles them.
class WallpaperPainter extends CustomPainter {
  const WallpaperPainter(
    this.wallpaper, {
    this.scale = 1,
    this.opacity = 0.2,
    this.lineColor = Colors.black,
  });

  final ChatWallpaper wallpaper;

  /// 1 in the chat; smaller for the circles in the picker.
  final double scale;

  /// How strongly the emoji show over the background; line drawings
  /// show at 0.6 of it.
  final double opacity;

  /// The line drawings' colour, before [opacity].
  final Color lineColor;

  static const _cell = 58.0;
  static const _doodleCell = 40.0;

  /// Each drawing's outline, parsed once.
  static final _paths = <String, Path>{};

  static Path _path(String name) => _paths.putIfAbsent(name, () {
        final path = _PathBuilder();
        writeSvgPathDataToPath(doodlePaths[name], path);
        return path.path;
      });

  @override
  void paint(Canvas canvas, Size size) {
    final doodle = doodleSets[wallpaper.doodle];
    if (doodle != null) {
      _paintDoodles(canvas, size, doodle);
      return;
    }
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

  /// The drawings of [set] in a staggered grid, each moved a little,
  /// turned and sized at random, neighbours never the same drawing.
  void _paintDoodles(Canvas canvas, Size size, List<String> set) {
    if (size.isEmpty) return;
    final cell = _doodleCell * scale;
    final rowStep = cell * 0.88;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = lineColor.withValues(alpha: opacity * 0.6);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final rows = (size.height / rowStep).ceil() + 1;
    final cols = (size.width / cell).ceil() + 1;
    for (var row = -1; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        final r = math.Random(
            wallpaper.seed * 1000003 + (row + 7) * 7919 + (col + 7) * 104729);
        // Steps of 5 along a row and 3 down it keep neighbours apart.
        final name = set[
            (wallpaper.seed + col * 5 + row * 3 + r.nextInt(2)) % set.length];
        final side = cell * (0.7 + r.nextDouble() * 0.22);
        final k = side / 24;
        final x = col * cell +
            (row.isOdd ? cell / 2 : 0) +
            (r.nextDouble() - 0.5) * cell * 0.2;
        final y = row * rowStep + (r.nextDouble() - 0.5) * cell * 0.2;
        final angle = (r.nextDouble() - 0.5) * math.pi * 0.4;
        paint.strokeWidth = math.max(1.5 * scale, 0.8) / k;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(angle);
        canvas.scale(k);
        canvas.translate(-12, -12);
        canvas.drawPath(_path(name), paint);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WallpaperPainter old) =>
      old.wallpaper != wallpaper ||
      old.scale != scale ||
      old.opacity != opacity ||
      old.lineColor != lineColor;
}

/// Builds a Flutter [Path] from SVG path data.
class _PathBuilder extends PathProxy {
  final path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
          double x1, double y1, double x2, double y2, double x3, double y3) =>
      path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}
