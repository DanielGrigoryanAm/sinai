import 'package:flutter/material.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The one look for empty and error states, everywhere: an icon in a
/// round badge, a title and a softer line under it, centred a little above
/// the middle; optionally a text button (retry, refresh).
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(32, 0, 32, 120),
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Bottom padding lifts it above the middle, where the keyboard and
  /// floating controls leave room.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.backgroundSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: colors.secondary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleSmall.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle case final subtitle?) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: text.bodyLarge.copyWith(
                  fontSize: 15,
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              DialogButton(
                label: actionLabel!,
                kind: DialogButtonKind.soft,
                compact: true,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
