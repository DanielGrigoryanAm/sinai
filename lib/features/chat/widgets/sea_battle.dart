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

  SeaGame get _game => widget.game;

  double get _fieldSize => widget.size;
  String get _uid => currentUserId() ?? '';

  @override
  void initState() {
    super.initState();
    _loadFleet();
  }

  @override
  void didUpdateWidget(SeaBoardView old) {
    super.didUpdateWidget(old);
    if (old.game.id != _game.id) {
      _draft = SeaGame.randomFleet();
      _fleet = null;
      _fleetOf = null;
      _picked = null;
    }
    if (old.game.turn != _game.turn || old.game.started != _game.started) {
      _picked = null;
    }
    _loadFleet();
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
    final shown = _picked ?? auto;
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
  });

  final List<List<int>> ships;
  final Set<int> shots;
  final Set<int> hits;
  final List<List<int>> sunk;
  final int? last;
}

class _SeaField extends StatelessWidget {
  const _SeaField({required this.size, required this.field, this.onTap});

  final double size;
  final _Field field;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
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
              onTap!(row * SeaGame.size + col);
            },
      child: CustomPaint(
        size: Size.square(size),
        painter: _SeaPainter(
          field: field,
          colors: context.colorTheme,
          active: onTap != null,
        ),
      ),
    );
  }
}

class _SeaPainter extends CustomPainter {
  _SeaPainter(
      {required this.field, required this.colors, required this.active});

  final _Field field;
  final ColorTheme colors;

  /// The user may shoot here; the water is a little deeper.
  final bool active;

  static const _water = Color(0xFF2F8CE0);
  static const _red = Color(0xFFE53935);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / SeaGame.size;
    final board = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(board, const Radius.circular(10)),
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

    final sunk = {for (final s in field.sunk) ...s};
    for (final s in field.ships) {
      if (!s.any(sunk.contains)) ship(s, colors.textSecondary.withAlpha(150));
    }
    for (final s in field.sunk) {
      ship(s, _red.withAlpha(70));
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
    for (final c in field.shots) {
      final o = centre(c);
      if (field.hits.contains(c)) {
        final d = cell * 0.24;
        canvas
          ..drawLine(o - Offset(d, d), o + Offset(d, d), hit)
          ..drawLine(o - Offset(d, -d), o + Offset(d, -d), hit);
      } else {
        canvas.drawCircle(o, cell * 0.09, miss);
      }
    }

    final last = field.last;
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
          ..color = colors.secondary,
      );
    }
  }

  @override
  bool shouldRepaint(_SeaPainter old) =>
      old.field != field || old.colors != colors || old.active != active;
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
