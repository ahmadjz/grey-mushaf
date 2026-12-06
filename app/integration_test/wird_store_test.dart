import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/bookmarks.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

Future<String> fresh(String name) async {
  final file = path.join(await getDatabasesPath(), name);
  await deleteDatabase(file);
  addTearDown(() => deleteDatabase(file));
  return file;
}

const settings = {
  'ranges': [
    [1, 10],
  ],
  'amount': 2,
  'days': 5,
};
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'skewed-clock corrections outrank pulled same-key planner actions',
    (tester) async {
      final store = await SqliteRevealStore.open(
        databasePath: await fresh('wird-skew.db'),
      );
      try {
        await store.applyRemote([
          const SyncRecord(SyncKind.plan, 'skew-plan', 'ahead', 5000, {
            'kind': 'review',
            'data': settings,
          }),
          const SyncRecord(SyncKind.dayLog, 'skew-log', 'ahead', 6000, {
            'kind': 'review',
            'date': '2026-11-30',
            'data': {
              'pages': [1, 2],
            },
          }),
        ]);
        await store.saveWird(SyncKind.plan, 'review', {
          ...settings,
          'amount': 3,
        }, createdAt: 100);
        await store.saveWird(
          SyncKind.dayLog,
          'review',
          {
            'pages': [1],
          },
          date: '2026-11-30',
          createdAt: 100,
        );
        expect((await store.wirdValues(SyncKind.plan)).single['data'], {
          ...settings,
          'amount': 3,
        });
        expect((await store.wirdValues(SyncKind.dayLog)).single['data'], {
          'pages': [1],
        });
        expect(
          (await store.pendingUploads(SyncKind.plan)).single.createdAt,
          greaterThan(5000),
        );
        expect(
          (await store.pendingUploads(SyncKind.dayLog)).single.createdAt,
          greaterThan(6000),
        );
      } finally {
        await store.close();
      }
    },
  );
  testWidgets('v5 upgrade preserves v4 rows; fresh schema equals upgraded', (
    tester,
  ) async {
    final old = await fresh('wird-v4.db');
    var store = await SqliteRevealStore.open(databasePath: old);
    await store.save(WordAction(wordKey('1:1:1'), true));
    await store.saveMark(
      MarkAction(wordKey('1:1:1'), MarkKind.line, (
        style: MarkStyle.singleLine,
        color: MarkColor.blue,
      )),
    );
    await store.saveBookmarks([BookmarkAction(50, true)]);
    await store.saveSyncValues({'cursor_word': '7'});
    await store.close();
    var db = await openDatabase(old);
    final oldTables = [
      'local_metadata',
      'word_actions',
      'reveal_events',
      'word_state',
      'mark_actions',
      'word_marks',
      'bookmark_actions',
      'bookmarks',
      'word_action_times',
      'uploaded_actions',
    ];
    final rows = {for (final table in oldTables) table: await db.query(table)};
    for (final table in [
      'plans',
      'day_logs',
      'plan_actions',
      'day_log_actions',
    ]) {
      await db.execute('DROP TABLE IF EXISTS $table');
    }
    await db.setVersion(4);
    await db.close();
    store = await SqliteRevealStore.open(databasePath: old);
    expect(store.state(wordKey('1:1:1')), (black: true, count: 1));
    await store.close();
    db = await openDatabase(old);
    expect(await db.getVersion(), 6);
    for (final table in oldTables) {
      expect(await db.query(table), rows[table], reason: table);
    }
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    Future<List<Map<String, Object?>>> schema(Database db) => db.rawQuery(
      "SELECT name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    final upgraded = await schema(db);
    await db.close();
    final file = await fresh('wird-fresh.db');
    store = await SqliteRevealStore.open(databasePath: file);
    await store.close();
    db = await openDatabase(file);
    expect(await schema(db), upgraded);
    await db.close();
  });
  testWidgets('v5 failed upgrade rolls back every new table and preserves v4', (
    tester,
  ) async {
    final file = await fresh('wird-rollback.db');
    final store = await SqliteRevealStore.open(databasePath: file);
    await store.save(WordAction(wordKey('1:1:1'), true));
    await store.close();
    var db = await openDatabase(file);
    for (final table in [
      'plans',
      'day_logs',
      'plan_actions',
      'day_log_actions',
    ]) {
      await db.execute('DROP TABLE IF EXISTS $table');
    }
    await db.execute('CREATE TABLE day_logs (blocker INTEGER)');
    await db.setVersion(4);
    final before = await db.query('word_actions');
    await db.close();
    await expectLater(
      SqliteRevealStore.open(databasePath: file),
      throwsA(isA<DatabaseException>()),
    );
    db = await openDatabase(file);
    expect(await db.getVersion(), 4);
    expect(await db.query('word_actions'), before);
    expect(
      await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE name IN ('plan_actions','plans','day_log_actions')",
      ),
      isEmpty,
    );
    await db.close();
  });
  testWidgets('a removed plan keeps logs, converges and can be re-created', (
    tester,
  ) async {
    final a = await SqliteRevealStore.open(
      databasePath: await fresh('wird-remove-a.db'),
    );
    final b = await SqliteRevealStore.open(
      databasePath: await fresh('wird-remove-b.db'),
    );
    try {
      await a.saveWird(SyncKind.plan, 'review', settings, createdAt: 100);
      await a.saveWird(
        SyncKind.dayLog,
        'review',
        {
          'pages': [1, 2],
        },
        date: '2026-11-30',
        createdAt: 150,
      );
      await b.applyRemote([
        for (final k in [SyncKind.plan, SyncKind.dayLog])
          ...await a.pendingUploads(k),
      ]);
      await b.saveWird(SyncKind.plan, 'review', {
        'removed': true,
      }, createdAt: 300);
      await a.saveWird(SyncKind.plan, 'review', {
        ...settings,
        'amount': 4,
      }, createdAt: 200);
      final fromA = await a.pendingUploads(SyncKind.plan);
      await a.applyRemote(await b.pendingUploads(SyncKind.plan));
      await b.applyRemote(fromA);
      for (final store in [a, b]) {
        expect((await store.wirdValues(SyncKind.plan)).single['data'], {
          'removed': true,
        });
        expect(await store.wirdValues(SyncKind.dayLog), hasLength(1));
      }
      await a.saveWird(SyncKind.plan, 'review', settings, createdAt: 400);
      await b.applyRemote(await a.pendingUploads(SyncKind.plan));
      expect((await b.wirdValues(SyncKind.plan)).single['data'], settings);
    } finally {
      await a.close();
      await b.close();
    }
  });
  testWidgets(
    'plan and daily edits converge, replace, replay and adopt server time',
    (tester) async {
      final a = await SqliteRevealStore.open(
        databasePath: await fresh('wird-a.db'),
      );
      final b = await SqliteRevealStore.open(
        databasePath: await fresh('wird-b.db'),
      );
      final file = await fresh('wird-reopen.db');
      await a.saveWird(SyncKind.plan, 'review', settings, createdAt: 100);
      await b.saveWird(SyncKind.plan, 'review', {
        ...settings,
        'amount': 3,
        'start': 3,
        'startDate': '2026-11-30',
        'startAt': 200,
      }, createdAt: 200);
      await a.saveWird(
        SyncKind.dayLog,
        'review',
        {
          'pages': [1, 2],
        },
        date: '2026-11-30',
        createdAt: 300,
      );
      await b.saveWird(
        SyncKind.dayLog,
        'review',
        {
          'pages': [1, 2, 3],
          'at': 400,
        },
        date: '2026-11-30',
        createdAt: 400,
      );
      final ar = [
        for (final k in [SyncKind.plan, SyncKind.dayLog])
          ...await a.pendingUploads(k),
      ];
      final br = [
        for (final k in [SyncKind.plan, SyncKind.dayLog])
          ...await b.pendingUploads(k),
      ];
      expect(await a.pendingCount(), 2);
      final change = await a.applyRemote(br);
      expect(change.planner, isTrue);
      await b.applyRemote(ar.reversed.toList());
      expect(
        await a.wirdValues(SyncKind.plan),
        await b.wirdValues(SyncKind.plan),
      );
      expect((await a.wirdValues(SyncKind.dayLog)).single['data'], {
        'pages': [1, 2, 3],
        'at': 400,
      });
      expect((await a.applyRemote(br)).isEmpty, isTrue);
      await b.markUploaded(br.last, serverTime: 250);
      expect((await b.wirdValues(SyncKind.dayLog)).single['data'], {
        'pages': [1, 2],
      });
      final tied = [
        SyncRecord(SyncKind.plan, 'tie-a', 'remote', 500, {
          'kind': 'review',
          'data': settings,
        }),
        SyncRecord(SyncKind.plan, 'tie-z', 'remote', 500, {
          'kind': 'review',
          'data': {...settings, 'amount': 4},
        }),
      ];
      await a.applyRemote(tied.reversed.toList());
      expect((await a.wirdValues(SyncKind.plan)).single['data'], {
        ...settings,
        'amount': 4,
      });
      final c = await SqliteRevealStore.open(databasePath: file);
      await c.applyRemote([...ar, ...br]);
      await c.close();
      final reopened = await SqliteRevealStore.open(databasePath: file);
      expect((await reopened.wirdValues(SyncKind.dayLog)).single['data'], {
        'pages': [1, 2, 3],
        'at': 400,
      });
      expect((await reopened.wirdValues(SyncKind.plan)).single['data'], {
        ...settings,
        'amount': 3,
        'start': 3,
        'startDate': '2026-11-30',
        'startAt': 200,
      });
      expect(await reopened.pendingCount(), 0);
      await expectLater(
        a.saveWird(SyncKind.dayLog, 'review', {
          'pages': [605],
        }, date: '2026-11-30'),
        throwsArgumentError,
      );
      expect(
        (await a.applyRemote([
          const SyncRecord(SyncKind.dayLog, 'bad', 'd', 900, {
            'kind': 'recent',
            'date': '2026-02-30',
            'data': {'done': true},
          }),
        ])).isEmpty,
        isTrue,
      );
      await a.close();
      await b.close();
      await reopened.close();
    },
  );
}
