import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/features/chats/widgets/chats_notch.dart';
import 'package:sinai/features/chats/widgets/new_chat_menu.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The chats list with no chats at all: a short "what to do" and a curvy,
/// hand-drawn arrow from it down to the + tab at the bottom right.
class EmptyChats extends StatefulWidget {
  const EmptyChats({super.key});

  @override
  State<EmptyChats> createState() => _EmptyChatsState();
}

class _EmptyChatsState extends State<EmptyChats>
    with SingleTickerProviderStateMixin {
  /// Draws the arrow in once, as if by hand.
  late final _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _draw.forward();
    });
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final plus = NewChatMenu.plusCentre(MediaQuery.paddingOf(context).bottom);
    return Column(
      children: [
        SizedBox(height: ChatsNotch.extentOf(context)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.noChatsYet,
                textAlign: TextAlign.center,
                style: text.titleSmall.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.noChatsHowTo,
                textAlign: TextAlign.center,
                style: text.bodyLarge.copyWith(
                  fontSize: 16,
                  height: 1.35,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // From under the text, in the middle, down to the +.
        Expanded(
          child: IgnorePointer(
            child: CustomPaint(
              size: Size.infinite,
              painter: _ArrowPainter(
                progress: CurvedAnimation(
                  parent: _draw,
                  curve: Curves.easeInOut,
                ),
                color: colors.secondary,
                plus: plus,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A curved line from the top middle of its box to just left of the + tab,
/// with an uneven two-stroke head, like a pen arrow.
class _ArrowPainter extends CustomPainter {
  _ArrowPainter({
    required this.progress,
    required this.color,
    required this.plus,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  /// The + centre, measured from the bottom right corner of the screen
  /// (this box ends at the screen's bottom and right).
  final Offset plus;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (h < 80 || w < 200) return;

    final start = Offset(w * 0.55, 14);
    // Stops before the tab, a little above the + centre.
    final tip = Offset(w - plus.dx - 44, h - plus.dy - 4);
    if (tip.dy - start.dy < 50) return;

    // One smooth sweep: down and a little left, then round to the right.
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx - w * 0.12,
        start.dy + (tip.dy - start.dy) * 0.75,
        tip.dx - w * 0.32,
        tip.dy + 14,
        tip.dx,
        tip.dy,
      );

    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final metric = path.computeMetrics().first;
    final t = progress.value;
    final length = metric.length * t;
    if (length <= 0) return;
    canvas.drawPath(metric.extractPath(0, length), pen);

    if (t < 1) return;
    final end = metric.getTangentForOffset(metric.length)!;
    final back = math.atan2(-end.vector.dy, -end.vector.dx);
    // Two strokes of a different length, a little apart: drawn by hand.
    for (final (angle, len) in [(0.5, 15.0), (-0.42, 12.0)]) {
      final a = back + angle;
      canvas.drawLine(
        end.position,
        end.position + Offset(math.cos(a), math.sin(a)) * len,
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.color != color || old.plus != plus || old.progress != progress;
}
