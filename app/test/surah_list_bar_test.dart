import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/navigation_screen.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/wird_planner.dart';

import 'flagged_pages_test.dart' show settleFlagged;
import 'memory_reveal_store.dart';
import 'navigation_test.dart' show MemoryNavigation;
import 'reader_chrome_test.dart' show TestSettings;
import 'wird_screen_test.dart' show MemoryWird;

class HeldNavigation extends MemoryNavigation {
  HeldNavigation() : super(lastPage: 22);
  final release = Completer<void>();

  @override
  Future<void> saveLastPage(int page) async {
    lastPages.add(page);
    await release.future;
    lastPage = page;
  }
}

void main() => surahListBarTests();

void surahListBarTests({Future<void> Function(WidgetTester, String)? capture}) {
  late QuranIndex index;
  late SearchIndex search;
  late QuranWords words;
  late MemoryRevealStore marks;
  late MemoryWird wird;
  late MemoryNavigation navigation;
  final navigator = GlobalKey<NavigatorState>();

  setUpAll(() async {
    index = await QuranIndex.load(rootBundle);
    search = (await SearchIndex.load(rootBundle))!;
    words = QuranWords.fromCompact(
      jsonDecode(await rootBundle.loadString('assets/index/planner.json'))
          as List,
    );
  });

  Future<void> mount(WidgetTester t, {Size? size, bool held = false}) async {
    if (size != null) {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
    }
    marks = MemoryRevealStore();
    navigation = held ? HeldNavigation() : MemoryNavigation(lastPage: 22);
    if (navigation is HeldNavigation) {
      addTearDown(() => (navigation as HeldNavigation).release.complete());
    }
    wird = MemoryWird();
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
    addTearDown(wird.changes.close);
    final bundle = (await t.runAsync(() => MushafBundle.open(near: 22)))!;
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: marks,
          navigation: navigation,
          index: index,
          settings: TestSettings(),
          loadSearch: () async => search,
          loadWird: () async => words,
          wird: wird,
        ),
      ),
    );
    await settleFlagged(t);
  }

  Future<void> bars(WidgetTester t) async {
    if (find.byTooltip('قائمة السور').evaluate().isEmpty) {
      await t.tapAt(const Offset(3, 250));
      await t.pumpAndSettle();
    }
  }

  Future<void> list(WidgetTester t) async {
    await bars(t);
    await t.tap(find.byTooltip('قائمة السور'));
    await t.pumpAndSettle();
  }

  Future<void> menu(WidgetTester t, String label) async {
    await t.tap(find.byTooltip('القائمة'));
    await t.pumpAndSettle();
    await t.tap(find.text(label).last);
    await settleFlagged(t);
  }

  void flag(int page) {
    marks.states[wordKey(words.words[words.pageFirst[page]!].location)] = (
      black: true,
      count: 1,
    );
  }

  Future<void> flagged(WidgetTester t) async {
    flag(50);
    flag(300);
    await bars(t);
    await menu(t, 'صفحات الكلمات المعلّمة');
  }

  for (final size in [const Size(320, 640), const Size(640, 320)]) {
    testWidgets('R205 list bar fits $size on both tabs', (t) async {
      await mount(t, size: size);
      await list(t);
      for (final tab in ['السور', 'العلامات']) {
        await t.tap(find.text(tab));
        await t.pumpAndSettle();
        expect(find.byType(BackButton), findsNothing);
        final book = find.byTooltip('الصفحة الأخيرة');
        expect(book, findsOneWidget);
        expect(
          t.getCenter(find.text('القرآن الكريم')).dx,
          greaterThan(t.getCenter(book).dx),
        );
        expect(
          t.getCenter(book).dx,
          greaterThan(t.getCenter(find.byTooltip('بحث')).dx),
        );
        expect(
          t.getCenter(find.byTooltip('بحث')).dx,
          greaterThan(t.getCenter(find.byTooltip('القائمة')).dx),
        );
        expect(t.takeException(), isNull);
      }
      await t.tap(find.byTooltip('القائمة'));
      await t.pumpAndSettle();
      expect(
        t
            .widgetList<PopupMenuItem<String>>(
              find.byType(PopupMenuItem<String>),
            )
            .map((item) => item.value),
        ['flagged', 'wird', 'jump', 'settings'],
      );
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      await capture?.call(
        t,
        size.width < size.height ? 'portrait' : 'landscape',
      );
    });
  }

  testWidgets('R206 list menu without wird has only available actions', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: NavigationScreen(
          index: index,
          hasWird: false,
          onSearch: () async => null,
          onSettings: () async {},
        ),
      ),
    );
    await t.tap(find.byTooltip('القائمة'));
    await t.pumpAndSettle();
    expect(
      t
          .widgetList<PopupMenuItem<String>>(find.byType(PopupMenuItem<String>))
          .map((item) => item.value),
      ['flagged', 'jump', 'settings'],
    );
  });

  testWidgets(
    'R206 double-tap list search opens one route and returns a page',
    (t) async {
      await mount(t);
      await list(t);
      await t.tap(find.byTooltip('بحث'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      final searchButton = t.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.search),
      );
      searchButton.onPressed!();
      searchButton.onPressed!();
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('search-field')), 'راعنا');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('search-ayah-2:104')));
      await settleFlagged(t);
      expect(find.byType(NavigationScreen), findsNothing);
      expect(find.byKey(const ValueKey('search-field')), findsNothing);
      expect(find.byKey(const ValueKey('page-16')), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  for (final back in [false, true]) {
    testWidgets('R205 live spread return back=$back ignores pending save', (
      t,
    ) async {
      await mount(t, size: const Size(320, 640), held: true);
      await bars(t);
      await menu(t, 'انتقال سريع');
      await t.enterText(find.byKey(const ValueKey('jump-page')), '50');
      await t.tap(find.byKey(const ValueKey('jump-go')));
      await settleFlagged(t);
      t.view.physicalSize = const Size(640, 320);
      await settleFlagged(t);
      expect(navigation.lastPage, 22);
      final before = t.widgetList(find.byKey(const ValueKey('page-50'))).length;
      final writes = List<int>.of(navigation.lastPages);
      await list(t);
      if (back) {
        await t.binding.handlePopRoute();
      } else {
        await t.tap(find.byTooltip('الصفحة الأخيرة'));
      }
      await settleFlagged(t);
      expect(find.byKey(const ValueKey('page-50')), findsNWidgets(before));
      expect(find.byKey(const ValueKey('page-49')), findsOneWidget);
      expect(navigation.lastPages, writes);
    });
  }

  for (final entry in [
    (pages: [2, 50, 300], target: 50),
    (pages: [2, 20], target: 2),
  ]) {
    testWidgets('R148 fresh list flagged entry opens ${entry.target}', (
      t,
    ) async {
      await mount(t);
      for (final page in entry.pages) {
        flag(page);
      }
      expect(find.byKey(const ValueKey('page-22')), findsOneWidget);
      expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
      await list(t);
      await menu(t, 'صفحات الكلمات المعلّمة');
      expect(find.byType(NavigationScreen), findsNothing);
      expect(find.byKey(ValueKey('page-${entry.target}')), findsOneWidget);
      expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
      expect(
        t
            .widget<PageView>(find.byType(PageView))
            .childrenDelegate
            .estimatedChildCount,
        entry.pages.length,
      );
    });
  }

  testWidgets('R206 active flagged entry resumes page and fixed membership', (
    t,
  ) async {
    await mount(t);
    await flagged(t);
    final first = wordKey(words.words[words.pageFirst[50]!].location);
    marks.states.remove(first);
    flag(400);
    await list(t);
    await menu(t, 'صفحات الكلمات المعلّمة');
    expect(find.byKey(const ValueKey('page-50')), findsOneWidget);
    expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('arrow-next')));
    await settleFlagged(t);
    expect(find.byKey(const ValueKey('page-300')), findsOneWidget);
    final pageView = t.widget<PageView>(find.byType(PageView));
    expect(pageView.childrenDelegate.estimatedChildCount, 2);
  });

  for (final back in [false, true]) {
    testWidgets('R205 flagged return back=$back preserves session', (t) async {
      await mount(t);
      await flagged(t);
      await list(t);
      await t.tap(find.byTooltip('بحث'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      if (back) {
        await t.binding.handlePopRoute();
      } else {
        await t.tap(find.byTooltip('الصفحة الأخيرة'));
      }
      await settleFlagged(t);
      expect(find.byKey(const ValueKey('page-50')), findsOneWidget);
      expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
      expect(
        t
            .widget<PageView>(find.byType(PageView))
            .childrenDelegate
            .estimatedChildCount,
        2,
      );
    });
  }

  for (final route in ['بحث', 'انتقال سريع', 'الورد']) {
    testWidgets('R149 list $route target exits flagged mode', (t) async {
      await mount(t);
      await flagged(t);
      await list(t);
      if (route == 'بحث') {
        await t.tap(find.byTooltip('بحث'));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const ValueKey('search-field')), 'راعنا');
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('search-ayah-2:104')));
      } else {
        await menu(t, route);
        if (route == 'الورد') {
          await t.tap(find.byKey(const ValueKey('hifz-reference')));
        } else {
          await t.enterText(find.byKey(const ValueKey('jump-page')), '50');
          await t.tap(find.byKey(const ValueKey('jump-go')));
        }
      }
      await settleFlagged(t);
      final page = route == 'بحث'
          ? 16
          : route == 'الورد'
          ? 2
          : 50;
      expect(find.byType(NavigationScreen), findsNothing);
      expect(find.byKey(ValueKey('page-$page')), findsOneWidget);
      expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
      if (route != 'انتقال سريع') {
        final shade =
            t
                    .widget<CustomPaint>(
                      find.byKey(ValueKey('ayah-shade-$page')),
                    )
                    .painter!
                as AyahShadePainter;
        expect(shade.runs(), isNotEmpty);
      }
      if (route == 'الورد') {
        final shade = find.byKey(const ValueKey('ayah-shade-2'));
        final before =
            (t.widget<CustomPaint>(shade).painter! as AyahShadePainter).runs();
        for (final back in [false, true]) {
          await list(t);
          if (back) {
            await t.binding.handlePopRoute();
          } else {
            await t.tap(find.byTooltip('الصفحة الأخيرة'));
          }
          await settleFlagged(t);
          expect(find.byType(NavigationScreen), findsNothing);
          expect(
            (t.widget<CustomPaint>(shade).painter! as AyahShadePainter).runs(),
            before,
            reason: 'wird shading survives return back=$back',
          );
        }
      }
    });
  }

  testWidgets(
    'R206 search cancel and Settings retain list state with live theme',
    (t) async {
      await mount(t);
      navigation.saved.addAll({
        for (var page = 1; page <= 30; page++) page: page,
      });
      await list(t);
      await t.tap(find.text('العلامات'));
      await t.pumpAndSettle();
      final state = t.state(find.byType(NavigationScreen));
      final rows = find
          .descendant(
            of: find.byType(NavigationScreen),
            matching: find.byType(ListView),
          )
          .last;
      await t.drag(rows, const Offset(0, -350));
      await t.pumpAndSettle();
      final scroll = t.state<ScrollableState>(
        find.descendant(of: rows, matching: find.byType(Scrollable)),
      );
      final offset = scroll.position.pixels;
      expect(offset, greaterThan(0));
      await t.tap(find.byTooltip('بحث'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(t.state(find.byType(NavigationScreen)), same(state));
      expect(scroll.position.pixels, offset);
      await menu(t, 'الإعدادات');
      for (final brightness in [Brightness.dark, Brightness.light]) {
        await t.tap(find.text('الوضع الليلي'));
        await t.pumpAndSettle();
        final appBar = find.descendant(
          of: find.byType(NavigationScreen, skipOffstage: false),
          matching: find.byType(AppBar, skipOffstage: false),
        );
        expect(Theme.of(t.element(appBar)).brightness, brightness);
      }
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(t.state(find.byType(NavigationScreen)), same(state));
      expect(scroll.position.pixels, offset);
    },
  );
}
