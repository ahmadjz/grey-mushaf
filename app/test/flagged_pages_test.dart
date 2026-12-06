import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/loaded_page_controller.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mushaf_index.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/word_marks.dart';

import 'black_white_test.dart' show BlackWhiteSettings;
import 'memory_reveal_store.dart';
import 'marks_test.dart' show MemoryToolbar;
import 'navigation_test.dart' show MemoryNavigation;
import 'wird_screen_test.dart' show MemoryWird;
import 'word_target.dart';

const flaggedLabel = 'صفحات الكلمات المعلّمة';

Future<void> settleFlagged(WidgetTester t) async {
  await t.pump();
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await t.pump();
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await t.pumpAndSettle();
  if (find.byType(PageView).evaluate().isEmpty) return;
  final controller = t.widget<PageView>(find.byType(PageView)).controller;
  if (controller is LoadedPageController) {
    await t.runAsync(() => controller.pending);
  }
  // Asset loads triggered by scroll completion run outside fake time.
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await t.pumpAndSettle();
}

Future<void> readerMenu(WidgetTester t, String label) async {
  if (find.byTooltip('القائمة').evaluate().isEmpty) {
    await t.tapAt(const Offset(3, 350));
    await t.pumpAndSettle();
  }
  await t.tap(find.byTooltip('القائمة'));
  await t.pumpAndSettle();
  expect(find.text(label), findsWidgets);
  await t.tap(find.text(label).last);
  await settleFlagged(t);
}

class HeldPageAssets extends CachingAssetBundle {
  String? held;
  final release = Completer<void>();

  @override
  Future<ByteData> load(String key) async {
    if (key == held) await release.future;
    return rootBundle.load(key);
  }
}

class HeldFlagStore extends MemoryRevealStore {
  HeldFlagStore(this.fail);
  final bool fail;
  final release = Completer<void>();

  Future<void> wait() async {
    if (fail) throw StateError('injected save failure');
    await release.future;
  }

  @override
  Future<void> save(WordAction action) async {
    await wait();
    await super.save(action);
  }

  @override
  Future<void> saveMark(MarkAction action) async {
    await wait();
    await super.saveMark(action);
  }
}

