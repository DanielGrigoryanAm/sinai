import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/marquee_text.dart';
import 'package:sinai/common/notch_stretch.dart';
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
    required this.onOpenChat,
    required this.sideRoom,
    this.search,
  });

  /// While searching: the search field, shown in place of the title; the
  /// notch then neither opens nor folds.
  final Widget? search;

  final String title;
  final List<ChatSummary> live;

  /// Opens a live chat on its video (a tap on a video's icon).
  final ValueChanged<ChatSummary> onOpenLive;

  /// Opens a chat as it is (a tap on its photo or name).
  final ValueChanged<ChatSummary> onOpenChat;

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
    with TickerProviderStateMixin, NotchStretch, SimpleNotchPull {
  bool _open = false;
  final _scroll = ScrollController();

  @override
  bool get notchOpen => _open;

  @override
  bool get notchCanOpen => widget.live.isNotEmpty && widget.search == null;

  @override
  void setNotchOpen(bool open) => set(open);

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

  /// The chat whose game is played right in the notch; null shows the
  /// list.
  ChatSummary? _playing;

  @override
  void didUpdateWidget(ChatsNotch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncHop();
    // Nothing left to show once the last move is made.
    if (_open && _playing == null && widget.live.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.live.isEmpty) set(false);
      });
    }
  }

  /// The move is made: back to the list, or folded if it's empty.
  void _donePlaying() {
    if (!mounted) return;
    final code = _playing?.code;
    setState(() => _playing = null);
    if (widget.live.every((c) => c.code == code)) set(false);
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
    setState(() {
      _open = open;
      if (!open) _playing = null;
    });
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
    // The open list: about two thirds of the screen.
    final listWidth = math.max(narrow, (width - 24) * 0.65);
    final scrolls = live.length > ChatsNotch.visibleLive;

    final notch = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: search != null ? null : () => set(!_open),
      // Down opens and then stretches like rubber, up folds (NotchStretch);
      // with nothing to show it doesn't move.
      onVerticalDragStart: notchDragStart,
      onVerticalDragUpdate: notchDragUpdate,
      onVerticalDragEnd: notchDragEnd,
      onVerticalDragCancel: notchDragEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // Open, it takes nearly the whole width for the live rows.
          // The wide boards (chess, checkers) take nearly all of it; the
          // list two thirds (long names run); tic-tac-toe its own width.
          maxWidth: !_open
              ? narrow
              : _playing != null
                  ? width - 24
                  : listWidth,
          minWidth: _open && _playing != null
              ? (_playing!.turnGame?.isWide ?? false)
                  ? width - 24
                  : minWidth
              : _open && live.isNotEmpty
                  ? listWidth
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
                          if (_open && _playing != null)
                            _InlineGame(
                              key: ValueKey(_playing!.code),
                              chat: _playing!,
                              boardSize:
                                  width - 24 - 2 * (NotchShape.fillet + 14),
                              onDone: _donePlaying,
                              onOpenChat: () => widget.onOpenChat(_playing!),
                            )
                          else if (_open && live.isNotEmpty)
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
                                      onOpenChat: () =>
                                          widget.onOpenChat(live[i]),
                                      // A game is played right here; a
                                      // video opens in the chat.
                                      onIconTap: () => live[i].turnGame != null
                                          ? setState(() => _playing = live[i])
                                          : widget.onOpenLive(live[i]),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // The stretch while pulled further than it opens.
                    SizedBox(height: pull),
                    // A home-indicator bar hinting that it can be pulled;
                    // with nothing to pull down it isn't drawn (its room
                    // stays, so the notch keeps level with the tabs).
                    Opacity(
                      opacity: search == null && live.isNotEmpty ? 1 : 0,
                      child: Container(
                        width: 36,
                        height: ChatsNotch._grabber,
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(45),
                          borderRadius: BorderRadius.circular(2),
                        ),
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
  const _LiveRow({
    required this.chat,
    required this.onOpenChat,
    required this.onIconTap,
  });

  final ChatSummary chat;
  final VoidCallback onOpenChat;
  final VoidCallback onIconTap;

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

    return Row(
      children: [
        // The photo and name open the chat.
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onOpenChat,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: Row(
                children: [
                  ChatAvatar(
                      title: chat.title, photoUrl: chat.photoUrl, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A name too long for the row runs back and forth.
                        MarqueeText(
                          chat.title,
                          style: text.titleSmall.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        MarqueeText(
                          what,
                          style: text.bodySmall.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // The game's icon plays it right here; a video's opens it.
        Semantics(
          button: true,
          label: what,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onIconTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withAlpha(32),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 17, color: color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A live chat's game played right in the notch: its name, then the board,
/// kept current from the chat. Once the user has moved (the game no longer
/// waits on them) it waits a second, so the move can be seen, and calls
/// [onDone].
class _InlineGame extends StatefulWidget {
  const _InlineGame({
    super.key,
    required this.chat,
    required this.boardSize,
    required this.onDone,
    required this.onOpenChat,
  });

  final ChatSummary chat;
  final double boardSize;
  final VoidCallback onDone;
  final VoidCallback onOpenChat;

  @override
  State<_InlineGame> createState() => _InlineGameState();
}

class _InlineGameState extends State<_InlineGame> {
  StreamSubscription<Map<String, dynamic>?>? _sub;
  Map<String, dynamic>? _chat;
  bool _waited = false;
  Timer? _close;

  @override
  void initState() {
    super.initState();
    _sub = watchChat(widget.chat.code).listen((chat) {
      if (!mounted) return;
      if (chat == null) {
        widget.onDone();
        return;
      }
      final waits = ChatGames.waitsOnMe(chat);
      setState(() => _chat = chat);
      if (waits) {
        _waited = true;
      } else if (_waited || ChatGames.playing(chat) == null) {
        // Moved (or the game ended): a second to see it, then back.
        _close ??= Timer(const Duration(seconds: 1), widget.onDone);
      }
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _close?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Whose game it is; a tap opens that chat.
          GestureDetector(
            onTap: widget.onOpenChat,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChatAvatar(
                  title: widget.chat.title,
                  photoUrl: widget.chat.photoUrl,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.chat.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _chat == null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.secondary,
                    ),
                  ),
                )
              : ChatGames(
                  chatCode: widget.chat.code,
                  chat: _chat,
                  chessSize: widget.boardSize,
                ),
        ],
      ),
    );
  }
}
