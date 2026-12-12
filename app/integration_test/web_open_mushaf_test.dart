import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/bookmarks.dart';
import 'package:greymushaf/main.dart' as app;
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/web_shell.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../test/sync_fakes.dart';
import '../test/word_target.dart' show openMenuItem;

@JS('globalThis.webOpenProof')
external set proofResult(JSString value);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final phase = Uri.base.queryParameters['phase'] ?? 'guest';
  testWidgets('web guest reading and account durability ($phase)', (
    tester,
  ) async {
    binding.testTextInput.register();
    addTearDown(binding.testTextInput.unregister);
    databaseFactory = databaseFactoryFfiWeb;
    const databasePath = 'web-open-proof.db';
    final guest = wordKey('1:1:1');
    final remote = wordKey('1:2:1');
    final server = FakeServer();
    SqliteRevealStore? store;
    SyncEngine? engine;
    final assertions = <String>[];
    Future<void> waitFor(bool Function() ready, String label) async {
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        if (ready()) {
          await tester.pumpAndSettle();
          return;
        }
      }
      fail(
        'Timed out waiting for $label; owner=${store?.syncValue('owner')}; '
        'requests=${server.requests}; '
        'screen=${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).take(20).toList()}',
      );
    }

    try {
      await tester.runAsync(() async {
        store = await SqliteRevealStore.open(databasePath: databasePath);
      });
      final local = store!;
      engine = SyncEngine(
        local,
        PocketBaseApi(
          'http://proof.invalid',
          client: MockClient(server.handle),
          retryDelay: Duration.zero,
        ),
        online: const Stream.empty(),
        poll: null,
      );
      final sync = engine;
      if (phase == 'guest') {
        expect(local.syncValue('owner'), isNull);
        await tester.runAsync(() async {
          await local.save(WordAction(guest, true));
          await local.saveMark(
            MarkAction(guest, MarkKind.line, (
              style: MarkStyle.doubleLine,
              color: MarkColor.red,
            )),
          );
          await local.saveBookmarks([BookmarkAction(50, true)]);
          await local.saveLastPage(50);
          await sync.start();
          await sync.sync();
        });
        expect(server.requests, isEmpty);
        assertions.add('anonymous edits persist without sync requests');
      }
      expect(local.state(guest), (black: true, count: 1));
      expect(local.marks(guest).line?.color, MarkColor.red);
      expect(local.bookmarkSavedAt, contains(50));
      expect(local.lastPage, 50);
      if (phase != 'guest') {
        assertions.add(
          'guest word, mark, bookmark and last page survived Chrome exit',
        );
      }
      if (phase == 'signedout' || phase == 'cleanup') {
        expect(local.syncValue('owner'), 'user-a');
        expect(local.syncValue('token'), isNull);
        expect(local.state(remote), (black: true, count: 1));
        expect(local.marks(remote).shape?.style, MarkStyle.circle);
        expect(local.bookmarkSavedAt, contains(51));
        assertions.add(
          'signed-out account binding and merged data survived Chrome exit',
        );
      }
      if (phase != 'cleanup') {
        late MushafBundle bundle;
        late QuranIndex index;
        await tester.runAsync(() async {
          bundle = await MushafBundle.open(near: local.lastPage);
          await bundle.loadNear(604);
          expect(bundle.loadedNumbers, contains(604));
          await bundle.loadNear(local.lastPage);
          index = await QuranIndex.load(rootBundle);
          expect(
            (await SearchIndex.load(rootBundle))!.find('الحمد'),
            isNotEmpty,
          );
          final data = await MutashabihatRepository.open();
          expect(data.data.entries, isNotEmpty);
          await data.close();
        });
        assertions.add(
          'anonymous near/distant page fonts, search and mutashabihat loaded',
        );
        var opened = 0;
        Uri? download;
        await tester.pumpWidget(
          MaterialApp(
            home: WebShell(
              openReader: () async {
                opened++;
                return app.Reader(
                  pages: bundle.pages,
                  bundle: bundle,
                  store: local,
                  settings: local,
                  toolbarSettings: local,
                  navigation: local,
                  index: index,
                  sync: sync,
                  web: true,
                  websiteLauncher: (uri, _) async {
                    download = uri;
                    return true;
                  },
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(app.Reader), findsOneWidget);
        final original = tester.element(find.byType(app.Reader));
        await openMenuItem(tester, 'الإعدادات');
        await tester.ensureVisible(find.text('تحميل تطبيق أندرويد'));
        await tester.tap(find.text('تحميل تطبيق أندرويد'));
        await tester.pumpAndSettle();
        expect(download.toString(), 'https://mushaf.ahmadjz.tech/app');
        expect(sync.signedIn, isFalse);
        assertions.add('signed-out Settings download link reachable');
        if (phase == 'bind' || phase == 'signedout') {
          if (phase == 'bind') {
            for (final (collection, fields) in <(String, Map<String, Object?>)>[
              (
                'word_actions',
                {'word': remote, 'black': true, 'counted': true},
              ),
              (
                'mark_actions',
                {
                  'word': remote,
                  'kind': 'shape',
                  'style': 'circle',
                  'color': 'green',
                },
              ),
              ('bookmark_actions', {'page': 51, 'saved': true}),
            ]) {
              server.records[collection]!.add({
                'uuid': 'remote-$collection',
                'device': 'remote',
                'created_at': 1000,
                'user': 'user-a',
                'seq': 1,
                ...fields,
              });
            }
          }
          await tester.ensureVisible(find.byKey(const ValueKey('account-row')));
          await tester.tap(find.byKey(const ValueKey('account-row')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('account-email')),
            'a@x',
          );
          await tester.enterText(
            find.byKey(const ValueKey('account-password')),
            'right-password',
          );
          expect(
            tester
                .widget<TextField>(find.byKey(const ValueKey('account-email')))
                .controller!
                .text,
            'a@x',
          );
          expect(
            tester
                .widget<TextField>(
                  find.byKey(const ValueKey('account-password')),
                )
                .controller!
                .text,
            'right-password',
          );
          if (phase == 'signedout') {
            server.user = 'user-b';
            await tester.tap(find.text('تسجيل الدخول'));
            await waitFor(
              () =>
                  find.text(const OtherAccount().message).evaluate().length ==
                  2,
              'account B refusal',
            );
            expect(find.text(const OtherAccount().message), findsNWidgets(2));
            expect(local.syncValue('owner'), 'user-a');
            expect(sync.signedIn, isFalse);
            server.user = 'user-a';
            assertions.add('account B refused after browser restart');
          }
          await tester.tap(find.text('تسجيل الدخول'));
          await waitFor(
            () =>
                find.byKey(const ValueKey('account-row')).evaluate().isNotEmpty,
            'Settings sign-in completion',
          );
          await tester.runAsync(sync.sync);
          await tester.pumpAndSettle();
          expect(local.syncValue('owner'), 'user-a');
          expect(await tester.runAsync(local.pendingCount), 0);
          expect(local.state(guest), (black: true, count: 1));
          expect(local.state(remote), (black: true, count: 1));
          expect(local.marks(remote).shape?.style, MarkStyle.circle);
          expect(local.bookmarkSavedAt.keys, containsAll([50, 51]));
          if (phase == 'bind') {
            expect(
              server.records['word_actions']!.map((record) => record['word']),
              containsAll([guest, remote]),
            );
            final counts = {
              for (final entry in server.records.entries)
                entry.key: entry.value.length,
            };
            await tester.runAsync(sync.sync);
            expect({
              for (final entry in server.records.entries)
                entry.key: entry.value.length,
            }, counts);
            expect(local.state(guest).count, 1);
            assertions.add(
              'guest and existing account merge converges without duplicate actions',
            );
          }
          await tester.ensureVisible(find.text('تسجيل الخروج'));
          await tester.tap(find.text('تسجيل الخروج'));
          await waitFor(
            () =>
                local.syncValue('token') == null &&
                find.byKey(const ValueKey('account-row')).evaluate().isNotEmpty,
            'Settings sign-out completion',
          );
          expect(find.byKey(const ValueKey('account-row')), findsOneWidget);
          expect(local.syncValue('token'), isNull);
          assertions.add(
            'Settings sign-in merges data; sign-out retains Settings and owner',
          );
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(app.Reader)), same(original));
        expect(opened, 1);
        expect(local.lastPage, 50);
        expect(server.sessions, isEmpty);
        assertions.add('same reader and page retained without session calls');
      }
      final identifiers = [
        for (final record in await local.pendingUploads(SyncKind.word))
          record.uuid,
        for (final record in await local.pendingUploads(SyncKind.mark))
          record.uuid,
        for (final record in await local.pendingUploads(SyncKind.bookmark))
          record.uuid,
        for (final records in server.records.values)
          for (final record in records) record['uuid'],
      ];
      await tester.pumpWidget(const SizedBox());
      engine.dispose();
      engine = null;
      await tester.runAsync(local.close);
      store = null;
      if (phase == 'cleanup') {
        await tester.runAsync(() => deleteDatabase(databasePath));
        expect(
          await tester.runAsync(() => databaseExists(databasePath)),
          isFalse,
        );
        assertions.add('proof database deleted');
      }
      proofResult = jsonEncode({
        'phase': phase,
        'ok': true,
        'assertions': assertions,
        'identifiers': {
          'database': databasePath,
          'mock_accounts': ['user-a', 'user-b'],
          'records': identifiers,
        },
        'cleanup': phase == 'cleanup'
            ? 'database deleted; runner removes profile'
            : 'retained for next Chrome process',
      }).toJS;
    } catch (error) {
      proofResult = jsonEncode({
        'phase': phase,
        'ok': false,
        'error': '$error',
        'assertions': assertions,
      }).toJS;
      rethrow;
    } finally {
      engine?.dispose();
      await tester.runAsync(() async => store?.close());
    }
  });
}
