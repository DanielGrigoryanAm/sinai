import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/widgets/blot_bid_dialog.dart';

enum BlotPhase { bidding, playing, dealOver }

/// What a player said in the bazar: a bid, a pass or a contra.
@immutable
class BlotWord {
  const BlotWord.bid(Bid this.bid) : contra = false;
  const BlotWord.pass()
      : bid = null,
        contra = false;
  const BlotWord.contra()
      : bid = null,
        contra = true;

  final Bid? bid;
  final bool contra;

  bool get isPass => bid == null && !contra;
}

/// A table with made-up players and bots, to look at the screen before
/// the server game exists. The rules here are only enough to play a deal
/// through: no combinations, no points.
class BlotMockTable extends ChangeNotifier {
  BlotMockTable({Random? random}) : _random = random ?? Random() {
    newDeal();
  }

  final Random _random;

  static const players = {
    Seat.me: BlotPlayer(
      name: 'Вы',
      background: Color(0xFFCDEDEB),
      ink: Color(0xFF0B4F4C),
    ),
    Seat.partner: BlotPlayer(
      name: 'Аня',
      background: Color(0xFFF3D9C4),
      ink: Color(0xFF6A3A1A),
    ),
    Seat.left: BlotPlayer(
      name: 'Гор',
      background: Color(0xFFD6E4F5),
      ink: Color(0xFF1B3A66),
    ),
    Seat.right: BlotPlayer(
      name: 'Лиана',
      background: Color(0xFFE6DAF2),
      ink: Color(0xFF4A2A6A),
    ),
  };

  static const goal = 301;
  int scoreUs = 143;
  int scoreThem = 98;
  int dealNumber = 6;

  BlotPhase phase = BlotPhase.bidding;
  Seat turn = Seat.me;

  /// The bazar so far, by seat.
  final words = <Seat, BlotWord>{};
  Bid? topBid;
  Seat? topBidBy;
  Contract? contract;

  final hands = <Seat, List<BlotCard>>{};
  Seat leader = Seat.right;

  /// The cards on the table in the trick being played.
  final trick = <Seat, BlotCard>{};
  Map<Seat, BlotCard> lastTrick = {};
  Seat? lastTrickWinner;
  int tricksUs = 0;
  int tricksThem = 0;

  /// The trick is full and about to be taken by this seat.
  Seat? taking;

  /// Phrases said at the table, shown for a moment by the seat.
  final phrases = <Seat, String>{};

  final _timers = <Timer>[];
  bool _disposed = false;

  static const _myHand = [
    BlotCard(Rank.eight, Suit.spades),
    BlotCard(Rank.queen, Suit.spades),
    BlotCard(Rank.nine, Suit.hearts),
    BlotCard(Rank.jack, Suit.hearts),
    BlotCard(Rank.ace, Suit.hearts),
    BlotCard(Rank.king, Suit.diamonds),
    BlotCard(Rank.seven, Suit.clubs),
    BlotCard(Rank.ten, Suit.clubs),
  ];

  void newDeal() {
    _cancelTimers();
    phase = BlotPhase.bidding;
    words
      ..clear()
      ..[Seat.left] = const BlotWord.pass()
      ..[Seat.partner] = const BlotWord.bid(Bid(9, Suit.spades))
      ..[Seat.right] = const BlotWord.bid(Bid(10, Suit.diamonds));
    topBid = const Bid(10, Suit.diamonds);
    topBidBy = Seat.right;
    contract = null;
    trick.clear();
    lastTrick = {};
    lastTrickWinner = null;
    taking = null;
    tricksUs = 0;
    tricksThem = 0;
    hands
      ..clear()
      ..[Seat.me] = [..._myHand];
    turn = Seat.me;
    _notify();
  }

  /// The player's word in the bazar. In this mock the bazar ends with it.
  void answer(BidAnswer answer) {
    switch (answer) {
      case BidMade(:final bid):
        words[Seat.me] = BlotWord.bid(bid);
        contract = Contract(bid: bid, by: Seat.me);
      case BidContra():
        words[Seat.me] = const BlotWord.contra();
        contract = Contract(bid: topBid!, by: topBidBy!, multiplier: 2);
      case BidPass():
        words[Seat.me] = const BlotWord.pass();
        contract = Contract(bid: topBid!, by: topBidBy!);
    }
    _notify();
    _later(900, _startPlay);
  }

