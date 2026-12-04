import 'package:sinai/features/blot/blot_models.dart';

/// Combinations held in the hand at the start of play, announced with the
/// first card and shown on the second (Թերզ, 50, 100, 4 թուղթ), and the
/// blot: king and queen of trumps.

enum ComboKind {
  /// Three cards in a row of one suit (7 8 9 10 J Q K A).
  terz,

  /// Four in a row.
  fifty,

  /// Five or more in a row.
  hundred,

  /// Four cards of one rank (not 7 or 8).
  four,
}

class Combo {
  const Combo(this.kind, this.cards);

  final ComboKind kind;

  /// The cards that make it, low to high for a run.
  final List<BlotCard> cards;

  /// The highest card of a run, the rank of a four.
  Rank get top => cards.last.rank;

  /// Worth in game points (tens of card points): Թերզ 2, 50 5, 100 10;
  /// four jacks 20, four nines 15, four aces, tens, kings or queens 10.
  int get value => switch (kind) {
        ComboKind.terz => 2,
        ComboKind.fifty => 5,
        ComboKind.hundred => 10,
        ComboKind.four => switch (top) {
            Rank.jack => 20,
            Rank.nine => 15,
            _ => 10,
          },
      };

  /// Compares two combinations: the worth, then a four before a run, then
  /// the longer run, then the higher top card, then a run in trumps.
  /// 0 means equal.
  int compareTo(Combo other, Suit? trump) {
    int key(Combo c, int i) => switch (i) {
          0 => c.value,
          1 => c.kind == ComboKind.four ? 1 : 0,
          2 => c.cards.length,
          3 => c.kind == ComboKind.four ? c.top.trumpStrength : c.top.index,
          _ => c.kind != ComboKind.four && c.cards.first.suit == trump ? 1 : 0,
        };
    for (var i = 0; i < 5; i++) {
      final d = key(this, i) - key(other, i);
      if (d != 0) return d;
    }
    return 0;
  }

  @override
  String toString() =>
      '${kind.name}(${cards.map((c) => '${c.rank.label}${c.suit.name[0]}').join(' ')})';
}

/// The combinations in [hand]. A card may be in a four and in a run at
/// once, never in two runs.
List<Combo> findCombos(List<BlotCard> hand) {
  final found = <Combo>[];
  for (final suit in Suit.values) {
    final sorted = [
      for (final c in hand)
        if (c.suit == suit) c.rank.index,
    ]..sort();
    var run = <int>[];
    void close() {
      if (run.length >= 3) {
        final kind = switch (run.length) {
          3 => ComboKind.terz,
          4 => ComboKind.fifty,
          _ => ComboKind.hundred,
        };
        found.add(Combo(
          kind,
          [for (final r in run) BlotCard(Rank.values[r], suit)],
        ));
      }
      run = [];
    }

    for (final r in sorted) {
      if (run.isNotEmpty && r != run.last + 1) close();
      run.add(r);
    }
    close();
  }
  for (final rank in Rank.values) {
    if (rank == Rank.seven || rank == Rank.eight) continue;
    final same = hand.where((c) => c.rank == rank).toList();
    if (same.length == 4) found.add(Combo(ComboKind.four, same));
  }
  return found;
}

/// Worth of the blot (king and queen of trumps) in game points.
const blotValue = 2;

/// Whether [hand] holds the blot.
bool hasBlot(List<BlotCard> hand, Suit? trump) =>
    trump != null &&
    hand.contains(BlotCard(Rank.king, trump)) &&
    hand.contains(BlotCard(Rank.queen, trump));
