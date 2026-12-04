import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/engine/blot_combos.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';

/// One deal from the first card to the score, after the bazar.
///
/// Combinations are announced with one's first card (any of those found
/// in the hand, or none) and shown on the second trick; the team with the
/// strongest one scores all it announced. The blot is counted by itself
/// when its second card is played.
class BlotDeal {
  BlotDeal({
    required Map<Seat, List<BlotCard>> hands,
    required this.contract,
    required Seat leader,
  })  : hands = {for (final e in hands.entries) e.key: List.of(e.value)},
        leader = leader,
        turn = leader {
    for (final seat in Seat.values) {
      _held[seat] = findCombos(this.hands[seat]!);
      if (hasBlot(this.hands[seat]!, trump)) _blotHolder = seat;
    }
  }

  final Map<Seat, List<BlotCard>> hands;
  final Contract contract;

  Suit? get trump => contract.bid.trump;

  /// Who led the trick on the table.
  Seat leader;

  /// Who plays now; null once the deal is over.
  Seat? turn;

  /// The trick on the table, first card first.
  final List<Played> trick = [];

  /// The tricks taken so far.
  final List<({Seat winner, List<Played> cards})> tricks = [];

  final Map<Seat, List<Combo>> _held = {};

  /// What each player announced with the first card.
  final Map<Seat, List<Combo>> declared = {};

  Seat? _blotHolder;

  /// Who said Բլոտ: played the second of king and queen of trumps.
  Seat? blotBy;

  bool get over => tricks.length == 8;

  /// The combinations [seat] may still announce: only with its first card.
  List<Combo> combosToAnnounce(Seat seat) =>
      tricks.isEmpty && !trick.any((p) => p.seat == seat)
          ? List.unmodifiable(_held[seat]!)
          : const [];

  /// On the second trick everyone sees the announced combinations.
  bool get showingCombos => tricks.length == 1;

  List<BlotCard> legal(Seat seat) => turn != seat
      ? const []
      : legalCards(
          seat: seat,
          hand: hands[seat]!,
          trick: trick,
          trump: trump,
        );

  /// Plays [card] for [seat], announcing [announce] (a part of
  /// [combosToAnnounce]). Returns false (and nothing changes) when the
  /// card or the announcement is not allowed.
  bool play(Seat seat, BlotCard card, {List<Combo> announce = const []}) {
    if (!legal(seat).contains(card)) return false;
    final allowed = combosToAnnounce(seat);
    if (announce.any((c) => !allowed.contains(c))) return false;
    if (allowed.isNotEmpty || announce.isNotEmpty) {
      declared[seat] = List.unmodifiable(announce);
    }
    hands[seat]!.remove(card);
    trick.add((seat: seat, card: card));
    if (seat == _blotHolder &&
        card.suit == trump &&
        (card.rank == Rank.king || card.rank == Rank.queen) &&
        !hands[seat]!.any((c) =>
            c.suit == trump && (c.rank == Rank.king || c.rank == Rank.queen))) {
      blotBy = seat;
    }
    if (trick.length < 4) {
      turn = seat.next;
      return true;
    }
    final winner = trickWinner(trick, trump)!;
    tricks.add((winner: winner, cards: List.unmodifiable(trick)));
    trick.clear();
    leader = winner;
    turn = over ? null : winner;
    return true;
  }

  /// The team whose announced combinations count: the one with the
  /// strongest; between equal ones, the one announced first (in the order
  /// of the first trick). Null when none were announced.
  Team? get comboTeam {
    Combo? best;
    Team? team;
    // [declared] keeps the order the players announced in.
    for (final e in declared.entries) {
      for (final c in e.value) {
        if (best == null || c.compareTo(best, trump) > 0) {
          best = c;
          team = e.key.team;
        }
      }
    }
    return team;
  }

  /// The score of the deal once [over].
  DealScore score() {
    assert(over);
    final raw = {Team.us: 0, Team.them: 0};
    final taken = {Team.us: 0, Team.them: 0};
    for (final (i, t) in tricks.indexed) {
      final team = t.winner.team;
      taken[team] = taken[team]! + 1;
      raw[team] = raw[team]! +
          t.cards.fold<int>(0, (s, p) => s + cardPoints(p.card, trump)) +
          (i == 7 ? lastTrickPoints : 0);
    }
    final comboWinner = comboTeam;
    final combos = {Team.us: 0, Team.them: 0};
    if (comboWinner != null) {
      for (final e in declared.entries) {
        if (e.key.team != comboWinner) continue;
        combos[comboWinner] =
            combos[comboWinner]! + e.value.fold<int>(0, (s, c) => s + c.value);
      }
    }
    final blot = {Team.us: 0, Team.them: 0};
    if (blotBy != null) blot[blotBy!.team] = blotValue;
    return scoreDeal(
      contract: contract,
      cardPoints: raw,
      tricks: taken,
      combos: combos,
      blot: blot,
    );
  }
}

