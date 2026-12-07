import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chat/widgets/chat_alarm.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/features/chat/widgets/pinned_list.dart';
import 'package:sinai/features/chat/widgets/poll.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';
import 'package:sinai/l10n/l10n.dart';

/// The row a first-line icon opens under its line.
enum _Row { none, games, youtube }

/// The panel open under all the lines.
enum _Panel { none, todo, pinned, poll, alarm }

/// An icon of the menu and what it opens under its line when open.
class _Item {
  const _Item(
    this.key,
    this.icon, {
    this.opener = false,
    this.opens,
    this.opensSlots,
  });

  /// Names the slot of what it opens, so that keeps its state as the
  /// lines around it move.
  final String key;
  final Widget icon;

  /// It opens something under its line (now or later), which has a slot
  /// there to fold in and out of.
  final bool opener;

  /// Builds what is open under the icon's line, told how many icons that
  /// line has room for; null when nothing is open.
  final Widget Function(int slots)? opens;

  /// The room the opened line always takes, whatever line it lands on
  /// (the four games need a line of four); null takes the line's turn.
  final int? opensSlots;
}

/// The icons the notch shows when pulled down: four on the top line
/// (calls in chats of two, games, YouTube), the rest (the to-do list, the
/// pinned messages, the poll, the timer) in as few lines of four as they
/// need, shared out evenly with the longer lines on top, every line
/// centred: 3 stays 3, 4 is 4, 5 is 3 over 2, 6 is 3 over 3.
///
/// Games and YouTube open a row under the first line and push the rest
/// down: a row of
/// games (chess, tic-tac-toe, checkers, battleship; a game starts when picked), or
/// YouTube's paste button while the chat watches nothing (the player when
/// it does). The to-do list, the pinned messages, the poll and the timer
/// open one at a time under all the lines, so no icon moves for them;
/// opening any of these, a row or a game's board closes whatever else is
/// open. Tapping an icon again folds it back.
///
/// The first pull shows only the top line, with a small chevron under it
/// saying there is more; the next pull (or a tap on the chevron) brings
/// the other lines.
///
/// A game's board (once one is picked, or while one is played) takes the
/// place of everything under the top line, which stays. The games icon
/// then folds the board away and brings it back as it was.
class NotchMenu extends StatefulWidget {
  const NotchMenu({
    super.key,
    required this.onGame,
    required this.onYoutube,
    required this.todoPanel,
    required this.pinnedPanel,
    required this.pollPanel,
    required this.alarmPanel,
    required this.playing,
    this.gameTaken = false,
    required this.onToggleBoard,
    this.board,
    this.youtubeRow,
    this.onCall,
    this.expanded = true,
    this.onExpand,
  });

  /// All the lines are shown, not just the top one.
  final bool expanded;

  /// The chevron under the top line was tapped: show all the lines.
  final VoidCallback? onExpand;

  /// The game's board, shown under the top line in place of the rest;
  /// null while folded away or with no game.
  final Widget? board;

  /// A game is being played: the games icon shows its board, not the
  /// row of games to pick from.
  final bool playing;

  /// Two others play a game of two: the four games of two say so instead
  /// of starting one over theirs (blot still opens a room).
  final bool gameTaken;

  /// Folds the board away, or brings it back.
  final VoidCallback onToggleBoard;

  /// A call was picked, with video or without; null hides both (chats of
  /// more than two).
  final void Function(bool video)? onCall;

  /// A game was picked.
  final ValueChanged<ChatGameType> onGame;

  /// YouTube was picked while the chat watches a video: show it.
  final VoidCallback onYoutube;

  /// The chat's to-do list, as wide as a line of four icons.
  final Widget Function(double width) todoPanel;

  /// The chat's pinned messages, as wide as a line of four icons.
  final Widget Function(double width) pinnedPanel;

  /// The chat's poll, or the form to start one; as wide as a line of four.
  final Widget Function(double width) pollPanel;

  /// The chat's timer or alarm, as wide as a line of four.
  final Widget Function(double width) alarmPanel;

  /// The row under the icons for YouTube (the paste button); null while
  /// the chat watches a video, so YouTube opens it instead.
  final Widget? youtubeRow;

