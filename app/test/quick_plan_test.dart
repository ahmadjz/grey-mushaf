import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_data.dart';
import 'package:greymushaf/sync.dart';
import 'package:http/testing.dart';

import 'sync_fakes.dart';

const quickData = <String, Object?>{
  'ranges': [
    [10, 14],
  ],
  'amount': 2,
  'days': 3,
};
void main() {
  test('quick validates review-shaped plans, starts, removals and logs', () {
    bool plan(Map<String, Object?> data) =>
        validWird('plan_actions', {'kind': 'quick', 'data': data});
    expect(plan(quickData), isTrue);
    expect(
      plan({
        ...quickData,
        'start': 12,
        'startDate': '2026-12-06',
        'startAt': 1,
      }),
      isTrue,
    );
    expect(plan({...quickData, 'start': 12}), isFalse);
    expect(plan({...quickData, 'days': 8}), isFalse);
    expect(plan({'removed': true}), isTrue);
    expect(plan({'removed': false}), isFalse);
    expect(plan({'removed': true, 'days': 3}), isFalse);
    for (final pages in [
      [10, 11],
      [],
      [605],
    ]) {
      expect(
        validWird('day_log_actions', {
          'kind': 'quick',
          'date': '2026-12-06',
          'data': {'pages': pages},
        }),
        pages.isNotEmpty && pages.first == 10,
      );
    }
  });
  test(
    'updating replays both skipped quick collections exactly once',
    () async {
      final local = FakeLocal()
        ..values.addAll({
          'token': 'token-user-a',
          'owner': 'user-a',
          'token_at': '${DateTime.now().millisecondsSinceEpoch}',
          'plans_replayed_for_removals': '1',
          'cursor_plan': '7',
          'cursor_dayLog': '9',
        });
      final server = FakeServer();
      for (final (collection, seq, uuid, extra) in [
        (
          'plan_actions',
          7,
          'skipped-plan',
          <String, Object?>{'data': quickData},
        ),
        (
          'day_log_actions',
          9,
          'skipped-log',
          <String, Object?>{
            'date': '2026-12-06',
            'data': {
              'pages': [10, 11],
            },
          },
        ),
      ]) {
        server.records[collection]!.add({
          'uuid': uuid,
          'device': 'other',
          'created_at': 1,
          'seq': seq,
          'kind': 'quick',
          ...extra,
        });
      }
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
      await engine.sync();
      expect(engine.problem, isNull);
      expect(local.applied.map((r) => r.uuid), ['skipped-plan', 'skipped-log']);
      expect(local.values['cursor_plan'], '7');
      expect(local.values['cursor_dayLog'], '9');
      await engine.sync();
      expect(local.applied, hasLength(2));
    },
  );
}
