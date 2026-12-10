import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:url_launcher/url_launcher.dart';

import 'memory_reveal_store.dart';
import 'word_target.dart';

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = (await loadPages()).take(2).toList());

  testWidgets('Tutorials menu dispatches the external URL immediately', (
    tester,
  ) async {
    Uri? opened;
    LaunchMode? mode;
    await tester.pumpWidget(
      MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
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
    await tester.tap(find.byTooltip('القائمة'));
    await tester.pumpAndSettle();
    final menu = tester.widget<PopupMenuButton<String>>(
      find.byType(PopupMenuButton<String>),
    );
    expect(find.text('شروحات'), findsOneWidget);
    menu.onSelected!('tutorials');
    expect(opened.toString(), 'https://mushaf.ahmadjz.tech/tutorials');
    expect(mode, LaunchMode.externalApplication);
  });

  for (final throws in [false, true]) {
    testWidgets('Tutorials launch failure is Arabic throws=$throws', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            websiteLauncher: (_, _) async {
              if (throws) throw StateError('No browser');
              return false;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'شروحات');
      expect(find.text('تعذر فتح الشروحات'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