  @override
  State<NotchMenu> createState() => _NotchMenuState();
}

class _NotchMenuState extends State<NotchMenu>
    with SingleTickerProviderStateMixin {
  // Arranging the icons: a long press on one (not the calls) picks it up,
  // the others shake to show they make room, and it is dropped on another
  // one's place; letting go ends it. The order is this phone's, kept
  // between chats and launches.

  /// The movable icons' keys in the user's order; null keeps the default.
  static List<String>? _order;
  static const _orderKey = 'notch_menu_order';
  static bool _orderLoaded = false;

  /// The icons can be moved and shake.
  bool _arranging = false;

  /// The icon being carried.
  String? _carried;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void initState() {
    super.initState();
    if (!_orderLoaded) {
      _orderLoaded = true;
      SharedPreferences.getInstance().then((prefs) {
        _order = prefs.getStringList(_orderKey);
        if (mounted && _order != null) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _startArranging(String key) {
    HapticFeedback.mediumImpact();
    setState(() {
      _arranging = true;
      _carried = key;
    });
    _shake.repeat();
  }

  void _stopArranging() {
    _shake
      ..stop()
      ..value = 0;
    setState(() {
      _arranging = false;
      _carried = null;
    });
  }

  /// Puts the carried icon in [target]'s place, the others moving over.
  void _moveTo(List<String> keys, String target) {
    final carried = _carried;
    if (carried == null || carried == target) return;
    final order = [...keys]..remove(carried);
    order.insert(keys.indexOf(target), carried);
    HapticFeedback.selectionClick();
    _reflow(() => _order = order);
  }

  /// The carried icon was let go where it is now: the others stop
  /// shaking.
  void _dropped() {
    if (!mounted || !_arranging) return;
    _stopArranging();
    _saveOrder();
  }

  void _saveOrder() {
    final order = _order;
    if (order == null) return;
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setStringList(_orderKey, order));
  }

  /// Each movable icon's own key, so its drag survives a move.
  final _movables = <String, GlobalKey>{};

  /// [item]'s icon, which can be picked up and moved unless [fixed].
  Widget _movable(_Item item, List<String> keys, {required bool fixed}) {
    final glide = _glide(item);
    if (fixed) return glide;
    final carried = _carried == item.key;
    final icon = AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        if (!_arranging || carried) return child!;
        // Each icon a little out of step with the others: a wobble and a
        // small hop, so it is plain they can be moved.
        final phase = keys.indexOf(item.key) * 1.3;
        final t = _shake.value * 2 * math.pi + phase;
        return Transform.translate(
          offset: Offset(0, 1.2 * math.sin(2 * t)),
          child: Transform.rotate(angle: 0.09 * math.sin(t), child: child),
        );
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: _arranging && !carried ? 0.92 : 1,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          // The place the carried icon will drop into: a faint ghost.
          opacity: carried ? 0.2 : 1,
          // While carried nothing under it opens.
          child: IgnorePointer(ignoring: _arranging, child: glide),
        ),
      ),
    );
    final feedback = Transform.scale(
      scale: 1.3,
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surface,
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: IgnorePointer(child: item.icon),
        ),
      ),
    );

    // Kept by a global key: moving to another line must not end the drag.
    return KeyedSubtree(
      key: _movables.putIfAbsent(item.key, GlobalKey.new),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (d) {
          _moveTo(keys, item.key);
          return true;
        },
        builder: (context, _, __) => LongPressDraggable<String>(
          data: item.key,
          delay: const Duration(milliseconds: 350),
          hapticFeedbackOnStart: false,
          onDragStarted: () => _startArranging(item.key),
          onDragEnd: (_) => _dropped(),
          feedback: feedback,
          child: icon,
        ),
      ),
    );
  }

  _Row _row = _Row.none;

  /// The one panel open under all the lines: the to-do list, the pinned
  /// messages, the poll or the timer; opening one closes the other.
  _Panel _panel = _Panel.none;

  /// Opens [panel], closing whatever else is open, or folds it back.
  void _togglePanel(_Panel panel) {
    final open = _panel != panel;
    _reflow(() {
      _panel = open ? panel : _Panel.none;
      if (open) _row = _Row.none;
    });
    if (open) _foldBoard();
  }

  /// One thing open at a time: the game's board folds away for another.
  void _foldBoard() {
    if (widget.board != null) widget.onToggleBoard();
  }

  /// The games icon with a game on: brings the board back, closing what
  /// else is open, or folds it away.
  void _toggleBoard() {
    if (widget.board == null) {
      _reflow(() {
        _row = _Row.none;
        _panel = _Panel.none;
      });
    }
    widget.onToggleBoard();
  }

  static const _duration = Duration(milliseconds: 260);
  static const _gap = 6.0;

  /// A line of four icons; every line is laid out in this width.
  static const _lineWidth = 4 * NotchMenuIcon.size + 3 * _gap;

  /// A line of three starts this far in, between the icons of the four.
  static const _threeInset = (NotchMenuIcon.size + _gap) / 2;

  /// Opens [row] under the first line, or folds it back when it is open.
  void _toggle(_Row row) {
    final open = _row != row;
    _reflow(() {
      _row = open ? row : _Row.none;
      if (open) _panel = _Panel.none;
    });
    if (open) _foldBoard();
  }

  /// Blot was tapped: its two kinds of room show under it.
  bool _blotModes = false;

  static const _blotColor = Color(0xFF0F6B67);

  /// Starts [type]: its board replaces the row of games.
  void _pick(ChatGameType type) {
    if (widget.gameTaken && !type.isBlot) {
      showToast(l10n.gameInProgress);
      return;
    }
    setState(() {
      _row = _Row.none;
      _blotModes = false;
    });
    widget.onGame(type);
  }

  /// Each icon's own key, so it moves between lines instead of being
  /// built anew, and glides there.
  final _glides = <String, GlobalKey<_GlideState>>{};

  Widget _glide(_Item item) => _Glide(
        key: _glides.putIfAbsent(item.key, GlobalKey<_GlideState>.new),
        child: item.icon,
      );

  /// Changes what is open; the icons the change moves glide to their new
  /// places from where they are.
  void _reflow(VoidCallback change) {
    for (final key in _glides.values) {
      key.currentState?.remember();
    }
    setState(change);
  }

  /// Grows and shrinks with a fade, for what comes and goes in the menu.
  Widget _animated(Key key, Widget child) => AnimatedSize(
        key: key,
        duration: _duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: _duration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, -0.4),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: child,
        ),
      );

  /// [icons] in a line with room for [slots] (four or three), from its
  /// left, so a line not full keeps its icons over the ones above.
  Widget _line(List<Widget> icons, int slots) => SizedBox(
        width: _lineWidth,
        child: Padding(
          padding: EdgeInsets.only(left: slots == 3 ? _threeInset : 0),
          child: Row(spacing: _gap, children: icons),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final calls = widget.onCall;
    final items = [
      if (calls != null) ...[
        _Item(
          'call',
          NotchMenuIcon(
            // The Uicons subsets have no solid phone.
            icon: Icons.call_rounded,
            label: l10n.call,
            color: const Color(0xFF2FB463),
            onTap: () => calls(false),
          ),
        ),
        _Item(
          'video',
          NotchMenuIcon(
            icon: Icons.videocam_rounded,
            label: l10n.videoCall,
            color: const Color(0xFF2F8CE0),
            onTap: () => calls(true),
          ),
        ),
      ],
      _Item(
        'games',
        NotchMenuIcon(
          icon: AppIcons.games,
          label: l10n.games,
          color: const Color(0xFF7C4DFF),
          selected: _row == _Row.games || widget.board != null,
          onTap: widget.board != null || widget.playing
              ? _toggleBoard
              : () => _toggle(_Row.games),
        ),
        opener: true,
        opensSlots: 4,
        opens: _row != _Row.games
            ? null
            : (slots) => Column(mainAxisSize: MainAxisSize.min, children: [
                  _line([
                    NotchMenuIcon(
                      icon: AppIcons.chess,
                      label: l10n.chess,
                      color: const Color(0xFF8D5524),
                      onTap: () => _pick(ChatGameType.chess),
                    ),
                    NotchMenuIcon(
                      icon: AppIcons.ticTacToe,
                      label: l10n.ticTacToe,
                      color: const Color(0xFF1E88E5),
                      onTap: () => _pick(ChatGameType.ticTacToe),
                    ),
                    NotchMenuIcon(
                      icon: AppIcons.checkers,
                      label: l10n.checkers,
                      color: const Color(0xFFE53935),
                      onTap: () => _pick(ChatGameType.checkers),
                    ),
                    NotchMenuIcon(
                      icon: AppIcons.battleship,
                      label: l10n.battleship,
                      color: const Color(0xFF2F8CE0),
                      onTap: () => _pick(ChatGameType.sea),
                    ),
                  ], slots),
                  // The fifth game on a line of its own.
                  const SizedBox(height: _gap),
                  _line([
                    NotchMenuIcon(
                      icon: AppIcons.blot,
                      label: l10n.blotTitle,
                      color: _blotColor,
                      selected: _blotModes,
                      onTap: () => setState(() => _blotModes = !_blotModes),
                    ),
                  ], slots),
                  // Blot's two rooms: places picked, or drawn.
                  _animated(
                    const ValueKey('blotModes'),
                    !_blotModes
                        ? const SizedBox(width: _lineWidth)
                        : Padding(
                            padding: const EdgeInsets.only(top: _gap),
                            child: _line([
                              NotchMenuIcon(
                                icon: Icons.event_seat_rounded,
                                label: l10n.blotSeatsPick,
                                color: _blotColor,
                                onTap: () => _pick(ChatGameType.blot),
                              ),
                              NotchMenuIcon(
                                icon: Icons.casino_rounded,
                                label: l10n.blotSeatsRandom,
                                color: _blotColor,
                                onTap: () => _pick(ChatGameType.blotRandom),
                              ),
                            ], slots),
                          ),
                  ),
                ]),
      ),
      _Item(
        'youtube',
        NotchMenuIcon(
          icon: AppIcons.youtube,
          label: 'YouTube',
          color: const Color(0xFFFF0000),
          selected: _row == _Row.youtube && widget.youtubeRow != null,
          onTap: widget.youtubeRow == null
              ? widget.onYoutube
              : () => _toggle(_Row.youtube),
        ),
        opener: true,
        opens: _row == _Row.youtube && widget.youtubeRow != null
            ? (_) => widget.youtubeRow!
            : null,
      ),
      _Item(
        'todo',
        NotchMenuIcon(
          icon: todoIcon,
          label: l10n.todoList,
          color: todoColor,
          selected: _panel == _Panel.todo,
          onTap: () => _togglePanel(_Panel.todo),
        ),
      ),
      _Item(
        'pinned',
        NotchMenuIcon(
          icon: AppIcons.pin,
          label: l10n.pinned,
          color: pinnedColor,
          selected: _panel == _Panel.pinned,
          onTap: () => _togglePanel(_Panel.pinned),
        ),
      ),
      _Item(
        'poll',
        NotchMenuIcon(
          icon: pollIcon,
          label: l10n.poll,
          color: pollColor,
          selected: _panel == _Panel.poll,
          onTap: () => _togglePanel(_Panel.poll),
        ),
      ),
      _Item(
        'alarm',
        NotchMenuIcon(
          icon: alarmIcon,
          label: l10n.alarmMenu,
          color: alarmColor,
          selected: _panel == _Panel.alarm,
          onTap: () => _togglePanel(_Panel.alarm),
        ),
      ),
    ];

    // What an icon opens is the next line; its slot is always there (empty when closed) so it can fold
    // away with an animation.
    // The calls stay first; the others in the user's order.
    const fixedKeys = {'call', 'video'};
    final fixed = [
      for (final it in items)
        if (fixedKeys.contains(it.key)) it
    ];
    final movable = [
      for (final it in items)
        if (!fixedKeys.contains(it.key)) it,
    ];
    final order = _order;
    if (order != null) {
      int rank(_Item it) {
        final i = order.indexOf(it.key);
        return i < 0 ? order.length + movable.indexOf(it) : i;
      }

      movable.sort((a, b) => rank(a).compareTo(rank(b)));
    }
    items
      ..clear()
      ..addAll([...fixed, ...movable]);
    final keys = [for (final it in movable) it.key];
    Widget icon(_Item it) =>
        _movable(it, keys, fixed: fixedKeys.contains(it.key));

    // The top line takes four; the rest go in as few lines of four as
    // they need, shared out evenly with the longer lines on top (an
    // upside-down pyramid: 3 then 2, 4 then 3), every line centred.
    final sizes = [if (items.isNotEmpty) items.length < 4 ? items.length : 4];
    final rest0 = items.length - (sizes.isEmpty ? 0 : sizes.first);
    if (rest0 > 0) {
      final count = (rest0 + 3) ~/ 4;
      for (var l = 0; l < count; l++) {
        sizes.add(rest0 ~/ count + (l < rest0 % count ? 1 : 0));
      }
    }

    final children = <Widget>[];
    // Where the top line and the rows it opens end.
    int? topEnd;
    var i = 0;
    for (var line = 0; line < sizes.length; line++) {
      final take = items.skip(i).take(sizes[line]).toList();
      i += take.length;
      children.add(
        Padding(
          key: ValueKey('line$line'),
          padding: EdgeInsets.only(top: line == 0 ? 0 : _gap),
          // A single line not full is centred, like the notch.
          child: line == 0 && i >= items.length
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [for (final it in take) icon(it)],
                )
              : SizedBox(
                  width: _lineWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: _gap,
                    children: [for (final it in take) icon(it)],
                  ),
                ),
        ),
      );
      for (final it in take) {
        final opens = it.opens;
        if (!it.opener) continue;
        children.add(
          _animated(
            ValueKey('open-${it.key}'),
            opens == null
                ? const SizedBox(key: ValueKey('none'), width: 0)
                : Padding(
                    key: const ValueKey('open'),
                    padding: const EdgeInsets.only(top: _gap),
                    child: opens(it.opensSlots ?? 4),
                  ),
          ),
        );
      }
      topEnd ??= children.length;
    }

    // The other lines, or the chevron that brings them.
    final rest = children.sublist(topEnd ?? children.length);
    children.removeRange(topEnd ?? children.length, children.length);
    final folded = !widget.expanded && rest.isNotEmpty;
    children.add(
      _animated(
        const ValueKey('rest'),
        folded
            ? const SizedBox(key: ValueKey('none'), width: 0)
            : Column(
                key: const ValueKey('all'),
                mainAxisSize: MainAxisSize.min,
                children: rest,
              ),
      ),
    );

    // The open panel goes under all the lines, so no icon moves for it.
    children.add(
      _animated(
        const ValueKey('panel'),
        switch (_panel) {
          _Panel.none => const SizedBox(key: ValueKey('none'), width: 0),
          final panel => Padding(
              key: ValueKey(panel),
              padding: const EdgeInsets.only(top: _gap + 2),
              child: switch (panel) {
                _Panel.todo => widget.todoPanel(_lineWidth),
                _Panel.pinned => widget.pinnedPanel(_lineWidth),
                _Panel.poll => widget.pollPanel(_lineWidth),
                _ => widget.alarmPanel(_lineWidth),
              },
            ),
        },
      ),
    );

    if (rest.isNotEmpty) {
      children.add(
        _animated(
          const ValueKey('chevron'),
          folded
              ? _MoreChevron(
                  key: const ValueKey('more'), onTap: widget.onExpand)
              : const SizedBox(key: ValueKey('none'), width: 0),
        ),
      );
    }

    // The finger lifting anywhere in the menu ends arranging, even if
    // the icon's own draggable missed it.
    return Listener(
      onPointerUp: (_) => _dropped(),
      onPointerCancel: (_) => _dropped(),
      child: _menu(children),
    );
  }

  Widget _menu(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          children.first,
          // Under the top line: the board, or the rest of the lines. The
          // one going away goes at once (the lines' icons have global keys,
          // so two copies can't fade across); the other fades in as the
          // size follows.
          AnimatedSize(
            duration: _duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.board != null),
              tween: Tween(begin: 0, end: 1),
              duration: _duration,
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, -12 * (1 - t)),
                  child: child,
                ),
              ),
              child: widget.board != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: _gap),
                      child: widget.board,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: children.sublist(1),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small chevron pointing down under the top line: pull again (or tap)
