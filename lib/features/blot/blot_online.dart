import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/blot_screen.dart';
import 'package:sinai/features/blot/blot_server_table.dart';
import 'package:sinai/features/blot/blot_table.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// A blot room as the chat shows it: the room's view from the server
/// (sinai-go `blot.View`), which never holds anyone's cards.
class BlotRoom {
  const BlotRoom(this.raw);

  final Map<String, dynamic> raw;

  bool get random => raw['mode'] == 'random';

  /// Who sits in places 0–3 (clockwise from the bottom one); null: free.
  List<String?> get seats {
    final s = raw['seats'] as List? ?? const [];
    return [
      for (var i = 0; i < 4; i++)
        i < s.length && s[i] is String && (s[i] as String).isNotEmpty
            ? s[i] as String
            : null,
    ];
  }

  Set<String> get ready => {
        for (final u in (raw['ready'] as List? ?? const []))
          if (u is String) u,
      };

  /// Gathering: the seats and Ready. After that the game is on (or won,
  /// or [ended]).
  bool get lobby => raw['status'] != 'playing' && !ended;

  /// Nobody moved for three rounds: the game is over for good; the room
  /// only shows its score.
  bool get ended => raw['status'] == 'ended';

  bool get full => seats.every((s) => s != null);

  int? get myPlace {
    final i = seats.indexOf(currentUserId());
    return i < 0 ? null : i;
  }

  List<int> get score {
    final s = raw['score'] as List? ?? const [];
    return [
      for (var i = 0; i < 2; i++) i < s.length ? (s[i] as num).toInt() : 0,
    ];
  }

  /// The winning team (0: places 0 and 2), null while playing.
  int? get winner {
    final w = (raw['winner'] as num?)?.toInt() ?? -1;
    return w < 0 ? null : w;
  }
}

/// The chat's members (name, photo) for the rooms' seats, one watch per
/// chat shared by all its rooms.
final _members = <String, ValueNotifier<Map<String, dynamic>>>{};

ValueNotifier<Map<String, dynamic>> _membersOf(String chatCode) =>
    _members.putIfAbsent(chatCode, () {
      final n = ValueNotifier<Map<String, dynamic>>({});
      watchChat(chatCode).listen((chat) {
        final m = chat?['members'];
        if (m is Map) n.value = Map<String, dynamic>.from(m);
      }, onError: (_) {});
      return n;
    });

/// Rooms whose table rose here by itself, so it rises once.
final _raised = <String>{};

/// Ready's green.
const _readyGreen = Color(0xFF2FB463);

/// A blot room in the chat, as a message. While gathering: the seats
/// (picked at a table, or joined in a row and drawn), a check under the
/// avatar of who is ready and a green Ready button for the seated; when
/// the fourth is ready the table rises for the four. Then: the score and
/// a button back to the table.
class BlotRoomBubble extends StatefulWidget {
  const BlotRoomBubble({
    super.key,
    required this.chatCode,
    required this.messageId,
    required this.view,
  });

  final String chatCode;
  final String messageId;
  final Map<String, dynamic> view;

  @override
  State<BlotRoomBubble> createState() => _BlotRoomBubbleState();
}

class _BlotRoomBubbleState extends State<BlotRoomBubble> {
  /// A move of the user's is on its way: its button waits.
  bool _busy = false;

  @override
  void didUpdateWidget(BlotRoomBubble old) {
    super.didUpdateWidget(old);
    final was = BlotRoom(old.view), now = BlotRoom(widget.view);
    // The fourth said Ready: up comes the table, for the seated.
    if (was.lobby && !now.lobby && now.myPlace != null) _raise();
  }

