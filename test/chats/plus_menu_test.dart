import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chats/plus_place.dart';
import 'package:sinai/features/chats/widgets/new_chat_menu.dart';
import 'package:sinai/theme/text_theme.dart';

/// The + menu opens inside the screen wherever the button was put.
void main() {
  for (final side in EdgeSide.values) {
    for (final height in [0.0, 0.5, 1.0]) {
      testWidgets('opens on the ${side.name} at $height', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view
          ..physicalSize = const Size(360, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        PlusPlace.instance.value = (side: side, height: height);
        final tapped = <int>[];
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData(extensions: [AppTypography.defaultTypography()]),
          home: NewChatMenu(
            animation: const AlwaysStoppedAnimation(1),
            onToggle: () => tapped.add(-1),
            onLift: () {},
            top: 100,
            screenBottom: 640,
            actions: [
              for (var i = 0; i < 4; i++)
                NewChatAction(
                  label: 'Item $i',
                  icon: Icons.chat,
                  onTap: () => tapped.add(i),
                ),
            ],
          ),
        ));
        final plus = tester.getCenter(find.byKey(const ValueKey('drop')));
        expect(
            plus.dx, side == EdgeSide.left ? lessThan(40) : greaterThan(320));
        for (var i = 0; i < 4; i++) {
          final item = tester.getRect(find.text('Item $i'));
          expect(const Rect.fromLTWH(0, 0, 360, 640).contains(item.topLeft),
              isTrue);
          expect(const Rect.fromLTWH(0, 0, 360, 640).contains(item.bottomRight),
              isTrue);
          await tester.tap(find.text('Item $i'));
        }
        await tester.tap(find.byKey(const ValueKey('drop')));
        await tester.pumpAndSettle();
        expect(tapped, [0, 1, 2, 3, -1]);
      });
    }
  }
}
