import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chats/plus_place.dart';
import 'package:sinai/features/chats/widgets/drop_tab.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// One choice of [NewChatMenu]: a small round button with a label.
class NewChatAction {
  const NewChatAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// The + button of the chats list: a tab out of a side screen edge, like
/// the ones at the top but a little bigger. Held, it comes off as a drop
/// and can be put elsewhere on either edge ([DropTab]; kept in
/// [PlusPlace]). A tap lifts small buttons out of it, each with its label,
/// up or, near the top of the screen, down; the + turns into ×.
/// [animation] runs 0 (shut) to 1 (open) and is driven by the screen,
/// which also dims the list behind.
///
/// Fills the screen; only the buttons take touches.
class NewChatMenu extends StatelessWidget {
  const NewChatMenu({
    super.key,
    required this.animation,
    required this.actions,
    required this.onToggle,
    required this.onLift,
    required this.top,
    required this.screenBottom,
  });

  final Animation<double> animation;

  /// Nearest to the + button first.
  final List<NewChatAction> actions;
  final VoidCallback onToggle;

  /// The + is being moved: the menu should shut.
  final VoidCallback onLift;

  /// The button stays below this (the top tabs).
  final double top;

  /// The bottom of the free room without the keyboard: the button's place
  /// is counted from it, so it comes back when the keyboard goes.
  final double screenBottom;

  static const _tabHeight = DropTab.height;
  static const _miniSize = 44.0;

  /// Extra space between the item circles and the screen edge.
  static const _edgeRoom = 12.0;
  static const _gap = 14.0;

  /// The + sits this far from the screen edge.
  static const _plusFromEdge = DropTab.centreFromEdge;

  /// The tab's bottom above the screen's bottom safe area.
  static const bottomGap = 8.0;

  /// The delay between two items: [most], or less when there are many, so
  /// the last one still ends by 1 ([spread] is what is left after one
  /// item's own run).
  double _step(double most, double spread) =>
      actions.length < 2 ? 0 : math.min(most, spread / (actions.length - 1));

  /// How far the item [i]'s centre is from the + button's.
  static double _away(int i) =>
      _tabHeight / 2 + _gap + _miniSize / 2 + i * (_miniSize + _gap);

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) => ValueListenableBuilder(
        valueListenable: PlusPlace.instance,
        builder: (context, place, _) {
          // The room of the + button's centre, its curves counted.
          const half = _tabHeight / 2 + EdgeTab.fillet;
          final minY = top + half;
          double lowest(double bottom) =>
              math.max(minY, bottom - bottomGap - half);
          final full = lowest(screenBottom);
          final maxY =
              math.min(full, lowest(constraints.maxHeight - safeBottom));
          final y = math.min(minY + (full - minY) * place.height, maxY);

          final left = place.side == EdgeSide.left;
          final need = _away(actions.length - 1) + _miniSize / 2;
          final up = y - need >= MediaQuery.paddingOf(context).top ||
              y > constraints.maxHeight / 2;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, action) in actions.indexed.toList().reversed)
                Positioned(
                  left: left ? 0 : null,
                  right: left ? null : 0,
                  top: y + (up ? -_away(i) : _away(i)) - _miniSize / 2,
                  height: _miniSize,
                  child: _Item(
                    action: action,
                    left: left,
                    // The one nearest the + comes out first, the next
                    // follows. The steps fit any number of items: an
                    // Interval must end by 1.
                    animation: CurvedAnimation(
                      parent: animation,
                      curve: Interval(
                          i * _step(0.15, 0.3), 0.7 + i * _step(0.15, 0.3),
                          curve: Curves.easeOutBack),
                      reverseCurve: Interval(
                          i * _step(0.1, 0.4), 0.6 + i * _step(0.1, 0.4),
                          curve: Curves.easeIn),
                    ),
                    // Comes from the + button's centre to its own place.
                    rise: up ? _away(i) : -_away(i),
                  ),
                ),
              Positioned.fill(
                child: DropTab(
                  side: place.side,
                  centreY: y,
                  minY: minY,
                  maxY: maxY,
                  color: colors.secondary,
                  label: l10n.newChat,
                  onTap: onToggle,
                  onLift: onLift,
                  onPlaced: (side, y) => PlusPlace.instance.set(
                    side,
                    full > minY ? (y - minY) / (full - minY) : 1,
                  ),
                  child: RotationTransition(
                    // A quarter of a half turn: + becomes ×.
                    turns: Tween(begin: 0.0, end: 0.125).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOut),
                    ),
                    child: const PlusIcon(
                      size: 26,
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.action,
    required this.animation,
    required this.rise,
    required this.left,
  });

  final NewChatAction action;
  final Animation<double> animation;

  /// How far below its place it starts (above it when negative).
  final double rise;

  /// On the left screen edge: the circle before the label.
  final bool left;

  static const _inset = NewChatMenu._plusFromEdge -
      NewChatMenu._miniSize / 2 +
      NewChatMenu._edgeRoom;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return IgnorePointer(
          ignoring: t < 0.5,
          child: Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              // Starts inside the + button and moves to its place.
              offset: Offset(0, (1 - t) * rise),
              child: Transform.scale(
                scale: 0.4 + 0.6 * t.clamp(0.0, 1.0),
                alignment: left ? Alignment.centerLeft : Alignment.centerRight,
                child: child,
              ),
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(
          // A little further in than the + so the circles don't hug the
          // edge.
          left: left ? _inset : 0,
          right: left ? 0 : _inset,
        ),
        child: GestureDetector(
          onTap: action.onTap,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: left ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  action.label,
                  style: text.bodyLarge.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: NewChatMenu._miniSize,
                height: NewChatMenu._miniSize,
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(action.icon, size: 20, color: colors.secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