/// for the other icons.
class _MoreChevron extends StatelessWidget {
  const _MoreChevron({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox(
        width: 48,
        height: 18,
        child: CustomPaint(painter: _ChevronPainter()),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  static const _width = 14.0;
  static const _height = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(const Offset(0, 1));
    final paint = Paint()
      ..color = Colors.black.withAlpha(70)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - _width / 2, c.dy - _height / 2)
        ..lineTo(c.dx, c.dy + _height / 2)
        ..lineTo(c.dx + _width / 2, c.dy - _height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => false;
}

/// A round icon of a notch's menu: a light tint of [color] behind it,
/// stronger with a ring when [selected].
class NotchMenuIcon extends StatelessWidget {
  const NotchMenuIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.selected = false,
  });

  /// The circle's width and height.
  static const size = 38.0;

  final IconData icon;

  /// The icon's own color; its circle is a light tint of it.
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Solid, so the clear glass and its halo don't grey it.
            color: Color.alphaBlend(
              color.withAlpha(selected ? 70 : 32),
              Colors.white,
            ),
            border: selected ? Border.all(color: color, width: 1.5) : null,
          ),
          alignment: Alignment.center,
          child: GlassHalo.none(
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

/// Slides its child from where it was on screen to where a change of the
/// layout put it, after [_GlideState.remember] was called before that
/// change.
class _Glide extends StatefulWidget {
  const _Glide({super.key, required this.child});

  final Widget child;

  @override
  State<_Glide> createState() => _GlideState();
}

class _GlideState extends State<_Glide> with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: _NotchMenuState._duration,
  )..addListener(() => _render?.markNeedsPaint());

