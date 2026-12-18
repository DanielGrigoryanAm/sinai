import 'dart:async';

import 'package:sinai/api/api_client.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_table.dart';
import 'package:sinai/features/blot/engine/blot_bazar.dart';
import 'package:sinai/features/blot/engine/blot_combos.dart';
import 'package:sinai/features/blot/engine/blot_deal.dart';
import 'package:sinai/features/blot/engine/blot_rules.dart';
import 'package:sinai/features/blot/widgets/blot_bid_dialog.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// A blot room's moves and the user's own cards, on the server
/// (sinai-go `internal/blot`): the server deals, keeps every hand and
/// checks every move; the chat only ever sees the room's view.
abstract final class BlotApi {
  static String _path(String chat, String id) =>
      '/v1/chats/${chat.toUpperCase()}/messages/$id/blot';

  /// Opens a room in the chat, as a message; everyone is told by push.
  static Future<void> create(String chat, {bool random = false}) =>
      ApiClient.instance.post('/v1/chats/${chat.toUpperCase()}/messages', {
        'text': blotName,
        'blot': {'mode': random ? 'random' : 'pick'},
      });

  /// A move: `{action: sit, place}`, `join`, `ready` (also for the next
  /// game after 301), `{action: call, call}`, `{action: play, card,
  /// announce}`, `{action: say, phrase}`.
  static Future<BlotReply> move(
    String chat,
    String id,
    Map<String, dynamic> body,
  ) async =>
      BlotReply.from(await ApiClient.instance.put(_path(chat, id), body));

  /// The user's cards, with the room.
  static Future<BlotReply> hand(String chat, String id) async =>
      BlotReply.from(await ApiClient.instance.get('${_path(chat, id)}/hand'));
}

/// The room's view and the user's cards in it.
class BlotReply {
  const BlotReply(this.view, this.hand, {this.serverOffset});

  factory BlotReply.from(Object? json) {
    final m = json is Map ? json : const {};
    final message = m['message'];
    final view = message is Map ? message['blot'] : null;
    final serverTime = (m['serverTime'] as num?)?.toInt();
    return BlotReply(
      view is Map ? Map<String, dynamic>.from(view) : const {},
      [
        for (final c in (m['hand'] as List? ?? const []))
          if (BlotTable.decodeCard('$c') case final card?) card,
      ],
      serverOffset: serverTime == null
          ? null
          : serverTime - DateTime.now().millisecondsSinceEpoch,
    );
  }

  final Map<String, dynamic> view;
  final List<BlotCard> hand;

  /// The server's clock minus this phone's, in ms.
  final int? serverOffset;
}

/// The table of a blot room, played on the server: the same fields as
/// [BlotTable.bots] fills, set from the room's view as it comes (the
/// response to one's own move, or `message.updated` for the others'),
/// with the pauses the bots have: a full trick is seen, then flies to the
/// winner; a deal's result stays five seconds before the next bazar.
class BlotServerTable extends BlotTable {
  BlotServerTable({
    required this.chatCode,
    required this.messageId,
    required this.myPlace,
    required List<BlotPlayer> byPlace,
  }) : super.base(
          players: {
            for (var place = 0; place < 4; place++)
              Seat.values[(place - myPlace) % 4]: byPlace[place],
          },
        ) {
    for (final s in Seat.values) {
      hands[s] = [];
    }
  }

  final String chatCode;
  final String messageId;

  /// The user's place at the room's table, 0–3.
  final int myPlace;

  Seat _rel(int place) => Seat.values[(place - myPlace) % 4];
  Team _team(int team) => team == myPlace % 2 ? Team.us : Team.them;

  Map<String, dynamic>? _latest;
  int _version = -1;
  List<BlotCard> _hand = const [];
  int _handDeal = -1;
  bool _fetching = false;

  /// What is on screen: the deal and how many of its tricks.
  int? _shownDeal;
  int _shownTricks = 0;

  /// The deal whose result was shown, so it is shown once.
  int? _resultFor;

  /// A trick flying or a result standing: the next view waits.
  bool _holding = false;

  /// The user's move is on its way.
  bool _sending = false;
  bool _gone = false;

  Bazar? _bazar;
  List<Played> _trickList = const [];
  int _tricksNow = 0;

