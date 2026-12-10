import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart' as app;
import 'package:greymushaf/main.dart' show Reader;
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/wird_screen.dart';
import 'package:greymushaf/update_screens.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/memory_reveal_store.dart';
import '../test/navigation_test.dart' show MemoryNavigation;
import '../test/wird_screen_test.dart' show MemoryWird, words;
import '../test/rtl_numbers_test.dart' show expectNumbersLeftToRight;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Latin UI and Tajawal retain printed page chrome', (t) async {
    final assertions = <String>[];
    final original = await getDatabasesPath();
    final directory = path.join(original, 'ui-digits-font-proof');
    await Directory(directory).create(recursive: true);
    await databaseFactory.setDatabasesPath(directory);
    SqliteRevealStore? startupStore;
    try {
      await app.main();
      await t.pumpAndSettle();
      final root = t.widget<MaterialApp>(find.byType(MaterialApp));
      expect(root.theme!.textTheme.bodyMedium!.fontFamily, 'Tajawal');
      final startup = t.widget<Reader>(find.byType(Reader));
      startupStore = startup.store as SqliteRevealStore;
      final updates = t.widget<UpdateGate>(find.byType(UpdateGate)).updates;
      await t.runAsync(() => updates.firstCheck);
      // Queue after startup's pending-count read before disposing its sync.
      await t.runAsync(() => startupStore!.pendingCount());
      startup.sync?.dispose();
      assertions.add('actual normal startup root theme Tajawal');
      await t.pumpWidget(const SizedBox());

      final bundle = await MushafBundle.open(near: 215);
      final index = await QuranIndex.load(rootBundle);
      final repo = MemoryWird()..seed();
      try {
        await t.pumpWidget(
          MaterialApp(
            home: Reader(
              pages: bundle.pages,
              bundle: bundle,
              store: MemoryRevealStore(),
              navigation: MemoryNavigation(lastPage: 215),
              index: index,
            ),
          ),
        );
        await t.pumpAndSettle();
        final header = find.byKey(const ValueKey('page-header-215'));
        final baseline = ThemeData().textTheme.bodyMedium!;
        for (final finder in [
          find.descendant(of: header, matching: find.text('الجزء ١١')),
          find.descendant(of: header, matching: find.text('يونس')),
          find.byKey(const ValueKey('page-number-215')),
        ]) {
          expect(finder, findsOneWidget);
          final rich = t.widget<RichText>(
            find.descendant(of: finder, matching: find.byType(RichText)),
          );
          expect(rich.text.style!.fontFamily, baseline.fontFamily);
          expect(
            rich.text.style!.fontFamilyFallback,
            baseline.fontFamilyFallback,
          );
        }
        expect(
          t.widget<Text>(find.byKey(const ValueKey('page-number-215'))).data,
          '٢١٥',
        );
        expect(
          Theme.of(t.element(header)).textTheme.bodyMedium!.fontFamily,
          'Tajawal',
        );
        await t.tapAt(const Offset(3, 350));
        await t.pumpAndSettle();
        expect(find.text('صفحة 215، جزء 11'), findsOneWidget);
        assertions.add(
          'Latin top bar; Arabic-Indic page/juz and baseline header surah/footer families and fallbacks',
        );
        debugPrint('DIGITS_FONT_SHOT chrome');
        await t.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 8)),
        );
        if (find.byKey(const ValueKey('top-bar')).evaluate().isEmpty) {
          await t.tapAt(const Offset(3, 350));
          await t.pumpAndSettle();
        }
        await t.tap(find.byTooltip('قائمة السور'));
        await t.pumpAndSettle();
        expect(find.text('مكية - 7 آيات'), findsOneWidget);
        assertions.add('navigation Latin ayah count');
        debugPrint('DIGITS_FONT_SHOT navigation');
        await t.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 8)),
        );
        Navigator.of(t.element(find.text('مكية - 7 آيات'))).pop();
        await t.pumpAndSettle();
        final theme = t
            .widget<Theme>(
              find
                  .descendant(
                    of: find.byType(Reader),
                    matching: find.byType(Theme),
                  )
                  .first,
            )
            .data;
        expect(theme.textTheme.bodyMedium!.fontFamily, 'Tajawal');
        for (final fraction in [.1, .5, .9]) {
          ThemeData.lerp(root.theme!, theme, fraction);
          ThemeData.lerp(theme, root.theme!, fraction);
        }
        assertions.add(
          'actual raw root/reader themes interpolate in both directions',
        );
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          MaterialApp(
            theme: theme,
            home: WirdScreen(
              repository: repo,
              quran: words,
              now: () => DateTime(2026, 12, 9, 12),
              onOpen: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('صفحة \u20661–2\u2069'), findsOneWidget);
        expectNumbersLeftToRight(t, find.text('صفحة \u20661–2\u2069'));
        assertions.add(
          'wird Latin range glyphs ordered left to right and Tajawal theme',
        );
        debugPrint('DIGITS_FONT_SHOT wird');
        await t.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 8)),
        );
      } finally {
        await t.pumpWidget(const SizedBox());
        await repo.changes.close();
      }
    } finally {
      await startupStore?.close();
      await deleteDatabase(path.join(directory, 'reveals.db'));
      await databaseFactory.setDatabasesPath(original);
      await Directory(directory).delete(recursive: true);
      binding.reportData = {
        'phase': 'digits-font',
        'pid': pid,
        'assertions': assertions,
        'cleanup': 'deleted ui-digits-font-proof/reveals.db and directory; memory fixtures disposed; no accounts or tokens',
      };
    }
  });
}
