import 'package:flutter/material.dart';
import 'package:sinai/l10n/l10n.dart';

/// A card suit. Drawn with [SuitIcon], never as a text glyph: fonts draw
/// ♥ and ♦ as emoji on some phones.
enum Suit {
  spades,
  hearts,
  diamonds,
  clubs;

  /// The suit's ink. With [fourColor] diamonds are blue and clubs green,
  /// so the four suits differ at a glance (and in lightness, not hue
  /// alone).
  Color color({bool fourColor = true}) => switch (this) {
        spades => const Color(0xFF1A1A1A),
        hearts => const Color(0xFFC62828),
        diamonds =>
          fourColor ? const Color(0xFF1565C0) : const Color(0xFFC62828),
        clubs => fourColor ? const Color(0xFF2E7D32) : const Color(0xFF1A1A1A),
      };

  String get title => switch (this) {
        spades => l10n.blotSpades,
        hearts => l10n.blotHearts,
        diamonds => l10n.blotDiamonds,
        clubs => l10n.blotClubs,
      };
}

/// Card ranks of the 32-card deck, low to high in a plain suit's order of
/// dealing (not of strength: see [plainStrength], [trumpStrength]).
enum Rank {
  seven('7'),
  eight('8'),
  nine('9'),
  ten('10'),
  jack('J'),
  queen('Q'),
  king('K'),
  ace('A');

  const Rank(this.label);

  final String label;

  /// Strength in a plain suit: A 10 K Q J 9 8 7.
  int get plainStrength => const {
        ace: 8,
        ten: 7,
        king: 6,
        queen: 5,
        jack: 4,
        nine: 3,
        eight: 2,
        seven: 1,
      }[this]!;

  /// Strength in trumps: J 9 A 10 K Q 8 7.
  int get trumpStrength => const {
        jack: 8,
        nine: 7,
        ace: 6,
        ten: 5,
        king: 4,
        queen: 3,
        eight: 2,
        seven: 1,
      }[this]!;
}

@immutable
class BlotCard {
  const BlotCard(this.rank, this.suit);

  final Rank rank;
  final Suit suit;

  String get label => '${rank.label} ${suit.title}';

  @override
  bool operator ==(Object other) =>
      other is BlotCard && other.rank == rank && other.suit == suit;

  @override
  int get hashCode => Object.hash(rank, suit);
}

/// The four places at the table, going round counterclockwise from the
/// player holding the phone: me → right → partner → left.
enum Seat {
  me,
  right,
  partner,
  left;

  Seat get next => Seat.values[(index + 1) % 4];

  bool get isUs => this == me || this == partner;
}

/// A bid in the bazar: [value] 8–16, or [capot] for all the tricks;
/// [trump] null is no trumps.
@immutable
class Bid {
  const Bid(this.value, this.trump);

  static const capot = 25;

  /// The values a bid can take, in order.
  static const values = [8, 9, 10, 11, 12, 13, 14, 15, 16, capot];

  final int value;
  final Suit? trump;

  String get valueLabel => value == capot ? l10n.blotCapot : '$value';
}

/// The contract the deal is played in.
@immutable
class Contract {
  const Contract({required this.bid, required this.by, this.multiplier = 1});

  final Bid bid;
  final Seat by;

  /// 1, contra 2, recontra 4.
  final int multiplier;
}

@immutable
class BlotPlayer {
  const BlotPlayer({
    required this.name,
    required this.background,
    required this.ink,
  });

  final String name;
  final Color background;
  final Color ink;

  String get initial => name.isEmpty ? '?' : name.characters.first;
}
