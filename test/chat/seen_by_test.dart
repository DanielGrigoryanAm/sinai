import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/seen_by.dart';

DateTime _at(int minute) => DateTime(2026, 12, 28, 12, minute);

ChatMessage _message(String id, String sender, int? minute) => ChatMessage(
      id: id,
      text: id,
      senderId: sender,
      senderName: sender,
      createdAt: minute == null ? null : _at(minute),
    );

void main() {
  final messages = [
    _message('a', 'me', 10),
    _message('b', 'bob', 20),
    _message('c', 'me', 30),
    _message('local-d', 'me', null),
  ];

  test('each reader is under the last message they read', () {
    expect(
      readersByMessage(messages, {
        'dan': _at(35),
        'carl': _at(30),
        'eve': _at(25),
      }),
      {
        'c': ['carl', 'dan'],
        'b': ['eve'],
      },
    );
  });

  test('nobody is under their own message, or above the loaded ones', () {
    expect(readersByMessage(messages, {'bob': _at(21), 'eve': _at(5)}), {});
    // Bob's mark is late, but he has written since.
    expect(readersByMessage(messages, {'bob': _at(12)}), {});
    expect(readersByMessage(messages, {'bob': _at(31)}), {
      'c': ['bob'],
    });
  });

  testWidgets('many readers end in a count', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 300,
          child: SeenByRow(people: [
            for (var i = 0; i < 11; i++)
              (name: String.fromCharCode(65 + i), photoUrl: null),
          ]),
        ),
      ),
    ));
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('A'), findsNothing);
    expect(find.text('K'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
