import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'word_target.dart';

void main() {
  testWidgets('Settings is a scrollable page and Back preserves the reader', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = TestSettings();
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: (await loadPages()).take(2).toList(),
          store: MemoryRevealStore(),
          settings: settings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final reader = tester.state(find.byType(Reader));
    await tester.tapAt(const Offset(3, 300));
    await tester.pumpAndSettle();
    await openMenuItem(tester, 'Settings');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.tap(find.text('Page-turn arrows'));
    await tester.pumpAndSettle();
    expect(settings.arrowsShown, false);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(Reader)), same(reader));
    expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
  });
}
