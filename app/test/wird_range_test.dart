import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/page_ink.dart';
import 'package:greymushaf/wird_highlight.dart';

import 'memory_reveal_store.dart';

void main() {
  test('inclusive ayah range spans lines and surahs in all themes; search remains single ayah', () {
    final ink = PageInkController(MemoryRevealStore());
    final text = TextPainter(textDirection: TextDirection.rtl);
    addTearDown(text.dispose);
    addTearDown(ink.dispose);
    for (var i = 0; i < 4; i++) {
      ink.words.add(
        InkWord(
          id: i,
          location: ['1:6:1', '1:7:1', '2:1:1', '2:2:1'][i],
          box: Rect.fromLTWH(10, i * 20, 50, 10),
          ink: Rect.zero,
          band: Rect.fromLTWH(0, i * 20, 100, 15),
          origin: Offset.zero,
          paragraphOffset: Offset.zero,
          localInk: Rect.zero,
          paragraph: text,
          fontSize: 12,
        ),
      );
    }
    final single = ValueNotifier<({int page, int surah, int ayah})?>((
      page: 1,
      surah: 1,
      ayah: 6,
    ));
    final range = ValueNotifier<AyahRange?>(
      const AyahRange(firstPage: 1, lastPage: 2, start: '1:7:1', end: '2:1:9'),
    );
    addTearDown(single.dispose);
    addTearDown(range.dispose);
    for (final dark in [false, true]) {
      for (final bw in [false, true]) {
        final painter = AyahShadePainter(
          ink: ink,
          page: 1,
          highlight: single,
          range: range,
          dark: dark,
          blackWhite: bw,
        );
        expect(painter.runs().length, 2);
        expect(painter.runs().first.top, 20);
        expect(painter.shade.r == painter.shade.b, bw);
        expect(
          AyahShadePainter(
            ink: ink,
            page: 3,
            highlight: single,
            range: range,
            dark: dark,
          ).runs(),
          isEmpty,
        );
      }
    }
    range.value = null;
    expect(
      AyahShadePainter(
        ink: ink,
        page: 1,
        highlight: single,
        range: range,
        dark: false,
      ).runs().single.top,
      0,
    );
  });
}
