import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart' as app;
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/web_shell.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../test/word_target.dart';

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
    final accountA = Uri.base.queryParameters['accountA']!;
    final accountB = Uri.base.queryParameters['accountB']!;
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
        PocketBaseApi(Uri.base.origin, retryDelay: Duration.zero),
        online: const Stream.empty(),
        poll: null,
      );
      final sync = engine;
      if (phase == 'guest') {
        expect(local.syncValue('owner'), isNull);
        await tester.runAsync(sync.start);
        expect(sync.signedIn, isFalse);
      } else {
        expect(local.state(guest), (black: true, count: 1));
        expect(local.marks(guest).line?.color, MarkColor.red);
        expect(local.bookmarkSavedAt, contains(1));
        expect(local.lastPage, 1);
        assertions.add(
          'gesture word, mark, bookmark and last page survived Chrome exit',
        );
      }
      if (phase == 'signedout' || phase == 'cleanup') {
        expect(local.syncValue('owner'), accountA);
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
        if (phase == 'guest') {
          final ball = tester.getRect(
            find.byKey(const ValueKey('toolbar-ball')),
          );
          final screen =
              Offset.zero &
              tester.view.physicalSize / tester.view.devicePixelRatio;
          await tester.tapAt(ball.intersect(screen).center);
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('tool-doubleLine')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('colour-red')));
          await tester.pumpAndSettle();
          expect(
            local.toolbar.tools,
            containsAll([MarkTool.visible, MarkTool.doubleLine]),
          );
          await tester.tapAt(const Offset(200, 5));
          await tester.pumpAndSettle();
          await longPressTarget(tester, const WordTarget(1));
          await waitFor(
            () => local.state(guest).black && local.marks(guest).line != null,
            'guest gesture saved',
          );
          await tester.tapAt(const Offset(3, 450));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('bookmark-button')));
          await waitFor(
            () => local.bookmarkSavedAt.containsKey(1),
            'guest bookmark saved',
          );
          expect(local.state(guest), (black: true, count: 1));
          expect(local.marks(guest).line, (
            style: MarkStyle.doubleLine,
            color: MarkColor.red,
          ));
          await tester.runAsync(sync.sync);
          expect(await tester.runAsync(local.pendingCount), 3);
          assertions.add(
            'guest long-press reveals and marks; bookmark tap persists with three pending uploads',
          );
        }
        await openMenuItem(tester, 'الإعدادات');
        await tester.ensureVisible(find.text('تحميل تطبيق أندرويد'));
        await tester.tap(find.text('تحميل تطبيق أندرويد'));
        await tester.pumpAndSettle();
        expect(download.toString(), 'https://mushaf.ahmadjz.tech/app');
        expect(sync.signedIn, isFalse);
        assertions.add('signed-out Settings download link reachable');
        if (phase == 'bind' || phase == 'signedout') {
          await tester.ensureVisible(find.byKey(const ValueKey('account-row')));
          await tester.tap(find.byKey(const ValueKey('account-row')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('account-email')),
            'web-proof-a@test.local',
          );
          await tester.enterText(
            find.byKey(const ValueKey('account-password')),
            'proof-password-123',
          );
          expect(
            tester
                .widget<TextField>(find.byKey(const ValueKey('account-email')))
                .controller!
                .text,
            'web-proof-a@test.local',
          );
          expect(
            tester
                .widget<TextField>(
                  find.byKey(const ValueKey('account-password')),
                )
                .controller!
                .text,
            'proof-password-123',
          );
          if (phase == 'signedout') {
            await tester.enterText(
              find.byKey(const ValueKey('account-email')),
              'web-proof-b@test.local',
            );
            await tester.tap(find.text('تسجيل الدخول'));
            await waitFor(
              () =>
                  find.text(const OtherAccount().message).evaluate().length ==
                  2,
              'account B refusal',
            );
            expect(find.text(const OtherAccount().message), findsNWidgets(2));
            expect(local.syncValue('owner'), accountA);
            expect(sync.signedIn, isFalse);
            expect(accountB, isNot(accountA));
            await tester.enterText(
              find.byKey(const ValueKey('account-email')),
              'web-proof-a@test.local',
            );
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
          expect(local.syncValue('owner'), accountA);
          expect(await tester.runAsync(local.pendingCount), 0);
          expect(local.state(guest), (black: true, count: 1));
          expect(local.state(remote), (black: true, count: 1));
          expect(local.marks(remote).shape?.style, MarkStyle.circle);
          expect(local.bookmarkSavedAt.keys, containsAll([1, 51]));
          await tester.runAsync(sync.sync);
          expect(local.state(guest).count, 1);
          assertions.add(
            'real account sign-in merges guest and existing remote word, mark and bookmark',
          );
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
        expect(local.lastPage, 1);
        assertions.add('same reader and page retained without session calls');
      }
      final identifiers = [
        for (final record in await local.pendingUploads(SyncKind.word))
          record.uuid,
        for (final record in await local.pendingUploads(SyncKind.mark))
          record.uuid,
        for (final record in await local.pendingUploads(SyncKind.bookmark))
          record.uuid,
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
          'accounts': [accountA, accountB],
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
