import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// A sheet to pick any colour with a finger: shade and brightness on a
/// square, the hue on a strip under it. Gives the colour on Done, null
/// when closed.
Future<Color?> showColorPalette(BuildContext context, Color initial) =>
    showAppSheet<Color>(
      context: context,
      wide: true,
      // Dragging on the palette mustn't pull the sheet down.
      enableDrag: false,
      builder: (_) => _ColorPalette(initial: initial),
    );

class _ColorPalette extends StatefulWidget {
  const _ColorPalette({required this.initial});

  final Color initial;

  @override
  State<_ColorPalette> createState() => _ColorPaletteState();
}

class _ColorPaletteState extends State<_ColorPalette> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial.withAlpha(255));

  void _set(HSVColor hsv) {
    if (hsv == _hsv) return;
    setState(() => _hsv = hsv);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final color = _hsv.toColor();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.colorPaletteTitle,
                  style: context.textTheme.bodyLarge.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              // The colour as it is now.
              AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ShadePad(hsv: _hsv, onChanged: _set),
          const SizedBox(height: 18),
          _HueStrip(hsv: _hsv, onChanged: _set),
          const SizedBox(height: 20),
          DialogButton(
            label: l10n.done,
            kind: DialogButtonKind.primary,
            icon: AppIcons.check,
            onPressed: () => Navigator.of(context).pop(color),
          ),
        ],
      ),
    );
  }
}

/// Saturation left to right, brightness top to bottom, of the current hue.
class _ShadePad extends StatelessWidget {
  const _ShadePad({required this.hsv, required this.onChanged});

  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.4,
      child: LayoutBuilder(builder: (context, box) {
        final size = box.biggest;
        void at(Offset p) => onChanged(hsv
            .withSaturation((p.dx / size.width).clamp(0.0, 1.0))
            .withValue(1 - (p.dy / size.height).clamp(0.0, 1.0)));
        return GestureDetector(
          onPanDown: (d) => at(d.localPosition),
          onPanUpdate: (d) => at(d.localPosition),
          onPanEnd: (_) => HapticFeedback.selectionClick(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: CustomPaint(
              size: size,
              painter: _ShadePainter(hsv),
            ),
          ),
        );
      }),
    );
  }
}

class _ShadePainter extends CustomPainter {
  const _ShadePainter(this.hsv);

  final HSVColor hsv;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
          rect, Paint()..color = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor())
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Colors.white, Color(0x00FFFFFF)],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Colors.black],
          ).createShader(rect),
      );
    _knob(
      canvas,
      Offset(hsv.saturation * size.width, (1 - hsv.value) * size.height),
      hsv.toColor(),
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.hsv != hsv;
}

/// The hues of the rainbow; the knob picks one.
class _HueStrip extends StatelessWidget {
  const _HueStrip({required this.hsv, required this.onChanged});

  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: LayoutBuilder(builder: (context, box) {
        final width = box.maxWidth;
        void at(Offset p) =>
            onChanged(hsv.withHue((p.dx / width).clamp(0.0, 1.0) * 359.9));
        return GestureDetector(
          onPanDown: (d) => at(d.localPosition),
          onPanUpdate: (d) => at(d.localPosition),
          onPanEnd: (_) => HapticFeedback.selectionClick(),
          child: CustomPaint(
            size: Size(width, 32),
            painter: _HuePainter(hsv),
          ),
        );
      }),
    );
  }
}

class _HuePainter extends CustomPainter {
  const _HuePainter(this.hsv);

  final HSVColor hsv;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)),
      Paint()
        // Round the circle: red at both ends.
        ..shader = LinearGradient(colors: [
          for (var h = 0; h <= 360; h += 60)
            HSVColor.fromAHSV(1, (h % 360).toDouble(), 1, 1).toColor(),
        ]).createShader(rect),
    );
    _knob(
      canvas,
      Offset(hsv.hue / 360 * size.width, size.height / 2),
      HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
    );
  }

  @override
  bool shouldRepaint(_HuePainter old) => old.hsv != hsv;
}

/// A white ring with the picked colour in it.
void _knob(Canvas canvas, Offset c, Color color) {
  canvas
    ..drawCircle(
        c + const Offset(0, 1),
        13,
        Paint()
          ..color = const Color(0x40000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3))
    ..drawCircle(c, 13, Paint()..color = Colors.white)
    ..drawCircle(c, 10, Paint()..color = color);
}
