import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/app_updates.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/update_screens.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:greymushaf/wird_planner.dart';

import 'app_updates_test.dart' show MemoryOffers, configJson;
import 'marks_test.dart' show MemoryToolbar, red;
import 'memory_reveal_store.dart';
import 'navigation_test.dart' show MemoryNavigation;
import 'reader_chrome_test.dart' show TestSettings;
import 'wird_screen_test.dart' show MemoryWird;
import 'word_target.dart';

class HeldStore extends MemoryRevealStore {
  final release = Completer<void>();
  @override
  Future<void> save(WordAction action) async {
    await release.future;
    await super.save(action);
  }

  @override
  Future<void> saveMark(MarkAction action) async {
    await release.future;
    await super.saveMark(action);
  }
}

void main() {
  late List<Map<String, dynamic>> pages;
  late QuranIndex index;
  final bar = find.byKey(const ValueKey('top-bar'), skipOffstage: false);
  final first = WordTarget(1);
  final key = wordKey('1:1:1');
  late MemoryRevealStore store;
  late TestSettings settings;
  late MemoryNavigation navigation;
  late GlobalKey<NavigatorState> navigator;
  late List<bool> native;
  Completer<void>? heldDarkWrite;
  bool fixturesLoaded = false;

  Future<void> mount(
    WidgetTester t, {
    MemoryRevealStore? memory,
    bool edges = false,
    ToolbarPrefs? tools,
    bool updates = false,
  }) async {
    if (!fixturesLoaded) {
      if (kIsWeb) {
        // Synthetic glyphs and navigation isolate timer behavior from web assets.
        pages = [
          for (final page in [1, 2])
            {
              'page': page,
              'font': {
                'unitsPerEm': 1000,
                'yMax': 800,
                'yMin': -200,
                'ascent': 800,
                'descent': -200,
              },
              'lines': [
                {
                  'number': 1,
                  'type': 'ayah',
                  'centered': true,
                  'surah': 1,
                  'words': [
                    {
                      'id': page,
                      'location': '1:$page:1',
                      'text': 'A',
                      'ink': [
                        [0, 1000],
                      ],
                    },
                  ],
                },
              ],
            },
        ];
        index = QuranIndex.fromJson({
          'surahs': [
            for (var n = 0; n < 114; n++)
              {'page': 1, 'ayahPages': List.filled(300, 1)},
          ],
          'pages': List.generate(604, (_) => [1, 1]),
        });
      } else {
        await t.runAsync(() async {
          pages = (await MushafBundle.open()).pages.take(2).toList();
          index = await QuranIndex.load(rootBundle);
        });
      }
      fixturesLoaded = true;
    }
    t.view.physicalSize = const Size(411, 914);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    store = memory ?? MemoryRevealStore();
    settings = TestSettings()..pageEdges = edges;
    navigation = MemoryNavigation();
    navigator = GlobalKey<NavigatorState>();
    native = [];
    const channel = MethodChannel('tech.ahmadjz.greymushaf/reader');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      final held = heldDarkWrite;
      if (call.method == 'setDarkMode' && held != null) {
        heldDarkWrite = null;
        await held.future;
      }
      if (call.method == 'setBarsVisible') native.add(call.arguments as bool);
      return <String, double>{'statusTop': 24};
    });
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final wird = MemoryWird();
    addTearDown(wird.changes.close);
    pendingOffer = Completer<String?>();
    final offers = MemoryOffers()..hold = pendingOffer;
    var updateConfig = configJson();
    final appUpdates = AppUpdates(
      readVersion: () async => '1.0.0',
      loadConfig: (_) async => AppConfig.fromJson(updateConfig),
    );
    addTearDown(appUpdates.dispose);
    requireUpdate = () async {
      updateConfig = configJson(update: 'required');
      await appUpdates.check();
    };
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        builder: updates
            ? (context, child) => UpdateGate(
                updates: appUpdates,
                offers: offers,
                navigatorKey: navigator,
                child: child!,
              )
            : null,
        home: Reader(
          pages: pages,
          store: store,
          settings: settings,
          toolbarSettings: MemoryToolbar(tools ?? const ToolbarPrefs()),
          navigation: navigation,
          index: index,
          wird: wird,
          loadWird: () async => QuranWords([
            for (final page in pages)
              for (final line in page['lines'] as List)
                for (final word in line['words'] as List)
                  PlannerWord(page['page'] as int, word['location'] as String),
          ]),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester t) async {
    await t.tapAt(const Offset(3, 450));
    await t.pumpAndSettle();
  }

  Future<void> menu(WidgetTester t, String label) async {
    await openMenuItem(t, label);
  }

  Future<void> fresh(WidgetTester t) async {
    await t.pump(const Duration(seconds: 9));
    expect(bar, findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(bar, findsNothing);
    expect(native.last, false);
  }

  testWidgets(
    'empty and grey taps toggle; all show sources expire at ten seconds',
    (t) async {
      await mount(t);
      expect(bar, findsNothing);
      await toggle(t);
      await fresh(t);
      await tapTarget(t, first);
      await t.pumpAndSettle();
      expect(bar, findsOneWidget);
      expect(store.state(key), greyWord);
      await tapTarget(t, first);
      await t.pumpAndSettle();
      expect(bar, findsNothing);
      await toggle(t);
      await toggle(t);
      expect(native.last, false);
    },
  );

  testWidgets('top bar pointer down restarts and a held press defers expiry', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await t.pump(const Duration(seconds: 9));
    final pointer = await t.startGesture(
      t.getCenter(find.text('الفاتحة').last),
    );
    await t.pump(const Duration(seconds: 11));
    expect(bar, findsOneWidget);
    await pointer.up();
    await t.pump();
    // The title has no action; an expired press hides only after release.
    expect(bar, findsNothing);
  });

  for (final activation in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.space,
  ]) {
    testWidgets(
      '${activation.keyLabel} activates the focused bar button and restarts expiry',
      (t) async {
        await mount(t);
        await toggle(t);
        final icon = find.descendant(
          of: find.byKey(const ValueKey('bookmark-button')),
          matching: find.byType(Icon),
        );
        final focus = Focus.of(t.element(icon));
        focus.requestFocus();
        await t.pump();
        expect(focus.hasPrimaryFocus, true);
        await t.pump(const Duration(seconds: 9));
        await t.sendKeyEvent(activation);
        await t.pumpAndSettle();
        expect(navigation.bookmarkSavedAt.keys, [1]);
        await fresh(t);
      },
    );
  }

  testWidgets(
    'quick jump and its real surah dropdown keep bars covered until both close',
    (t) async {
      await mount(t);
      await toggle(t);
      await menu(t, 'انتقال سريع');
      await t.tap(find.byKey(const ValueKey('jump-surah')));
      await t.pumpAndSettle();
      expect(find.text('2. البقرة'), findsOneWidget);
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-jump')), findsOneWidget);
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      navigator.currentState!.pop();
      await t.pump();
      await fresh(t);
    },
  );

  for (final interruption in ['dispose', 'background', 'resume superseded']) {
    testWidgets('held native apply is invalidated by $interruption', (t) async {
      await mount(t);
      final held = Completer<void>();
      heldDarkWrite = held;
      await toggle(t);
      expect(native, [false]);
      if (interruption == 'dispose') {
        await t.pumpWidget(const SizedBox());
      } else {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        if (interruption == 'resume superseded') {
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          await t.pump();
          expect(native.last, true);
          await t.pump(const Duration(seconds: 9));
        }
      }
      final beforeCompletion = List<bool>.of(native);
      held.complete();
      await t.pumpAndSettle();
      expect(native, beforeCompletion);
      if (interruption == 'resume superseded') {
        await t.pump(const Duration(seconds: 1));
        expect(bar, findsNothing);
        expect(native.last, false);
      } else {
        await t.pump(const Duration(seconds: 20));
        expect(native, beforeCompletion);
        if (interruption == 'background') {
          expect(bar, findsOneWidget);
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          await t.pump();
          expect(native.last, true);
          await fresh(t);
        }
      }
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'completion of a held native bar apply at nine seconds preserves the deadline',
    (t) async {
      await mount(t);
      final held = Completer<void>();
      heldDarkWrite = held;
      await toggle(t);
      await t.pump(const Duration(seconds: 9));
      expect(bar, findsOneWidget);
      expect(native, [false]);
      held.complete();
      await t.pump();
      expect(native.last, true);
      await t.pump(const Duration(seconds: 1));
      expect(bar, findsNothing);
      expect(native.last, false);
    },
  );

  for (final action in ['mark', 'wheel', 'key']) {
    testWidgets('$action at nine seconds preserves the deadline', (t) async {
      await mount(t, tools: const ToolbarPrefs(tools: [MarkTool.singleLine]));
      await toggle(t);
      await t.pump(const Duration(seconds: 9));
      if (action == 'mark') {
        await longPressTarget(t, first);
        await t.pump();
        expect(store.marks(key).line, red);
        expect(store.state(key), greyWord);
      } else if (action == 'wheel') {
        await t.sendEventToBinding(
          PointerScrollEvent(
            position: t.getCenter(find.byType(PageView)),
            scrollDelta: const Offset(0, 120),
          ),
        );
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      }
      await t.pumpAndSettle();
      if (action != 'mark') {
        expect(t.widget<PageView>(find.byType(PageView)).controller!.page, 1);
      }
      await t.pump(const Duration(seconds: 1));
      expect(bar, findsNothing);
    });
  }

  testWidgets(
    'flagged swipe crosses expiry and lands on the next flagged page after release',
    (t) async {
      await mount(t);
      store.states[key] = (black: true, count: 1);
      final second = (pages[1]['lines'] as List)
          .expand((line) => line['words'] as List)
          .first;
      store.states[wordKey(second['location'] as String)] = (
        black: true,
        count: 1,
      );
      await toggle(t);
      await menu(t, 'صفحات الكلمات المعلّمة');
      expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
      await t.pump(const Duration(seconds: 9));
      final swipe = await t.startGesture(const Offset(80, 450));
      await swipe.moveBy(const Offset(80, 0));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(seconds: 2));
      expect(bar, findsOneWidget);
      await swipe.moveBy(const Offset(220, 0));
      await swipe.up();
      await t.pumpAndSettle();
      expect(bar, findsNothing);
      expect(t.widget<PageView>(find.byType(PageView)).controller!.page, 1);
      expect(
        navigation.lastPage,
        1,
      ); // Flagged navigation does not replace the normal page.
      expect(find.byKey(const ValueKey('page-2')), findsOneWidget);
    },
  );

  testWidgets('holding a bar button across expiry preserves activation', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await t.pump(const Duration(milliseconds: 9700));
    final pointer = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('bookmark-button'))),
    );
    await t.pump(const Duration(milliseconds: 400));
    expect(bar, findsOneWidget);
    await pointer.up();
    await t.pump();
    expect(navigation.bookmarkSavedAt.keys, [1]);
    await fresh(t);
  });

  for (final action in ['swipe', 'arrow']) {
    testWidgets('$action at nine seconds keeps the original deadline', (
      t,
    ) async {
      await mount(t);
      await toggle(t);
      await t.pump(const Duration(seconds: 9));
      if (action == 'swipe') {
        await t.drag(find.byType(PageView), const Offset(-300, 0));
      } else {
        await t.tap(find.byKey(const ValueKey('arrow-next')));
      }
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(bar, findsNothing);
    });
  }

  testWidgets('reveal and inset reads at nine seconds do not reset expiry', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await t.pump(const Duration(seconds: 9));
    await t.longPressAt(testCenter(t, first));
    t.binding.handleMetricsChanged();
    await t.pump(const Duration(seconds: 1));
    expect(bar, findsNothing);
    expect(store.state(key).black, true);
  });

  testWidgets('popup survives expiry and cancel starts a fresh countdown', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await t.pump(const Duration(seconds: 9));
    await t.tap(find.byTooltip('القائمة'));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 20));
    expect(bar, findsOneWidget);
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    await fresh(t);
  });

  for (final destination in [
    'الإعدادات',
    'بحث',
    'الورد',
    'انتقال سريع',
    'قائمة السور',
  ]) {
    testWidgets(
      '$destination covers bars until pop initiation then fresh ten seconds',
      (t) async {
        await mount(t);
        await toggle(t);
        if (destination == 'قائمة السور') {
          await t.tap(find.byTooltip(destination));
          await t.pumpAndSettle();
        } else {
          await menu(t, destination);
        }
        await t.pump(const Duration(seconds: 20));
        expect(bar, findsOneWidget);
        navigator.currentState!.pop();
        await t.pump();
        await fresh(t);
      },
    );
  }

  for (final destination in ['بحث', 'الإعدادات']) {
    testWidgets(
      'list nested $destination keeps bars covered until book return',
      (t) async {
        await mount(t);
        await toggle(t);
        await t.tap(find.byTooltip('قائمة السور'));
        await t.pumpAndSettle();
        if (destination == 'بحث') {
          await t.tap(find.byTooltip('بحث'));
          await t.pumpAndSettle();
        } else {
          await t.tap(find.byTooltip('القائمة'));
          await t.pumpAndSettle();
          await t.tap(find.text(destination));
          await t.pumpAndSettle();
        }
        await t.pump(const Duration(seconds: 20));
        navigator.currentState!.pop();
        await t.pumpAndSettle();
        await t.pump(const Duration(seconds: 20));
        expect(bar, findsOneWidget);
        await t.tap(find.byTooltip('الصفحة الأخيرة'));
        await t.pump();
        await fresh(t);
      },
    );
  }

  testWidgets(
    'optional UpdateGate offer covers bars; required replacement disposes timer',
    (t) async {
      await mount(t, updates: true);
      await toggle(t);
      pendingOffer!.complete(null);
      await t.pumpAndSettle();
      expect(find.text('يوجد تحديث جديد'), findsOneWidget);
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      await t.tap(find.text('لاحقًا'));
      await t.pumpAndSettle();
      await fresh(t);
      await toggle(t);
      final updates = t.widget<UpdateGate>(find.byType(UpdateGate)).updates;
      // Removing the reader with an open route must never rearm it later.
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await t.pumpAndSettle();
      await requireUpdate!();
      await t.pumpAndSettle();
      expect(find.byType(UpdateRequiredScreen), findsOneWidget);
      final callsAfterReplacement = native.length;
      await t.pump(const Duration(seconds: 20));
      expect(t.takeException(), isNull);
      expect(updates.isRequired, true);
      expect(native.length, callsAfterReplacement);
    },
  );

  testWidgets(
    'strip show stays covered beyond ten seconds and outside tap only closes it',
    (t) async {
      await mount(t);
      final ball = t.getRect(find.byKey(const ValueKey('toolbar-ball')));
      await t.tapAt(Offset(405, ball.center.dy));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('toolbar-top-bar')));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      await t.tapAt(const Offset(3, 450));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('toolbar-barrier')), findsNothing);
      await fresh(t);
    },
  );

  testWidgets(
    'background cancels; resume and nested-route return start fresh',
    (t) async {
      await mount(t);
      await toggle(t);
      await t.pump(const Duration(seconds: 9));
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await t.pumpAndSettle();
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      await fresh(t);
    },
  );

  testWidgets('reader press defers expiry without restarting its deadline', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await t.pump(const Duration(seconds: 9));
    final pointer = await t.startGesture(testCenter(t, first));
    await t.pump(const Duration(seconds: 2));
    expect(bar, findsOneWidget);
    await pointer.up();
    await t.pump();
    expect(bar, findsNothing);
  });

  for (final pending in [
    'reveal',
    're-grey',
    'mark add',
    'mark remove',
    'pinned marked',
  ]) {
    testWidgets('saved-state precedence during $pending', (t) async {
      final memory = HeldStore();
      if (pending == 're-grey') memory.states[key] = (black: true, count: 1);
      if (pending == 'mark remove' || pending == 'pinned marked') {
        memory.wordMarks[key] = (line: red, shape: null);
      }
      await mount(
        t,
        memory: memory,
        edges: pending == 'pinned marked',
        tools: pending == 'mark add'
            ? const ToolbarPrefs(tools: [MarkTool.singleLine])
            : null,
      );
      if (pending == 'reveal' || pending == 'mark add') {
        await longPressTarget(t, first);
      } else {
        await tapTarget(t, first);
      }
      await t.pumpAndSettle();
      if (pending == 'mark remove') {
        await t.tap(find.byType(CheckboxListTile).first);
        await t.pumpAndSettle();
        navigator.currentState!.pop();
        await t.pumpAndSettle();
      }
      if (pending != 'pinned marked') await tapTarget(t, first);
      await t.pumpAndSettle();
      if (pending == 'mark remove' || pending == 'pinned marked') {
        expect(find.byKey(const ValueKey('mark-box')), findsOneWidget);
        await t.pump(const Duration(seconds: 20));
        memory.release.complete();
        await t.pumpAndSettle();
      } else {
        expect(bar, findsOneWidget);
        expect(find.byKey(const ValueKey('mark-box')), findsNothing);
        memory.release.complete();
        await t.pumpAndSettle();
      }
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'grey-word show expires and saved mark box returns fresh ten seconds',
    (t) async {
      await mount(t);
      await tapTarget(t, first);
      await t.pump();
      await fresh(t);
      store.wordMarks[key] = (line: red, shape: null);
      await toggle(t);
      await t.pump(const Duration(seconds: 9));
      await tapTarget(t, first);
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 20));
      expect(bar, findsOneWidget);
      expect(find.byKey(const ValueKey('mark-box')), findsOneWidget);
      navigator.currentState!.pop();
      await t.pump();
      await fresh(t);
    },
  );

  testWidgets('menu dark-mode reapply arms only the fresh return deadline', (
    t,
  ) async {
    await mount(t);
    await toggle(t);
    await menu(t, 'الوضع الليلي');
    expect(settings.darkMode, true);
    await t.pump(const Duration(seconds: 9));
    t.binding.handleMetricsChanged();
    await t.pump(const Duration(seconds: 1));
    expect(bar, findsNothing);
  });

  testWidgets(
    'flagged mode defers reflow until every reading pointer releases',
    (t) async {
      final memory = MemoryRevealStore()..states[key] = (black: true, count: 1);
      await mount(t, memory: memory);
      await toggle(t);
      await menu(t, 'صفحات الكلمات المعلّمة');
      expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
      final before = t.getRect(find.byKey(const ValueKey('exit-flagged')));
      await t.pump(const Duration(seconds: 9));
      final a = await t.startGesture(const Offset(100, 450), pointer: 1);
      final b = await t.startGesture(const Offset(200, 450), pointer: 2);
      await t.pump(const Duration(seconds: 2));
      expect(bar, findsOneWidget);
      expect(t.getRect(find.byKey(const ValueKey('exit-flagged'))), before);
      await a.cancel();
      await t.pump();
      expect(bar, findsOneWidget);
      await b.cancel();
      await t.pump();
      expect(bar, findsNothing);
      expect(
        t.getRect(find.byKey(const ValueKey('exit-flagged'))).top,
        lessThan(before.top),
      );
    },
  );

  testWidgets('return while backgrounded and disposal never rearm', (t) async {
    await mount(t);
    await toggle(t);
    await menu(t, 'الإعدادات');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 20));
    expect(bar, findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await fresh(t);
    await toggle(t);
    await t.pumpWidget(const SizedBox());
    final callsAfterDispose = native.length;
    await t.pump(const Duration(seconds: 20));
    expect(native.length, callsAfterDispose);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'pinned unmarked tap toggles and rapid re-grey then tap has no guard',
    (t) async {
      await mount(t, edges: true);
      await tapTarget(t, first);
      await t.pumpAndSettle();
      expect(bar, findsOneWidget);
      expect(store.state(key), greyWord);
      await t.pumpWidget(const SizedBox());
      final memory = MemoryRevealStore()..states[key] = (black: true, count: 1);
      await mount(t, memory: memory);
      await tapTarget(t, first);
      await t.pump();
      await tapTarget(t, first);
      await t.pump();
      expect(store.state(key), (black: false, count: 1));
      expect(bar, findsOneWidget);
    },
  );
}

Completer<String?>? pendingOffer;

Future<void> Function()? requireUpdate;
