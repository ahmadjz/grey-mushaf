import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

const _email = String.fromEnvironment('SYNC_EMAIL');
const _password = String.fromEnvironment('SYNC_PASSWORD');
const _otherEmail = String.fromEnvironment('SYNC_OTHER_EMAIL');

Future<(SqliteRevealStore, SyncEngine)> _device(String name) async {
  final store = await SqliteRevealStore.open(
    databasePath: path.join(await getDatabasesPath(), name),
  );
  final engine = SyncEngine(
    store,
    PocketBaseApi(syncServer),
    online: const Stream.empty(),
    poll: null,
  );
  return (store, engine);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline reveal on one device and a mark on the other agree', (
    tester,
  ) async {
    for (final name in ['sync-a.db', 'sync-b.db', 'sync-c.db']) {
      await deleteDatabase(path.join(await getDatabasesPath(), name));
      addTearDown(
        () async => deleteDatabase(path.join(await getDatabasesPath(), name)),
      );
    }
    final revealed = wordKey('2:255:1');
    final regreyed = wordKey('2:255:2');
    final marked = wordKey('2:255:3');
    const line = (style: MarkStyle.doubleLine, color: MarkColor.blue);

    var (a, syncA) = await _device('sync-a.db');
    var (b, syncB) = await _device('sync-b.db');
    await syncB.signIn(_email, _password);
    await syncB.sync();
    await a.save(WordAction(revealed, true));
    await a.save(WordAction(regreyed, true));
    await b.saveMark(MarkAction(marked, MarkKind.line, line));
    await b.save(
      WordAction(
        regreyed,
        false,
        createdAt: DateTime.now().toUtc().millisecondsSinceEpoch + 50,
      ),
    );
    await syncB.sync();
    expect(syncB.waiting, 0);
    expect(await a.pendingCount(), 2);

    syncA.dispose();
    syncB.dispose();
    await a.close();
    await b.close();
    (a, syncA) = await _device('sync-a.db');
    (b, syncB) = await _device('sync-b.db');
    expect(a.state(revealed), (black: true, count: 1));
    expect(b.marks(marked), (line: line, shape: null));

    await syncA.signIn(_email, _password);
    await syncA.sync();
    await syncB.sync();
    for (final store in [a, b]) {
      expect(store.state(revealed), (black: true, count: 1));
      expect(store.state(regreyed), (black: false, count: 1));
      expect(store.marks(marked), (line: line, shape: null));
      expect(await store.pendingCount(), 0);
    }
    expect(syncA.problem, isNull);
    expect(syncB.problem, isNull);

    final (c, syncC) = await _device('sync-c.db');
    await syncC.signIn(_otherEmail, _password);
    await syncC.sync();
    expect(syncC.problem, isNull);
    expect(c.state(revealed), greyWord);
    expect(c.marks(marked), noMarks);

    for (final engine in [syncA, syncB, syncC]) {
      engine.dispose();
    }
    for (final store in [a, b, c]) {
      await store.close();
    }
  });
  testWidgets(
    'planner edits and replaced day logs converge through PocketBase',
    (tester) async {
      for (final name in ['wird-pb-a.db', 'wird-pb-b.db', 'wird-pb-other.db']) {
        await deleteDatabase(path.join(await getDatabasesPath(), name));
        addTearDown(
          () async => deleteDatabase(path.join(await getDatabasesPath(), name)),
        );
      }
      final (a, syncA) = await _device('wird-pb-a.db');
      final (b, syncB) = await _device('wird-pb-b.db');
      final (other, syncOther) = await _device('wird-pb-other.db');
      addTearDown(() async {
        for (final engine in [syncA, syncB, syncOther]) {
          engine.dispose();
        }
        for (final store in [a, b, other]) {
          await store.close();
        }
      });
      final time = DateTime.now().millisecondsSinceEpoch - 10000;
      await a.saveWird(SyncKind.plan, 'review', {
        'ranges': [
          [1, 20],
        ],
        'amount': 2,
        'days': 5,
      }, createdAt: time);
      await b.saveWird(SyncKind.plan, 'review', {
        'ranges': [
          [1, 20],
        ],
        'amount': 3,
        'days': 5,
      }, createdAt: time + 1);
      await a.saveWird(SyncKind.plan, 'hifz', {
        'ranges': [
          [21, 30],
        ],
        'unit': 'half',
        'recent': 10,
      }, createdAt: time);
      await a.saveWird(
        SyncKind.dayLog,
        'review',
        {
          'pages': [1, 2],
        },
        date: '2026-11-30',
        createdAt: time,
      );
      await b.saveWird(
        SyncKind.dayLog,
        'review',
        {
          'pages': [1, 2, 3],
        },
        date: '2026-11-30',
        createdAt: time + 1,
      );
      await b.saveWird(
        SyncKind.dayLog,
        'hifz',
        {'start': '2:1:1', 'end': '2:2:5'},
        date: '2026-11-30',
        createdAt: time,
      );
      await b.saveWird(
        SyncKind.dayLog,
        'recent',
        {'done': true},
        date: '2026-11-30',
        createdAt: time,
      );
      await syncA.signIn(_email, _password);
      await syncB.signIn(_email, _password);
      await syncA.sync();
      await syncB.sync();
      await syncA.sync();
      expect(syncA.problem, isNull);
      expect(syncB.problem, isNull);
      expect(
        await a.wirdValues(SyncKind.plan),
        await b.wirdValues(SyncKind.plan),
      );
      expect(
        await a.wirdValues(SyncKind.dayLog),
        await b.wirdValues(SyncKind.dayLog),
      );
      expect(
        (await a.wirdValues(SyncKind.plan))
            .firstWhere((p) => p['kind'] == 'review')['data'],
        {
          'ranges': [
            [1, 20],
          ],
          'amount': 3,
          'days': 5,
        },
      );
      expect(
        (await a.wirdValues(SyncKind.dayLog))
            .firstWhere((p) => p['kind'] == 'review')['data'],
        {
          'pages': [1, 2, 3],
        },
      );
      await a.saveWird(SyncKind.dayLog, 'review', {
        'pages': [1],
      }, date: '2026-11-30');
      await syncA.sync();
      await syncB.sync();
      expect(
        (await b.wirdValues(SyncKind.dayLog))
            .firstWhere((p) => p['kind'] == 'review')['data'],
        {
          'pages': [1],
        },
      );
      await syncOther.signIn(_otherEmail, _password);
      await syncOther.sync();
      expect(syncOther.problem, isNull);
      expect(await other.wirdValues(SyncKind.plan), isEmpty);
      expect(await other.wirdValues(SyncKind.dayLog), isEmpty);
      expect(await a.pendingCount(), 0);
      expect(await b.pendingCount(), 0);
      debugPrint(
        'P5: plans and all day-log kinds converged; correction replaced; other account isolated',
      );
    },
  );
}
