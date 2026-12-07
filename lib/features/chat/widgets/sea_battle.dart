import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/notch_menu.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// A game of battleship ("sea"). Unlike the other games the server keeps
/// it: the ships are secret, so the chat's `game` holds only the shots and
/// what they hit, and every change goes through `/v1/chats/{code}/sea`.
/// Player a started the game, b is the first other member to place a
/// fleet. Cells are 0–99, row by row; a hit shoots again.
class SeaGame {
  const SeaGame({
    required this.id,
    required this.a,
    required this.b,
    required this.aReady,
    required this.bReady,
    required this.turn,
    required this.shots,
    required this.hits,
    required this.sunk,
    required this.last,
    required this.lastBy,
    required this.winner,
    required this.fleets,
  });

  static const size = 10;

  /// The classic fleet: one ship of 4, two of 3, three of 2, four of 1.
  static const fleetSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];

  final String id;
  final String a;
  final String? b;
  final bool aReady;
  final bool bReady;

  /// 'a' or 'b'.
  final String turn;

  /// By the side that fired: cells it fired at on the other's field (with
  /// those around a sunk ship), those that hit, the ships it sank.
  final Map<String, Set<int>> shots;
  final Map<String, Set<int>> hits;
  final Map<String, List<List<int>>> sunk;

  /// The latest shot and who fired it.
  final int? last;
  final String? lastBy;

  /// null while playing, then 'a' or 'b'.
  final String? winner;

  /// Both fleets by side, once the game is over.
  final Map<String, List<List<int>>> fleets;

  bool get started => aReady && bReady;
  bool get isOver => winner != null;

  static SeaGame? fromChat(Map<String, dynamic>? chat) {
    final game = chat?['game'];
    if (game is! Map || game['type'] != 'sea') return null;
    final id = game['id'] as String?;
    final a = game['a'] as String?;
    if (id == null || a == null) return null;

    Set<int> cells(Object? v) =>
        {for (final c in (v as List? ?? const [])) (c as num).toInt()};
    List<List<int>> ships(Object? v) => [
          for (final s in (v as List? ?? const []))
            [for (final c in s as List) (c as num).toInt()],
        ];
    Map<String, T> bySide<T>(Object? v, T Function(Object?) read) {
      final m = v is Map ? v : const {};
      return {'a': read(m['a']), 'b': read(m['b'])};
    }

    return SeaGame(
      id: id,
      a: a,
      b: game['b'] as String?,
      aReady: game['aReady'] == true,
      bReady: game['bReady'] == true,
      turn: game['turn'] as String? ?? 'a',
      shots: bySide(game['shots'], cells),
      hits: bySide(game['hits'], cells),
      sunk: bySide(game['sunk'], ships),
      last: (game['last'] as num?)?.toInt(),
      lastBy: game['event'] == 'shot' ? game['by'] as String? : null,
      winner: game['winner'] as String?,
      fleets: bySide(game['fleets'], ships),
    );
  }

  static String other(String side) => side == 'a' ? 'b' : 'a';

  /// 'a', 'b', or null for someone not playing.
  String? sideOf(String uid) => uid == a
      ? 'a'
      : uid == b
          ? 'b'
          : null;

  bool readyOf(String side) => side == 'a' ? aReady : bReady;

  /// Whether [uid] can still take the free seat by placing a fleet.
  bool canJoin(String uid) => b == null && uid != a;

  /// Whether [uid] should place a fleet now.
  bool placesFleet(String uid) {
    if (isOver || started) return false;
    final side = sideOf(uid);
    return side == null ? canJoin(uid) : !readyOf(side);
  }

  /// Whether the game waits on [uid]: to place a fleet, or to shoot.
  bool isTurnOf(String uid) {
    if (isOver) return false;
    if (!started) return placesFleet(uid);
    return sideOf(uid) == turn;
  }

  static String _path(String chat) => '/v1/chats/${chat.toUpperCase()}/sea';

  static Future<void> start(String chatCode) =>
      ApiClient.instance.post(_path(chatCode));

  static Future<void> place(
    String chatCode,
    String id,
    List<List<int>> ships,
  ) =>
      ApiClient.instance
          .put('${_path(chatCode)}/fleet', {'id': id, 'ships': ships});

  static Future<void> shoot(String chatCode, String id, int cell) =>
      ApiClient.instance
          .post('${_path(chatCode)}/shot', {'id': id, 'cell': cell});

  /// The user's own fleet in game [id], null if they haven't placed one.
  static Future<List<List<int>>?> myFleet(String chatCode, String id) async {
    final res = await ApiClient.instance.get('${_path(chatCode)}/fleet');
    if (res is! Map || res['id'] != id || res['ships'] is! List) return null;
    return [
      for (final s in res['ships'] as List)
        [for (final c in s as List) (c as num).toInt()],
    ];
  }

  /// The cells touching [ship], corners too, that aren't its own.
  static Set<int> around(List<int> ship) => {
        for (final c in ship)
          for (var dr = -1; dr <= 1; dr++)
            for (var dc = -1; dc <= 1; dc++)
              if (c ~/ size + dr >= 0 &&
                  c ~/ size + dr < size &&
                  c % size + dc >= 0 &&
                  c % size + dc < size)
                (c ~/ size + dr) * size + c % size + dc,
      }..removeAll(ship);

  /// A fleet placed at random, no ship touching another.
  static List<List<int>> randomFleet([Random? random]) {
    final r = random ?? Random();
    while (true) {
      final blocked = <int>{};
      final fleet = <List<int>>[];
      for (final len in fleetSizes) {
        for (var tries = 0; tries < 200; tries++) {
          final across = r.nextBool();
          final row = r.nextInt(across ? size : size - len + 1);
          final col = r.nextInt(across ? size - len + 1 : size);
          final ship = [
            for (var i = 0; i < len; i++)
              across ? row * size + col + i : (row + i) * size + col,
          ];
          if (ship.any(blocked.contains)) continue;
          fleet.add(ship);
          blocked
            ..addAll(ship)
            ..addAll(around(ship));
          break;
        }
      }
      if (fleet.length == fleetSizes.length) return fleet;
    }
  }
}

