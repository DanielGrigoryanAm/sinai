import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/common/notch_stretch.dart';
import 'package:sinai/common/tip_bubble.dart';
import 'package:sinai/common/tips.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chat/widgets/chat_alarm.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chat/widgets/notch_extras.dart';
import 'package:sinai/features/chat/widgets/notch_menu.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/features/chat/widgets/pinned_list.dart';
import 'package:sinai/l10n/l10n.dart';

/// Chat header: the back and menu buttons are tabs growing out of the
/// screen edges, with the chat name and status between them. Messages
/// scroll underneath and fade out behind it.
class ChatHeader extends StatefulWidget implements PreferredSizeWidget {
  const ChatHeader({
    super.key,
    required this.chatCode,
    required this.title,
    required this.status,
    required this.onBack,
    required this.onInfo,
    required this.onSearch,
    required this.onOpenMessage,
    this.guest = false,
  });

  static const height = 88.0;

  /// Where the side tabs' bodies end below the status bar; other screens
  /// with tabs (the chats list) put theirs at the same level.
  static const tabsBottom = 47.1 + 11;

  final String chatCode;
  final String title;
  final ValueListenable<ChatStatus?> status;
  final VoidCallback onBack;
  final VoidCallback onInfo;
  final VoidCallback onSearch;

  /// Scrolls to a message: a pinned one tapped in the menu.
  final ValueChanged<String> onOpenMessage;

  /// A group not joined yet: the name and status only; the notch doesn't
  /// open and there is no search or call.
  final bool guest;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  State<ChatHeader> createState() => _ChatHeaderState();
}

class _ChatHeaderState extends State<ChatHeader> {
  /// The chat document, which holds the game.
  Map<String, dynamic>? _chat;

  StreamSubscription<Map<String, dynamic>?>? _gameSub;

