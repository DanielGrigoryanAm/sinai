import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/engine/blot_bazar.dart';
import 'package:sinai/features/blot/engine/blot_combos.dart';
import 'package:sinai/features/blot/engine/blot_deal.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';

/// 'Js' → jack of spades; ranks 7 8 9 T J Q K A, suits s h d c.
BlotCard c(String s) => BlotCard(
      const {
        '7': Rank.seven,
        '8': Rank.eight,
        '9': Rank.nine,
        'T': Rank.ten,
        'J': Rank.jack,
        'Q': Rank.queen,
        'K': Rank.king,
        'A': Rank.ace,
      }[s[0]]!,
      const {
        's': Suit.spades,
        'h': Suit.hearts,
        'd': Suit.diamonds,
        'c': Suit.clubs,
      }[s[1]]!,
    );

List<BlotCard> cs(String s) => s.split(' ').map(c).toList();

List<Played> table(List<(Seat, String)> cards) =>
    [for (final (seat, card) in cards) (seat: seat, card: c(card))];

void main() {
  group('points', () {
    test('a deal is 162 with trumps and in Бой (aces 19)', () {
      expect(dealPoints(Suit.hearts), 162);
      expect(dealPoints(null), 162);
      expect(cardPoints(c('Ah'), null), 19);
      expect(cardPoints(c('Ah'), Suit.spades), 11);
    });

    test('trump jack and nine are worth most', () {
      expect(cardPoints(c('Jh'), Suit.hearts), 20);
      expect(cardPoints(c('9h'), Suit.hearts), 14);
      expect(cardPoints(c('Jh'), Suit.spades), 2);
      expect(cardPoints(c('9h'), Suit.spades), 0);
    });
  });

  group('trick', () {
    test('the highest of the suit led takes', () {
      final t = table([
        (Seat.me, 'Ks'),
        (Seat.left, 'As'),
        (Seat.partner, 'Ah'),
        (Seat.right, 'Ts'),
      ]);
      expect(trickWinner(t, Suit.clubs), Seat.left);
    });

    test('any trump beats the suit led; J and 9 are the top trumps', () {
      final t = table([
        (Seat.me, 'As'),
        (Seat.left, '7c'),
        (Seat.partner, 'Ac'),
        (Seat.right, '9c'),
      ]);
      expect(trickWinner(t, Suit.clubs), Seat.right);
    });
  });

  group('legal cards', () {
    test('must follow suit', () {
      final legal = legalCards(
        seat: Seat.left,
        hand: cs('7s Ah Kc'),
        trick: table([(Seat.me, 'As')]),
        trump: Suit.clubs,
      );
      expect(legal, cs('7s'));
    });

    test('without the suit, must trump when the opponents take', () {
      final legal = legalCards(
        seat: Seat.left,
        hand: cs('Ah Kc 7c'),
        trick: table([(Seat.me, 'As')]),
        trump: Suit.clubs,
      );
      expect(legal, cs('Kc 7c'));
    });

    test('without the suit, any card when the partner takes', () {
      final legal = legalCards(
        seat: Seat.partner,
        hand: cs('Ah Kc 7c'),
        trick: table([(Seat.me, 'As'), (Seat.left, '7s')]),
        trump: Suit.clubs,
      );
      expect(legal, cs('Ah Kc 7c'));
    });

    test('must beat a trump on the table when possible', () {
      final legal = legalCards(
        seat: Seat.partner,
        hand: cs('Ah 9c 7c'),
        trick: table([(Seat.me, 'As'), (Seat.left, 'Ac')]),
        trump: Suit.clubs,
      );
      expect(legal, cs('9c'));
    });

    test('only lower trumps than the opponent\'s: any card', () {
      final legal = legalCards(
        seat: Seat.partner,
        hand: cs('As 8c 7c'),
        trick: table([(Seat.me, 'Kh'), (Seat.left, 'Qc')]),
        trump: Suit.clubs,
      );
      expect(legal, cs('As 8c 7c'));
    });

    test('trumps led: higher trump if possible, else any trump', () {
      expect(
        legalCards(
          seat: Seat.left,
          hand: cs('Jc 8c Ah'),
          trick: table([(Seat.me, 'Ac')]),
          trump: Suit.clubs,
        ),
        cs('Jc'),
      );
      expect(
        legalCards(
          seat: Seat.left,
          hand: cs('Kc 8c Ah'),
          trick: table([(Seat.me, 'Ac')]),
          trump: Suit.clubs,
        ),
        cs('Kc 8c'),
      );
    });

    test('no trumps: follow suit or any card', () {
      expect(
        legalCards(
          seat: Seat.left,
          hand: cs('Ah Kc'),
          trick: table([(Seat.me, 'As')]),
          trump: null,
        ),
        cs('Ah Kc'),
      );
    });
  });

  group('combinations', () {
    test('Թերզ, 50, 100 by length', () {
      final found = findCombos(cs('7h 8h 9h Js Qs Ks As 7c'));
      expect(found.map((x) => x.kind),
          unorderedEquals([ComboKind.terz, ComboKind.fifty]));
      expect(findCombos(cs('9d Td Jd Qd Kd 7s 8c 9h')).single.kind,
          ComboKind.hundred);
    });

    test('four of a kind: jacks 20, nines 15, not sevens or eights', () {
      expect(findCombos(cs('Js Jh Jd Jc 7s 9h Kd Ac')).single.value, 20);
      expect(findCombos(cs('9s 9h 9d 9c 7s Jh Kd Ac')).single.value, 15);
      expect(findCombos(cs('7s 7h 7d 7c 9s Jh Kd Ac')), isEmpty);
    });

    test('a card may be in a four and a run at once', () {
      final found = findCombos(cs('Js Qs Ks Jh Jd Jc 7d 9c'));
      expect(found.map((x) => x.kind), [ComboKind.terz, ComboKind.four]);
    });

    test('order: worth, four before run, top card, trumps', () {
      final hundred = findCombos(cs('9d Td Jd Qd Kd')).single;
      final fourAces = findCombos(cs('As Ah Ad Ac')).single;
      expect(fourAces.compareTo(hundred, null), greaterThan(0));
      final terzHigh = findCombos(cs('Qs Ks As')).single;
      final terzLow = findCombos(cs('7h 8h 9h')).single;
      expect(terzHigh.compareTo(terzLow, null), greaterThan(0));
      final terzA = findCombos(cs('9s Ts Js')).single;
      final terzB = findCombos(cs('9h Th Jh')).single;
      expect(terzA.compareTo(terzB, null), 0);
      expect(terzB.compareTo(terzA, Suit.hearts), greaterThan(0));
    });

    test('blot is king and queen of trumps', () {
      expect(hasBlot(cs('Kh Qh 7s'), Suit.hearts), isTrue);
      expect(hasBlot(cs('Kh Qh 7s'), Suit.spades), isFalse);
      expect(hasBlot(cs('Kh Qh 7s'), null), isFalse);
    });
  });

  group('bazar', () {
    test('three passes give the bidder another word; their pass ends it', () {
      final b = Bazar(first: Seat.left);
      expect(b.say(Seat.left, const CallBid(Bid(8, Suit.spades))), isTrue);
      expect(b.say(Seat.partner, const CallPass()), isTrue);
      expect(b.say(Seat.right, const CallPass()), isTrue);
      expect(b.say(Seat.me, const CallPass()), isTrue);
      expect(b.over, isFalse);
      expect(b.turn, Seat.left);
      expect(b.say(Seat.left, const CallPass()), isTrue);
      expect(b.over, isTrue);
      expect(b.contract!.by, Seat.left);
      expect(b.contract!.multiplier, 1);
    });

    test('the bidder again: the same number with another trump, or more', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(8, Suit.spades)));
      for (final s in [Seat.left, Seat.partner, Seat.right]) {
        b.say(s, const CallPass());
      }
      expect(b.say(Seat.me, const CallBid(Bid(8, Suit.spades))), isFalse);
      expect(b.say(Seat.me, const CallBid(Bid(8, Suit.hearts))), isTrue);
      expect(b.turn, Seat.left);
      expect(b.minBid(Seat.left), 9);
    });

    test('four passes: no contract', () {
      final b = Bazar(first: Seat.me);
      for (final s in [Seat.me, Seat.left, Seat.partner, Seat.right]) {
        b.say(s, const CallPass());
      }
      expect(b.over, isTrue);
      expect(b.contract, isNull);
    });

    test('a bid must be higher; capot starts at 25', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(10, Suit.hearts)));
      expect(b.say(Seat.left, const CallBid(Bid(10, Suit.clubs))), isFalse);
      expect(b.minBid(Seat.left), 11);
      expect(b.minBid(Seat.left, capot: true), 25);
      expect(
        b.say(Seat.left, const CallBid(Bid(20, Suit.clubs, capot: true))),
        isFalse,
      );
      expect(b.say(Seat.left, const CallBid(Bid(57, Suit.clubs))), isFalse);
      expect(b.say(Seat.right, const CallPass()), isFalse, reason: 'not turn');
    });

    test('contra by an opponent, Սուր by the bidders: ×4', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(9, Suit.hearts)));
      expect(b.canContra(Seat.left), isTrue);
      b.say(Seat.left, const CallContra());
      expect(b.turn, Seat.me);
      expect(b.say(Seat.me, const CallRecontra()), isTrue);
      expect(b.contract!.multiplier, 4);
    });

    test('contra and both bidders pass: ×2', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(9, Suit.hearts)));
      b.say(Seat.left, const CallContra());
      b.say(Seat.me, const CallPass());
      expect(b.turn, Seat.partner);
      b.say(Seat.partner, const CallPass());
      expect(b.contract!.multiplier, 2);
    });

    test('contra out of turn, against the opponents only', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(9, Suit.hearts)));
      expect(b.turn, Seat.left);
      expect(b.canContra(Seat.partner), isFalse);
      expect(b.say(Seat.right, const CallContra()), isTrue);
      expect(b.turn, Seat.me);
    });

    test('no contra on the own team', () {
      final b = Bazar(first: Seat.me);
      b.say(Seat.me, const CallBid(Bid(9, Suit.hearts)));
      b.say(Seat.left, const CallPass());
      expect(b.canContra(Seat.partner), isFalse);
    });
  });

  group('deal', () {
    test('random deals played out: 8 tricks, 162 points, legal all along', () {
      for (var n = 0; n < 200; n++) {
        final random = math.Random(n);
        final trump = n % 5 == 4 ? null : Suit.values[n % 4];
        final deal = BlotDeal(
          hands: dealHands(random),
          contract: Contract(bid: Bid(8, trump), by: Seat.left),
          leader: Seat.left,
        );
        while (!deal.over) {
          final seat = deal.turn!;
          final legal = deal.legal(seat);
          expect(legal, isNotEmpty);
          final combos = deal.combosToAnnounce(seat);
          expect(
            deal.play(seat, legal[random.nextInt(legal.length)],
                announce: combos),
            isTrue,
          );
        }
        final score = deal.score();
        expect(score.cardPoints[Team.us]! + score.cardPoints[Team.them]!,
            dealPoints(trump));
        expect(score.tricks[Team.us]! + score.tricks[Team.them]!, 8);
      }
    });

    test('a card that is not legal is refused', () {
      final deal = BlotDeal(
        hands: {
          Seat.me: cs('As Ks Qs Js Ts 9s 8s 7s'),
          Seat.left: cs('Ah Kh Qh Jh Th 9h 8h 7h'),
          Seat.partner: cs('Ad Kd Qd Jd Td 9d 8d 7d'),
          Seat.right: cs('Ac Kc Qc Jc Tc 9c 8c 7c'),
        },
        contract: const Contract(bid: Bid(8, Suit.spades), by: Seat.me),
        leader: Seat.me,
      );
      expect(deal.play(Seat.left, c('Ah')), isFalse, reason: 'not turn');
      expect(deal.play(Seat.me, c('As')), isTrue);
      expect(deal.turn, Seat.left);
    });

    test('all spades with spades trump: capot, blot, a hundred', () {
      final deal = BlotDeal(
        hands: {
          Seat.me: cs('As Ks Qs Js Ts 9s 8s 7s'),
          Seat.left: cs('Ah Kh Qh Jh Th 9h 8h 7h'),
          Seat.partner: cs('Ad Kd Qd Jd Td 9d 8d 7d'),
          Seat.right: cs('Ac Kc Qc Jc Tc 9c 8c 7c'),
        },
        contract: const Contract(
          bid: Bid(25, Suit.spades, capot: true),
          by: Seat.me,
        ),
        leader: Seat.me,
      );
      final mine = deal.combosToAnnounce(Seat.me);
      expect(mine.single.kind, ComboKind.hundred);
      var first = true;
      while (!deal.over) {
        final seat = deal.turn!;
        final legal = deal.legal(seat);
        // The bidder leads the queen first, the king later: blot.
        final card =
            seat == Seat.me && legal.contains(c('Qs')) ? c('Qs') : legal.first;
        deal.play(seat, card,
            announce: first ? deal.combosToAnnounce(seat) : const []);
        if (seat == Seat.right) first = false;
      }
      final score = deal.score();
      expect(score.capot, Team.us);
      expect(score.cards[Team.us], 25);
      expect(score.blot[Team.us], 2);
      expect(deal.blotBy, Seat.me);
      expect(score.made, isTrue);
      // Everyone holds an ace-high hundred; the one in trumps wins, and
      // the partner's counts with it.
      expect(deal.comboTeam, Team.us);
      expect(score.combos[Team.us], 20);
      expect(score.combos[Team.them], 0);
      // The bid plus own points: 25 cards + combinations 20 + blot 2.
      expect(score.points[Team.us], 25 + 25 + 20 + 2);
      expect(score.points[Team.them], 0);
    });
  });

  group('score (Daniel\'s examples)', () {
    DealScore score({
      int bid = 8,
      Suit? trump = Suit.spades,
      int multiplier = 1,
      required int us,
      Map<Team, int> combos = const {Team.us: 0, Team.them: 0},
      Map<Team, int> blot = const {Team.us: 0, Team.them: 0},
    }) =>
        scoreDeal(
          contract: Contract(
            bid: Bid(bid, trump),
            by: Seat.me,
            multiplier: multiplier,
          ),
          cardPoints: {Team.us: us, Team.them: 162 - us},
          tricks: const {Team.us: 5, Team.them: 3},
          combos: combos,
          blot: blot,
        );

    test('bid 8, collected 11: 19, the others their own', () {
      final s = score(us: 110);
      expect(s.made, isTrue);
      expect(s.points, {Team.us: 19, Team.them: 5});
    });

    test('bid 8, under 80: the others get 16 + 8', () {
      final s = score(us: 79);
      expect(s.made, isFalse);
      expect(s.points, {Team.us: 0, Team.them: 24});
    });

    test('bid 9 with 89 is lost: no rounding for the bid', () {
      expect(score(bid: 9, us: 89).made, isFalse);
      expect(score(bid: 9, us: 90).made, isTrue);
    });

    test('a half rounds up: 45 is 5, 44 is 4', () {
      expect(score(us: 117).points[Team.them], 5);
      expect(score(us: 118).points[Team.them], 4);
    });

    test('Քուանշ: bid ×2 + 16; Սուր: ×4 + 16; the others nothing', () {
      expect(score(us: 110, multiplier: 2).points, {Team.us: 32, Team.them: 0});
      expect(score(us: 110, multiplier: 4).points, {Team.us: 48, Team.them: 0});
      expect(score(us: 70, multiplier: 2).points, {Team.us: 0, Team.them: 32});
    });

    test('Бой: the bid ×2, under Քուանշ ×3, under Սուր ×5', () {
      expect(score(trump: null, us: 110).points[Team.us], 16 + 11);
      expect(score(trump: null, us: 110, multiplier: 2).points[Team.us],
          8 * 3 + 16);
      expect(score(trump: null, us: 110, multiplier: 4).points[Team.us],
          8 * 5 + 16);
    });

    test('a lost bid: the winners take all combinations and blot', () {
      final s = score(
        us: 30, // 30 + 20 + 20 is still under 80
        combos: const {Team.us: 2, Team.them: 0},
        blot: const {Team.us: 2, Team.them: 0},
      );
      expect(s.made, isFalse);
      expect(s.points, {Team.us: 0, Team.them: 8 + 16 + 2 + 2});
    });

    test('capot: bid 8 with every trick is 8 + 25 + combinations', () {
      final s = scoreDeal(
        contract: const Contract(bid: Bid(8, Suit.spades), by: Seat.me),
        cardPoints: const {Team.us: 162, Team.them: 0},
        tricks: const {Team.us: 8, Team.them: 0},
        combos: const {Team.us: 5, Team.them: 0},
        blot: const {Team.us: 0, Team.them: 0},
      );
      expect(s.points, {Team.us: 8 + 25 + 5, Team.them: 0});
    });

    test('combinations count toward the bid', () {
      final s = score(
        bid: 10,
        us: 80,
        combos: const {Team.us: 2, Team.them: 0},
      );
      expect(s.made, isTrue);
      expect(s.points[Team.us], 10 + 8 + 2);
    });
  });

  test('equal combinations: the one announced first counts', () {
    final deal = BlotDeal(
      hands: {
        Seat.me: cs('7s 8s 9s Ah Kd Qc 7h 8d'),
        Seat.left: cs('7c 8c 9c As Kh Qd 9h 9d'),
        Seat.partner: cs('Ts Js Qs Ks Th Jh Qh Td'),
        Seat.right: cs('Tc Jc Kc Ac Ad Jd 8h 8c'),
      },
      contract: const Contract(bid: Bid(8, Suit.hearts), by: Seat.me),
      leader: Seat.me,
    );
    // Partner's run (T J Q K of spades) is a 50: take it out of play.
    final mine = deal.combosToAnnounce(Seat.me).single;
    expect(deal.play(Seat.me, c('7s'), announce: [mine]), isTrue);
    final theirs = deal.combosToAnnounce(Seat.left).single;
    expect(mine.compareTo(theirs, Suit.hearts), 0);
    expect(deal.play(Seat.left, c('As'), announce: [theirs]), isTrue);
    expect(deal.comboTeam, Team.us);
  });
}