  void _raise() {
    if (!_raised.add(widget.messageId)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  Future<void> _move(Map<String, dynamic> body) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final r = await BlotApi.move(widget.chatCode, widget.messageId, body);
      // The answer may beat the live event: the table rises from it too.
      final now = BlotRoom(r.view);
      if (!now.lobby && now.myPlace != null) _raise();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open() {
    FocusManager.instance.primaryFocus?.unfocus();
    showBlotSheet(
      context,
      chatCode: widget.chatCode,
      messageId: widget.messageId,
      members: _membersOf(widget.chatCode).value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = BlotRoom(widget.view);
    final p = BlotSettings.instance.palette;
    return ValueListenableBuilder(
      valueListenable: _membersOf(widget.chatCode),
      builder: (context, members, _) => Container(
        width: 290,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: BoxDecoration(
          color: p.felt,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(AppIcons.blot, color: p.accent, size: 18),
                Expanded(
                  child: Text(
                    blotName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (room.random)
                  Icon(Icons.casino_rounded, color: p.accent, size: 18),
              ],
            ),
            if (room.lobby)
              _Lobby(
                room: room,
                members: members,
                palette: p,
                busy: _busy,
                onMove: _move,
              )
            else
              _Playing(
                room: room,
                members: members,
                palette: p,
                onOpen: room.myPlace == null || room.ended ? null : _open,
              ),
          ],
        ),
      ),
    );
  }
}

/// One place: a free circle to tap, or the avatar of who sits there with
/// a green check under it once they are ready.
class _Place extends StatelessWidget {
  const _Place({
    required this.uid,
    required this.member,
    required this.ready,
    required this.mine,
    required this.random,
    required this.accent,
    this.onTap,
  });

  final String? uid;
  final Map? member;
  final bool ready;
  final bool mine;
  final bool random;
  final Color accent;
  final VoidCallback? onTap;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final name = '${member?['name'] ?? ''}'.trim();
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size + 20,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: uid == null
                  ? Container(
                      key: const ValueKey('free'),
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        random
                            ? Icons.question_mark_rounded
                            : Icons.add_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    )
                  : Stack(
                      key: ValueKey(uid),
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: mine
                                ? Border.all(color: accent, width: 2.5)
                                : null,
                          ),
                          child: ChatAvatar(
                            title: name,
                            photoUrl: member?['photoUrl'] as String?,
                            size: size,
                          ),
                        ),
                        // Ready: a green check under the avatar.
                        Positioned(
                          bottom: -8,
                          child: AnimatedScale(
                            scale: ready ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutBack,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _readyGreen,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 9),
            Text(
              uid == null ? '' : name.split(' ').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The seats and Ready, while the room gathers.
class _Lobby extends StatelessWidget {
  const _Lobby({
    required this.room,
    required this.members,
    required this.palette,
    required this.busy,
    required this.onMove,
  });

  final BlotRoom room;
  final Map<String, dynamic> members;
  final BlotPalette palette;
  final bool busy;
  final void Function(Map<String, dynamic> body) onMove;

  @override
  Widget build(BuildContext context) {
    final me = currentUserId();
    final seats = room.seats;
    final seated = room.myPlace != null;
    final count = seats.where((s) => s != null).length;

    Widget place(int i) {
      final uid = seats[i];
      final mine = uid != null && uid == me;
      // A free place or one's own: sit (or join), or stand up.
      final VoidCallback? tap = uid == null || mine
          ? () => onMove(
                room.random
                    ? {'action': 'join'}
                    : {'action': 'sit', 'place': i},
              )
          : null;
      return _Place(
        uid: uid,
        member: uid == null ? null : members[uid] as Map?,
        ready: uid != null && room.ready.contains(uid),
        mine: mine,
        random: room.random,
        accent: palette.accent,
        onTap: busy ? null : tap,
      );
    }

    final hint = Text(
      !room.full
          ? (room.random ? blotL10n.blotRandomHint : blotL10n.blotPickSeat)
          : blotL10n.blotReadyCount(room.ready.length),
      textAlign: TextAlign.center,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.85),
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
    );

    final Widget table;
    if (room.random) {
      table = Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          hint,
          // Four equal shares of the card's width: on a narrow chat the
          // places shrink rather than run past the card's edge.
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: FittedBox(fit: BoxFit.scaleDown, child: place(i)),
                ),
            ],
          ),
        ],
      );
    } else {
      const seat = _Place.size;
      table = LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = w * 0.62;
          return SizedBox(
            width: w,
            height: h + seat,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The table, the seats around it half on its edge.
                Positioned(
                  left: seat / 2 + 10,
                  right: seat / 2 + 10,
                  top: seat / 2,
                  bottom: seat / 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.inner,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    // Clear of the side places; long words wrap rather
                    // than shrink.
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                    child: hint,
                  ),
                ),
                Positioned(bottom: 0, child: place(0)),
                Positioned(left: 0, child: place(1)),
                Positioned(top: 0, child: place(2)),
                Positioned(right: 0, child: place(3)),
              ],
            ),
          );
        },
      );
    }

    Widget? button;
    if (seated) {
      button = _LobbyButton(
        label: blotL10n.blotReady,
        color: _readyGreen,
        pressed: room.ready.contains(me),
        onTap: busy ? null : () => onMove({'action': 'ready'}),
      );
    } else if (room.random && count < 4) {
      button = _LobbyButton(
        label: blotL10n.blotJoin,
        color: palette.accent,
        ink: palette.onAccent,
        onTap: busy ? null : () => onMove({'action': 'join'}),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [table, if (button != null) button],
    );
  }
}

/// The game is on: the two pairs, the score, back to the table.
class _Playing extends StatelessWidget {
  const _Playing({
    required this.room,
    required this.members,
    required this.palette,
    required this.onOpen,
  });

