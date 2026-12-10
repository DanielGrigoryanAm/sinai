import 'package:flutter/material.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:flutter/services.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// One block of a settings-like screen: a small label, a rounded glass
/// card of [rows].
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    this.label,
    required this.rows,
  });

  final String? label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Text(
              label!.toUpperCase(),
              style: text.bodySmall.copyWith(
                fontSize: 12,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
        // Glass like the notches and sheets: what is behind shows
        // through blurred, with a polished rim.
        GlassShape(
          shape: const RoundedGlassShape(16),
          child: Material(
            color: Glass.tint(colors.backgroundSecondary),
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.border,
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A row of a [SettingsSection]: an icon or mark, its text, and something
/// on the right; 52 high unless told otherwise.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    this.leading,
    required this.child,
    this.trailing,
    this.onTap,
    this.color,
    this.height = 52,
  });

  /// Taller for rows with two lines (a group and its member count).
  final double height;

  final Widget? leading;

  /// Usually a [Text]; a field for rows one types into.
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Text and icon colour, e.g. red for signing out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final tint = color ?? colors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IconTheme.merge(
            data: IconThemeData(size: 20, color: color ?? colors.secondary),
            child: DefaultTextStyle.merge(
              style: text.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
                color: tint,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: Row(
                children: [
                  if (leading != null) ...[
                    SizedBox.square(
                      dimension: 24,
                      child: Center(child: leading),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: child),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small button on the right of a [SettingsRow] that does the row's
/// thing ("Save", "Join"), with a spinner while it is busy.
class SettingsRowAction extends StatelessWidget {
  const SettingsRowAction({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  final String label;

  /// Null greys it out.
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => DialogButton(
        label: label,
        kind: DialogButtonKind.primary,
        compact: true,
        loading: busy,
        onPressed: busy ? null : onTap,
      );
}

/// A text field filling a [SettingsRow], without a frame of its own.
class SettingsField extends StatelessWidget {
  const SettingsField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.letterSpacing,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;

  /// Spaces out codes.
  final double? letterSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      cursorColor: colors.secondary,
      textCapitalization: textCapitalization,
      textInputAction: TextInputAction.done,
      inputFormatters: inputFormatters,
      style: text.bodyLarge.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: letterSpacing,
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: text.bodyLarge.copyWith(
          color: colors.textSecondary,
          letterSpacing: 0,
        ),
        border: InputBorder.none,
      ),
    );
  }
}
