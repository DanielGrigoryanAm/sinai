import 'dart:math' as math;

import 'package:sinai/features/blot/blot_models.dart';

/// The rules of play of Bazar Blot: card points, who takes a trick and
/// which cards may be played. No state here: [BlotDeal] keeps the deal.

/// The two teams: [us] sit at [Seat.me] and [Seat.partner].
enum Team {
  us,
  them;

  Team get other => this == us ? them : us;
}

extension SeatTeam on Seat {
  Team get team => isUs ? Team.us : Team.them;
  Seat get partner => Seat.values[(index + 2) % 4];
}

/// The 32 cards, 7 to ace of each suit.
List<BlotCard> fullDeck() => [
      for (final suit in Suit.values)
        for (final rank in Rank.values) BlotCard(rank, suit),
    ];

/// Points of [card] when [trump] is the trump suit (null: no trumps,
/// Бой). Trumps: J 20, 9 14, A 11, 10 10, K 4, Q 3; other suits: A 11
/// (19 in Бой), 10 10, K 4, Q 3, J 2. Either way a deal has 152 in the
/// cards and 10 for the last trick: 162.
int cardPoints(BlotCard card, Suit? trump) {
  if (card.suit == trump) {
    return const {
          Rank.jack: 20,
          Rank.nine: 14,
          Rank.ace: 11,
          Rank.ten: 10,
          Rank.king: 4,
          Rank.queen: 3,
        }[card.rank] ??
        0;
  }
  return switch (card.rank) {
    Rank.ace => trump == null ? 19 : 11,
    Rank.ten => 10,
    Rank.king => 4,
    Rank.queen => 3,
    Rank.jack => 2,
    _ => 0,
  };
}

/// Points for the last trick.
const lastTrickPoints = 10;

/// All the points of a deal: the cards and the last trick.
int dealPoints(Suit? trump) =>
    fullDeck().fold<int>(0, (sum, c) => sum + cardPoints(c, trump)) +
    lastTrickPoints;

/// One card put on the table.
typedef Played = ({Seat seat, BlotCard card});

/// How strong [card] is in a trick led with [led]: any trump beats any
/// other card, a card of another suit never takes.
int _power(BlotCard card, Suit led, Suit? trump) {
  if (card.suit == trump) return 100 + card.rank.trumpStrength;
  if (card.suit == led) return card.rank.plainStrength;
  return 0;
}

/// Who takes [trick] as it lies (first card first); null when empty.
Seat? trickWinner(List<Played> trick, Suit? trump) {
  if (trick.isEmpty) return null;
  final led = trick.first.card.suit;
  var best = trick.first;
  for (final p in trick.skip(1)) {
    if (_power(p.card, led, trump) > _power(best.card, led, trump)) best = p;
  }
  return best.seat;
}

/// The cards of [hand] that [seat] may put on [trick]:
/// - follow the suit led; when trumps are led, beat the highest trump on
///   the table if you can;
/// - without the suit, trump, unless the partner takes the trick now;
///   a trump already on the table must be beaten if you can, and when
///   you cannot, any card will do;
/// - without either, any card.
List<BlotCard> legalCards({
  required Seat seat,
  required List<BlotCard> hand,
  required List<Played> trick,
  required Suit? trump,
}) {
  if (trick.isEmpty) return List.of(hand);
  final led = trick.first.card.suit;
  final ofLed = hand.where((c) => c.suit == led).toList();
  final topTrump = trick
      .where((p) => p.card.suit == trump)
      .map((p) => p.card.rank.trumpStrength)
      .fold<int?>(null, (a, b) => a == null || b > a ? b : a);

  List<BlotCard> overTrump(List<BlotCard> trumps) {
    if (topTrump == null) return trumps;
    final higher =
        trumps.where((c) => c.rank.trumpStrength > topTrump).toList();
    return higher.isEmpty ? trumps : higher;
  }

  if (ofLed.isNotEmpty) {
    return led == trump ? overTrump(ofLed) : ofLed;
  }
  if (trump == null || trickWinner(trick, trump) == seat.partner) {
    return List.of(hand);
  }
  final trumps = hand.where((c) => c.suit == trump).toList();
  if (trumps.isEmpty) return List.of(hand);
  if (topTrump != null && !trumps.any((c) => c.rank.trumpStrength > topTrump)) {
    // Only lower trumps than the one on the table: any card.
    return List.of(hand);
  }
  return overTrump(trumps);
}

/// Shuffles the deck with [random] and gives each seat 8 cards.
Map<Seat, List<BlotCard>> dealHands(math.Random random) {
  final deck = fullDeck()..shuffle(random);
  return {
    for (final (i, seat) in Seat.values.indexed)
      seat: deck.sublist(i * 8, i * 8 + 8),
  };
}
