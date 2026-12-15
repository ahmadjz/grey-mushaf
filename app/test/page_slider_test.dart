import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/loaded_page_controller.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/page_slider.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/wird_planner.dart';

import 'flagged_pages_test.dart' show flaggedLabel;
import 'memory_reveal_store.dart';
import 'navigation_test.dart' show MemoryNavigation;
import 'reader_chrome_test.dart' show TestSettings;
import 'wird_screen_test.dart' show MemoryWird;
import 'word_target.dart';

const _label = 'الانتقال إلى صفحة';
const _retry = 'إعادة المحاولة';

class _FailingPageAssets extends CachingAssetBundle {
  final reads = <String, int>{};
  final _bytes = <String, ByteData>{};
  String? failure;
  String? held;
  final blocked = Completer<void>();
  final release = Completer<void>();

  Future<void> cache(String key) async =>
      _bytes[key] = await rootBundle.load(key);

  @override
  Future<ByteData> load(String key) async {
    reads.update(key, (n) => n + 1, ifAbsent: () => 1);
    if (key == failure) throw StateError('injected page load failure');
    final bytes = _bytes[key] ??= await rootBundle.load(key);
    if (key == held) {
      if (!blocked.isCompleted) blocked.complete();
      await release.future;
    }
    return bytes;
  }
}

class _FailingSave extends MemoryRevealStore {
  bool fail = true;