/// The battleship board in the notch: placing the fleet, then one field
/// at a time — the opponent's on the user's turn, their own while the
/// opponent shoots — with a switch to look at the other.
class SeaBoardView extends StatefulWidget {
  const SeaBoardView({
    super.key,
    required this.chatCode,
    required this.game,
    required this.size,
    this.names = const {},
    this.actions = const [],
  });

  final String chatCode;
  final SeaGame game;

  /// The field's width and height.
  final double size;

  /// Members' names by user id, for those watching.
  final Map<String, String> names;

  /// The notch's restart and cancel icons, put after Shuffle and Ready
  /// while placing, so all four make one row.
  final List<Widget> actions;

  @override
  State<SeaBoardView> createState() => _SeaBoardViewState();
}

class _SeaBoardViewState extends State<SeaBoardView> {
  /// The fleet being placed, before Ready.
  List<List<int>> _draft = SeaGame.randomFleet();

  /// The user's fleet as the server has it, once placed.
  List<List<int>>? _fleet;
  String? _fleetOf;

  /// The field picked by hand; null follows the game. Forgotten when the
  /// turn passes.
  String? _picked;
  bool _busy = false;

  /// How long a shot plays out; the field it hit stays up this long
  /// before the board turns to the next one.
  static const _shotTime = Duration(seconds: 1);

  /// The field kept up while the shot that passed the turn plays out.
  String? _held;
  Timer? _holdTimer;

  /// The latest shot to animate: counted up per shot, on [_shotSide]'s
  /// field, with the cells it newly marked and the ship it sank, if any.
  int _shotSeq = 0;
  String? _shotSide;
  Set<int> _fresh = const {};
  List<int>? _freshSunk;

  SeaGame get _game => widget.game;

  double get _fieldSize => widget.size;
  String get _uid => currentUserId() ?? '';

