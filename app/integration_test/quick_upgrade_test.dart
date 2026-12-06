import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'populated exact v5 upgrades with foreign keys on and no lost actions',
    (t) async {
      final file = path.join(await getDatabasesPath(), 'quick-v5-proof.db');
      await deleteDatabase(file);
      addTearDown(() => deleteDatabase(file));
      var store = await SqliteRevealStore.open(databasePath: file);
      await store.close();
      var db = await openDatabase(
        file,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      );
      for (final (actions, projection, daily) in [
        ('plan_actions', 'plans', false),
        ('day_log_actions', 'day_logs', true),
      ]) {
        await db.execute('DROP TABLE $projection');
        await db.execute('DROP TABLE $actions');
        // Literal v5 DDL: do not derive it from the current schema helper.
        final kinds = daily ? "'review','hifz','recent'" : "'review','hifz'";
        await db.execute('''CREATE TABLE $actions (
      local_seq INTEGER PRIMARY KEY AUTOINCREMENT,
      action_uuid TEXT UNIQUE NOT NULL, device_id TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      kind TEXT NOT NULL CHECK(kind IN ($kinds)),
      ${daily ? 'date TEXT NOT NULL,' : ''}
      data TEXT NOT NULL)''');
        await db.execute('''CREATE TABLE $projection (
      kind TEXT NOT NULL CHECK(kind IN ($kinds)),
      ${daily ? 'date TEXT NOT NULL,' : ''}
      data TEXT NOT NULL,
      last_action_uuid TEXT NOT NULL REFERENCES $actions(action_uuid),
      PRIMARY KEY (${daily ? 'kind, date' : 'kind'}))''');
        for (final (seq, kind) in [
          (2, 'review'),
          (8, 'hifz'),
          (11, 'review'),
        ]) {
          final data = daily
              ? (kind == 'review'
                    ? '{"pages":[1,2]}'
                    : '{"start":"1:1:1","end":"1:2:1"}')
              : (kind == 'review'
                    ? '{"ranges":[[1,10]],"amount":2,"days":5}'
                    : '{"ranges":[[11,20]],"unit":"half","recent":10}');
          final uuid = '$actions-$seq';
          await db.insert(actions, {
            'local_seq': seq,
            'action_uuid': uuid,
            'device_id': 'v5-device',
            'created_at': seq * 100,
            'kind': kind,
            if (daily) 'date': '2026-12-06',
            'data': data,
          });
          await db.insert(projection, {
            'kind': kind,
            if (daily) 'date': '2026-12-06',
            'data': data,
            'last_action_uuid': uuid,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await db.insert('uploaded_actions', {'action_uuid': '$actions-2'});
        await db.rawUpdate(
          'UPDATE sqlite_sequence SET seq = 20 WHERE name = ?',
          [actions],
        );
      }
      await db.setVersion(5);
      final tables = [
        'plan_actions',
        'plans',
        'day_log_actions',
        'day_logs',
        'uploaded_actions',
        'local_metadata',
      ];
      final before = {for (final table in tables) table: await db.query(table)};
      await db.close();
      store = await SqliteRevealStore.open(databasePath: file);
      expect((await store.pendingUploads(SyncKind.plan)).map((r) => r.uuid), [
        'plan_actions-8',
        'plan_actions-11',
      ]);
      expect((await store.pendingUploads(SyncKind.dayLog)).map((r) => r.uuid), [
        'day_log_actions-8',
        'day_log_actions-11',
      ]);
      await store.close();
      db = await openDatabase(
        file,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      );
      expect(await db.getVersion(), 6);
      expect(await db.rawQuery('PRAGMA foreign_keys'), [
        {'foreign_keys': 1},
      ]);
      for (final table in tables) {
        expect(await db.query(table), before[table], reason: table);
      }
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      await expectLater(
        db.insert('plans', {
          'kind': 'quick',
          'data': '{}',
          'last_action_uuid': 'missing',
        }),
        throwsA(isA<DatabaseException>()),
      );
      await db.close();
      store = await SqliteRevealStore.open(databasePath: file);
      for (final kind in [SyncKind.plan, SyncKind.dayLog]) {
        await store.saveWird(
          kind,
          'quick',
          kind == SyncKind.plan
              ? {
                  'ranges': [
                    [10, 30],
                  ],
                  'amount': 2,
                  'days': 3,
                }
              : {
                  'pages': [10, 11],
                },
          date: kind == SyncKind.dayLog ? '2026-12-06' : null,
        );
        expect(
          (await store.wirdValues(kind)).where((r) => r['kind'] == 'quick'),
          hasLength(1),
        );
      }
      await store.close();
      db = await openDatabase(file);
      for (final table in ['plan_actions', 'day_log_actions']) {
        expect(
          (await db.query(
            table,
            where: 'kind = ?',
            whereArgs: ['quick'],
          )).single['local_seq'],
          21,
        );
      }
      await db.close();
    },
  );
}
