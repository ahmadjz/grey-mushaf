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
      // Integration binding leaves this unregistered; client -1 injection is debug-only.
      binding.testTextInput.register();
      addTearDown(binding.testTextInput.unregister);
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
        final finder = find.byKey(ValueKey(key));
        await tester.enterText(finder, value);
        expect(tester.widget<TextField>(finder).controller!.text, value);
      }
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('إنشاء الحساب'));
      await tester.tap(find.text('إنشاء الحساب'));
      await idle();
      expect(
        engine.signedIn,
        isTrue,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => text.data)
            .join(' | '),
      );
      expect(
        await tester.runAsync(
          () => engine.api.emailVerified(
            local.syncValue('token')!,
            local.syncValue('owner')!,
          ),
        ),
        isFalse,
      );
      expect(find.textContaining('أرسلنا رسالة تأكيد البريد'), findsOneWidget);
      expect(find.textContaining('التأكيد اختياري'), findsWidgets);
      expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
      expect(find.text('مزامنة الآن'), findsOneWidget);
      expect(find.text('دعوة صديق'), findsNothing);
      expect(local.values['sentinel'], 'kept');
      const uploadId = '11111111-2222-4333-8444-555555555555';
      local.pending.add(
        wordRecord(uploadId, at: DateTime.now().millisecondsSinceEpoch),
      );
      await tester.runAsync(() => engine.sync());
      expect(local.uploaded, contains(uploadId));
      expect(engine.problem, isNull);
      final uploaded = await tester.runAsync(
        () => engine.api.listAfter(
          local.syncValue('token')!,
          'word_actions',
          0,
          100,
        ),
      );
      final record = uploaded!.singleWhere((r) => r['uuid'] == uploadId);
      expect(record['user'], local.syncValue('owner'));
      expect(record['black'], isTrue);
      await shot('signed-in');
      ScaffoldMessenger.of(
        tester.element(find.byKey(const ValueKey('email-confirmation'))),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await shot('settings');
      await tester.tap(find.text('تأكيد البريد الإلكتروني'));
      await idle();
      expect(engine.signedIn, isTrue);
      debugPrint('OPEN_SIGNUP_VERIFY');
      final confirmed = await tester.runAsync(() async {
        for (var attempt = 0; attempt < 150; attempt++) {
          if (await engine.api.emailVerified(
            local.syncValue('token')!,
            local.syncValue('owner')!,
          )) {
            return true;
          }
          await Future<void>.delayed(const Duration(milliseconds: 200));
        }
        return false;
      });
      expect(confirmed, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await idle();
      expect(find.text('البريد الإلكتروني مؤكّد'), findsOneWidget);
      expect(find.text('تأكيد البريد الإلكتروني'), findsNothing);
      expect(engine.signedIn, isTrue);
      await shot('confirmed');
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
          'unverified account uploads word action to isolated PocketBase',
          'local sentinel retained',
          'unverified account reads own status before mail confirmation',
          'captured mail confirmation appears in settings after resume',
        ],
        'cleanup': 'Isolated PocketBase/SMTP directory removed by proof runner; fake store discarded',
      };
    },
  );
}
