import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_screen.dart';

import 'wird_screen_test.dart' show MemoryWird, words;

void main() {
  Future<void> open(WidgetTester t, MemoryWird repo) async {
    t.view.physicalSize = const Size(1000, 2400);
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

  Future<void> type(WidgetTester t, String key, String value) async {
    await t.ensureVisible(find.byKey(ValueKey(key)));
    await t.enterText(find.byKey(ValueKey(key)), value);
    await t.pump();
  }

  Future<void> tap(WidgetTester t, String key) async {
    await t.ensureVisible(find.byKey(ValueKey(key)));
    await t.tap(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
  }

  Map<String, Object?>? plan(MemoryWird repo, String kind) {
    final rows = repo.plans.where((p) => p['kind'] == kind);
    return rows.isEmpty ? null : rows.single['data'] as Map<String, Object?>;
  }

  testWidgets('review ranges are entered as rows with an add button', (
    t,
  ) async {
    final repo = MemoryWird();
    await open(t, repo);
    await tab(t, 'الخطة');
    expect(find.byKey(const ValueKey('review-delete')), findsNothing);
    await type(t, 'review-from-0', '1');
    await type(t, 'review-to-0', '4');
    expect(find.text('الفاتحة'), findsWidgets);
    await tap(t, 'review-add-range');
    await type(t, 'review-from-1', '3');
    await type(t, 'review-to-1', '6');
    await tap(t, 'review-day-3');
    await tap(t, 'review-save');
    expect(find.text('يتداخل مع نطاق آخر'), findsOneWidget);
    expect(plan(repo, 'review'), isNull);
    await type(t, 'review-from-1', '5');
    await tap(t, 'review-save');
    expect(plan(repo, 'review'), {
      'ranges': [
        [1, 4],
        [5, 6],
      ],
      'amount': 10,
      'days': 3,
    });
    expect(plan(repo, 'hifz'), isNull);
    expect(find.text('حُفظت الخطة'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-delete')), findsOneWidget);
    expect(find.byKey(const ValueKey('review-remove-1')), findsOneWidget);
    await tap(t, 'review-remove-1');
    expect(find.byKey(const ValueKey('review-from-1')), findsNothing);
    await tap(t, 'review-remove-0');
    expect(find.byKey(const ValueKey('review-from-0')), findsOneWidget);
    expect(
      t
          .widget<TextFormField>(find.byKey(const ValueKey('review-from-0')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('Arabic-Indic plan inputs stay typed and save numerically', (
    t,
  ) async {
    final repo = MemoryWird();
    await open(t, repo);
    await tab(t, 'الخطة');
    for (final entry in {
      'review-from-0': '١',
      'review-to-0': '٤',
      'review-amount': '٢',
      'review-start': '٢',
    }.entries) {
      await type(t, entry.key, entry.value);
      expect(
        t
            .widget<TextFormField>(find.byKey(ValueKey(entry.key)))
            .controller!
            .text,
        entry.value,
      );
    }
    await tap(t, 'review-save');
    expect(plan(repo, 'review')!['ranges'], [
      [1, 4],
    ]);
    expect(plan(repo, 'review')!['amount'], 2);
    await tab(t, 'اليوم');
    await t.tap(find.text('تسجيل المراجعة'));
    await t.pumpAndSettle();
    final end = find.byKey(const ValueKey('review-end'));
    await t.enterText(end, '٣');
    await t.pump();
    expect(
      t
          .widget<EditableText>(
            find.descendant(of: end, matching: find.byType(EditableText)),
          )
          .controller
          .text,
      '٣',
    );
    await t.tap(find.text('تسجيل'));
    await t.pumpAndSettle();
    expect((repo.logs.single['data'] as Map)['pages'], [2, 3]);
  });

  testWidgets('a re-created memorization plan starts from five days', (
    t,
  ) async {
    final repo = MemoryWird()..seed();
    (repo.plans.last['data'] as Map)['days'] = 3;
    await open(t, repo);
    await tab(t, 'الخطة');
    await tap(t, 'hifz-delete');
    await t.tap(find.widgetWithText(TextButton, 'حذف'));
    await t.pumpAndSettle();
    final chip = t.widget<ChoiceChip>(find.byKey(const ValueKey('hifz-day-5')));
    expect(chip.selected, isTrue);
  });

  testWidgets('a row needs both pages in order within 1 to 604', (t) async {
    final repo = MemoryWird();
    await open(t, repo);
    await tab(t, 'الخطة');
    await tap(t, 'review-save');
    expect(find.text('أدخل رقم الصفحة'), findsNWidgets(2));
    await type(t, 'review-from-0', '9');
    await type(t, 'review-to-0', '605');
    await tap(t, 'review-save');
    expect(find.text('من 1 إلى 604'), findsOneWidget);
    await type(t, 'review-to-0', '8');
    await tap(t, 'review-save');
    expect(find.text('لا تقل عن صفحة البداية'), findsOneWidget);
    expect(repo.plans, isEmpty);
  });

  testWidgets(
    'deleting the review plan asks, keeps history and can be redone',
    (t) async {
      final repo = MemoryWird()..seed();
      repo.logs.add({
        'kind': 'review',
        'date': '2026-11-30',
        'data': {
          'pages': [1, 2],
        },
      });
      await open(t, repo);
      expect(find.byType(Card), findsNWidgets(3));
      await tab(t, 'الخطة');
      await tap(t, 'review-delete');
      expect(find.text('حذف خطة المراجعة؟'), findsOneWidget);
      await t.tap(find.text('إلغاء'));
      await t.pumpAndSettle();
      expect(plan(repo, 'review')!['ranges'], isNotNull);
      await tap(t, 'review-delete');
      await t.tap(find.widgetWithText(TextButton, 'حذف'));
      await t.pumpAndSettle();
      expect(plan(repo, 'review'), {'removed': true});
      expect(repo.logs, hasLength(1));
      expect(find.byKey(const ValueKey('review-delete')), findsNothing);
      expect(find.byKey(const ValueKey('hifz-delete')), findsOneWidget);
      await tab(t, 'اليوم');
      expect(find.byType(Card), findsNWidgets(2));
      expect(find.text('حفظ جديد'), findsOneWidget);
      await tab(t, 'الخطة');
      await type(t, 'review-from-0', '1');
      await type(t, 'review-to-0', '4');
      await tap(t, 'review-save');
      expect(plan(repo, 'review')!['ranges'], [
        [1, 4],
      ]);
      await tab(t, 'اليوم');
      expect(find.byType(Card), findsNWidgets(3));
    },
  );

  testWidgets('deleting both plans returns to the setup prompt', (t) async {
    final repo = MemoryWird()..seed();
    await open(t, repo);
    await tab(t, 'الخطة');
    for (final kind in ['review', 'hifz']) {
      await tap(t, '$kind-delete');
      await t.tap(find.widgetWithText(TextButton, 'حذف'));
      await t.pumpAndSettle();
    }
    expect(find.text('حذف خطة الحفظ؟'), findsNothing);
    expect(plan(repo, 'hifz'), {'removed': true});
    await tab(t, 'اليوم');
    expect(find.text('أعدّ الخطة للبدء'), findsOneWidget);
  });

  testWidgets('saving one card keeps the other card draft', (t) async {
    final repo = MemoryWird()..seed();
    await open(t, repo);
    await tab(t, 'الخطة');
    await type(t, 'hifz-to-0', '6');
    await type(t, 'hifz-window', '7');
    await type(t, 'review-amount', '3');
    await tap(t, 'review-save');
    expect(plan(repo, 'review')!['amount'], 3);
    expect(plan(repo, 'hifz')!['recent'], 10);
    final window = t.widget<TextFormField>(
      find.byKey(const ValueKey('hifz-window')),
    );
    expect(window.controller!.text, '7');
  });
}
