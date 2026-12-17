import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/features/chat/widgets/lines_sheet.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';

void main() {
  late List<(String, List<SheetLine>)> sent;

  Future<void> open(
    WidgetTester tester, {
    String title = '',
    List<SheetLine> lines = const [],
    int maxLines = 30,
    String? draftKey,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => LinesSheet.open(
              context,
              LinesSheet(
                icon: todoIcon,
                color: todoColor,
                name: 'List',
                titleHint: 'Title',
                titleMax: 100,
                lineHint: (_) => 'Item',
                lineMax: 200,
                maxLines: maxLines,
                action: 'Send',
                title: title,
                lines: lines,
                draftKey: draftKey,
                onDone: (title, lines) async => sent.add((title, lines)),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  setUp(() => sent = []);

  testWidgets('a blank line follows; Next goes down; sends and closes',
      (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    await open(tester);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(
      tester.widget<DialogButton>(find.byType(DialogButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField).at(0), 'Trip');
    await tester.enterText(find.byType(TextField).at(1), 'tent');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    tester.testTextInput.enterText('map');
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(4));
    expect(tester.takeException(), isNull);
    // Over the keyboard.
    expect(tester.getBottomLeft(find.byType(DialogButton)).dy,
        lessThanOrEqualTo(600 - 300));
    await tester.tap(find.text('Send · 2'));
    await tester.pumpAndSettle();
    expect(sent.single.$1, 'Trip');
    expect([for (final l in sent.single.$2) l.text], ['tent', 'map']);
    expect(find.byType(LinesSheet), findsNothing);
  });

  testWidgets('an edited list keeps where its lines came from', (tester) async {
    await open(tester, title: 'Trip', lines: [
      (text: 'tent', origin: 0, done: true),
      (text: 'water', origin: 1, done: false),
    ]);
    await tester.enterText(find.byType(TextField).at(2), 'juice');
    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'a\nb');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DialogButton));
    await tester.pumpAndSettle();
    expect(
      [for (final l in sent.single.$2) (l.text, l.origin)].first,
      ('juice', 1),
    );
    expect(sent.single.$2.skip(1).every((l) => l.origin == null), isTrue);
  });

  testWidgets('no more lines than allowed; a draft comes back', (tester) async {
    await open(tester, maxLines: 2, draftKey: 'd');
    await tester.enterText(find.byType(TextField).at(1), 'a');
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(2), 'b');
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(3));
    await tester.tapAt(const Offset(400, 5));
    await tester.pumpAndSettle();
    expect(find.byType(LinesSheet), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
  });
}
