import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/bookmarks.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() => clearMarksStoreProof();

void clearMarksStoreProof({bool native = false}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late SqliteRevealStore store;
  late Database db;
  void proof(String name, Future<void> Function() body) {
    if (native) {
      testWidgets(name, (t) async => t.runAsync(body));
    } else {
      test(name, body);
    }
  }

  setUp(() async {
    if (!native) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    dir = await Directory.systemTemp.createTemp('clear-marks-');
    store = await SqliteRevealStore.open(databasePath: '${dir.path}/proof.db');
    db = await openDatabase('${dir.path}/proof.db');
  });
  tearDown(() async {
    await store.close();
    await dir.delete(recursive: true);
  });

  proof(
    'scoped and whole clear append removals, preserve counts and history',
    () async {
      final keys = [for (var i = 1; i <= 8; i++) wordKey('1:1:$i')];
      for (var i = 0; i < keys.length; i++) {
        if (i & 1 != 0) await store.save(WordAction(keys[i], true));
        if (i & 2 != 0) {
          await store.saveMark(
            MarkAction(keys[i], MarkKind.line, (
              style: MarkStyle.doubleLine,
              color: MarkColor.red,
            )),
          );
        }
        if (i & 4 != 0) {
          await store.saveMark(
            MarkAction(keys[i], MarkKind.shape, (
              style: MarkStyle.circle,
              color: MarkColor.blue,
            )),
          );
        }
      }
      await store.saveBookmarks([BookmarkAction(1, true)]);
      await store.saveWird(SyncKind.plan, 'review', {
        'ranges': [
          [1, 10],
        ],
        'amount': 2,
        'days': 5,
      });
      await store.saveWird(SyncKind.dayLog, 'recent', {
        'done': true,
      }, date: '2026-12-12');
      final history = await db.query('reveal_events');
      final untouched = {
        for (final t in ['bookmarks', 'plans', 'day_logs'])
          t: await db.query(t),
      };
      var notices = 0;
      final sub = store.localChanges.listen((_) => notices++);
      await store.clearMarks(keys.take(4).toSet());
      await Future<void>.delayed(Duration.zero);
      expect(notices, 1);
      for (var i = 0; i < 4; i++) {
        expect(store.state(keys[i]), (black: false, count: i & 1));
        expect(store.marks(keys[i]), noMarks);
      }
      expect(store.marks(keys.last).shape, isNotNull);
      await store.clearMarks(null);
      for (var i = 0; i < keys.length; i++) {
        expect(store.state(keys[i]), (black: false, count: i & 1));
        expect(store.marks(keys[i]), noMarks);
      }
      expect(await db.query('reveal_events'), history);
      for (final entry in untouched.entries) {
        expect(await db.query(entry.key), entry.value);
      }
      final words = await store.pendingUploads(SyncKind.word);
      expect(words.where((r) => r.fields['black'] == false), hasLength(4));
      final marks = await store.pendingUploads(SyncKind.mark);
      expect(marks.where((r) => r.fields['style'] == ''), hasLength(8));
      await sub.cancel();
      await store.close();
      store = await SqliteRevealStore.open(
        databasePath: '${dir.path}/proof.db',
      );
      expect(store.state(keys.last), (black: false, count: 1));
      expect(store.marks(keys.last), noMarks);
    },
  );

  proof(
    'failure halfway rolls back actions, projections and notification',
    () async {
      final key = wordKey('1:1:1');
      await store.save(WordAction(key, true));
      await store.saveMark(
        MarkAction(key, MarkKind.line, (
          style: MarkStyle.singleLine,
          color: MarkColor.red,
        )),
      );
      final before = {
        for (final t in [
          'word_actions',
          'word_action_times',
          'word_state',
          'mark_actions',
          'word_marks',
        ])
          t: await db.query(t),
      };
      await db.execute(
        "CREATE TRIGGER reject_clear BEFORE INSERT ON mark_actions WHEN NEW.style IS NULL BEGIN SELECT RAISE(ABORT, 'injected'); END",
      );
      var notices = 0;
      final sub = store.localChanges.listen((_) => notices++);
      await expectLater(
        store.clearMarks(null),
        throwsA(isA<DatabaseException>()),
      );
      for (final entry in before.entries) {
        expect(await db.query(entry.key), entry.value);
      }
      expect(store.state(key), (black: true, count: 1));
      expect(store.marks(key).line, isNotNull);
      await Future<void>.delayed(Duration.zero);
      expect(notices, 0);
      await db.execute('DROP TRIGGER reject_clear');
      await store.clearMarks(null);
      expect(store.state(key), (black: false, count: 1));
      await sub.cancel();
    },
  );
  proof(
    'press cutoff preserves newer components before and after the clear',
    () async {
      final key = wordKey('1:1:1');
      final old = wordKey('1:2:1');
      for (final k in [key, old]) {
        await store.save(WordAction(k, true, createdAt: 900));
        for (final kind in MarkKind.values) {
          await store.saveMark(
            MarkAction(k, kind, (
              style: kind == MarkKind.line
                  ? MarkStyle.singleLine
                  : MarkStyle.circle,
              color: MarkColor.red,
            ), createdAt: 900),
          );
        }
      }
      final snapshot = store.captureMarks(at: 1000);
      final entered = Completer<void>(), release = Completer<void>();
      Future<void> delayedClear() async {
        entered.complete();
        await release.future;
        await store.clearMarks(null, snapshot: snapshot);
      }

      final clearing = delayedClear();
      await entered.future;
      await store.applyRemote([
        SyncRecord(SyncKind.mark, 'late-line', 'remote', 1001, {
          'word': key,
          'kind': 'line',
          'style': 'doubleLine',
          'color': 'blue',
        }),
        SyncRecord(SyncKind.word, 'late-word', 'remote', 1001, {
          'word': key,
          'black': true,
          'counted': true,
        }),
      ]);
      release.complete();
      await clearing;
      expect(store.state(key), (black: true, count: 2));
      expect(store.marks(key).line?.style, MarkStyle.doubleLine);
      expect(store.marks(key).shape, isNull);
      expect(store.state(old), (black: false, count: 1));
      for (final kind in [SyncKind.word, SyncKind.mark]) {
        final removals = (await store.pendingUploads(kind)).where(
          (r) => kind == SyncKind.word
              ? r.fields['black'] == false
              : r.fields['style'] == '',
        );
        expect(removals, isNotEmpty);
        expect(removals.every((r) => r.createdAt == 1000), isTrue);
      }
      await store.applyRemote([
        SyncRecord(SyncKind.word, 'after-word', 'remote', 1001, {
          'word': old,
          'black': true,
          'counted': true,
        }),
        for (final kind in MarkKind.values)
          SyncRecord(SyncKind.mark, 'after-${kind.name}', 'remote', 1001, {
            'word': old,
            'kind': kind.name,
            'style': kind == MarkKind.line ? 'singleLine' : 'circle',
            'color': 'green',
          }),
      ]);
      expect(store.state(old), (black: true, count: 2));
      expect(store.marks(old).line, isNotNull);
      expect(store.marks(old).shape, isNotNull);
    },
  );

  proof(
    'a held action tied with press time clears using monotonic time',
    () async {
      final key = wordKey('1:1:1');
      await store.applyRemote([
        SyncRecord(
          SyncKind.word,
          'ffffffff-ffff-ffff-ffff-ffffffffff00',
          'remote',
          1000,
          {'word': key, 'black': true, 'counted': true},
        ),
        SyncRecord(
          SyncKind.mark,
          'ffffffff-ffff-ffff-ffff-ffffffffff01',
          'remote',
          1000,
          {'word': key, 'kind': 'line', 'style': 'singleLine', 'color': 'red'},
        ),
      ]);
      await store.clearMarks(null, snapshot: store.captureMarks(at: 1000));
      expect(store.state(key), (black: false, count: 1));
      expect(store.marks(key), noMarks);
      for (final kind in [SyncKind.word, SyncKind.mark]) {
        expect((await store.pendingUploads(kind)).single.createdAt, 1001);
      }
    },
  );
  proof(
    'unseen pre-press pulls and replaced winners survive membership clear',
    () async {
      final held = wordKey('1:1:1'),
          unseen = wordKey('1:2:1'),
          unchanged = wordKey('1:3:1');
      for (final key in [held, unchanged]) {
        await store.save(WordAction(key, true, createdAt: 900));
        for (final kind in MarkKind.values) {
          await store.saveMark(
            MarkAction(key, kind, (
              style: kind == MarkKind.line
                  ? MarkStyle.singleLine
                  : MarkStyle.circle,
              color: MarkColor.red,
            ), createdAt: 900),
          );
        }
      }
      final snapshot = store.captureMarks(at: 1000);
      final entered = Completer<void>(), release = Completer<void>();
      Future<void> delayedClear() async {
        entered.complete();
        await release.future;
        await store.clearMarks(null, snapshot: snapshot);
      }

      final clearing = delayedClear();
      await entered.future;
      await store.applyRemote([
        for (final key in [held, unseen]) ...[
          SyncRecord(SyncKind.word, 'pulled-word-$key', 'remote', 950, {
            'word': key,
            'black': true,
            'counted': true,
          }),
          for (final kind in MarkKind.values)
            SyncRecord(
              SyncKind.mark,
              'pulled-${kind.name}-$key',
              'remote',
              950,
              {
                'word': key,
                'kind': kind.name,
                'style': kind == MarkKind.line ? 'doubleLine' : 'rectangle',
                'color': 'blue',
              },
            ),
        ],
      ]);
      release.complete();
      await clearing;
      for (final key in [held, unseen]) {
        expect(store.state(key), (black: true, count: key == held ? 2 : 1));
        expect(store.marks(key).line?.color, MarkColor.blue);
        expect(store.marks(key).shape?.color, MarkColor.blue);
      }
      expect(store.state(unchanged), (black: false, count: 1));
      expect(store.marks(unchanged), noMarks);
      await expectLater(
        Future<void>(() => snapshot.ids.add('later')),
        throwsUnsupportedError,
      );
      await store.clearMarks(null, snapshot: store.captureMarks(at: 1100));
      for (final key in [held, unseen]) {
        expect(store.state(key), (black: false, count: key == held ? 2 : 1));
        expect(store.marks(key), noMarks);
      }
    },
  );

  proof(
    'clock rollback clears held components and queued pre-press actions',
    () async {
      final held = wordKey('1:1:1'), queued = wordKey('1:2:1');
      await store.save(WordAction(held, true, createdAt: 5000));
      for (final kind in MarkKind.values) {
        await store.saveMark(
          MarkAction(held, kind, (
            style: kind == MarkKind.line
                ? MarkStyle.singleLine
                : MarkStyle.circle,
            color: MarkColor.red,
          ), createdAt: 5000),
        );
      }
      final word = WordAction(queued, true, createdAt: 5000);
      final line = MarkAction(queued, MarkKind.line, (
        style: MarkStyle.doubleLine,
        color: MarkColor.green,
      ), createdAt: 5000);
      final shape = MarkAction(queued, MarkKind.shape, (
        style: MarkStyle.rectangle,
        color: MarkColor.blue,
      ), createdAt: 5000);
      final snapshot = store.captureMarks(
        at: 4000,
        pending: [word.uuid, line.uuid, shape.uuid],
      );
      await store.save(word);
      await store.saveMark(line);
      await store.saveMark(shape);
      await store.clearMarks(null, snapshot: snapshot);
      for (final key in [held, queued]) {
        expect(store.state(key), (black: false, count: 1));
        expect(store.marks(key), noMarks);
      }
      for (final kind in [SyncKind.word, SyncKind.mark]) {
        final removals = (await store.pendingUploads(kind)).where(
          (r) => kind == SyncKind.word
              ? r.fields['black'] == false
              : r.fields['style'] == '',
        );
        expect(removals, hasLength(kind == SyncKind.word ? 2 : 4));
        expect(removals.every((r) => r.createdAt == 5001), isTrue);
      }
    },
  );
  proof(
    'membership tracks acknowledgement winners and restores them on reopen',
    () async {
      final key = wordKey('1:1:1');
      await store.applyRemote([
        SyncRecord(SyncKind.word, 'held-word', 'remote', 900, {
          'word': key,
          'black': true,
          'counted': true,
        }),
        for (final kind in MarkKind.values)
          SyncRecord(SyncKind.mark, 'held-${kind.name}', 'remote', 900, {
            'word': key,
            'kind': kind.name,
            'style': kind == MarkKind.line ? 'singleLine' : 'circle',
            'color': 'red',
          }),
      ]);
      await store.save(WordAction(key, false, createdAt: 1000));
      for (final kind in MarkKind.values) {
        await store.saveMark(
          MarkAction(key, kind, (
            style: kind == MarkKind.line
                ? MarkStyle.doubleLine
                : MarkStyle.rectangle,
            color: MarkColor.green,
          ), createdAt: 1000),
        );
      }
      final beforeAck = store.captureMarks(at: 1100);
      for (final kind in [SyncKind.word, SyncKind.mark]) {
        for (final action in await store.pendingUploads(kind)) {
          await store.markUploaded(action, serverTime: 800);
        }
      }
      expect(store.state(key), (black: true, count: 1));
      expect(store.marks(key).line?.color, MarkColor.red);
      await store.clearMarks(null, snapshot: beforeAck);
      expect(store.state(key).black, isTrue);
      expect(store.marks(key).shape?.color, MarkColor.red);
      final afterAck = store.captureMarks(at: 1100);
      expect(afterAck.ids, {'held-word', 'held-line', 'held-shape'});
      await store.close();
      store = await SqliteRevealStore.open(
        databasePath: '${dir.path}/proof.db',
      );
      expect(store.captureMarks(at: 1100).ids, afterAck.ids);
      await store.clearMarks(null, snapshot: store.captureMarks(at: 1100));
      expect(store.state(key), (black: false, count: 1));
      expect(store.marks(key), noMarks);
    },
  );
  proof(
    'a new winning UUID survives even when every displayed value is unchanged',
    () async {
      final key = wordKey('1:1:1');
      Future<void> edit(int at) async {
        await store.save(WordAction(key, true, createdAt: at));
        for (final kind in MarkKind.values) {
          await store.saveMark(
            MarkAction(key, kind, (
              style: kind == MarkKind.line
                  ? MarkStyle.singleLine
                  : MarkStyle.circle,
              color: MarkColor.red,
            ), createdAt: at),
          );
        }
      }

      await edit(900);
      final snapshot = store.captureMarks(at: 1000);
      await edit(950);
      expect(
        store.captureMarks(at: 1000).ids.intersection(snapshot.ids),
        isEmpty,
      );
      await store.clearMarks(null, snapshot: snapshot);
      expect(store.state(key), (black: true, count: 1));
      expect(store.marks(key).line?.color, MarkColor.red);
      expect(store.marks(key).shape?.color, MarkColor.red);
    },
  );
}
