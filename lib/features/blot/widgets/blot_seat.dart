import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';

/// A player at the table: avatar with the turn timer around it, name, and
/// a bubble with what they said (a bid, a phrase).
class BlotSeat extends StatelessWidget {
  const BlotSeat({
    super.key,
    required this.player,
    required this.accent,
    this.partner = false,
    this.active = false,
    this.timeLeft,
    this.bubble,
  });

  final BlotPlayer player;
  final Color accent;

  /// Our team: the avatar keeps a thin ring of [accent].
  final bool partner;

  /// Their turn: the ring shows [timeLeft] (1 full … 0 out of time).
  final bool active;
  final Animation<double>? timeLeft;

  final Widget? bubble;

  @override
  Widget build(BuildContext context) {
    const size = 48.0;
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: player.background,
        shape: BoxShape.circle,
        border:
            partner && !active ? Border.all(color: accent, width: 2.5) : null,
      ),
      child: Text(
        player.initial,
        style: TextStyle(
          color: player.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    final photo = player.photoUrl;
    final face = photo == null || photo.isEmpty
        ? avatar
        : Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: partner && !active
                  ? Border.all(color: accent, width: 2.5)
                  : null,
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: photo,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => avatar,
                placeholder: (_, __) => avatar,
              ),
            ),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: size + 10,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (active && timeLeft != null)
                AnimatedBuilder(
                  animation: timeLeft!,
                  builder: (_, __) => CustomPaint(
                    size: const Size.square(size + 10),
                    painter: TimerRingPainter(timeLeft!.value, accent),
                  ),
                ),
              face,
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          player.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (bubble != null) ...[
          const SizedBox(height: 4),
          bubble!,
        ],
      ],
    );
  }
}

/// A ring that empties clockwise as the time runs out.
class TimerRingPainter extends CustomPainter {
  TimerRingPainter(this.left, this.color);

  final double left;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    final track = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    final arc = Paint()
      ..color = left < 0.25 ? const Color(0xFFFF8A65) : color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * left, false, arc);
  }

  @override
  bool shouldRepaint(TimerRingPainter old) =>
      old.left != left || old.color != color;
}

/// A small white label under a seat: a bid, "Pass", a phrase.
class SeatBubble extends StatelessWidget {
  const SeatBubble({super.key, required this.child, this.muted = false});

  final Widget child;

  /// Translucent instead of white, for a pass.
  final bool muted;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: muted ? Colors.white.withValues(alpha: 0.18) : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: DefaultTextStyle(
          style: TextStyle(
            color: muted ? Colors.white : const Color(0xFF1A1A1A),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
          child: child,
        ),
      );
}
