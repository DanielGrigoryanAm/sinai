import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/chat_alarm.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/features/chat/widgets/pinned_list.dart';
import 'package:sinai/features/chat/widgets/poll.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';
import 'package:sinai/l10n/l10n.dart';

/// The row a first-line icon opens under its line.
enum _Row { none, games, youtube }

/// An icon of the menu and what it opens under its line when open.
class _Item {
  const _Item(this.key, this.icon, {this.opener = false, this.opens});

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
}

/// The icons the notch shows when pulled down, in lines of four and three
/// by turns, a line of three sitting between the icons of the four:
/// calls (in chats of two), games, YouTube, then the to-do list, the
/// pinned messages and the poll on the next line, the timer on the one
/// after.
///
/// What an icon opens takes the next line and pushes the rest down, and
/// the lines after it keep taking four and three by turns: games opens a
/// row of games (chess, tic-tac-toe, checkers; a game starts when
/// picked), YouTube its paste button while the chat watches nothing (the
/// player when it does), the to-do list the list, the pin the pinned
/// messages. Tapping the icon again
/// folds it back.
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
    this.pollWaits = false,
    required this.playing,
    required this.onToggleBoard,
    this.board,
    this.youtubeRow,
    this.onCall,
  });

  /// The game's board, shown under the top line in place of the rest;
  /// null while folded away or with no game.
  final Widget? board;

  /// A game is being played: the games icon shows its board, not the
  /// row of games to pick from.
  final bool playing;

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

  /// The poll waits on this user's vote: it starts open.
  final bool pollWaits;

  /// The row under the icons for YouTube (the paste button); null while
  /// the chat watches a video, so YouTube opens it instead.
  final Widget? youtubeRow;

  @override
  State<NotchMenu> createState() => _NotchMenuState();
}

class _NotchMenuState extends State<NotchMenu> {
  _Row _row = _Row.none;
  bool _todo = false;
  bool _pins = false;
  late bool _poll = widget.pollWaits;
  bool _alarm = false;

  static const _duration = Duration(milliseconds: 260);
  static const _gap = 6.0;

  /// A line of four icons; every line is laid out in this width.
  static const _lineWidth = 4 * NotchMenuIcon.size + 3 * _gap;

  /// A line of three starts this far in, between the icons of the four.
  static const _threeInset = (NotchMenuIcon.size + _gap) / 2;

  /// Opens [row] under the first line, or folds it back when it is open.
  void _toggle(_Row row) => _reflow(() {
        _row = _row == row ? _Row.none : row;
      });

  /// Starts [type]: its board replaces the row of games.
  void _pick(ChatGameType type) {
    setState(() => _row = _Row.none);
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
              ? widget.onToggleBoard
              : () => _toggle(_Row.games),
        ),
        opener: true,
        opens: _row != _Row.games
            ? null
            : (slots) => _line([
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
                ], slots),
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
          selected: _todo,
          onTap: () => _reflow(() => _todo = !_todo),
        ),
        opener: true,
        opens: _todo ? (_) => widget.todoPanel(_lineWidth) : null,
      ),
      _Item(
        'pinned',
        NotchMenuIcon(
          icon: AppIcons.pin,
          label: l10n.pinned,
          color: pinnedColor,
          selected: _pins,
          onTap: () => _reflow(() => _pins = !_pins),
        ),
        opener: true,
        opens: _pins ? (_) => widget.pinnedPanel(_lineWidth) : null,
      ),
      _Item(
        'poll',
        NotchMenuIcon(
          icon: pollIcon,
          label: l10n.poll,
          color: pollColor,
          selected: _poll,
          onTap: () => _reflow(() => _poll = !_poll),
        ),
        opener: true,
        opens: _poll ? (_) => widget.pollPanel(_lineWidth) : null,
      ),
      _Item(
        'alarm',
        NotchMenuIcon(
          icon: alarmIcon,
          label: l10n.alarmMenu,
          color: alarmColor,
          selected: _alarm,
          onTap: () => _reflow(() => _alarm = !_alarm),
        ),
        opener: true,
        opens: _alarm ? (_) => widget.alarmPanel(_lineWidth) : null,
      ),
    ];

    // Lines of four and three by turns. What an icon opens is the next
    // line; its slot is always there (empty when closed) so it can fold
    // away with an animation.
    final children = <Widget>[];
    var line = 0;
    for (var i = 0; i < items.length;) {
      final slots = line.isEven ? 4 : 3;
      final take = items.skip(i).take(slots).toList();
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
                  children: [for (final it in take) _glide(it)],
                )
              : _line([for (final it in take) _glide(it)], slots),
        ),
      );
      line++;
      for (final it in take) {
        final opens = it.opens;
        if (!it.opener) continue;
        final slotsThere = line.isEven ? 4 : 3;
        children.add(
          _animated(
            ValueKey('open-${it.key}'),
            opens == null
                ? const SizedBox(key: ValueKey('none'), width: 0)
                : Padding(
                    key: const ValueKey('open'),
                    padding: const EdgeInsets.only(top: _gap),
                    child: opens(slotsThere),
                  ),
          ),
        );
        if (opens != null) line++;
      }
    }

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
            color: color.withAlpha(selected ? 70 : 32),
            border: selected ? Border.all(color: color, width: 1.5) : null,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: color),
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
