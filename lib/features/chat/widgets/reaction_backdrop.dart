import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/features/chat/widgets/reactions.dart';

/// Fills a text or voice bubble, behind its content, with the emoji of its
/// reactions: scattered, of different sizes, turned up to 40° either way
/// (never upside down) and faint, so the message stays easy to read. When
/// a new emoji is added they pour in from the top.
///
/// Each new reaction scatters them anew: other places, sizes and how many.
/// The pattern is kept for the message while the app runs, so scrolling
/// away and back doesn't reshuffle it. The content gets a faint white glow
/// so the emoji never get in the way of the text. Images keep their
/// reaction chips instead (no background to fill).
class ReactionBackdrop extends StatefulWidget {
  const ReactionBackdrop({
    super.key,
    required this.seed,
    required this.reactions,
    required this.radius,
    required this.child,
  });

  /// Keeps the pattern stable for one message (its id).
  final String seed;

  /// The message's reactions: user id → reaction.
  final Map<String, String> reactions;

  /// The bubble's corners, to clip the emoji to.
  final BorderRadius radius;

  /// The bubble's content, drawn over the emoji.
  final Widget child;

  @override
  State<ReactionBackdrop> createState() => _ReactionBackdropState();
}

class _ReactionBackdropState extends State<ReactionBackdrop>
    with SingleTickerProviderStateMixin {
  /// How many reactions of each emoji, most first.
  late Map<String, int> _counts = _countsOf(widget.reactions);

  /// The current scatter of each message, for this run of the app.
  static final _seeds = <String, int>{};
  static final _random = math.Random();

  /// The scatter's seed: the one this message has, or a first one made
  /// from its id and emoji (the same on every run until it changes).
  late int _seed =
      _seeds[widget.seed] ??= _hash('${widget.seed}|${_counts.keys.join()}');

  // Shown at once for what was there before; poured in for what is new.
  late final AnimationController _pour = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    value: 1,
  );

  static Map<String, int> _countsOf(Map<String, String> reactions) {
    final counts = <String, int>{};
    for (final r in reactions.values) {
      final emoji = Reactions.emojiOf(r);
      counts[emoji] = (counts[emoji] ?? 0) + 1;
    }
    final sorted = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return {for (final e in sorted) e: counts[e]!};
  }

  @override
  void didUpdateWidget(ReactionBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    final counts = _countsOf(widget.reactions);
    final added = counts.keys.any((e) => !_counts.containsKey(e));
    final changed = counts.length != _counts.length || added;
    _counts = counts;
    // Another reaction: a new scatter, never the last one's places.
    if (changed) _seed = _seeds[widget.seed] = _random.nextInt(1 << 31);
    if (added) _pour.forward(from: 0);
  }

  @override
  void dispose() {
    _pour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always the same two layers, so the content keeps its state when the
    // first reaction comes or the last one goes.
    return Stack(
      children: [
        Positioned.fill(
          child: _counts.isEmpty
              ? const SizedBox.shrink()
              : IgnorePointer(
                  child: ClipRRect(
                    borderRadius: widget.radius,
                    child: LayoutBuilder(
                      builder: (context, box) => AnimatedBuilder(
                        animation: _pour,
                        builder: (context, _) => _shower(box.biggest),
                      ),
                    ),
                  ),
                ),
        ),
        // A faint white glow under the text, so it stands off the emoji.
        DefaultTextStyle.merge(
          style: TextStyle(
            shadows: _counts.isEmpty
                ? null
                : const [
                    Shadow(color: Color(0xE6FFFFFF), blurRadius: 4),
                    Shadow(color: Color(0x99FFFFFF), blurRadius: 10),
                  ],
          ),
          child: widget.child,
        ),
      ],
    );
  }

  /// FNV-1a: the same number for the same text on every run.
  static int _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0x7fffffff;
    }
    return h;
  }

  Widget _shower(Size size) {
    if (size.isEmpty) return const SizedBox.shrink();
    final emojis = _counts.keys.toList();
    final weights = _counts.values.toList();
    final total = weights.fold<int>(0, (a, b) => a + b);
    final random = math.Random(_seed);

    // A loose grid with each emoji jittered in its cell: spread evenly,
    // never in rows. Cell size and how many stay empty change with each
    // scatter, so the count changes too.
    final cell = 30 + random.nextDouble() * 14;
    final empty = 0.15 + random.nextDouble() * 0.3;
    final cols = math.max(2, (size.width / cell).round());
    final rows = math.max(2, (size.height / cell).round());
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    final items = <_Drop>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        // A few cells stay empty, so it doesn't read as wallpaper.
        if (random.nextDouble() < empty) continue;
        var pick = random.nextInt(total);
        var i = 0;
        while (pick >= weights[i]) {
          pick -= weights[i];
          i++;
        }
        items.add(_Drop(
          emoji: emojis[i],
          x: (c + 0.15 + random.nextDouble() * 0.7) * cellW,
          y: (r + 0.15 + random.nextDouble() * 0.7) * cellH,
          size: 13 + random.nextDouble() * 13,
          // Up to 40° either way.
          angle: (random.nextDouble() * 2 - 1) * 0.7,
          // Upper ones land first, as if poured from above.
          delay: (r / rows) * 0.45 + random.nextDouble() * 0.1,
        ));
      }
    }

    final t = _pour.value;
    return Opacity(
      opacity: 0.55,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final d in items) _drop(d, t, size.height),
        ],
      ),
    );
  }

  Widget _drop(_Drop d, double t, double height) {
    // Each one falls for 45% of the pour, starting at its own delay.
    final p = ((t - d.delay) / 0.45).clamp(0.0, 1.0);
    if (p == 0) return const SizedBox.shrink();
    final fall = Curves.easeOutCubic.transform(p);
    final pop = Curves.easeOutBack.transform(p);
    Widget emoji = Text(
      d.emoji,
      textAlign: TextAlign.center,
      style: emojiStyle.copyWith(fontSize: d.size, height: 1),
    );
    emoji = Transform.rotate(
      // Turns a little more on the way and settles at its angle.
      angle: d.angle + (1 - fall) * 0.6,
      child: Transform.scale(scale: 0.4 + 0.6 * pop, child: emoji),
    );
    if (p < 1) emoji = Opacity(opacity: fall, child: emoji);
    return Positioned(
      left: d.x - d.size / 2,
      top: d.y - d.size / 2 - (1 - fall) * (d.y + d.size + height * 0.2),
      child: emoji,
    );
  }
}

class _Drop {
  const _Drop({
    required this.emoji,
    required this.x,
    required this.y,
    required this.size,
    required this.angle,
    required this.delay,
  });

  final String emoji;
  final double x;
  final double y;
  final double size;
  final double angle;
  final double delay;
}
