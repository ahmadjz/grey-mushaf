import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_screen.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/sync_local.dart';

class MemoryWird implements WirdRepository {
  final plans = <Map<String, Object?>>[];
  final logs = <Map<String, Object?>>[];
  final changes = StreamController<SyncChange>.broadcast();
  @override
  Stream<SyncChange> get remoteChanges => changes.stream;
  @override
  Future<List<Map<String, Object?>>> read(SyncKind kind) async =>
      List.of(kind == SyncKind.plan ? plans : logs);
  @override
  Future<void> save(
    SyncKind kind,
    String name,
    Map<String, Object?> data, {
    String? date,
  }) async {
    final rows = kind == SyncKind.plan ? plans : logs;
    rows.removeWhere((r) => r['kind'] == name && r['date'] == date);
    rows.add({'kind': name, 'data': data, 'date': ?date});
  }

  void seed() {
    plans.addAll([
      {
        'kind': 'review',
        'data': {
          'ranges': [
            [1, 4],
          ],
          'amount': 2,
          'days': 5,
        },
      },
      {
        'kind': 'hifz',
        'data': {
          'ranges': [
            [5, 6],
          ],
          'unit': 'half',
          'recent': 10,
          'days': 5,
        },
      },
    ]);
  }
}

class CountingQuran extends QuranWords {
  CountingQuran(super.words);
  int reads = 0;
  @override
  int index(String location) {
    reads++;
    return super.index(location);
  }
}

