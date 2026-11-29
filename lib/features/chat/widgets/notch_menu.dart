import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/chat_games.dart';
import 'package:sinai/l10n/l10n.dart';

/// A row of small icons the notch shows when pulled down: a call and a
/// video call (in chats of two, first), games and YouTube. Games opens a
/// second row below (chess, tic-tac-toe, checkers); a game starts when
/// picked. YouTube opens its paste button the same way while the chat
/// watches nothing, and the player when it does.
class NotchMenu extends StatefulWidget {
  const NotchMenu({
    super.key,
    required this.onGame,
    required this.onYoutube,
    this.youtubeRow,
    this.onCall,
  });

  /// A call was picked, with video or without; null hides both (chats of
  /// more than two).
  final void Function(bool video)? onCall;

  /// A game was picked.
  final ValueChanged<ChatGameType> onGame;

  /// YouTube was picked while the chat watches a video: show it.
  final VoidCallback onYoutube;

  /// The row under the icons for YouTube (the paste button); null while
  /// the chat watches a video, so YouTube opens it instead.
  final Widget? youtubeRow;

  @override
  State<NotchMenu> createState() => _NotchMenuState();
}

class _NotchMenuState extends State<NotchMenu> {
  bool _games = false;
  bool _youtube = false;

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (widget.onCall case final onCall?)
                NotchMenuIcon(
                  // The Uicons subsets have no solid phone.
                  icon: Icons.call_rounded,
                  label: l10n.call,
                  color: const Color(0xFF2FB463),
                  onTap: () => onCall(false),
                ),
              if (widget.onCall case final onCall?)
                NotchMenuIcon(
                  icon: Icons.videocam_rounded,
                  label: l10n.videoCall,
                  color: const Color(0xFF2F8CE0),
                  onTap: () => onCall(true),
                ),
              // Tapping it again folds the games away.
              NotchMenuIcon(
                icon: AppIcons.games,
                label: l10n.games,
                color: const Color(0xFF7C4DFF),
                selected: _games,
                onTap: () => setState(() {
                  _games = !_games;
                  _youtube = false;
                }),
              ),
              NotchMenuIcon(
                icon: AppIcons.youtube,
                label: 'YouTube',
                color: const Color(0xFFFF0000),
                selected: _youtube && widget.youtubeRow != null,
                onTap: widget.youtubeRow == null
                    ? widget.onYoutube
                    : () => setState(() {
                          _youtube = !_youtube;
                          _games = false;
                        }),
              ),
            ],
          ),
          // The games (or YouTube's paste) open in a row of their own
          // below, so the top row never grows wider than the notch.
          AnimatedSize(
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
              child: _youtube && widget.youtubeRow != null
                  ? Padding(
                      key: const ValueKey('youtube'),
                      padding: const EdgeInsets.only(top: 8),
                      child: widget.youtubeRow,
                    )
                  : !_games
                      ? const SizedBox(key: ValueKey('none'), width: 0)
                      : Padding(
                          key: const ValueKey('games'),
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              NotchMenuIcon(
                                icon: AppIcons.chess,
                                label: l10n.chess,
                                color: const Color(0xFF8D5524),
                                onTap: () => widget.onGame(ChatGameType.chess),
                              ),
                              NotchMenuIcon(
                                icon: AppIcons.ticTacToe,
                                label: l10n.ticTacToe,
                                color: const Color(0xFF1E88E5),
                                onTap: () =>
                                    widget.onGame(ChatGameType.ticTacToe),
                              ),
                              NotchMenuIcon(
                                icon: AppIcons.checkers,
                                label: l10n.checkers,
                                color: const Color(0xFFE53935),
                                onTap: () =>
                                    widget.onGame(ChatGameType.checkers),
                              ),
                            ],
                          ),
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
          width: 38,
          height: 38,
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