  /// What [reveal] has shown this deal ([_revealDeal]).
  int _revealDeal = -1;
  final _comboShown = <Seat>{};
  bool _blotShown = false;
  String _phase = '';

  final _timers = <Timer>[];

  /// The server's clock minus this phone's (ms), for the turn's clock.
  int _offset = 0;

  /// The number of the last quick phrase seen; null before the first view.
  int? _phraseN;

  /// Loads the room and the user's cards.
  Future<void> refresh() async {
    try {
      final r = await BlotApi.hand(chatCode, messageId);
      _takeHand(r);
      update(r.view, force: true);
    } catch (_) {}
  }

  /// A newer view of the room arrived.
  void update(Map<String, dynamic> view, {bool force = false}) {
    final version = (view['version'] as num?)?.toInt() ?? -1;
    if (version < _version || (version == _version && !force)) return;
    _version = version;
    _latest = view;
    _hear(view['phrase']);
    _show();
  }

  /// A quick phrase said at the table: by the seat, on every phone, once.
  /// Those said before the table opened aren't shown.
  void _hear(Object? p) {
    if (p is! Map) {
      _phraseN ??= 0;
      return;
    }
    final n = _int(p['n'], 0);
    final seen = _phraseN;
    if (seen != null && n <= seen) return;
    _phraseN = n;
    final place = _int(p['seat']);
    if (seen == null || place < 0 || place == myPlace) return;
    say(_rel(place), BlotTable.phraseText('${p['key']}'));
  }

  void _takeHand(BlotReply r) {
    if (r.serverOffset case final o?) _offset = o;
    final deal = (r.view['deal'] as num?)?.toInt() ?? -1;
    _hand = List.of(r.hand)..sort(_byHand);
    _handDeal = deal;
  }

  static int _byHand(BlotCard a, BlotCard b) {
    const order = [Suit.spades, Suit.hearts, Suit.clubs, Suit.diamonds];
    final s = order.indexOf(a.suit) - order.indexOf(b.suit);
    return s != 0 ? s : a.rank.index - b.rank.index;
  }

  static int _int(Object? v, [int fallback = -1]) =>
      (v as num?)?.toInt() ?? fallback;

  static List<int> _pair(Object? v) {
    final l = v is List ? v : const [];
    return [for (var i = 0; i < 2; i++) i < l.length ? _int(l[i], 0) : 0];
  }

  List<({int seat, BlotCard card})> _played(Object? v) => [
        for (final p in (v as List? ?? const []))
          if (p is Map)
            if (BlotTable.decodeCard('${p['card']}') case final card?)
              (seat: _int(p['seat']), card: card),
      ];

  Contract? _contract(Object? v) {
    if (v is! Map) return null;
    final bid = v['bid'] as Map? ?? const {};
    final trump = bid['trump'];
    return Contract(
      bid: Bid(
        _int(bid['value'], Bid.min),
        trump == null ? null : BlotTable.decodeSuit('$trump'),
        capot: bid['capot'] == true,
      ),
      by: _rel(_int(v['by'], 0)),
      multiplier: _int(v['multiplier'], 1),
    );
  }

  DealScore? _score(Object? v) {
    if (v is! Map) return null;
    Map<Team, int> teams(Object? x) {
      final p = _pair(x);
      return {_team(0): p[0], _team(1): p[1]};
    }

    final capot = _int(v['capot']);
    return DealScore(
      cardPoints: teams(v['cardPoints']),
      tricks: teams(v['tricks']),
      cards: teams(v['cards']),
      combos: teams(v['combos']),
      blot: teams(v['blot']),
      made: v['made'] == true,
      capot: capot < 0 ? null : _team(capot),
      forBid: teams(v['forBid']),
      forPlay: teams(v['forPlay']),
      points: teams(v['points']),
    );
  }

  static const _kinds = {
    'terz': ComboKind.terz,
    'fifty': ComboKind.fifty,
    'hundred': ComboKind.hundred,
    'four': ComboKind.four,
  };

