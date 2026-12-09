import 'dart:io' show pid;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/wird_screen.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'P4 review start advances after logging without initial activity',
    (t) async {
      final filename = path.join(
        await getDatabasesPath(),
        'wird-review-start-proof.db',
      );
      await deleteDatabase(filename);
      final store = await SqliteRevealStore.open(databasePath: filename);
      var now = DateTime(2026, 12, 1, 12);
      final repository = StoredWird(store);
      final quran = QuranWords([
        for (var p = 1; p <= 604; p++) PlannerWord(p, '1:$p:1'),
      ]);
      final assertions = <String>[];
      try {
        Future<void> open() async {
          await t.pumpWidget(
            MaterialApp(
              home: WirdScreen(
                key: ValueKey(localDate(now)),
                repository: repository,
                quran: quran,
                now: () => now,
                onOpen: (_) {},
              ),
            ),
          );
          await t.pumpAndSettle();
        }

        await open();
        await t.tap(find.text('الخطة'));
        await t.pumpAndSettle();
        Future<void> field(String key, String text) async {
          final finder = find.byKey(ValueKey(key));
          await t.ensureVisible(finder);
          await t.enterText(finder, text);
          await t.testTextInput.receiveAction(TextInputAction.done);
          await t.pumpAndSettle();
        }

        await field('review-from-0', '1');
        await field('review-to-0', '404');
        await t.ensureVisible(find.byKey(const ValueKey('review-add-range')));
        await t.tap(find.byKey(const ValueKey('review-add-range')));
        await t.pumpAndSettle();
        await field('review-from-1', '515');
        await field('review-to-1', '537');
        await field('review-amount', '10');
        await field('review-start', '201');
        await t.ensureVisible(find.byKey(const ValueKey('review-save')));
        await t.tap(find.byKey(const ValueKey('review-save')));
        await t.pumpAndSettle();
        await t.tap(find.text('اليوم'));
        await t.pumpAndSettle();
        expect(find.text('صفحة \u2066201–210\u2069'), findsOneWidget);
        assertions.add('Today 201–210 after setting start 201');
        await t.tap(find.text('الإحصائيات'));
        await t.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('stats-pages')),
            matching: find.text('0'),
          ),
          findsOneWidget,
        );
        expect(await store.wirdValues(SyncKind.dayLog), isEmpty);
        assertions.add('0 pages reviewed and no day log after setting start');
        await t.tap(find.text('اليوم'));
        await t.pumpAndSettle();
        now = now.add(const Duration(seconds: 1));
        await t.tap(find.text('تسجيل المراجعة'));
        await t.pumpAndSettle();
        expect(
          t
              .widget<TextFormField>(find.byKey(const ValueKey('review-end')))
              .initialValue,
          '210',
        );
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        now = now.add(const Duration(days: 1));
        await open();
        expect(find.text('صفحة \u2066211–220\u2069'), findsOneWidget);
        assertions.add('Tomorrow 211–220 after same-day log saved after start');
      } finally {
        await t.pumpWidget(const SizedBox());
        await store.close();
        await deleteDatabase(filename);
        binding.reportData = {
          'phase': 'review-start',
          'pid': pid,
          'assertions': assertions,
          'cleanup': 'deleted wird-review-start-proof.db',
        };
      }
    },
  );
}
