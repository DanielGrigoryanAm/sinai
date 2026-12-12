import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The app's dialogs: the same light glass as the notches and sheets, a
/// rounded card in the middle of the screen that grows in, with big
/// rounded buttons instead of system text buttons.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  HapticFeedback.selectionClick();
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Glass.overlayBarrier,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, _, __) => builder(context),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// A glass card for [showAppDialog]: an optional round [icon], [title],
/// [message] or any [content], then [actions] (see [DialogButton]) side by
/// side when there are two, one under the other otherwise.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.icon,
    this.iconColor,
    this.title,
    this.message,
    this.content,
    this.actions = const [],
    this.stackActions,
  });

  final IconData? icon;

  /// The icon and its circle; the accent when null.
  final Color? iconColor;
  final String? title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;

  /// One button under the other; by default when there aren't exactly
  /// two.
  final bool? stackActions;

  static const _radius = 28.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final accent = iconColor ?? colors.secondary;
    final stacked = stackActions ?? actions.length != 2;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.only(bottom: keyboard),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            // The same clear glass as the chat's notch: what is behind
            // shows through, text and icons keep a rim of the glass.
            child: GlassShape(
              shape: const RoundedGlassShape(_radius),
              blur: Glass.chatBlur,
              child: Material(
                color: Glass.tint(Glass.overlayTint,
                    opacity: Glass.overlayOpacity),
                child: OverlayGlassContent(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (icon != null) ...[
                          Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: accent.withAlpha(36),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: accent, size: 26),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (title != null)
                          Text(
                            title!,
                            textAlign: TextAlign.center,
                            style: text.titleLarge.copyWith(
                              fontSize: 20,
                              height: 1.25,
                            ),
                          ),
                        if (message != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            message!,
                            textAlign: TextAlign.center,
                            style: text.bodyLarge.copyWith(
                              fontSize: 15,
                              height: 1.4,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                        if (content != null) ...[
                          SizedBox(height: title == null ? 0 : 16),
                          content!,
                        ],
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          if (stacked)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 8,
                              children: actions,
                            )
                          else
                            Row(
                              spacing: 10,
                              children: [
                                for (final a in actions) Expanded(child: a),
                              ],
                            ),
                        ],
                      ],
                    ),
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

/// How a [DialogButton] looks.
enum DialogButtonKind {
  /// Filled with the accent: the main choice.
  primary,

  /// Filled red: deleting, leaving.
  destructive,

  /// Red text on a light red glass: a dangerous choice that isn't the
  /// main one.
  destructiveSoft,

  /// Light glass with dark text: Cancel and the like.
  plain,

  /// The accent's text on a light accent glass: a secondary action.
  soft,
}

/// The app's button: in dialogs, sheets and screens. [compact] is a small
/// pill for a row (Let back, Edit), [large] the main button of a screen.
class DialogButton extends StatelessWidget {
  const DialogButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = DialogButtonKind.plain,
    this.icon,
    this.compact = false,
    this.iconOnly = false,
    this.large = false,
    this.loading = false,
    this.trailingIcon,
    this.color,
    this.stacked = false,
  });

  /// The [icon] in a round accent badge above a smaller label, for a row
  /// of narrow buttons (Message, Call, Video on a profile).
  final bool stacked;

  /// Taller, with bigger text: the main button of a screen.
  final bool large;

  /// A spinner instead of the label; the button doesn't fade meanwhile.
  final bool loading;

  /// After the label (an arrow, say).
  final IconData? trailingIcon;

  /// Replaces the accent of [DialogButtonKind.primary] and
  /// [DialogButtonKind.soft] (a feature's own colour: the alarm, polls).
  final Color? color;

  /// Only the [icon]; [label] is read out by screen readers.
  final bool iconOnly;

  final String label;
  final VoidCallback? onPressed;
  final DialogButtonKind kind;

  /// Before the label.
  final IconData? icon;
  final bool compact;

  static const _red = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final accent = color ?? colors.secondary;
    final (fill, ink, border) = switch (kind) {
      DialogButtonKind.primary => (accent, Colors.white, null),
      DialogButtonKind.destructive => (_red, Colors.white, null),
      // The soft kinds are mostly white: a thin see-through tint darkens
      // under a sheet's barrier and the glass, and the text gets lost;
      // a little shows through so they don't glare.
      DialogButtonKind.destructiveSoft => (
          Color.alphaBlend(_red.withAlpha(34), Colors.white.withAlpha(140)),
          _red,
          _red.withAlpha(70),
        ),
      DialogButtonKind.plain => (
          Colors.white.withAlpha(165),
          colors.textPrimary,
          Colors.white.withAlpha(200),
        ),
      DialogButtonKind.soft => (
          Color.alphaBlend(accent.withAlpha(44), Colors.white.withAlpha(140)),
          // A shade darker than the accent, to read on the light fill.
          Color.lerp(accent, Colors.black, 0.2)!,
          accent.withAlpha(80),
        ),
    };
    final radius = compact ? 12.0 : (large ? 18.0 : 16.0);
    final height = stacked ? 72.0 : (compact ? 36.0 : (large ? 56.0 : 50.0));
    final iconSize = compact ? 16.0 : (large ? 22.0 : 20.0);
    final enabled = onPressed != null || loading;
    final filled = kind == DialogButtonKind.primary ||
        kind == DialogButtonKind.destructive;
    final material = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: border == null ? BorderSide.none : BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed == null || loading
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed!();
              },
        child: SizedBox(
          height: height,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 12),
            child: loading
                ? Center(
                    widthFactor: 1,
                    child: SizedBox.square(
                      dimension: iconSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: ink,
                      ),
                    ),
                  )
                : stacked
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4,
                        children: [
                          // A round badge in the accent: the plain
                          // glass stays clear and the action still shows.
                          if (icon != null)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent,
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withAlpha(70),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: SizedBox.square(
                                dimension: 32,
                                child:
                                    Icon(icon, size: 17, color: Colors.white),
                              ),
                            ),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisSize:
                            compact ? MainAxisSize.min : MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 8,
                        children: [
                          if (icon != null)
                            Icon(icon, size: iconSize, color: ink),
                          if (!iconOnly)
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: compact ? 14 : (large ? 17 : 16),
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                          if (trailingIcon != null)
                            Icon(trailingIcon, size: iconSize, color: ink),
                        ],
                      ),
          ),
        ),
      ),
    );
    // Filled buttons glow in their colour; the light ones are glass like
    // the sheets: a blur of what is behind, a polished rim, a soft shadow.
    final button = filled
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: fill.withAlpha(90),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: material,
          )
        : GlassShape(shape: RoundedGlassShape(radius), child: material);
    final shown = GlassHalo.none(
      child: enabled ? button : Opacity(opacity: 0.45, child: button),
    );
    return iconOnly
        ? Semantics(button: true, label: label, child: shown)
        : shown;
  }
}

