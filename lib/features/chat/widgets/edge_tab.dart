import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/glass_store.dart';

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
    final ink = context.colorTheme.textPrimary;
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
                        color: ink,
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
///
/// With the glass turned off (profile, [GlassStore]) the same panels are
/// plain: opaque white, no blur, no rim, only a shadow.
abstract final class Glass {
  static bool get on => GlassStore.instance.value;

  /// The fill of a card, field or button lying on a panel: white with
  /// [alpha] on the glass, a light grey on the plain white.
  static Color card(int alpha) =>
      on ? Colors.white.withAlpha(alpha) : const Color(0xFFF0F3F4);

  /// The thin line around a [card].
  static Color get cardBorder =>
      on ? Colors.white.withAlpha(200) : const Color(0xFFE1E6E8);

  /// How much of the fill is kept; the rest lets the blur through.
  static const opacity = 0.4;
  static const blur = 14.0;

  /// Colours behind come through a bit livelier, as on iOS.
  static const saturation = 1.6;

  /// What is behind the glass: blurred, then more saturated.
  static final filter = filterFor(blur);

  static final _filters = <double, ui.ImageFilter>{};

  /// [filter] with a blur of [sigma].
  static ui.ImageFilter filterFor(double sigma) =>
      _filters[sigma] ??= ui.ImageFilter.compose(
        outer: const ColorFilter.matrix(_saturate),
        inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      );

  /// [color] as it looks through the glass's filter: what the blur over a
  /// plain background shows, for glass drawn without one.
  static Color saturated(Color color) {
    double channel(int i) => (_saturate[i * 5] * color.r +
            _saturate[i * 5 + 1] * color.g +
            _saturate[i * 5 + 2] * color.b)
        .clamp(0.0, 1.0);
    return Color.from(
      alpha: color.a,
      red: channel(0),
      green: channel(1),
      blue: channel(2),
    );
  }

  static const _r = 0.2126 * (1 - saturation);
  static const _g = 0.7152 * (1 - saturation);
  static const _b = 0.0722 * (1 - saturation);
  static const _saturate = <double>[
    _r + saturation, _g, _b, 0, 0, //
    _r, _g + saturation, _b, 0, 0, //
    _r, _g, _b + saturation, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// Dialogs, sheets and the message menu blur lightly.
  static const chatBlur = 3.0;

  /// Around text and icons on that clear glass, 2–3 px of the glass's own
  /// colour, solid, so the pattern doesn't run through the letters; not
  /// lighter than the glass, so it doesn't glow.
  static List<Shadow> halo(Color color) => [
        for (var k = 0; k < 12; k++)
          Shadow(
            color: color,
            offset: Offset.fromDirection(k * math.pi / 6, 2),
            blurRadius: 1.5,
          ),
        Shadow(color: color.withValues(alpha: 0.7), blurRadius: 6),
      ];

  /// Dialogs, sheets and the message menu: the same glass, but denser
  /// than the notch, as they carry more text; a light grey, so their
  /// content reads well over the dimmed screen (Daniel: the darker grey
  /// was too dark).
  static const overlayOpacity = 0.9;
  static Color get overlayTint => on ? const Color(0xFFE8ECEE) : Colors.white;

  /// Over a chat (the message menu, the message field): the same light
  /// grey.
  static Color get chatOverlayTint => overlayTint;

  /// What dims the screen under dialogs and sheets.
  static const overlayBarrier = Color(0x46000000);

  /// [color] made glass-clear ([opacity] of it kept, by default the
  /// usual [Glass.opacity]); left as it is with the glass off.
  static Color tint(Color color, {double opacity = opacity}) =>
      on ? color.withValues(alpha: color.a * opacity) : color;
}

/// The content of a dialog, sheet or menu on the grey glass: secondary
/// text is as dark as the main text, as grey is lost on the grey glass. No halo: the glass is dense enough, and on the
/// light cards inside it a halo would only smudge the text.
class OverlayGlassContent extends StatelessWidget {
  const OverlayGlassContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colorTheme;
    final dense = colors.copyWith(textSecondary: colors.textPrimary);
    return Theme(
      data: theme.copyWith(extensions: [
        for (final e in theme.extensions.values)
          if (e is! AppColors) e,
        AppColors(dense),
      ]),
      child: child,
    );
  }
}

/// Gives the text and icons in [child] a [Glass.halo] of [color], or
/// nothing when [color] is null.
class GlassHalo extends StatelessWidget {
  const GlassHalo({super.key, required this.color, required this.child})
      : _clear = false;

  /// Takes a halo from outside away from [child]: a filled button on the
  /// glass, whose own background already carries its text.
  const GlassHalo.none({super.key, required this.child})
      : color = null,
        _clear = true;

  final Color? color;
  final Widget child;
  final bool _clear;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    if (color == null && !_clear) return child;
    final shadows = color == null ? const <Shadow>[] : Glass.halo(color);
    return DefaultTextStyle.merge(
      style: TextStyle(shadows: shadows),
      child: IconTheme.merge(
        data: IconThemeData(shadows: shadows),
        child: child,
      ),
    );
  }
}

/// [child] cut to [shape] over a blur of what is behind, with a shadow
/// outside it and a thin light rim along its edge. The fill is
/// [child]'s own: give it a [Glass.tint] colour.
class GlassShape extends StatelessWidget {
  const GlassShape({
    super.key,
    required this.shape,
    required this.child,
    this.blur = Glass.blur,
    this.shadow = true,
  });

  final CustomClipper<Path> shape;
  final Widget child;

  /// The soft shadow under the glass; off for glass lying flat on a list.
  final bool shadow;

  /// How much what is behind is blurred; 0 skips the blur, for glass
  /// over a plain background (each blur is a pass over the screen every
  /// frame, too dear for every row of a list).
  final double blur;

  // The same widgets either way, so what is inside keeps its state when
  // the design is switched.
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: GlassStore.instance,
        builder: (context, glass, _) => CustomPaint(
          painter: shadow ? ClipShadowPainter(shape) : null,
          foregroundPainter: glass ? _RimPainter(shape) : null,
          child: ClipPath(
            clipper: shape,
            child: blur <= 0
                ? child
                : BackdropFilter(
                    enabled: glass,
                    filter: Glass.filterFor(blur),
                    child: child,
                  ),
          ),
        ),
      );
}

/// The glass's edge catching the light.
class _RimPainter extends CustomPainter {
  const _RimPainter(this.shape);

  final CustomClipper<Path> shape;

  /// How far the polished edge reaches in: the bright line, and the soft
  /// light inside it.
  static const _line = 1.2;
  static const _glow = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getClip(size);
    final bounds = Offset.zero & size;
    // Light catches the edge where it turns towards it, top left and
    // bottom right, as on iOS; elsewhere the rim is barely there. Screen
    // blending lightens what is under it instead of painting it white.
    Shader light(double peak, double low) => SweepGradient(
          center: Alignment.center,
          colors: [
            for (final a in [low, peak * 0.7, low, peak, low])
              Colors.white.withValues(alpha: a),
          ],
          stops: const [0.0, 0.125, 0.4, 0.625, 1.0],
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
          ..blendMode = BlendMode.screen
          ..shader = light(0.35, 0.04),
      )
      // The bright line on the edge; half of it is clipped away.
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 2
          ..blendMode = BlendMode.screen
          ..shader = light(0.6, 0.1),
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