  _RenderGlide? _render;

  /// Where it was laid out on screen when last painted.
  Offset? _painted;

  /// Where it was seen before the change, until it is painted after it.
  Offset? _seen;

  /// How far from its place the glide starts.
  Offset _from = Offset.zero;

  /// Found its new place in this frame's paint; the glide starts with the
  /// next frame (no animation may start during paint), and meanwhile it
  /// stays where it was.
  bool _starting = false;

  /// Its distance from its place now.
  Offset get offset => _starting
      ? _from
      : _from * (1 - Curves.easeOutCubic.transform(_move.value));

  /// Notes where it is seen now, before a change of the layout.
  void remember() {
    if (_painted case final painted?) _seen = painted + offset;
    // Not painted in the next frame: it didn't move.
    SchedulerBinding.instance.addPostFrameCallback((_) => _seen = null);
  }

  /// Painted at [at] (its place, without the glide).
  void _paintedAt(Offset at) {
    _painted = at;
    final seen = _seen;
    if (seen == null) return;
    _seen = null;
    final from = seen - at;
    if (from.distance < 0.5) return;
    _from = from;
    _starting = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _starting = false;
      _move.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _GlidePaint(state: this, child: widget.child);
}

class _GlidePaint extends SingleChildRenderObjectWidget {
  const _GlidePaint({required this.state, super.child});

  final _GlideState state;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      state._render = _RenderGlide(state);

  @override
  void updateRenderObject(BuildContext context, _RenderGlide renderObject) {
    renderObject.state = state;
    state._render = renderObject;
  }
}

/// Paints its child moved by the glide and takes touches there; finds
/// its new place on screen while painting, the moment it is known.
class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this.state);

  _GlideState state;

  @override
  void paint(PaintingContext context, Offset offset) {
    state._paintedAt(localToGlobal(Offset.zero));
    final child = this.child;
    if (child != null) context.paintChild(child, offset + state.offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: state.offset,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final o = state.offset;
    transform.translateByDouble(o.dx, o.dy, 0, 1);
  }
}
