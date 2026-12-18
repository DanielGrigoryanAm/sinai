import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/call/call_screen.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/l10n/gen/app_localizations.dart';
import 'package:sinai/theme/text_theme.dart';

void main() {
  final calls = CallService.instance;

  Widget app() => MaterialApp(
        theme: ThemeData(extensions: [AppTypography.defaultTypography()]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => CallLayer(child: child!),
        home: const Scaffold(body: Center(child: Text('chats'))),
      );

  CallState call({required bool video}) => CallState(
        id: '1',
        chat: 'ABCDEF',
        peerName: 'Ann',
        video: video,
        outgoing: true,
        phase: CallPhase.active,
        connectedAt: DateTime.now(),
      );

  tearDown(() {
    calls.state.value = null;
    calls.minimized.value = false;
  });

  testWidgets('a folded video call is a window; a tap opens it',
      (tester) async {
    calls.state.value = call(video: true);
    calls.minimized.value = true;
    await tester.pumpWidget(app());
    await tester.pump();

    final window = find.byIcon(Icons.call_end_rounded);
    expect(window, findsOneWidget);
    // The app stays usable around it.
    expect(find.text('chats').hitTestable(), findsOneWidget);
    final box = tester.getRect(find.ancestor(
        of: window, matching: find.byType(AnimatedPositioned)));
    expect(box.width, 112);
    expect(box.right, greaterThan(700)); // top right of an 800 px screen

    await tester.tapAt(box.center);
    await tester.pump();
    expect(calls.minimized.value, isFalse);
  });

  testWidgets('dragged left, it settles in a left corner', (tester) async {
    calls.state.value = call(video: true);
    calls.minimized.value = true;
    await tester.pumpWidget(app());
    await tester.pump();
    final window = find.ancestor(
        of: find.byIcon(Icons.call_end_rounded),
        matching: find.byType(AnimatedPositioned));
    await tester.drag(window, const Offset(-600, 300));
    await tester.pumpAndSettle();
    final box = tester.getRect(window);
    expect(box.left, lessThan(30));
    expect(calls.minimized.value, isTrue);
  });

  testWidgets('a folded voice call stays the green bar', (tester) async {
    calls.state.value = call(video: false);
    calls.minimized.value = true;
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.byIcon(Icons.call_end_rounded), findsNothing);
    expect(find.textContaining('Ann'), findsOneWidget);
  });
}