  /// Decides what to show for the newest view: a trick flying first, a
  /// deal's result first, or the view itself.
  void _show() {
    if (_holding || _gone) return;
    final v = _latest;
    if (v == null) return;
    final deal = _int(v['deal']);
    final tricks = _pair(v['tricks']);
    final tricksNow = tricks[0] + tricks[1];
    final last = _played(v['lastTrick']);
    final lastWinner = _int(v['lastWinner']);
    if (_shownDeal != null && deal != _shownDeal && _resultFor != deal) {
      // The deal on screen is over (or everyone passed).
      _resultFor = deal;
      final score = v['lastScore'];
      if (score != null) {
        if (_shownTricks < 8 && last.length == 4) {
          return _fly(last, lastWinner, () => _result(v));
        }
        return _result(v);
      }
      if (v['allPassed'] == true) return _passed();
    } else if (deal == _shownDeal &&
        tricksNow > _shownTricks &&
        last.length == 4) {
      _shownTricks = tricksNow;
      return _fly(last, lastWinner, _show);
    }
    _render(v);
  }

  /// The full trick stays a moment, then its cards go to the winner.
  void _fly(
    List<({int seat, BlotCard card})> cards,
    int winner,
    void Function() then,
  ) {
    _holding = true;
    trick
      ..clear()
      ..addAll({for (final p in cards) _rel(p.seat): p.card});
    taking = _rel(winner);
    myCombos = const [];
    _notify();
    _after(900, () {
      sweeping = true;
      _notify();
    });
    _after(900 + BlotTable.sweepMs, () {
      trick.clear();
      lastTrick = {for (final p in cards) _rel(p.seat): p.card};
      lastTrickWinner = _rel(winner);
      taking = null;
      sweeping = false;
      _holding = false;
      then();
    });
  }

  /// A deal's result, for five seconds (for good once the game is won).
  void _result(Map<String, dynamic> v) {
    _holding = true;
    _common(v);
    phase = BlotPhase.dealOver;
    lastScore = _score(v['lastScore']);
    contract = _contract(v['lastContract']) ?? contract;
    words.clear();
    trick.clear();
    hands[Seat.me] = [];
    myWordDue = false;
    myCombos = const [];
    announced.clear();
    _notify();
    if (gameWinner != null) {
      _holding = false;
      return;
    }
    _after(BlotTable.nextDealMs, () {
      _holding = false;
      _show();
    });
  }

  /// Everyone passed: said for five seconds, then the deal again.
  void _passed() {
    _holding = true;
    phase = BlotPhase.dealOver;
    allPassed = true;
    lastScore = null;
    myWordDue = false;
    _notify();
    _after(BlotTable.nextDealMs, () {
      _holding = false;
      allPassed = false;
      _show();
    });
  }

  void _common(Map<String, dynamic> v) {
    final score = _pair(v['score']);
    scoreUs = score[myPlace % 2];
    scoreThem = score[1 - myPlace % 2];
    dealNumber = _int(v['number'], 1);
    final winner = _int(v['winner']);
    gameWinner = winner < 0 ? null : _team(winner);
  }

