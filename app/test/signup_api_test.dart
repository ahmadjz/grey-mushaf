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
    await tester.pumpWidget(
      MaterialApp(home: AccountScreen(engine: engine, popOnSignIn: false)),
    );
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
          if (request.url.path.endsWith('/signup')) {
            return http.Response(jsonEncode({'verificationSent': true}), 201);
          }
          return FakeServer().handle(request);
        }),
      ),
      online: const Stream.empty(),
      poll: null,
    );
    await tester.pumpWidget(
      MaterialApp(home: AccountScreen(engine: engine, popOnSignIn: false)),
    );
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    for (final (key, value) in [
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
      'right-password',
    );
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(requests.where((r) => r.url.path.endsWith('/signup')), hasLength(1));
    expect(find.textContaining('أرسلنا رسالة تأكيد البريد'), findsOneWidget);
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
      expect(await engine.register('صديق', ' a@x ', 'password'), isTrue);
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
        Future.sync(() => engine.register('صديق', 'b@x', 'password')),
        throwsA(isA<OtherAccount>()),
      );
      expect(requests, hasLength(3));
      engine.dispose();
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
    ('omitted verificationSent', <String, Object?>{}),
    ('null verificationSent', {'verificationSent': null}),
  ]) {
    test('signup safely handles $label', () async {
      final request = responseApi(
        201,
        body,
      ).register('name', 'a@x', 'password');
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
    for (final operation in ['signup', 'verification', 'reset']) {
      test('$operation error fallback handles $label', () async {
        final api = responseApi(400, body);
        final Future<Object?> request;
        final String fallback;
        switch (operation) {
          case 'signup':
            request = api.register('name', 'a@x', 'password');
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

  for (final (label, body) in <(String, Object?)>[
    ('null body', null),
    ('omitted verified', <String, Object?>{}),
    ('null verified', {'verified': null}),
  ]) {
    test('own-user status refuses $label', () async {
      await expectLater(
        responseApi(200, body).emailVerified('token', 'user'),
        throwsA(
          isA<Refused>().having(
            (e) => e.message,
            'message',
            'تعذر تحميل حالة البريد، حاول مجددًا',
          ),
        ),
      );
    });
  }
  for (final body in <Object?>[
    null,
    <String, Object?>{},
    {'message': null},
  ]) {
    for (final operation in ['sign-in', 'refresh']) {
      test('$operation uses fallback for $body', () async {
        final api = responseApi(503, body);
        await expectLater(
          operation == 'sign-in'
              ? api.signIn('a@x', 'password')
              : api.refresh('token'),
          throwsA(
            isA<Refused>().having(
              (e) => e.message,
              'message',
              operation == 'sign-in'
                  ? 'تعذر تسجيل الدخول (503)'
                  : 'خطأ في الخادم (503)',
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
