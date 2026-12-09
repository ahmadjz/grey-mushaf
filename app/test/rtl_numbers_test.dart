import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_screen.dart';

import 'wird_screen_test.dart' show MemoryWird, words;

void expectNumbersLeftToRight(WidgetTester t, Finder text) {
  final rich = find.descendant(of: text, matching: find.byType(RichText));
  final paragraph = t.renderObject<RenderParagraph>(rich);
  final value = paragraph.text.toPlainText();
  final numbers = RegExp(r'\d+').allMatches(value).toList();
  expect(numbers.length, greaterThanOrEqualTo(2));
  final positions = [
    for (final n in numbers)
      paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: n.start, extentOffset: n.end),
          )
          .first
          .left,
  ];
  for (var i = 1; i < positions.length; i++) {
    expect(
      positions[i - 1],
      lessThan(positions[i]),
      reason: 'Rendered numeric order: $value',
    );
  }
}

void main() {
  Future<void> open(WidgetTester t) async {
    final repo = MemoryWird()..seed();
    addTearDown(repo.changes.close);
    t.view.physicalSize = const Size(1000, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Tajawal'),
        home: WirdScreen(
          repository: repo,
          quran: words,
          now: () => DateTime(2026, 12, 9),
          onOpen: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('wird page range glyphs run from first number to last', (
    t,
  ) async {
    await open(t);
    expectNumbersLeftToRight(
      t,
      find.descendant(
        of: find.byKey(const ValueKey('review-reference-0')),
        matching: find.byType(Text),
      ),
    );
  });

  testWidgets(
    'weekly count, progress fraction and week dates keep numeric order',
    (t) async {
      await open(t);
      expectNumbersLeftToRight(t, find.text('هذا الأسبوع 0/5').first);
      await t.tap(find.text('الإحصائيات'));
      await t.pumpAndSettle();
      final fraction = find.byWidgetPredicate(
        (w) => w is Text && (w.data?.startsWith('الحفظ: ') ?? false),
      );
      await t.ensureVisible(fraction);
      expectNumbersLeftToRight(t, fraction);
    },
  );

  testWidgets('week dates keep year month day order in RTL', (t) async {
    await open(t);
    await t.tap(find.text('الإحصائيات'));
    await t.pumpAndSettle();
    final date = find
        .byWidgetPredicate(
          (w) =>
              w is Text &&
              RegExp(r'^\d{4}/\d{1,2}/\d{1,2}$').hasMatch(w.data ?? ''),
        )
        .first;
    await t.ensureVisible(date);
    expectNumbersLeftToRight(t, date);
  });
}
