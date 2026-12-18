import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/engine/blot_bazar.dart';
import 'package:sinai/features/blot/engine/blot_combos.dart';
import 'package:sinai/features/blot/engine/blot_deal.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';
import 'package:sinai/features/blot/widgets/blot_bid_dialog.dart';
import 'package:sinai/features/blot/blot_l10n.dart';
import 'package:sinai/l10n/l10n.dart';

enum BlotPhase { bidding, playing, dealOver }

/// A combination's name at the table.
String comboName(Combo c) => switch (c.kind) {
      ComboKind.terz => blotL10n.blotTerz,
      ComboKind.fifty => '50',
      ComboKind.hundred => '100',
      ComboKind.four => blotL10n.blotFour,
    };

/// Cards shown for a moment by a seat ([BlotTable.reveal]).
@immutable
class BlotReveal {
  const BlotReveal(this.id, this.label, this.groups);

  /// New for every reveal, so the same cards shown again animate again.
  final int id;
  final String label;
  final List<List<BlotCard>> groups;
}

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

/// The game at the table, seen from the user's seat ([Seat.me]): the
/// deal, the bazar, play, combinations and the score by the rules in
/// `engine/`, against made-up players ([BlotTable.bots]). A game in a
/// chat ([BlotServerTable]) fills the same fields from the server.
class BlotTable extends ChangeNotifier {
  BlotTable.bots({Random? random})
      : _random = random ?? Random(),
        players = botPlayers {
    newDeal();
  }

  /// For a table whose game is played elsewhere: nothing is dealt here.
  BlotTable.base({required this.players}) : _random = Random();

  final Random _random;

  final Map<Seat, BlotPlayer> players;

  /// Made-up players, named in the app's language (Armenian or Russian).
  static Map<Seat, BlotPlayer> get botPlayers =>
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

  /// The avatar colours of the four places, for players without a photo.
  static const placeColors = [
    (_meBg, _meInk),
    (_gBg, _gInk),
    (_aBg, _aInk),
    (_lBg, _lInk),
  ];

  static const _meBg = Color(0xFFCDEDEB), _meInk = Color(0xFF0B4F4C);
  static const _aBg = Color(0xFFF3D9C4), _aInk = Color(0xFF6A3A1A);
  static const _gBg = Color(0xFFD6E4F5), _gInk = Color(0xFF1B3A66);
  static const _lBg = Color(0xFFE6DAF2), _lInk = Color(0xFF4A2A6A);

  static const goal = 301;

  /// How long the taken cards take to reach the winner.
  static const sweepMs = 560;
  int scoreUs = 0;
  int scoreThem = 0;

  /// The deal's number as shown: a deal everyone passed is dealt again
  /// under the same number.
  int dealNumber = 0;

  /// Deals dealt so far, passed ones too: picks the cards and the dealer.
  int _dealIndex = 0;

  /// The team that reached [goal]; the game is over.
  Team? gameWinner;

  BlotPhase phase = BlotPhase.bidding;
  Seat turn = Seat.me;

  /// Deals, and speaks last in the bazar; moves round every deal.
  Seat dealer = Seat.right;

  /// The bazar so far, by seat.
  final words = <Seat, BlotWord>{};
  Bid? topBid;
  Seat? topBidBy;
  Contract? contract;

  /// The opponent who said Քուանշ to the top bid.
  Seat? contraBy;

  /// The bazar waits for the player's word.
  bool myWordDue = false;

  /// Everyone passed: no play, deal again.
  bool allPassed = false;

  final hands = <Seat, List<BlotCard>>{};
  Seat leader = Seat.right;

  /// The cards on the table in the trick being played.
  final trick = <Seat, BlotCard>{};
  Map<Seat, BlotCard> lastTrick = {};
  Seat? lastTrickWinner;
  int tricksUs = 0;
  int tricksThem = 0;

  /// Card points in the tricks each team has taken so far (with 10 for
  /// the last one): how far from the bid.
  int pointsUs = 0;
  int pointsThem = 0;

