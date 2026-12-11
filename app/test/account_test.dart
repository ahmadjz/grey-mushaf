import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';
import 'package:http/testing.dart';

import 'sync_fakes.dart';

void main() {
  late FakeLocal local;
  late FakeServer server;
  late SyncEngine engine;

  setUp(() {
    local = FakeLocal();
    server = FakeServer();
    engine = SyncEngine(
      local,
      PocketBaseApi('http://pb', client: MockClient(server.handle)),
      online: const Stream.empty(),
      poll: null,
    );
  });

  Future<void> showSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SyncSettings(engine: engine, theme: ThemeData()),
        ),
      ),
    );
  }

  testWidgets(
    'signed out, the Account row opens the sign-in screen (R78, R82)',
    (tester) async {
      await showSettings(tester);
      expect(find.text('لم تسجل الدخول · المزامنة متوقفة'), findsOneWidget);
      expect(find.text('مزامنة الآن'), findsNothing);
      await tester.tap(find.text('الحساب'));
      await tester.pumpAndSettle();
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('Create account'), findsNothing);
      expect(find.text('Forgot password'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('account-email')),
        'a@x',
      );
      await tester.enterText(
        find.byKey(const ValueKey('account-password')),
        'bad',
      );
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();
      expect(
        find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة'),
        findsOneWidget,
      );

      server.verified = false;
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();
      expect(
        find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة'),
        findsOneWidget,
      );

      server.verified = true;
      await tester.enterText(
        find.byKey(const ValueKey('account-password')),
        'right-password',
      );
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();
      expect(find.text('تسجيل الدخول'), findsNothing);
      expect(find.text('a@x'), findsOneWidget);
      expect(find.text('مزامنة الآن'), findsOneWidget);
    },
  );

  testWidgets(
    'signed in, Settings shows the last sync and changes waiting (R58)',
    (tester) async {
      local.pending.addAll([wordRecord('u1'), wordRecord('u2')]);
      await engine.signIn('a@x', 'right-password');
      await engine.sync();
      local.pending.add(wordRecord('u3'));
      engine.localChanged();
      await showSettings(tester);
      await tester.pump();
      expect(
        find.textContaining(
          RegExp(r'^آخر مزامنة \d\d:\d\d · تغيير واحد معلق$'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('مزامنة الآن'));
      await tester.runAsync(() => engine.sync());
      await tester.pump();
      expect(find.textContaining('لا توجد تغييرات معلقة'), findsOneWidget);

      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pump();
      expect(find.text('لم تسجل الدخول · المزامنة متوقفة'), findsOneWidget);
      expect(await local.pendingCount(), 0);
      expect(local.values['owner'], 'user-a');
      engine.dispose();
    },
  );

  test('the summary names the day for an older sync', () {
    local.values['last_sync'] =
        '${DateTime(2026, 11, 18, 9, 5).millisecondsSinceEpoch}';
    expect(
      syncSummary(engine, DateTime(2026, 11, 20, 12)),
      'آخر مزامنة 18 نوفمبر 09:05 · لا توجد تغييرات معلقة',
    );
    local.values.remove('last_sync');
    expect(
      syncSummary(engine, DateTime(2026, 11, 20, 12)),
      'لم تتم المزامنة بعد · لا توجد تغييرات معلقة',
    );
  });
}
