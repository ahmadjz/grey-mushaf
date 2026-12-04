import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/wird_screen.dart';

import 'black_white_test.dart' show BlackWhiteSettings, isGrey;
import 'memory_reveal_store.dart';
import 'wird_screen_test.dart' show MemoryWird;

void main() {
  for (final dark in [false, true]) {
    for (final bw in [false, true]) {
      testWidgets(
        'reader menu, Back position, portion target and shade dark=$dark bw=$bw',
        (t) async {
          t.view.physicalSize = const Size(411, 914);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final bundle = (await t.runAsync(() => MushafBundle.open()))!;
          final quran = QuranWords([
            for (final p in bundle.pages.where((p) => p['lines'] != null))
              ...QuranWords.page(p),
          ]);
          final repo = MemoryWird();
          addTearDown(repo.changes.close);
          repo.plans.add({
            'kind': 'hifz',
            'data': {
              'ranges': [
                [2, 2],
              ],
              'unit': 'half',
              'recent': 10,
              'days': 5,
            },
          });
          final settings = BlackWhiteSettings(blackWhite: bw)..darkMode = dark;
          await t.pumpWidget(
            MaterialApp(
              home: Reader(
                pages: bundle.pages,
                bundle: bundle,
                store: MemoryRevealStore(),
                settings: settings,
                wird: repo,
                loadWird: () async => quran,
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
            await t.pumpAndSettle();
          }

          await open();
          expect(
            Theme.of(t.element(find.byType(WirdScreen))).brightness,
            dark ? Brightness.dark : Brightness.light,
          );
          await t.pageBack();
          await t.pumpAndSettle();
          expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
          await open();
          final expected = WirdPlanner(
            quran,
            now: DateTime.now,
          ).nextHifz(HifzPlan([PageRange(2, 2)], HifzUnit.half, 10), [])!;
          await t.tap(find.byKey(const ValueKey('hifz-reference')));
          await t.pumpAndSettle();
          final painter =
              t
                      .widget<CustomPaint>(
                        find.byKey(const ValueKey('ayah-shade-2')),
                      )
                      .painter!
                  as AyahShadePainter;
          expect(painter.range!.value!.start, expected.start);
          expect(painter.range!.value!.end, expected.end);
          expect(painter.runs().length, greaterThan(1));
          expect(isGrey(painter.shade), bw);
          expect(painter.dark, dark);
          await t.pumpWidget(const SizedBox());
        },
      );
    }
  }
}