  /// After a deal the next one starts by itself in this long.
  static const nextDealMs = 5000;

  /// The trick is full and about to be taken by this seat.
  Seat? taking;

  /// The taken trick's cards are on their way to [taking].
  bool sweeping = false;

  /// Phrases said at the table, shown for a moment by the seat.
  final phrases = <Seat, String>{};

  /// The quick phrases, by the key the server knows them by.
  static const phraseKeys = ['nice', 'go', 'oops', 'think'];

  static String phraseText(String key) => switch (key) {
        'nice' => blotL10n.blotPhraseNice,
        'go' => blotL10n.blotPhraseGo,
        'oops' => blotL10n.blotPhraseOops,
        _ => blotL10n.blotPhraseThink,
      };

  /// When the turn's time runs out on this phone's clock; null: no shared
  /// clock (the bots' table).
  DateTime? turnEndsAt;

  /// The time for one turn when [turnEndsAt] is set.
  static const turnMs = 15000;

  /// This turn's own time (ms): [turnMs], or 5 s for a player who let
  /// their time run out before (the server's `turnMs`).
  int turnLengthMs = turnMs;

  /// After a won game, how many of the four said Ready for the next;
  /// null: the new game starts at once (the bots' table).
  int? readyCount;

  /// The user said Ready for the next game.
  bool meReady = false;

  /// What each player announced with the first card.
  final announced = <Seat, List<Combo>>{};

  /// The player's combinations, offered with the first card.
  List<Combo> myCombos = const [];

  /// Those of [myCombos] the player will announce (all at first).
  final announceChosen = <Combo>{};

  /// The player answered Announce or Don't announce for [myCombos]; no
  /// card is played before that.
  bool announceDecided = false;

  /// Cards of the player's combinations, marked in the hand from the deal
  /// until the first card, so they aren't missed. Empty after.
  Set<BlotCard> get heldComboCards {
    final hand = hands[Seat.me] ?? const <BlotCard>[];
    if (hand.length != 8 || phase == BlotPhase.dealOver) return const {};
    return {
      for (final c in findCombos(hand)) ...c.cards,
    };
  }

  /// The player's combinations before the first card, named for the hint.
  List<Combo> get heldCombos {
    final hand = hands[Seat.me] ?? const <BlotCard>[];
    if (hand.length != 8 || phase == BlotPhase.dealOver) return const [];
    return findCombos(hand);
  }

  /// Announce: all of [myCombos], or none.
  void decideAnnounce(bool announce) {
    announceChosen
      ..clear()
      ..addAll(announce ? myCombos : const <Combo>[]);
    announceDecided = true;
    _notify();
  }

  /// The score of the deal just played.
  DealScore? lastScore;

  Bazar? _bazar;
  BlotDeal? _deal;

  final _timers = <Timer>[];
  bool _disposed = false;

  /// A pause between moves is running (the bazar's end, a trick being
  /// taken, the next deal): the next move waits for it.
  bool _busy = false;

  bool get canContra => _bazar?.canContra(Seat.me) ?? false;

  /// On the second trick the announced combinations are shown.
  bool get showingCombos => _deal?.showingCombos ?? false;

  /// The first trick: combinations are announced (named, not shown).
  bool get announcing =>
      phase == BlotPhase.playing && (_deal?.tricks.isEmpty ?? false);

  /// The user says quick phrase [key] at the table.
  void sayPhrase(String key) => say(Seat.me, phraseText(key));

  /// A new game against the bots.
  void newGame() {
    _reset();
    newDeal();
  }

  void _reset() {
    _cancelTimers();
    _busy = false;
    scoreUs = 0;
    scoreThem = 0;
    dealNumber = 0;
    _dealIndex = 0;
    gameWinner = null;
    phrases.clear();
  }