  final BlotRoom room;
  final Map<String, dynamic> members;
  final BlotPalette palette;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final seats = room.seats;
    final score = room.score;
    // The user's team first, for the seated; else places 0 and 2.
    final us = (room.myPlace ?? 0) % 2;
    Widget pair(int team) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            for (final place in [team, team + 2])
              ChatAvatar(
                title: '${(members[seats[place]] as Map?)?['name'] ?? ''}',
                photoUrl:
                    (members[seats[place]] as Map?)?['photoUrl'] as String?,
                size: 30,
              ),
          ],
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            pair(us),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${score[us]} : ${score[1 - us]}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            pair(1 - us),
          ],
        ),
        Text(
          room.ended
              ? blotL10n.blotEnded
              : room.winner != null
                  ? blotL10n.blotGameOver
                  : blotL10n.blotInProgress,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (onOpen != null)
          _LobbyButton(
            label: blotL10n.blotOpenTable,
            color: palette.accent,
            ink: palette.onAccent,
            onTap: onOpen,
          ),
      ],
    );
  }
}

/// The room's wide round button. [pressed]: Ready already said, shown
/// with a check and lighter; a tap takes it back.
class _LobbyButton extends StatelessWidget {
  const _LobbyButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.ink = Colors.white,
    this.pressed = false,
  });

  final String label;
  final Color color;
  final Color ink;
  final bool pressed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: pressed ? color.withValues(alpha: 0.25) : color,
        shape: StadiumBorder(side: BorderSide(color: color, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                if (pressed)
                  const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                Text(
                  label,
                  style: TextStyle(
                    color: pressed ? Colors.white : ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Raises the room's table from the bottom over the chat; dragged down
/// or closed with the back button, the game goes on and the room in the
/// chat brings it back.
Future<void> showBlotSheet(
  BuildContext context, {
  required String chatCode,
  required String messageId,
  required Map<String, dynamic> members,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.96,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: _BlotSheet(
            chatCode: chatCode,
            messageId: messageId,
            members: members,
          ),
        ),
      ),
    );

class _BlotSheet extends StatefulWidget {
  const _BlotSheet({
    required this.chatCode,
    required this.messageId,
    required this.members,
  });

  final String chatCode;
  final String messageId;
  final Map<String, dynamic> members;

  @override
  State<_BlotSheet> createState() => _BlotSheetState();
}

class _BlotSheetState extends State<_BlotSheet> {
  StreamSubscription<LiveEvent>? _sub;
  BlotServerTable? _table;

  @override
  void initState() {
    super.initState();
    _load();
    _sub = LiveSocket.instance
        .eventsOf(widget.chatCode.toUpperCase())
        .listen(_onEvent, onError: (_) {});
  }

  Future<void> _load() async {
    try {
      final r = await BlotApi.hand(widget.chatCode, widget.messageId);
      final room = BlotRoom(r.view);
      final place = room.myPlace;
      if (!mounted) return;
      if (place == null || room.ended) {
        Navigator.of(context).maybePop();
        return;
      }
      final table = BlotServerTable(
        chatCode: widget.chatCode,
        messageId: widget.messageId,
        myPlace: place,
        byPlace: [for (var i = 0; i < 4; i++) _player(room.seats[i], i)],
      );
      setState(() => _table = table);
      await table.refresh();
    } catch (_) {
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  BlotPlayer _player(String? uid, int place) {
    final m = widget.members[uid] as Map?;
    final name = '${m?['name'] ?? ''}'.trim();
    final (bg, ink) = BlotTable.placeColors[place];
    return BlotPlayer(
      name: name.isEmpty ? '?' : name.split(' ').first,
      background: bg,
      ink: ink,
      photoUrl: m?['photoUrl'] as String?,
    );
  }

  void _onEvent(LiveEvent e) {
    final table = _table;
    if (table == null) return;
    if (e.type == LiveEvent.reconnected) {
      table.refresh();
      return;
    }
    final data = e.data;
    // Its opener deleted the room: the table goes with it.
    if (e.type == 'message.deleted' &&
        data is Map &&
        data['id'] == widget.messageId) {
      Navigator.of(context).maybePop();
      return;
    }
    if (e.type == 'message.updated' &&
        data is Map &&
        data['id'] == widget.messageId &&
        data['blot'] is Map) {
      // Nobody moved for three rounds: the game is over, the table goes.
      if (BlotRoom(Map<String, dynamic>.from(data['blot'] as Map)).ended) {
        Navigator.of(context).maybePop();
        return;
      }
      table.update(Map<String, dynamic>.from(data['blot'] as Map));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _table?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final table = _table;
    if (table == null) {
      return ColoredBox(
        color: BlotSettings.instance.palette.felt,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }
    return BlotScreen(table: table);
  }
}
