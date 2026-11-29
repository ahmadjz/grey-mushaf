import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:greymushaf/flat_ink.dart';
import 'package:greymushaf/sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'word_target.dart';
import 'sync_fakes.dart';

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(2).toList());
  for (final dark in [false, true]) {
    for (final bw in [false, true]) {
      testWidgets(
        'Settings paints slider preview on reader background dark=$dark bw=$bw',
        (tester) async {
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: MaterialApp(
                home: Reader(
                  pages: pages,
                  store: MemoryRevealStore(),
                  settings: TestSettings()
                    ..darkMode = dark
                    ..blackWhite = bw,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await openMenuItem(tester, 'Settings');
          for (final value in [128.0, 0.0, 255.0]) {
            tester.widget<Slider>(find.byType(Slider)).onChanged!(value);
            await tester.pumpAndSettle();
            final preview = find.byType(FlatInk).first;
            final rect = tester.getRect(preview);
            final boundary =
                key.currentContext!.findRenderObject() as RenderRepaintBoundary;
            final extrema = await tester.runAsync(() async {
              final image = await boundary.toImage();
              final bytes = (await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ))!;
              var low = 255, high = 0;
              for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
                for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
                  final red = bytes.getUint8((y * image.width + x) * 4);
                  if (red < low) low = red;
                  if (red > high) high = red;
                }
              }
              image.dispose();
              return (low, high);
            });
            final level = dark ? value.toInt() : 255 - value.toInt();
            expect(
              dark ? extrema!.$2 : extrema!.$1,
              closeTo(level, 1),
              reason: 'visible glyph follows slider',
            );
            expect(
              dark ? extrema.$1 : extrema.$2,
              dark ? 0 : 255,
              reason: 'preview backdrop equals reader',
            );
            expect(
              tester
                  .widget<Scaffold>(find.byType(Scaffold).last)
                  .backgroundColor,
              dark ? Colors.black : Colors.white,
            );
          }
        },
      );
    }
  }
  testWidgets('short Settings scrolls to slider with sync section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final engine = SyncEngine(
      FakeLocal(),
      PocketBaseApi('http://unused'),
      online: const Stream.empty(),
      poll: null,
    );
    addTearDown(engine.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: pages, store: MemoryRevealStore(), sync: engine),
      ),
    );
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'Settings');
    tester.view.physicalSize = const Size(800, 300);
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    expect(find.byType(Slider).hitTestable(), findsNothing);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(scroll.pixels, greaterThan(0));
    expect(find.byType(Slider).hitTestable(), findsOneWidget);
  });
  testWidgets('Settings is a scrollable page and Back preserves the reader', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = TestSettings();
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
          settings: settings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final reader = tester.state(find.byType(Reader));
    await tester.tapAt(const Offset(3, 300));
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'Settings');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.tap(find.text('Page-turn arrows'));
    await tester.pumpAndSettle();
    expect(settings.arrowsShown, false);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(Reader)), same(reader));
    expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
  });
}
