import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/mutashabihat_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'memory_reveal_store.dart';
import 'mutashabihat_explanations_fixture.dart';

class MemoryMutashabihatCache implements MutashabihatCache {
  CachedMutashabihat? value;
  bool failSave = false;
  @override
  Future<CachedMutashabihat?> read() async => value;
  @override
  Future<void> save(CachedMutashabihat next) async {
    if (failSave) throw StateError('disk full');
    value = next;
  }

  @override
  Future<void> close() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const datasetPath = '/datasets/mutashabihat';
  const manifestPath = '$datasetPath/version.json';
  String payloadPath(int version) =>
      '$datasetPath/releases/$version/mutashabihat.json';
  late MutashabihatRepository repo;
  late MemoryMutashabihatCache cache;
  late List<String> requests;
  Completer<void>? heldManifest;
  late int version;
  late String failure;
  void Function(Map)? mutatePayload;
  void Function(Map)? mutateManifest;

  Future<MutashabihatRepository> open() => MutashabihatRepository.open(
    assets: rootBundle,
    cache: cache,
    client: MockClient((request) async {
      final path = request.url.path;
      requests.add(path);
      if (heldManifest case final hold? when path == manifestPath) {
        await hold.future;
      }
      if (failure == 'offline') throw const SocketException('offline');
      final payload = jsonDecode(
        File('assets/mutashabihat/mutashabihat.json').readAsStringSync(),
      ) as Map;
      payload['version'] = version;
      mutatePayload?.call(payload);
      final bytes = utf8.encode(jsonEncode(payload));
      final manifest = {
        'schema': 1,
        'version': version,
        'url': 'releases/$version/mutashabihat.json',
        'bytes': bytes.length,
        'sha256': failure == 'hash'
            ? '0' * 64
            : sha256.convert(bytes).toString(),
      };
      mutateManifest?.call(manifest);
      if (failure == 'schema') manifest['schema'] = 999;
      if (failure == 'url') manifest['url'] = 'https://other.invalid/data';
      if (failure == 'size') manifest['bytes'] = bytes.length + 1;
      return path == manifestPath
          ? http.Response(jsonEncode(manifest), 200)
          : http.Response.bytes(bytes, 200);
    }),
  );

  final chosenSurahs = find.widgetWithText(ChoiceChip, 'سور مختارة');
  final surahSearch = find.byKey(const ValueKey('mutashabihat-surah-search'));
  Finder surahRow(int number) =>
      find.byKey(ValueKey('mutashabihat-surah-$number'));

  Future<void> openSurahPicker(WidgetTester t) async {
    await t.tap(chosenSurahs);
    await t.pumpAndSettle();
  }

