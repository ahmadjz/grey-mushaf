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
}
