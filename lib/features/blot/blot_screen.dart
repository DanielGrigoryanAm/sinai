import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/features/blot/blot_table.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/engine/blot_combos.dart';
import 'package:sinai/features/blot/engine/blot_deal.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';
import 'package:sinai/features/blot/widgets/blot_bid_dialog.dart';
import 'package:sinai/features/blot/widgets/blot_card.dart';
import 'package:sinai/features/blot/widgets/blot_seat.dart';
import 'package:sinai/features/blot/widgets/blot_settings_sheet.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// Bazar Blot on a screen of its own: the table with the other three
/// players, the player's hand below it, quick phrases at the bottom.
///
/// Plays [table] (four people in a chat, see [BlotServerTable]); without
/// one, a game against bots.
class BlotScreen extends StatefulWidget {
  const BlotScreen({super.key, this.table});

  /// Kept by whoever gave it: the screen doesn't dispose of it.
  final BlotTable? table;

  @override
  State<BlotScreen> createState() => _BlotScreenState();
}

class _BlotScreenState extends State<BlotScreen>
    with SingleTickerProviderStateMixin {
  late final _table = widget.table ?? BlotTable.bots();

  /// The time left for the current turn, 1 → 0.
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  );
  Object? _clockFor;
  bool _dialogOpen = false;

  /// Who had said Քուանշ when the bid dialog opened, and whether the
  /// screen is closing that dialog because the bazar moved on.
  Seat? _dialogContra;
  bool _closingDialog = false;
  BlotDeck? _cachedDeck;

  @override
  void initState() {
    super.initState();
    _table.addListener(_onTable);
    _onTable();
  }

  @override
  void dispose() {
    _bidAsk?.cancel();
    _table.removeListener(_onTable);
    if (widget.table == null) _table.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _onTable() {
    final t = _table;
    // A new turn restarts the clock.
    final key = (t.phase, t.turn, t.trick.length, t.taking, t.turnEndsAt);
    if (key != _clockFor) {
      _clockFor = key;
      final ends = t.turnEndsAt;
      if (ends != null) {
        // The room's clock: the same seconds left on every phone.
        // A pause before the turn (the last word in the bazar, a trick
        // flying) makes it longer than a turn: the bar runs out with it.
        final left = ends.difference(DateTime.now()).inMilliseconds;
        final span = math.max(left, t.turnLengthMs);
        _clock
          ..duration = Duration(milliseconds: span)
          ..reverse(from: (left / span).clamp(0.0, 1.0));
      } else {
        _clock
          ..duration = Duration(seconds: t.turn == Seat.me ? 20 : 4)
          ..reverse(from: t.turn == Seat.me ? 0.9 : 1);
      }
    }
    // A Քուանշ said out of turn, or the turn gone elsewhere, leaves the
    // open bid dialog behind: it closes and is asked again if still due.
    if (_dialogOpen &&
        !_closingDialog &&
        (!t.myWordDue || t.contraBy != _dialogContra)) {
      _closingDialog = true;
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (t.phase == BlotPhase.bidding && t.myWordDue) {
      // The word just said by the one before stays in sight a moment
      // before the dialog covers the table (Daniel, 2026-12-04); the
      // first word of a deal is asked at once.
      if (!_dialogOpen && _bidAsk == null) {
        _bidAsk = Timer(
          Duration(milliseconds: t.words.isEmpty ? 0 : _bidPauseMs),
          () {
            _bidAsk = null;
            _askBid();
          },
        );
      }
    } else {
      _bidAsk?.cancel();
      _bidAsk = null;
    }
  }

  /// How long the last word before ours is shown before the bid dialog.
  static const _bidPauseMs = 1500;
  Timer? _bidAsk;

  /// What the other three said last, in the order they spoke.
  List<BazarSaid> _lastRound(BlotTable t) {
    final order = [Seat.me.next, Seat.me.next.next, Seat.me.next.next.next];
    return [
      for (final seat in order)
        if (t.words[seat] case final word?)
          (
            name: t.players[seat]!.name,
            bid: word.bid,
            text: switch (word.kind) {
              WordKind.pass => blotL10n.blotPass,
              WordKind.contra => blotL10n.blotContra,
              WordKind.recontra => blotL10n.blotRecontra,
              WordKind.bid => null,
            },
            muted: word.kind == WordKind.pass,
          ),
    ];
  }

  Future<void> _askBid() async {
    final t = _table;
    if (_dialogOpen || !mounted || !t.myWordDue) return;
    setState(() => _dialogOpen = true);
    _dialogContra = t.contraBy;
    final answer = await showBidDialog(
      context,
      current: t.topBid,
      currentBy: t.topBidBy == null ? null : t.players[t.topBidBy]!.name,
      own: t.topBidBy == Seat.me,
      canContra: t.canContra,
      contraBy: t.contraBy == null ? null : t.players[t.contraBy]!.name,
      lastRound: _lastRound(t),
    );
    if (mounted) setState(() => _dialogOpen = false);
    if (_closingDialog) {
      _closingDialog = false;
      if (mounted) _onTable();
      return;
    }
    if (answer != null && mounted) t.answer(answer);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_table, BlotSettings.instance]),
      builder: (context, _) {
        final settings = BlotSettings.instance;
        // The pictures of a newly chosen deck load ahead of the deal.
        if (_cachedDeck != settings.deck) {
          _cachedDeck = settings.deck;
          precacheBlotDeck(context);
        }
        final p = settings.palette;
        return Scaffold(
          backgroundColor: p.felt,
          body: SafeArea(
            bottom: false,
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              // With the bid dialog open everything is dimmed but the
              // hand, which stays clear to decide by.
              child: Column(
                children: [
                  Expanded(
                    child: _Dim(
                      on: _dialogOpen,
                      child: Column(
                        children: [
                          _TopBar(table: _table, palette: p),
                          _Score(table: _table, palette: p),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
                              child: _Table(
                                table: _table,
                                palette: p,
                                clock: _clock,
                              ),
                            ),
                          ),
                          _Hint(
                            table: _table,
                            palette: p,
                            clock: _clock,
                            onBid: _askBid,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_table.myCombos.isNotEmpty)
                    _Announce(table: _table, palette: p)
                  else if (_table.heldCombos.isNotEmpty)
                    _Dim(
                      on: _dialogOpen,
                      child: _ComboHint(combos: _table.heldCombos),
                    ),
                  _Hand(table: _table, palette: p),
                  _Dim(on: _dialogOpen, child: _Phrases(table: _table)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Darkens [child] while [on], as a dialog's backdrop would.
class _Dim extends StatelessWidget {
  const _Dim({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const ColoredBox(color: Color(0x73000000)),
              ),
            ),
          ),
        ],
      );
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.label,
    required this.child,
    required this.onTap,
  });

  final String label;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.black.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox.square(dimension: 44, child: Center(child: child)),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.table,
    required this.palette,
  });

  final BlotTable table;
  final BlotPalette palette;

  @override
  Widget build(BuildContext context) {
    final contract = table.contract;
    final Widget middle;
    if (contract == null || table.phase == BlotPhase.bidding) {
      middle = Text(
        blotL10n.blotBidding(table.dealNumber),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      );
    } else {
      final trump = contract.bid.trump;
      middle = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
            ),
            child: trump == null
                ? Text(
                    blotL10n.blotNoTrump,
                    style: const TextStyle(
                      color: Color(0xFF26403F),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : SuitIcon(trump, size: 19, color: trump.color()),
          ),
          Text(
            contract.bid.valueLabel,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          if (contract.bid.capot) const CapotMark(size: 15),
          Text(
            contract.by.isUs ? blotL10n.blotUs : blotL10n.blotThem,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          if (contract.multiplier > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${(contract.multiplier > 2 ? blotL10n.blotRecontra : blotL10n.blotContra).toUpperCase()} ×${contract.multiplier}',
                style: TextStyle(
                  color: palette.onAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          _SquareButton(
            label: blotL10n.back,
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
          ),
          Expanded(
            child: Center(
              child: Container(
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: middle),
              ),
            ),
          ),
          _SquareButton(
            label: blotL10n.blotSettings,
            onTap: () => showBlotSettings(context),
            child: const Icon(Icons.palette_outlined,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 8),
          _SquareButton(
            label: blotL10n.chat,
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.chat_bubble_outline_rounded,
                color: Colors.white, size: 21),
          ),
        ],
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.table, required this.palette});

  final BlotTable table;
  final BlotPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget side(String label, int score, Color color, Color labelColor) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: labelColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: score / BlotTable.goal,
                  minHeight: 6,
                  color: color,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        );

    final dim = Colors.white.withValues(alpha: 0.78);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Row(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          side(blotL10n.blotUs, table.scoreUs, palette.accent, palette.accent),
          Text(
            blotL10n.blotGoal(BlotTable.goal),
            style: TextStyle(
                color: dim, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          side(blotL10n.blotThem, table.scoreThem,
              Colors.white.withValues(alpha: 0.7), dim),
        ],
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({
    required this.table,
    required this.palette,
    required this.clock,
  });

  final BlotTable table;
  final BlotPalette palette;
  final Animation<double> clock;

  Widget? _bubble(Seat seat) {
    final shown = table.reveals[seat];
    if (shown != null) return _RevealBubble(shown, key: ValueKey(shown.id));
    final phrase = table.phrases[seat];
    if (phrase != null) {
      return SeatBubble(
          child: Text(phrase, style: const TextStyle(fontSize: 12)));
    }
    final combos = table.announced[seat];
    // On the second trick the cards came up for a moment (reveals).
    if (combos != null) {
      return table.showingCombos ? null : _comboBubble(combos);
    }
    final word = table.words[seat];
    if (word == null) return null;
    switch (word.kind) {
      case WordKind.pass:
        return SeatBubble(muted: true, child: Text(blotL10n.blotPass));
      case WordKind.contra:
        return SeatBubble(child: Text(blotL10n.blotContra));
      case WordKind.recontra:
        return SeatBubble(child: Text(blotL10n.blotRecontra));
      case WordKind.bid:
    }
    return SeatBubble(child: BidLabel(word.bid!));
  }

  Widget _seat(Seat seat) => BlotSeat(
        player: table.players[seat]!,
        accent: palette.accent,
        partner: seat == Seat.partner,
        active: table.turn == seat &&
            table.taking == null &&
            table.phase != BlotPhase.dealOver,
        timeLeft: clock,
        bubble: _bubble(seat),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.inner,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final cw = math.min(w * 0.17, h * 0.17).clamp(46.0, 68.0);
          final ch = cw * 1.4;
          final trickW = cw * 3 + 8;
          final trickH = ch * 2.6;
          final trickLeft = (w - trickW) / 2;
          final trickTop = math.max(h * 0.52 - trickH / 2, 84.0);
          // Where each player sits, in the trick's own coordinates: the
          // taken cards go there. Mine are below the table, by the hand.
          final seats = {
            Seat.partner: Offset(w / 2, 39),
            Seat.left: Offset(41, h * 0.36 + 29),
            Seat.right: Offset(w - 41, h * 0.36 + 29),
            Seat.me: Offset(w / 2, h + 90),
          }.map((s, o) => MapEntry(s, o - Offset(trickLeft, trickTop)));
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // The trick first: the players' bubbles stay above it.
              Positioned(
                left: trickLeft,
                top: trickTop,
                width: trickW,
                height: trickH,
                child: table.phase == BlotPhase.bidding
                    ? _BidCenter(table: table)
                    : table.lastScore != null
                        ? const SizedBox()
                        : _Trick(
                            table: table,
                            palette: palette,
                            cardWidth: cw,
                            seats: seats,
                          ),
              ),
              Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: Center(child: _seat(Seat.partner)),
              ),
              Positioned(
                left: 6,
                top: h * 0.36,
                width: 70,
                child: _seat(Seat.left),
              ),
              Positioned(
                right: 6,
                top: h * 0.36,
                width: 70,
                child: _seat(Seat.right),
              ),
              if (table.lastScore case final score?)
                Positioned(
                  left: 16,
                  right: 16,
                  top: trickTop - 10,
                  child: _DealResult(
                    table: table,
                    score: score,
                    palette: palette,
                  ),
                ),
              if (table.phase != BlotPhase.bidding) ...[
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: _Pill(
                    onTap: table.lastTrick.isEmpty
                        ? null
                        : () => _showLastTrick(context),
                    child: Text(blotL10n.blotLastTrick),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: _Pill(
                    // Card points taken so far, to see how far the bid is.
                    child: Text.rich(
                      TextSpan(
                        text: '${blotL10n.blotScorePoints} ',
                        children: [
                          TextSpan(
                            text: '${table.pointsUs}',
                            style: TextStyle(color: palette.accent),
                          ),
                          TextSpan(text: ' : ${table.pointsThem}'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showLastTrick(BuildContext context) {
    final cards = table.lastTrick;
    final winner = table.lastTrickWinner;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: palette.inner,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(
                blotL10n.blotLastTrick,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  for (final e in cards.entries)
                    Column(
                      spacing: 6,
                      children: [
                        BlotCardView(
                          card: e.value,
                          width: 52,
                          ring: e.key == winner ? palette.accent : null,
                        ),
                        Text(
                          table.players[e.key]!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              child: child,
            ),
          ),
        ),
      );
}

/// The middle of the table in the bazar: the bid to beat.
class _BidCenter extends StatelessWidget {
  const _BidCenter({required this.table});

  final BlotTable table;

  @override
  Widget build(BuildContext context) {
    final bid = table.topBid;
    final dim = Colors.white.withValues(alpha: 0.78);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Text(
          blotL10n.blotCurrentBid.toUpperCase(),
          style:
              TextStyle(color: dim, fontSize: 11, fontWeight: FontWeight.w700),
        ),
        if (bid == null)
          Text(blotL10n.blotNoBidYet, style: TextStyle(color: dim))
        else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: BidLabel(bid, size: 28),
          ),
          Text(
            table.players[table.topBidBy]!.name,
            style: TextStyle(
                color: dim, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          // Քուանշ at any moment of the bazar, against the opponents'
          // bid only (Daniel, 2026-12-18).
          if (table.canContra)
            Material(
              color: const Color(0xFFD32F2F),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: table.contra,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                  child: Text(
                    blotL10n.blotContra,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// The trick as a cross: each card in front of the one who played it.
class _Trick extends StatelessWidget {
  const _Trick({
    required this.table,
    required this.palette,
    required this.cardWidth,
    required this.seats,
  });

  final BlotTable table;
  final BlotPalette palette;
  final double cardWidth;

  /// The middle of each player's seat, in this widget's coordinates.
  final Map<Seat, Offset> seats;

  @override
  Widget build(BuildContext context) {
    final cw = cardWidth, ch = cw * 1.4;
    final spots = {
      Seat.partner: (Offset(cw + 4, 0), 0.0),
      Seat.left: (Offset(0, ch * 0.8), -0.14),
      Seat.right: (Offset(cw * 2 + 8, ch * 0.8), 0.14),
      Seat.me: (Offset(cw + 4, ch * 1.6), 0.0),
    };
    final mine = table.trick[Seat.me];
    // Taken: every card slides to the winner's seat, shrinking and fading.
    final to = table.sweeping ? seats[table.taking] : null;
    final sweep = to == null
        ? Duration.zero
        : const Duration(milliseconds: BlotTable.sweepMs);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final e in spots.entries)
          AnimatedPositioned(
            duration: sweep,
            curve: Curves.easeInOutCubic,
            left: to == null ? e.value.$1.dx : to.dx - cw / 2,
            top: to == null ? e.value.$1.dy : to.dy - ch / 2,
            child: AnimatedScale(
              duration: sweep,
              curve: const Interval(0.35, 1, curve: Curves.easeIn),
              scale: to == null ? 1 : 0.5,
              child: AnimatedOpacity(
                duration: sweep,
                curve: const Interval(0.8, 1, curve: Curves.easeIn),
                opacity: to == null ? 1 : 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  // A taken card is gone at once: it has already flown away.
                  reverseDuration: Duration.zero,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(a),
                      child: child,
                    ),
                  ),
                  child: switch (table.trick[e.key]) {
                    final card? => Transform.rotate(
                        key: ValueKey(card),
                        angle: e.value.$2,
                        child: BlotCardView(
                          card: card,
                          width: cw,
                          trump: card.suit == table.trump,
                          ring: table.taking == e.key ? palette.accent : null,
                        ),
                      ),
                    null
                        when e.key == Seat.me &&
                            mine == null &&
                            table.turn == Seat.me &&
                            table.phase == BlotPhase.playing =>
                      BlotCardSlot(
                        key: const ValueKey('slot'),
                        width: cw,
                        color: palette.accent,
                        label: blotL10n.blotYourTurn,
                      ),
                    null => SizedBox(
                        key: const ValueKey('empty'), width: cw, height: ch),
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Under the table: whose turn and what to do, with the clock.
class _Hint extends StatelessWidget {
  const _Hint({
    required this.table,
    required this.palette,
    required this.clock,
    required this.onBid,
  });

  final BlotTable table;
  final BlotPalette palette;
  final Animation<double> clock;
  final VoidCallback onBid;

  @override
  Widget build(BuildContext context) {
    final t = table;
    final mine = t.turn == Seat.me;
    // The text, given its style: it depends on whether the pill is a button.
    Widget Function(TextStyle) text;
    VoidCallback? onTap;
    var showClock = true;

    if (t.phase == BlotPhase.dealOver) {
      showClock = false;
      if (t.gameWinner != null) {
        final ready = t.readyCount;
        if (ready == null) {
          text = (s) => Text(blotL10n.blotNewGame, style: s);
        } else {
          // A new game when all four say Ready; a tap takes it back.
          text = (s) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (t.meReady)
                    Icon(Icons.check_rounded, color: s.color, size: 18),
                  Text('${blotL10n.blotReady} · $ready/4', style: s),
                ],
              );
        }
        onTap = t.newGame;
      } else {
        // The next deal starts by itself for everyone, nothing to press:
        // only the seconds left, as a ring and a number.
        const seconds = BlotTable.nextDealMs / 1000;
        text = (s) => TweenAnimationBuilder<double>(
              key: ValueKey(('next', t.dealNumber, t.allPassed)),
              tween: Tween(begin: seconds, end: 0),
              duration: const Duration(milliseconds: BlotTable.nextDealMs),
              builder: (_, v, __) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  CustomPaint(
                    size: const Size.square(22),
                    painter: TimerRingPainter(v / seconds, palette.accent),
                  ),
                  Text(
                    t.allPassed
                        ? '${blotL10n.blotAllPassed} · ${v.ceil()}'
                        : '${v.ceil()}',
                    style: s,
                  ),
                ],
              ),
            );
      }
    } else if (t.taking != null) {
      final name = table.players[t.taking]!.name;
      text = (s) => Text(blotL10n.blotTrickTo(name), style: s);
      showClock = false;
    } else if (t.phase == BlotPhase.bidding) {
      text = (s) => Text(mine ? blotL10n.blotYourCall : '…', style: s);
      if (t.myWordDue) onTap = onBid;
    } else if (mine) {
      final led = t.ledSuit;
      final follow = led != null && t.hands[Seat.me]!.any((c) => c.suit == led);
      if (follow) {
        // "follow {suit}" with the suit drawn where the placeholder is.
        final parts = blotL10n.blotFollowSuit('\u0000').split('\u0000');
        text = (s) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${blotL10n.blotYourTurn} · ${parts.first}', style: s),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: SuitIcon(led, size: 14, color: led.color()),
                ),
                if (parts.length > 1) Text(parts.last, style: s),
              ],
            );
      } else {
        text = (s) => Text(blotL10n.blotYourTurn, style: s);
      }
    } else {
      final name = table.players[t.turn]!.name;
      text = (s) => Text('$name …', style: s);
    }

    final button = onTap != null;
    final fg = button ? palette.onAccent : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: button ? palette.accent : Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(showClock ? 8 : 16, 7, 16, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (showClock)
                  AnimatedBuilder(
                    animation: clock,
                    builder: (_, __) => CustomPaint(
                      size: const Size.square(22),
                      painter: TimerRingPainter(
                        clock.value,
                        button ? palette.onAccent : palette.accent,
                      ),
                    ),
                  ),
                text(TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: button ? FontWeight.w800 : FontWeight.w600,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The player's cards as a fan. Playable ones rise and get a ring; the
/// rest are darkened. In the bazar the hand is small and only shown.
class _Hand extends StatelessWidget {
  const _Hand({
    required this.table,
    required this.palette,
  });

  final BlotTable table;
  final BlotPalette palette;

  @override
  Widget build(BuildContext context) {
    final cards = table.hands[Seat.me]!;
    final bidding = table.phase == BlotPhase.bidding;
    final myPhrase = table.phrases[Seat.me];
    final myCombos = table.announced[Seat.me];
    final myReveal = table.reveals[Seat.me];
    return SizedBox(
      height: bidding ? 106 : 156,
      child: LayoutBuilder(
        builder: (context, box) {
          final n = cards.length;
          final w = box.maxWidth;
          // In the bazar the cards overlap a little, so they can be bigger
          // and still fit (Daniel, 2026-12-04).
          final cw = bidding
              ? math.min(54.0, (w - 24) / (1 + (n - 1) * 0.8))
              : math.min(72.0, (w - 24) / (1 + (n - 1) * 0.62));
          final step = bidding ? cw * 0.8 : cw * 0.62;
          final total = cw + step * (n - 1);
          final left0 = (w - total) / 2;
          final yourTurn = table.turn == Seat.me &&
              table.phase == BlotPhase.playing &&
              table.taking == null;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < n; i++)
                _handCard(cards[i], i, n, cw, left0 + step * i,
                    bidding: bidding, yourTurn: yourTurn),
              if (myReveal != null)
                Positioned(
                  top: -30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _RevealBubble(myReveal, key: ValueKey(myReveal.id)),
                  ),
                )
              else if (myPhrase == null &&
                  myCombos != null &&
                  !table.showingCombos)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Center(child: _comboBubble(myCombos)),
                ),
              if (myReveal == null && myPhrase != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SeatBubble(
                      child:
                          Text(myPhrase, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _handCard(
    BlotCard card,
    int i,
    int n,
    double cw,
    double left, {
    required bool bidding,
    required bool yourTurn,
  }) {
    final ok = table.canPlay(card);
    final k = i - (n - 1) / 2;
    final dim = yourTurn && !ok;
    // A card of a combination is ringed in gold until the first card, so
    // the player notices it.
    final combo = table.heldComboCards.contains(card);
    final view = BlotCardView(
      card: card,
      width: cw,
      trump: card.suit == table.trump,
      ring: combo ? comboGold : (ok ? palette.accent : null),
      dimmed: dim,
    );
    if (bidding) {
      return Positioned(left: left, top: 26, child: view);
    }
    return AnimatedPositioned(
      key: ValueKey(card),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      left: left,
      // An arc: the outer cards lower and turned outwards.
      top: 30 + k * k * 1.4 - (ok ? 18 : 0),
      child: Transform.rotate(
        angle: k * 0.05,
        child: Semantics(
          button: ok,
          enabled: ok,
          label: card.label,
          child: GestureDetector(
            onTap: ok ? () => table.play(card) : null,
            child: view,
          ),
        ),
      ),
    );
  }
}

class _Phrases extends StatelessWidget {
  const _Phrases({required this.table});

  final BlotTable table;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final key in BlotTable.phraseKeys)
              Material(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => table.sayPhrase(key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Text(
                      BlotTable.phraseText(key),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What a player announced, named, on the first trick.
Widget _comboBubble(List<Combo> combos) =>
    SeatBubble(child: Text(combos.map(comboName).join(' · ')));

/// Cards shown for a moment ([BlotTable.reveal]): small cards under
/// their name, growing in, held, then fading away, in
/// [BlotTable.revealMs].
class _RevealBubble extends StatefulWidget {
  const _RevealBubble(this.reveal, {super.key});

  final BlotReveal reveal;

  @override
  State<_RevealBubble> createState() => _RevealBubbleState();
}

class _RevealBubbleState extends State<_RevealBubble>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: BlotTable.revealMs),
  )..forward();

  static final _show = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: 1.0)
          .chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 15,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 70),
    TweenSequenceItem(
      tween:
          Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
      weight: 15,
    ),
  ]);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reveal;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final t = _show.evaluate(_anim);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 7),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: comboGold, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text(
              r.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: comboGold,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                for (final group in r.groups)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      for (final c in group) BlotCardView(card: c, width: 24),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A combination's cards in short: "9 10 J ♥", "J ♠♥♣♦".
class _ComboCards extends StatelessWidget {
  const _ComboCards(this.combo);

  final Combo combo;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 12, fontWeight: FontWeight.w800);
    if (combo.kind == ComboKind.four) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Text(combo.top.label, style: style),
          for (final c in combo.cards)
            SuitIcon(c.suit, size: 11, color: c.suit.color()),
        ],
      );
    }
    final suit = combo.cards.first.suit;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        Text(
          combo.cards.map((c) => c.rank.label).join(' '),
          style: style.copyWith(color: suit.color()),
        ),
        SuitIcon(suit, size: 11, color: suit.color()),
      ],
    );
  }
}

/// The ring and hint colour of the player's combinations.
const comboGold = Color(0xFFFFC83D);

/// Above the hand from the deal until the player's turn: the combinations
/// they hold, so they don't miss them.
class _ComboHint extends StatelessWidget {
  const _ComboHint({required this.combos});

  final List<Combo> combos;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: comboGold, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              const Icon(Icons.star_rounded, size: 16, color: comboGold),
              Flexible(
                child: Text(
                  blotL10n.blotYouHave(combos.map(comboName).join(' · ')),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: comboGold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Above the hand on the first card: the player's combinations, then
/// Announce (big, green) or Don't announce (small, red); no card is played
/// before. Once answered, a tap on a combination still leaves it out.
class _Announce extends StatelessWidget {
  const _Announce({required this.table, required this.palette});

  final BlotTable table;
  final BlotPalette palette;

  static const _green = Color(0xFF2E9D4F);
  static const _red = Color(0xFFC6392F);

  @override
  Widget build(BuildContext context) {
    final chips = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        if (table.announceDecided)
          Text(
            blotL10n.blotAnnounce,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        for (final c in table.myCombos)
          _AnnounceChip(
            combo: c,
            chosen: table.announceChosen.contains(c),
            palette: palette,
            onTap: table.announceDecided ? () => table.toggleAnnounce(c) : null,
          ),
      ],
    );
    if (table.announceDecided) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: chips,
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          chips,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 10,
            children: [
              Expanded(
                flex: 3,
                child: _AnnounceButton(
                  label: blotL10n.blotDeclare,
                  color: _green,
                  height: 50,
                  fontSize: 17,
                  onTap: () => table.decideAnnounce(true),
                ),
              ),
              Expanded(
                flex: 2,
                child: _AnnounceButton(
                  label: blotL10n.blotNoDeclare,
                  color: _red,
                  height: 38,
                  fontSize: 13,
                  onTap: () => table.decideAnnounce(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnnounceButton extends StatelessWidget {
  const _AnnounceButton({
    required this.label,
    required this.color,
    required this.height,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final Color color;
  final double height;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            height: height,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _AnnounceChip extends StatelessWidget {
  const _AnnounceChip({
    required this.combo,
    required this.chosen,
    required this.palette,
    required this.onTap,
  });

  final Combo combo;
  final bool chosen;
  final BlotPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: chosen,
        child: Material(
          color: chosen ? palette.accent : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Text(
                    comboName(combo),
                    style: TextStyle(
                      color: chosen ? palette.onAccent : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: _ComboCards(combo),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// After the last trick: whether the bid was made and what each team
/// writes, in the middle of the table.
class _DealResult extends StatelessWidget {
  const _DealResult({
    required this.table,
    required this.score,
    required this.palette,
  });

  final BlotTable table;
  final DealScore score;
  final BlotPalette palette;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A1A1A);
    const dim = Color(0xFF5B6B6A);
    final bidUs = table.contract?.by.isUs ?? false;
    TableRow row(String label, int us, int them, {bool bold = false}) {
      final style = TextStyle(
        color: bold ? ink : dim,
        fontSize: bold ? 17 : 14,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      );
      return TableRow(children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(label, style: style),
        ),
        Text('$us', textAlign: TextAlign.end, style: style),
        Text('$them', textAlign: TextAlign.end, style: style),
      ]);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: ink),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            if (table.gameWinner case final winner?)
              Text(
                '${blotL10n.blotGameOver} · '
                '${winner == Team.us ? blotL10n.blotUs : blotL10n.blotThem}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (table.contract case final c?) ...[
                  BidLabel(c.bid, size: 15),
                  Text(
                    bidUs ? blotL10n.blotUs : blotL10n.blotThem,
                    style: const TextStyle(color: dim, fontSize: 13),
                  ),
                ],
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: score.made
                        ? const Color(0xFFDDF3E4)
                        : const Color(0xFFFBE0DC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    score.made
                        ? blotL10n.blotDealMade
                        : blotL10n.blotDealFailed,
                    style: TextStyle(
                      color: score.made
                          ? const Color(0xFF1E6B3A)
                          : const Color(0xFFA0301F),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(),
                1: FixedColumnWidth(64),
                2: FixedColumnWidth(64),
              },
              children: [
                TableRow(children: [
                  const SizedBox(),
                  Text(blotL10n.blotUs,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  Text(blotL10n.blotThem,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                ]),
                row(blotL10n.blotScoreBid, score.forBid[Team.us]!,
                    score.forBid[Team.them]!),
                row(blotL10n.blotScorePoints, score.forPlay[Team.us]!,
                    score.forPlay[Team.them]!),
                row(blotL10n.blotScoreTotal, score.points[Team.us]!,
                    score.points[Team.them]!,
                    bold: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
