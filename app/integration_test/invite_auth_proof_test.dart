import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/sync.dart';
import 'package:integration_test/integration_test.dart';

import '../test/sync_fakes.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('invite signup resend and reset against isolated PocketBase', (
    tester,
  ) async {
    Future<void> idle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> shot(String phase) async {
      debugPrint('INVITE_SHOT $phase');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 3)),
      );
    }

    Future<void> show(SyncEngine engine, String key) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(fontFamily: 'Tajawal'),
          home: AccountScreen(
            key: ValueKey(key),
            engine: engine,
            popOnSignIn: false,
          ),
        ),
      );
      await idle();
    }

    final ownerLocal = FakeLocal();
    final owner = SyncEngine(
      ownerLocal,
      PocketBaseApi(syncServer),
      online: const Stream.empty(),
      poll: null,
    );
    await tester.runAsync(
      () => owner.signIn('owner@test.local', 'friend-password-123'),
    );
    await show(owner, 'owner');
    expect(find.text('دعوة صديق'), findsOneWidget);
    await tester.tap(find.text('دعوة صديق'));
    await idle();
    final code = tester
        .widget<SelectableText>(find.byKey(const ValueKey('invite-code')))
        .data!
        .replaceAll('-', '');
    await shot('invite');
    final local = FakeLocal()..values['sentinel'] = 'kept';
    final engine = SyncEngine(
      local,
      PocketBaseApi(syncServer),
      online: const Stream.empty(),
      poll: null,
    );
    await show(engine, 'friend');
    await tester.tap(find.text('إنشاء حساب'));
    await idle();
    for (final (key, value) in [
      ('account-invite', code),
      ('account-name', 'صديق التجربة'),
      ('account-email', 'emulator@test.local'),
      ('account-password', 'friend-password-123'),
    ]) {
      await tester.enterText(find.byKey(ValueKey(key)), value);
    }
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    await tester.pumpAndSettle();
    await shot('signup');
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await idle();
    expect(find.textContaining('أرسلنا رسالة التفعيل'), findsOneWidget);
    expect(local.values, {'sentinel': 'kept'});
    await tester.enterText(
      find.byKey(const ValueKey('account-password')),
      'friend-password-123',
    );
    await tester.tap(find.text('تسجيل الدخول'));
    await idle();
    expect(find.text('لم يتم تفعيل هذا الحساب بعد'), findsOneWidget);
    await tester.ensureVisible(find.text('إعادة إرسال رسالة التفعيل'));
    await tester.tap(find.text('إعادة إرسال رسالة التفعيل'));
    await idle();
    expect(
      find.textContaining('إن كان الحساب بحاجة إلى تفعيل'),
      findsOneWidget,
    );
    await shot('resend');
    await tester.ensureVisible(find.text('نسيت كلمة المرور'));
    await tester.tap(find.text('نسيت كلمة المرور'));
    await idle();
    await tester.tap(find.text('إرسال رابط الاستعادة'));
    await idle();
    expect(
      find.textContaining('فستصلك رسالة لتعيين كلمة مرور جديدة'),
      findsOneWidget,
    );
    expect(local.values, {'sentinel': 'kept'});
    await shot('forgot');
    local.values['owner'] = 'bound-account';
    await show(engine, 'bound');
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'إنشاء حساب'))
          .onPressed,
      isNull,
    );
    expect(local.values['sentinel'], 'kept');
    await tester.pumpWidget(const SizedBox.shrink());
    owner.dispose();
    engine.dispose();
    binding.reportData = {
      'phase': 'invite-auth-local',
      'assertions': [
        'owner invite screen',
        'signup without auth or local mutation',
        'unverified login and resend',
        'forgot password without local mutation',
        'persisted owner disables signup',
      ],
      'cleanup': 'Isolated PocketBase and capture server removed by local proof runner; fake local stores discarded',
    };
  });
}
