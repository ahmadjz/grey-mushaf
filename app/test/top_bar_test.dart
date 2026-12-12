import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mushaf_index.dart';
import 'package:greymushaf/reader_settings.dart';

import 'memory_reveal_store.dart';
import 'word_target.dart';

class ArrowSettings implements ReaderSettings {
  @override
  bool darkMode = false;
  @override
  Future<void> saveDarkMode(bool dark) async => darkMode = dark;

  @override
  int greyLevel = 176;
  @override
  int darkLevel = 80;
  @override
  bool arrowsShown = true;
  @override
  final arrowSpots = <String, Offset>{};
  @override
  bool? blackWhite;
  @override
  Future<void> saveBlackWhite(bool on) async => blackWhite = on;
  @override
  Future<void> saveDarkLevel(int level) async => darkLevel = level;
  @override
  Future<void> saveGreyLevel(int level) async => greyLevel = level;
  @override
  Future<void> saveArrowsShown(bool shown) async => arrowsShown = shown;
  @override
  double? arrowSize;
  @override
  Future<void> saveArrowSize(double size) async => arrowSize = size;
  @override
  bool pageEdges = false;
  @override
  Future<void> savePageEdges(bool on) async => pageEdges = on;
  @override
  Future<void> saveArrowSpot(String key, Offset spot) async =>
      arrowSpots[key] = spot;
}

class FailOnceAssets extends CachingAssetBundle {
  final failOnce = <String>{};
  @override
  Future<ByteData> load(String key) async {
    if (failOnce.remove(key.split('/').last)) throw StateError('injected');
    return rootBundle.load(key);
  }
}

class PausedAssets extends CachingAssetBundle {
  final pauses = <String, Completer<void>>{};
  @override
  Future<ByteData> load(String key) async {
    await pauses[key.split('/').last]?.future;
    return rootBundle.load(key);
  }
}

List<int> shown(WidgetTester tester, int from, int to) => [
  for (var n = from; n <= to; n++)
    if (find.byKey(ValueKey('page-$n')).evaluate().isNotEmpty) n,
];

void screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void insets(WidgetTester tester, {double left = 0, double statusTop = 0}) {
  const channel = MethodChannel('tech.ahmadjz.greymushaf/reader');
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    channel,
    (call) async => <String, double>{
      'left': left,
      'top': 0,
      'right': 0,
      'bottom': 0,
      'statusTop': statusTop,
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    ),
  );
}

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = await loadPages());
  List<Map<String, dynamic>> range(int from, int to) => pages
      .where((p) => (p['page'] as int) >= from && (p['page'] as int) <= to)
      .toList();

  test('page place is the surah and juz of its first ayah', () {
    expect(pagePlace(pages[215]), (surah: 10, juz: 11));
    expect(pagePlace(pages[0]), (surah: 1, juz: 1));
    expect(pagePlace(pages[200]), (surah: 9, juz: 10));
    expect(pagePlace(pages[603]), (surah: 112, juz: 30));
    expect(surahNames[9], 'يونس');
  });

  testWidgets('the top bar spans the screen from the very top', (tester) async {
    screen(tester, const Size(914, 411));
    insets(tester, left: 30, statusTop: 24);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(457, 200));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byKey(const ValueKey('top-bar')));
    expect(bar.left, 0);
    expect(bar.top, 0);
    expect(bar.width, 914);
    expect(bar.height, greaterThan(24 + 40));
    expect(find.text('يونس'), findsWidgets);
    expect(find.text('صفحة 215، جزء 11'), findsOneWidget);
    expect(
      tester.getRect(find.text('صفحة 215، جزء 11')).right,
      lessThan(tester.getRect(find.byTooltip('القائمة')).left),
    );
    expect(
      tester.getRect(find.byTooltip('القائمة')).right,
      greaterThan(914 - 70),
    );
    expect(find.text('الإعدادات'), findsNothing);
  });

  testWidgets('the bar title follows the page after a swipe', (tester) async {
    screen(tester, const Size(411, 914));
    insets(tester, statusTop: 24);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(3, 450));
    await tester.pumpAndSettle();
    expect(find.text('صفحة 215، جزء 11'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(400, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text('صفحة 216، جزء 11'), findsOneWidget);
    tester.view.physicalSize = const Size(914, 411);
    await tester.pumpAndSettle();
    expect(find.text('صفحة 215، جزء 11'), findsOneWidget);
  });

  testWidgets('the menu holds the dark mode switch and Settings', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final settings = ArrowSettings();
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: range(215, 218),
          store: MemoryRevealStore(),
          settings: settings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(3, 450));
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'الوضع الليلي');
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      Colors.black,
    );
    await openMenuItem(tester, 'الإعدادات');
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, 'الوضع الليلي'),
          )
          .value,
      isTrue,
    );
    final arrows = find.widgetWithText(SwitchListTile, 'أسهم تقليب الصفحات');
    expect(tester.widget<SwitchListTile>(arrows).value, isTrue);
    await tapTarget(tester, arrows);
    await tester.pumpAndSettle();
    expect(settings.arrowsShown, isFalse);
    expect(find.byKey(const ValueKey('arrow-next')), findsNothing);
  });

  testWidgets('each page has a header line and an outer-edge border', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    final header = find.byKey(const ValueKey('page-header-215'));
    expect(
      find.descendant(of: header, matching: find.text('الجزء ١١')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: header, matching: find.text('يونس')),
      findsOneWidget,
    );
    final baseline = ThemeData().textTheme.bodyMedium!;
    for (final finder in [
      find.descendant(of: header, matching: find.text('الجزء ١١')),
      find.descendant(of: header, matching: find.text('يونس')),
      find.byKey(const ValueKey('page-number-215')),
    ]) {
      final rich = tester.widget<RichText>(
        find.descendant(of: finder, matching: find.byType(RichText)),
      );
      expect(rich.text.style!.fontFamily, baseline.fontFamily);
      expect(rich.text.style!.fontFamilyFallback, baseline.fontFamilyFallback);
    }
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('page-number-215'))).data,
      '٢١٥',
    );
    final readerTheme = Theme.of(tester.element(header));
    expect(readerTheme.textTheme.bodyMedium!.fontFamily, 'Tajawal');
    expect(readerTheme.textTheme.titleLarge!.fontFamily, 'Tajawal');
    final juz = tester.getRect(
      find.descendant(of: header, matching: find.text('الجزء ١١')),
    );
    final name = tester.getRect(
      find.descendant(of: header, matching: find.text('يونس')),
    );
    expect(juz.left, greaterThan(name.right));
    final border = tester.widget<PageBorder>(
      find.byKey(const ValueKey('page-border-215')),
    );
    expect((border.left, border.right), (false, true));
    final line = tester.getRect(find.byKey(const ValueKey('line-215-1')));
    expect(line.top, greaterThanOrEqualTo(tester.getRect(header).bottom));
  });

  testWidgets('landscape borders the outer edges and the spine once', (
    tester,
  ) async {
    screen(tester, const Size(914, 411));
    insets(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    PageBorder border(int page) =>
        tester.widget<PageBorder>(find.byKey(ValueKey('page-border-$page')));
    expect((border(215).left, border(215).right), (true, true));
    expect((border(216).left, border(216).right), (true, false));
    expect(find.byKey(const ValueKey('page-header-216')), findsOneWidget);
  });

  testWidgets('arrows turn pages without revealing or showing the bars', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final store = MemoryRevealStore();
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: store),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('arrow-next'));
    final previous = find.byKey(const ValueKey('arrow-previous'));
    expect(tester.getCenter(next).dx, lessThan(tester.getCenter(previous).dx));
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-215')), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-216')), findsOneWidget);
    expect(find.byKey(const ValueKey('page-215')), findsNothing);
    expect(find.byKey(const ValueKey('top-bar')), findsNothing);
    expect(store.states, isEmpty);
    for (var i = 0; i < 4; i++) {
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-218')), findsOneWidget);
  });

  testWidgets('a landscape arrow moves a whole spread', (tester) async {
    screen(tester, const Size(914, 411));
    insets(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('arrow-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byKey(const ValueKey('page-217')), findsOneWidget);
    expect(find.byKey(const ValueKey('page-218')), findsOneWidget);
    expect(find.byKey(const ValueKey('page-215')), findsNothing);
    expect(find.byKey(const ValueKey('page-216')), findsNothing);
  });

  testWidgets('a long-press drags an arrow and remembers it per orientation', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final settings = ArrowSettings();
    final store = MemoryRevealStore();
    Widget app() => MaterialApp(
      home: Reader(pages: range(215, 218), store: store, settings: settings),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('arrow-next'));
    final start = tester.getCenter(next);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveBy(const Offset(100, -300));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      (tester.getCenter(next) - start - const Offset(100, -300)).distance,
      lessThan(.01),
    );
    expect(find.byKey(const ValueKey('page-215')), findsOneWidget);
    expect(find.byKey(const ValueKey('top-bar')), findsNothing);
    expect(store.states, isEmpty);
    expect(settings.arrowSpots.keys, ['portrait-next']);
    tester.view.physicalSize = const Size(914, 411);
    await tester.pumpAndSettle();
    final landscape = tester.getCenter(next);
    expect(landscape.dy, greaterThan(300));
    tester.view.physicalSize = const Size(411, 914);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(
      (tester.getCenter(next) - start - const Offset(100, -300)).distance,
      lessThan(.01),
    );
  });

  testWidgets('a dragged arrow stays on screen after rotating', (tester) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final settings = ArrowSettings()
      ..arrowSpots['landscape-previous'] = const Offset(1, 1);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: range(215, 218),
          store: MemoryRevealStore(),
          settings: settings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(914, 411);
    await tester.pumpAndSettle();
    final arrow = tester.getRect(find.byKey(const ValueKey('arrow-previous')));
    expect(arrow.right, lessThanOrEqualTo(914));
    expect(arrow.bottom, lessThanOrEqualTo(411));
  });

  testWidgets('after a failed load the next arrow still moves one page', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final assets = FailOnceAssets();
    final bundle = (await tester.runAsync(
      () => MushafBundle.open(assets: assets),
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> next() async {
      await tester.tap(find.byKey(const ValueKey('arrow-next')));
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pumpAndSettle();
      }
    }

    await next();
    expect(shown(tester, 1, 10), [2]);
    assets.failOnce.add('7.json');
    await next();
    expect(find.text("تعذر تحميل الصفحة"), findsOneWidget);
    expect(shown(tester, 1, 10), [3]);
    ScaffoldMessenger.of(tester.element(find.byType(PageView)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await next();
    expect(shown(tester, 1, 10), [4]);
  });

  testWidgets('two arrows dragged at once each follow their own finger', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 218), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('arrow-next'));
    final previous = find.byKey(const ValueKey('arrow-previous'));
    final a = tester.getCenter(next);
    final b = tester.getCenter(previous);
    final first = await tester.startGesture(a, pointer: 11);
    final second = await tester.startGesture(b, pointer: 12);
    await tester.pump(const Duration(seconds: 1));
    await first.moveBy(const Offset(50, -100));
    await tester.pump();
    await first.up();
    await tester.pump();
    await second.moveBy(const Offset(-50, -100));
    await tester.pump();
    await second.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      (tester.getCenter(next) - a - const Offset(50, -100)).distance,
      lessThan(.01),
    );
    expect(
      (tester.getCenter(previous) - b - const Offset(-50, -100)).distance,
      lessThan(.01),
    );
  });

  testWidgets('rotating during an arrow turn keeps the arrows in step', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(pages: range(215, 222), store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('arrow-next')));
      await tester.pump(const Duration(milliseconds: 40));
    }
    tester.view.physicalSize = const Size(914, 411);
    await tester.pumpAndSettle();
    final landed = shown(tester, 215, 222);
    await tester.tap(find.byKey(const ValueKey('arrow-next')));
    await tester.pumpAndSettle();
    expect(shown(tester, 215, 222), [for (final n in landed) n + 2]);
    await tester.tap(find.byKey(const ValueKey('arrow-previous')));
    await tester.pumpAndSettle();
    expect(shown(tester, 215, 222), landed);
  });

  testWidgets('an arrow onto a loaded page does not wait for far pages', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final assets = PausedAssets();
    final bundle = (await tester.runAsync(
      () => MushafBundle.open(assets: assets),
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('arrow-next'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    final gate = assets.pauses['7.json'] = Completer<void>();
    await tester.tap(next);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(shown(tester, 1, 12), [3]);
    gate.complete();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pumpAndSettle();
    }
    expect(shown(tester, 1, 12), [3]);
    expect(bundle.pages[6]['lines'], isNotNull);
  });

  testWidgets('a swipe during a held arrow load resets the arrow target', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    insets(tester);
    final assets = PausedAssets();
    final bundle = (await tester.runAsync(
      () => MushafBundle.open(assets: assets),
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pumpAndSettle();
      }
    }

    final next = find.byKey(const ValueKey('arrow-next'));
    await tester.tap(next);
    await settle();
    expect(shown(tester, 1, 12), [2]);
    final gate = assets.pauses['7.json'] = Completer<void>();
    for (var i = 0; i < 5; i++) {
      await tester.tap(next);
      await settle();
    }
    expect(shown(tester, 1, 12), [6]);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 2000);
    await settle();
    expect(shown(tester, 1, 12), [5]);
    await tester.tap(next);
    await settle();
    gate.complete();
    await settle();
    expect(shown(tester, 1, 12), [6]);
  });

  testWidgets(
    'R75: Boox-sized screens get bigger arrows set in from the corners',
    (tester) async {
      for (final (size, extent, inset) in [
        (const Size(936, 1248), 72.0, 16.0),
        (const Size(411, 914), 52.0, 0.0),
      ]) {
        screen(tester, size);
        insets(tester);
        await tester.pumpWidget(
          MaterialApp(
            home: Reader(
              key: ValueKey(size),
              pages: range(215, 218),
              store: MemoryRevealStore(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final next = tester.getRect(find.byKey(const ValueKey('arrow-next')));
        final previous = tester.getRect(
          find.byKey(const ValueKey('arrow-previous')),
        );
        expect(next.size, Size(extent, extent));
        expect(next.left, inset);
        expect(next.bottom, size.height - inset);
        expect(previous.right, size.width - inset);
      }
    },
  );
}
