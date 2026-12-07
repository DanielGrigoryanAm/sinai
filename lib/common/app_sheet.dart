import 'package:flutter/material.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// Shows [builder]'s content in a sheet that rises from the bottom like
/// the chat's notch hangs from the top: as wide as its content (centred,
/// the sides left open) unless [wide], flowing into the bottom edge with
/// concave curves, a bar on top saying it can be pulled down.
///
/// The sheet keeps the home indicator's room itself, so a SafeArea inside
/// adds nothing at the bottom.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool wide = false,
  bool isScrollControlled = false,
  bool enableDrag = true,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      barrierColor: Glass.overlayBarrier,
      elevation: 0,
      // The sheet sizes itself, but stays under the status bar.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).top -
            12,
      ),
      builder: (context) => AppSheet(wide: wide, child: builder(context)),
    );

/// The sheet of [showAppSheet].
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child, this.wide = false});

  final Widget child;
  final bool wide;

  /// The narrowest a sheet as wide as its content gets.
  static const _minWidth = 240.0;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    const shape = BottomNotchShape();
    const f = NotchShape.fillet;

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The same bar as under the notch.
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(45),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Flexible(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: child,
          ),
        ),
      ],
    );
    if (!wide) {
      body = IntrinsicWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _minWidth),
          child: body,
        ),
      );
    }

    return Align(
      alignment: Alignment.bottomCenter,
      // As tall as the sheet, not the screen: the modal route measures
      // this to tell how far a swipe down went, and lets it close only
      // past half of it.
      heightFactor: 1,
      // The same clear glass as the chat's notch.
      child: GlassShape(
        shape: shape,
        blur: Glass.chatBlur,
        child: ColoredBox(
          color: Glass.tint(Glass.overlayTint, opacity: Glass.overlayOpacity),
          child: OverlayGlassContent(
            child: Padding(
              // The curves take the outer [f]; the content keeps clear of
              // the round edge.
              padding: EdgeInsets.fromLTRB(f + 8, 0, f + 8, bottom),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}

/// The notch turned over: rises from the bottom edge and flows into it
/// with concave curves on both sides, round at the top.
class BottomNotchShape extends CustomClipper<Path> with GlassEdge {
  const BottomNotchShape();

  @override
  AxisDirection get attachedTo => AxisDirection.down;

  static const _radius = 24.0;

  @override
  Path getClip(Size size) {
    const f = NotchShape.fillet;
    const r = _radius;
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, h)
      ..quadraticBezierTo(f, h, f, h - f)
      ..lineTo(f, r)
      ..quadraticBezierTo(f, 0, f + r, 0)
      ..lineTo(w - f - r, 0)
      ..quadraticBezierTo(w - f, 0, w - f, r)
      ..lineTo(w - f, h - f)
      ..quadraticBezierTo(w - f, h, w, h)
      ..close();
  }

  @override
  bool shouldReclip(BottomNotchShape oldClipper) => false;
}

/// A row of a sheet: an icon in [color] and a label, with an optional
/// mark at the end; as wide as it needs, so the sheet can be narrow.
class SheetAction extends StatelessWidget {
  const SheetAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.labelColor,
    this.round = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// The icon's color; the accent when null.
  final Color? color;
  final Color? labelColor;

  /// The icon sits in a light circle of its color.
  final bool round;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final c = color ?? colors.secondary;
    final glyph = Icon(icon, size: round ? 20 : 24, color: c);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            if (round)
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.withAlpha(32),
                ),
                child: glyph,
              )
            else
              SizedBox(width: 28, height: 28, child: glyph),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: context.textTheme.bodyLarge.copyWith(
                  color: labelColor ?? colors.textPrimary,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
