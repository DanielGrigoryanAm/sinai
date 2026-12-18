import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/blot/blot_l10n.dart';
import 'package:sinai/features/blot/blot_online.dart';
import 'package:sinai/l10n/gen/app_localizations.dart';
import 'package:sinai/theme/text_theme.dart';

Map<String, dynamic> _view({
  String mode = 'pick',
  List<String> seats = const ['a', '', 'b', ''],
  List<String> ready = const ['a'],
  String status = 'lobby',
}) =>
    {
      'mode': mode,
      'seats': seats,
      'ready': ready,
      'status': status,
      'score': [120, 80],
      'winner': -1,
    };

Widget _app(Widget child) => MaterialApp(
      theme: ThemeData(extensions: [AppTypography.defaultTypography()]),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('the room view reads seats, ready and the game', () {
    final room = BlotRoom(_view());
    expect(room.seats, ['a', null, 'b', null]);
    expect(room.ready, {'a'});
    expect(room.lobby, isTrue);
    expect(room.full, isFalse);
    expect(room.random, isFalse);
    final on = BlotRoom(_view(
      mode: 'random',
      seats: const ['a', 'b', 'c', 'd'],
      status: 'playing',
    ));
    expect(on.lobby, isFalse);
    expect(on.full, isTrue);
    expect(on.random, isTrue);
    expect(on.score, [120, 80]);
    expect(on.winner, isNull);
  });

  testWidgets('a room shows its free places, then the score', (t) async {
    await t.pumpWidget(_app(
      BlotRoomBubble(chatCode: 'TEST01', messageId: 'm1', view: _view()),
    ));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(2));

    await t.pumpWidget(_app(BlotRoomBubble(
      chatCode: 'TEST01',
      messageId: 'm1',
      view: _view(
        seats: const ['a', 'b', 'c', 'd'],
        status: 'playing',
      ),
    )));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('120 : 80'), findsOneWidget);
  });

  testWidgets('on a narrow chat the four places stay inside the card',
      (t) async {
    for (final mode in ['random', 'pick']) {
      await t.pumpWidget(_app(SizedBox(
        width: 230,
        child: BlotRoomBubble(
          chatCode: 'TEST01',
          messageId: 'm1',
          view: _view(mode: mode, seats: const ['a', '', '', '']),
        ),
      )));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: mode);
    }
  });

  testWidgets('an ended room shows the score and nothing to press', (t) async {
    final room = BlotRoom(_view(
      seats: const ['a', 'b', 'c', 'd'],
      status: 'ended',
    ));
    expect(room.ended, isTrue);
    expect(room.lobby, isFalse);
    await t.pumpWidget(_app(BlotRoomBubble(
      chatCode: 'TEST01',
      messageId: 'm1',
      view: _view(seats: const ['a', 'b', 'c', 'd'], status: 'ended'),
    )));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('120 : 80'), findsOneWidget);
    expect(find.text(blotL10n.blotEnded), findsOneWidget);
    expect(find.text(blotL10n.blotOpenTable), findsNothing);
  });
}
