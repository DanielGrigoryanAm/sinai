import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chats/models/chat_summary.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The chats list's notch, hanging from the top edge like a chat's.
/// Folded it shows the title (and a count of chats where something goes
/// on now); pulled down or tapped it shows those chats ([live]: a move
/// waiting on the user, a video playing) in a list that scrolls when it
/// is long. Folded with something live, it hops every 10 seconds.
///
/// Laid over the screen (in a Stack) at full size: the dim behind the
/// open notch catches taps to fold it, the rest of the screen stays
/// reachable while it is folded.
class ChatsNotch extends StatefulWidget {
  const ChatsNotch({
    super.key,
    required this.title,
    required this.live,
    required this.onOpenLive,
    required this.sideRoom,
    this.search,
  });

  /// While searching: the search field, shown in place of the title; the
  /// notch then neither opens nor folds.
  final Widget? search;

  final String title;
  final List<ChatSummary> live;
  final ValueChanged<ChatSummary> onOpenLive;

  /// Kept free on each side of the folded notch (the profile button).
  final double sideRoom;

  /// Live chats shown at once; more scroll.
  static const visibleLive = 3;

  /// Where the folded notch ends from the top of the screen: level with
  /// the bottom of the side tabs, as in a chat.
  static double extentOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + ChatHeader.tabsBottom;

  /// Where the title's row ends below the status bar: high enough that
  /// the title, the count under it (when there is one) and the grabber
  /// end level with the tabs.
  static double _titleBottom({required bool count}) =>
      ChatHeader.tabsBottom - _grabberRoom - (count ? _countRoom : 0);

  static const _countRoom = 18.0;

  /// How far the count moves up into the title's row.
  static const _countLift = 9.0;

  static const _grabber = 4.0;
  static const _grabberGap = 7.0;
  static const _grabberRoom = _grabber + _grabberGap;

  @override
  State<ChatsNotch> createState() => ChatsNotchState();
}

