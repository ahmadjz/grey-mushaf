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
  const capture = bool.fromEnvironment('HIDE_UNSET_CAPTURE');
  testWidgets(
    'review-only plan hides unset cards until memorization is saved',
    (t) async {
      final filename = path.join(
        await getDatabasesPath(),
        'wird-hide-unset-proof.db',
      );
      await deleteDatabase(filename);
      final store = await SqliteRevealStore.open(databasePath: filename);
      final assertions = <String>[];
      final now = DateTime(2026, 12, 1, 12);
      try {
        await t.pumpWidget(
          MaterialApp(
            home: WirdScreen(
              repository: StoredWird(store),
              quran: QuranWords([
                for (var p = 1; p <= 604; p++) PlannerWord(p, '1:$p:1'),
              ]),
              now: () => now,
              onOpen: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        Future<void> tab(String label) async {
          await t.tap(find.text(label));
          await t.pumpAndSettle();
        }

        Future<void> field(String key, String text) async {
          final finder = find.byKey(ValueKey(key));
          await t.scrollUntilVisible(
            finder,
            250,
            scrollable: find
                .descendant(
                  of: find.byType(SingleChildScrollView).last,
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await t.enterText(finder, text);
          await t.testTextInput.receiveAction(TextInputAction.done);
          await t.pumpAndSettle();
        }

        Future<void> save(String kind) async {
          await t.scrollUntilVisible(
            find.byKey(ValueKey('$kind-save')),
            250,
            scrollable: find
                .descendant(
                  of: find.byType(SingleChildScrollView).last,
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await t.tap(find.byKey(ValueKey('$kind-save')));
          await t.pumpAndSettle();
        }

        await tab('الخطة');
        await field('review-from-0', '1');
        await field('review-to-0', '404');
        await t.ensureVisible(find.byKey(const ValueKey('review-add-range')));
        await t.tap(find.byKey(const ValueKey('review-add-range')));
        await t.pumpAndSettle();
        await field('review-from-1', '515');
        await field('review-to-1', '537');
        await field('review-amount', '10');
        await save('review');
        expect(
          (await store.wirdValues(SyncKind.plan)).single['kind'],
          'review',
        );
        await tab('اليوم');
        expect(find.byType(Card), findsOneWidget);
        expect(find.text('صفحة \u20661–10\u2069'), findsOneWidget);
        expect(find.text('حفظ جديد'), findsNothing);
        expect(find.text('مراجعة المحفوظ الجديد'), findsNothing);
        assertions.add('Review-only Today has one card, target 1–10');
        await tab('الإحصائيات');
        expect(find.textContaining('حفظ ·'), findsNothing);
        expect(find.byKey(const ValueKey('hifz-progress')), findsNothing);
        expect(find.byKey(const ValueKey('stats-recent')), findsNothing);
        expect(find.byKey(const ValueKey('stats-pages')), findsOneWidget);
        assertions.add(
          'Review-only Stats has review metrics and no memorization figures',
        );
        await tab('اليوم');
        if (capture) {
          await binding.convertFlutterSurfaceToImage();
          await t.pumpAndSettle();
          await binding.takeScreenshot('hide-unset-review-only-raw');
        }
        await tab('الخطة');
        await field('hifz-from-0', '405');
        await field('hifz-to-0', '514');
        await field('hifz-window', '10');
        await save('hifz');
        expect(await store.wirdValues(SyncKind.plan), hasLength(2));
        await tab('اليوم');
        expect(find.byType(Card), findsNWidgets(3));
        expect(find.text('حفظ جديد'), findsOneWidget);
        expect(find.text('مراجعة المحفوظ الجديد'), findsOneWidget);
        assertions.add(
          'Saving memorization shows all three Today cards without reopening',
        );
        await tab('الإحصائيات');
        expect(find.textContaining('حفظ ·'), findsOneWidget);
        expect(find.byKey(const ValueKey('hifz-progress')), findsOneWidget);
        assertions.add('Saving memorization shows its Stats immediately');
        await tab('اليوم');
        if (capture) await binding.takeScreenshot('hide-unset-with-hifz-raw');
        await tab('الخطة');
        await t.tap(find.byKey(const ValueKey('review-delete')));
        await t.pumpAndSettle();
        await t.tap(find.widgetWithText(TextButton, 'حذف'));
        await t.pumpAndSettle();
        expect(
          (await store.wirdValues(SyncKind.plan))
              .firstWhere((p) => p['kind'] == 'review')['data'],
          {'removed': true},
        );
        await tab('اليوم');
        expect(find.byType(Card), findsNWidgets(2));
        assertions.add('Deleting review leaves the two memorization cards');
        await tab('الخطة');
        if (capture) await binding.takeScreenshot('plan-cards-raw');
      } finally {
        await t.pumpWidget(const SizedBox());
        await store.close();
        await deleteDatabase(filename);
        binding.reportData = {
          ...?binding.reportData,
          'phase': 'hide-unset',
          'pid': pid,
          'assertions': assertions,
          'records': ['plan/review', 'plan/hifz'],
          'cleanup': 'deleted wird-hide-unset-proof.db',
        };
      }
    },
  );
}