  @override
  void initState() {
    super.initState();
    _loadFleet();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(SeaBoardView old) {
    super.didUpdateWidget(old);
    if (old.game.id != _game.id) {
      _draft = SeaGame.randomFleet();
      _fleet = null;
      _fleetOf = null;
      _picked = null;
      _held = null;
      _shotSide = null;
    }
    if (old.game.turn != _game.turn || old.game.started != _game.started) {
      _picked = null;
    }
    if (old.game.id == _game.id) _noticeShot(old.game);
    _loadFleet();
  }

  /// Starts the animation of a new shot and, when it passed the turn or
  /// ended the game, keeps its field up until the animation is over.
  void _noticeShot(SeaGame old) {
    final g = _game;
    final last = g.last;
    if (last == null) return;
    for (final side in const ['a', 'b']) {
      final before = old.shots[side]!;
      final after = g.shots[side]!;
      if (after.length <= before.length || !after.contains(last)) continue;
      _shotSeq++;
      _shotSide = SeaGame.other(side);
      _fresh = after.difference(before);
      _freshSunk = g.sunk[side]!.length > old.sunk[side]!.length
          ? g.sunk[side]!.last
          : null;
      if (g.sideOf(_uid) != null) {
        g.hits[side]!.contains(last)
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.lightImpact();
      }
      if (old.turn != g.turn || (!old.isOver && g.isOver)) {
        _held = _shotSide;
        _holdTimer?.cancel();
        _holdTimer = Timer(_shotTime, () {
          if (mounted) setState(() => _held = null);
        });
      }
    }
  }

  /// Fetches the user's own ships once they are placed.
  void _loadFleet() {
    final side = _game.sideOf(_uid);
    if (side == null || !_game.readyOf(side) || _fleetOf == _game.id) return;
    final id = _game.id;
    _fleetOf = id;
    SeaGame.myFleet(widget.chatCode, id).then((ships) {
      if (mounted && _game.id == id) setState(() => _fleet = ships);
    }).catchError((_) {
      if (_fleetOf == id) _fleetOf = null;
    });
  }

  Future<void> _ready() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ships = _draft;
    try {
      await SeaGame.place(widget.chatCode, _game.id, ships);
      _fleet = ships;
      _fleetOf = _game.id;
    } catch (_) {
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shoot(int cell) async {
    if (_busy) return;
    HapticFeedback.selectionClick();
    setState(() => _busy = true);
    try {
      await SeaGame.shoot(widget.chatCode, _game.id, cell);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The field of [side]: its ships when the user may see them, and the
  /// other side's shots at it.
  _Field _field(String side) {
    final shooter = SeaGame.other(side);
    final mine = _game.sideOf(_uid) == side;
    final lastSide = _game.lastBy == null ? null : _game.sideOf(_game.lastBy!);
    return _Field(
      ships: _game.isOver
          ? _game.fleets[side]!
          : mine
              ? (_fleet ?? const [])
              : const [],
      shots: _game.shots[shooter]!,
      hits: _game.hits[shooter]!,
      sunk: _game.sunk[shooter]!,
      last: lastSide == shooter ? _game.last : null,
      fresh: side == _shotSide ? _fresh : const {},
      freshSunk: side == _shotSide ? _freshSunk : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final game = _game;
    final mySide = game.sideOf(_uid);

    if (game.placesFleet(_uid)) {
      return _column(colors, l10n.seaPlaceShips, [
        _SeaField(
          size: _fieldSize,
          field: _Field(ships: _draft),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            NotchMenuIcon(
              icon: AppIcons.shuffle,
              label: l10n.seaShuffle,
              color: colors.secondary,
              onTap: () => setState(() => _draft = SeaGame.randomFleet()),
            ),
            NotchMenuIcon(
              icon: AppIcons.check,
              label: l10n.seaReady,
              color: const Color(0xFF2FB463),
              onTap: _ready,
            ),
            ...widget.actions,
          ],
        ),
      ]);
    }

    if (!game.started && !game.isOver && mySide != null) {
      final waiting =
          game.b == null ? l10n.waitingForPlayer : l10n.seaOpponentPlacing;
      return _column(colors, waiting, [
        _SeaField(size: _fieldSize, field: _field(mySide)),
      ]);
    }

    // Playing, over, or watching.
    final String status;
    if (game.isOver) {
      status = mySide == null
          ? l10n.watching
          : game.winner == mySide
              ? l10n.youWon
              : l10n.youLost;
    } else if (mySide == null) {
      status = l10n.watching;
    } else {
      status = game.turn == mySide ? l10n.yourTurn : l10n.theirTurn;
    }

    // The field being shot at, or after the end the opponent's, whose
    // ships now show.
    final auto = game.isOver
        ? SeaGame.other(mySide ?? game.winner!)
        : SeaGame.other(game.turn);
    final shown = _picked ?? _held ?? auto;
    final field = _field(shown);
    final canShoot = !game.isOver &&
        mySide != null &&
        game.turn == mySide &&
        shown != mySide &&
        !_busy;

    String label(String side) {
      if (mySide != null) {
        return side == mySide ? l10n.seaMyField : l10n.seaTheirField;
      }
      final id = side == 'a' ? game.a : game.b;
      return widget.names[id] ?? (side == 'a' ? '1' : '2');
    }

    return _column(colors, status, [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final side in mySide == null
              ? const ['a', 'b']
              : [mySide, SeaGame.other(mySide)])
            _Pill(
              label: label(side),
              selected: side == shown,
              onTap: () => setState(() => _picked = side),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _SeaField(
        size: _fieldSize,
        field: field,
        shot: shown == _shotSide ? _shotSeq : 0,
        duration: _shotTime,
        onTap: canShoot
            ? (cell) {
                if (!field.shots.contains(cell)) _shoot(cell);
              }
            : null,
      ),
    ]);
  }

  Widget _column(ColorTheme colors, String status, List<Widget> children) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      );
}

/// What one field shows.
class _Field {
  const _Field({
    this.ships = const [],
    this.shots = const {},
    this.hits = const {},
    this.sunk = const [],
    this.last,
    this.fresh = const {},
    this.freshSunk,
  });

  final List<List<int>> ships;
  final Set<int> shots;
  final Set<int> hits;
  final List<List<int>> sunk;
  final int? last;

  /// Cells the latest shot marked (with those around a ship it sank),
  /// and that ship: they appear with the animation.
  final Set<int> fresh;
  final List<int>? freshSunk;
}

/// One field; plays the latest shot out over [duration] when [shot]
/// changes.
class _SeaField extends StatefulWidget {
  const _SeaField({
    required this.size,
    required this.field,
    this.onTap,
    this.shot = 0,
    this.duration = const Duration(seconds: 1),
  });

  final double size;
  final _Field field;
  final ValueChanged<int>? onTap;

  /// Counts the shots to animate on this field; 0 for none.
  final int shot;
  final Duration duration;

  @override
  State<_SeaField> createState() => _SeaFieldState();
}

class _SeaFieldState extends State<_SeaField>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  /// The latest shot played; switching fields doesn't play it again.
  late int _played = widget.shot;

  @override
  void didUpdateWidget(_SeaField old) {
    super.didUpdateWidget(old);
    if (widget.shot > _played) {
      _played = widget.shot;
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final onTap = widget.onTap;
    final cell = size / SeaGame.size;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: onTap == null
          ? null
          : (d) {
              final col = (d.localPosition.dx / cell).floor();
              final row = (d.localPosition.dy / cell).floor();
              if (col < 0 || row < 0) return;
              if (col >= SeaGame.size || row >= SeaGame.size) return;
              onTap(row * SeaGame.size + col);
            },
      child: CustomPaint(
        size: Size.square(size),
        painter: _SeaPainter(
          field: widget.field,
          colors: context.colorTheme,
          active: onTap != null,
          progress: _anim,
        ),
      ),
    );
  }
}

class _SeaPainter extends CustomPainter {
  _SeaPainter({
    required this.field,
    required this.colors,
    required this.active,
    required this.progress,
  }) : super(repaint: progress);

  final _Field field;

  /// How far the latest shot has played out, 0 to 1.
  final Animation<double> progress;
  final ColorTheme colors;

  /// The user may shoot here; the water is a little deeper.
  final bool active;

  static const _water = Color(0xFF2F8CE0);
  static const _red = Color(0xFFE53935);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    // 0 → 1 while t goes from a to b.
    double phase(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
    bool isFreshSunk(List<int> s) {
      final f = field.freshSunk;
      return f != null && s.isNotEmpty && f.contains(s.first);
    }

    final cell = size.width / SeaGame.size;
    final board = Offset.zero & size;
    final rounded = RRect.fromRectAndRadius(board, const Radius.circular(10));
    // An opaque card first: the chat behind the notch must not show
    // through the water.
    canvas
      ..drawRRect(rounded, Paint()..color = colors.backgroundSecondary)
      ..drawRRect(
        rounded,
        Paint()..color = _water.withAlpha(active ? 46 : 26),
      );
    final grid = Paint()
      ..color = _water.withAlpha(50)
      ..strokeWidth = 0.6;
    for (var i = 1; i < SeaGame.size; i++) {
      canvas
        ..drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), grid)
        ..drawLine(Offset(0, i * cell), Offset(size.width, i * cell), grid);
    }

    Rect rectOf(List<int> ship) {
      final rows = ship.map((c) => c ~/ SeaGame.size);
      final cols = ship.map((c) => c % SeaGame.size);
      return Rect.fromLTRB(
        cols.reduce(min) * cell,
        rows.reduce(min) * cell,
        (cols.reduce(max) + 1) * cell,
        (rows.reduce(max) + 1) * cell,
      ).deflate(cell * 0.1);
    }

    void ship(List<int> s, Color color) => canvas.drawRRect(
          RRect.fromRectAndRadius(rectOf(s), Radius.circular(cell * 0.28)),
          Paint()..color = color,
        );

    // A ship just sunk turns red in the second half of the shot.
    final sinking = phase(0.45, 1);
    final sunk = {
      for (final s in field.sunk)
        if (!isFreshSunk(s) || sinking >= 1) ...s,
    };
    for (final s in field.ships) {
      if (!s.any(sunk.contains)) {
        final fade = s.any((c) => field.freshSunk?.contains(c) ?? false)
            ? 1 - sinking
            : 1.0;
        ship(s, colors.textSecondary.withAlpha((150 * fade).round()));
      }
    }
    for (final s in field.sunk) {
      ship(s, _red.withAlpha((70 * (isFreshSunk(s) ? sinking : 1)).round()));
    }

    Offset centre(int c) => Offset(
          (c % SeaGame.size + 0.5) * cell,
          (c ~/ SeaGame.size + 0.5) * cell,
        );
    final miss = Paint()..color = colors.textSecondary.withAlpha(160);
    final hit = Paint()
      ..color = _red
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final last = field.last;
    final playing = last != null && field.fresh.contains(last);
    for (final c in field.shots) {
      final o = centre(c);
      final d = cell * 0.24;
      if (playing && c == last) {
        if (field.hits.contains(c)) {
          // A red burst, then the cross drawn stroke by stroke.
          final burst = phase(0, 0.6);
          if (burst < 1) {
            canvas.drawCircle(
              o,
              cell * (0.2 + 0.55 * Curves.easeOut.transform(burst)),
              Paint()..color = _red.withAlpha((130 * (1 - burst)).round()),
            );
          }
          final a = Curves.easeOut.transform(phase(0.05, 0.35));
          final b = Curves.easeOut.transform(phase(0.25, 0.55));
          final p1 = o - Offset(d, d);
          final p2 = o - Offset(d, -d);
          if (a > 0) canvas.drawLine(p1, p1 + Offset(d, d) * 2 * a, hit);
          if (b > 0) canvas.drawLine(p2, p2 + Offset(d, -d) * 2 * b, hit);
        } else {
          // A splash ring spreading out, and the dot popping in.
          final ring = phase(0, 0.8);
          if (ring < 1) {
            canvas.drawCircle(
              o,
              cell * (0.12 + 0.5 * Curves.easeOut.transform(ring)),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = _water.withAlpha((220 * (1 - ring)).round()),
            );
          }
          final dot = Curves.easeOutBack.transform(phase(0.1, 0.45));
          canvas.drawCircle(o, cell * 0.09 * dot, miss);
        }
        continue;
      }
      // Cells marked around a ship just sunk fade in after it.
      final fade = playing && field.fresh.contains(c) ? phase(0.5, 1) : 1.0;
      if (fade <= 0) continue;
      if (field.hits.contains(c)) {
        final p = fade < 1
            ? (Paint()
              ..color = _red.withAlpha((255 * fade).round())
              ..strokeWidth = hit.strokeWidth
              ..strokeCap = StrokeCap.round)
            : hit;
        canvas
          ..drawLine(o - Offset(d, d), o + Offset(d, d), p)
          ..drawLine(o - Offset(d, -d), o + Offset(d, -d), p);
      } else {
        canvas.drawCircle(
          o,
          cell * 0.09,
          fade < 1
              ? (Paint()..color = miss.color.withAlpha((160 * fade).round()))
              : miss,
        );
      }
    }

    if (last != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centre(last), width: cell, height: cell)
              .deflate(1.5),
          Radius.circular(cell * 0.25),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = colors.secondary
              .withAlpha((255 * (playing ? phase(0.3, 0.7) : 1)).round()),
      );
    }
  }

  @override
  bool shouldRepaint(_SeaPainter old) =>
      old.field != field ||
      old.colors != colors ||
      old.active != active ||
      old.progress != progress;
}

/// One choice of the field switch above the board.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.secondary.withAlpha(40) : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? colors.secondary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
