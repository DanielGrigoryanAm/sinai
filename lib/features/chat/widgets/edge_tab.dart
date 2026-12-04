import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sinai/theme/color_theme.dart';

/// Which screen edge an [EdgeTab] grows out of.
enum EdgeSide { left, right }

/// A button shaped as a tab attached to the screen edge. A concave curve
/// flows it into the edge: above the left tab, below the right one.
class EdgeTab extends StatelessWidget {
  const EdgeTab({
    super.key,
    required this.side,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.child,
    this.size,
    this.color,
  });

  static const width = 53.0;
  static const tabHeight = 45.0;
  static const fillet = 16.0;

  final EdgeSide side;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// Drawn instead of [icon], e.g. the user's photo.
  final Widget? child;

  /// The tab's own width and height (the curve not counted); null is
  /// [width] by [tabHeight].
  final Size? size;

  /// The tab's fill; null is white.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shape = EdgeTabShape(side);
    final isLeft = side == EdgeSide.left;

    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: size?.width ?? width,
        height: (size?.height ?? tabHeight) + fillet,
        child: GlassShape(
          shape: shape,
          child: Material(
            color: Glass.tint(color ?? Colors.white),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                // The icon sits in the tab, not in the curve.
                padding: EdgeInsets.only(
                  top: isLeft ? fillet : 0,
                  bottom: isLeft ? 0 : fillet,
                  left: isLeft ? 0 : 6,
                  right: isLeft ? 6 : 0,
                ),
                child: Center(
                  child: child ??
                      Icon(
                        icon,
                        size: 20,
                        color: context.colorTheme.textPrimary,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EdgeTabShape extends CustomClipper<Path> with GlassEdge {
  const EdgeTabShape(this.side);

  final EdgeSide side;

  static const _radius = 18.0;

  @override
  AxisDirection get attachedTo =>
      side == EdgeSide.left ? AxisDirection.left : AxisDirection.right;

  @override
  Path getClip(Size size) {
    const f = EdgeTab.fillet;
    const r = _radius;
    final w = size.width;
    final h = size.height;

    // Drawn for the left side, with the curve on top; the right tab is
    // the same shape turned half a turn.
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(0, f, f, f)
      ..lineTo(w - r, f)
      ..quadraticBezierTo(w, f, w, f + r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(0, h)
      ..close();

    if (side == EdgeSide.left) return path;
    return path.transform(
      (Matrix4.identity()
            ..translateByDouble(w, h, 0, 1)
            ..rotateZ(3.141592653589793))
          .storage,
    );
  }

  @override
  bool shouldReclip(EdgeTabShape oldClipper) => oldClipper.side != side;
}

/// The light glass of the notches and the edge tabs: what is behind
/// shows through a little, blurred, under a nearly solid fill.
abstract final class Glass {
  /// How much of the fill is kept; the rest lets the blur through.
  static const opacity = 0.55;
  static const blur = 14.0;

  /// Colours behind come through a bit livelier, as on iOS.
  static const saturation = 1.6;

  /// What is behind the glass: blurred, then more saturated.
  static final filter = ui.ImageFilter.compose(
    outer: const ColorFilter.matrix(_saturate),
    inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
  );

  static const _r = 0.2126 * (1 - saturation);
  static const _g = 0.7152 * (1 - saturation);
  static const _b = 0.0722 * (1 - saturation);
  static const _saturate = <double>[
    _r + saturation, _g, _b, 0, 0, //
    _r, _g + saturation, _b, 0, 0, //
    _r, _g, _b + saturation, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// [color] made glass-clear.
  static Color tint(Color color) => color.withValues(alpha: color.a * opacity);
}

/// [child] cut to [shape] over a blur of what is behind, with a shadow
/// outside it and a thin light rim along its edge. The fill is
/// [child]'s own: give it a [Glass.tint] colour.
class GlassShape extends StatelessWidget {
  const GlassShape({super.key, required this.shape, required this.child});

  final CustomClipper<Path> shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ClipShadowPainter(shape),
      foregroundPainter: _RimPainter(shape),
      child: ClipPath(
        clipper: shape,
        child: BackdropFilter(
          filter: Glass.filter,
          child: child,
        ),
      ),
    );
  }
}

/// The glass's edge catching the light.
class _RimPainter extends CustomPainter {
  const _RimPainter(this.shape);

  final CustomClipper<Path> shape;

  /// How far the polished edge reaches in: the bright line, and the soft
  /// light inside it.
  static const _line = 1.4;
  static const _glow = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getClip(size);
    final bounds = Offset.zero & size;
    // Lit from above: bright at the top, dimmer towards the bottom.
    Shader light(double top, double bottom) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: top),
            Colors.white.withValues(alpha: bottom),
          ],
        ).createShader(bounds);

    canvas
      ..save()
      ..clipPath(path);
    // No light along the screen edge the shape is fixed to: the outline
    // is drawn as if the shape went on past it.
    final edge = shape is GlassEdge ? (shape as GlassEdge).attachedTo : null;
    final outline = edge == null
        ? path
        : Path.combine(
            PathOperation.union,
            path,
            Path()
              ..addRect(switch (edge) {
                AxisDirection.up => Rect.fromLTRB(0, -20, size.width, 0.5),
                AxisDirection.down => Rect.fromLTRB(
                    0, size.height - 0.5, size.width, size.height + 20),
                AxisDirection.left => Rect.fromLTRB(-20, 0, 0.5, size.height),
                AxisDirection.right => Rect.fromLTRB(
                    size.width - 0.5, 0, size.width + 20, size.height),
              }),
          );
    canvas
      // The soft light inside the edge.
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _glow * 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
          ..shader = light(0.45, 0.15),
      )
      // The bright line on the edge; half of it is clipped away.
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 2
          ..shader = light(0.95, 0.5),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RimPainter oldDelegate) => oldDelegate.shape != shape;
}

