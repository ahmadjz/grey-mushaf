import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/bookmarks.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'sync_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'guest edits merge with existing account and survive sign-out and reopen',
    () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await Directory.systemTemp.createTemp(
        'web-guest-sync-',
      );
      final databasePath = '${directory.path}/reveals.db';
      var store = await SqliteRevealStore.open(databasePath: databasePath);
      final server = FakeServer();
      SyncEngine makeEngine() => SyncEngine(
        store,
        PocketBaseApi(
          'http://pb',
          client: MockClient(server.handle),
          retryDelay: Duration.zero,
        ),
        online: const Stream.empty(),
        poll: null,
      );
      var engine = makeEngine();
      final guest = wordKey('1:1:1');
      final remote = wordKey('1:2:1');
      try {
        await store.save(WordAction(guest, true));
        await store.saveMark(
          MarkAction(guest, MarkKind.line, (
            style: MarkStyle.doubleLine,
            color: MarkColor.red,
          )),
        );
        await store.saveBookmarks([BookmarkAction(50, true)]);
        await engine.start();
        await engine.sync();
        expect(server.requests, isEmpty);
        expect(await store.pendingCount(), 3);
        for (final (kind, fields) in <(SyncKind, Map<String, Object?>)>[
          (SyncKind.word, {'word': remote, 'black': true, 'counted': true}),
          (
            SyncKind.mark,
            {
              'word': remote,
              'kind': 'shape',
              'style': 'circle',
              'color': 'green',
            },
          ),
          (SyncKind.bookmark, {'page': 51, 'saved': true}),
        ]) {
          server.records[kind.collection]!.add({
            'uuid': 'remote-${kind.name}',
            'device': 'remote',
            'created_at': 1000,
            'user': 'user-a',
            'seq': 1,
            ...fields,
          });
        }
        await engine.signIn('a@x', 'right-password');
        await engine.sync();
        expect(await store.pendingCount(), 0);
        expect(store.state(guest), (black: true, count: 1));
        expect(store.state(remote), (black: true, count: 1));
        expect(store.marks(guest).line?.color, MarkColor.red);
        expect(store.marks(remote).shape?.style, MarkStyle.circle);
        expect(store.bookmarkSavedAt.keys, containsAll([50, 51]));
        final firstPost = server.requests.indexWhere(
          (r) => r.startsWith('POST /api/collections/word_actions'),
        );
        final firstPull = server.requests.indexWhere(
          (r) => r.startsWith('GET /api/collections/word_actions'),
        );
        expect(firstPost, lessThan(firstPull));
        await engine.signOut();
        engine.dispose();
        await store.close();
        store = await SqliteRevealStore.open(databasePath: databasePath);
        engine = makeEngine();
        expect(store.state(guest), (black: true, count: 1));
        expect(store.state(remote), (black: true, count: 1));
        expect(store.marks(guest).line?.color, MarkColor.red);
        expect(store.marks(remote).shape?.style, MarkStyle.circle);
        expect(store.bookmarkSavedAt.keys, containsAll([50, 51]));
        expect(store.syncValue('token'), isNull);
        expect(store.syncValue('owner'), 'user-a');
        server.user = 'user-b';
        await expectLater(
          engine.signIn('b@x', 'right-password'),
          throwsA(isA<OtherAccount>()),
        );
        expect(store.syncValue('owner'), 'user-a');
        server.user = 'user-a';
        await engine.signIn('a@x', 'right-password');
        await engine.sync();
        expect(store.state(guest).count, 1);
        expect(server.sessions, isEmpty);
      } finally {
        engine.dispose();
        await store.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
