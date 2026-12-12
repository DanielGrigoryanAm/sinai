import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/theme/color_theme.dart';

/// The app's on/off switch, the same on iPhone and Android: a clear glass
/// pill with a light rim, filled with the accent when on, and a glossy
/// white knob that slides across. Tap or swipe it.
class GlassSwitch extends StatelessWidget {
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.color,
  });

  final bool value;

  /// Null: shown faded and doesn't react.
  final ValueChanged<bool>? onChanged;

  /// The fill when on; the accent when null.
  final Color? color;

  static const _width = 52.0;
  static const _height = 32.0;
  static const _pad = 3.0;
  static const _knob = _height - 2 * _pad;
  static const _duration = Duration(milliseconds: 220);

  void _set(bool next) {
    if (onChanged == null || next == value) return;
    HapticFeedback.selectionClick();
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final on = color ?? context.colorTheme.secondary;
    final enabled = onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => _set(!value) : null,
        onHorizontalDragEnd: enabled
            ? (d) {
                final v = d.primaryVelocity ?? 0;
                if (v.abs() > 50) _set((v > 0) != rtl);
              }
            : null,
        child: AnimatedOpacity(
          duration: _duration,
          opacity: enabled ? 1 : 0.5,
          child: SizedBox(
            width: _width,
            height: _height,
            child: Stack(
              children: [
                // The track: clear glass off, the accent on; light from the
                // top, a white rim and a faint dark line around it.
                AnimatedContainer(
                  duration: _duration,
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_height / 2),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: value
                          ? [
                              Color.lerp(on, Colors.white, 0.25)!,
                              on,
                            ]
                          : [
                              Colors.black.withAlpha(30),
                              Colors.black.withAlpha(14),
                            ],
                    ),
                    border: Border.all(
                      color: Colors.white.withAlpha(value ? 120 : 200),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(18),
                        spreadRadius: 0.6,
                      ),
                    ],
                  ),
                ),
                // A gloss over the top half of the track.
                Positioned(
                  left: 6,
                  right: 6,
                  top: 2,
                  height: _height / 2 - 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_height / 2),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withAlpha(value ? 70 : 90),
                          Colors.white.withAlpha(0),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedAlign(
                  duration: _duration,
                  curve: Curves.easeOutBack,
                  alignment: value != rtl
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(_pad),
                    child: Container(
                      width: _knob,
                      height: _knob,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.white, Color(0xFFE9EEF0)],
                        ),
                        border: Border.all(
                          color: Colors.white,
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(45),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            spreadRadius: 0.5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
