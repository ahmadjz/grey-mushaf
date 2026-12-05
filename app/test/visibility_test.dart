import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/page_ink.dart';
import 'package:greymushaf/reveal_store.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'word_target.dart';

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(2).toList());
  for (final dark in [false, true]) {
    for (final bw in [false, true]) {
      testWidgets(
        'visibility preserves saved grey and reaches both ends dark=$dark bw=$bw',
        (tester) async {
          final settings = TestSettings()..blackWhite = bw;
          await tester.pumpWidget(
            MaterialApp(
              home: Reader(
                pages: pages,
                store: MemoryRevealStore(),
                settings: settings,
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (dark) await openMenuItem(tester, 'الوضع الليلي');
          await openMenuItem(tester, 'الإعدادات');
          var slider = tester.widget<Slider>(
            find.byKey(const ValueKey('visibility-slider')),
          );
          expect(slider.min, 0);
          expect(slider.max, 255);
          expect(slider.value, dark ? 80 : 79);
          for (final visibility in [0.0, 255.0]) {
            slider.onChanged!(visibility);
            slider.onChangeEnd!(visibility);
            await tester.pumpAndSettle();
            await tester.pageBack();
            await tester.pumpAndSettle();
            expect(
              await wordColor(tester, const WordTarget(1)),
              (visibility == 0) == dark ? Colors.black : Colors.white,
            );
            expect(settings.greyLevel, dark ? 176 : 255 - visibility.toInt());
            expect(settings.darkLevel, dark ? visibility.toInt() : 80);
            await openMenuItem(tester, 'الإعدادات');
            slider = tester.widget<Slider>(
              find.byKey(const ValueKey('visibility-slider')),
            );
            expect(slider.value, visibility);
          }
        },
      );
    }
  }

  testWidgets('full visibility paints each glyph exactly once', (tester) async {
    final store = MemoryRevealStore();
    await store.save(WordAction(wordKey('1:1:1'), true));
    final model = PageInkController(store);
    Widget page() => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 200,
          height: 40,
          child: PaintedInkPage(
            controller: model,
            child: PaintedWordLine(
              controller: model,
              words: const [
                {'id': 1, 'location': '1:1:1', 'text': 'one'},
              ],
              metrics: const {1: (width: 3.0, left: .2, right: 2.8)},
              fontSize: 10,
              height: 40,
              inkHeight: 20,
              baseline: 25,
              centered: true,
              style: const TextStyle(
                fontSize: 10,
                height: 1,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    final once = await wordPixels(tester, const WordTarget(1));
    model.dim = model.foreground;
    model.changed();
    await tester.pumpAndSettle();
    final full = await wordPixels(tester, const WordTarget(1));
    expect(full.rgba, orderedEquals(once.rgba));
    await tester.pumpWidget(const SizedBox());
    model.dispose();
  });
}
