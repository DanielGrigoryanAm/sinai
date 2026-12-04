import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';

/// A suit drawn as a shape, the same on every phone.
class SuitIcon extends StatelessWidget {
  const SuitIcon(this.suit, {super.key, this.size = 16, this.color});

  final Suit suit;
  final double size;

  /// The suit's own ink when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _SuitPainter(suit, color ?? suit.color()),
        ),
      );
}

class _SuitPainter extends CustomPainter {
  _SuitPainter(this.suit, this.color);

  final Suit suit;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    final stem = Path()
      ..moveTo(50, 58)
      ..lineTo(63, 97)
      ..lineTo(37, 97)
      ..close();
    switch (suit) {
      case Suit.hearts:
        canvas.drawPath(
          Path()
            ..moveTo(50, 94)
            ..cubicTo(20, 72, 2, 52, 2, 31)
            ..cubicTo(2, 15, 14, 5, 28, 5)
            ..cubicTo(38, 5, 46, 11, 50, 21)
            ..cubicTo(54, 11, 62, 5, 72, 5)
            ..cubicTo(86, 5, 98, 15, 98, 31)
            ..cubicTo(98, 52, 80, 72, 50, 94)
            ..close(),
          paint,
        );
      case Suit.diamonds:
        canvas.drawPath(
          Path()
            ..moveTo(50, 2)
            ..quadraticBezierTo(68, 28, 90, 50)
            ..quadraticBezierTo(68, 72, 50, 98)
            ..quadraticBezierTo(32, 72, 10, 50)
            ..quadraticBezierTo(32, 28, 50, 2)
            ..close(),
          paint,
        );
      case Suit.spades:
        canvas.drawPath(
          Path()
            ..moveTo(50, 3)
            ..cubicTo(80, 28, 98, 45, 98, 62)
            ..cubicTo(98, 76, 87, 84, 74, 84)
            ..cubicTo(64, 84, 55, 78, 50, 68)
            ..cubicTo(45, 78, 36, 84, 26, 84)
            ..cubicTo(13, 84, 2, 76, 2, 62)
            ..cubicTo(2, 45, 20, 28, 50, 3)
            ..close(),
          paint,
        );
        canvas.drawPath(stem, paint);
      case Suit.clubs:
        canvas.drawCircle(const Offset(50, 27), 22, paint);
        canvas.drawCircle(const Offset(26, 60), 22, paint);
        canvas.drawCircle(const Offset(74, 60), 22, paint);
        canvas.drawCircle(const Offset(50, 52), 12, paint);
        canvas.drawPath(stem, paint);
    }
  }

  @override
  bool shouldRepaint(_SuitPainter old) =>
      old.suit != suit || old.color != color;
}

/// The face of a card in the [deck] (the player's choice when null): a
/// picture, or for the simple deck rank and small suit in the corner and a
/// big suit below. [width] sets the whole size (the height is 1.4 of it).
class BlotCardView extends StatelessWidget {
  const BlotCardView({
    super.key,
    required this.card,
    this.width = 64,
    this.trump = false,
    this.ring,
    this.dimmed = false,
    this.deck,
  });

  final BlotCard card;
  final double width;

  /// Marks a trump with a bar along the top edge.
  final bool trump;

  /// An outline, e.g. for a playable card or the card taking the trick.
  final Color? ring;

  /// Darkened: a card that can't be played now.
  final bool dimmed;

  final BlotDeck? deck;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final asset = (deck ?? BlotSettings.instance.deck).asset(card);
    final ink = card.suit.color();
    final radius = BorderRadius.circular(w * (asset == null ? 0.13 : 0.08));
    return Container(
      width: w,
      height: w * 1.4,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        boxShadow: [
          if (ring != null) BoxShadow(color: ring!, spreadRadius: 2.5),
          BoxShadow(
            color: Colors.black.withValues(alpha: ring != null ? 0.3 : 0.22),
            blurRadius: ring != null ? 14 : 5,
            offset: Offset(0, ring != null ? 6 : 2),
          ),
        ],
      ),
      foregroundDecoration: dimmed
          ? BoxDecoration(
              color: Colors.black.withValues(alpha: 0.32),
              borderRadius: radius,
            )
          : null,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            if (asset != null)
              Positioned.fill(
                child: Image.asset(
                  asset,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
              ),
            if (trump)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: w * 0.07,
                child: ColoredBox(color: ink),
              ),
            if (asset == null) ...[
              Positioned(
                left: w * 0.1,
                top: w * 0.11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      card.rank.label,
                      style: TextStyle(
                        color: ink,
                        fontSize: w * 0.29,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        letterSpacing: card.rank == Rank.ten ? -1 : 0,
                      ),
                    ),
                    SizedBox(height: w * 0.04),
                    SuitIcon(card.suit, size: w * 0.2, color: ink),
                  ],
                ),
              ),
              Positioned(
                right: w * 0.09,
                bottom: w * 0.1,
                child: SuitIcon(card.suit, size: w * 0.44, color: ink),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The place for a card not played yet: a dashed outline.
class BlotCardSlot extends StatelessWidget {
  const BlotCardSlot({
    super.key,
    required this.width,
    required this.color,
    this.label,
  });

  final double width;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedPainter(color, width * 0.13),
        child: SizedBox(
          width: width,
          height: width * 1.4,
          child: label == null
              ? null
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      label!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
        ),
      );
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color || old.radius != radius;
}

/// Loads the pictures of the chosen deck ahead, so cards don't blink in.
void precacheBlotDeck(BuildContext context) {
  final deck = BlotSettings.instance.deck;
  for (final suit in Suit.values) {
    for (final rank in Rank.values) {
      final asset = deck.asset(BlotCard(rank, suit));
      if (asset != null) precacheImage(AssetImage(asset), context);
    }
  }
}
