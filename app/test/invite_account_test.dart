import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

import 'sync_fakes.dart';

void main() {
  testWidgets('signup is visible and disabled on an R83-bound device', (
    tester,
  ) async {
    final local = FakeLocal();
    final engine = SyncEngine(
      local,
      PocketBaseApi('http://pb', client: MockClient(FakeServer().handle)),
      online: const Stream.empty(),
      poll: null,
    );
    await tester.pumpWidget(MaterialApp(home: AccountScreen(engine: engine)));
    expect(find.text('إنشاء حساب'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
    local.values['owner'] = 'another';
    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(key: const ValueKey('bound'), engine: engine),
      ),
    );
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'إنشاء حساب'),
    );
    expect(button.onPressed, isNull);
    expect(find.text(const OtherAccount().message), findsOneWidget);
    engine.dispose();
  });

  testWidgets('signup rejects short password before sending a request', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final local = FakeLocal()..values['sentinel'] = 'kept';
    final engine = SyncEngine(
      local,
      PocketBaseApi(
        'http://pb',
        client: MockClient((request) async {
          requests.add(request);
          return http.Response(jsonEncode({'verificationSent': true}), 201);
        }),
      ),
      online: const Stream.empty(),
      poll: null,
    );
    await tester.pumpWidget(MaterialApp(home: AccountScreen(engine: engine)));
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    for (final (key, value) in [
      ('account-invite', 'CODE'),
      ('account-name', 'صديق'),
      ('account-email', 'friend@test.local'),
      ('account-password', '1234567'),
    ]) {
      await tester.enterText(find.byKey(ValueKey(key)), value);
    }
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(
      find.text('كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
      findsOneWidget,
    );
    expect(find.text('8 أحرف على الأقل'), findsOneWidget);
    expect(requests, isEmpty);
    expect(local.values, {'sentinel': 'kept'});
    await tester.enterText(
      find.byKey(const ValueKey('account-password')),
      '12345678',
    );
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(find.textContaining('أرسلنا رسالة التفعيل'), findsOneWidget);
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    engine.dispose();
  });

  test(
    'registration and email requests preserve all local auth and data',
    () async {
      final requests = <http.Request>[];
      final local = FakeLocal()..values['sentinel'] = 'kept';
      final engine = SyncEngine(
        local,
        PocketBaseApi(
          'http://pb',
          client: MockClient((request) async {
            requests.add(request);
            if (request.url.path.endsWith('/signup')) {
              return http.Response(jsonEncode({'verificationSent': true}), 201);
            }
            return http.Response('', 204);
          }),
        ),
        online: const Stream.empty(),
        poll: null,
      );
      expect(
        await engine.register('CODE', 'صديق', ' a@x ', 'password'),
        isTrue,
      );
      await engine.api.requestVerification(' a@x ');
      await engine.api.requestPasswordReset(' a@x ');
      expect(local.values, {'sentinel': 'kept'});
      expect(
        requests.every(
          (request) => !request.headers.containsKey('Authorization'),
        ),
        isTrue,
      );
      local.values['owner'] = 'persisted';
      await expectLater(
        Future.sync(() => engine.register('CODE', 'صديق', 'b@x', 'password')),
        throwsA(isA<OtherAccount>()),
      );
      expect(requests, hasLength(3));
      engine.dispose();
    },
  );

  testWidgets(
    'friend never sees invite action; owner sees the server capability',
    (tester) async {
      for (final allowed in [false, true]) {
        final local = FakeLocal()
          ..values.addAll({'token': 'token', 'owner': 'user', 'email': 'a@x'});
        final engine = SyncEngine(
          local,
          PocketBaseApi(
            'http://pb',
            client: MockClient(
              (request) async =>
                  http.Response(jsonEncode({'canInvite': allowed}), 200),
            ),
          ),
          online: const Stream.empty(),
          poll: null,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: AccountScreen(key: ValueKey(allowed), engine: engine),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('دعوة صديق'), allowed ? findsOneWidget : findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        engine.dispose();
      }
    },
  );

  PocketBaseApi responseApi(int status, Object? body) => PocketBaseApi(
    'http://pb',
    client: MockClient(
      (_) async => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ),
  );

  for (final (label, body) in <(String, Object?)>[
    ('null body', null),
    ('omitted canInvite', <String, Object?>{}),
    ('null canInvite', {'canInvite': null}),
  ]) {
    test('capabilities safely handle $label', () async {
      final api = responseApi(200, body);
      if (body == null) {
        await expectLater(api.canInvite('token'), throwsA(isA<Refused>()));
      } else {
        expect(await api.canInvite('token'), isFalse);
      }
    });
  }

  for (final (label, body) in <(String, Object?)>[
    ('null body', null),
    ('omitted code', <String, Object?>{'expires_at': '2099-01-01T00:00:00Z'}),
    ('null code', {'code': null, 'expires_at': '2099-01-01T00:00:00Z'}),
  ]) {
    test('invite creation refuses $label', () async {
      await expectLater(
        responseApi(201, body).createInvite('token'),
        throwsA(
          isA<Refused>().having(
            (e) => e.message,
            'message',
            'تعذر إنشاء الدعوة',
          ),
        ),
      );
    });
  }
  for (final body in <Map<String, Object?>>[
    {'code': 'INVITE'},
    {'code': 'INVITE', 'expires_at': null},
  ]) {
    test('invite code survives absent expiry ${body.containsKey('expires_at')}', () async {
      // Expiry is enforced by the server; the app reads only the returned code.
      expect(await responseApi(201, body).createInvite('token'), 'INVITE');
    });
  }

  for (final (label, body) in <(String, Object?)>[
    ('null body', null),
    ('omitted verificationSent', <String, Object?>{}),
    ('null verificationSent', {'verificationSent': null}),
  ]) {
    test('signup safely handles $label', () async {
      final request = responseApi(
        201,
        body,
      ).register('CODE', 'name', 'a@x', 'password');
      if (body == null) {
        await expectLater(request, throwsA(isA<Refused>()));
      } else {
        expect(await request, isFalse);
      }
    });
  }

  for (final (label, body) in <(String, Object?)>[
    ('null body', null),
    ('omitted message', <String, Object?>{}),
    ('null message', {'message': null}),
    ('English message', {'message': 'Request failed'}),
    ('Arabic message', {'message': 'الطلب مرفوض'}),
  ]) {
    for (final operation in [
      'capabilities',
      'invite',
      'signup',
      'verification',
      'reset',
    ]) {
      test('$operation error fallback handles $label', () async {
        final api = responseApi(400, body);
        final Future<Object?> request;
        final String fallback;
        switch (operation) {
          case 'capabilities':
            request = api.canInvite('token');
            fallback = 'تعذر تحميل بيانات الحساب';
          case 'invite':
            request = api.createInvite('token');
            fallback = 'تعذر إنشاء الدعوة';
          case 'signup':
            request = api.register('CODE', 'name', 'a@x', 'password');
            fallback = 'تعذر إنشاء الحساب';
          case 'verification':
            request = api.requestVerification('a@x');
            fallback = 'تعذر إرسال الرسالة، حاول لاحقًا';
          default:
            request = api.requestPasswordReset('a@x');
            fallback = 'تعذر إرسال الرسالة، حاول لاحقًا';
        }
        await expectLater(
          request,
          throwsA(
            isA<Refused>().having(
              (e) => e.message,
              'message',
              label == 'Arabic message' ? 'الطلب مرفوض' : fallback,
            ),
          ),
        );
      });
    }
  }

  for (final omitted in [false, true]) {
    test(
      'auth record email ${omitted ? 'omitted' : 'null'} uses empty fallback',
      () async {
        final session = await responseApi(200, {
          'token': 'token',
          'record': {'id': 'user', if (!omitted) 'email': null},
        }).signIn('a@x', 'password');
        expect(session, (token: 'token', user: 'user', email: ''));
      },
    );
    test('email requests accept empty successful body $omitted', () async {
      final api = PocketBaseApi(
        'http://pb',
        client: MockClient(
          (_) async => http.Response(omitted ? '' : 'null', 204),
        ),
      );
      await api.requestVerification('a@x');
      await api.requestPasswordReset('a@x');
    });
  }
}
