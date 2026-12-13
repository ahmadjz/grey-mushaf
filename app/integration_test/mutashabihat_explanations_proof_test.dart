import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/mutashabihat_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

import '../test/memory_reveal_store.dart';
import '../test/mutashabihat_explanations_fixture.dart';
import '../test/mutashabihat_gesture_test.dart' show LookupToolbar;
import '../test/word_target.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('download reopens from SQLite and explains the reader lookup', (
    t,
  ) async {
    const location = '2:49:9';
    final section = find.text('وجه الاختلاف');
    Finder row(String ayah) => find.byKey(ValueKey('mutashabihat-ayah-$ayah'));

    final original = (await t.runAsync(getDatabasesPath))!;
    final dir = (await t.runAsync(
      () => Directory.systemTemp.createTemp('mutashabihat-explanations-proof-'),
    ))!;
    MutashabihatRepository? reopened;
    addTearDown(() async {
      await reopened?.close();
      await databaseFactory.setDatabasesPath(original);
      await dir.delete(recursive: true);
      debugPrint('MUTASHABIHAT_EXPLANATIONS_REMOVED ${dir.path}');
    });

    final repo = (await t.runAsync(() async {
      await databaseFactory.setDatabasesPath(dir.path);
      final payload = explanationsPayload();
      final version = payload['version'];
      final bytes = utf8.encode(jsonEncode(payload).padRight(4 * 1024 * 1024));
      final manifest = jsonEncode({
        'schema': 1,
        'version': version,
        'url': 'releases/$version/mutashabihat.json',
        'bytes': bytes.length,
        'sha256': sha256.convert(bytes).toString(),
      });
      final requests = <String>[];
      final download = await MutashabihatRepository.open(
        client: MockClient((request) async {
          final path = request.url.path;
          requests.add(path);
          return path.endsWith('version.json')
              ? http.Response(manifest, 200)
              : http.Response.bytes(bytes, 200);
        }),
      );
      try {
        expect(download.data.version, lessThan(version));
        await download.check();
        expect(download.data.version, version);
        expect(requests, [
          '/datasets/mutashabihat/version.json',
          '/datasets/mutashabihat/releases/$version/mutashabihat.json',
        ]);
      } finally {
        await download.close();
      }
      final cached = await MutashabihatRepository.open(
        client: MockClient((_) async => http.Response('', 503)),
      );
      reopened = cached;
      expect(cached.data.version, version);
      return cached;
    }))!;

    Future<void> showLegacy() async {
      final data = MutashabihatData.decode(
        jsonEncode(explanationsPayload(legacy: true)),
        repo.texts,
        repo.index,
      );
      await t.pumpWidget(
        MaterialApp(
          home: MutashabihatScreen(
            data: data,
            texts: repo.texts,
            index: repo.index,
            location: location,
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> capture(String state) async {
      if (!const bool.fromEnvironment('MUTASHABIHAT_EXPLANATIONS_CAPTURE')) {
        return;
      }
      debugPrint('EXPLANATIONS_APP_CAPTURE $state');
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 3)));
    }

    Future<void> tap(Finder finder) async {
      if (finder.hitTestable().evaluate().isEmpty) {
        await t.ensureVisible(finder);
        await t.pumpAndSettle();
      }
      await t.tap(finder);
      await t.pumpAndSettle();
    }

    final page = repo.index.pageOf(2, 49)!;
    final bundle = (await t.runAsync(() => MushafBundle.open(near: page)))!;
    final word = (bundle.pages[page - 1]['lines'] as List)
        .expand((line) => line['words'] as List)
        .singleWhere((word) => word['location'] == location);
    await t.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
          index: repo.index,
          toolbarSettings: LookupToolbar(),
          mutashabihat: repo,
        ),
      ),
    );
    await t.pumpAndSettle();
    t.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(page - 1);
    await t.pumpAndSettle();
    final target = WordTarget(word['id'] as int);
    await longPressTarget(t, target);
    await t.pumpAndSettle();
    expect(find.byType(MutashabihatScreen), findsNothing);
    await longPressTarget(t, target);
    await t.pumpAndSettle();
    expect(find.byType(MutashabihatScreen), findsOneWidget);
    expect(section, findsOneWidget);
    expect(row('2:49'), findsOneWidget);
    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'السورة')).selected,
      isTrue,
    );
    expect(row('7:141'), findsNothing);
    expect(find.text('نص المؤلف'), findsNothing);
    await capture('collapsed');

    await tap(section);
    expect(find.text('البقرة 49، الأعراف 141'), findsOneWidget);
    expect(find.text('البقرة 49، إبراهيم 6'), findsNWidgets(2));
    expect(row('7:141'), findsNothing);
    expect(row('14:6'), findsNothing);
    final firstQuote = find.text('نص المؤلف').first;
    final firstSummary = find.text('ملخص بالذكاء الاصطناعي').first;
    await tap(firstQuote);
    expect(find.text(milakFirstQuote), findsOneWidget);
    expect(find.text(milakFirstSummary), findsNothing);
    await tap(firstSummary);
    expect(find.text(milakFirstQuote), findsOneWidget);
    expect(find.text(milakFirstSummary), findsOneWidget);
    expect(find.text(milakSecondQuote), findsNothing);
    await capture('expanded');

    await tap(firstQuote);
    expect(find.text(milakFirstQuote), findsNothing);
    expect(find.text(milakFirstSummary), findsOneWidget);
    await tap(section);
    await tap(find.text('القرآن كله'));
    expect(row('2:49'), findsOneWidget);
    await t.scrollUntilVisible(row('7:141'), 160);
    expect(row('7:141'), findsOneWidget);
    await t.scrollUntilVisible(row('14:6'), 160);
    expect(row('14:6'), findsOneWidget);

    Navigator.of(t.element(find.byType(MutashabihatScreen))).pop();
    await t.pumpAndSettle();
    await t.runAsync(repo.close);
    await showLegacy();
    expect(section, findsNothing);
    await tap(find.text('القرآن كله'));
    expect(row('2:49'), findsOneWidget);
    await t.scrollUntilVisible(row('7:141'), 160);
    expect(row('7:141'), findsOneWidget);
    expect(find.text('ملاك التأويل'), findsNothing);
    await capture('no-explanations');
    await t.scrollUntilVisible(row('14:6'), 160);
    expect(row('14:6'), findsOneWidget);
  });
}
