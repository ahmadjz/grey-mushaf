import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';

import 'memory_reveal_store.dart';
import 'top_bar_test.dart' show ArrowSettings;
import 'marks_test.dart' show MemoryToolbar;
import 'word_target.dart';

class ClearStore extends MemoryRevealStore {
  int clears = 0;
  bool failSave = false, failClear = false;
  Completer<void>? hold;
  Completer<void>? saveStarted;
  int? pressBoundary;
  @override
  Future<void> save(WordAction action) async {
    if (hold != null && saveStarted?.isCompleted == false) {
      saveStarted!.complete();
    }
    await hold?.future;
    if (failSave) throw StateError('injected save');
    await super.save(action);
  }

  Future<void> receive(WordAction action) => super.save(action);

  @override
  Future<void> clearMarks(
    Set<String>? keys, {
    ClearMarksSnapshot? snapshot,
  }) async {
    pressBoundary = snapshot?.at;
    clears++;
    if (failClear) throw StateError('injected clear');
    await super.clearMarks(keys, snapshot: snapshot);
  }
}

void main() {
  late List<Map<String, dynamic>> pages;
  late QuranWords quran;
  setUpAll(() async {
    pages = await loadPages();
    quran = QuranWords.fromCompact(
      jsonDecode(await rootBundle.loadString('assets/index/planner.json'))
          as List,
    );
  });
  Future<ClearStore> open(
    WidgetTester t, {
    bool landscape = false,
    bool edges = false,
    ToolbarPrefs? tools,
    Future<QuranWords> Function()? loadWird,
  }) async {
    t.view.physicalSize = landscape
        ? const Size(1000, 600)
        : const Size(600, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = ClearStore();
    for (final loc in ['1:1:1', '1:2:1', '2:1:1']) {
      await store.save(WordAction(wordKey(loc), true));
      await store.saveMark(
        MarkAction(wordKey(loc), MarkKind.line, (
          style: MarkStyle.singleLine,
          color: MarkColor.red,
        )),
      );
    }
    await t.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: [
            for (final p in pages)
              {
                ...p,
                'lines': [
                  for (final l in p['lines'] as List)
                    {
                      ...l as Map<String, dynamic>,
                      'words': [
                        for (final w in l['words'] as List)
                          if (w['location'] != '1:2:1') w,
                      ],
                    },
                ],
              },
          ],
          store: store,
          toolbarSettings: tools == null ? null : MemoryToolbar(tools),
          settings: ArrowSettings()..pageEdges = edges,
          loadWird: loadWird ?? () async => quran,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tapAt(const Offset(3, 450));
    await t.pumpAndSettle();
    return store;
  }

  WordTarget target(String loc) => WordTarget(
    (pages
            .expand((p) => p['lines'] as List)
            .expand((l) => l['words'] as List)
            .firstWhere((w) => w['location'] == loc)['id'])
        as int,
  );
  Future<void> confirm(WidgetTester t) async {
    await t.tap(find.widgetWithText(TextButton, 'مسح'));
    await t.pumpAndSettle();
  }

  Future<void> begin(WidgetTester t, String label) => openMenuItem(t, label);

  testWidgets(
    'page cancel writes nothing; clear includes unpainted planner words',
    (t) async {
      final store = await open(t);
      await begin(t, 'مسح تعليمات الصفحة ١');
      await t.tap(find.text('إلغاء'));
      await t.pumpAndSettle();
      expect(store.clears, 0);
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      for (final loc in ['1:1:1', '1:2:1']) {
        expect(store.state(wordKey(loc)), (black: false, count: 1));
        expect(store.marks(wordKey(loc)), noMarks);
      }
      expect(store.state(wordKey('2:1:1')).black, isTrue);
      expect(store.clears, 1);
    },
  );

  testWidgets(
    'spread names both pages and keeps captured scope through rotation',
    (t) async {
      final store = await open(t, landscape: true);
      await begin(t, 'مسح تعليمات الصفحتين ١ و٢');
      expect(find.text('مسح تعليمات الصفحتين ١ و٢'), findsWidgets);
      t.view.physicalSize = const Size(600, 1000);
      await t.pumpAndSettle();
      await confirm(t);
      expect(store.state(wordKey('2:1:1')), (black: false, count: 1));
    },
  );

  testWidgets(
    'failed preceding save stops clear; Retry keeps reveal count before clear',
    (t) async {
      final store = await open(t);
      final loc =
          (((pages.first['lines'] as List).firstWhere(
                        (l) => (l['words'] as List).isNotEmpty,
                      )['words']
                      as List)
                  .first['location'])
              as String;
      // Remove existing ink to exercise a new reveal through the real gesture.
      store.states.clear();
      store.wordMarks.clear();
      store.failSave = true;
      await t.longPressAt(testCenter(t, target(loc)));
      await t.pumpAndSettle();
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      expect(store.clears, 0);
      expect(
        find.text(
          'تعذر الحفظ، لم تُمسح التعليمات. أعد المحاولة بعد حفظ التغييرات.',
        ),
        findsOneWidget,
      );
      store.failSave = false;
      await t.tap(find.text('إعادة المحاولة').last);
      await t.pumpAndSettle();
      expect(store.state(wordKey(loc)), (black: true, count: 1));
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      expect(store.state(wordKey(loc)), (black: false, count: 1));
    },
  );

  testWidgets('stale mark checkbox cannot restore cleared marks', (t) async {
    final store = await open(t);
    await t.tapAt(testCenter(t, target('1:1:1')));
    await t.pumpAndSettle();
    final callback = t
        .widget<CheckboxListTile>(find.byType(CheckboxListTile).last)
        .onChanged!;
    final menu = t.widget<PopupMenuButton<String>>(
      find.byType(PopupMenuButton<String>),
    );
    menu.onSelected!('clear');
    await t.pumpAndSettle();
    await confirm(t);
    callback(true);
    await t.pumpAndSettle();
    expect(store.marks(wordKey('1:1:1')), noMarks);
  });

  testWidgets(
    'double dispatch opens one confirmation; clear failure is visible',
    (t) async {
      final store = await open(t);
      final menu = t.widget<PopupMenuButton<String>>(
        find.byType(PopupMenuButton<String>),
      );
      menu.onSelected!('clear');
      menu.onSelected!('clear');
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      store.failClear = true;
      await confirm(t);
      expect(store.clears, 1);
      expect(find.text('تعذر مسح التعليمات'), findsOneWidget);
      expect(store.state(wordKey('1:1:1')).black, isTrue);
    },
  );
  testWidgets('clear joins a held reveal before removing it', (t) async {
    final store = await open(t);
    store.states.clear();
    store.wordMarks.clear();
    store.hold = Completer<void>();
    await longPressTarget(t, target('1:1:1'));
    await t.pumpAndSettle();
    await begin(t, 'مسح تعليمات الصفحة ١');
    await confirm(t);
    expect(store.clears, 0);
    store.hold!.complete();
    await t.pumpAndSettle();
    expect(store.clears, 1);
    expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
  });

  testWidgets('whole Quran clear from Settings removes other pages too', (
    t,
  ) async {
    final store = await open(t);
    await openMenuItem(t, 'الإعدادات');
    final row = find.text('مسح تعليمات القرآن كله');
    await t.ensureVisible(row);
    await t.tap(row);
    await t.pumpAndSettle();
    await confirm(t);
    expect(store.state(wordKey('2:1:1')), (black: false, count: 1));
    expect(store.marks(wordKey('1:1:1')), noMarks);
  });

  testWidgets('flagged list remains fixed after clearing its page', (t) async {
    final store = await open(t);
    await openMenuItem(t, 'صفحات الكلمات المعلّمة');
    await begin(t, 'مسح تعليمات الصفحة ١');
    await confirm(t);
    expect(store.state(wordKey('1:1:1')).black, isFalse);
    expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
  });
  testWidgets(
    'bulk clears stored pinned edge reveal while edge display stays black',
    (t) async {
      final store = await open(t, edges: true);
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
      expect(testSemantics(t, target('1:1:1')).label, contains('; ظاهر;'));
    },
  );
  testWidgets(
    'remote marks arriving during pending-save drain survive the press cutoff',
    (t) async {
      final store = await open(t);
      store.states.clear();
      store.wordMarks.clear();
      store.hold = Completer<void>();
      store.saveStarted = Completer<void>();
      await longPressTarget(t, target('1:1:1'));
      await store.saveStarted!.future;
      await begin(t, 'مسح تعليمات الصفحة ١');
      final before = DateTime.now().millisecondsSinceEpoch;
      await confirm(t);
      final late = DateTime.now().millisecondsSinceEpoch + 1000;
      for (final kind in MarkKind.values) {
        await store.saveMark(
          MarkAction(wordKey('1:1:1'), kind, (
            style: kind == MarkKind.line
                ? MarkStyle.doubleLine
                : MarkStyle.circle,
            color: MarkColor.blue,
          ), createdAt: late),
        );
      }
      store.hold!.complete();
      await t.pumpAndSettle();
      expect(store.pressBoundary, isNotNull);
      expect(store.pressBoundary, greaterThanOrEqualTo(before));
      expect(store.pressBoundary, lessThan(late));
      expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
      expect(store.marks(wordKey('1:1:1')).line?.color, MarkColor.blue);
      expect(store.marks(wordKey('1:1:1')).shape?.color, MarkColor.blue);
    },
  );

  testWidgets('edits made after confirmation while page index waits survive', (
    t,
  ) async {
    final entered = Completer<void>(), release = Completer<QuranWords>();
    final store = await open(
      t,
      loadWird: () {
        entered.complete();
        return release.future;
      },
    );
    await begin(t, 'مسح تعليمات الصفحة ١');
    await confirm(t);
    await entered.future;
    final after = DateTime.now().millisecondsSinceEpoch + 1000;
    final key = wordKey('1:1:1');
    await store.save(WordAction(key, true, createdAt: after));
    await store.saveMark(
      MarkAction(key, MarkKind.line, (
        style: MarkStyle.doubleLine,
        color: MarkColor.green,
      ), createdAt: after),
    );
    release.complete(quran);
    await t.pumpAndSettle();
    expect(store.pressBoundary, isNotNull);
    expect(store.pressBoundary, lessThan(after));
    expect(store.state(key), (black: true, count: 1));
    expect(store.marks(key).line?.color, MarkColor.green);
    expect(store.state(wordKey('1:2:1')), (black: false, count: 1));
  });
  testWidgets(
    'pre-press word and both marks received during held drain survive',
    (t) async {
      final store = await open(t);
      store.states.clear();
      store.wordMarks.clear();
      store.hold = Completer<void>();
      store.saveStarted = Completer<void>();
      await longPressTarget(t, target('1:1:1'));
      await store.saveStarted!.future;
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      final key = wordKey('1:2:1');
      final old = DateTime.now().millisecondsSinceEpoch - 1000;
      await store.receive(WordAction(key, true, createdAt: old));
      for (final kind in MarkKind.values) {
        await store.saveMark(
          MarkAction(key, kind, (
            style: kind == MarkKind.line
                ? MarkStyle.doubleLine
                : MarkStyle.circle,
            color: MarkColor.blue,
          ), createdAt: old),
        );
      }
      store.hold!.complete();
      await t.pumpAndSettle();
      expect(store.pressBoundary, greaterThan(old));
      expect(store.state(key), (black: true, count: 1));
      expect(store.marks(key).line?.color, MarkColor.blue);
      expect(store.marks(key).shape?.color, MarkColor.blue);
      expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
    },
  );

  testWidgets(
    'pre-press word and both marks received during index wait survive',
    (t) async {
      final entered = Completer<void>(), release = Completer<QuranWords>();
      final store = await open(
        t,
        loadWird: () {
          entered.complete();
          return release.future;
        },
      );
      await begin(t, 'مسح تعليمات الصفحة ١');
      await confirm(t);
      await entered.future;
      final key = wordKey('1:3:1');
      final old = DateTime.now().millisecondsSinceEpoch - 1000;
      await store.receive(WordAction(key, true, createdAt: old));
      for (final kind in MarkKind.values) {
        await store.saveMark(
          MarkAction(key, kind, (
            style: kind == MarkKind.line
                ? MarkStyle.doubleLine
                : MarkStyle.circle,
            color: MarkColor.green,
          ), createdAt: old),
        );
      }
      release.complete(quran);
      await t.pumpAndSettle();
      expect(store.pressBoundary, greaterThan(old));
      expect(store.state(key), (black: true, count: 1));
      expect(store.marks(key).line?.color, MarkColor.green);
      expect(store.marks(key).shape?.color, MarkColor.green);
      expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
    },
  );
  testWidgets('snapshot includes all three pending toolbar actions at press', (
    t,
  ) async {
    final store = await open(
      t,
      tools: const ToolbarPrefs(
        tools: [MarkTool.visible, MarkTool.doubleLine, MarkTool.circle],
      ),
    );
    store.states.clear();
    store.wordMarks.clear();
    store.hold = Completer<void>();
    store.saveStarted = Completer<void>();
    await longPressTarget(t, target('1:1:1'));
    await store.saveStarted!.future;
    await begin(t, 'مسح تعليمات الصفحة ١');
    await confirm(t);
    expect(store.clears, 0);
    store.hold!.complete();
    await t.pumpAndSettle();
    expect(store.clears, 1);
    expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
    expect(store.marks(wordKey('1:1:1')), noMarks);
  });
}
