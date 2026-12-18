import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';

/// The bazar: the players speak in turn from the one after the dealer
/// until the contract is settled.
///
/// - A bid names a number from [Bid.min] to [Bid.max] and a trump (or no
///   trumps), and must be higher than the bid before it. A capot bid also
///   promises every trick and starts at [Bid.capotMin].
/// - When the other three pass on a bid, the bidder speaks again: may
///   raise it or change its trump (the same number with another trump),
///   and the round goes on; the bidder's own pass ends the bazar.
/// - Քուանշ (contra) may be said to the opponents' bid at any moment of
///   the bazar, not only in turn; then only the bidders' team answers:
///   Սուր (recontra) or pass, and the bazar ends.
/// - Four passes in a row end the bazar: with a bid it is the contract,
///   without one the deal ends without play (deal again).

sealed class BazarCall {
  const BazarCall();
}

class CallPass extends BazarCall {
  const CallPass();
}

class CallBid extends BazarCall {
  const CallBid(this.bid);
  final Bid bid;
}

class CallContra extends BazarCall {
  const CallContra();
}

class CallRecontra extends BazarCall {
  const CallRecontra();
}

class Bazar {
  Bazar({required this.first}) : turn = first;

  /// Who speaks first: the one after the dealer.
  final Seat first;

  /// Who speaks now; null once the bazar is over.
  Seat? turn;

  final List<({Seat seat, BazarCall call})> calls = [];

  Bid? top;
  Seat? topBy;
  Seat? contraBy;
  Seat? recontraBy;

  int _passesInRow = 0;
  bool _over = false;

  bool get over => _over;

  /// Set when the bazar ended with a bid; null after four passes.
  Contract? get contract => !_over || top == null
      ? null
      : Contract(
          bid: top!,
          by: topBy!,
          multiplier: recontraBy != null
              ? 4
              : contraBy != null
                  ? 2
                  : 1,
        );

  /// The lowest number [seat] may bid now ([capot]: with the capot flag),
  /// null when it may not bid at all.
  int? minBid(Seat seat, {bool capot = false}) {
    if (_over || turn != seat || contraBy != null) return null;
    // One's own bid again: the same number with another trump.
    final floor = top == null
        ? Bid.min
        : topBy == seat
            ? top!.value
            : top!.value + 1;
    final min = capot && floor < Bid.capotMin ? Bid.capotMin : floor;
    return min > Bid.max ? null : min;
  }

  bool canContra(Seat seat) =>
      !_over && top != null && contraBy == null && topBy!.team != seat.team;

  bool canRecontra(Seat seat) =>
      !_over &&
      turn == seat &&
      contraBy != null &&
      recontraBy == null &&
      topBy!.team == seat.team;

  bool canCall(Seat seat, BazarCall call) => switch (call) {
        CallPass() => !_over && turn == seat,
        CallBid(:final bid) => bid.value <= Bid.max &&
            (minBid(seat, capot: bid.capot) ?? Bid.max + 1) <= bid.value &&
            // The same number again only with another trump or capot.
            (top == null ||
                bid.value > top!.value ||
                bid.trump != top!.trump ||
                (bid.capot && !top!.capot)),
        CallContra() => canContra(seat),
        CallRecontra() => canRecontra(seat),
      };

  /// Says [call] for [seat]; false (and nothing changes) when it is not
  /// allowed now.
  bool say(Seat seat, BazarCall call) {
    if (!canCall(seat, call)) return false;
    calls.add((seat: seat, call: call));
    switch (call) {
      case CallBid(:final bid):
        top = bid;
        topBy = seat;
        _passesInRow = 0;
        turn = seat.next;
      case CallContra():
        contraBy = seat;
        // The bidders answer: the bidder first.
        turn = topBy;
      case CallRecontra():
        recontraBy = seat;
        _finish();
      case CallPass():
        if (contraBy != null) {
          // The bidder passed on the contra: the partner may still say
          // Սուր; once the partner passes too, it stays at contra.
          if (seat == topBy) {
            turn = topBy!.partner;
          } else {
            _finish();
          }
          break;
        }
        _passesInRow++;
        // After a bid and three passes the turn is the bidder's again;
        // their pass is the fourth.
        if (_passesInRow == 4) {
          _finish();
        } else {
          turn = seat.next;
        }
    }
    return true;
  }

  void _finish() {
    _over = true;
    turn = null;
  }
}
