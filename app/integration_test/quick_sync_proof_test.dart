import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/wird_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

// A real PocketBase connection with an explicit network outage, no fake server.
class ProofConnection extends http.BaseClient {
  final inner = http.Client();
  bool offline = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (offline) throw const SocketException('proof offline');
    return inner.send(request);
  }

  @override
  void close() => inner.close();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment('QUICK_PHASE', defaultValue: 'write');
  const email = String.fromEnvironment('SYNC_EMAIL');
  const password = String.fromEnvironment('SYNC_PASSWORD');
  final quran = QuranWords([
    for (var p = 1; p <= 30; p++) PlannerWord(p, '1:$p:1'),
  ]);
  testWidgets('quick real server offline restart convergence ($phase)', (
    t,
  ) async {
    final file = path.join(await getDatabasesPath(), 'quick-sync-proof.db');
    if (phase != 'reconnect') await deleteDatabase(file);
    final store = await SqliteRevealStore.open(databasePath: file);
    final network = ProofConnection();
    final engine = SyncEngine(
      store,
      PocketBaseApi(syncServer, client: network, retryDelay: Duration.zero),
      online: const Stream.empty(),
      poll: null,
    );
    final now = DateTime(2026, 12, 6, 12);
    Future<void> show() async {
      await t.pumpWidget(
        MaterialApp(
          home: WirdScreen(
            repository: StoredWird(store),
            quran: quran,
            now: () => now,
            onOpen: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> tap(String key) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.tap(find.byKey(ValueKey(key)));
      await t.pumpAndSettle();
    }

    Future<void> type(String key, String value) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.enterText(find.byKey(ValueKey(key)), value);
    }

    try {
      if (phase == 'write') {
        await engine.signIn(email, password);
        await engine.sync();
        expect(engine.problem, isNull);
        await store.saveWird(SyncKind.plan, 'review', {
          'ranges': [
            [1, 6],
          ],
          'amount': 2,
          'days': 5,
        });
        await store.saveWird(SyncKind.dayLog, 'review', {
          'pages': [1, 2],
        }, date: '2026-12-06');
        await engine.sync();
        expect(engine.problem, isNull);
        network.offline = true;
        await show();
        await t.tap(find.text('الخطة'));
        await t.pumpAndSettle();
        await type('quick-from-0', '10');
        await type('quick-to-0', '30');
        await type('quick-amount', '2');
        await tap('quick-day-3');
        await tap('quick-save');
        await t.tap(find.text('اليوم'));
        await t.pumpAndSettle();
        await t.tap(find.text('تسجيل النظرة السريعة'));
        await t.pumpAndSettle();
        await type('quick-end', '11');
        await t.tap(find.text('تسجيل'));
        await t.pumpAndSettle();
        await engine.sync();
        expect(engine.problem, isA<Offline>());
        expect(await store.pendingCount(), 2);
      } else {
        if (phase == 'reconnect') {
          expect(await store.pendingCount(), 2);
          expect(
            (await store.wirdValues(SyncKind.plan))
                .where((r) => r['kind'] == 'quick'),
            hasLength(1),
          );
        } else {
          await engine.signIn(email, password);
        }
        await engine.sync();
        expect(engine.problem, isNull);
        expect(await store.pendingCount(), 0);
        await show();
      }
      expect(find.text('نظرة سريعة'), findsOneWidget);
      expect(find.text('صفحة \u206610–11\u2069'), findsOneWidget);
      await t.tap(find.text('الإحصائيات'));
      await t.pumpAndSettle();
      expect(find.text('نظرة سريعة · هذا الأسبوع 1/3'), findsOneWidget);
      expect(find.text('مراجعة · هذا الأسبوع 1/5'), findsOneWidget);
      final logs = await store.wirdValues(SyncKind.dayLog);
      expect(logs.where((r) => r['kind'] == 'quick'), hasLength(1));
      expect(
        (logs.singleWhere((r) => r['kind'] == 'review')['data']
            as Map)['pages'],
        [1, 2],
      );
      final stats = WirdPlanner(quran, now: () => now).stats(
        ReviewPlan([PageRange(1, 6)], 2, 5),
        null,
        [
          DayLog.review('2026-12-06', [1, 2]),
          DayLog.quick('2026-12-06', [10, 11]),
        ],
      );
      expect(
        [
          stats.pagesReviewed,
          stats.weekStreak,
          stats.reviewCycles,
          stats.quickThisWeek,
        ],
        [2, 0, 0, 1],
      );
      debugPrint(
        'QUICK_PROOF phase=$phase pid=$pid plan=quick count=1/3 review=2,0,0 pending=${await store.pendingCount()}',
      );
      // Leave the verified statistics visible long enough for an external capture.
      if (const bool.fromEnvironment('QUICK_CAPTURE')) {
        await Future<void>.delayed(const Duration(seconds: 15));
      }
    } finally {
      engine.dispose();
      network.close();
      await store.close();
      if (phase != 'write') await deleteDatabase(file);
    }
  });
}
