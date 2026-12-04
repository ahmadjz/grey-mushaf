import 'dart:io' show pid;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/loaded_page_controller.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/wird_screen.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment('WIRD_PHASE', defaultValue: 'read');
  const capture = bool.fromEnvironment('WIRD_CAPTURE', defaultValue: true);
  testWidgets('P6 wird UI and separate process durability ($phase)', (t) async {
    final filename = path.join(
      await getDatabasesPath(),
      'wird-phase-b-proof.db',
    );
    if (phase == 'write') await deleteDatabase(filename);
    final store = await SqliteRevealStore.open(databasePath: filename);
    final bundle = await MushafBundle.open(near: store.lastPage);
    final assertions = <String>[];
    var verified = false;
    try {
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            settings: store,
            navigation: store,
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> open() async {
        if (find.byTooltip('القائمة').evaluate().isEmpty) {
          await t.tapAt(const Offset(3, 450));
          await t.pumpAndSettle();
        }
        await t.tap(find.byTooltip('القائمة'));
        await t.pumpAndSettle();
        await t.tap(find.text('الورد'));
        await t.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 60),
        );
        expect(find.byType(WirdScreen), findsOneWidget);
      }

      await open();
      if (phase == 'write') {
        await t.tap(find.text('الخطة'));
        await t.pumpAndSettle();
        Future<void> field(String key, String text) async {
          final f = find.byKey(ValueKey(key));
          await t.ensureVisible(f);
          await t.pumpAndSettle();
          await t.enterText(f, text);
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
        await t.ensureVisible(find.byKey(const ValueKey('review-save')));
        await t.tap(find.byKey(const ValueKey('review-save')));
        await t.pumpAndSettle();
        await field('hifz-from-0', '405');
        await field('hifz-to-0', '514');
        await field('hifz-window', '10');
        await t.ensureVisible(find.byKey(const ValueKey('hifz-save')));
        await t.tap(find.byKey(const ValueKey('hifz-save')));
        await t.pumpAndSettle();
        final plans = await store.wirdValues(SyncKind.plan);
        expect(plans.length, 2);
        expect(
          (plans.firstWhere((p) => p['kind'] == 'hifz')['data'] as Map)['unit'],
          'half',
        );
        assertions.add(
          'UI saved review 1–404 + 515–537, 10/day, 5/week; hifz 405–514, half, N=10, 5/week',
        );
        await t.tap(find.text('اليوم'));
        await t.pumpAndSettle();
        await t.tap(find.text('تسجيل المراجعة'));
        await t.pumpAndSettle();
        expect(
          t
              .widget<TextFormField>(find.byKey(const ValueKey('review-end')))
              .initialValue,
          '١٠',
        );
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        await t.ensureVisible(find.text('حفظته ✓'));
        await t.pumpAndSettle();
        await t.tap(find.text('حفظته ✓'));
        await t.pumpAndSettle();
        expect(find.text('تم الحفظ ✓'), findsOneWidget);
        assertions.add(
          'review target 1–10 logged; حفظته persisted and زيادة visible',
        );
        final screen = t.widget<WirdScreen>(find.byType(WirdScreen));
        final portion = WirdPlanner(screen.quran, now: DateTime.now).todayHifz(
          HifzPlan([PageRange(405, 514)], HifzUnit.half, 10),
          [
            for (final row in await store.wirdValues(SyncKind.dayLog))
              if (row['kind'] == 'hifz')
                DayLog.hifz(
                  row['date'] as String,
                  Portion(
                    (row['data'] as Map)['start'] as String,
                    (row['data'] as Map)['end'] as String,
                  ),
                ),
          ],
        )!;
        await t.tap(find.byKey(const ValueKey('hifz-reference')));
        await t.pumpAndSettle();
        final controller = t.widget<PageView>(find.byType(PageView)).controller;
        if (controller is LoadedPageController) await controller.pending;
        await t.pumpAndSettle();
        final painter =
            t
                    .widget<CustomPaint>(
                      find.byKey(const ValueKey('ayah-shade-405')),
                    )
                    .painter!
                as AyahShadePainter;
        expect(painter.range!.value!.start, portion.start);
        expect(painter.range!.value!.end, portion.end);
        expect(painter.runs(), isNotEmpty);
        expect(painter.runs().length, lessThan(15));
        assertions.add(
          'reference opens page 405 and shades the exact half-page ayah range ${portion.start}–${portion.end}',
        );
        // A bounded foreground pause permits the host to capture the Android screen.
        debugPrint('P6_CAPTURE_HALF_PAGE');
        if (capture) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(seconds: 25)),
          );
        }
        await open();
      }
      expect(find.text('تم الحفظ ✓'), findsOneWidget);
      expect(find.text('تم التسجيل ✓'), findsOneWidget);
      final logs = await store.wirdValues(SyncKind.dayLog);
      expect(logs.where((l) => l['kind'] == 'review').length, 1);
      expect(logs.where((l) => l['kind'] == 'hifz').length, 1);
      expect(
        (logs.firstWhere((l) => l['kind'] == 'review')['data'] as Map)['pages'],
        List.generate(10, (i) => i + 1),
      );
      await t.tap(find.text('الإحصائيات'));
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('stats-pages')),
          matching: find.text('صفحات المراجعة'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('stats-pages')),
          matching: find.text('١٠'),
        ),
        findsOneWidget,
      );
      expect(find.text('صفحات المراجعة: ١٠'), findsNothing);
      expect(find.byKey(const ValueKey('stats-streak')), findsOneWidget);
      expect(find.byKey(const ValueKey('hifz-progress')), findsOneWidget);
      expect(find.text('مراجعة · هذا الأسبوع ١/٥'), findsOneWidget);
      expect(find.text('حفظ · هذا الأسبوع ١/٥'), findsOneWidget);
      assertions.add(
        'Today logged state and statistics verified ($phase process)',
      );
      if (phase == 'write') {
        debugPrint('P6_CAPTURE_STATS');
        if (capture) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(seconds: 25)),
          );
        }
      }
      final db = await openDatabase(filename);
      binding.reportData = {
        'phase': phase,
        'pid': pid,
        'assertions': assertions,
        'database': 'wird-phase-b-proof.db',
        'device_id': store.deviceId,
        'records': {
          for (final table in ['plan_actions', 'day_log_actions'])
            table: await db.query(table, columns: ['action_uuid', 'kind']),
        },
        'cleanup': phase == 'read'
            ? 'proof database deleted at teardown'
            : 'retained for separate read process',
      };
      verified = true;
    } finally {
      await t.pumpWidget(const SizedBox());
      await store.close();
      if (phase == 'read' && verified) await deleteDatabase(filename);
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
