import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/account_screen.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/sync.dart';
import 'package:http/testing.dart';
import 'package:url_launcher/url_launcher.dart';

import 'memory_reveal_store.dart';
import 'sync_fakes.dart';
import 'word_target.dart';

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(2).toList());

  for (final (web, label, other, url) in [
    (
      false,
      'النسخة على المتصفح',
      'تحميل تطبيق أندرويد',
      'https://mushaf.ahmadjz.tech',
    ),
    (
      true,
      'تحميل تطبيق أندرويد',
      'النسخة على المتصفح',
      'https://mushaf.ahmadjz.tech/app',
    ),
  ]) {
    testWidgets('web=$web menu offers $label and launches it immediately', (
      tester,
    ) async {
      Uri? opened;
      LaunchMode? mode;
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            web: web,
            websiteLauncher: (uri, launchMode) {
              opened = uri;
              mode = launchMode;
              return Future.value(true);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (find.byKey(const ValueKey('top-bar')).evaluate().isEmpty) {
        await tester.tapAt(const Offset(3, 450));
        await tester.pumpAndSettle();
      }
      await openMenuItem(tester, 'الإعدادات');
      expect(find.text(label), findsOneWidget);
      expect(find.text(other), findsNothing);
      tester.widget<ListTile>(find.widgetWithText(ListTile, label)).onTap!();
      expect(opened.toString(), url);
      expect(mode, LaunchMode.externalApplication);
    });

    for (final throws in [false, true]) {
      testWidgets('web=$web $label failure is Arabic throws=$throws', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Reader(
              pages: pages,
              store: MemoryRevealStore(),
              web: web,
              websiteLauncher: (_, _) async {
                if (throws) throw StateError('No browser');
                return false;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await openMenuItem(tester, label);
        expect(find.text('تعذر فتح الرابط'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final web in [false, true]) {
    testWidgets('Settings feedback opens Telegram externally web=$web', (
      tester,
    ) async {
      final opened = <(Uri, LaunchMode)>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            web: web,
            websiteLauncher: (uri, mode) async {
              opened.add((uri, mode));
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'الإعدادات');
      final feedback = find.text('اقتراحات وملاحظات');
      expect(feedback, findsOneWidget);
      await tester.ensureVisible(feedback);
      expect(
        tester.getTopLeft(feedback).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const ValueKey('app-version'))).dy,
        ),
      );
      await tester.tap(feedback);
      expect(opened, [
        (
          Uri.parse('https://t.me/thabit_mushaf?direct'),
          LaunchMode.externalApplication,
        ),
      ]);
    });
  }

  SyncEngine engine() => SyncEngine(
    FakeLocal(),
    PocketBaseApi('http://pb', client: MockClient(FakeServer().handle)),
    online: const Stream.empty(),
    poll: null,
  );

  testWidgets('web sign-in screen links to the APK download page', (
    tester,
  ) async {
    final sync = engine();
    Uri? opened;
    LaunchMode? mode;
    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(
          engine: sync,
          popOnSignIn: false,
          appDownload: true,
          launcher: (uri, launchMode) {
            opened = uri;
            mode = launchMode;
            return Future.value(true);
          },
        ),
      ),
    );
    tester
        .widget<TextButton>(
          find.widgetWithText(TextButton, 'تحميل تطبيق أندرويد'),
        )
        .onPressed!();
    expect(opened.toString(), 'https://mushaf.ahmadjz.tech/app');
    expect(mode, LaunchMode.externalApplication);
    sync.dispose();
  });

  testWidgets('sign-in screen link failure is Arabic', (tester) async {
    final sync = engine();
    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(
          engine: sync,
          popOnSignIn: false,
          appDownload: true,
          launcher: (_, _) async => throw StateError('No browser'),
        ),
      ),
    );
    await tester.tap(find.text('تحميل تطبيق أندرويد'));
    await tester.pumpAndSettle();
    expect(find.text('تعذر فتح الرابط'), findsOneWidget);
    sync.dispose();
  });

  testWidgets('Android sign-in screen has no APK download link', (
    tester,
  ) async {
    final sync = engine();
    await tester.pumpWidget(MaterialApp(home: AccountScreen(engine: sync)));
    expect(find.text('تحميل تطبيق أندرويد'), findsNothing);
    sync.dispose();
  });
}
