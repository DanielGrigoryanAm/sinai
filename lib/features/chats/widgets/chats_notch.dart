import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/notch_stretch.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The chats list's notch, hanging from the top edge like a chat's.
/// Folded it shows the title (the list shown: the main one or a
/// folder), with dots over it when there are folders to swipe to;
/// pulled down or tapped it shows [menu] (the folders).
///
/// Laid over the screen (in a Stack) at full size: the dim behind the
/// open notch catches taps to fold it, the rest of the screen stays
/// reachable while it is folded.
class ChatsNotch extends StatefulWidget {
  const ChatsNotch({
    super.key,
    required this.title,
    required this.sideRoom,
    this.search,
    this.menu,
    this.pages = 1,
    this.page = 0,
    this.onSwipe,
  });

  /// How many lists the title swipes between (the main one and the
  /// folders) and which one is shown: small dots over the title when
  /// there are two or more.
  final int pages;
  final int page;

  /// A swipe across the folded notch: +1 for the next list (swiped
  /// left), -1 for the one before.
  final ValueChanged<int>? onSwipe;

  /// Shown when pulled down (the folders), told to ask for the notch's
  /// whole width; without one the notch doesn't open.
  final Widget Function(ValueChanged<bool> wide)? menu;

  /// While searching: the search field, shown in place of the title; the
  /// notch then neither opens nor folds.
  final Widget? search;

  final String title;

  /// Kept free on each side of the folded notch (the profile button).
  final double sideRoom;

  /// Where the folded notch ends from the top of the screen: level with
  /// the bottom of the side tabs, as in a chat.
  static double extentOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + ChatHeader.tabsBottom;

  /// Where the title's row ends below the status bar: high enough that
  /// the title and the grabber end level with the tabs.
  static const _titleBottom = ChatHeader.tabsBottom - _grabberRoom;

  static const _grabber = 4.0;
  static const _grabberGap = 7.0;
  static const _grabberRoom = _grabber + _grabberGap;

  @override
  State<ChatsNotch> createState() => ChatsNotchState();
}

class ChatsNotchState extends State<ChatsNotch>
    with TickerProviderStateMixin, NotchStretch, SimpleNotchPull {
  bool _open = false;

  @override
  bool get notchOpen => _open;

  @override
  bool get notchCanOpen => widget.menu != null && widget.search == null;

  /// [ChatsNotch.menu] asked for the whole width.
  bool _wide = false;

  void _setWide(bool wide) {
    if (mounted && wide != _wide) setState(() => _wide = wide);
  }

  @override
  void setNotchOpen(bool open) => set(open);

  bool get isOpen => _open;

  /// Shows or folds the menu.
  void set(bool open) {
    final closed = widget.menu == null || widget.search != null;
    if (open == _open || (open && closed)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _open = open;
      if (!open) _wide = false;
    });
  }

  /// The way the last swipe went, so the new title comes in from that
  /// side.
  int _swipedBy = 1;

  /// The title, sliding in from the side swiped to when it changes.
  Widget _title(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(widget.title);
          final from = (incoming ? 1 : -1) * _swipedBy * 0.6;
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(begin: Offset(from, 0), end: Offset.zero)
                  .animate(animation),
              child: child,
            ),
          );
        },
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [...previous, if (current != null) current],
        ),
        child: Text(
          widget.title,
          key: ValueKey(widget.title),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              context.textTheme.titleLarge.copyWith(fontSize: 16, height: 1.2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    const shape = NotchShape(0);
    const minWidth = 56.0 + 2 * NotchShape.fillet;
    final search = widget.search;
    final barHeight = top + ChatsNotch._titleBottom;
    // Searching, the field takes the room between the side tabs.
    final narrow = math.max(minWidth, width - 2 * widget.sideRoom);

    final notch = GestureDetector(
      behavior: HitTestBehavior.opaque,
      // A tap opens it; open, taps inside are the menu's own (it folds
      // by a tap outside, a swipe up or the menu's Cancel).
      onTap: search != null || _open ? null : () => set(true),
      // Down opens and then stretches like rubber, up folds (NotchStretch);
      // with nothing to show it doesn't move.
      onVerticalDragStart: notchDragStart,
      onVerticalDragUpdate: notchDragUpdate,
      onVerticalDragEnd: notchDragEnd,
      onVerticalDragCancel: notchDragEnd,
      // Left and right swipe through the lists (the main one, folders).
      onHorizontalDragEnd: widget.onSwipe == null || search != null || _open
          ? null
          : (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() < 150) return;
              final step = v < 0 ? 1 : -1;
              _swipedBy = step;
              widget.onSwipe!(step);
            },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // As wide as what it shows, never wider: the folder editor
          // nearly the whole width, the folder icons their own.
          maxWidth: !_open
              ? narrow
              : _wide
                  ? width - 24
                  : narrow,
          minWidth: _open && _wide
              ? width - 24
              : search != null
                  ? narrow
                  : minWidth,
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
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: EdgeTab.tabHeight,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Center(
                                  widthFactor: search == null ? 1 : null,
                                  child: search ?? _title(context),
                                ),
                                // Which list of how many, over the title.
                                if (search == null && widget.pages > 1)
                                  Positioned(
                                    top: 3,
                                    child: _PageDots(
                                      count: widget.pages,
                                      index: widget.page,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_open && widget.menu != null)
                            widget.menu!(_setWide),
                        ],
                      ),
                    ),
                    // The stretch while pulled further than it opens.
                    SizedBox(height: pull),
                    // A home-indicator bar hinting that it can be pulled;
                    // with nothing to pull down it isn't drawn (its room
                    // stays, so the notch keeps level with the tabs).
                    Opacity(
                      opacity: search == null && widget.menu != null ? 1 : 0,
                      child: Container(
                        width: 36,
                        height: ChatsNotch._grabber,
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(45),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: ChatsNotch._grabberGap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Dims the list while open; a tap folds the notch.
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_open,
            child: GestureDetector(
              onTap: () => set(false),
              onVerticalDragUpdate: (d) {
                if (d.delta.dy < -4) set(false);
              },
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: _open ? 1 : 0,
                child: ColoredBox(
                  color: colors.backgroundPrimary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ),
        Align(alignment: Alignment.topCenter, child: notch),
      ],
    );
  }
}

/// Small dots, one per list, the shown one in the accent colour and a
/// little wider.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final accent = context.colorTheme.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: i == index ? 12 : 5,
            height: 5,
            decoration: BoxDecoration(
              color: i == index ? accent : Colors.black.withAlpha(40),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
