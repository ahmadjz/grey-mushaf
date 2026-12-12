import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/flat_ink.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/sync.dart';
import 'package:url_launcher/url_launcher.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'sync_fakes.dart';
import 'word_target.dart';

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(2).toList());
  testWidgets('Settings ends with branded About and external developer link', (
    tester,
  ) async {
    Uri? opened;
    LaunchMode? mode;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
          websiteLauncher: (uri, launchMode) async {
            opened = uri;
            mode = launchMode;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'الإعدادات');
    expect(find.text('مصحف التثبيت'), findsOneWidget);
    expect(find.text('Thabit Mushaf'), findsNothing);
    final icon = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == 'assets/brand/icon.png',
    );
    expect(icon, findsOneWidget);
    expect(
      find.textContaining('تم التطوير من قبل أحمد جمعة زبادنة'),
      findsOneWidget,
    );
    expect(find.text('ahmadjz.tech'), findsOneWidget);
    final domain = tester.widget<Text>(find.text('ahmadjz.tech'));
    expect(domain.textDirection, TextDirection.ltr);
    final link = find.byKey(const ValueKey('developer-link'));
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(opened.toString(), 'https://ahmadjz.tech');
    expect(mode, LaunchMode.externalApplication);
    expect(
      tester.getTopLeft(link).dy,
      greaterThan(tester.getBottomLeft(find.text('مصحف التثبيت')).dy),
    );
  });
  testWidgets('signed-out web Settings keeps the Android download reachable', (
    tester,
  ) async {
    final local = FakeLocal();
    final engine = SyncEngine(
      local,
      PocketBaseApi('http://pb'),
      online: const Stream.empty(),
      poll: null,
    );
    addTearDown(engine.dispose);
    Uri? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
          web: true,
          sync: engine,
          websiteLauncher: (uri, _) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'الإعدادات');
    final download = find.text('تحميل تطبيق أندرويد');
    await tester.ensureVisible(download);
    await tester.pumpAndSettle();
    await tester.tap(download);
    await tester.pumpAndSettle();
    expect(opened.toString(), 'https://mushaf.ahmadjz.tech/app');
    expect(engine.signedIn, isFalse);
    expect(local.syncValue('owner'), isNull);
  });
  for (final throws in [false, true]) {
    testWidgets('Website launch failure shows SnackBar throws=$throws', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            websiteLauncher: (_, _) async {
              if (throws) throw StateError('No browser');
              return false;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'الإعدادات');
      final link = find.byKey(const ValueKey('developer-link'));
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SnackBar, 'تعذر فتح الموقع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Dark About icon uses transparent artwork with inverted ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
          settings: TestSettings()..darkMode = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'الإعدادات');
    final icon = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/brand/foreground.png',
    );
    expect(icon, findsOneWidget);
    expect(
      find.ancestor(of: icon, matching: find.byType(ColorFiltered)),
      findsOneWidget,
    );
  });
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
          await openMenuItem(tester, 'الإعدادات');
          for (final value in [128.0, 0.0, 255.0]) {
            tester
                .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
                .onChanged!(value);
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
    await openMenuItem(tester, 'الإعدادات');
    tester.view.physicalSize = const Size(800, 300);
    await tester.pumpAndSettle();
    expect(find.text('الحساب'), findsOneWidget);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    expect(
      find.byKey(const ValueKey('visibility-slider')).hitTestable(),
      findsNothing,
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(scroll.pixels, greaterThan(0));
    expect(
      find.byKey(const ValueKey('visibility-slider')).hitTestable(),
      findsOneWidget,
    );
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
    await openMenuItem(tester, 'الإعدادات');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.tap(find.text('أسهم تقليب الصفحات'));
    await tester.pumpAndSettle();
    expect(settings.arrowsShown, false);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(Reader)), same(reader));
    expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
  });
}