  void _startPlay() {
    phase = BlotPhase.playing;
    words.clear();
    final rest = [
      for (final s in Suit.values)
        for (final r in Rank.values)
          if (!_myHand.contains(BlotCard(r, s))) BlotCard(r, s),
    ];
    const opening = {
      Seat.right: BlotCard(Rank.ten, Suit.spades),
      Seat.partner: BlotCard(Rank.ace, Suit.spades),
      Seat.left: BlotCard(Rank.seven, Suit.spades),
    };
    rest
      ..removeWhere(opening.containsValue)
      ..shuffle(_random);
    hands[Seat.right] = rest.sublist(0, 7);
    hands[Seat.partner] = rest.sublist(7, 14);
    hands[Seat.left] = rest.sublist(14, 21);
    leader = Seat.right;
    trick
      ..clear()
      ..addAll(opening);
    turn = Seat.me;
    _notify();
  }

  Suit? get trump => contract?.bid.trump;

  /// The suit to follow in the current trick.
  Suit? get ledSuit => trick[leader]?.suit;

  bool canPlay(BlotCard card) =>
      phase == BlotPhase.playing &&
      turn == Seat.me &&
      taking == null &&
      _legal(Seat.me, card);

  /// Must follow suit; without it, must trump unless the partner is
  /// already taking the trick.
  bool _legal(Seat seat, BlotCard card) {
    final hand = hands[seat]!;
    final led = ledSuit;
    if (trick.isEmpty || led == null) return true;
    if (hand.any((c) => c.suit == led)) return card.suit == led;
    final t = trump;
    final partnerTakes = _winner() == _partnerOf(seat);
    if (t != null && !partnerTakes && hand.any((c) => c.suit == t)) {
      return card.suit == t;
    }
    return true;
  }

  Seat _partnerOf(Seat seat) => Seat.values[(seat.index + 2) % 4];

  /// Who takes the trick as it lies now.
  Seat? _winner() {
    if (trick.isEmpty) return null;
    final led = ledSuit!;
    final t = trump;
    Seat? best;
    int score(BlotCard c) => c.suit == t
        ? 100 + c.rank.trumpStrength
        : c.suit == led
            ? c.rank.plainStrength
            : 0;
    for (final e in trick.entries) {
      if (best == null || score(e.value) > score(trick[best]!)) best = e.key;
    }
    return best;
  }

  void play(BlotCard card) {
    if (!canPlay(card)) return;
    _put(Seat.me, card);
  }

  void _put(Seat seat, BlotCard card) {
    if (trick.isEmpty) leader = seat;
    hands[seat]!.remove(card);
    trick[seat] = card;
    if (trick.length == 4) {
      taking = _winner();
      _notify();
      _later(1300, _collect);
    } else {
      turn = seat.next;
      _notify();
      if (turn != Seat.me) _later(800, _botPlays);
    }
  }

  void _botPlays() {
    final hand = hands[turn]!;
    final legal = hand.where((c) => _legal(turn, c)).toList();
    _put(turn, legal[_random.nextInt(legal.length)]);
  }

  void _collect() {
    final winner = taking!;
    if (winner.isUs) {
      tricksUs++;
    } else {
      tricksThem++;
    }
    lastTrick = Map.of(trick);
    lastTrickWinner = winner;
    trick.clear();
    taking = null;
    leader = winner;
    turn = winner;
    if (hands[Seat.me]!.isEmpty) {
      phase = BlotPhase.dealOver;
      dealNumber++;
    } else if (turn != Seat.me) {
      _later(800, _botPlays);
    }
    _notify();
  }

  void say(Seat seat, String text) {
    phrases[seat] = text;
    _notify();
    _later(2500, () {
      if (phrases[seat] == text) phrases.remove(seat);
      _notify();
    });
  }

  void _later(int ms, VoidCallback f) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      if (!_disposed) f();
    });
    _timers.add(timer);
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelTimers();
    super.dispose();
  }
}
