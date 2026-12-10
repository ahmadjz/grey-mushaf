import 'word_target.dart';

import 'dart:async';

import 'package:greymushaf/flat_ink.dart';
import 'package:greymushaf/reader_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';

import 'memory_reveal_store.dart';

class TestSettings implements ReaderSettings {
  @override
  bool darkMode = false;
  @override
  Future<void> saveDarkMode(bool dark) async => darkMode = dark;

  @override
  bool arrowsShown = true;
  @override
  final arrowSpots = <String, Offset>{};
  @override
  bool? blackWhite;
  @override
  Future<void> saveBlackWhite(bool on) async => blackWhite = on;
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
  @override
  int greyLevel = 176;
  @override
  int darkLevel = 80;
  @override
  Future<void> saveDarkLevel(int level) async {
    darkLevel = level;
  }

  final writes = <int>[];
  Completer<void>? pending;
  @override
  Future<void> saveGreyLevel(int level) async {
    writes.add(level);
    if (pending != null) await pending!.future;
    greyLevel = level;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Map<String, dynamic>> pages;
  setUpAll(
    () async => pages = (await loadPages())
        .where((page) => [1, 2, 47, 48, 50].contains(page['page']))
        .toList(),
  );
  testWidgets('Arabic chrome preserves physical arrow and swipe directions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Reader(pages: pages, store: MemoryRevealStore()),
      ),
    );
    await tester.pumpAndSettle();
    final view = find.byType(PageView);
    final controller = tester.widget<PageView>(view).controller!;
    expect(Directionality.of(tester.element(view)), TextDirection.ltr);
    final next = find.byKey(const ValueKey('arrow-next'));
    final previous = find.byKey(const ValueKey('arrow-previous'));
    expect(tester.getCenter(next).dx, lessThan(tester.getCenter(previous).dx));
    final nextIcon = tester.widget<Icon>(
      find.descendant(of: next, matching: find.byType(Icon)),
    );
    expect(nextIcon.icon, Icons.chevron_left);
    expect(nextIcon.textDirection, TextDirection.ltr);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(controller.page, 0);
    await tester.drag(view, const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    await tester.drag(view, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 0);
  });
  testWidgets(
    'blank taps toggle overlay bars without moving text; words retain gestures',
    (tester) async {
      tester.view.physicalSize = const Size(411, 914);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      final calls = <bool>[];
      const channel = MethodChannel('tech.ahmadjz.greymushaf/reader');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'setBarsVisible') calls.add(call.arguments as bool);
        return <String, double>{
          'left': 0,
          'top': 0,
          'right': 0,
          'bottom': 0,
          'statusTop': 24,
        };
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(pages: pages, store: MemoryRevealStore()),
        ),
      );
      await tester.pumpAndSettle();
      final word = WordTarget.key(const ValueKey('word-1'));
      final before = testRect(tester, word);
      expect(find.byType(PopupMenuButton<int>), findsNothing);
      expect(find.text('١'), findsOneWidget);
      expect(calls, [false]);
      await tester.tapAt(const Offset(3, 450));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('top-bar')), findsOneWidget);
      expect(calls.last, true);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      await tester.pumpAndSettle();
      expect(testRect(tester, word), before);
      await tapTarget(tester, word);
      await tester.pumpAndSettle();
      expect(calls.last, false);
      expect(find.byKey(const ValueKey('top-bar')), findsNothing);
      expect(testRect(tester, word), before);
      await tester.tapAt(const Offset(3, 450));
      await tester.pumpAndSettle();
      expect(calls.last, true);
      await longPressTarget(tester, word);
      await tester.pumpAndSettle();
      expect(
        testSemantics(tester, word).label,
        contains('; ظاهر; مرات الإظهار 1'),
      );
      await tapTarget(tester, word);
      await tester.pumpAndSettle();
      expect(
        testSemantics(tester, word).label,
        contains('; مخفي; مرات الإظهار 1'),
      );
      await tester.tapAt(const Offset(3, 450));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('top-bar')), findsNothing);
      expect(calls.last, false);
      expect(testRect(tester, word), before);
    },
  );
  testWidgets('settings previews both grey endpoints', (tester) async {
    tester.view.physicalSize = const Size(411, 914);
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
    await tester.tapAt(const Offset(3, 450));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('top-bar')), findsOneWidget);
    final word = WordTarget.key(const ValueKey('word-1'));
    final before = testRect(tester, word);
    await openMenuItem(tester, 'الإعدادات');
    var slider = tester.widget<Slider>(
      find.byKey(const ValueKey('visibility-slider')),
    );
    expect(slider.min, 0);
    expect(slider.max, 255);
    expect(slider.value, 79);
    for (final value in [128.0, 224.0]) {
      slider.onChanged!(255 - value);
      slider.onChangeEnd!(255 - value);
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(testRect(tester, word), before);
      final ink = await wordColor(tester, word);
      expect(
        ink,
        Color.fromARGB(255, value.toInt(), value.toInt(), value.toInt()),
      );
      for (final heading
          in find
              .byType(FlatInk)
              .evaluate()
              .where(
                (element) => (element.widget as FlatInk).child is CustomPaint,
              )) {
        expect((heading.widget as FlatInk).color, Colors.black);
      }
      await openMenuItem(tester, 'الإعدادات');
      slider = tester.widget<Slider>(
        find.byKey(const ValueKey('visibility-slider')),
      );
      expect(settings.greyLevel, value.toInt());
      expect(
        tester
            .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
            .value,
        255 - value,
      );
    }
  });
  for (final size in [const Size(411, 914), const Size(914, 411)]) {
    testWidgets('page numbers fit below ink within their own pages at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(pages: pages, store: MemoryRevealStore()),
        ),
      );
      await tester.pumpAndSettle();
      final spread = size.width > size.height;
      final controller = tester
          .widget<PageView>(find.byType(PageView))
          .controller!;
      for (final number in [1, 2, 47, 48, 50]) {
        controller.jumpToPage(
          spread
              ? (number <= 2
                    ? 0
                    : number == 50
                    ? 2
                    : 1)
              : pages.indexWhere((p) => p['page'] == number),
        );
        await tester.pumpAndSettle();
        final area = testRect(tester, find.byKey(ValueKey('page-$number')));
        final label = testRect(
          tester,
          find.byKey(ValueKey('page-number-$number')),
        );
        expect(label.center.dx, closeTo(area.center.dx, .01));
        expect(label.bottom, lessThanOrEqualTo(area.bottom));
        final page = pages.singleWhere((p) => p['page'] == number);
        final font = page['font'] as Map<String, dynamic>;
        for (final line in page['lines'] as List) {
          for (final w in line['words'] as List) {
            final target = WordTarget.key(ValueKey('word-${w['id']}'));
            final rect = testRect(tester, target);
            final text = testText(
              tester,
              testDescendant(of: target, matching: find.byType(Text)),
            );
            final inkHeight =
                ((font['yMax'] as num) - (font['yMin'] as num)) /
                (font['unitsPerEm'] as num) *
                text.style!.fontSize!;
            expect(
              rect.center.dy + inkHeight / 2 + 1,
              lessThanOrEqualTo(label.top),
            );
          }
        }
      }
    });
  }
}
