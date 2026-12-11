import 'dart:async';
import 'dart:io';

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
  testWidgets(
    'open signup signs in with persistent notice and optional settings confirmation',
    (tester) async {
      Future<void> idle() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 600)),
        );
        await tester.pumpAndSettle();
      }

      Future<void> shot(String phase) async {
        debugPrint('OPEN_SIGNUP_SHOT $phase');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 3)),
        );
      }

      final local = FakeLocal()..values['sentinel'] = 'kept';
      final engine = SyncEngine(
        local,
        PocketBaseApi(syncServer),
        online: const Stream.empty(),
        poll: null,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(fontFamily: 'Tajawal'),
          home: Scaffold(
            appBar: AppBar(title: const Text('الإعدادات')),
            body: SyncSettings(
              engine: engine,
              theme: ThemeData(fontFamily: 'Tajawal'),
            ),
          ),
        ),
      );
      await idle();
      await tester.tap(find.text('الحساب'));
      await idle();
      await tester.tap(find.text('إنشاء حساب'));
      await idle();
      expect(find.text('رمز الدعوة'), findsNothing);
      expect(find.byKey(const ValueKey('account-invite')), findsNothing);
      for (final (key, value) in [
        ('account-name', 'صديق التجربة'),
        ('account-email', 'emulator@test.local'),
        ('account-password', 'friend-password-123'),
      ]) {
        await tester.enterText(find.byKey(ValueKey(key)), value);
      }
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('إنشاء الحساب'));
      await tester.tap(find.text('إنشاء الحساب'));
      await idle();
      expect(engine.signedIn, isTrue);
      expect(find.textContaining('أرسلنا رسالة تأكيد البريد'), findsOneWidget);
      expect(find.textContaining('التأكيد اختياري'), findsWidgets);
      expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
      expect(find.text('مزامنة الآن'), findsOneWidget);
      expect(find.text('دعوة صديق'), findsNothing);
      expect(local.values['sentinel'], 'kept');
      await shot('signed-in');
      ScaffoldMessenger.of(
        tester.element(find.byKey(const ValueKey('email-confirmation'))),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await shot('settings');
      await tester.tap(find.text('تأكيد البريد الإلكتروني'));
      await idle();
      expect(engine.signedIn, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      engine.dispose();
      binding.reportData = {
        'phase': 'open-signup-local',
        'pid': pid,
        'assertions': [
          'signup has no invite code',
          'unverified signup signs in automatically',
          'mail notice survives route pop',
          'settings offers optional confirmation',
          'no invite action',
          'resend does not sign out',
          'local sentinel retained',
        ],
        'cleanup': 'Isolated PocketBase/SMTP directory removed by proof runner; fake store discarded',
      };
    },
  );
}
