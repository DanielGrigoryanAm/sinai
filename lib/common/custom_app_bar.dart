import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// The app's screen header, drawn like the chat's: the title in a notch
/// hanging from the top edge, the back tab growing out of the left edge
/// and an optional action tab out of the right one (see [EdgeTab]). Unlike
/// the chat's notch, this one can't be pulled down.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;

  /// In the notch; without it the notch is a small droplet.
  final String? title;
  final VoidCallback? onBackPressed;

  /// A tab on the right edge, e.g. "Reset".
  final IconData? actionIcon;
  final String? actionTooltip;
  final VoidCallback? onAction;

  /// Shown under the bar, e.g. tabs.
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    this.showBackButton = false,
    this.title,
    this.onBackPressed,
    this.actionIcon,
    this.actionTooltip,
    this.onAction,
    this.bottom,
  });

  /// Below the status bar, as tall as the chat's notch, whose bottom the
  /// tabs line up with.
  static const height = 58.0;

  /// The droplet shown when there is no title, as in a folded chat notch.
  static const _dropWidth = 56.0;
  static const _dropHeight = 22.0;

  /// Where the bar ends, from the top of the screen. Screens that let their
  /// content scroll under the bar (`extendBodyBehindAppBar: true`, so it
  /// shows on both sides of the notch, as in a chat) start it this low.
  /// Takes a context above the Scaffold.
  static double extentOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + height;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final barHeight = top + height;
    final hasAction = actionIcon != null && onAction != null;
    const shape = NotchShape(0);

    final notch = ConstrainedBox(
      constraints: BoxConstraints(
        // Keeps to the space between the side tabs.
        maxWidth: math.max(
          _dropWidth + 2 * NotchShape.fillet,
          width - 2 * (EdgeTab.width + 6),
        ),
        minWidth: _dropWidth + 2 * NotchShape.fillet,
      ),
      child: CustomPaint(
        painter: ClipShadowPainter(shape),
        child: ClipPath(
          clipper: shape,
          child: ColoredBox(
            color: Colors.white,
            child: title == null
                ? SizedBox(height: top + _dropHeight)
                : Padding(
                    // The title lines up with the tabs' bodies.
                    padding: EdgeInsets.fromLTRB(
                      NotchShape.fillet + 14,
                      barHeight - EdgeTab.tabHeight,
                      NotchShape.fillet + 14,
                      0,
                    ),
                    child: SizedBox(
                      height: EdgeTab.tabHeight,
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleLarge.copyWith(
                            fontSize: 16,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      // Clear beside the notch and the tabs, as in a chat: what scrolls
      // under the bar shows there, and taps there reach it.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: barHeight,
              child: Stack(
                // The tabs' curves reach past the bar.
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Align(alignment: Alignment.topCenter, child: notch),
                  ),
                  if (showBackButton)
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: EdgeTab(
                        side: EdgeSide.left,
                        icon: AppIcons.arrowLeft,
                        tooltip: l10n.back,
                        // Also leaves screens opened with Navigator.push.
                        onTap: onBackPressed ??
                            () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  // Its curve is below it, so its body lines up with the
                  // back tab's.
                  if (hasAction)
                    Positioned(
                      right: 0,
                      top: barHeight - EdgeTab.tabHeight,
                      child: EdgeTab(
                        side: EdgeSide.right,
                        icon: actionIcon!,
                        tooltip: actionTooltip ?? '',
                        onTap: onAction!,
                      ),
                    ),
                ],
              ),
            ),
            // Tabs under the bar stay solid.
            if (bottom != null)
              ColoredBox(color: colors.backgroundPrimary, child: bottom!),
          ],
        ),
      ),
    );
  }
}