  Future<void> showSurahPicker(WidgetTester t) async {
    repo = (await t.runAsync(open))!;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: MutashabihatScreen(
          data: repo.data,
          texts: repo.texts,
          index: repo.index,
          location: '16:127:6',
        ),
      ),
    );
    await t.pumpAndSettle();
    await openSurahPicker(t);
  }

  setUp(() {
    cache = MemoryMutashabihatCache();
    requests = [];
    heldManifest = null;
    version = 2;
    failure = '';
    mutatePayload = null;
    mutateManifest = null;
  });

  tearDown(() async => repo.close());

  test('offline bundle uses exact app cells and explicit diffs only', () async {
    repo = await open();
    failure = 'offline';
    await repo.check();
    expect(repo.data.version, 1);
    expect(repo.texts.cells['8:15']!['1'], contains('يَا'));
    expect(repo.data.places('12:11:10').keys, containsAll(['12:11', '12:12']));
    expect(
      repo.data.places('12:11:10').values.every((diff) => diff.isEmpty),
      isTrue,
    );
    expect(repo.data.places('2:281:17').isEmpty, isTrue);
    expect(repo.data.entries.length, 7);
  });

  test(
    'a fresh open shortly after an upgrade checks and installs again',
    () async {
      repo = await open();
      await repo.check();
      expect(repo.data.version, 2);
      expect(requests, [manifestPath, payloadPath(2)]);
      await repo.close();

      version = 3;
      repo = await open();
      expect(repo.data.version, 2);
      await repo.check();
      expect(requests, [
        manifestPath,
        payloadPath(2),
        manifestPath,
        payloadPath(3),
      ]);
      expect(repo.data.version, 3);
    },
  );

  testWidgets('resuming the reader checks again in the same process', (
    t,
  ) async {
    repo = (await t.runAsync(open))!;
    await t.runAsync(repo.check);
    expect(repo.data.version, 2);
    final bundle = (await t.runAsync(MushafBundle.open))!;
    await t.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
          mutashabihat: repo,
        ),
      ),
    );
    await t.pumpAndSettle();

    version = 3;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(requests, [manifestPath, payloadPath(2)]);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(requests, [
      manifestPath,
      payloadPath(2),
      manifestPath,
      payloadPath(3),
    ]);
    expect(repo.data.version, 3);
  });

  test(
    'overlapping checks share one manifest and one payload request',
    () async {
      repo = await open();
      final held = heldManifest = Completer<void>();
      final checks = [repo.check(), repo.check()];
      held.complete();
      await Future.wait(checks);
      expect(requests, [manifestPath, payloadPath(2)]);
      expect(repo.data.version, 2);
    },
  );

  test('equal and older releases only fetch the manifest', () async {
    repo = await open();
    await repo.check();
    requests.clear();
    await repo.check();
    version = 1;
    await repo.check();
    expect(requests, [manifestPath, manifestPath]);
    expect(repo.data.version, 2);
  });

  test(
    'malformed explanations preserve the download and cached release',
    () async {
      mutatePayload = (payload) =>
          payload.addAll(explanationsPayload(malformed: true));
      repo = await open();
      await repo.check();
      expect(repo.data.version, 2);
      expect(repo.data.explanationsAt('2:49:9'), hasLength(5));
      expect(repo.data.explanationsAt('2:49:14'), isEmpty);
      expect(cache.value, isNotNull);

      await repo.close();
      repo = await open();
      expect(repo.data.version, 2);
      expect(repo.data.explanationsAt('7:141:9'), hasLength(2));
    },
  );

  for (final problem in ['offline', 'hash', 'schema', 'url', 'size', 'save']) {
    test('$problem keeps last good bytes and the next check retries', () async {
      repo = await open();
      await repo.check();
      final good = cache.value;
      version = 3;
      failure = problem;
      cache.failSave = problem == 'save';
      await repo.check();
      expect(repo.data.version, 2);
      expect(cache.value, same(good));
      expect(requests.skip(2), [
        manifestPath,
        if (problem == 'hash' || problem == 'size' || problem == 'save')
          payloadPath(3),
      ]);
      final count = requests.length;
      failure = '';
      cache.failSave = false;
      await repo.check();
      expect(requests.skip(count), [manifestPath, payloadPath(3)]);
      expect(repo.data.version, 3);
    });
  }

  for (final problem in [
    'kind',
    'source type',
    'null diff',
    'orphan source ids',
    'orphan evidence',
  ]) {
    test(
      'correctly hashed invalid $problem preserves last good copy',
      () async {
        repo = await open();
        await repo.check();
        final good = cache.value;
        version = 3;
        mutatePayload = (raw) {
          final entry = raw['entries'][0] as Map;
          final member = entry['members'][0] as Map;
          switch (problem) {
            case 'kind':
              entry['kind'] = 'guessed';
            case 'source type':
              entry['sources'][0]['type'] = 'algorithm';
            case 'null diff':
              member['diff'] = null;
            case 'orphan source ids':
              member.remove('diff');
              member['diff_source_ids'] = member['source_ids'];
            case 'orphan evidence':
              member.remove('diff');
              member['diff_evidence'] = 'orphan';
          }
        };
        await repo.check();
        expect(requests.skip(2), [manifestPath, payloadPath(3)]);
        expect(repo.data.version, 2);
        expect(cache.value, same(good));
      },
    );
  }

  for (final section in [
    'manifest',
    'release',
    'entry',
    'source',
    'member',
    'diff',
  ]) {
    final fields = switch (section) {
      'manifest' => ['schema', 'version', 'url', 'bytes', 'sha256'],
      'release' => [
        'schema',
        'version',
        'word_system',
        'entries',
        'by_word',
        'by_surah',
      ],
      'entry' => ['id', 'kind', 'status', 'sources', 'members'],
      'source' => ['id', 'type', 'ref', 'locator'],
      'member' => ['ayah', 'ranges', 'source_ids'],
      _ => ['diff', 'diff_source_ids', 'diff_evidence'],
    };
    for (final field in fields) {
      for (final omit in [false, true]) {
        test(
          '$section $field ${omit ? 'omitted' : 'null'} keeps last good',
          () async {
            repo = await open();
            await repo.check();
            final good = cache.value;
            version = 3;
            void mutate(Map raw) {
              final Map target = switch (section) {
                'manifest' || 'release' => raw,
                'entry' => raw['entries'][0] as Map,
                'source' => raw['entries'][0]['sources'][0] as Map,
                'member' => raw['entries'][0]['members'][0] as Map,
                _ =>
                  (raw['entries'] as List)
                          .expand((e) => e['members'] as List)
                          .firstWhere((m) => (m as Map).containsKey('diff'))
                      as Map,
              };
              if (omit) {
                target.remove(field);
              } else {
                target[field] = null;
              }
            }

            if (section == 'manifest') {
              mutateManifest = mutate;
            } else {
              mutatePayload = mutate;
            }
            await repo.check();
            expect(requests.skip(2), [
              manifestPath,
              if (section != 'manifest') payloadPath(3),
            ]);
            expect(repo.data.version, 2);
            expect(cache.value, same(good));
          },
        );
      }
    }
  }
  for (final omit in [false, true]) {
    test(
      'optional note ${omit ? 'omitted is valid' : 'null is invalid'}',
      () async {
        repo = await open();
        mutatePayload = (raw) {
          final entry = raw['entries'][0] as Map;
          if (omit) {
            entry.remove('note');
          } else {
            entry['note'] = null;
          }
        };
        await repo.check();
        expect(repo.data.version, omit ? 2 : 1);
      },
    );
  }

  testWidgets('HTTP timeout retains last good and allows retry', (t) async {
    repo = (await t.runAsync(open))!;
    await t.runAsync(repo.check);
    final good = cache.value;
    await repo.close();
    final held = Completer<http.Response>();
    var calls = 0;
    repo = (await t.runAsync(
      () => MutashabihatRepository.open(
        cache: cache,
        client: MockClient((_) {
          calls++;
          return held.future;
        }),
      ),
    ))!;
    var finished = false;
    final check = repo.check().then((_) => finished = true);
    await t.pump();
    await t.pump(const Duration(seconds: 16));
    final timedOut = finished;
    held.complete(http.Response('', 503));
    await t.pump();
    await check;
    expect(timedOut, isTrue);
    expect(repo.data.version, 2);
    expect(cache.value, same(good));
    await repo.check();
    expect(calls, 2);
  });

  test(
    'corrupt cache falls back and missing cell or forged index is rejected',
    () async {
      cache.value = CachedMutashabihat('{}', Uint8List.fromList([0]));
      repo = await open();
      expect(repo.data.version, 1);
      final raw = jsonDecode(
        File('assets/mutashabihat/mutashabihat.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      raw['by_word']['1:1:1'] = ['yusuf-guardians'];
      expect(
        () => MutashabihatData.decode(jsonEncode(raw), repo.texts, repo.index),
        throwsFormatException,
      );
      final missing = QuranCells.fromJson({
        '1:1': {'1': 'بسم'},
      });
      expect(
        () => MutashabihatData.decode(
          File('assets/mutashabihat/mutashabihat.json').readAsStringSync(),
          missing,
          repo.index,
        ),
        throwsFormatException,
      );
    },
  );

  testWidgets('R184 filters never remove or repeat origin; R185 no sources', (
    t,
  ) async {
    repo = (await t.runAsync(open))!;
    await t.pumpWidget(
      MaterialApp(
        home: MutashabihatScreen(
          data: repo.data,
          texts: repo.texts,
          index: repo.index,
          location: '16:127:6',
        ),
      ),
    );
    await t.pumpAndSettle();
    final origin = find.byKey(const ValueKey('mutashabihat-origin'));
    expect(origin, findsOneWidget);
    expect(
      find.byKey(const ValueKey('mutashabihat-ayah-16:127')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('mutashabihat-ayah-27:70')), findsNothing);
    await t.tap(find.text('القرآن كله'));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('mutashabihat-ayah-27:70')),
      findsOneWidget,
    );
    await t.tap(find.text('سور مختارة'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mutashabihat-surah-1')));
    await t.tap(find.text('تم'));
    await t.pumpAndSettle();
    expect(origin, findsOneWidget);
    expect(
      find.byKey(const ValueKey('mutashabihat-ayah-16:127')),
      findsOneWidget,
    );
    expect(find.text('لا توجد متشابهات ضمن السور المختارة'), findsOneWidget);
    expect(find.textContaining('owner'), findsNothing);
    expect(find.textContaining('المصدر'), findsNothing);
    expect(find.textContaining('memorizer'), findsNothing);
    await t.pumpWidget(
      MaterialApp(
        home: MutashabihatScreen(
          key: const ValueKey('fresh'),
          data: repo.data,
          texts: repo.texts,
          index: repo.index,
          location: '1:1:1',
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('mutashabihat-origin')), findsOneWidget);
    expect(find.text('لا توجد متشابهات مسجلة لهذه الكلمة'), findsOneWidget);
  });

  testWidgets('surah picker searches names and numbers and keeps picks', (
    t,
  ) async {
    await showSurahPicker(t);
    expect(surahSearch, findsOneWidget);
    expect(t.testTextInput.isVisible, isFalse);

    Future<void> search(String query) async {
      await t.enterText(surahSearch, query);
      await t.pumpAndSettle();
    }

    Future<void> tap(Finder finder) async {
      await t.tap(finder);
      await t.pumpAndSettle();
    }

    await search('اسراء');
    expect(surahRow(17), findsOneWidget);
    expect(surahRow(1), findsNothing);
    await search('بَقَرَه');
    await tap(surahRow(2));

    for (final query in ['غير مطابقة', '0', '115']) {
      await search(query);
      expect(find.text('لا توجد سور مطابقة'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
    }
    await search('   ');
    expect(surahRow(1), findsOneWidget);
    expect(t.widget<CheckboxListTile>(surahRow(2)).value, isTrue);

    for (final query in ['27', '٢٧']) {
      await search(query);
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(surahRow(27), findsOneWidget);
      expect(find.text('النمل'), findsOneWidget);
    }
    await tap(surahRow(27));
    await tap(find.text('تم'));
    expect(t.widget<ChoiceChip>(chosenSurahs).selected, isTrue);
    expect(
      find.byKey(const ValueKey('mutashabihat-ayah-27:70')),
      findsOneWidget,
    );

    await openSurahPicker(t);
    expect(surahRow(1), findsOneWidget);
    expect(t.widget<CheckboxListTile>(surahRow(2)).value, isTrue);
    await search('النمل');
    expect(t.widget<CheckboxListTile>(surahRow(27)).value, isTrue);
    await tap(surahRow(27));
    await tap(find.text('إلغاء'));
    expect(
      find.byKey(const ValueKey('mutashabihat-ayah-27:70')),
      findsOneWidget,
    );

    await openSurahPicker(t);
    expect(t.widget<CheckboxListTile>(surahRow(2)).value, isTrue);
    await search('النمل');
    expect(t.widget<CheckboxListTile>(surahRow(27)).value, isTrue);
  });

  testWidgets('surah picker stays usable with the keyboard on a small screen', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(340, 600);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetViewInsets);
    await showSurahPicker(t);
    expect(surahSearch, findsOneWidget);
    expect(Directionality.of(t.element(surahSearch)), TextDirection.rtl);

    await t.enterText(surahSearch, '٢٧');
    t.view.viewInsets = const FakeViewPadding(bottom: 290);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(surahSearch.hitTestable(), findsOneWidget);
    expect(surahRow(27).hitTestable(), findsOneWidget);
    expect(find.text('تم').hitTestable(), findsOneWidget);
    expect(find.text('إلغاء').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'surah picker can select and confirm above a landscape keyboard',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(640, 320);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetViewInsets);
      await showSurahPicker(t);
      await t.enterText(surahSearch, '٢٧');
      for (final keyboardHeight in [160.0, 208.0]) {
        t.view.viewInsets = FakeViewPadding(bottom: keyboardHeight);
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        expect(surahSearch.hitTestable(), findsOneWidget);
        expect(surahRow(27).hitTestable(), findsOneWidget);
        expect(find.text('إلغاء').hitTestable(), findsOneWidget);
        expect(find.text('تم').hitTestable(), findsOneWidget);
      }
      await t.tap(surahRow(27));
      await t.pumpAndSettle();
      expect(t.widget<CheckboxListTile>(surahRow(27)).value, isTrue);
      await t.tap(find.text('تم'));
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('mutashabihat-ayah-27:70')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'only sourced R183 cells get monochrome highlight; every lookup resets',
    (t) async {
      repo = (await t.runAsync(open))!;
      Future<void> show(String cell) async {
        await t.pumpWidget(
          MaterialApp(
            home: MutashabihatScreen(
              key: ValueKey(cell),
              data: repo.data,
              texts: repo.texts,
              index: repo.index,
              location: cell,
              blackWhite: true,
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      await show('2:134:7');
      final row = find.byKey(const ValueKey('mutashabihat-ayah-2:134'));
      final text = t
          .widgetList<Text>(
            find.descendant(of: row, matching: find.byType(Text)),
          )
          .singleWhere((text) => text.textSpan != null);
      final spans = (text.textSpan! as TextSpan).children!
          .cast<TextSpan>()
          .toList();
      expect(spans.where((span) => span.style != null).length, 1);
      expect(spans[6].style!.decoration, TextDecoration.underline);
      expect(spans[6].text!.trim(), repo.texts.cells['2:134']!['7']);
      await openSurahPicker(t);
      await t.tap(surahRow(1));
      await t.pumpAndSettle();
      expect(t.widget<CheckboxListTile>(surahRow(1)).value, isTrue);
      await t.tap(find.text('تم'));
      await t.pumpAndSettle();
      expect(t.widget<ChoiceChip>(chosenSurahs).selected, isTrue);
      await t.tap(find.text('القرآن كله'));
      await t.pumpAndSettle();
      await show('12:11:10');
      final chip = t.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'السورة'),
      );
      expect(chip.selected, isTrue);
      final yusuf = t
          .widgetList<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('mutashabihat-ayah-12:11')),
              matching: find.byType(Text),
            ),
          )
          .singleWhere((text) => text.textSpan != null);
      expect(
        (yusuf.textSpan! as TextSpan).children!.cast<TextSpan>().every(
          (span) => span.style == null,
        ),
        isTrue,
      );
      await openSurahPicker(t);
      expect(t.widget<CheckboxListTile>(surahRow(1)).value, isFalse);
    },
  );
}
