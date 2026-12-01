import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/wird_screen.dart';

import 'wird_screen_test.dart' show MemoryWird, words;

void main() {
  Future<void> open(WidgetTester t, MemoryWird repo) async {
    t.view.physicalSize = const Size(1000, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(repo.changes.close);
    await t.pumpWidget(
      MaterialApp(
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => DateTime(2026, 12, 1, 12),
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  testWidgets(
    'review-only hides memorization and reveals a synced plan immediately',
    (t) async {
      final repo = MemoryWird()..seed();
      final hifz = repo.plans.removeLast();
      repo.logs.addAll([
        {
          'kind': 'hifz',
          'date': '2026-11-30',
          'data': {'start': '1:17:1', 'end': '1:20:1'},
        },
        {
          'kind': 'recent',
          'date': '2026-11-30',
          'data': {'done': true},
        },
      ]);
      await open(t, repo);
      expect(find.byType(Card), findsOneWidget);
      expect(find.text('حفظ جديد'), findsNothing);
      expect(find.text('مراجعة المحفوظ الجديد'), findsNothing);
      expect(find.text('أعدّ خطة الحفظ'), findsNothing);
      await tab(t, 'الإحصائيات');
      expect(find.text('سلسلة أسابيع المراجعة'), findsOneWidget);
      expect(find.textContaining('مراجعة ·'), findsOneWidget);
      expect(find.byKey(const ValueKey('stats-cycles')), findsOneWidget);
      expect(find.byKey(const ValueKey('stats-pages')), findsOneWidget);
      expect(find.byKey(const ValueKey('week-bar-0')), findsOneWidget);
      expect(find.textContaining('حفظ ·'), findsNothing);
      expect(find.text('تقدم الحفظ'), findsNothing);
      expect(find.byKey(const ValueKey('hifz-progress')), findsNothing);
      expect(find.byKey(const ValueKey('stats-recent')), findsNothing);
      repo.plans.add(hifz);
      repo.changes.add(const SyncChange({}, false, planner: true));
      await t.pumpAndSettle();
      expect(find.textContaining('حفظ ·'), findsOneWidget);
      expect(find.byKey(const ValueKey('hifz-progress')), findsOneWidget);
      expect(find.byKey(const ValueKey('stats-recent')), findsOneWidget);
      await tab(t, 'اليوم');
      expect(find.byType(Card), findsNWidgets(3));
      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('مراجعة المحفوظ الجديد'), findsOneWidget);
    },
  );
  testWidgets(
    'hifz-only hides review cards and figures despite old review logs',
    (t) async {
      final repo = MemoryWird()..seed();
      repo.plans.removeAt(0);
      repo.logs.add({
        'kind': 'review',
        'date': '2026-11-30',
        'data': {
          'pages': [1, 2],
        },
      });
      await open(t, repo);
      expect(find.byType(Card), findsNWidgets(2));
      expect(find.text('مراجعة'), findsNothing);
      expect(find.text('تسجيل المراجعة'), findsNothing);
      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('مراجعة المحفوظ الجديد'), findsOneWidget);
      await tab(t, 'الإحصائيات');
      final streak = find.byKey(const ValueKey('stats-streak'));
      expect(
        find.descendant(of: streak, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.textContaining('حفظ ·'), findsOneWidget);
      expect(find.text('سلسلة أسابيع المراجعة'), findsNothing);
      expect(find.textContaining('🔥'), findsNothing);
      expect(find.textContaining('مراجعة ·'), findsNothing);
      expect(find.byKey(const ValueKey('stats-cycles')), findsNothing);
      expect(find.byKey(const ValueKey('stats-pages')), findsNothing);
      expect(find.text('صفحات المراجعة في الأسابيع الأخيرة'), findsNothing);
      expect(find.byKey(const ValueKey('week-bar-0')), findsNothing);
      expect(find.byKey(const ValueKey('hifz-progress')), findsOneWidget);
      expect(find.byKey(const ValueKey('stats-recent')), findsOneWidget);
    },
  );
  testWidgets(
    'blank unused numbers allow review-only save then adding memorization',
    (t) async {
      final repo = MemoryWird();
      await open(t, repo);
      expect(find.text('أعدّ الخطة للبدء'), findsOneWidget);
      await tab(t, 'الخطة');
      Future<void> field(String key, String value) async {
        await t.enterText(find.byKey(ValueKey(key)), value);
      }

      Future<void> save() async {
        await t.ensureVisible(find.text('حفظ الخطة'));
        await t.tap(find.text('حفظ الخطة'));
        await t.pumpAndSettle();
      }

      await field('review-ranges', '1-4');
      await field('review-amount', '2');
      await field('hifz-window', '');
      await field('hifz-days', '');
      await save();
      expect(repo.plans.single['kind'], 'review');
      await tab(t, 'اليوم');
      expect(find.byType(Card), findsOneWidget);
      await tab(t, 'الخطة');
      expect(find.byKey(const ValueKey('hifz-ranges')), findsOneWidget);
      await field('hifz-ranges', '5-6');
      await field('hifz-window', '10');
      await field('hifz-days', '5');
      await save();
      expect(repo.plans, hasLength(2));
      await tab(t, 'اليوم');
      expect(find.byType(Card), findsNWidgets(3));
      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('مراجعة المحفوظ الجديد'), findsOneWidget);
      await tab(t, 'الإحصائيات');
      expect(find.textContaining('حفظ ·'), findsOneWidget);
      expect(find.byKey(const ValueKey('hifz-progress')), findsOneWidget);
      expect(find.byKey(const ValueKey('stats-recent')), findsOneWidget);
    },
  );
}
