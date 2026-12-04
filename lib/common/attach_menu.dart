import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// One choice of [showAttachMenu].
class AttachOption<T> {
  const AttachOption({
    required this.value,
    required this.icon,
    required this.color,
    required this.label,
  });

  final T value;
  final IconData icon;

  /// The circle behind the icon.
  final Color color;
  final String label;
}

/// Pops [options] up as bubbles over [anchor] (the paperclip), one above
/// the other, the first nearest to it; a tap on one picks it, a tap
/// anywhere else closes them.
Future<T?> showAttachMenu<T>({
  required BuildContext context,
  required GlobalKey anchor,
  required List<AttachOption<T>> options,
}) {
  final box = anchor.currentContext?.findRenderObject() as RenderBox?;
  final rect =
      box == null ? Rect.zero : box.localToGlobal(Offset.zero) & box.size;
  HapticFeedback.selectionClick();
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    // Keeps the focus, and so the keyboard, on the message field: the
    // bubbles are placed over the paperclip where it is now.
    requestFocus: false,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withAlpha(40),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, _) =>
        _AttachBubbles(anchor: rect, options: options, animation: animation),
  );
}

class _AttachBubbles<T> extends StatelessWidget {
  const _AttachBubbles({
    required this.anchor,
    required this.options,
    required this.animation,
  });

  final Rect anchor;
  final List<AttachOption<T>> options;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final n = options.length;
    return Stack(
      children: [
        Positioned(
          // Lined up with the paperclip, just over the field.
          left: anchor.left,
          bottom: height - anchor.top + 14,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = n - 1; i >= 0; i--)
                Padding(
                  padding: EdgeInsets.only(top: i == n - 1 ? 0 : 10),
                  // The nearest one first, the others after it.
                  child: _Rise(
                    animation: CurvedAnimation(
                      parent: animation,
                      curve: Interval(
                        i / (n + 1),
                        1,
                        curve: Curves.easeOutBack,
                      ),
                      reverseCurve: Curves.easeIn,
                    ),
                    child: _Bubble(option: options[i]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Grows out of the bottom left corner, from the paperclip, as it fades in.
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: Transform.scale(
              scale: 0.6 + 0.4 * t,
              alignment: Alignment.bottomLeft,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _Bubble<T> extends StatelessWidget {
  const _Bubble({required this.option});

  final AttachOption<T> option;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Material(
      color: colors.backgroundSecondary,
      shape: const StadiumBorder(),
      elevation: 6,
      shadowColor: Colors.black.withAlpha(90),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => Navigator.of(context).pop(option.value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 7, 18, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: option.color,
                ),
                child: Icon(option.icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(
                option.label,
                style: context.textTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
