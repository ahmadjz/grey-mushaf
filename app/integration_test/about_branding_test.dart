import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:integration_test/integration_test.dart';

import '../test/memory_reveal_store.dart';
import '../test/word_target.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Settings branding and real external website launch', (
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
    debugPrint('ABOUT_SHOT ready');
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
        'About names and developer link visible',
        'real launcher returned without failure',
      ],
      'cleanup': 'in-memory reveal store; no accounts, tokens or database records created',
    };
    debugPrint('ABOUT_BROWSER requested');
  });
}