/// A text field that sits well on the glass: light, rounded, no line.
class DialogTextField extends StatelessWidget {
  const DialogTextField({
    super.key,
    required this.controller,
    this.maxLength,
    this.multiline = false,
    this.onSubmitted,
    this.hint,
    this.secret = false,
  });

  final TextEditingController controller;

  /// A secret word: no suggestions, no capital, and the keyboard doesn't
  /// learn it (it would offer it to anyone typing later).
  final bool secret;
  final int? maxLength;
  final bool multiline;
  final ValueChanged<String>? onSubmitted;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.white.withAlpha(200)),
    );
    return TextField(
      controller: controller,
      autofocus: true,
      maxLength: maxLength,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 6 : 1,
      keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
      textCapitalization:
          secret ? TextCapitalization.none : TextCapitalization.sentences,
      autocorrect: !secret,
      enableSuggestions: !secret,
      enableIMEPersonalizedLearning: !secret,
      onSubmitted: multiline ? null : onSubmitted,
      cursorColor: colors.secondary,
      style: context.textTheme.bodyLarge.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white.withAlpha(170),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.secondary, width: 1.6),
        ),
        counterStyle: TextStyle(fontSize: 11, color: colors.textSecondary),
      ),
    );
  }
}

/// A rounded rectangle, for glass cards ([GlassShape]): dialogs, menus.
class RoundedGlassShape extends CustomClipper<Path> {
  const RoundedGlassShape(this.radius);

  final double radius;

  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );

  @override
  bool shouldReclip(RoundedGlassShape oldClipper) =>
      oldClipper.radius != radius;
}