  void newDeal() {
    if (gameWinner != null) return;
    _cancelTimers();
    _busy = false;
    if (!allPassed) dealNumber++;
    // The first deal is dealt by the place left of the bottom seat's
    // right hand, so the bottom seat speaks first; then it moves round.
    dealer = Seat.values[(_dealIndex + 3) % 4];
    _dealIndex++;
    phase = BlotPhase.bidding;
    words.clear();
    topBid = null;
    topBidBy = null;
    contract = null;
    contraBy = null;
    myWordDue = false;
    allPassed = false;
    trick.clear();
    lastTrick = {};
    lastTrickWinner = null;
    taking = null;
    sweeping = false;
    tricksUs = 0;
    tricksThem = 0;
    pointsUs = 0;
    pointsThem = 0;
    announced.clear();
    myCombos = const [];
    announceChosen.clear();
    lastScore = null;
    _deal = null;
    hands
      ..clear()
      ..addAll(dealHands(_random));
    hands[Seat.me]!.sort(_byHand);
    _bazar = Bazar(first: dealer.next);
    _bazarStep();
  }

  /// The hand by suit (colours alternating), low to high.
  static int _byHand(BlotCard a, BlotCard b) {
    const order = [Suit.spades, Suit.hearts, Suit.clubs, Suit.diamonds];
    final s = order.indexOf(a.suit) - order.indexOf(b.suit);
    return s != 0 ? s : a.rank.index - b.rank.index;
  }

  void _bazarStep() {
    final b = _bazar!;
    if (b.over) return _endBazar();
    turn = b.turn!;
    myWordDue = turn == Seat.me;
    _notify();
    if (!myWordDue) {
      _later(1000, () => _call(turn, _botCall(turn)));
    }
  }

  bool _call(Seat seat, BazarCall call) {
    final b = _bazar!;
    if (!b.say(seat, call)) return false;
    words[seat] = switch (call) {
      CallBid(:final bid) => BlotWord.bid(bid),
      CallPass() => const BlotWord.pass(),
      CallContra() => const BlotWord.contra(),
      CallRecontra() => const BlotWord.recontra(),
    };
    topBid = b.top;
    topBidBy = b.topBy;
    contraBy = b.contraBy;
    _bazarStep();
    return true;
  }

  /// Քուանշ out of turn: the opponents' bid can be doubled at any
  /// moment of the bazar, from the button in the middle of the table.
  void contra() {
    if (!canContra || _busy) return;
    myWordDue = false;
    _call(Seat.me, const CallContra());
  }

  /// The player's word in the bazar.
  void answer(BidAnswer answer) {
    if (!myWordDue || _busy) return;
    final call = switch (answer) {
      BidMade(:final bid) => CallBid(bid),
      BidPass() => const CallPass(),
      BidContra() => const CallContra(),
      BidRecontra() => const CallRecontra(),
    };
    if (!_bazar!.canCall(Seat.me, call)) return;
    myWordDue = false;
    _call(Seat.me, call);
  }

  /// A bot's word: bids its best suit when it holds the jack or nine
  /// and three trumps, says Քուանշ with both jack and nine of the
  /// opponents' trump, Սուր when its bid looks safe.
  BazarCall _botCall(Seat seat) {
    final b = _bazar!;
    final hand = hands[seat]!;
    int estimate(Suit? trump) =>
        hand.fold<int>(0, (s, c) => s + cardPoints(c, trump)) +
        hand.where((c) => c.suit == trump).length * 6 +
        30; // what the partner probably brings
    if (b.canRecontra(seat)) {
      return estimate(b.top!.trump) >= b.top!.value * 10 + 20
          ? const CallRecontra()
          : const CallPass();
    }
    if (b.contraBy != null) return const CallPass();
    // Its own bid came back round: it stands.
    if (b.topBy == seat) return const CallPass();
    Suit? best;
    var bestValue = 0;
    for (final suit in Suit.values) {
      final trumps = hand.where((c) => c.suit == suit).toList();
      final strong =
          trumps.any((c) => c.rank == Rank.jack || c.rank == Rank.nine);
      if (trumps.length < 3 || !strong) continue;
      final value = estimate(suit) ~/ 10;
      if (value > bestValue) {
        best = suit;
        bestValue = value;
      }
    }
    final min = b.minBid(seat);
    if (best != null && min != null && bestValue >= min) {
      return CallBid(Bid(min, best));
    }
    final top = b.top;
    if (b.canContra(seat) &&
        top!.trump != null &&
        hand.contains(BlotCard(Rank.jack, top.trump!)) &&
        hand.contains(BlotCard(Rank.nine, top.trump!))) {
      return const CallContra();
    }
    return const CallPass();
  }

