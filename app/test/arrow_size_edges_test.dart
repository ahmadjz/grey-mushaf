import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'word_target.dart';

class CountingStore extends MemoryRevealStore {
  final actions = <Object>[];
  @override
  Future<void> save(WordAction action) {
    actions.add(action);
    return super.save(action);
  }

  @override
  Future<void> saveMark(MarkAction action) {
    actions.add(action);
    return super.saveMark(action);
  }
}

void screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

List<Map<String, dynamic>> ayahWords(Map<String, dynamic> page) => [
  for (final line in page['lines'] as List)
    if (line['type'] == 'ayah')
      for (final word in line['words'] as List) word as Map<String, dynamic>,
];

const dim = Color(0xFFB0B0B0);
const ink = Color(0xFF000000);

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(3).toList());

  Future<TestSettings> open(
    WidgetTester tester, {
    TestSettings? settings,
    MemoryRevealStore? store,
  }) async {
    final used = settings ?? TestSettings();
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: store ?? MemoryRevealStore(),
          settings: used,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return used;
  }

  Future<void> leaveSettings(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pumpAndSettle();
    if (find.byKey(const ValueKey('top-bar')).evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(3, 450));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('arrow size slider previews live and saves the dropped size', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final settings = await open(tester);
    expect(tester.getSize(find.byKey(const ValueKey('arrow-next'))).width, 52);
    await openMenuItem(tester, 'الإعدادات');
    final finder = find.byKey(const ValueKey('arrow-size-slider'));
    await tester.ensureVisible(finder);
    var slider = tester.widget<Slider>(finder);
    expect((slider.min, slider.max, slider.value), (44, 96, 52));
    slider.onChanged!(80);
    await tester.pump();
    expect(
      tester.getSize(find.byKey(const ValueKey('arrow-size-sample'))).width,
      80,
    );
    expect(settings.arrowSize, isNull);
    tester.widget<Slider>(finder).onChangeEnd!(80);
    await tester.pumpAndSettle();
    expect(settings.arrowSize, 80);
    await leaveSettings(tester);
    expect(tester.getSize(find.byKey(const ValueKey('arrow-next'))).width, 80);
  });

  testWidgets('a tablet starts with 72 px arrows', (tester) async {
    screen(tester, const Size(1200, 1600));
    await open(tester);
    expect(tester.getSize(find.byKey(const ValueKey('arrow-next'))).width, 72);
  });

  testWidgets('a saved corner spot stays on screen at the largest size', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final settings = TestSettings()
      ..arrowSize = 96
      ..arrowSpots['portrait-next'] = const Offset(1, 1)
      ..arrowSpots['portrait-previous'] = Offset.zero;
    await open(tester, settings: settings);
    for (final name in ['arrow-next', 'arrow-previous']) {
      final rect = tester.getRect(find.byKey(ValueKey(name)));
      expect(rect.width, 96);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(411));
      expect(rect.bottom, lessThanOrEqualTo(914));
    }
  });

  testWidgets('edge words show in text colour without recording anything', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final store = CountingStore();
    final settings = await open(tester, store: store);
    final words = ayahWords(pages[0]);
    final first = WordTarget(words.first['id'] as int);
    final last = WordTarget(words[words.length - 2]['id'] as int);
    final number = WordTarget(words.last['id'] as int);
    final middle = WordTarget(words[3]['id'] as int);
    await waitForCachedInk(tester, first);
    expect(await wordColor(tester, first), dim);
    final numberBefore = await wordColor(tester, number);

    await openMenuItem(tester, 'الإعدادات');
    final toggle = find.text('إظهار أول وآخر كلمة في الصفحة');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(settings.pageEdges, isTrue);
    await leaveSettings(tester);

    await waitForCachedInk(tester, first);
    expect(await wordColor(tester, first), ink);
    expect(await wordColor(tester, last), ink);
    expect(await wordColor(tester, number), numberBefore);
    expect(await wordColor(tester, middle), dim);
    expect(testSemantics(tester, first).label, contains('ظاهر'));

    await tapTarget(tester, first);
    await tester.pumpAndSettle();
    expect(store.actions, isEmpty);
    expect(store.states, isEmpty);

    await openMenuItem(tester, 'الإعدادات');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await leaveSettings(tester);
    await waitForCachedInk(tester, first);
    expect(await wordColor(tester, first), dim);
  });

  testWidgets('a long-press on an edge word records no reveal', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final words = ayahWords(pages[0]);
    final store = CountingStore();
    await open(tester, store: store, settings: TestSettings()..pageEdges = true);
    for (final word in [words.first, words[words.length - 2]]) {
      await longPressTarget(tester, WordTarget(word['id'] as int));
      await tester.pumpAndSettle();
    }
    expect(store.actions, isEmpty);
    await longPressTarget(tester, WordTarget(words[3]['id'] as int));
    await tester.pumpAndSettle();
    expect(store.actions.whereType<WordAction>().single.black, isTrue);
  });

  testWidgets('a revealed edge word is not greyed while the setting is on', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final words = ayahWords(pages[0]);
    final key = wordKey(words.first['location'] as String);
    final store = CountingStore();
    await store.save(WordAction(key, true));
    store.actions.clear();
    await open(
      tester,
      store: store,
      settings: TestSettings()..pageEdges = true,
    );
    await tapTarget(tester, WordTarget(words.first['id'] as int));
    await tester.pumpAndSettle();
    expect(store.actions, isEmpty);
    expect(store.state(key), (black: true, count: 1));
  });

  testWidgets('marks on an edge word still clear but its reveal stays', (
    tester,
  ) async {
    screen(tester, const Size(411, 914));
    final words = ayahWords(pages[0]);
    final key = wordKey(words.first['location'] as String);
    final store = CountingStore();
    await store.save(WordAction(key, true));
    await store.saveMark(
      MarkAction(key, MarkKind.line, (
        style: MarkStyle.values.first,
        color: MarkColor.red,
      )),
    );
    store.actions.clear();
    await open(
      tester,
      store: store,
      settings: TestSettings()..pageEdges = true,
    );
    await tapTarget(tester, WordTarget(words.first['id'] as int));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('ظاهر'), findsNothing);
    await tester.tap(find.text('مسح الكل'));
    await tester.pumpAndSettle();
    expect(store.marks(key).line, isNull);
    expect(store.state(key), (black: true, count: 1));
    expect(store.actions.whereType<WordAction>(), isEmpty);
  });
}
