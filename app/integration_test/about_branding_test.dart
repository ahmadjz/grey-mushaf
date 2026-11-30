import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/settings_about.dart';
import 'package:integration_test/integration_test.dart';

import '../test/memory_reveal_store.dart';
import '../test/reader_chrome_test.dart' show TestSettings;
import '../test/word_target.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Dark Settings branding and real external website launch', (
    tester,
  ) async {
    final bundle = await MushafBundle.open();
    await tester.pumpWidget(
      MaterialApp(
        title: 'مصحف التثبيت · Thabit Mushaf',
        home: Reader(
          pages: bundle.pages,
          bundle: bundle,
          store: MemoryRevealStore(),
          settings: TestSettings()..darkMode = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'Settings');
    final link = find.byKey(const ValueKey('developer-link'));
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    expect(find.text('مصحف التثبيت').hitTestable(), findsOneWidget);
    expect(find.text('Thabit Mushaf').hitTestable(), findsOneWidget);
    expect(find.text('ahmadjz.tech').hitTestable(), findsOneWidget);
    expect(Theme.of(tester.element(link)).brightness, Brightness.dark);
    expect(
      find.descendant(
        of: find.byType(SettingsAbout),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );
    debugPrint('ABOUT_DARK_SHOT ready');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 15)),
    );
    await tester.tap(link);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 5)),
    );
    expect(find.text('Could not open website'), findsNothing);
    binding.reportData = {
      'assertions': [
        'Dark About names, transparent inverted icon and developer link visible',
        'real launcher returned without failure',
      ],
      'cleanup': 'in-memory reveal store; no accounts, tokens or database records created',
    };
    debugPrint('ABOUT_BROWSER requested');
  });
}
