import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_data.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:http/testing.dart';

import 'sync_fakes.dart';

void main() {
  test('hifz days are optional for legacy plans but otherwise integer 1–7', () {
    final data = <String, Object?>{
      'ranges': [
        [1, 10],
      ],
      'unit': 'half',
      'recent': 10,
    };
    bool valid(Map<String, Object?> d) =>
        validWird('plan_actions', {'kind': 'hifz', 'data': d});
    expect(valid(data), isTrue);
    for (final days in [1, 7]) {
      expect(valid({...data, 'days': days}), isTrue);
    }
    for (final days in [null, 0, 8, 1.5, '5', true]) {
      expect(valid({...data, 'days': days}), isFalse, reason: '$days');
    }
  });
  test(
    'planner edits upload and pull with separate cursors and change flag',
    () async {
      final a = FakeLocal();
      final server = FakeServer();
      final engine = SyncEngine(
        a,
        PocketBaseApi(
          'http://pb',
          client: MockClient(server.handle),
          retryDelay: Duration.zero,
        ),
        online: const Stream.empty(),
        poll: null,
      );
      a.pending.addAll([
        const SyncRecord(SyncKind.plan, 'plan-1', fakeDevice, 100, {
          'kind': 'review',
          'data': {
            'ranges': [
              [1, 10],
            ],
            'amount': 2,
            'days': 5,
          },
        }),
        const SyncRecord(SyncKind.dayLog, 'log-1', fakeDevice, 200, {
          'kind': 'recent',
          'date': '2026-11-30',
          'data': {'done': true},
        }),
      ]);
      await engine.signIn('a@x', 'right-password');
      await engine.sync();
      expect(engine.problem, isNull);
      expect(a.uploaded, {'plan-1', 'log-1'});
      expect(a.applied.map((r) => r.kind).toSet(), {
        SyncKind.plan,
        SyncKind.dayLog,
      });
      expect(a.values['cursor_plan'], '1');
      expect(a.values['cursor_dayLog'], '1');
      final change = await a.applyRemote(a.pending);
      expect(change.planner, isTrue);
      expect(change.words, isEmpty);
      expect(change.isEmpty, isFalse);
      engine.dispose();
    },
  );
  test('malformed planner wire records are refused', () {
    expect(
      parseRemote(SyncKind.plan, {
        'uuid': 'u',
        'device': 'd',
        'created_at': 1,
        'kind': 'review',
        'data': {},
      }),
      isNull,
    );
    expect(
      parseRemote(SyncKind.dayLog, {
        'uuid': 'u',
        'device': 'd',
        'created_at': 1,
        'kind': 'recent',
        'date': '2026-02-30',
        'data': {'done': true},
      }),
      isNull,
    );
  });
  test('a retried planner upload with nested JSON is acknowledged', () async {
    final local = FakeLocal();
    final server = FakeServer();
    final engine = SyncEngine(
      local,
      PocketBaseApi(
        'http://pb',
        client: MockClient(server.handle),
        retryDelay: Duration.zero,
      ),
      online: const Stream.empty(),
      poll: null,
    );
    addTearDown(engine.dispose);
    local.pending.add(
      const SyncRecord(SyncKind.plan, 'retry-plan', fakeDevice, 100, {
        'kind': 'review',
        'data': {
          'ranges': [
            [1, 10],
          ],
          'amount': 2,
          'days': 5,
        },
      }),
    );
    await engine.signIn('a@x', 'right-password');
    await engine.sync();
    expect(engine.problem, isNull);
    local.uploaded.clear(); // server stored it; the response/ack was lost
    await engine.sync();
    expect(engine.problem, isNull);
    expect(local.uploaded, {'retry-plan'});
    expect(server.records['plan_actions'], hasLength(1));
    final stored = server.records['plan_actions']!.single;
    stored['data'] = {
      'days': 5,
      'amount': 2,
      'ranges': [
        [1, 10],
      ],
    };
    local.uploaded.clear();
    await engine.sync();
    expect(engine.problem, isNull); // object key order is immaterial
    stored['data'] = {
      'days': 5,
      'amount': 3,
      'ranges': [
        [1, 10],
      ],
    };
    local.uploaded.clear();
    await engine.sync();
    expect(
      engine.problem,
      isA<Refused>(),
    ); // a real payload conflict is refused
    expect(local.uploaded, isEmpty);
  });
}