  @override
  Future<void> save(WordAction action) async {
    if (fail) throw StateError('injected save failure');
    await super.save(action);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const portrait = Size(411, 914);
  const landscape = Size(914, 411);
  final band = find.byKey(const ValueKey('page-slider-band'));
  final bar = find.byKey(const ValueKey('top-bar'));
  final ball = find.byKey(const ValueKey('toolbar-ball'));
  final barrier = find.byKey(const ValueKey('toolbar-barrier'));
  final view = find.byType(PageView);
  final capture = find.byKey(const ValueKey('page-slider-capture'));
  Finder slider() => find.bySemanticsLabel(_label);
  late List<Map<String, dynamic>> pages;
  late QuranWords flaggedWords;
  late QuranIndex index;
  late MemoryNavigation navigation;
  late GlobalKey<NavigatorState> navigator;

  setUpAll(() async {
    index = await QuranIndex.load(rootBundle);
    pages = (await loadPages())
        .where((page) => [1, 2, 3, 213, 381, 382, 604].contains(page['page']))
        .toList();
    flaggedWords = QuranWords([
      for (final page in pages) ...QuranWords.page(page),
    ]);
  });

  Future<void> open(
    WidgetTester t, {
    Size size = portrait,
    int page = 1,
    bool hasIndex = true,
    TestSettings? settings,
    MemoryRevealStore? store,
    MushafBundle? bundle,
    MemoryWird? wird,
    EdgeInsets nativeInsets = EdgeInsets.zero,
    FakeViewPadding viewPadding = const FakeViewPadding(),
    FakeViewPadding gestureInsets = const FakeViewPadding(),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.view.viewPadding = viewPadding;
    t.view.systemGestureInsets = gestureInsets;
    addTearDown(t.view.reset);
    const channel = MethodChannel('tech.ahmadjz.greymushaf/reader');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method != 'getInsets') return null;
      return {
        'left': nativeInsets.left,
        'right': nativeInsets.right,
        'bottom': nativeInsets.bottom,
      };
    });
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    navigation = MemoryNavigation(lastPage: page);
    navigator = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('page-slider-capture'),
        child: MaterialApp(
          navigatorKey: navigator,
          home: Reader(
            pages: bundle?.pages ?? pages,
            bundle: bundle,
            store: store ?? MemoryRevealStore(),
            index: hasIndex ? index : null,
            navigation: navigation,
            settings: settings,
            wird: wird,
            loadWird: () async => flaggedWords,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> show(WidgetTester t) async {
    final viewport = t.getRect(view);
    await t.tapAt(Offset(viewport.left + 3, viewport.center.dy));
    await t.pumpAndSettle();
    expect(bar, findsOneWidget);
    expect(band, findsOneWidget);
  }

  String value(WidgetTester t) =>
      t.getSemantics(slider()).getSemanticsData().value;

  Offset track(WidgetTester t, int page) {
    final rect = t.getRect(band);
    return Offset(
      rect.right - 7 - (rect.width - 14) * (page - 1) / 603,
      rect.center.dy,
    );
  }

  Future<TestGesture> preview(
    WidgetTester t,
    int page, {
    int from = 150,
  }) async {
    final drag = await t.startGesture(track(t, from));
    await drag.moveTo(track(t, page));
    await t.pump();
    return drag;
  }

  void adjust(WidgetTester t, SemanticsAction action) {
    final node = t.getSemantics(slider());
    node.owner!.performAction(node.id, action);
  }

  LoadedPageController loadedController(WidgetTester t) =>
      t.widget<PageView>(view).controller! as LoadedPageController;

  Future<void> finishLoad(
    WidgetTester t,
    Future<void> Function() trigger,
  ) async {
    final controller = loadedController(t);
    await t.runAsync(() async {
      await trigger();
      await controller.pending;
    });
    await t.pumpAndSettle();
  }

  Future<MushafBundle> heldJumpBundle(
    WidgetTester t,
    _FailingPageAssets assets,
  ) async => (await t.runAsync(() async {
    final bundle = await MushafBundle.open(assets: assets, near: 382);
    await bundle.loadNear(383);
    await bundle.loadNear(3);
    await bundle.loadNear(1);
    // Keep the fonts and bytes cached while leaving the destination unloaded.
    assets.held = 'assets/mushaf/382.json';
    return bundle;
  }))!;

  Finder thumb() => find.descendant(
    of: band,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
    ),
  );

  testWidgets('short landscape paints the preview over the top bar', (t) async {
    await open(
      t,
      size: const Size(700, 175),
      settings: TestSettings()..arrowSize = 96,
    );
    await t.tapAt(const Offset(3, 20));
    await t.pumpAndSettle();
    expect(bar, findsOneWidget);
    final drag = await preview(t, 382);
    final label = find.textContaining(RegExp(r'^صفحة \d+ - سورة '));
    final rect = t.getRect(label);
    const screen = Rect.fromLTWH(0, 0, 700, 175);
    expect(screen.contains(rect.topLeft), isTrue);
    expect(screen.contains(rect.bottomRight), isTrue);

    Future<Uint8List> pixels() async => (await t.runAsync(() async {
      final boundary = t.renderObject<RenderRepaintBoundary>(capture);
      final image = await (boundary.debugLayer! as OffsetLayer).toImage(rect);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!.buffer.asUint8List();
      image.dispose();
      return bytes;
    }))!;

    final shown = await pixels();
    await drag.cancel();
    await t.pump();
    expect(listEquals(shown, await pixels()), isFalse);
  });

  testWidgets('painted thumb centre reads the same page at both ends', (
    t,
  ) async {
    await open(t);
    await show(t);
    final first = t.getCenter(thumb());
    final drag = await t.startGesture(track(t, 150));
    await drag.moveTo(first);
    await t.pump();
    expect(find.text('صفحة 1 - سورة الفاتحة'), findsOneWidget);
    await drag.moveTo(t.getRect(band).centerLeft - const Offset(1, 0));
    await drag.up();
    await t.pumpAndSettle();
    final last = t.getCenter(thumb());
    final reverse = await t.startGesture(track(t, 150));
    await reverse.moveTo(last);
    await t.pump();
    expect(find.text('صفحة 604 - سورة الإخلاص'), findsOneWidget);
    await reverse.cancel();
    await t.pump();
  });

  testWidgets('consecutive keys and semantics act before a rebuild', (t) async {
    await open(t);
    await show(t);
    final drag = await preview(t, 1);
    await drag.cancel();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(navigation.lastPages, [2, 3]);
    adjust(t, SemanticsAction.decrease);
    adjust(t, SemanticsAction.decrease);
    await t.pumpAndSettle();
    expect(navigation.lastPages, [2, 3, 2, 1]);
  });

  testWidgets('adjustments build on an outstanding load target', (t) async {
    final assets = _FailingPageAssets();
    final bundle = await heldJumpBundle(t, assets);
    await open(t, bundle: bundle);
    await show(t);
    expect(bundle.loadedNumbers, isNot(contains(382)));
    final drag = await preview(t, 382);
    await drag.up();
    await t.pumpAndSettle();
    expect(assets.blocked.isCompleted, isTrue);
    expect(t.getCenter(thumb()).dx, closeTo(track(t, 382).dx, .01));
    expect(value(t), 'صفحة 382 - سورة النمل');
    expect(navigation.lastPages, isEmpty);

    await t.pump(const Duration(seconds: 10));
    expect(band, findsNothing);
    await show(t);
    expect(value(t), 'صفحة 382 - سورة النمل');

    adjust(t, SemanticsAction.increase);
    await t.pumpAndSettle();
    expect(t.getCenter(thumb()).dx, closeTo(track(t, 383).dx, .01));
    expect(value(t), startsWith('صفحة 383 '));
    expect(navigation.lastPages, isEmpty);
    final controller = loadedController(t);
    assets.release.complete();
    await controller.pending;
    await t.pumpAndSettle();
    expect(navigation.lastPages, [383]);
  });

  testWidgets(
    'a slider jump and the next swipe can finish while a farther page loads',
    (t) async {
      final assets = _FailingPageAssets();
      final bundle = await heldJumpBundle(t, assets);
      assets.held = 'assets/mushaf/380.json';
      await open(t, bundle: bundle);
      await show(t);
      final drag = await preview(t, 382);
      await drag.up();
      await t.pumpAndSettle();
      final neighbourBlocked = assets.blocked.isCompleted;
      final pageWhileNeighbourIsLoading = navigation.lastPage;
      await t.dragFrom(t.getCenter(view), const Offset(350, 0));
      await t.pumpAndSettle();
      final pageAfterSwipe = navigation.lastPage;
      assets.release.complete();
      await loadedController(t).pending;
      await t.pumpAndSettle();
      expect(neighbourBlocked, isTrue);
      expect(pageWhileNeighbourIsLoading, 382);
      expect(pageAfterSwipe, 383);
    },
  );

  testWidgets('a slow Wird jump cannot shade a newer slider selection', (
    t,
  ) async {
    final assets = _FailingPageAssets();
    final bundle = await heldJumpBundle(t, assets);
    final wird = MemoryWird()
      ..plans.add({
        'kind': 'hifz',
        'data': {
          'ranges': [
            [382, 382],
          ],
          'unit': 'page',
          'recent': 10,
          'days': 5,
        },
      });
    addTearDown(wird.changes.close);
    await open(t, bundle: bundle, wird: wird);
    await show(t);
    await openMenuItem(t, 'الورد');
    await t.tap(find.byKey(const ValueKey('hifz-reference')));
    await t.pumpAndSettle();
    expect(assets.blocked.isCompleted, isTrue);
    final controller = loadedController(t);
    final oldJump = controller.pending;
    final drag = await preview(t, 2);
    await drag.up();
    await t.pumpAndSettle();
    expect(navigation.lastPages, [2]);
    assets.release.complete();
    await oldJump;
    await t.pumpAndSettle();
    final paint = t.widget<CustomPaint>(
      find.byKey(const ValueKey('ayah-shade-2')),
    );
    expect((paint.painter! as AyahShadePainter).range!.value, isNull);
    expect(navigation.lastPages, [2]);
  });

  for (final rotate in [false, true]) {
    testWidgets(
      'a held slider jump is superseded by ${rotate ? 'rotation' : 'a swipe'}',
      (t) async {
        final assets = _FailingPageAssets();
        final bundle = await heldJumpBundle(t, assets);
        await open(t, bundle: bundle);
        await show(t);
        final drag = await preview(t, 382);
        await drag.up();
        await t.pumpAndSettle();
        expect(assets.blocked.isCompleted, isTrue);
        final oldJump = loadedController(t).pending;

        if (rotate) {
          t.view.physicalSize = landscape;
        } else {
          await t.dragFrom(t.getCenter(view), const Offset(300, 0));
        }
        await t.pumpAndSettle();
        final selected = rotate ? 1 : 2;
        expect(navigation.lastPage, selected);
        adjust(t, SemanticsAction.increase);
        await t.pumpAndSettle();
        final stayedOnVisibleWindow = navigation.lastPage;
        assets.release.complete();
        await oldJump;
        await loadedController(t).pending;
        await t.pumpAndSettle();
        expect(stayedOnVisibleWindow, selected + 1);
        expect(navigation.lastPage, selected + 1);
      },
    );
  }

  testWidgets(
    'exact selection follows swipes, same-spread jumps and rotation',
    (t) async {
      await open(t, size: landscape, page: 213);
      final viewport = t.getRect(view);
      await show(t);
      expect(t.getRect(view), viewport);
      expect(value(t), 'صفحة 213 - سورة يونس');
      await t.dragFrom(viewport.center, const Offset(620, 0));
      await t.pumpAndSettle();
      expect(navigation.lastPage, 381);
      expect(value(t), startsWith('صفحة 381 '));

      final drag = await preview(t, 382);
      expect(find.text('صفحة 382 - سورة النمل'), findsOneWidget);
      expect(navigation.lastPages, [381]);
      await drag.up();
      await t.pumpAndSettle();
      expect(value(t), 'صفحة 382 - سورة النمل');
      expect(navigation.lastPages, [381, 382]);

      t.view.physicalSize = portrait;
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('page-382')), findsOneWidget);
      expect(value(t), 'صفحة 382 - سورة النمل');
    },
  );

  testWidgets('endpoint and labels preview with one primary pointer', (
    t,
  ) async {
    await open(t);
    expect(band, findsNothing);
    await show(t);
    final drag = await preview(t, 213);
    expect(find.text('صفحة 213 - سورة يونس'), findsOneWidget);
    expect(navigation.lastPages, isEmpty);
    final second = await t.startGesture(track(t, 50));
    await second.moveTo(track(t, 382));
    await second.up();
    await t.pump();
    expect(find.text('صفحة 213 - سورة يونس'), findsOneWidget);
    final left = track(t, 604);
    await drag.moveTo(left - const Offset(1, 0));
    await t.pump();
    expect(find.text('صفحة 604 - سورة الإخلاص'), findsOneWidget);
    await drag.up();
    await t.pumpAndSettle();
    expect(navigation.lastPages, [604]);
    expect(value(t), 'صفحة 604 - سورة الإخلاص');

    final cancelled = await preview(t, 1, from: 213);
    expect(find.text('صفحة 1 - سورة الفاتحة'), findsOneWidget);
    await cancelled.cancel();
    await t.pump();
    expect(navigation.lastPages, [604]);
    expect(find.textContaining('صفحة 1 - '), findsNothing);
    expect(value(t), 'صفحة 604 - سورة الإخلاص');
  });

  testWidgets('tap at 9 s does not reset expiry and held tap defers it', (
    t,
  ) async {
    await open(t, hasIndex: false);
    await show(t);
    expect(value(t), 'صفحة 1');
    await t.pump(const Duration(seconds: 9));
    await t.tapAt(track(t, 213));
    await t.pump(const Duration(seconds: 1));
    expect(band, findsNothing);
    expect(bar, findsNothing);
    expect(navigation.lastPages, isEmpty);

    await show(t);
    await t.pump(const Duration(seconds: 9));
    final held = await t.startGesture(track(t, 213));
    await held.moveBy(const Offset(2, 0));
    await t.pump(const Duration(seconds: 2));
    expect(band, findsOneWidget);
    expect(find.text('صفحة 213'), findsNothing);
    await held.up();
    await t.pump();
    expect(band, findsNothing);
    expect(navigation.lastPages, isEmpty);
  });

  for (final cancel in [false, true]) {
    testWidgets('a long drag resets the timer on ${cancel ? 'cancel' : 'up'}', (
      t,
    ) async {
      await open(t, hasIndex: false);
      await show(t);
      final drag = await preview(t, 382);
      await t.pump(const Duration(seconds: 12));
      expect(find.text('صفحة 382'), findsOneWidget);
      expect(navigation.lastPages, isEmpty);
      if (cancel) {
        await drag.cancel();
      } else {
        await drag.up();
      }
      await t.pump();
      await t.pump(const Duration(seconds: 9));
      expect(band, findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      expect(band, findsNothing);
      expect(navigation.lastPages, cancel ? isEmpty : [382]);
    });
  }

  testWidgets('strip cancels a held drag and blocks keys and semantics', (
    t,
  ) async {
    await open(t);
    await show(t);
    final drag = await preview(t, 382);
    final priorNode = t.getSemantics(slider());
    final semanticsOwner = priorNode.owner!;
    await t.tapAt(t.getCenter(ball) - const Offset(8, 0));
    await t.pumpAndSettle();
    expect(barrier, findsOneWidget);
    expect(find.semantics.byLabel(_label).evaluate(), isEmpty);
    expect(find.text('صفحة 382 - سورة النمل'), findsNothing);
    semanticsOwner.performAction(priorNode.id, SemanticsAction.increase);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await drag.up();
    await t.pumpAndSettle();
    expect(navigation.lastPages, isEmpty);
    await t.tapAt(const Offset(3, 340));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 10));
    expect(band, findsNothing);
  });

  testWidgets('route, foreground loss, rotation and disposal interrupt drags', (
    t,
  ) async {
    await open(t);
    await show(t);

    Future<void> interrupted(Future<void> Function() interrupt) async {
      final drag = await preview(t, 382);
      await interrupt();
      await drag.up();
      await t.pumpAndSettle();
      expect(find.text('صفحة 382 - سورة النمل'), findsNothing);
      expect(navigation.lastPages, isEmpty);
    }

    await interrupted(() async {
      unawaited(
        navigator.currentState!.push<void>(
          MaterialPageRoute(
            builder: (_) => const Scaffold(body: Text('Route')),
          ),
        ),
      );
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pumpAndSettle();
    });
    await interrupted(() async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    await interrupted(() async {
      t.view.physicalSize = landscape;
      await t.pumpAndSettle();
    });
    await interrupted(() async {
      // A second pointer can hide the bars by tapping blank paper.
      await t.tapAt(const Offset(3, 190));
      await t.pumpAndSettle();
      expect(band, findsNothing);
    });
    await show(t);
    await t.pump(const Duration(seconds: 10));
    expect(band, findsNothing);
  });

  testWidgets(
    'focused keys and semantics adjust one exact page within bounds',
    (t) async {
      await open(t, size: landscape, page: 1);
      await show(t);
      final drag = await preview(t, 1);
      await drag.up();
      await t.pumpAndSettle();
      expect(value(t), startsWith('صفحة 1 '));
      expect(
        t
            .getSemantics(slider())
            .getSemanticsData()
            .hasAction(SemanticsAction.decrease),
        isFalse,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
      expect(navigation.lastPages, [2]);
      adjust(t, SemanticsAction.decrease);
      await t.pumpAndSettle();
      expect(navigation.lastPages, [2, 1]);

      final end = await preview(t, 604);
      await end.up();
      await t.pumpAndSettle();
      expect(
        t
            .getSemantics(slider())
            .getSemanticsData()
            .hasAction(SemanticsAction.increase),
        isFalse,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
      expect(navigation.lastPages, [2, 1, 604]);
    },
  );

  for (final enterFlagged in [false, true]) {
    testWidgets(
      'load Retry keeps exact page after rotation and flagged=$enterFlagged',
      (t) async {
        final assets = _FailingPageAssets();
        final bundle = (await t.runAsync(
          () => MushafBundle.open(assets: assets, near: 3),
        ))!;
        final words =
            (bundle.pages[2]['lines'] as List).firstWhere(
                  (line) => line['type'] == 'ayah',
                )['words']
                as List;
        final memory = MemoryRevealStore()
          ..states[wordKey(words.first['location'] as String)] = (
            black: true,
            count: 1,
          );
        await open(
          t,
          size: landscape,
          bundle: bundle,
          store: memory,
          settings: TestSettings()..arrowSize = 96,
        );
        await show(t);
        const pageAsset = 'assets/mushaf/382.json';
        assets.failure = pageAsset;
        const font = 'assets/mushaf/p382.ttf';
        expect(assets.reads[pageAsset], isNull);
        expect(assets.reads[font], isNull);
        final drag = await preview(t, 382);
        expect(value(t), 'صفحة 382 - سورة النمل');
        expect(assets.reads[pageAsset], isNull);
        expect(assets.reads[font], isNull);
        await finishLoad(t, drag.up);
        expect(assets.reads[pageAsset], 1);
        expect(assets.reads[font], 1);
        expect(find.text('تعذر تحميل الصفحة'), findsOneWidget);
        expect(navigation.lastPages, isEmpty);

        await finishLoad(
          t,
          () => t.tap(find.byKey(const ValueKey('arrow-next'))),
        );
        expect(navigation.lastPage, 3);
        t.view.physicalSize = const Size(320, 700);
        await t.pumpAndSettle();
        if (enterFlagged) {
          await openMenuItem(t, flaggedLabel);
          expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
        }
        await t.runAsync(() => assets.cache(pageAsset));
        assets.failure = null;
        final retry = find.text(_retry);
        expect(retry.hitTestable(), findsOneWidget);
        // The failed window has read all its bytes. The retry can finish on the
        // test clock, including the direct load that exits flagged mode.
        await t.tap(retry);
        await t.pumpAndSettle();
        expect(navigation.lastPage, 382);
        expect(value(t), 'صفحة 382 - سورة النمل');
        expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
      },
    );
  }

  testWidgets('Retry for a flagged turn stays in the same flagged session', (
    t,
  ) async {
    final assets = _FailingPageAssets();
    final bundle = (await t.runAsync(() => MushafBundle.open(assets: assets)))!;
    await t.runAsync(() => bundle.loadNear(1, extraPages: [213, 214]));
    final memory = MemoryRevealStore();
    for (final page in [1, 213, 382]) {
      final word = flaggedWords.words[flaggedWords.pageFirst[page]!];
      memory.states[wordKey(word.location)] = (black: true, count: 1);
    }
    await open(t, size: landscape, bundle: bundle, store: memory);
    await show(t);
    await openMenuItem(t, flaggedLabel);
    final flagged = find.byKey(const ValueKey('exit-flagged'));
    expect(flagged, findsOneWidget);
    expect(value(t), 'صفحة 1 - سورة الفاتحة');

    const pageAsset = 'assets/mushaf/382.json';
    assets.failure = pageAsset;
    final controller = loadedController(t);
    await finishLoad(t, () async => controller.jumpToPage(2));
    expect(find.text('تعذر تحميل الصفحة'), findsOneWidget);
    t.view.physicalSize = portrait;
    await t.pumpAndSettle();
    await t.runAsync(() => assets.cache(pageAsset));
    assets.failure = null;
    await t.tap(find.text(_retry));
    await t.pumpAndSettle();
    await loadedController(t).pending;
    expect(flagged, findsOneWidget);
    expect(value(t), 'صفحة 382 - سورة النمل');
    expect(navigation.lastPages, isEmpty);
  });

  testWidgets('a slider jump closes the flagged reader session', (t) async {
    final memory = MemoryRevealStore()
      ..states[wordKey('1:1:1')] = (black: true, count: 1);
    await open(t, store: memory);
    await show(t);
    await openMenuItem(t, flaggedLabel);
    expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
    final drag = await preview(t, 213);
    await drag.up();
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
    expect(navigation.lastPage, 213);
  });

  testWidgets('words just outside the slider still mark and re-grey', (
    t,
  ) async {
    final memory = MemoryRevealStore();
    await open(t, store: memory);
    final word = testRect(t, const WordTarget(1)).center;
    t.view.systemGestureInsets = FakeViewPadding(
      right: portrait.width - word.dx + 2,
      bottom: portrait.height - word.dy - 32,
    );
    await t.pumpAndSettle();
    await show(t);
    final rect = t.getRect(band);
    expect(rect.right, closeTo(word.dx - 2, .01));
    expect(rect.center.dy, closeTo(word.dy, .01));

    final key = wordKey('1:1:1');
    await t.longPressAt(word);
    await t.pumpAndSettle();
    expect(memory.state(key).black, isTrue);
    await t.tapAt(word);
    await t.pumpAndSettle();
    expect(memory.state(key).black, isFalse);
    expect(band, findsOneWidget);
  });

  testWidgets(
    'fixed band fits below flagged label and yields to moved arrows',
    (t) async {
      final memory = MemoryRevealStore()
        ..states[wordKey('1:1:1')] = (black: true, count: 1);
      final settings = TestSettings()..arrowSize = 96;
      settings.arrowSpots['landscape-next'] = const Offset(.2, .6);
      await open(
        t,
        size: const Size(700, 175),
        store: memory,
        settings: settings,
      );
      await show(t);
      final arrow = find.byKey(const ValueKey('arrow-next'));
      expect(t.getRect(band).overlaps(t.getRect(arrow)), isTrue);
      expect(arrow.hitTestable(), findsOneWidget);
      await openMenuItem(t, flaggedLabel);
      final flagged = find.byKey(const ValueKey('exit-flagged'));
      expect(
        t.getRect(band).top,
        greaterThanOrEqualTo(t.getRect(flagged).bottom),
      );
      expect(settings.arrowSpots['landscape-next'], const Offset(.2, .6));
    },
  );

  testWidgets('a moved arrow over the thumb leaves the track usable', (
    t,
  ) async {
    final settings = TestSettings()..arrowSize = 96;
    settings.arrowSpots['portrait-next'] = const Offset(1, 786 / 914);
    await open(t, settings: settings);
    await show(t);
    final arrow = find.byKey(const ValueKey('arrow-next'));
    final covered = t.getCenter(thumb());
    expect(t.getRect(arrow).contains(covered), isTrue);
    await t.tapAt(covered);
    await t.pumpAndSettle();
    expect(navigation.lastPages, [2]);

    final start = t.getRect(band).center;
    final drag = await t.startGesture(start);
    await drag.moveBy(const Offset(-2, 0));
    await t.pump();
    expect(find.textContaining(RegExp(r'^صفحة \d+ - سورة ')), findsNothing);
    final destination = track(t, 382);
    await drag.moveTo(destination);
    await t.pump();
    expect(t.getCenter(thumb()).dx, closeTo(destination.dx, .01));
    expect(find.text('صفحة 382 - سورة النمل'), findsOneWidget);
    await drag.up();
    await t.pumpAndSettle();
    expect(navigation.lastPages, [2, 382]);
  });

  testWidgets(
    'compact flagged reader gives a wrapped Retry the available space',
    (t) async {
      final store = _FailingSave()
        ..states[wordKey('1:1:1')] = (black: true, count: 1);
      await open(
        t,
        store: store,
        settings: TestSettings()
          ..arrowsShown = false
          ..arrowSize = 96,
      );
      await show(t);
      await openMenuItem(t, flaggedLabel);
      final flagged = find.byKey(const ValueKey('exit-flagged'));
      expect(flagged, findsOneWidget);
      await t.longPressAt(testRect(t, const WordTarget(2)).center);
      await t.pumpAndSettle();
      expect(find.text('تعذر الحفظ'), findsOneWidget);

      t.view.physicalSize = const Size(320, 175);
      await t.pumpAndSettle();
      final retry = find.text(_retry);
      expect(retry.hitTestable(), findsOneWidget);
      expect(t.getSize(find.byType(SnackBar)).height, greaterThan(55));
      expect(flagged, findsOneWidget);
      expect(band, findsNothing);
      expect(slider(), findsNothing);

      store.fail = false;
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(retry, findsNothing);
      expect(band.hitTestable(), findsOneWidget);
      final drag = await preview(t, 213);
      expect(find.text('صفحة 213 - سورة يونس'), findsOneWidget);
      await drag.cancel();
      await t.pumpAndSettle();
    },
  );

  for (final (dark, blackWhite) in [
    (false, false),
    (true, false),
    (false, true),
  ]) {
    testWidgets(
      'reader palette is used for dark=$dark blackWhite=$blackWhite',
      (t) async {
        await open(
          t,
          settings: TestSettings()
            ..darkMode = dark
            ..blackWhite = blackWhite,
        );
        await show(t);
        final widget = t.widget<PageSlider>(find.byType(PageSlider));
        expect(widget.foreground, dark ? Colors.white : Colors.black);
        expect(widget.surface, dark ? const Color(0xFF181818) : Colors.white);
      },
    );
  }

  for (final size in [null, 44.0, 96.0]) {
    testWidgets('safe narrow slider and save Retry with arrow size $size', (
      t,
    ) async {
      final settings = TestSettings()
        ..arrowsShown = size != null
        ..arrowSize = size ?? 96;
      final store = _FailingSave();
      await open(
        t,
        size: const Size(320, 700),
        store: store,
        settings: settings,
        nativeInsets: const EdgeInsets.only(left: 12, bottom: 8),
        viewPadding: const FakeViewPadding(right: 20, bottom: 12),
        gestureInsets: const FakeViewPadding(left: 16, bottom: 24),
      );
      await show(t);
      final rect = t.getRect(band);
      expect(rect.left, 16);
      expect(rect.right, 300);
      expect(rect.height, 48);
      final expectedBottom = 700 - (size == null ? 24 : 8 + size) - 8;
      expect(rect.bottom, expectedBottom);

      final word = testRect(t, const WordTarget(1)).center;
      await t.longPressAt(word);
      await t.pumpAndSettle();
      expect(find.text('تعذر الحفظ'), findsOneWidget);
      final retry = find.text(_retry);
      expect(retry.hitTestable(), findsOneWidget);
      expect(t.getRect(retry).center.dy, greaterThan(700 - 170));
      expect(band.hitTestable(), findsOneWidget);
      final drag = await t.startGesture(t.getRect(band).center);
      await drag.moveTo(track(t, 213));
      await t.pump();
      expect(find.text('صفحة 213 - سورة يونس'), findsOneWidget);
      await drag.up();
      await t.pumpAndSettle();
      expect(navigation.lastPage, 213);
      store.fail = false;
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(retry, findsNothing);
      expect(t.getRect(band), rect);
      expect(t.takeException(), isNull);
    });
  }
}
