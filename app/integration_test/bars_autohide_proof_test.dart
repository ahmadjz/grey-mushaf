import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:integration_test/integration_test.dart';

import '../test/flagged_pages_test.dart' show settleFlagged;
import '../test/memory_reveal_store.dart';
import '../test/navigation_test.dart' show MemoryNavigation;
import '../test/reader_chrome_test.dart' show TestSettings;
import '../test/word_target.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('bars timeout, word taps, Settings return and flagged gesture', (
    t,
  ) async {
    final assertions = <String>[];
    final bundle = await MushafBundle.open();
    final index = await QuranIndex.load(rootBundle);
    final store = MemoryRevealStore();
    final navigator = GlobalKey<NavigatorState>();
    final bar = find.byKey(const ValueKey('top-bar'), skipOffstage: false);
    final word = WordTarget(1);
    final key = wordKey('1:1:1');
    Future<void> wait(Duration duration) async {
      await t.runAsync(() => Future<void>.delayed(duration));
      await t.pump();
    }

    Future<void> until(Stopwatch watch, int seconds) async {
      final remaining = Duration(seconds: seconds) - watch.elapsed;
      if (remaining > Duration.zero) await wait(remaining);
    }

    Future<void> shot(String name) async {
      debugPrint('BARS_SHOT $name');
      await wait(const Duration(seconds: 1));
    }

    Future<void> toggle() async {
      await t.tapAt(const Offset(3, 450));
      await t.pumpAndSettle();
    }

    Future<void> menu(String name) async {
      await t.tap(find.byTooltip('القائمة'));
      await t.pumpAndSettle();
      await t.tap(find.text(name).last);
      await t.pumpAndSettle();
    }

    try {
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            navigation: MemoryNavigation(),
            index: index,
            settings: TestSettings(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(bar, findsNothing);
      await toggle();
      final expiry = Stopwatch()..start();
      expect(bar, findsOneWidget);
      await shot('expiry-shown');
      await until(expiry, 11);
      expect(bar, findsNothing);
      assertions.add('shown bars hide by 11 s on the real Android clock');
      await shot('expiry-hidden');

      await tapTarget(t, word);
      await t.pumpAndSettle();
      expect(bar, findsOneWidget);
      expect(store.state(key), greyWord);
      await tapTarget(t, word);
      await t.pumpAndSettle();
      expect(bar, findsNothing);
      expect(store.state(key), greyWord);
      assertions.add(
        'grey word tap shows then hides bars with no saved word action',
      );

      await toggle();
      final beforeInteraction = Stopwatch()..start();
      await until(beforeInteraction, 8);
      await t.tap(find.byKey(const ValueKey('bookmark-button')));
      await t.pumpAndSettle();
      final interacted = Stopwatch()..start();
      await until(interacted, 8);
      expect(bar, findsOneWidget);
      await until(interacted, 11);
      expect(bar, findsNothing);
      assertions.add(
        'real top-bar bookmark tap restarts expiry: visible 8 s later, hidden by 11 s',
      );

      await toggle();
      await menu('الإعدادات');
      await wait(const Duration(seconds: 11));
      expect(bar, findsOneWidget);
      navigator.currentState!.pop();
      final returned = Stopwatch()..start();
      await t.pumpAndSettle();
      await until(returned, 8);
      expect(bar, findsOneWidget);
      await shot('settings-return-shown');
      await until(returned, 11);
      expect(bar, findsNothing);
      assertions.add(
        'Settings covers bars beyond 10 s; return visible at 8 s and hidden by 11 s',
      );
      await shot('settings-return-hidden');

      store.states[key] = (black: true, count: 1);
      final second = (bundle.pages[1]['lines'] as List)
          .expand((line) => line['words'] as List)
          .first;
      store.states[wordKey(second['location'] as String)] = (
        black: true,
        count: 1,
      );
      await toggle();
      await menu('صفحات الكلمات المعلّمة');
      await settleFlagged(t);
      final label = find.byKey(const ValueKey('exit-flagged'));
      expect(label, findsOneWidget);
      final before = t.getRect(label);
      final flagged = Stopwatch()..start();
      await until(flagged, 8);
      final pointer = await t.startGesture(const Offset(80, 450));
      await pointer.moveBy(const Offset(80, 0));
      await t.pump(const Duration(milliseconds: 100));
      await until(flagged, 11);
      expect(bar, findsOneWidget);
      expect(t.getRect(label), before);
      await pointer.moveBy(const Offset(220, 0));
      await pointer.up();
      await settleFlagged(t);
      expect(bar, findsNothing);
      expect(t.widget<PageView>(find.byType(PageView)).controller!.page, 1);
      expect(find.byKey(const ValueKey('page-2')), findsOneWidget);
      expect(t.getRect(label).top, lessThan(before.top));
      assertions.add(
        'moving flagged swipe crosses expiry, lands on page 2 and hides bars after release',
      );
      for (final assertion in assertions) {
        debugPrint('BARS_ASSERT $assertion');
      }
      binding.reportData = {
        'phase': 'bars-autohide',
        'pid': pid,
        'assertions': assertions,
        'cleanup': 'In-memory reveal/navigation/settings fixtures discarded; no accounts, tokens or persistent records created.',
      };
    } finally {
      await t.pumpWidget(const SizedBox());
      bundle.cancelPendingLoads();
    }
  });
}