  /// Fills the table from view [v].
  void _render(Map<String, dynamic> v) {
    _common(v);
    final deal = _int(v['deal']);
    final tricks = _pair(v['tricks']);
    _tricksNow = tricks[0] + tricks[1];
    _shownDeal = deal;
    _shownTricks = _tricksNow;
    _phase = '${v['phase'] ?? ''}';
    dealer = _rel(_int(v['dealer'], 3));
    allPassed = false;
    taking = null;
    sweeping = false;

    // The bazar, said again here: who said what, and what may be said.
    final bazar = Bazar(first: dealer.next);
    words.clear();
    for (final c in (v['calls'] as List? ?? const [])) {
      if (c is! Map) continue;
      final seat = _rel(_int(c['seat'], 0));
      final call = BlotTable.decodeCall('${c['call']}');
      if (call == null || !bazar.say(seat, call)) continue;
      words[seat] = switch (call) {
        CallBid(:final bid) => BlotWord.bid(bid),
        CallPass() => const BlotWord.pass(),
        CallContra() => const BlotWord.contra(),
        CallRecontra() => const BlotWord.recontra(),
      };
    }
    _bazar = bazar;
    topBid = bazar.top;
    topBidBy = bazar.topBy;
    contraBy = bazar.contraBy;

    final t = _int(v['turn']);
    if (t >= 0) turn = _rel(t);
    contract = _contract(v['contract']);
    final l = _int(v['leader']);
    if (l >= 0) leader = _rel(l);

    _trickList = [
      for (final p in _played(v['trick'])) (seat: _rel(p.seat), card: p.card),
    ];
    trick
      ..clear()
      ..addAll({for (final p in _trickList) p.seat: p.card});
    final last = _played(v['lastTrick']);
    lastTrick = {for (final p in last) _rel(p.seat): p.card};
    final lw = _int(v['lastWinner']);
    lastTrickWinner = lw < 0 ? null : _rel(lw);

    final points = _pair(v['points']);
    tricksUs = tricks[myPlace % 2];
    tricksThem = tricks[1 - myPlace % 2];
    pointsUs = points[myPlace % 2];
    pointsThem = points[1 - myPlace % 2];

    announced.clear();
    for (final a in (v['announced'] as List? ?? const [])) {
      if (a is! Map) continue;
      final cards = a['combos'] as List?;
      announced[_rel(_int(a['seat'], 0))] = cards != null
          ? [
              for (final c in cards)
                if (c is Map && _kinds[c['kind']] != null)
                  Combo(_kinds[c['kind']]!, [
                    for (final x in (c['cards'] as List? ?? const []))
                      if (BlotTable.decodeCard('$x') case final card?) card,
                  ]),
            ]
          : [
              for (final k in (a['kinds'] as List? ?? const []))
                if (_kinds[k] != null) Combo(_kinds[k]!, const []),
            ];
    }

    // The cards themselves come up for a moment, once a deal: the
    // announced ones on the second trick, the king and queen of trumps
    // when the blot is said.
    if (deal != _revealDeal) {
      _revealDeal = deal;
      _comboShown.clear();
      _blotShown = false;
    }
    if (showingCombos) {
      for (final e in announced.entries) {
        if (e.value.every((c) => c.cards.isNotEmpty) &&
            _comboShown.add(e.key)) {
          reveal(e.key, e.value.map(comboName).join(' · '),
              [for (final c in e.value) c.cards]);
        }
      }
    }
    final blotBy = _int(v['blotBy']);
    if (blotBy >= 0 && !_blotShown && _phase == 'playing') {
      _blotShown = true;
      reveal(_rel(blotBy), blotL10n.blotBlot, [blotCards()]);
    }

    final deadline = _int(v['deadline'], 0);
    final length = _int(v['turnMs'], 0);
    turnLengthMs = length > 0 ? length : BlotTable.turnMs;
    turnEndsAt = deadline <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(deadline - _offset);

    final ready = [for (final u in (v['ready'] as List? ?? const [])) '$u'];
    final seats = v['seats'] as List? ?? const [];
    final me = myPlace < seats.length ? '${seats[myPlace]}' : '';
    readyCount = gameWinner != null ? ready.length : null;
    meReady = ready.contains(me);

    if (gameWinner != null) {
      phase = BlotPhase.dealOver;
      lastScore = _score(v['lastScore']);
      contract = _contract(v['lastContract']) ?? contract;
    } else {
      phase = _phase == 'playing' ? BlotPhase.playing : BlotPhase.bidding;
      lastScore = null;
    }
    if (phase == BlotPhase.playing) words.clear();

    // The user's cards: those of this deal, fetched when it is new.
    if (_handDeal == deal) {
      // A card the server played for the user, out of time, leaves the
      // hand too.
      final counts = v['counts'] as List? ?? const [];
      final left = myPlace < counts.length ? _int(counts[myPlace]) : -1;
      if (left >= 0 && left < _hand.length && !_sending) {
        final mine = [
          ..._played(v['trick']),
          ..._played(v['lastTrick']),
        ].where((p) => p.seat == myPlace).map((p) => p.card);
        _hand = _hand.where((c) => !mine.contains(c)).toList();
        if (left < _hand.length) _fetchHand();
      }
      hands[Seat.me] = List.of(_hand);
    } else {
      hands[Seat.me] = [];
      _fetchHand();
    }
    myWordDue = phase == BlotPhase.bidding &&
        bazar.turn == Seat.me &&
        !_sending &&
        _handDeal == deal;

    // Combinations are offered with one's first card of the deal.
    final first = phase == BlotPhase.playing &&
        turn == Seat.me &&
        _tricksNow == 0 &&
        !trick.containsKey(Seat.me);
    final offered = first ? findCombos(hands[Seat.me]!) : const <Combo>[];
    if (offered.length != myCombos.length) {
      myCombos = offered;
      announceChosen
        ..clear()
        ..addAll(offered);
      announceDecided = false;
    }
    _notify();
  }

