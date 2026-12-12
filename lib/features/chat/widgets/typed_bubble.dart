import 'package:flutter/material.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// What the other person of a direct chat is typing, live, at the bottom
/// of the messages where their message will appear: a pale bubble with a
/// blinking cursor. Nothing when [text] is null; it grows and shrinks as
/// the text does.
class TypedBubble extends StatelessWidget {
  const TypedBubble({super.key, required this.text});

  final String? text;

  /// A long draft shows its end, where the typing is.
  static const _shown = 300;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final style = context.textTheme.bodyLarge.copyWith(
      color: colors.readableOn(colors.theirBubble).textPrimary.withAlpha(150),
    );
    final typed = text;
    final shown = typed == null || typed.characters.length <= _shown
        ? typed
        : '…${typed.characters.takeLast(_shown)}';

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      alignment: Alignment.bottomLeft,
      child: shown == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.theirBubble.withAlpha(140),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withAlpha(170)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            ...emojiSpans(shown.trimRight()),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: _Cursor(
                                color: colors.secondary,
                                height: (style.fontSize ?? 16) * 1.2,
                              ),
                            ),
                          ],
                        ),
                        style: style,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// A thin bar that blinks after the typed text.
class _Cursor extends StatefulWidget {
  const _Cursor({required this.color, required this.height});

  final Color color;
  final double height;

  @override
  State<_Cursor> createState() => _CursorState();
}

class _CursorState extends State<_Cursor> with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        // On half the time, off the other half.
        opacity: _blink.drive(
          TweenSequence([
            TweenSequenceItem(tween: ConstantTween(1.0), weight: 1),
            TweenSequenceItem(tween: ConstantTween(0.0), weight: 1),
          ]),
        ),
        child: Container(
          width: 2,
          height: widget.height,
          margin: const EdgeInsets.only(left: 2),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      );
}
