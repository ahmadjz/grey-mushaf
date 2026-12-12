import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/sync_local.dart';
import 'package:greymushaf/web_shell.dart';
import 'package:http/testing.dart';

import 'sync_fakes.dart';

void main() {
  late FakeLocal local;
  late FakeServer server;
  late SyncEngine engine;
  late int readersOpened;
  late int failReaderLoads;
  Completer<Widget>? delayedReader;

  setUp(() {
    local = FakeLocal();
    server = FakeServer();
    engine = SyncEngine(
      local,
      PocketBaseApi('http://pb', client: MockClient(server.handle)),
      online: const Stream.empty(),
      poll: null,
    );
    readersOpened = 0;
    failReaderLoads = 0;
    delayedReader = null;
  });
  tearDown(() => engine.dispose());

  Widget reader() => Scaffold(
    body: Builder(
      builder: (context) => Column(
        children: [
          const Text('reader'),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(),
                  body: SyncSettings(engine: engine, theme: ThemeData()),
                ),
              ),
            ),
            child: const Text('settings'),
          ),
        ],
      ),
    ),
  );

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WebShell(
          openReader: () async {
            readersOpened++;
            if (failReaderLoads-- > 0) throw StateError('asset 503');
            return delayedReader?.future ?? Future.value(reader());
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('signed out opens the reader without a web session', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('reader'), findsOneWidget);
    expect(find.byKey(const ValueKey('account-email')), findsNothing);
    expect(readersOpened, 1);
    expect(server.requests, isEmpty);
  });

  testWidgets('Settings sign-in and sign-out preserve reader and navigation', (
    tester,
  ) async {
    await show(tester);
    final original = tester.element(find.text('reader'));
    await tester.tap(find.text('settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('account-row')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('account-email')), 'a@x');
    await tester.enterText(
      find.byKey(const ValueKey('account-password')),
      'right-password',
    );
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('account-row')), findsOneWidget);
    expect(local.syncValue('owner'), 'user-a');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.element(find.text('reader')), same(original));
    expect(readersOpened, 1);
    expect(server.sessions, isEmpty);
  });

  testWidgets('sync expiry retains the same reader and local data', (
    tester,
  ) async {
    await local.saveSyncValues({'token': 'expired', 'owner': 'user-a'});
    local.pending.add(
      SyncRecord(SyncKind.word, 'guest-reveal', fakeDevice, 1000, {
        'word': fakeWord,
        'black': true,
        'counted': true,
      }),
    );
    final pending = local.pending.single;
    server.failNextWith = 401;
    await show(tester);
    expect(find.text('reader'), findsOneWidget);
    final original = tester.element(find.text('reader'));
    await engine.sync();
    await tester.pumpAndSettle();
    expect(local.syncValue('token'), isNull);
    expect(engine.problem, isA<SignedOut>());
    expect(server.requests, ['POST /api/collections/users/auth-refresh']);
    expect(local.syncValue('owner'), 'user-a');
    expect(local.pending.single, same(pending));
    expect(await local.pendingCount(), 1);
    expect(tester.element(find.text('reader')), same(original));
    expect(readersOpened, 1);
    expect(server.sessions, isEmpty);
  });

  testWidgets('a failed anonymous asset load offers retry', (tester) async {
    failReaderLoads = 1;
    await show(tester);
    expect(find.text('تعذر تحميل المصحف'), findsOneWidget);
    expect(find.text('reader'), findsNothing);
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('reader'), findsOneWidget);
    expect(readersOpened, 2);
    expect(server.sessions, isEmpty);
  });

  testWidgets('sign-out during loading retains the pending reader', (
    tester,
  ) async {
    await local.saveSyncValues({'token': 'old', 'owner': 'user-a'});
    delayedReader = Completer<Widget>();
    await show(tester);
    await engine.signOut();
    delayedReader!.complete(reader());
    await tester.pumpAndSettle();
    expect(find.text('reader'), findsOneWidget);
    expect(readersOpened, 1);
    expect(server.sessions, isEmpty);
  });

  testWidgets('a reader completed after disposal is ignored', (tester) async {
    delayedReader = Completer<Widget>();
    await show(tester);
    await tester.pumpWidget(const MaterialApp(home: Text('replacement')));
    delayedReader!.complete(reader());
    await tester.pumpAndSettle();
    expect(find.text('replacement'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
