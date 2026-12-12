import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';
import 'package:greymushaf/web_shell.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'sync_fakes.dart';

void main() {
  for (final web in [false, true]) {
    for (final sent in [false, true]) {
      testWidgets('signup handoff web=$web mail=$sent survives form disposal', (
        tester,
      ) async {
        final local = FakeLocal();
        final server = FakeServer();
        final requests = <http.Request>[];
        final engine = SyncEngine(
          local,
          PocketBaseApi(
            'http://pb',
            client: MockClient((r) async {
              requests.add(r);
              if (r.url.path.endsWith('/signup')) {
                return http.Response(
                  jsonEncode({'verificationSent': sent}),
                  201,
                );
              }
              return server.handle(r);
            }),
          ),
          online: const Stream.empty(),
          poll: null,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: web
                ? WebShell(
                    openReader: () async => Scaffold(
                      body: Column(
                        children: [
                          const Text('reader'),
                          SyncSettings(engine: engine, theme: ThemeData()),
                        ],
                      ),
                    ),
                  )
                : Scaffold(
                    body: SyncSettings(engine: engine, theme: ThemeData()),
                  ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('الحساب'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('إنشاء حساب'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('account-invite')), findsNothing);
        for (final (key, value) in [
          ('account-name', 'صديق'),
          ('account-email', 'a@x'),
          ('account-password', 'right-password'),
        ]) {
          await tester.enterText(find.byKey(ValueKey(key)), value);
        }
        await tester.ensureVisible(find.text('إنشاء الحساب'));
        await tester.tap(find.text('إنشاء الحساب'));
        await tester.pumpAndSettle();
        expect(engine.signedIn, isTrue);
        expect(find.textContaining('التأكيد اختياري'), findsOneWidget);
        expect(
          find.textContaining(sent ? 'أرسلنا' : 'تعذر إرسال'),
          findsOneWidget,
        );
        expect(find.text('دعوة صديق'), findsNothing);
        expect(find.text(web ? 'reader' : 'مزامنة الآن'), findsOneWidget);
        final signup = requests.singleWhere(
          (r) => r.url.path.endsWith('/signup'),
        );
        expect((jsonDecode(signup.body) as Map).containsKey('code'), isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
        engine.dispose();
      });
    }
  }
  testWidgets('failed auto login retries login without registering again', (
    tester,
  ) async {
    var registrations = 0, logins = 0;
    final server = FakeServer();
    final local = FakeLocal();
    final engine = SyncEngine(
      local,
      PocketBaseApi(
        'http://pb',
        client: MockClient((r) async {
          if (r.url.path.endsWith('/signup')) {
            registrations++;
            return http.Response('{"verificationSent":true}', 201);
          }
          if (r.url.path.endsWith('/auth-with-password') && logins++ == 0) {
            return http.Response('{}', 503);
          }
          return server.handle(r);
        }),
      ),
      online: const Stream.empty(),
      poll: null,
    );
    await tester.pumpWidget(
      MaterialApp(home: AccountScreen(engine: engine, popOnSignIn: false)),
    );
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    for (final (key, value) in [
      ('account-name', 'صديق'),
      ('account-email', 'a@x'),
      ('account-password', 'right-password'),
    ]) {
      await tester.enterText(find.byKey(ValueKey(key)), value);
    }
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(engine.signedIn, isFalse);
    expect(find.textContaining('تم إنشاء الحساب'), findsOneWidget);
    expect(find.textContaining('التأكيد اختياري'), findsOneWidget);
    expect(find.text('تعذر تسجيل الدخول (503)'), findsOneWidget);
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(engine.signedIn, isTrue);
    expect(registrations, 1);
    expect(logins, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    engine.dispose();
  });
  for (final succeeds in [true, false]) {
    testWidgets('resend completes across token renewal success=$succeeds', (
      tester,
    ) async {
      final response = Completer<http.Response>();
      final server = FakeServer()..verified = false;
      var sends = 0;
      final local = FakeLocal()
        ..values.addAll({'token': 'old', 'owner': 'user-a', 'email': 'a@x'});
      final engine = SyncEngine(
        local,
        PocketBaseApi(
          'http://pb',
          client: MockClient((r) async {
            if (r.url.path.endsWith('/request-verification')) {
              sends++;
              return sends == 1 ? response.future : http.Response('', 204);
            }
            return server.handle(r);
          }),
        ),
        online: const Stream.empty(),
        poll: null,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyncSettings(engine: engine, theme: ThemeData()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد البريد الإلكتروني'));
      await tester.pump();
      await engine.sync();
      await tester.pump();
      expect(local.syncValue('token'), 'fresh-user-a');
      response.complete(http.Response('', succeeds ? 204 : 503));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.textContaining(succeeds ? 'أرسلنا رسالة' : 'تعذر إرسال'),
        findsOneWidget,
      );
      await tester.tap(find.text('تأكيد البريد الإلكتروني'));
      await tester.pumpAndSettle();
      expect(sends, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      engine.dispose();
    });
  }
  testWidgets(
    'settings refresh on entry/resume, resend, failures and stale signout',
    (tester) async {
      var verified = false, fail = false, sends = 0;
      final statusRequests = <bool>[];
      final requests = <http.Request>[];
      Completer<http.Response>? delayed;
      final local = FakeLocal()
        ..values.addAll({'token': 'token', 'owner': 'user', 'email': 'a@x'});
      final engine = SyncEngine(
        local,
        PocketBaseApi(
          'http://pb',
          client: MockClient((r) async {
            if (r.url.path.endsWith('/request-verification')) {
              sends++;
              return http.Response('', 204);
            }
            statusRequests.add(verified);
            requests.add(r);
            if (delayed != null) return delayed.future;
            return http.Response(
              jsonEncode({'verified': verified}),
              fail ? 503 : 200,
            );
          }),
        ),
        online: const Stream.empty(),
        poll: null,
      );
      Future<void> show(String key) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SyncSettings(
                key: ValueKey(key),
                engine: engine,
                theme: ThemeData(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show('first');
      expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
      await tester.tap(find.text('تأكيد البريد الإلكتروني'));
      await tester.pumpAndSettle();
      expect(sends, 1);
      verified = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(statusRequests, [false, true]);
      expect(find.text('البريد الإلكتروني مؤكّد'), findsOneWidget);
      expect(find.text('تأكيد البريد الإلكتروني'), findsNothing);
      fail = true;
      await show('reenter');
      expect(engine.signedIn, isTrue);
      expect(find.text('مزامنة الآن'), findsOneWidget);
      expect(find.textContaining('تعذر تحميل حالة البريد'), findsOneWidget);
      delayed = Completer<http.Response>();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await engine.signOut();
      await tester.pumpAndSettle();
      delayed.complete(http.Response('{"verified":true}', 200));
      await tester.pumpAndSettle();
      expect(find.text('البريد الإلكتروني مؤكّد'), findsNothing);
      expect(engine.signedIn, isFalse);
      expect(requests, isNotEmpty);
      for (final request in requests) {
        expect(request.url.path, '/api/collections/users/records/user');
        expect(request.headers['Authorization'], 'token');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      engine.dispose();
    },
  );
}
