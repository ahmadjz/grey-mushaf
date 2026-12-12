import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'sync_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('thousands of removals survive rate limiting, reopen and POST before ack', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('clear-sync-');
    var store = await SqliteRevealStore.open(databasePath: '${dir.path}/a.db');
    final peer = await SqliteRevealStore.open(databasePath: '${dir.path}/b.db');
    final server = FakeServer();
    var limited = false, attempts = 0, loseAck = true;
    final network = MockClient((r) async {
      if (r.method == 'POST' && r.url.path.endsWith('/word_actions/records')) {
        if (limited) {
          attempts++;
          return http.Response('{}', 429);
        }
        final response = await server.handle(r);
        if (loseAck) {
          loseAck = false;
          throw http.ClientException('lost after server commit');
        }
        return response;
      }
      return server.handle(r);
    });
    SyncEngine engine() => SyncEngine(
      store,
      PocketBaseApi('http://pb', client: network, retryDelay: Duration.zero),
      online: const Stream.empty(),
      poll: null,
    );
    var sync = engine();
    await sync.signIn('a@x', 'right-password');
    await sync.sync();
    final reveals = [
      for (var i = 1; i <= 1000; i++)
        SyncRecord(SyncKind.word, 'remote-$i', 'remote', 1000, {
          'word': wordKey('${1 + i ~/ 500}:${1 + i % 500}:1'),
          'black': true,
          'counted': true,
        }),
    ];
    await store.applyRemote(reveals);
    await peer.applyRemote(reveals);
    await store.clearMarks(null);
    expect(await store.pendingCount(), 1000);
    limited = true;
    await sync.sync();
    expect(attempts, 6);
    expect(await store.pendingCount(), 1000);
    limited = false;
    await sync.sync();
    // The first POST committed on the server but was not acknowledged locally.
    expect(await store.pendingCount(), 1000);
    expect(server.records['word_actions'], hasLength(1));
    sync.dispose();
    await store.close();
    store = await SqliteRevealStore.open(databasePath: '${dir.path}/a.db');
    final removals = await store.pendingUploads(SyncKind.word, limit: 2000);
    expect(removals, hasLength(1000));
    sync = engine();
    await sync.sync();
    expect(await store.pendingCount(), 0);
    expect(server.records['word_actions'], hasLength(1000));
    final peerSync = SyncEngine(
      peer,
      PocketBaseApi(
        'http://pb',
        client: MockClient(server.handle),
        retryDelay: Duration.zero,
      ),
      online: const Stream.empty(),
      poll: null,
    );
    await peerSync.signIn('a@x', 'right-password');
    await peerSync.sync();
    expect(peer.syncValue('cursor_word'), '1000');
    for (final r in removals) {
      expect(peer.state(r.fields['word'] as String), (black: false, count: 1));
    }
    peerSync.dispose();

    // Older unseen edits stay cleared; a genuinely newer offline edit wins.
    final key = reveals.first.fields['word'] as String;
    final clearAt = removals
        .firstWhere((r) => r.fields['word'] == key)
        .createdAt;
    await peer.applyRemote([
      SyncRecord(SyncKind.word, 'older-offline', 'offline', clearAt - 1, {
        'word': key,
        'black': true,
        'counted': true,
      }),
    ]);
    expect(peer.state(key).black, isFalse);
    await peer.applyRemote([
      SyncRecord(SyncKind.word, 'newer-offline', 'offline', clearAt + 1, {
        'word': key,
        'black': true,
        'counted': true,
      }),
    ]);
    expect(peer.state(key).black, isTrue);
    sync.dispose();
    await store.close();
    await peer.close();
    await dir.delete(recursive: true);
  });
}