  void _endBazar() {
    myWordDue = false;
    contract = _bazar!.contract;
    if (contract == null) {
      allPassed = true;
      phase = BlotPhase.dealOver;
      _notify();
      _step(nextDealMs, newDeal);
      return;
    }
    _notify();
    _step(1100, _startPlay);
  }

  void _startPlay() {
    phase = BlotPhase.playing;
    words.clear();
    final deal = BlotDeal(
      hands: hands,
      contract: contract!,
      leader: dealer.next,
    );
    _deal = deal;
    // The table shows the deal's own hands, which the deal plays from.
    hands
      ..clear()
      ..addAll(deal.hands);
    leader = deal.leader;
    _nextTurn();
  }

  void _nextTurn() {
    final deal = _deal!;
    turn = deal.turn!;
    if (turn == Seat.me) {
      myCombos = deal.combosToAnnounce(Seat.me);
      announceChosen
        ..clear()
        ..addAll(myCombos);
      announceDecided = false;
    } else {
      myCombos = const [];
    }
    _notify();
    if (turn != Seat.me) _later(800, _botPlays);
  }

  Suit? get trump => contract?.bid.trump;

  /// The suit to follow in the current trick.
  Suit? get ledSuit => trick[leader]?.suit;

  bool canPlay(BlotCard card) =>
      phase == BlotPhase.playing &&
      turn == Seat.me &&
      (myCombos.isEmpty || announceDecided) &&
      taking == null &&
      !_busy &&
      (_deal?.legal(Seat.me).contains(card) ?? false);

  void toggleAnnounce(Combo combo) {
    if (!announceChosen.remove(combo)) announceChosen.add(combo);
    _notify();
  }

  void play(BlotCard card) {
    if (!canPlay(card)) return;
    _put(
      Seat.me,
      card,
      [
        for (final c in myCombos)
          if (announceChosen.contains(c)) c
      ],
    );
  }

  bool _put(Seat seat, BlotCard card, List<Combo> announce) {
    final deal = _deal!;
    final blotBefore = deal.blotBy;
    final wasEmpty = trick.isEmpty;
    if (!deal.play(seat, card, announce: announce)) return false;
    if (wasEmpty) leader = seat;
    myCombos = const [];
    // Only the team with the strongest combination shows (and scores)
    // what it announced; a weaker one is not shown (Daniel, 2026-12-04).
    if (announce.isNotEmpty) {
      final best = deal.comboTeam;
      announced
        ..clear()
        ..addAll({
          for (final e in deal.declared.entries)
            if (e.value.isNotEmpty && e.key.team == best) e.key: e.value,
        });
    }
    if (deal.blotBy != blotBefore) {
      reveal(seat, blotL10n.blotBlot, [blotCards()]);
    }
    trick[seat] = card;
    if (trick.length == 4) {
      taking = deal.tricks.last.winner;
      _notify();
      // A moment to see who takes it, then the cards go to them.
      _later(900, () {
        sweeping = true;
        _notify();
      });
      _step(900 + sweepMs, _collect);
    } else {
      _nextTurn();
    }
    return true;
  }

  void _botPlays() {
    final deal = _deal!;
    final legal = deal.legal(turn);
    _put(turn, legal[_random.nextInt(legal.length)],
        deal.combosToAnnounce(turn));
  }

