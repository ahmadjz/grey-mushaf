import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';

import 'memory_reveal_store.dart';
import 'reader_chrome_test.dart' show TestSettings;
import 'word_target.dart';

class ThemeSettings extends TestSettings {
  ThemeSettings() {
    darkMode = true;
  }
  bool fail = false;
  @override
  Future<void> saveDarkMode(bool dark) async {
    if (fail) throw StateError('theme write failure');
    darkMode = dark;
  }
}

void main() {
  testWidgets(
    'restores theme and saves toggles with visible failure and retry',
    (tester) async {
      final settings = ThemeSettings();
      final pages = (await tester.runAsync(loadPages))!.take(2).toList();
      Widget reader() => MaterialApp(
        home: Reader(
          pages: pages,
          store: MemoryRevealStore(),
          settings: settings,
        ),
      );
      await tester.pumpWidget(reader());
      await tester.pumpAndSettle();
      Color? background() =>
          tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor;
      expect(background(), Colors.black);
      await openMenuItem(tester, 'الوضع الليلي');
      expect(settings.darkMode, false);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(reader());
      await tester.pumpAndSettle();
      expect(background(), Colors.white);
      settings.fail = true;
      await openMenuItem(tester, 'الوضع الليلي');
      expect(
        find.text("تعذر حفظ الوضع الليلي").hitTestable(),
        findsOneWidget,
      );
      expect(settings.darkMode, false);
      settings.fail = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(settings.darkMode, true);
    },
  );
}
