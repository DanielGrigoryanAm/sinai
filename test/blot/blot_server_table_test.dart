import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_server_table.dart';
import 'package:sinai/features/blot/blot_table.dart';

Map<String, dynamic> _view({
  int version = 1,
  Map<String, dynamic>? phrase,
  int deadline = 0,
  int turnMs = 0,
  int winner = -1,
  List<String> ready = const [],
}) =>
    {
      'mode': 'pick',
      'seats': ['a', 'b', 'c', 'd'],
      'ready': ready,
      'status': 'playing',
      'score': [301, 120],
      'deal': 1,
      'number': 1,
      'dealer': 3,
      'version': version,
      'phase': winner < 0 ? 'bidding' : '',
      'turn': winner < 0 ? 0 : -1,
      'calls': [],
      'trick': [],
      'counts': [8, 8, 8, 8],
      'tricks': [0, 0],
      'points': [0, 0],
      'announced': [],
      'lastTrick': [],
      'lastWinner': -1,
      'winner': winner,
      'deadline': deadline,
      'turnMs': turnMs,
      'phrase': phrase,
    };

BlotServerTable _table() => BlotServerTable(
      chatCode: 'TEST01',
      messageId: 'm1',
      myPlace: 1,
      byPlace: [
        for (final n in ['A', 'B', 'C', 'D'])
          BlotPlayer(
              name: n,
              background: const Color(0xFF000000),
              ink: const Color(0xFF000000)),
      ],
    );

void main() {
  test('phrases of the others show by their seat, old ones do not', () {
    final t = _table();
    t.update(_view(phrase: {'seat': 0, 'key': 'go', 'n': 3}));
    expect(t.phrases, isEmpty);
    t.update(_view(version: 2, phrase: {'seat': 2, 'key': 'nice', 'n': 4}));
    // Place 2 sits next to place 1: one seat round.
    expect(t.phrases[Seat.values[1]], BlotTable.phraseText('nice'));
    t.update(_view(version: 3, phrase: {'seat': 1, 'key': 'oops', 'n': 5}));
    expect(t.phrases.containsKey(Seat.me), isFalse);
    t.dispose();
  });

  test('the turn clock follows the server deadline', () {
    final t = _table();
    final at = DateTime.now().millisecondsSinceEpoch + 15000;
    t.update(_view(deadline: at));
    expect(t.turnEndsAt?.millisecondsSinceEpoch, at);
    t.update(_view(version: 2));
    expect(t.turnEndsAt, isNull);
    t.dispose();
  });

  test('a player who ran out of time gets a short turn', () {
    final t = _table();
    final at = DateTime.now().millisecondsSinceEpoch + 5000;
    t.update(_view(deadline: at, turnMs: 5000));
    expect(t.turnLengthMs, 5000);
    t.update(_view(version: 2, deadline: at, turnMs: 15000));
    expect(t.turnLengthMs, 15000);
    t.dispose();
  });

  test('after 301 the next game waits for four Ready', () {
    final t = _table();
    t.update(_view(winner: 0, ready: ['a', 'b']));
    expect(t.gameWinner, isNotNull);
    expect(t.readyCount, 2);
    expect(t.meReady, isTrue);
    t.dispose();
  });
}