  void _collect() {
    final deal = _deal!;
    final winner = taking!;
    final points =
        trick.values.fold<int>(0, (s, c) => s + cardPoints(c, trump)) +
            (deal.over ? lastTrickPoints : 0);
    if (winner.isUs) {
      tricksUs++;
      pointsUs += points;
    } else {
      tricksThem++;
      pointsThem += points;
    }
    lastTrick = Map.of(trick);
    lastTrickWinner = winner;
    trick.clear();
    taking = null;
    sweeping = false;
    leader = winner;
    // Shown through the second trick, then put away; on its start the
    // cards themselves come up for a moment.
    if (deal.tricks.length == 1) {
      for (final e in announced.entries) {
        reveal(e.key, e.value.map(comboName).join(' · '),
            [for (final c in e.value) c.cards]);
      }
    }
    if (deal.tricks.length >= 2) announced.clear();
    if (deal.over) return _finishDeal();
    _nextTurn();
  }

  void _finishDeal() {
    final score = _deal!.score();
    lastScore = score;
    scoreUs += score.points[Team.us]!;
    scoreThem += score.points[Team.them]!;
    phase = BlotPhase.dealOver;
    if (scoreUs >= goal || scoreThem >= goal) {
      gameWinner = scoreUs >= scoreThem ? Team.us : Team.them;
    } else {
      _step(nextDealMs, newDeal);
    }
    _notify();
  }

  static String suitCode(Suit? s) => s == null ? 'n' : s.name[0];

  static Suit? decodeSuit(String c) =>
      Suit.values.where((s) => s.name[0] == c).firstOrNull;

  /// p pass, c Քուանշ, r Սուր, b + number + suit (n: no trumps) + k for
  /// capot: b9h, b26sk, b8n.
  static String encodeCall(BazarCall call) => switch (call) {
        CallPass() => 'p',
        CallContra() => 'c',
        CallRecontra() => 'r',
        CallBid(:final bid) =>
          'b${bid.value}${suitCode(bid.trump)}${bid.capot ? 'k' : ''}',
      };

  static BazarCall? decodeCall(String s) {
    switch (s) {
      case 'p':
        return const CallPass();
      case 'c':
        return const CallContra();
      case 'r':
        return const CallRecontra();
    }
    final m = RegExp(r'^b(\d+)([shdcn])(k?)$').firstMatch(s);
    if (m == null) return null;
    final suit = m[2] == 'n' ? null : decodeSuit(m[2]!);
    return CallBid(Bid(int.parse(m[1]!), suit, capot: m[3] == 'k'));
  }

  /// The rank and suit: 10h, Js.
  static String encodeCard(BlotCard card) =>
      '${card.rank.label}${card.suit.name[0]}';

  static BlotCard? decodeCard(String s) {
    if (s.length < 2) return null;
    final rank = Rank.values
        .where((r) => r.label == s.substring(0, s.length - 1))
        .firstOrNull;
    final suit = decodeSuit(s[s.length - 1]);
    return rank == null || suit == null ? null : BlotCard(rank, suit);
  }

  /// How long [reveal] shows its cards, coming and going included.
  static const revealMs = 2000;

  /// Cards shown for a moment by a seat, small, with a name: the
  /// announced combinations on the second trick, the king and queen of
  /// trumps on the blot (Daniel, 2026-12-05).
  final reveals = <Seat, BlotReveal>{};
  int _revealCount = 0;

  void reveal(Seat seat, String label, List<List<BlotCard>> groups) {
    if (groups.every((g) => g.isEmpty)) return;
    final shown = BlotReveal(++_revealCount, label, groups);
    reveals[seat] = shown;
    _notify();
    _later(revealMs, () {
      if (reveals[seat] == shown) reveals.remove(seat);
      _notify();
    });
  }

  /// The king and queen of trumps, shown when the blot is said.
  List<BlotCard> blotCards() {
    final t = trump;
    return t == null
        ? const []
        : [BlotCard(Rank.king, t), BlotCard(Rank.queen, t)];
  }

  void say(Seat seat, String text) {
    phrases[seat] = text;
    _notify();
    _later(2500, () {
      if (phrases[seat] == text) phrases.remove(seat);
      _notify();
    });
  }

  /// A pause the next move waits for.
  void _step(int ms, VoidCallback f) {
    _busy = true;
    void run() {
      _busy = false;
      f();
    }

    _later(ms, run);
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