/// Card points (in tens) of a team that took every trick.
const capotCards = 25;

/// Card points of a whole deal in tens: 162 → 16.
const dealCards = 16;

/// Raw points in tens, a half up: 84 → 8, 85 → 9.
int tens(int points) => (points + 5) ~/ 10;

/// The score of a deal, by Daniel's rules (2026-12-04):
/// - The bidders made it when their card points plus their combinations
///   and blot (×10) reach the bid ×10, without rounding: a bid of 9 with
///   89 is lost. A capot bid also needs every trick.
/// - Made, no contra: the bidders write the bid plus their own points
///   (8 bid, 11 collected → 19), the defenders their own points.
/// - Made under Քուանշ / Սուր: the bidders write the bid ×2 / ×4 plus 16,
///   the defenders nothing.
/// - Lost: the bidders nothing, the defenders the bid (×2 / ×4 under
///   Քուանշ / Սուր) plus 16.
/// - Without trumps (Бой, shown as A) the bid counts ×2, under Քուանշ ×3,
///   under Սուր ×5.
/// - Points in tens are rounded a half up: 44 → 4, 45 → 5.
/// - Combinations and the blot count toward the bid and are part of the
///   own points; when one side takes all (a contra or a lost bid) it
///   takes the combinations and blot of both sides too.
/// - Every trick (capot) is 25 instead of 16: a capot bid of 25 made is
///   25 + 25 + combinations, a bid of 8 with every trick 8 + 25 +
///   combinations.
DealScore scoreDeal({
  required Contract contract,
  required Map<Team, int> cardPoints,
  required Map<Team, int> tricks,
  required Map<Team, int> combos,
  required Map<Team, int> blot,
}) {
  final bidders = contract.by.team;
  final defenders = bidders.other;
  final capotTeam = tricks[Team.us] == 8
      ? Team.us
      : tricks[Team.them] == 8
          ? Team.them
          : null;
  final cards = {
    for (final t in Team.values)
      t: capotTeam == null
          ? tens(cardPoints[t]!)
          : t == capotTeam
              ? capotCards
              : 0,
  };
  final allCards = capotTeam == null ? dealCards : capotCards;

  final bid = contract.bid;
  final reached = cardPoints[bidders]! +
      (combos[bidders]! + blot[bidders]!) * 10 +
      (capotTeam == bidders ? (capotCards - dealCards) * 10 : 0);
  final made =
      reached >= bid.value * 10 && (!bid.capot || capotTeam == bidders);

  final m = contract.multiplier;
  final factor = bid.trump != null
      ? m
      : switch (m) {
          1 => 2,
          2 => 3,
          _ => 5,
        };
  int own(Team t) => cards[t]! + combos[t]! + blot[t]!;
  final allCombos = combos[Team.us]! + combos[Team.them]!;

  // What each team writes for the bid and for the cards, combinations
  // and blot.
  final forBid = {Team.us: 0, Team.them: 0};
  final forPlay = {Team.us: 0, Team.them: 0};
  if (made && m == 1) {
    forBid[bidders] = bid.value * factor;
    forPlay[bidders] = own(bidders);
    forPlay[defenders] = own(defenders);
  } else {
    final winner = made ? bidders : defenders;
    forBid[winner] = bid.value * factor;
    forPlay[winner] = allCards + allCombos + blot[Team.us]! + blot[Team.them]!;
  }
  final points = {for (final t in Team.values) t: forBid[t]! + forPlay[t]!};

  return DealScore(
    cardPoints: cardPoints,
    tricks: tricks,
    cards: cards,
    combos: combos,
    blot: blot,
    made: made,
    capot: capotTeam,
    forBid: forBid,
    forPlay: forPlay,
    points: points,
  );
}

/// What a deal gave each team. [points] is what goes to the game score;
/// the rest explains it.
class DealScore {
  const DealScore({
    required this.cardPoints,
    required this.tricks,
    required this.cards,
    required this.combos,
    required this.blot,
    required this.made,
    required this.capot,
    required this.forBid,
    required this.forPlay,
    required this.points,
  });

  /// Raw card points (162 in every deal).
  final Map<Team, int> cardPoints;
  final Map<Team, int> tricks;

  /// Card points in tens, a half up.
  final Map<Team, int> cards;
  final Map<Team, int> combos;
  final Map<Team, int> blot;

  /// The bidders reached their bid.
  final bool made;

  /// The team that took every trick.
  final Team? capot;

  /// The part of [points] for the bid (the bid, doubled and so on).
  final Map<Team, int> forBid;

  /// The part of [points] for the cards, combinations and blot.
  final Map<Team, int> forPlay;

  final Map<Team, int> points;
}