class ChatsNotchState extends State<ChatsNotch>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  final _scroll = ScrollController();
  double _dy = 0;

  bool get isOpen => _open;

  /// Hops the folded notch every 10 seconds while something is live; each
  /// hop takes 300 ms, as in a chat.
  static const _hopEvery = Duration(seconds: 10);
  static const _hopUp = 300 / 10000;

  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: _hopEvery,
  )..addListener(() {
      // Rebuilds only during the hop, not for the rest of the wait.
      if (_hop.value < _hopUp * 1.2) setState(() {});
    });

  double get _hopOffset {
    final t = _hop.value;
    return t < _hopUp ? 10 * math.sin(math.pi * t / _hopUp) : 0;
  }

  @override
  void initState() {
    super.initState();
    _syncHop();
  }

  @override
  void didUpdateWidget(ChatsNotch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncHop();
  }

  void _syncHop() {
    final hop = !_open && widget.live.isNotEmpty && widget.search == null;
    if (hop && !_hop.isAnimating) {
      _hop.repeat();
    } else if (!hop && _hop.isAnimating) {
      _hop
        ..stop()
        ..value = 0;
    }
  }

  /// Shows or folds the live chats; with none there is nothing to open.
  void set(bool open) {
    final closed = widget.live.isEmpty || widget.search != null;
    if (open == _open || (open && closed)) return;
    HapticFeedback.selectionClick();
    setState(() => _open = open);
    _syncHop();
  }

  @override
  void dispose() {
    _hop.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    const shape = NotchShape(0);
    const minWidth = 56.0 + 2 * NotchShape.fillet;
    final live = widget.live;
    final search = widget.search;
    final showCount = search == null && live.isNotEmpty;
    final barHeight = top + ChatsNotch._titleBottom(count: showCount);
    // Searching, the field takes the room between the side tabs.
    final narrow = math.max(minWidth, width - 2 * widget.sideRoom);
    final scrolls = live.length > ChatsNotch.visibleLive;

    final notch = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: search != null ? null : () => set(!_open),
      onVerticalDragStart: (_) => _dy = 0,
      onVerticalDragUpdate: (d) {
        _dy += d.delta.dy;
        // One step each way: down shows the icons, up folds them.
        if (_dy > 24) set(true);
        if (_dy < -24) set(false);
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // Open, it takes nearly the whole width for the live rows.
          maxWidth: _open ? width - 24 : narrow,
          minWidth: _open && live.isNotEmpty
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
                    // The hop below stays out of this, or it would ease.
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: EdgeTab.tabHeight,
                            child: Center(
                              widthFactor: search == null ? 1 : null,
                              child: search ??
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleLarge
                                        .copyWith(fontSize: 16, height: 1.2),
                                  ),
                            ),
                          ),
                          // Under the title, so a long title and a big
                          // number never crowd each other.
                          if (!_open && showCount)
                            // Pulled up towards the title, which sits in
                            // the middle of its tab-high row.
                            Transform.translate(
                              offset: const Offset(0, -ChatsNotch._countLift),
                              child: _LiveCount(count: live.length),
                            ),
                          if (_open && live.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              // Three rows show; the rest scroll under them.
                              child: SizedBox(
                                height: _LiveRow.height *
                                    math.min(
                                        live.length, ChatsNotch.visibleLive),
                                // A thumb on the right, always shown when
                                // there is more: it says the list scrolls
                                // and how far.
                                child: RawScrollbar(
                                  controller: _scroll,
                                  thumbVisibility: scrolls,
                                  thickness: 4,
                                  radius: const Radius.circular(2),
                                  crossAxisMargin: 0,
                                  mainAxisMargin: 4,
                                  // Not the status bar's padding: the track
                                  // is the list itself.
                                  padding: EdgeInsets.zero,
                                  thumbColor: Colors.black.withAlpha(70),
                                  child: ListView.builder(
                                    controller: _scroll,
                                    // Room for the thumb beside the rows.
                                    padding: EdgeInsets.only(
                                        right: scrolls ? 10 : 0),
                                    itemExtent: _LiveRow.height,
                                    itemCount: live.length,
                                    itemBuilder: (context, i) => _LiveRow(
                                      chat: live[i],
                                      onTap: () => widget.onOpenLive(live[i]),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // A home-indicator bar hinting that it can be pulled.
                    Container(
                      width: 36,
                      height: ChatsNotch._grabber,
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(height: ChatsNotch._grabberGap + _hopOffset),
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

/// How many chats have something going on, in a small accent pill.
class _LiveCount extends StatelessWidget {
  const _LiveCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: context.colorTheme.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      // As wide as the number, not the notch.
      child: Center(
        widthFactor: 1,
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A chat where something goes on now: its photo, name and what it is
/// (your turn in a game, a video being watched). A tap opens it there.
class _LiveRow extends StatelessWidget {
  const _LiveRow({required this.chat, required this.onTap});

  final ChatSummary chat;
  final VoidCallback onTap;

  static const _youtubeRed = Color(0xFFE62117);

  static const height = 50.0;

  static (IconData, Color, String) _game(ChatGameType type) => switch (type) {
        ChatGameType.chess => (
            AppIcons.chess,
            const Color(0xFF8D5524),
            l10n.chess
          ),
        ChatGameType.checkers => (
            AppIcons.checkers,
            const Color(0xFFE53935),
            l10n.checkers
          ),
        ChatGameType.ticTacToe => (
            AppIcons.ticTacToe,
            const Color(0xFF1E88E5),
            l10n.ticTacToe
          ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final game = chat.turnGame;
    final (icon, color, what) = game != null
        ? (() {
            final (icon, color, name) = _game(game);
            return (icon, color, '${l10n.yourTurn} · $name');
          })()
        : (AppIcons.youtube, _youtubeRed, l10n.watchingYouTube);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            ChatAvatar(title: chat.title, photoUrl: chat.photoUrl, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    what,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(32),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 16, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
