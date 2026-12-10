import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';

const _tipColor = Color(0xFF141414);

/// A dark hint hanging under what it explains, its arrow pointing up at
/// it; a tap anywhere on it closes it.
class TipBubble extends StatelessWidget {
  const TipBubble({
    super.key,
    required this.icon,
    required this.text,
    required this.onClose,
  });

  final IconData icon;
  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size(14, 7),
            painter: _ArrowUp(),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _tipColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(icon, size: 16, color: Colors.white),
                    Flexible(
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Icon(
                      AppIcons.close,
                      size: 12,
                      color: Colors.white.withAlpha(150),
                      semanticLabel: l10n.close,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowUp extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..close(),
      Paint()..color = _tipColor,
    );
  }

  @override
  bool shouldRepaint(_ArrowUp oldDelegate) => false;
}

/// A dark card with one hint and an "OK" button, with "Tip 1 of 3" when
/// it is one of a series.
class TipCard extends StatelessWidget {
  const TipCard({
    super.key,
    required this.icon,
    required this.text,
    required this.onClose,
    this.index,
    this.count,
  });

  final IconData icon;
  final String text;
  final VoidCallback onClose;

  /// Which of [count] hints this is, from 1.
  final int? index;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _tipColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (index != null && count != null)
                  Text(
                    l10n.tipOf(index!, count!),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withAlpha(170),
                    ),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: onClose,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _tipColor,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    l10n.gotIt,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