  @override
  void initState() {
    super.initState();
    final chat = watchChat(widget.chatCode);
    _gameSub = chat.listen((data) {
      if (mounted) setState(() => _chat = data);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _gameSub?.cancel();
    super.dispose();
  }

  String get title => widget.title;
  ValueListenable<ChatStatus?> get status => widget.status;
  VoidCallback get onBack => widget.onBack;
  VoidCallback get onInfo => widget.onInfo;

  /// Calls are only in a one-to-one chat, never in a group (even of two).
  bool get _canCall => _chat?['direct'] == true;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final colors = context.colorTheme;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;

    // The board takes the notch's full width but leaves the lower half of
    // the screen to the messages. The header spans the space above the
    // keyboard, so the board shrinks while it's open.
    final chessSize = math
        .min(
          // The notch's side margin inside its walls.
          width - 2 * (NotchShape.fillet + _notchInset),
          // Everything else in the notch: name, status, grabber and the
          // menu's top row of icons above the board.
          constraints.maxHeight / 2 - top - 105 - 48,
        )
        .clamp(120.0, double.infinity);
    // Pulled larger, a board grows to the notch's full width, as long as
    // some of the chat still shows under it.
    final boardMax = math.max(
      chessSize,
      math.min(
        width - 2 * (NotchShape.fillet + _notchInset),
        constraints.maxHeight - top - 105 - 48 - 140,
      ),
    );
    // Battleship's cells are tapped, so its field takes the notch's whole
    // width, as long as the screen above the keyboard has room for it.
    final seaSize = math
        .min(
          width - 2 * (NotchShape.fillet + _notchInset),
          constraints.maxHeight - top - 330,
        )
        .clamp(120.0, double.infinity);

    return Stack(
      // The fade reaches below the header; clipping would cut it as a line.
      clipBehavior: Clip.none,
      children: [
        // Fades the messages scrolling under the header.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top + ChatHeader.height + 24,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.chatBackground.withAlpha(80),
                    colors.chatBackground.withAlpha(35),
                    colors.chatBackground.withAlpha(0),
                  ],
                  stops: const [0, 0.6, 1],
                ),
              ),
            ),
          ),
        ),
        // The name and status hang from the top edge like a notch.
        // Not held to the header's height, so it can be pulled down.
        OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: _Notch(
            guest: widget.guest,
            narrowWidth: width - 2 * (EdgeTab.width + 6),
            wide: ChatGames.shown(_chat).isWide,
            boardResizable: ChatGames.shown(_chat) != ChatGameType.sea,
            top: 0,
            onTap: onInfo,
            board: (_, actions, scale) => ChatGames(
              chatCode: widget.chatCode,
              chat: _chat,
              chessSize: chessSize,
              seaSize: seaSize,
              maxSize: boardMax,
              scale: scale,
              actions: actions,
            ),
            boardHasActions: ChatGames.showsActions(_chat),
            watchPanel: (width) => WatchPanel(
              chatCode: widget.chatCode,
              chat: _chat,
              width: width,
            ),
            watchWidth: chessSize,
            watchMaxWidth: width - 2 * (NotchShape.fillet + _notchInset),
            alarmPanel: (width) => AlarmPanel(
              chatCode: widget.chatCode,
              chat: _chat,
              width: width,
            ),
            pinnedPanel: (width) => PinnedPanel(
              chatCode: widget.chatCode,
              chat: _chat,
              width: width,
              onOpen: widget.onOpenMessage,
            ),
            chat: _chat,
            watching: WatchState.fromChat(_chat) != null,
            chatCode: widget.chatCode,
            onStartGame: (type) =>
                ChatGames.startType(widget.chatCode, type, chat: _chat)
                    .then((_) => true, onError: (_) => false),
            status: status,
            waiting: ChatGames.waitsOnMe(_chat),
            // Two others playing: for this user there is no game on.
            gameTaken: ChatGames.takenByOthers(_chat),
            playing: ChatGames.playing(_chat) != null &&
                !ChatGames.takenByOthers(_chat),
            onRestart: () =>
                ChatGames.restart(widget.chatCode, _chat).catchError((_) {}),
            onCancel: () =>
                ChatGames.cancel(widget.chatCode, _chat).catchError((_) {}),
            onCall: _canCall
                ? (video) =>
                    CallService.instance.call(widget.chatCode, video: video)
                : null,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, top + 6, 18, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleLarge.copyWith(
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                  ValueListenableBuilder<ChatStatus?>(
                    valueListenable: status,
                    builder: (context, status, _) {
                      final line = AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          status?.text ?? '',
                          key: ValueKey(status?.text),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            fontWeight: status?.active ?? false
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: status?.active ?? false
                                ? colors.secondary
                                : colors.textSecondary,
                          ),
                        ),
                      );
                      // A waiting timer or alarm goes first, in orange.
                      final alarm = ChatAlarm.fromChat(_chat);
                      if (alarm == null || alarm.rang) return line;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AlarmCountdown(alarm: alarm),
                          if ((status?.text ?? '').isNotEmpty)
                            Text(
                              '  ·  ',
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.3,
                                color: colors.textSecondary,
                              ),
                            ),
                          Flexible(child: line),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        // Above the notch, which spreads under them to fit the chess board.
        Padding(
          // Raised so the tabs' bottom lines up with the notch's: the notch is
          // 6 + 31.1 (title 14 × 1.2, status 11 × 1.3) + 10 + 11 (grabber)
          // tall below the status bar, a tab
          // is curve + body tall.
          padding: EdgeInsets.only(
            top: (top +
                    ChatHeader.tabsBottom -
                    EdgeTab.tabHeight -
                    EdgeTab.fillet)
                .clamp(0, double.infinity),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EdgeTab(
                side: EdgeSide.left,
                icon: AppIcons.arrowLeft,
                tooltip: l10n.back,
                onTap: onBack,
              ),
              const Spacer(),
              // The left tab's curve is above it and this one's below, so
              // this one moves down by the curve to line up with it.
              if (!widget.guest)
                Padding(
                  padding: const EdgeInsets.only(top: EdgeTab.fillet),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // A direct chat has the call there instead of search
                      // (Daniel); a group has search.
                      if (_canCall)
                        EdgeTab(
                          side: EdgeSide.right,
                          icon: AppIcons.call,
                          tooltip: l10n.call,
                          onTap: () => CallService.instance
                              .call(widget.chatCode, video: false),
                          // Green, as a phone's call button.
                          child: const Icon(
                            AppIcons.call,
                            size: 20,
                            color: Color(0xFF34C759),
                          ),
                        )
                      // Not before the chat is known, so a direct chat
                      // doesn't flash search first.
                      else if (_chat != null)
                        EdgeTab(
                          side: EdgeSide.right,
                          icon: AppIcons.search,
                          tooltip: l10n.search,
                          onTap: widget.onSearch,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// White container hanging from the top edge, flowing into it with
/// concave curves on both sides, like a laptop's camera notch.
/// Side margin inside the notch's walls, for all it shows.
const _notchInset = 6.0;

class _Notch extends StatefulWidget {
  const _Notch({
    required this.child,
    required this.onTap,
    required this.top,
    required this.narrowWidth,
    required this.wide,
    this.boardResizable = false,
    required this.board,
    this.boardHasActions = false,
    required this.onStartGame,
    required this.watchPanel,
    required this.watchWidth,
    required this.watchMaxWidth,
    required this.pinnedPanel,
    required this.alarmPanel,
    required this.chat,
    required this.watching,
    required this.chatCode,
    required this.status,
    required this.waiting,
    required this.playing,
    this.gameTaken = false,
    required this.onRestart,
    required this.onCancel,
    this.onCall,
    this.guest = false,
  });

  /// Not joined yet: shows the name only, can't be pulled or tapped.
  final bool guest;

  /// Calls the other person; null when the chat isn't one of two.
  final void Function(bool video)? onCall;

  /// For the typing dots shown in the droplet.
  final ValueListenable<ChatStatus?> status;

  /// A game is being played: pulling further offers to restart or cancel it.
  final bool playing;

  /// Two others play a game of two: its board isn't shown, and the games
  /// row won't start one over it.
  final bool gameTaken;
  final VoidCallback onRestart;
  final VoidCallback onCancel;

  /// Width the notch keeps to between the side tabs.
  final double narrowWidth;

  /// The board needs the full width: the notch spreads out while showing it.
  final bool wide;

  /// The board shown can be pulled larger and pushed smaller (chess,
  /// checkers, tic-tac-toe; not battleship, already at full width).
  final bool boardResizable;

  /// Shown under the name while the notch is pulled far down; armed once
  /// it's pulled far enough that letting go starts a game. [actions] are
  /// the restart and cancel icons, for a board that wants them in its own
  /// row (battleship's placing) and says so with [boardHasActions];
  /// [scale] its size from smallest (0) to the notch's full width (1).
  final Widget Function(bool armed, List<Widget> actions, double scale) board;

  /// The board shows the restart and cancel icons itself.
  final bool boardHasActions;

  /// A game was picked in the pulled-down menu; false: it didn't start.
  final Future<bool> Function(ChatGameType type) onStartGame;

  /// The YouTube panel: a link to paste, or the shared player.
  final Widget Function(double width) watchPanel;
  final double watchWidth;

  /// The video pulled to its biggest: the notch's full width.
  final double watchMaxWidth;

  /// The chat's pinned messages, shown in the menu under their icon.
  final Widget Function(double width) pinnedPanel;

  /// The chat's timer or alarm, shown in the menu under its icon.
  final Widget Function(double width) alarmPanel;

  /// The chat as last loaded, handed to full screen.
  final Map<String, dynamic>? chat;

  /// The chat is watching a video together.
  final bool watching;

  /// To answer requests to open the player for this chat.
  final String chatCode;

  /// A game waits on this user: the notch hops to say so.
  final bool waiting;

  /// Where the curves start; 0 hangs it from the very top.
  final double top;
  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Notch> createState() => _NotchState();
}

/// Starts as a small droplet hanging from the top. Pulling it down grows
/// it into the full notch with the chat name; pushing it up shrinks it back.
/// Pulled past full size it stretches like rubber and wobbles back; pulled
/// far enough, it opens the game board. Pushing up closes the board.
class _NotchState extends State<_Notch>
    with TickerProviderStateMixin, NotchStretch {
  static const _grabber = 4.0;
  static const _grabberGap = 7.0;

  /// Droplet size below the status bar.
  static const _dropWidth = 56.0;
  static const _dropHeight = 22.0;

  /// How far to drag to go from droplet to notch.
  static const _openDistance = 110.0;

  /// Whether the notch was left open, remembered between chats and launches.
  static const _prefKey = 'chat_notch_open';
  static bool? _savedOpen;

  /// 0 is the droplet, 1 the full notch.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: _savedOpen ?? false ? 1 : 0,
  )..addListener(() => setState(() {}));

  @override
  void initState() {
    super.initState();
    watchOpenRequests.addListener(_onWatchRequest);
    boardOpenRequests.addListener(_onBoardRequest);
    Tips.done.addListener(_onTips);
    _hintPull();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncHop();
      // Asked from the chats list before this chat opened.
      _onWatchRequest();
      _onBoardRequest();
    });
    if (!_boardScaleLoaded) {
      SharedPreferences.getInstance().then((prefs) {
        _boardScaleLoaded = true;
        final saved = prefs.getDouble(_boardScaleKey);
        final savedWatch = prefs.getDouble(_watchScaleKey);
        if (mounted && !_resizing) {
          setState(() {
            if (saved != null) _boardScale = saved.clamp(0.0, 1.0);
            if (savedWatch != null) _watchScale = savedWatch.clamp(0.0, 1.0);
          });
        }
      });
    }
    if (_savedOpen == null) {
      SharedPreferences.getInstance().then((prefs) {
        _savedOpen = prefs.getBool(_prefKey) ?? false;
        if (mounted && _savedOpen! && !_open.isAnimating) {
          _open.value = 1;
        }
      });
    }
  }

  void _onTips() {
    if (mounted) setState(() {});
  }

  /// Until the menu was first pulled open: the notch hops once, shortly
  /// after the chat opens, and a hint under it says what pulling gives.
  Future<void> _hintPull() async {
    if (widget.guest) return;
    await Tips.load();
    if (!Tips.due(Tip.notch)) return;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted && !_hop.isAnimating) _hop.forward(from: 0);
  }

  /// Animates to the droplet or the notch and remembers which.
  void _settle(bool open) {
    _open.animateTo(open ? 1 : 0, curve: Curves.easeOutBack);
    if (_savedOpen == open) return;
    _savedOpen = open;
    SharedPreferences.getInstance().then((p) => p.setBool(_prefKey, open));
  }

  /// How far past full size to pull to open the board.
  static const _boardPull = 120.0;

  /// Pulled this far, the board starts showing.
  static const _boardPeek = 30.0;

  bool _showBoard = false;

  /// The board's size, 0 smallest to 1 the notch's full width: pulling
  /// down with the board open grows it, pushing up shrinks it. Kept for
  /// all chats and between launches; bigger than the smallest at first.
  static double _boardScale = 0.5;
  static bool _boardScaleLoaded = false;
  static const _boardScaleKey = 'chat_board_scale';

  /// The video's size the same way, 0 the old width to 1 the notch's full
  /// width. Pulled on past the biggest, it goes full screen.
  static double _watchScale = 0;
  static const _watchScaleKey = 'chat_watch_scale';

  /// This resize is the video's, not a board's.
  bool _resizingWatch = false;

  double get _scale => _resizingWatch ? _watchScale : _boardScale;

  /// Finger travel from smallest to biggest. The video's follows how much
  /// it can grow: with no room (the video already at full width) the
  /// pull goes straight to the full screen bar.
  double get _resizeDistance => _resizingWatch
      ? ((widget.watchMaxWidth - widget.watchWidth) * 1.5)
          .clamp(1.0, _boardResizeDistance)
      : _boardResizeDistance;

  /// Finger travel from the smallest board to the biggest.
  static const _boardResizeDistance = 260.0;

  /// This gesture resizes the open board instead of pulling the notch.
  bool _resizing = false;

  /// While resizing: the finger's place on the way from the smallest
  /// board (0) to the biggest ([_boardResizeDistance]); goes past both.
  double _resizePos = 0;

  /// A game was started here and its board hasn't come yet.
  bool _starting = false;

  /// The icon menu (games, YouTube), when no game is being played.
  bool _showMenu = false;

  /// The menu shows all its lines, not just the top one: the second pull.
  bool _menuAll = false;

  /// The YouTube panel.
  bool _showWatch = false;

  /// Vertical travel of the current drag.
  double _gestureDy = 0;

  /// Hops the notch down every 10 seconds while a game or a video waits
  /// on the user; each hop takes 300 ms.
  static const _hopEvery = Duration(seconds: 10);

  /// One hop. Only runs for its 300 ms: a controller repeating over the
  /// whole wait asked for a frame on every vsync, and the whole chat
  /// (pattern, blurs, bubbles) was drawn again at full frame rate.
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  )..addListener(() => setState(() {}));

  /// Starts a hop every [_hopEvery] while waiting.
  Timer? _hopTimer;

  double get _hopOffset =>
      _hop.isAnimating ? 16 * math.sin(math.pi * _hop.value) : 0;

  void _syncHop() {
    // A game waiting on the user, a video the chat watches without them,
    // or a poll they haven't voted in.
    final hop =
        (widget.waiting && !_showBoard) || (widget.watching && !_showWatch);
    if (hop && _hopTimer == null) {
      _hop.forward(from: 0);
      _hopTimer = Timer.periodic(_hopEvery, (_) => _hop.forward(from: 0));
    } else if (!hop && _hopTimer != null) {
      _hopTimer!.cancel();
      _hopTimer = null;
      _hop
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didUpdateWidget(_Notch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (ChatGames.hasBoard(widget.chat)) {
      _starting = false;
    } else if (_showBoard && !_starting && widget.chat != null) {
      // The other person put the game away: back to the menu, or a
      // spinner would wait for a board that isn't coming.
      _showBoard = false;
      _showMenu = true;
    }
    if (oldWidget.watching && !widget.watching && _showWatch) {
      // The video stopped (the close button, here or on another phone):
      // back to the chat's name and activity, as on opening the chat, not
      // to the ways to start one, nor folded to the droplet.
      _showWatch = false;
      _showMenu = false;
      _settle(true);
    }
    _syncHop();
  }

  /// Finger travel: the first [_openDistance] opens, the rest stretches.
  double _drag = 0;
  // The stretch itself ([pull]) and its spring back are NotchStretch's,
  // shared with the other notches.

  /// The gesture began with something shown under the name (menu, board,
  /// video): a swipe up then only folds that away, one step back, and the
  /// notch stays open; the next swipe closes it to the droplet.
  bool _stepBack = false;

  void _start(DragStartDetails _) {
    _gestureDy = 0;
    _stepBack = _open.value >= 1 && (_showBoard || _showMenu || _showWatch);
    _resizingWatch = _open.value >= 1 && _showWatch && widget.watching;
    _resizing = _resizingWatch ||
        (_open.value >= 1 &&
            _showBoard &&
            !_showWatch &&
            !widget.gameTaken &&
            widget.boardResizable);
    _resizePos = _scale * _resizeDistance;
    _open.stop();
    holdStretch();
    _drag = _open.value * _openDistance + travelFor(pull);
  }

  /// How far past full size to pull the open video into full screen.
  static const _fullscreenPull = 170.0;

  /// The pull already went full screen; the rest of the gesture is ignored.
  bool _gestureSpent = false;

  /// How full the "pull for full screen" bar is.
  double get _fullscreenProgress =>
      ((pull - _boardPeek) / (_fullscreenPull - _boardPeek)).clamp(0.0, 1.0);

  bool get _pullingToFullscreen => _showWatch && widget.watching;

  /// Grows or shrinks the open board or video with the finger. Past the
  /// biggest the notch stretches as usual (the video then fills the "pull
  /// for full screen" bar); pushed on past the smallest, it folds away as
  /// before.
  void _resize(double dy) {
    final was = _scale;
    _resizePos += dy;
    final scale = (_resizePos / _resizeDistance).clamp(0.0, 1.0);
    if (_resizePos < -30) {
      // Pushed on past the smallest: folds the board away.
      HapticFeedback.selectionClick();
      _resizing = false;
      _drag = _openDistance;
      setState(() {
        _setScale(scale);
        _showBoard = false;
        _showMenu = false;
        _menuAll = false;
        _showWatch = false;
      });
      _saveBoardScale();
      _syncHop();
      return;
    }
    // A tick on reaching either end.
    if ((was < 1 && scale >= 1) || (was > 0 && scale <= 0)) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _setScale(scale);
      pull = stretchFor(math.max(0, _resizePos - _resizeDistance));
    });
    // The video at its biggest, the bar filled: full screen right away.
    if (_resizingWatch && pull >= _fullscreenPull) {
      _gestureSpent = true;
      _resizing = false;
      HapticFeedback.mediumImpact();
      _drag = 0;
      springBack();
      _saveBoardScale();
      _openFullscreen();
    }
  }

  void _setScale(double scale) {
    if (_resizingWatch) {
      _watchScale = scale;
    } else {
      _boardScale = scale;
    }
  }

  /// Saves the size just changed, board's or video's.
  void _saveBoardScale() {
    final key = _resizingWatch ? _watchScaleKey : _boardScaleKey;
    final scale = _scale;
    SharedPreferences.getInstance().then((p) => p.setDouble(key, scale));
  }

  void _update(DragUpdateDetails details) {
    if (_gestureSpent) return;
    if (_resizing) {
      _resize(details.delta.dy);
      return;
    }
    // Stepping back never closes the notch itself, however long the swipe.
    _drag = math.max(_stepBack ? _openDistance : 0, _drag + details.delta.dy);
    _gestureDy += details.delta.dy;
    if ((_showBoard || _showMenu || _showWatch) && _gestureDy < -30) {
      // A tick as the content folds away.
      HapticFeedback.selectionClick();
      _showBoard = false;
      _showMenu = false;
      _menuAll = false;
      _showWatch = false;
      _syncHop();
    }
    final wasOpen = _open.value;
    final wasPull = pull;
    setState(() {
      _open.value = (_drag / _openDistance).clamp(0, 1);
      pull = stretchFor(math.max(0, _drag - _openDistance));
    });
    // Small ticks at each step of the pull, down and back up: fully open,
    // far enough to show the menu/board, folded to the droplet.
    if (wasOpen < 1 && _open.value >= 1) {
      HapticFeedback.selectionClick();
    } else if (wasOpen > 0 && _open.value <= 0) {
      HapticFeedback.selectionClick();
    }
    if ((wasPull <= _boardPull) != (pull <= _boardPull)) {
      HapticFeedback.lightImpact();
    }
    // Filled the bar: full screen right away, no need to let go.
    if (_pullingToFullscreen && pull >= _fullscreenPull) {
      _gestureSpent = true;
      HapticFeedback.mediumImpact();
      _drag = 0;
      springBack();
      _openFullscreen();
    }
  }

  void _release([DragEndDetails? details]) {
    if (_gestureSpent) {
      _gestureSpent = false;
      return;
    }
    if (_resizing) {
      _resizing = false;
      _drag = 0;
      if (pull > 0) springBack();
      setState(() {});
      _saveBoardScale();
      return;
    }
    _drag = 0;
    if (pull > _boardPull) {
      // Found the menu: the hint has done its job.
      Tips.finish(Tip.notch);
      if (widget.watching && !_showWatch) {
        // The video the chat is watching comes first.
        _showWatch = true;
        _showMenu = false;
        _menuAll = false;
        _showBoard = false;
      } else if (widget.watching && _showWatch) {
        // Let go before the bar filled: nothing, it just springs back.
      } else if (widget.playing) {
        // Already playing: the board under the menu's top row, with its
        // restart and cancel buttons.
        _showBoard = true;
        _showMenu = true;
      } else if (_showMenu && !_showBoard) {
        // Pulled again with the top line shown: all the lines.
        _menuAll = true;
      } else {
        // Otherwise the menu's top line, a chevron under it saying a
        // second pull brings the rest.
        _showMenu = true;
        _showBoard = false;
        _menuAll = false;
      }
      _syncHop();
    }
    if (pull > 0) {
      springBack();
      _settle(true);
      return;
    }
    if (_stepBack) {
      // Folded the content away: the notch stays open with the name.
      _settle(true);
      return;
    }
    final velocity = details?.primaryVelocity ?? 0;
    final open = velocity.abs() > 300 ? velocity > 0 : _open.value > 0.5;
    // Let go on the way: the tick for reaching the end comes now.
    if (open ? _open.value < 1 : _open.value > 0) {
      HapticFeedback.selectionClick();
    }
    _settle(open);
  }

  void _tap() {
    if (_open.value < 1) {
      _settle(true);
    } else {
      widget.onTap();
    }
  }

  void _openWatch() {
    setState(() {
      _showWatch = true;
      _showMenu = false;
      _menuAll = false;
      _showBoard = false;
    });
    _settle(true);
    _syncHop();
  }

  /// The video on the whole screen, sideways. The small player closes
  /// meanwhile, so the sound doesn't play twice, and comes back after.
  Future<void> _openFullscreen() async {
    ChatBloc? bloc;
    try {
      bloc = context.read<ChatBloc>();
    } catch (_) {}
    await WatchFullscreen.open(
      context,
      widget.chatCode,
      chat: widget.chat,
      bloc: bloc,
      canWrite: !widget.guest,
      // The player moves to full screen in the same frame the notch lets go.
      onTakeOver: () {
        if (mounted) setState(() => _showWatch = false);
      },
      onHandBack: () {
        if (mounted) setState(() => _showWatch = widget.watching);
      },
    );
    if (!mounted) return;
    _syncHop();
  }

  /// "Watch together" under a link opens this chat's player.
  void _onWatchRequest() {
    if (watchOpenRequests.value == widget.chatCode.toUpperCase()) {
      watchOpenRequests.value = null;
      _openWatch();
    }
  }

  /// "Your turn" in the chats list's notch opens this chat's board.
  void _onBoardRequest() {
    if (boardOpenRequests.value != widget.chatCode.toUpperCase()) return;
    boardOpenRequests.value = null;
    setState(() {
      _showBoard = true;
      _showMenu = true;
      _showWatch = false;
    });
    _settle(true);
    _syncHop();
  }

  /// The games icon with a game on: folds the board away under the top
  /// row, or brings it back as it was.
  void _toggleBoard() {
    setState(() {
      _showBoard = !_showBoard;
      _showMenu = true;
    });
    _syncHop();
  }

  /// Folds the menu away (the notch stays as it was) and rings.
  void _call(bool video) {
    setState(() {
      _showMenu = false;
      _menuAll = false;
    });
    widget.onCall?.call(video);
  }

  /// Starts the picked game and shows its board under the top row.
  Future<void> _startGame(ChatGameType type) async {
    // A blot room is a message in the chat: the menu folds away, and the
    // table opens from the room.
    if (type.isBlot) {
      setState(() {
        _showMenu = false;
        _menuAll = false;
      });
      unawaited(widget.onStartGame(type));
      return;
    }
    setState(() {
      _showMenu = true;
      _showBoard = true;
      _starting = true;
    });
    _syncHop();
    final started = await widget.onStartGame(type);
    if (!started) {
      showToast(l10n.couldNotConnect, kind: ToastKind.error);
    } else {
      // Its board comes over the socket, unless the other person put the
      // game away before that.
      await Future<void>.delayed(const Duration(seconds: 5));
    }
    if (!mounted || !_starting) return;
    setState(() {
      _starting = false;
      _showBoard = ChatGames.hasBoard(widget.chat);
    });
    _syncHop();
  }

  void _restart() => widget.onRestart();

  /// Ends the game and folds the board away, leaving the menu open.
  void _cancel() {
    setState(() {
      _showBoard = false;
      _showMenu = true;
    });
    _settle(true);
    _syncHop();
    widget.onCancel();
  }

  /// Restart and cancel under a game being played: round icons, as in
  /// the notch's menu, their names in the tooltips.
  Widget _actions() => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: _actionIcons(),
        ),
      );

  List<Widget> _actionIcons() => [
        NotchMenuIcon(
          icon: AppIcons.refresh,
          label: l10n.restart,
          color: context.colorTheme.secondary,
          onTap: _restart,
        ),
        NotchMenuIcon(
          icon: AppIcons.close,
          label: l10n.cancel,
          color: const Color(0xFFDC2626),
          onTap: _cancel,
        ),
      ];

  @override
  void dispose() {
    watchOpenRequests.removeListener(_onWatchRequest);
    boardOpenRequests.removeListener(_onBoardRequest);
    Tips.done.removeListener(_onTips);
    _hopTimer?.cancel();
    _hop.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shape = NotchShape(widget.top);
    final open = _open.value;
    final top = MediaQuery.paddingOf(context).top;
    // Pulling peeks at the menu; while a game is on (and nothing else is
    // open), at its board under the menu's top row.
    final peeking = pull > _boardPeek;
    final watchShown = _showWatch;
    final boardShown = !watchShown &&
        !widget.gameTaken &&
        (_showBoard || (peeking && widget.playing && !_showMenu));
    final menuShown = !watchShown && (_showMenu || boardShown || peeking);
    final notch = ConstrainedBox(
      constraints: BoxConstraints(
        // Tic-tac-toe pulled larger needs the full width too.
        maxWidth: (boardShown && (widget.wide || _boardScale > 0)) || watchShown
            ? double.infinity
            : widget.narrowWidth,
      ),
      child: GestureDetector(
        onVerticalDragStart: _start,
        onVerticalDragUpdate: _update,
        onVerticalDragEnd: _release,
        onVerticalDragCancel: _release,
        child: GlassShape(
          shape: shape,
          child: Material(
            color: Glass.tint(Colors.white),
            child: InkWell(
              onTap: _tap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NotchShape.fillet,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: _dropWidth,
                    minHeight: top + _dropHeight,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // The name and status grow out of the droplet.
                      ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          widthFactor: open.clamp(0, 1.2),
                          heightFactor: open.clamp(0, 1.2),
                          child: Opacity(
                            opacity: (open * open).clamp(0, 1),
                            // Grows and shrinks smoothly as the status
                            // text changes. Held at the top: when what's
                            // inside animates its own size (a row of the
                            // menu opening), this one snaps to it, and
                            // centred that made everything jump.
                            child: AnimatedSize(
                              // Follows the finger while the board is
                              // being resized, rather than trailing it.
                              duration: _resizing
                                  ? Duration.zero
                                  : const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              // The one side margin for everything in the
                              // notch; what goes inside adds none.
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: _notchInset,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    widget.child,
                                    if (menuShown)
                                      // Taps on the icons stay in the menu.
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {},
                                        child: NotchMenu(
                                          onGame: _startGame,
                                          onYoutube: _openWatch,
                                          pinnedPanel: widget.pinnedPanel,
                                          alarmPanel: widget.alarmPanel,
                                          playing: widget.playing,
                                          gameTaken: widget.gameTaken,
                                          onToggleBoard: _toggleBoard,
                                          // Under the top row in place of
                                          // the rest; taps on it stay in
                                          // the game and close the
                                          // keyboard, letting it grow back.
                                          board: !boardShown
                                              ? null
                                              : GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () => FocusManager
                                                      .instance.primaryFocus
                                                      ?.unfocus(),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      widget.board(
                                                        pull > _boardPull,
                                                        _actionIcons(),
                                                        _boardScale,
                                                      ),
                                                      // Always under a
                                                      // game in play.
                                                      if (widget.playing &&
                                                          !widget
                                                              .boardHasActions)
                                                        _actions(),
                                                    ],
                                                  ),
                                                ),
                                          // Paste and search under the icons; the
                                          // player once it starts.
                                          youtubeRow: widget.watching
                                              ? null
                                              : WatchStartButtons(
                                                  chatCode: widget.chatCode,
                                                  onStarted: _openWatch,
                                                ),
                                          onCall: widget.onCall == null
                                              ? null
                                              : _call,
                                          expanded: _menuAll,
                                          onExpand: () => setState(
                                            () => _menuAll = true,
                                          ),
                                        ),
                                      ),
                                    if (watchShown)
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {},
                                        child: widget.watchPanel(
                                          widget.watchWidth +
                                              (math.max(
                                                        widget.watchWidth,
                                                        widget.watchMaxWidth,
                                                      ) -
                                                      widget.watchWidth) *
                                                  _watchScale,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Folded, the name (with its room for the status
                      // bar) is gone: the player and typing dots keep
                      // that room themselves, plus a little air.
                      Padding(
                        padding: EdgeInsets.only(
                          top: (top + 4) * (1 - open).clamp(0.0, 1.0),
                        ),
                        child: NotchExtras(
                          status: widget.status,
                          folded: open < 0.5,
                          alarm: ChatAlarm.fromChat(widget.chat),
                        ),
                      ),
                      // Overshoots up a little while wobbling back; never
                      // shrinks below its own size.
                      SizedBox(
                        height: pull.clamp(0, double.infinity) + _hopOffset,
                        // With the video open, the pull says what it does.
                        child: _pullingToFullscreen && pull > _boardPeek
                            ? _FullscreenHint(progress: _fullscreenProgress)
                            : null,
                      ),
                      // A home-indicator bar hinting that it can be pulled.
                      Container(
                        width: 36,
                        height: _grabber,
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(45),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: _grabberGap),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.guest) return IgnorePointer(child: notch);
    if (!Tips.due(Tip.notch) || menuShown || watchShown || pull > 0) {
      return notch;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        notch,
        const SizedBox(height: 6),
        TipBubble(
          icon: AppIcons.arrowDown,
          text: l10n.tipPullNotch,
          onClose: () => Tips.finish(Tip.notch),
        ),
      ],
    );
  }
}

/// "Pull down for full screen" with a bar that fills as the notch is
/// pulled; full screen opens the moment it is full.
class _FullscreenHint extends StatelessWidget {
  const _FullscreenHint({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final full = progress >= 1;
    return Center(
      child: Opacity(
        opacity: (progress * 3).clamp(0.0, 1.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              full ? l10n.openingFullScreen : l10n.pullForFullScreen,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: full ? const Color(0xFFFF0000) : colors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 140,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  color: const Color(0xFFFF0000),
                  backgroundColor: colors.border,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