void main() {
  late QuranWords quran;
  late QuranIndex index;
  late SearchIndex search;
  late MushafBundle bundle;
  late MemoryRevealStore store;
  late MemoryNavigation navigation;
  late MemoryWird wird;

  setUpAll(() async {
    quran = QuranWords.fromCompact(
      jsonDecode(await rootBundle.loadString('assets/index/planner.json'))
          as List,
    );
    index = await QuranIndex.load(rootBundle);
    search = (await SearchIndex.load(rootBundle))!;
  });

  String key(int page) => wordKey(quran.words[quran.pageFirst[page]!].location);
  void reveal(int page) => store.states[key(page)] = (black: true, count: 1);
  void mark(int page) => store.wordMarks[key(page)] = (
    line: (style: MarkStyle.singleLine, color: MarkColor.red),
    shape: null,
  );
  void shown(int page) {
    expect(find.byKey(ValueKey('page-$page')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  }

  void header(WidgetTester t, int page) {
    final place = index.place(page);
    final bar = find.byKey(const ValueKey('top-bar'));
    expect(
      find.descendant(
        of: bar,
        matching: find.text(surahNames[place.surah - 1]),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: bar,
        matching: find.text(
          'صفحة ${arabicDigits(page)}، جزء ${arabicDigits(place.juz)}',
        ),
      ),
      findsOneWidget,
    );
  }

  Future<void> open(
    WidgetTester t, {
    int page = 1,
    bool edges = false,
    MemoryRevealStore? memory,
    ToolbarPrefs? tools,
    AssetBundle? assets,
  }) async {
    t.view.physicalSize = const Size(411, 914);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    store = memory ?? MemoryRevealStore();
    navigation = MemoryNavigation(lastPage: page);
    wird = MemoryWird();
    addTearDown(wird.changes.close);
    bundle = (await t.runAsync(
      () => MushafBundle.open(near: page, assets: assets),
    ))!;
    await t.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: store,
          toolbarSettings: tools == null ? null : MemoryToolbar(tools),
          navigation: navigation,
          settings: BlackWhiteSettings()..pageEdges = edges,
          index: index,
          loadSearch: () async => search,
          loadWird: () async => quran,
          wird: wird,
        ),
      ),
    );
    await settleFlagged(t);
  }

  Future<void> enter(WidgetTester t) => readerMenu(t, flaggedLabel);
  Future<void> exit(WidgetTester t) async {
    await t.tap(find.byKey(const ValueKey('exit-flagged')));
    await settleFlagged(t);
  }

  Future<void> next(WidgetTester t) async {
    await t.tap(find.byKey(const ValueKey('arrow-next')));
    await settleFlagged(t);
  }

  testWidgets(
    'only current reveals and line/shape marks qualify, not edge display',
    (t) async {
      await open(t, edges: true);
      reveal(50);
      mark(300);
      store.wordMarks[key(400)] = (
        line: null,
        shape: (style: MarkStyle.circle, color: MarkColor.blue),
      );
      store.wordMarks[key(2)] = noMarks;
      store.states[key(3)] = (black: false, count: 9);
      await enter(t);
      shown(50);
      expect(
        t
            .widget<PageView>(find.byType(PageView))
            .childrenDelegate
            .estimatedChildCount,
        3,
      );
      await next(t);
      shown(300);
      await next(t);
      shown(400);
    },
  );

  testWidgets('empty mode explains in Arabic and stays in normal reading', (
    t,
  ) async {
    await open(t, page: 50, edges: true);
    await enter(t);
    expect(find.text('لا توجد صفحات بكلمات معلّمة'), findsOneWidget);
    expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
    shown(50);
  });

  testWidgets(
    'sparse arrows, keyboard and swipes cross gaps without placeholders; lastPage stays at entry',
    (t) async {
      await open(t, page: 22);
      for (final p in [50, 300, 604]) {
        reveal(p);
      }
      await enter(t);
      shown(50);
      await next(t);
      shown(300);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settleFlagged(t);
      shown(604);
      await next(t);
      shown(604);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settleFlagged(t);
      shown(300);
      await t.fling(find.byType(PageView), const Offset(-400, 0), 1200);
      await settleFlagged(t);
      shown(50);
      expect(navigation.lastPage, 22);
      expect(navigation.lastPages, isEmpty);
      // The label/exit remain available with normal chrome hidden.
      if (find.byTooltip('القائمة').evaluate().isNotEmpty) {
        await t.tapAt(const Offset(3, 350));
        await t.pumpAndSettle();
      }
      expect(find.text(flaggedLabel), findsOneWidget);
      await exit(t);
      shown(22);
      expect(navigation.lastPage, 22);
    },
  );

  testWidgets(
    'landscape uses real pairs and rotation removes unflagged partners',
    (t) async {
      await open(t, page: 22);
      reveal(50);
      reveal(300);
      await enter(t);
      t.view.physicalSize = const Size(914, 411);
      await settleFlagged(t);
      shown(49);
      shown(50);
      expect(
        t.getCenter(find.byKey(const ValueKey('page-49'))).dx,
        greaterThan(t.getCenter(find.byKey(const ValueKey('page-50'))).dx),
      );
      await next(t);
      shown(299);
      shown(300);
      t.view.physicalSize = const Size(411, 914);
      await settleFlagged(t);
      shown(300);
      expect(find.byKey(const ValueKey('page-299')), findsNothing);
      await exit(t);
      shown(22);
    },
  );

  testWidgets('membership stays fixed after editing and refreshes next open', (
    t,
  ) async {
    await open(t);
    reveal(50);
    reveal(300);
    await enter(t);
    final word =
        ((bundle.pages[49]['lines'] as List)
                    .expand((l) => l['words'] as List)
                    .first
                as Map)['id']
            as int;
    await tapTarget(t, WordTarget(word));
    await t.pumpAndSettle();
    expect(store.state(key(50)).black, isFalse);
    await next(t);
    shown(300);
    await t.tap(find.byKey(const ValueKey('arrow-previous')));
    await settleFlagged(t);
    shown(50);
    await longPressTarget(t, WordTarget(word));
    await t.pumpAndSettle();
    expect(store.state(key(50)).black, isTrue);
    await tapTarget(t, WordTarget(word));
    await t.pumpAndSettle();
    await exit(t);
    await enter(t);
    shown(300);
    expect(
      t
          .widget<PageView>(find.byType(PageView))
          .childrenDelegate
          .estimatedChildCount,
      1,
    );
  });

  for (final landscape in [false, true]) {
    testWidgets('flagged label reserves page space landscape=$landscape', (
      t,
    ) async {
      await open(t, page: 300);
      mark(300);
      if (landscape) {
        t.view.physicalSize = const Size(914, 411);
        await settleFlagged(t);
      }
      await enter(t);
      for (final bars in [true, false, true]) {
        if (find.byKey(const ValueKey('top-bar')).evaluate().isNotEmpty !=
            bars) {
          await t.tapAt(const Offset(3, 350));
          await t.pumpAndSettle();
        }
        final label = t.getRect(find.byKey(const ValueKey('exit-flagged')));
        final page = t.getRect(find.byKey(const ValueKey('page-300')));
        expect(label.overlaps(page), isFalse);
        expect(label.bottom, lessThanOrEqualTo(page.top));
      }
    });
  }

  for (final page in [1, 604]) {
    testWidgets('landscape edge flag $page keeps its real pair', (t) async {
      await open(t);
      reveal(page);
      t.view.physicalSize = const Size(914, 411);
      await settleFlagged(t);
      await enter(t);
      shown(page == 1 ? 1 : 603);
      shown(page == 1 ? 2 : 604);
      expect(
        t
            .widget<PageView>(find.byType(PageView))
            .childrenDelegate
            .estimatedChildCount,
        1,
      );
    });
  }

  for (final fail in [false, true]) {
    for (final marksOnly in [false, true]) {
      testWidgets(
        'opening includes projected flag failed=$fail marks=$marksOnly',
        (t) async {
          final memory = HeldFlagStore(fail);
          addTearDown(() {
            if (!memory.release.isCompleted) memory.release.complete();
          });
          await open(
            t,
            page: 22,
            memory: memory,
            tools: marksOnly
                ? const ToolbarPrefs(tools: [MarkTool.singleLine])
                : null,
          );
          final word =
              ((bundle.pages[21]['lines'] as List)
                          .expand((l) => l['words'] as List)
                          .first
                      as Map)['id']
                  as int;
          await longPressTarget(t, WordTarget(word));
          await t.pumpAndSettle();
          expect(store.state(key(22)).black, isFalse);
          expect(store.marks(key(22)).isEmpty, isTrue);
          await enter(t);
          expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
          shown(22);
        },
      );
    }
  }

  testWidgets('exit reloads the dropped entry before showing its header', (
    t,
  ) async {
    final assets = HeldPageAssets();
    await open(t, page: 22, assets: assets);
    reveal(50);
    await enter(t);
    expect(bundle.loadedNumbers, isNot(contains(22)));
    assets.held = 'assets/mushaf/22.json';
    await t.tap(find.byKey(const ValueKey('exit-flagged')));
    await t.pump();
    await t.pump();
    assets.release.complete();
    await settleFlagged(t);
    shown(22);
    header(t, 22);
  });

  for (final entry in [50, 51, 500]) {
    testWidgets('R148 starts at/after entry $entry and wraps', (t) async {
      await open(t, page: entry);
      reveal(50);
      reveal(300);
      await enter(t);
      shown(entry == 51 ? 300 : 50);
      await exit(t);
      shown(entry);
    });
  }

  for (final route in ['jump', 'search', 'surah', 'juz', 'bookmark', 'wird']) {
    testWidgets('R149 $route target exits mode into normal reader', (t) async {
      final assets = HeldPageAssets();
      await open(t, page: 22, assets: assets);
      reveal(50);
      navigation.saved[2] = 1;
      wird.plans.add({
        'kind': 'hifz',
        'data': {
          'ranges': [
            [2, 2],
          ],
          'unit': 'half',
          'recent': 10,
          'days': 5,
        },
      });
      await enter(t);
      int target;
      switch (route) {
        case 'jump':
          await readerMenu(t, 'انتقال سريع');
          await t.enterText(find.byKey(const ValueKey('jump-page')), '2');
          assets.held = 'assets/mushaf/2.json';
          await t.tap(find.byKey(const ValueKey('jump-go')));
          await t.pump();
          await t.pump();
          assets.release.complete();
          target = 2;
        case 'search':
          await readerMenu(t, 'بحث');
          await t.enterText(
            find.byKey(const ValueKey('search-field')),
            'راعنا',
          );
          await t.pumpAndSettle();
          await t.tap(find.byKey(const ValueKey('search-ayah-2:104')));
          target = 16;
        case 'wird':
          await readerMenu(t, 'الورد');
          await t.tap(find.byKey(const ValueKey('hifz-reference')));
          target = 2;
        default:
          await t.tap(find.byTooltip('قائمة السور'));
          await t.pumpAndSettle();
          if (route == 'bookmark') {
            await t.tap(find.text('العلامات'));
            await t.pumpAndSettle();
          }
          await t.tap(
            find.byKey(
              ValueKey(
                route == 'surah'
                    ? 'surah-2'
                    : route == 'juz'
                    ? 'juz-1'
                    : 'bookmark-2',
              ),
            ),
          );
          target = route == 'juz' ? 1 : 2;
      }
      await settleFlagged(t);
      shown(target);
      header(t, target);
      expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
      expect(navigation.lastPage, target);
      if (route == 'search' || route == 'wird') {
        final shade =
            t
                    .widget<CustomPaint>(
                      find.byKey(ValueKey('ayah-shade-$target')),
                    )
                    .painter!
                as AyahShadePainter;
        expect(shade.runs(), isNotEmpty);
      }
      await next(t);
      shown(target + 1);
    });
  }
}
