import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/notch_stretch.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/l10n/l10n.dart';

/// A screen header like [CustomAppBar], but its notch can be pulled down,
/// as in a chat: it then shows [menu] (a row of icons) under the title;
/// a swipe up folds it back, a tap on the title toggles it. With a back
/// tab on the left.
///
/// Laid over the screen's body (in a Stack), not as the Scaffold's app
/// bar, so the icons can be tapped below the bar's height. The body starts
/// [extentOf] down, which follows the menu.
class PullNotchBar extends StatefulWidget {
  const PullNotchBar({
    super.key,
    required this.title,
    required this.menu,
    this.initiallyOpen = true,
    this.onOpenChanged,
  });

  final String title;
  final Widget menu;
  final bool initiallyOpen;

  /// The menu was shown or folded away.
  final ValueChanged<bool>? onOpenChanged;

  /// Where the title's row ends below the status bar: high enough that
  /// the folded notch (title and grabber) ends level with the back tab,
  /// as in a chat.
  static const height = ChatHeader.tabsBottom - _grabberRoom;

  /// How much the open menu adds under the title.
  static const menuHeight = 38.0 + 6 + 10;

  /// Where the header ends from the top of the screen, open or folded.
  static double extentOf(BuildContext context, {required bool open}) =>
      MediaQuery.paddingOf(context).top +
      height +
      (open ? menuHeight : 0) +
      _grabberRoom;

  static const _grabber = 4.0;
  static const _grabberGap = 7.0;
  static const _grabberRoom = _grabber + _grabberGap;

  @override
  State<PullNotchBar> createState() => PullNotchBarState();
}

class PullNotchBarState extends State<PullNotchBar>
    with TickerProviderStateMixin, NotchStretch, SimpleNotchPull {
  late bool _open = widget.initiallyOpen;

  @override
  bool get notchOpen => _open;

  @override
  void setNotchOpen(bool open) => _set(open);

  /// Shows or folds the menu, e.g. on a tap beside the notch.
  void set(bool open) => _set(open);

  void _set(bool open) {
    if (open == _open) return;
    HapticFeedback.selectionClick();
    setState(() => _open = open);
    widget.onOpenChanged?.call(open);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final barHeight = top + PullNotchBar.height;
    const shape = NotchShape(0);
    const minWidth = 56.0 + 2 * NotchShape.fillet;

    final notch = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _set(!_open),
      // Down opens and then stretches like rubber, up folds (NotchStretch).
      onVerticalDragStart: notchDragStart,
      onVerticalDragUpdate: notchDragUpdate,
      onVerticalDragEnd: notchDragEnd,
      onVerticalDragCancel: notchDragEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: math.max(minWidth, width - 2 * (EdgeTab.width + 6)),
          minWidth: minWidth,
        ),
        child: CustomPaint(
          painter: ClipShadowPainter(shape),
          child: ClipPath(
            clipper: shape,
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  NotchShape.fillet + 14,
                  barHeight - EdgeTab.tabHeight,
                  NotchShape.fillet + 14,
                  0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: EdgeTab.tabHeight,
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleLarge.copyWith(
                            fontSize: 16,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: _open
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(top: 6, bottom: 10),
                              // Taps on the icons stay in the menu.
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {},
                                child: widget.menu,
                              ),
                            )
                          : const SizedBox(width: 0),
                    ),
                    // The stretch while pulled further than it opens.
                    SizedBox(height: pull),
                    // A home-indicator bar hinting that it can be pulled.
                    Container(
                      width: 36,
                      height: PullNotchBar._grabber,
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: PullNotchBar._grabberGap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(alignment: Alignment.topCenter, child: notch),
          // At the same level as a chat's back tab.
          Positioned(
            left: 0,
            top: top +
                ChatHeader.tabsBottom -
                EdgeTab.tabHeight -
                EdgeTab.fillet,
            child: EdgeTab(
              side: EdgeSide.left,
              icon: AppIcons.arrowLeft,
              tooltip: l10n.back,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ],
      ),
    );
  }
}
