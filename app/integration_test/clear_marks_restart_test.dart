import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/sync_fakes.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment(
    'CLEAR_RESTART_PHASE',
    defaultValue: 'write',
  );
  testWidgets(
    'clear survives a process exit and syncs every component ($phase)',
    (t) async {
      final directory = await getDatabasesPath();
      final sourcePath = path.join(directory, 'clear-restart-source.db');
      final peerPath = path.join(directory, 'clear-restart-peer.db');
      final wire = File(path.join(directory, 'clear-restart-http.json'));
      if (phase == 'write') {
        await deleteDatabase(sourcePath);
        await deleteDatabase(peerPath);
        if (await wire.exists()) await wire.delete();
      }
      final source = await SqliteRevealStore.open(databasePath: sourcePath);
      final server = FakeServer();
      SyncEngine engine(SqliteRevealStore store) => SyncEngine(
        store,
        PocketBaseApi(
          'http://pb',
          client: MockClient(server.handle),
          retryDelay: Duration.zero,
        ),
        online: const Stream.empty(),
        poll: null,
        pageSize: 1,
      );
      final key = wordKey('1:1:1');
      if (phase == 'write') {
        await source.save(WordAction(key, true));
        await source.saveMark(
          MarkAction(key, MarkKind.line, (
            style: MarkStyle.doubleLine,
            color: MarkColor.red,
          )),
        );
        await source.saveMark(
          MarkAction(key, MarkKind.shape, (
            style: MarkStyle.circle,
            color: MarkColor.green,
          )),
        );
        final sync = engine(source);
        await sync.signIn('a@x', 'right-password');
        await sync.sync();
        expect(await source.pendingCount(), 0);
        await wire.writeAsString(jsonEncode(server.records), flush: true);
        await source.clearMarks(null);
        expect(source.state(key), (black: false, count: 1));
        expect(source.marks(key), noMarks);
        expect(await source.pendingCount(), 3);
        binding.reportData = {
          'phase': phase,
          'pid': pid,
          'assertions': [
            'word/line/shape removals committed',
            'count remains 1',
            'three pending uploads',
            'store intentionally not closed',
          ],
          'records': [
            for (final kind in [SyncKind.word, SyncKind.mark])
              for (final r in await source.pendingUploads(kind))
                {'uuid': r.uuid, 'kind': kind.name},
          ],
          'cleanup': 'source, peer and mock HTTP file retained for read phase',
        };
        debugPrint(
          'CLEAR_RESTART_WRITE pid=$pid committed=3 store_closed=false',
        );
        // Host force-stops this process. No graceful store close or teardown here.
        await t.pumpWidget(const MaterialApp(home: Text('clear committed')));
        return;
      }
      SqliteRevealStore? peer;
      SyncEngine? sourceSync, peerSync;
      try {
        final snapshot = jsonDecode(await wire.readAsString()) as Map;
        for (final entry in snapshot.entries) {
          server.records[entry.key]!.addAll(
            (entry.value as List).map(
              (r) => Map<String, Object?>.from(r as Map),
            ),
          );
        }
        expect(source.state(key), (black: false, count: 1));
        expect(source.marks(key), noMarks);
        expect(await source.pendingCount(), 3);
        sourceSync = engine(source);
        await sourceSync.sync();
        expect(sourceSync.problem, isNull);
        expect(await source.pendingCount(), 0);
        peer = await SqliteRevealStore.open(databasePath: peerPath);
        peerSync = engine(peer);
        await peerSync.signIn('a@x', 'right-password');
        await peerSync.sync();
        expect(peerSync.problem, isNull);
        expect(peer.state(key), (black: false, count: 1));
        expect(peer.marks(key), noMarks);
        expect(peer.syncValue('cursor_word'), '2');
        expect(peer.syncValue('cursor_mark'), '4');
        expect(server.records['word_actions'], hasLength(2));
        expect(server.records['mark_actions'], hasLength(4));
        final removals = [
          for (final table in server.records.values)
            for (final r in table)
              if (r['black'] == false || r['style'] == '') r['uuid'],
        ];
        expect(removals, hasLength(3));
        binding.reportData = {
          'phase': phase,
          'pid': pid,
          'assertions': [
            'three removals recovered without graceful close',
            'SyncEngine POST and peer HTTP pull',
            'word/line/shape cleared on peer',
            'count remains 1 on both',
            'word cursor 2; mark cursor 4',
          ],
          'records': removals,
          'cleanup':
              'source/peer databases and mock HTTP file deleted at teardown',
        };
        debugPrint(
          'CLEAR_RESTART_READ pid=$pid removals=3 cursor_word=2 cursor_mark=4 count=1',
        );
        await t.pumpWidget(const MaterialApp(home: Text('peer converged')));
      } finally {
        sourceSync?.dispose();
        peerSync?.dispose();
        await peer?.close();
        await source.close();
        await deleteDatabase(sourcePath);
        await deleteDatabase(peerPath);
        if (await wire.exists()) await wire.delete();
      }
    },
  );
}