final words = QuranWords([
  for (var p = 1; p <= 6; p++)
    for (var a = 1; a <= 4; a++) PlannerWord(p, '1:${(p - 1) * 4 + a}:1'),
]);
void main() {
  for (final kind in ['review', 'quick', 'hifz', 'recent']) {
    testWidgets(
      '$kind defaults to today, offers yesterday, cancel writes nothing and today stays undone',
      (t) async {
        t.view.physicalSize = const Size(1000, 1600);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final repo = MemoryWird()..seed();
        addTearDown(repo.changes.close);
        if (kind == 'quick') {
          repo.plans.add({...repo.plans.first, 'kind': 'quick'});
        }
        if (kind == 'recent') {
          repo.logs.add({
            'kind': 'hifz',
            'date': '2026-11-28',
            'data': {'start': '1:17:1', 'end': '1:20:1'},
          });
        }
        var now = DateTime(2026, 11, 30, 23, 59);
        await t.pumpWidget(
          MaterialApp(
            home: WirdScreen(
              repository: repo,
              quran: words,
              now: () => now,
              onOpen: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        final action = switch (kind) {
          'review' => 'تسجيل المراجعة',
          'quick' => 'تسجيل النظرة السريعة',
          'hifz' => 'حفظته ✓',
          _ => 'تمت المراجعة',
        };
        final before = repo.logs.length;
        await t.tap(find.text(action));
        await t.pumpAndSettle();
        expect(
          t
              .widget<ChoiceChip>(find.byKey(const ValueKey('record-today')))
              .selected,
          isTrue,
        );
        expect(
          t
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('record-yesterday')),
              )
              .selected,
          isFalse,
        );
        expect(find.text('2026-11-30'), findsOneWidget);
        await t.tap(find.text('أمس'));
        await t.pumpAndSettle();
        expect(find.text('2026-11-29'), findsOneWidget);
        await t.tap(find.text('إلغاء'));
        await t.pumpAndSettle();
        expect(repo.logs.length, before);
        await t.tap(find.text(action));
        await t.pumpAndSettle();
        await t.tap(find.text('أمس'));
        await t.pumpAndSettle();
        now = DateTime(2026, 12, 1);
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        final row = repo.logs.last;
        expect(row['date'], '2026-11-29');
        if (kind == 'review' || kind == 'quick') {
          expect((row['data'] as Map)['pages'], [1, 2]);
          expect((row['data'] as Map)['at'], now.millisecondsSinceEpoch);
          expect(find.text('تم التسجيل ✓'), findsNothing);
        }
        if (kind == 'hifz') {
          expect(find.text('تم الحفظ ✓'), findsNothing);
        }
        if (kind == 'recent') {
          expect(
            t.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
            false,
          );
        }
      },
    );
  }
  for (final kind in ['review', 'quick']) {
    testWidgets('$kind warns before replacing the selected day', (t) async {
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      if (kind == 'quick') {
        repo.plans.add({...repo.plans.first, 'kind': 'quick'});
      }
      repo.logs.add({
        'kind': kind,
        'date': '2026-11-29',
        'data': {
          'pages': [1],
        },
      });
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: words,
            now: () => DateTime(2026, 11, 30),
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(
        find.text(kind == 'review' ? 'تسجيل المراجعة' : 'تسجيل النظرة السريعة'),
      );
      await t.pumpAndSettle();
      expect(find.text('سيحل هذا التسجيل محل تسجيل هذا اليوم'), findsNothing);
      await t.tap(find.text('أمس'));
      await t.pumpAndSettle();
      expect(find.text('سيحل هذا التسجيل محل تسجيل هذا اليوم'), findsOneWidget);
      await t.tap(find.text('تسجيل'));
      await t.pumpAndSettle();
      expect(repo.logs.single['date'], '2026-11-29');
      expect((repo.logs.single['data'] as Map)['pages'], [1]);
      expect(find.text('تم التسجيل ✓'), findsNothing);
    });
  }
  for (final kind in ['review', 'quick']) {
    for (final saveYesterday in [true, false]) {
      testWidgets(
        '$kind range follows selected day and restores today, saveYesterday=$saveYesterday',
        (t) async {
          final repo = MemoryWird()..seed();
          addTearDown(repo.changes.close);
          if (kind == 'quick') {
            repo.plans.add({...repo.plans.first, 'kind': 'quick'});
          }
          repo.logs.addAll([
            {
              'kind': kind,
              'date': '2026-11-29',
              'data': {
                'pages': [1, 2],
              },
            },
            {
              'kind': kind,
              'date': '2026-11-30',
              'data': {
                'pages': [3, 4],
              },
            },
          ]);
          await t.pumpWidget(
            MaterialApp(
              home: WirdScreen(
                repository: repo,
                quran: words,
                now: () => DateTime(2026, 11, 30),
                onOpen: (_) {},
              ),
            ),
          );
          await t.pumpAndSettle();
          await t.tap(
            find.text(
              kind == 'review' ? 'تسجيل المراجعة' : 'تسجيل النظرة السريعة',
            ),
          );
          await t.pumpAndSettle();
          final field = find.byKey(ValueKey('$kind-end'));
          String endText() => t
              .widget<EditableText>(
                find.descendant(of: field, matching: find.byType(EditableText)),
              )
              .controller
              .text;
          expect(endText(), '4');
          await t.tap(find.byKey(const ValueKey('record-yesterday')));
          await t.pumpAndSettle();
          expect(endText(), '2');
          await t.tap(find.byKey(const ValueKey('record-today')));
          await t.pumpAndSettle();
          expect(endText(), '4');
          if (saveYesterday) {
            await t.tap(find.byKey(const ValueKey('record-yesterday')));
            await t.pumpAndSettle();
          }
          await t.tap(find.text('تسجيل'));
          await t.pumpAndSettle();
          expect(
            repo.logs.last['date'],
            saveYesterday ? '2026-11-29' : '2026-11-30',
          );
          expect(
            (repo.logs.last['data'] as Map)['pages'],
            saveYesterday ? [1, 2] : [3, 4],
          );
          expect(repo.logs.length, 2);
        },
      );
    }
    testWidgets(
      '$kind replacement warning ignores another kind on selected day',
      (t) async {
        final repo = MemoryWird()..seed();
        addTearDown(repo.changes.close);
        if (kind == 'quick') {
          repo.plans.add({...repo.plans.first, 'kind': 'quick'});
        }
        for (final day in ['2026-11-29', '2026-11-30']) {
          repo.logs.add({
            'kind': kind == 'review' ? 'quick' : 'review',
            'date': day,
            'data': {
              'pages': [1, 2],
            },
          });
        }
        await t.pumpWidget(
          MaterialApp(
            home: WirdScreen(
              repository: repo,
              quran: words,
              now: () => DateTime(2026, 11, 30),
              onOpen: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        await t.tap(
          find.text(
            kind == 'review' ? 'تسجيل المراجعة' : 'تسجيل النظرة السريعة',
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('سيحل هذا التسجيل محل تسجيل هذا اليوم'), findsNothing);
        await t.tap(find.byKey(const ValueKey('record-yesterday')));
        await t.pumpAndSettle();
        expect(find.text('سيحل هذا التسجيل محل تسجيل هذا اليوم'), findsNothing);
        await t.tap(find.text('إلغاء'));
        await t.pumpAndSettle();
        expect(repo.logs.length, 2);
      },
    );
  }
  for (final todayExists in [true, false]) {
    testWidgets('yesterday hifz through UI, today collision=$todayExists', (
      t,
    ) async {
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      repo.logs.add({
        'kind': 'hifz',
        'date': todayExists ? '2026-11-30' : '2026-11-29',
        'data': {'start': '1:17:1', 'end': '1:18:1'},
      });
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: words,
            now: () => DateTime(2026, 11, 30),
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      if (todayExists) {
        await t.tap(find.text('زيادة'));
        await t.pumpAndSettle();
      }
      await t.tap(find.text('حفظته ✓'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('record-yesterday')));
      await t.pumpAndSettle();
      if (todayExists) {
        expect(
          find.text('لا يمكن تسجيل حفظ أمس بعد تسجيل حفظ اليوم'),
          findsOneWidget,
        );
        expect(
          t
              .widget<TextButton>(find.widgetWithText(TextButton, 'تسجيل'))
              .onPressed,
          isNull,
        );
        await t.tap(find.text('إلغاء'));
        await t.pumpAndSettle();
        expect((repo.logs.single['data'] as Map)['end'], '1:18:1');
      } else {
        expect(
          t
              .widget<TextButton>(find.widgetWithText(TextButton, 'تسجيل'))
              .onPressed,
          isNotNull,
        );
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        expect(repo.logs.single['date'], '2026-11-29');
        expect(repo.logs.single['data'], {'start': '1:17:1', 'end': '1:20:1'});
        expect(find.text('تم الحفظ ✓'), findsNothing);
      }
    });
  }
  testWidgets('review start hint follows a partial log saved today', (t) async {
    final repo = MemoryWird()..seed();
    addTearDown(repo.changes.close);
    final now = DateTime(2026, 12, 1, 12);
    repo.plans.first['data'] = {
      'ranges': [
        [1, 404],
        [515, 537],
      ],
      'amount': 10,
      'days': 5,
      'start': 201,
      'startDate': '2026-12-01',
      'startAt': now.millisecondsSinceEpoch - 1000,
    };
    await t.pumpWidget(
      MaterialApp(
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => now,
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('صفحة \u2066201–210\u2069'), findsOneWidget);
    await t.tap(find.text('تسجيل المراجعة'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('review-end')), '205');
    await t.tap(find.text('تسجيل'));
    await t.pumpAndSettle();
    expect((repo.logs.single['data'] as Map)['pages'], [
      201,
      202,
      203,
      204,
      205,
    ]);
    await t.tap(find.text('الخطة'));
    await t.pumpAndSettle();
    expect(find.text('الموضع الحالي 206'), findsOneWidget);
  });
  testWidgets('review start validates, clears and survives an empty re-save', (
    t,
  ) async {
    final repo = MemoryWird()..seed();
    addTearDown(repo.changes.close);
    final now = DateTime(2026, 12, 1, 12);
    await t.pumpWidget(
      MaterialApp(
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => now,
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('الخطة'));
    await t.pumpAndSettle();
    Future<void> reveal(Finder finder, double delta) async {
      await t.scrollUntilVisible(
        finder,
        delta,
        scrollable: find
            .descendant(
              of: find.byType(SingleChildScrollView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.pumpAndSettle();
    }

    Future<void> save() async {
      await t.pump(const Duration(seconds: 4));
      await t.pumpAndSettle();
      await reveal(find.byKey(const ValueKey('review-save')), 250);
      await t.tap(find.byKey(const ValueKey('review-save')));
      await t.pumpAndSettle();
    }

    await t.enterText(find.byKey(const ValueKey('review-start')), '5');
    await save();
    await reveal(find.byKey(const ValueKey('review-start')), -250);
    expect(find.text('اختر صفحة من نطاق المراجعة'), findsOneWidget);
    await reveal(find.byKey(const ValueKey('review-start')), -250);
    await t.enterText(find.byKey(const ValueKey('review-start')), '3');
    await save();
    final data = Map.of(
      repo.plans.firstWhere((r) => r['kind'] == 'review')['data'] as Map,
    );
    expect(data['start'], 3);
    expect(data['startDate'], '2026-12-01');
    expect(data['startAt'], now.millisecondsSinceEpoch);
    await reveal(find.byKey(const ValueKey('review-start')), -250);
    final field = t.widget<TextFormField>(
      find.byKey(const ValueKey('review-start')),
    );
    expect(field.controller!.text, isEmpty);
    expect(find.text('الموضع الحالي 3'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('review-amount')), '1');
    await save();
    expect(repo.plans.firstWhere((r) => r['kind'] == 'review')['data'], {
      ...data,
      'amount': 1,
    });
    await t.tap(find.text('اليوم'));
    await t.pumpAndSettle();
    await t.tap(find.text('تسجيل المراجعة'));
    await t.pumpAndSettle();
    await t.tap(find.text('تسجيل'));
    await t.pumpAndSettle();
    expect((repo.logs.single['data'] as Map)['at'], now.millisecondsSinceEpoch);
  });
  for (final dark in [false, true]) {
    for (final bw in [false, true]) {
      testWidgets('tabs, logs, extra, references dark=$dark bw=$bw', (t) async {
        final repo = MemoryWird()..seed();
        addTearDown(repo.changes.close);
        Portion? opened;
        await t.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.grey,
                brightness: dark ? Brightness.dark : Brightness.light,
                dynamicSchemeVariant: bw
                    ? DynamicSchemeVariant.monochrome
                    : DynamicSchemeVariant.tonalSpot,
              ),
            ),
            home: WirdScreen(
              repository: repo,
              quran: words,
              now: () => DateTime(2026, 11, 30),
              onOpen: (p) => opened = p,
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('لا شيء بعد'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('hifz-reference')));
        expect(opened?.start, '1:17:1');
        expect(opened?.end, '1:18:1');
        await t.tap(find.text('حفظته ✓'));
        await t.pumpAndSettle();
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        expect(find.text('تم الحفظ ✓'), findsOneWidget);
        await t.tap(find.text('زيادة'));
        await t.pumpAndSettle();
        await t.tap(find.text('حفظته ✓'));
        await t.pumpAndSettle();
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        expect((repo.logs.single['data'] as Map)['end'], '1:20:1');
        await t.tap(find.text('تسجيل المراجعة'));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const ValueKey('review-end')), '1');
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        expect((repo.logs.last['data'] as Map)['pages'], [1]);
        await t.tap(find.text('تسجيل المراجعة'));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const ValueKey('review-end')), '3');
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        expect(repo.logs.where((r) => r['kind'] == 'review').length, 1);
        expect((repo.logs.last['data'] as Map)['pages'], [1, 2, 3]);
        await t.tap(find.text('الإحصائيات'));
        await t.pumpAndSettle();
        final pagesCard = find.byKey(const ValueKey('stats-pages'));
        expect(
          find.descendant(of: pagesCard, matching: find.text('صفحات المراجعة')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: pagesCard, matching: find.text('3')),
          findsOneWidget,
        );
        expect(find.textContaining('صفحات المراجعة:'), findsNothing);
        expect(find.byKey(const ValueKey('stats-streak')), findsOneWidget);
        expect(find.text('مراجعة · هذا الأسبوع 1/5'), findsOneWidget);
        expect(find.text('حفظ · هذا الأسبوع 1/5'), findsOneWidget);
        expect(
          t
              .widget<LinearProgressIndicator>(
                find.byKey(const ValueKey('hifz-progress')),
              )
              .value,
          .5,
        );
        if (bw) {
          final color = Theme.of(
            t.element(find.byKey(const ValueKey('stats-streak'))),
          ).colorScheme.primary;
          expect(color.r, color.g);
          expect(color.g, color.b);
        }
        await t.scrollUntilVisible(
          find.byKey(const ValueKey('week-bar-0')),
          250,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey('stats-dashboard')),
            matching: find.byType(Scrollable),
          ),
        );
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('week-bar-0')), findsOneWidget);
        await t.tap(find.text('الخطة'));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('review-from-0')), findsOneWidget);
        repo.plans.first['data'] = {
          'ranges': [
            [2, 4],
          ],
          'amount': 1,
          'days': 3,
        };
        repo.changes.add(const SyncChange({}, false, planner: true));
        await t.pumpAndSettle();
        expect(
          t
              .widget<ChoiceChip>(find.byKey(const ValueKey('review-day-3')))
              .selected,
          isTrue,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('اليوم'));
        await t.pumpAndSettle();
        expect(find.textContaining('1/3'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
  testWidgets(
    'recent review tick persists and remote replacement refreshes it',
    (t) async {
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      repo.logs.add({
        'kind': 'hifz',
        'date': '2026-11-29',
        'data': {'start': '1:17:1', 'end': '1:20:1'},
      });
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: words,
            now: () => DateTime(2026, 11, 30),
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('تمت المراجعة'));
      await t.pumpAndSettle();
      await t.tap(find.text('تمت المراجعة'));
      await t.pumpAndSettle();
      await t.tap(find.text('تسجيل'));
      await t.pumpAndSettle();
      expect((repo.logs.last['data'] as Map)['done'], true);
      repo.logs.last['data'] = {'done': false};
      repo.changes.add(const SyncChange({}, false, planner: true));
      await t.pumpAndSettle();
      expect(
        t.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        false,
      );
    },
  );
  testWidgets(
    'editing a plan preserves logs and continues from the actual endpoint',
    (t) async {
      t.view.physicalSize = const Size(1000, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      repo.logs.add({
        'kind': 'review',
        'date': '2026-11-29',
        'data': {
          'pages': [1, 2],
        },
      });
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: words,
            now: () => DateTime(2026, 11, 30),
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('صفحة \u20663–4\u2069'), findsOneWidget);
      await t.tap(find.text('الخطة'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('review-amount')), '1');
      await t.tap(find.byKey(const ValueKey('review-save')));
      await t.pumpAndSettle();
      expect(repo.logs.single['date'], '2026-11-29');
      expect((repo.logs.single['data'] as Map)['pages'], [1, 2]);
      await t.tap(find.text('اليوم'));
      await t.pumpAndSettle();
      expect(find.text('صفحة 3'), findsOneWidget);
    },
  );
  testWidgets('review dialog keeps the opening date over midnight', (t) async {
    final repo = MemoryWird()..seed();
    addTearDown(repo.changes.close);
    var now = DateTime(2026, 11, 30, 23, 59);
    await t.pumpWidget(
      MaterialApp(
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => now,
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('تسجيل المراجعة'));
    await t.pumpAndSettle();
    now = DateTime(2026, 12, 1);
    await t.tap(find.text('تسجيل'));
    await t.pumpAndSettle();
    expect(repo.logs.single['date'], '2026-11-30');
  });
  testWidgets(
    'showing extra uses the loaded snapshot without recalculating word progress',
    (t) async {
      final repo = MemoryWird()..seed();
      addTearDown(repo.changes.close);
      repo.logs.add({
        'kind': 'hifz',
        'date': '2026-11-30',
        'data': {'start': '1:17:1', 'end': '1:18:1'},
      });
      final counting = CountingQuran(words.words);
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: repo,
            quran: counting,
            now: () => DateTime(2026, 11, 30),
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      final reads = counting.reads;
      await t.tap(find.text('زيادة'));
      await t.pumpAndSettle();
      expect(counting.reads, reads);
    },
  );
  for (final backward in [true, false]) {
    testWidgets(
      'hide disjoint extra and keep done; next day still offers pending portion backward=$backward',
      (t) async {
        final repo = MemoryWird()..seed();
        addTearDown(repo.changes.close);
        repo.plans.last['data'] = {
          'ranges': [
            [1, 1],
            [6, 6],
          ],
          'unit': 'page',
          'recent': 10,
          'days': 5,
        };
        final start = backward ? '1:21:1' : '1:1:1',
            end = backward ? '1:24:1' : '1:4:1';
        repo.logs.add({
          'kind': 'hifz',
          'date': '2026-11-30',
          'data': {'start': start, 'end': end},
        });
        var now = DateTime(2026, 11, 30);
        Portion? opened;
        await t.pumpWidget(
          MaterialApp(
            home: WirdScreen(
              repository: repo,
              quran: words,
              now: () => now,
              onOpen: (p) => opened = p,
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('تم الحفظ ✓'), findsOneWidget);
        expect(find.text('زيادة'), findsNothing);
        expect(find.text('حفظته ✓'), findsNothing);
        expect(repo.logs.length, 1);
        await t.tap(find.byKey(const ValueKey('hifz-reference')));
        expect(opened!.start, start);
        expect(t.takeException(), isNull);
        now = DateTime(2026, 12, 1);
        repo.changes.add(const SyncChange({}, false, planner: true));
        await t.pumpAndSettle();
        expect(find.text('حفظته ✓'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('hifz-reference')));
        expect(opened!.start, backward ? '1:1:1' : '1:21:1');
      },
    );
  }
  testWidgets('empty plan, invalid overlapping ranges, save position', (
    t,
  ) async {
    t.view.physicalSize = const Size(1000, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final repo = MemoryWird();
    addTearDown(repo.changes.close);
    await t.pumpWidget(
      MaterialApp(
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => DateTime(2026, 11, 30),
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('أعدّ الخطة للبدء'), findsOneWidget);
    await t.tap(find.text('الخطة'));
    await t.pumpAndSettle();
    Future<void> type(String key, String value) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.enterText(find.byKey(ValueKey(key)), value);
    }

    Future<void> save(String kind) async {
      await t.ensureVisible(find.byKey(ValueKey('$kind-save')));
      await t.tap(find.byKey(ValueKey('$kind-save')));
      await t.pumpAndSettle();
    }

    await type('review-from-0', '1');
    await type('review-to-0', '4');
    await t.tap(find.byKey(const ValueKey('review-add-range')));
    await t.pumpAndSettle();
    await type('review-from-1', '3');
    await type('review-to-1', '5');
    await save('review');
    expect(find.text('يتداخل مع نطاق آخر'), findsOneWidget);
    expect(repo.plans, isEmpty);
    await type('review-to-1', '605');
    await save('review');
    expect(repo.plans, isEmpty);
    await t.tap(find.byKey(const ValueKey('review-remove-1')));
    await t.pumpAndSettle();
    await save('review');
    await type('hifz-from-0', '5');
    await type('hifz-to-0', '6');
    await save('hifz');
    expect(repo.plans.length, 2);
  });
}
