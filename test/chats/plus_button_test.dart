import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/chat_sounds.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chats/plus_place.dart';
import 'package:sinai/features/chats/widgets/drop_tab.dart';

/// The chats list's + button: a tap, a move to another place, and the
/// place kept.
void main() {
  const size = Size(400, 800);
  // `--dart-define=FRAMES=<dir>` saves pictures of the animation there.
  const frames = String.fromEnvironment('FRAMES');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('sinai/sounds'),
        (call) async {
      calls.add((call.arguments as Map)['asset'] as String);
      return null;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') calls.add('haptic');
      return null;
    });
  });

  Future<void> show(WidgetTester tester, {VoidCallback? onTap}) async {
    // Sounds play only in the open app.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await PlusPlace.instance.load();
    await tester.pumpWidget(MaterialApp(
      home: RepaintBoundary(
        key: const ValueKey('shot'),
        child: ColoredBox(
          color: const Color(0xFFF4F1EA),
          child: ValueListenableBuilder(
            valueListenable: PlusPlace.instance,
            builder: (context, place, _) => DropTab(
              side: place.side,
              centreY: 100 + 600 * place.height,
              minY: 100,
              maxY: 700,
              color: const Color(0xFF1F8A70),
              label: 'New',
              onTap: onTap ?? () {},
              onLift: () {},
              onPlaced: (side, y) =>
                  PlusPlace.instance.set(side, (y - 100) / 600),
              child: const PlusIcon(size: 26, color: Colors.white),
            ),
          ),
        ),
      ),
    ));
  }

  Rect tab(WidgetTester tester) =>
      tester.getRect(find.byKey(const ValueKey('drop')));

  Future<void> shot(WidgetTester tester, String name) async {
    if (frames.isEmpty) return;
    final box = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('shot')));
    await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$frames/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('at rest it is a tab on the edge, and a tap is a tap',
      (tester) async {
    var taps = 0;
    await show(tester, onTap: () => taps++);
    final box = tab(tester);
    expect(box.right, moreOrLessEquals(400, epsilon: 0.1));
    expect(box.width, moreOrLessEquals(58, epsilon: 0.2));
    expect(box.height, moreOrLessEquals(89, epsilon: 0.2));
    await tester.tap(find.byKey(const ValueKey('drop')));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(calls, isEmpty);
    expect(PlusPlace.instance.value, (side: EdgeSide.right, height: 1.0));
  });

  testWidgets('held, it tears off, is put on the left and stays there',
      (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(const Offset(372, 700));
    var n = 0;
    Future<void> run(int count, String phase) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await shot(tester, '${(n++).toString().padLeft(3, '0')}-$phase');
      }
    }

    await run(30, 'press');
    expect(calls, isEmpty);
    await run(24, 'pull');
    expect(calls, ['haptic', ChatSounds.dropAsset]);
    for (var i = 1; i <= 12; i++) {
      await gesture.moveTo(Offset(372 - 20.0 * i, 700 - 30.0 * i));
      await run(1, 'drag');
    }
    await run(20, 'drag');
    // In the air, under the finger.
    expect(tab(tester).center.dx, moreOrLessEquals(132, epsilon: 15));
    expect(tab(tester).center.dy, moreOrLessEquals(340, epsilon: 15));
    await gesture.up();
    await run(45, 'home');
    await tester.pumpAndSettle();

    final box = tab(tester);
    expect(box.left, moreOrLessEquals(0, epsilon: 0.1));
    expect(box.width, moreOrLessEquals(58, epsilon: 0.2));
    expect(PlusPlace.instance.value.side, EdgeSide.left);
    expect(
        PlusPlace.instance.value.height, moreOrLessEquals(0.4, epsilon: .03));

    // As after the app was killed.
    final kept = PlusPlace.instance.value;
    PlusPlace.instance.value = (side: EdgeSide.right, height: 1.0);
    await PlusPlace.instance.load();
    expect(PlusPlace.instance.value, kept);
  });

  testWidgets('let go before it tore off, it stays', (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(const Offset(372, 700));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tab(tester).right, moreOrLessEquals(400, epsilon: 0.1));
    expect(calls, isEmpty);
  });

  testWidgets('pulled at once, it tears off without waiting', (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(const Offset(372, 700));
    for (var i = 1; i <= 20; i++) {
      await gesture.moveTo(Offset(372 - 8.0 * i, 700 - 15.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // 320 ms: a long press would not have come yet.
    expect(calls, ['haptic', ChatSounds.dropAsset]);
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tab(tester).right, moreOrLessEquals(400, epsilon: 0.1));
    expect(PlusPlace.instance.value.side, EdgeSide.right);
    expect(
        PlusPlace.instance.value.height, moreOrLessEquals(0.5, epsilon: .03));
  });

  testWidgets('pulled along the edge, it moves there', (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(const Offset(372, 700));
    for (var i = 1; i <= 20; i++) {
      await gesture.moveTo(Offset(372, 700 - 15.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(calls, ['haptic', ChatSounds.dropAsset]);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tab(tester).right, moreOrLessEquals(400, epsilon: 0.1));
    expect(
        PlusPlace.instance.value.height, moreOrLessEquals(0.5, epsilon: .03));
  });

  testWidgets('thrown quickly, it still reaches the other edge',
      (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(const Offset(372, 700));
    for (var i = 1; i <= 3; i++) {
      await gesture.moveTo(Offset(372 - 90.0 * i, 700 - 100.0 * i));
      await tester.pump(const Duration(milliseconds: 10));
    }
    await gesture.up();
    expect(calls, ['haptic']);
    await tester.pumpAndSettle();
    expect(calls,
        ['haptic', ChatSounds.dropAsset, 'haptic', ChatSounds.landAsset]);
    expect(tab(tester).left, moreOrLessEquals(0, epsilon: 0.1));
    expect(PlusPlace.instance.value.side, EdgeSide.left);
    expect(
        PlusPlace.instance.value.height, moreOrLessEquals(0.5, epsilon: .03));
  });
}