/// A glass shape fixed to a screen edge: its polished rim isn't drawn
/// along that edge.
mixin GlassEdge {
  AxisDirection get attachedTo;
}

/// Draws the shadow of a clipped shape around it, never under it, so a
/// see-through fill isn't darkened.
class ClipShadowPainter extends CustomPainter {
  const ClipShadowPainter(this.shape);

  final CustomClipper<Path> shape;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getClip(size);
    final around = Path.combine(
      PathOperation.difference,
      Path()..addRect((Offset.zero & size).inflate(40)),
      path,
    );
    canvas
      ..save()
      ..clipPath(around)
      ..drawShadow(path, const Color(0x55000000), 5, false)
      ..restore();
  }

  @override
  bool shouldRepaint(ClipShadowPainter oldDelegate) =>
      oldDelegate.shape != shape;
}

/// The chat's notch: hangs from the top edge and flows into it with
/// concave curves on both sides, like a laptop's camera notch. [top] is
/// where the curves start; 0 hangs it from the very top.
class NotchShape extends CustomClipper<Path> with GlassEdge {
  const NotchShape(this.top);

  final double top;

  @override
  AxisDirection get attachedTo => AxisDirection.up;

  static const fillet = 16.0;
  static const _radius = 22.0;

  @override
  Path getClip(Size size) {
    const f = fillet;
    const r = _radius;
    final w = size.width;
    final h = size.height;
    final t = top;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, t)
      ..quadraticBezierTo(f, t, f, t + f)
      ..lineTo(f, h - r)
      ..quadraticBezierTo(f, h, f + r, h)
      ..lineTo(w - f - r, h)
      ..quadraticBezierTo(w - f, h, w - f, h - r)
      ..lineTo(w - f, t + f)
      ..quadraticBezierTo(w - f, t, w, t)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(NotchShape oldClipper) => oldClipper.top != top;
}
