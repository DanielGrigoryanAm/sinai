import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';
import 'package:sinai/features/blot/widgets/blot_bid_dialog.dart';
import 'package:sinai/l10n/l10n.dart';

enum BlotPhase { bidding, playing, dealOver }

/// What a player said in the bazar.
enum WordKind { bid, pass, contra, recontra }

@immutable
class BlotWord {
  const BlotWord.bid(Bid this.bid) : kind = WordKind.bid;
  const BlotWord.pass()
      : bid = null,
        kind = WordKind.pass;
  const BlotWord.contra()
      : bid = null,
        kind = WordKind.contra;
  const BlotWord.recontra()
      : bid = null,
        kind = WordKind.recontra;

  final Bid? bid;
  final WordKind kind;
}

/// A table with made-up players and bots, to look at the screen before
/// the server game exists. The rules here are only enough to play a deal
/// through: no combinations, no points.
class BlotMockTable extends ChangeNotifier {
  BlotMockTable({Random? random}) : _random = random ?? Random() {
    newDeal();
  }

  final Random _random;

  /// Made-up players, named in the app's language (Armenian or Russian).
  static Map<Seat, BlotPlayer> get players =>
      LocaleStore.instance.locale.languageCode == 'hy'
          ? _playersHy
          : _playersRu;

  static const _playersRu = {
    Seat.me: BlotPlayer(name: 'Вы', background: _meBg, ink: _meInk),
    Seat.partner: BlotPlayer(name: 'Аня', background: _aBg, ink: _aInk),
    Seat.left: BlotPlayer(name: 'Гор', background: _gBg, ink: _gInk),
    Seat.right: BlotPlayer(name: 'Лиана', background: _lBg, ink: _lInk),
  };

  static const _playersHy = {
    Seat.me: BlotPlayer(name: 'Դուք', background: _meBg, ink: _meInk),
    Seat.partner: BlotPlayer(name: 'Անի', background: _aBg, ink: _aInk),
    Seat.left: BlotPlayer(name: 'Գոռ', background: _gBg, ink: _gInk),
    Seat.right: BlotPlayer(name: 'Լիանա', background: _lBg, ink: _lInk),
  };

  static const _meBg = Color(0xFFCDEDEB), _meInk = Color(0xFF0B4F4C);
  static const _aBg = Color(0xFFF3D9C4), _aInk = Color(0xFF6A3A1A);
  static const _gBg = Color(0xFFD6E4F5), _gInk = Color(0xFF1B3A66);
  static const _lBg = Color(0xFFE6DAF2), _lInk = Color(0xFF4A2A6A);

  static const goal = 301;

  /// How long the taken cards take to reach the winner.
  static const sweepMs = 560;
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

  /// The opponent who doubled our bid, waiting for our answer.
  Seat? contraBy;

  /// The bazar waits for the player's word.
  bool myWordDue = false;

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

  /// The taken trick's cards are on their way to [taking].
  bool sweeping = false;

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
    contraBy = null;
    myWordDue = true;
    trick.clear();
    lastTrick = {};
    lastTrickWinner = null;
    taking = null;
    sweeping = false;
    tricksUs = 0;
    tricksThem = 0;
    hands
      ..clear()
      ..[Seat.me] = [..._myHand];
    turn = Seat.me;
    _notify();
  }

  /// The player's word in the bazar. In this mock a bid of ours is
  /// always doubled (Լիանա says contra), to show the answer to it; any
  /// other word ends the bazar.
  void answer(BidAnswer answer) {
    myWordDue = false;
    switch (answer) {
      case BidMade(:final bid):
        words[Seat.me] = BlotWord.bid(bid);
        topBid = bid;
        topBidBy = Seat.me;
        _notify();
        _later(1100, () {
          words[Seat.right] = const BlotWord.contra();
          contraBy = Seat.right;
          myWordDue = true;
          _notify();
        });
        return;
      case BidRecontra():
        words[Seat.me] = const BlotWord.recontra();
        contract = Contract(bid: topBid!, by: Seat.me, multiplier: 4);
      case BidContra():
        words[Seat.me] = const BlotWord.contra();
        contract = Contract(bid: topBid!, by: topBidBy!, multiplier: 2);
      case BidPass():
        words[Seat.me] = const BlotWord.pass();
        contract = Contract(
          bid: topBid!,
          by: topBidBy!,
          multiplier: contraBy != null ? 2 : 1,
        );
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

  /// The trick in the order the cards were put, from [leader].
  List<Played> get _played => [
        for (var seat = leader, i = 0; i < 4; seat = seat.next, i++)
          if (trick[seat] != null) (seat: seat, card: trick[seat]!),
      ];

  /// By the rules in `engine/blot_rules.dart`.
  bool _legal(Seat seat, BlotCard card) => legalCards(
        seat: seat,
        hand: hands[seat]!,
        trick: _played,
        trump: trump,
      ).contains(card);

  /// Who takes the trick as it lies now.
  Seat? _winner() => trickWinner(_played, trump);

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
      // A moment to see who takes it, then the cards go to them.
      _later(900, () {
        sweeping = true;
        _notify();
      });
      _later(900 + sweepMs, _collect);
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
    sweeping = false;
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
