import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_screen.dart';

import 'wird_screen_test.dart' show MemoryWird, words;

void main() {
  testWidgets(
    'quick plan editor, daily correction, statistics and removal are separate',
    (t) async {
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      t.view.physicalSize = const Size(1000, 2600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final opened = <int>[];
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: words,
            now: () => DateTime(2026, 12, 6, 12),
            onOpen: (portion) =>
                opened.add(words.words[words.index(portion.start)].page),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('نظرة سريعة'), findsNothing);
      await t.tap(find.text('الخطة'));
      await t.pumpAndSettle();
      Future<void> type(String key, String value) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await t.enterText(find.byKey(ValueKey(key)), value);
      }

      Future<void> tap(String key) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
      }

      expect(find.text('نظرة سريعة'), findsOneWidget);
      await type('quick-from-0', '1');
      await type('quick-to-0', '6');
      await type('quick-amount', '2');
      await type('quick-start', '3');
      await tap('quick-day-3');
      await tap('quick-save');
      final data =
          repo.plans.singleWhere((r) => r['kind'] == 'quick')['data'] as Map;
      expect(data['start'], 3);
      expect(data['days'], 3);
      await t.tap(find.text('اليوم'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-reference-0')), findsOneWidget);
      await tap('quick-reference-0');
      expect(opened, [3]);
      await t.tap(find.text('تسجيل النظرة السريعة'));
      await t.pumpAndSettle();
      await type('quick-end', '4');
      await t.tap(find.text('تسجيل'));
      await t.pumpAndSettle();
      expect((repo.logs.single['data'] as Map)['pages'], [3, 4]);
      await t.tap(find.text('تسجيل النظرة السريعة'));
      await t.pumpAndSettle();
      await type('quick-end', '5');
      await t.tap(find.text('تسجيل'));
      await t.pumpAndSettle();
      expect(repo.logs, hasLength(1));
      expect((repo.logs.single['data'] as Map)['pages'], [3, 4, 5]);
      await t.tap(find.text('الإحصائيات'));
      await t.pumpAndSettle();
      expect(find.text('نظرة سريعة · هذا الأسبوع 1/3'), findsOneWidget);
      expect(find.text('مراجعة · هذا الأسبوع 0/5'), findsOneWidget);
      await t.tap(find.text('الخطة'));
      await t.pumpAndSettle();
      await tap('quick-delete');
      expect(find.text('حذف خطة النظرة السريعة؟'), findsOneWidget);
      await t.tap(find.widgetWithText(TextButton, 'حذف'));
      await t.pumpAndSettle();
      expect(repo.logs, hasLength(1));
      await t.tap(find.text('اليوم'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-reference-0')), findsNothing);
      await t.tap(find.text('الإحصائيات'));
      await t.pumpAndSettle();
      expect(find.textContaining('نظرة سريعة ·'), findsNothing);
    },
  );
}
