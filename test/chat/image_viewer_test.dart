import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/l10n/l10n.dart';

Matrix4 _zoom(double scale, double x, double y) => Matrix4.identity()
  ..setEntry(0, 0, scale)
  ..setEntry(1, 1, scale)
  ..setEntry(2, 2, scale)
  ..setTranslationRaw(x, y, 0);

void main() {
  group('a wide photo on an upright screen', () {
    // Shown 400x200, with 300 of black above and below.
    PhotoZoomController controller() => PhotoZoomController()
      ..photo = const Size(2000, 1000)
      ..view = const Size(400, 800);

    test('stays in the middle while lower than the screen', () {
      final at =
          (controller()..value = _zoom(2, -100, 0)).value.getTranslation();
      expect(at.x, -100);
      expect(at.y, -400);
    });

    test('fills the height zoomed in, with no black pulled in', () {
      // At 5 it is 2000x1000: 200 of spare height, 1600 of width.
      final c = controller()..value = _zoom(5, 50, 0);
      expect(c.value.getTranslation().x, 0);
      expect(c.value.getTranslation().y, -1500);
      c.value = _zoom(5, -5000, -5000);
      expect(c.value.getTranslation().x, -1600);
      expect(c.value.getTranslation().y, -1700);
    });
  });

  testWidgets('swipes to newer and older photos, also ones loaded later',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ImageViewerScreen(
        imageUrl: 'b',
        photos: const ['c', 'b'],
        loadAll: () async => ['d', 'c', 'b', 'a'],
      ),
    ));
    await tester.pump();
    int page() => tester
        .widget<PageView>(find.byType(PageView))
        .controller!
        .page!
        .round();
    Future<void> swipe(double dx) async {
      await tester.fling(find.byType(PageView), Offset(dx, 0), 1500);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    expect(page(), 1);
    await swipe(300);
    expect(page(), 2, reason: 'right: the older one');
    await swipe(-300);
    await swipe(-300);
    expect(page(), 0, reason: 'left: the newer one');
  });

  testWidgets('a pinch zooms the photo and holds the page', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ImageViewerScreen(imageUrl: 'b', photos: ['c', 'b', 'a']),
    ));
    await tester.pump();
    final center = tester.getCenter(find.byType(PageView));
    final one = await tester.startGesture(center - const Offset(30, 0));
    final two = await tester.startGesture(center + const Offset(30, 0));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await one.moveBy(const Offset(-10, 0));
      await two.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await one.up();
    await two.up();
    await tester.pump(const Duration(seconds: 1));

    final pages = tester.widget<PageView>(find.byType(PageView));
    expect(pages.controller!.page, 1);
    expect(pages.physics, isA<NeverScrollableScrollPhysics>());
    final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer).hitTestable());
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(1.5));
  });
}
