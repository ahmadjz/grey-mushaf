import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/mutashabihat_screen.dart';
import 'package:greymushaf/quran_index.dart';

import 'mutashabihat_explanations_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ({QuranCells texts, QuranIndex index}) fixture;
  setUpAll(() async {
    fixture = await loadExplanationFixture();
  });

  final section = find.text('وجه الاختلاف');
  final quotes = find.text('نص المؤلف');
  final summaries = find.text('ملخص بالذكاء الاصطناعي');
  final milak = find.text('ملاك التأويل');
  Finder row(String ayah) => find.byKey(ValueKey('mutashabihat-ayah-$ayah'));

  MutashabihatData decode(Map<String, dynamic> payload) =>
      MutashabihatData.decode(
        jsonEncode(payload),
        fixture.texts,
        fixture.index,
      );

  Future<void> tap(WidgetTester t, Finder finder) async {
    if (finder.evaluate().isEmpty) await t.scrollUntilVisible(finder, 150);
    if (finder.hitTestable().evaluate().isEmpty) {
      await t.ensureVisible(finder);
      await t.pumpAndSettle();
    }
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Future<void> show(
    WidgetTester t,
    String location, {
    bool legacy = false,
    bool malformed = false,
  }) async {
    final data = decode(
      explanationsPayload(legacy: legacy, malformed: malformed),
    );
    await t.pumpWidget(
      MaterialApp(
        home: MutashabihatScreen(
          key: ValueKey(location),
          data: data,
          texts: fixture.texts,
          index: fixture.index,
          location: location,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('R223–R225 scope, placement, filters and independent parts', (
    t,
  ) async {
    await show(t, '2:49:9');
    final origin = row('2:49');
    expect(origin, findsOneWidget);
    expect(section, findsOneWidget);
    expect(t.getTopLeft(origin).dy, lessThan(t.getTopLeft(section).dy));
    expect(
      t.getTopLeft(section).dy,
      lessThan(t.getTopLeft(find.text('السورة')).dy),
    );
    expect(find.widgetWithText(ChoiceChip, 'السورة'), findsOneWidget);
    expect(row('7:141'), findsNothing);
    expect(milak, findsNothing);

    await tap(t, section);
    expect(milak, findsNWidgets(2));
    expect(find.text('درة التنزيل'), findsOneWidget);
    expect(find.text('كشف المعاني'), findsOneWidget);
    expect(find.text('البرهان'), findsOneWidget);
    expect(find.text('البقرة 49، الأعراف 141'), findsOneWidget);
    expect(find.text('البقرة 49، إبراهيم 6'), findsNWidgets(2));
    expect(find.text('البقرة 49، الأعراف 141، إبراهيم 6'), findsOneWidget);
    expect(find.text('عنوان الكتاب'), findsNothing);
    expect(row('7:141'), findsNothing);
    expect(row('14:6'), findsNothing);
    expect(find.text(milakFirstQuote), findsNothing);
    expect(find.text(milakFirstSummary), findsNothing);

    await tap(t, quotes.at(0));
    expect(find.text(milakFirstQuote), findsOneWidget);
    expect(find.text(milakFirstSummary), findsNothing);
    expect(find.text(milakSecondQuote), findsNothing);
    await tap(t, summaries.at(0));
    await tap(t, quotes.at(1));
    expect(find.text(milakFirstQuote), findsOneWidget);
    expect(find.text(milakFirstSummary), findsOneWidget);
    expect(find.text(milakSecondQuote), findsOneWidget);
    expect(find.text(milakSecondSummary), findsNothing);
    await tap(t, quotes.at(0));
    expect(find.text(milakFirstQuote), findsNothing);
    expect(find.text(milakSecondQuote), findsOneWidget);
    expect(find.text(milakFirstSummary), findsOneWidget);

    await tap(t, find.text('القرآن كله'));
    await t.scrollUntilVisible(row('14:6'), 250);
    expect(row('7:141'), findsOneWidget);
    final otherRow = t.widget<ListTile>(row('7:141'));
    final otherText = (otherRow.subtitle as Text).textSpan!.toPlainText();
    final cells = fixture.texts.cells['7:141']!;
    expect(
      otherText,
      [for (var i = 1; i <= cells.length; i++) cells['$i']].join(' '),
    );
    expect(otherRow.onTap, isNotNull);
    expect(find.descendant(of: row('7:141'), matching: milak), findsNothing);

    final position = t.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(0);
    await t.pumpAndSettle();
    expect(origin, findsOneWidget);
    expect(t.widget<ListTile>(origin).onTap, isNull);
    expect(find.text(milakFirstSummary), findsOneWidget);
    expect(find.text(milakSecondQuote), findsOneWidget);
    await tap(t, section);
    expect(find.text(milakFirstSummary), findsNothing);
    await tap(t, section);
    expect(find.text(milakFirstSummary), findsOneWidget);
    await tap(t, summaries.at(0));
    expect(find.text(milakFirstSummary), findsNothing);
    expect(find.text(milakSecondQuote), findsOneWidget);
  });

  testWidgets(
    'malformed items drop individually and citation scope is checked',
    (t) async {
      await show(t, '2:49:9', malformed: true);
      await tap(t, section);
      expect(quotes, findsNWidgets(5));
      expect(milak, findsNWidgets(2));
      expect(find.text('درة التنزيل'), findsOneWidget);
      expect(find.text('البقرة 49، الأعراف 141'), findsOneWidget);

      await show(t, '7:141:9', malformed: true);
      await tap(t, section);
      expect(quotes, findsNWidgets(2));
      expect(milak, findsOneWidget);
      expect(find.text('درة التنزيل'), findsNothing);
      expect(find.text('البقرة 49، الأعراف 141'), findsOneWidget);
      expect(find.text('البقرة 49، الأعراف 141، إبراهيم 6'), findsOneWidget);
    },
  );

  testWidgets('lookup is per word and omits the section without coverage', (
    t,
  ) async {
    await show(t, '2:49:13');
    await tap(t, section);
    expect(quotes, findsOneWidget);
    expect(find.text('عنوان الكتاب'), findsOneWidget);
    expect(find.textContaining('اسم المؤلف'), findsNothing);
    expect(milak, findsNothing);

    await show(t, '2:49:14');
    expect(section, findsNothing);
    await tap(t, find.text('القرآن كله'));
    expect(row('4:25'), findsOneWidget);
    expect(section, findsNothing);

    await show(t, '4:25:3');
    await tap(t, section);
    final bookHeader = find.widgetWithText(ListTile, 'كشف المعاني');
    expect(
      t.widget<ListTile>(bookHeader).subtitle,
      isA<Text>().having((text) => text.data, 'covered ayah', 'النساء 25'),
    );
    expect(row('4:25'), findsOneWidget);

    await show(t, '2:49:9', legacy: true);
    expect(section, findsNothing);
    await tap(t, find.text('القرآن كله'));
    await t.scrollUntilVisible(row('7:141'), 160);
    expect(row('7:141'), findsOneWidget);
  });

  test('an unknown book with an empty title part falls back to the whole reference', () {
    final payload = explanationsPayload();
    final entries = payload['entries'] as List<Map<String, dynamic>>;
    final entry = entries.singleWhere(
      (entry) => entry['id'] == 'different-word',
    );
    (entry['sources'] as List<Map<String, String>>).single['ref'] = 'مؤلف، ';

    expect(
      decode(payload).explanationsAt('2:49:13').map((item) => item.bookTitle),
      ['مؤلف،'],
    );
  });

  test('an unknown book with a title-only reference keeps its explanation', () {
    final payload = explanationsPayload();
    final entries = payload['entries'] as List<Map<String, dynamic>>;
    final entry = entries.singleWhere(
      (entry) => entry['id'] == 'different-word',
    );
    (entry['sources'] as List<Map<String, String>>).single['ref'] =
        '  عنوان مستقل  ';

    expect(
      decode(payload).explanationsAt('2:49:13').map((item) => item.bookTitle),
      ['عنوان مستقل'],
    );
  });

  test('explicit null explanations preserve places and other entries', () {
    final data = decode(explanationsPayload(nullExplanations: true));
    expect(data.explanationsAt('7:141:9'), isEmpty);
    expect(data.places('7:141:9').keys, containsAll(['2:49', '7:141', '14:6']));
    expect(data.explanationsAt('2:49:9').map((item) => item.bookTitle), [
      'البرهان',
    ]);
  });

  test('additional explanation metadata preserves the known fields', () {
    final payload = explanationsPayload();
    final entry = (payload['entries'] as List<Map<String, dynamic>>).first;
    (entry['explanations'].first as Map<String, Object>)['metadata'] = {
      'question': 1,
    };

    final item = decode(payload).explanationsAt('7:141:9').first;
    expect(item.bookTitle, 'ملاك التأويل');
    expect(item.quote, milakFirstQuote);
    expect(item.summary, milakFirstSummary);
  });
}