  Future<void> _fetchHand() async {
    if (_fetching) return;
    _fetching = true;
    try {
      final r = await BlotApi.hand(chatCode, messageId);
      _takeHand(r);
      update(r.view, force: true);
    } catch (_) {
    } finally {
      _fetching = false;
    }
  }

  @override
  bool get canContra => _bazar?.canContra(Seat.me) ?? false;

  @override
  bool get showingCombos => _tricksNow == 1;

  @override
  bool get announcing => phase == BlotPhase.playing && _tricksNow == 0;

  @override
  bool canPlay(BlotCard card) =>
      phase == BlotPhase.playing &&
      turn == Seat.me &&
      (myCombos.isEmpty || announceDecided) &&
      taking == null &&
      !_holding &&
      !_sending &&
      legalCards(
        seat: Seat.me,
        hand: hands[Seat.me]!,
        trick: _trickList,
        trump: contract?.bid.trump,
      ).contains(card);

  @override
  void answer(BidAnswer answer) {
    if (!myWordDue) return;
    final call = switch (answer) {
      BidMade(:final bid) => CallBid(bid),
      BidPass() => const CallPass(),
      BidContra() => const CallContra(),
      BidRecontra() => const CallRecontra(),
    };
    if (!(_bazar?.canCall(Seat.me, call) ?? false)) return;
    myWordDue = false;
    // Said at once on screen; the server's view follows.
    words[Seat.me] = switch (call) {
      CallBid(:final bid) => BlotWord.bid(bid),
      CallPass() => const BlotWord.pass(),
      CallContra() => const BlotWord.contra(),
      CallRecontra() => const BlotWord.recontra(),
    };
    _notify();
    _send({'action': 'call', 'call': BlotTable.encodeCall(call)});
  }

  @override
  void contra() {
    if (!canContra || _sending) return;
    myWordDue = false;
    words[Seat.me] = const BlotWord.contra();
    _notify();
    _send({'action': 'call', 'call': BlotTable.encodeCall(const CallContra())});
  }

  @override
  void play(BlotCard card) {
    if (!canPlay(card)) return;
    final announce = [
      for (final c in myCombos)
        if (announceChosen.contains(c))
          [for (final x in c.cards) BlotTable.encodeCard(x)],
    ];
    // On the table at once; the server's view follows.
    _hand = List.of(_hand)..remove(card);
    hands[Seat.me] = List.of(_hand);
    trick[Seat.me] = card;
    myCombos = const [];
    _notify();
    _send({
      'action': 'play',
      'card': BlotTable.encodeCard(card),
      'announce': announce,
    });
  }

  /// After 301: Ready for the next game (a tap again takes it back); it
  /// starts when all four are ready.
  @override
  void newGame() {
    if (gameWinner == null || _sending) return;
    meReady = !meReady;
    readyCount = (readyCount ?? 0) + (meReady ? 1 : -1);
    _notify();
    _send({'action': 'ready'});
  }

  /// Shown here at once, and to the others through the room.
  @override
  void sayPhrase(String key) {
    if (phrases.containsKey(Seat.me)) return;
    super.sayPhrase(key);
    BlotApi.move(chatCode, messageId, {'action': 'say', 'phrase': key})
        .then((r) => update(r.view))
        .catchError((_) {});
  }

  Future<void> _send(Map<String, dynamic> body) async {
    _sending = true;
    try {
      final r = await BlotApi.move(chatCode, messageId, body);
      _sending = false;
      _takeHand(r);
      update(r.view, force: true);
    } catch (_) {
      // Refused or lost: the server's room as it is.
      _sending = false;
      await refresh();
    }
  }

  void _after(int ms, void Function() f) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      if (!_gone) f();
    });
    _timers.add(timer);
  }

  void _notify() {
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}
