import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// A card suit. Drawn with [SuitIcon], never as a text glyph: fonts draw
/// ♥ and ♦ as emoji on some phones.
enum Suit {
  spades,
  hearts,
  diamonds,
  clubs;

  /// The suit's ink: hearts and diamonds red, spades and clubs black.
  Color color() => switch (this) {
        hearts || diamonds => const Color(0xFFC62828),
        spades || clubs => const Color(0xFF1A1A1A),
      };

  String get title => switch (this) {
        spades => blotL10n.blotSpades,
        hearts => blotL10n.blotHearts,
        diamonds => blotL10n.blotDiamonds,
        clubs => blotL10n.blotClubs,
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

/// The four places at the table in the order of play, clockwise from the
/// player holding the phone: me → left → partner → right.
enum Seat {
  me,
  left,
  partner,
  right;

  Seat get next => Seat.values[(index + 1) % 4];

  bool get isUs => this == me || this == partner;
}

/// A bid in the bazar: [value] from [min] to [max] and a [trump] (null is
/// no trumps). With [capot] the bidders also promise every trick: capot
/// alone is worth [capotMin], combinations held on top let it go higher
/// (♦ 30 capot).
@immutable
class Bid {
  const Bid(this.value, this.trump, {this.capot = false});

  static const min = 8;
  static const max = 56;
  static const capotMin = 25;

  final int value;
  final Suit? trump;
  final bool capot;

  String get valueLabel => '$value';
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
    this.photoUrl,
  });

  final String name;
  final Color background;
  final Color ink;

  /// The player's photo in the chat; without one, [initial] on
  /// [background].
  final String? photoUrl;

  String get initial => name.isEmpty ? '?' : name.characters.first;
}
