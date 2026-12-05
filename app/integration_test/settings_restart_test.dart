import 'dart:io' show pid;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/flat_ink.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/word_target.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const holdForShots = bool.fromEnvironment('SETTINGS_SHOTS');
  const phase = String.fromEnvironment('SETTINGS_PHASE', defaultValue: 'read');
  testWidgets('settings persist across Android processes ($phase)', (
    tester,
  ) async {
    final filename = path.join(
      await getDatabasesPath(),
      'settings-restart-proof.db',
    );
    if (phase == 'write') await deleteDatabase(filename);
    var store = await SqliteRevealStore.open(databasePath: filename);
    final device = store.deviceId;
    final bundle = await MushafBundle.open();
    final assertions = <String>[];
    try {
      if (phase == 'write') {
        // Existing RGB preferences keep exactly the same appearance.
        await store.saveGreyLevel(176);
        await store.saveDarkLevel(80);
        await store.saveDarkMode(true);
        await store.close();
        store = await SqliteRevealStore.open(databasePath: filename);
        expect(store.greyLevel, 176);
        expect(store.darkLevel, 80);
        expect(store.darkMode, true);
        assertions.add(
          'real SQLite restores dark theme and legacy dark level 80',
        );
        await store.saveDarkMode(false);
      } else {
        expect(store.darkMode, true);
        expect(store.greyLevel, 255);
        expect(store.darkLevel, 0);
        expect(store.blackWhite, true);
        expect(store.arrowsShown, false);
        assertions.add('SQLite values restored after process restart');
      }
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            settings: store,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
        phase == 'write' ? Colors.white : Colors.black,
      );
      assertions.add('startup theme restored');
      if (phase == 'write') {
        await openMenuItem(tester, 'الإعدادات');
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(
          tester
              .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
              .value,
          79,
        );
        assertions.add('pushed scrollable route; legacy colour preserved');
        if (holdForShots) {
          tester
              .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
              .onChanged!(128);
          await tester.pumpAndSettle();
        }
        debugPrint(
          'SETTINGS_SHOT page rect=${tester.getRect(find.byType(FlatInk).first)} dpr=${tester.view.devicePixelRatio}',
        );
        if (holdForShots) {
          await tester.pumpAndSettle();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(seconds: 20)),
          );
        }
        final slider = tester.widget<Slider>(
          find.byKey(const ValueKey('visibility-slider')),
        );
        slider.onChanged!(0);
        slider.onChangeEnd!(0);
        for (var i = 0; i < 50 && store.greyLevel != 255; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(store.greyLevel, 255);
        expect(
          tester
              .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
              .value,
          0,
        );
        await tester.pumpAndSettle();
        debugPrint(
          'SETTINGS_SHOT zero rect=${tester.getRect(find.byType(FlatInk).first)} dpr=${tester.view.devicePixelRatio}',
        );
        if (holdForShots) {
          await tester.pumpAndSettle();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(seconds: 20)),
          );
        }
        await tester.tap(find.text('أسهم تقليب الصفحات'));
        await tester.tap(find.text('أبيض وأسود'));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('page-1')), findsOneWidget);
        expect(await wordColor(tester, const WordTarget(1)), Colors.white);
        assertions.add('zero visibility matches background; Back retains page');
        await openMenuItem(tester, 'الوضع الليلي');
        await openMenuItem(tester, 'الإعدادات');
        final darkSlider = tester.widget<Slider>(
          find.byKey(const ValueKey('visibility-slider')),
        );
        expect(darkSlider.value, 80);
        darkSlider.onChanged!(0);
        darkSlider.onChangeEnd!(0);
        for (
          var i = 0;
          i < 50 && (!store.darkMode || store.darkLevel != 0);
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(store.darkMode, true);
        expect(store.darkLevel, 0);
        expect(store.blackWhite, true);
        expect(store.arrowsShown, false);
        assertions.add('theme and independent levels saved through UI');
      } else {
        expect(await wordColor(tester, const WordTarget(1)), Colors.black);
        await openMenuItem(tester, 'الوضع الليلي');
        expect(await wordColor(tester, const WordTarget(1)), Colors.white);
        assertions.add('both modes render persisted invisible endpoint');
      }
    } finally {
      await tester.pumpWidget(const SizedBox());
      await store.close();
      if (phase == 'read') await deleteDatabase(filename);
      binding.reportData = {
        'phase': phase,
        'pid': pid,
        'assertions': assertions,
        'deviceIdentifier': device,
        'database': 'settings-restart-proof.db',
        'records': [
          'device_id',
          'identity_version',
          'reader_grey_level',
          'reader_dark_level',
          'reader_dark_mode',
          'reader_black_white',
          'reader_arrows_shown',
        ],
        'cleanup': phase == 'read'
            ? 'proof database deleted'
            : 'retained for read phase',
      };
    }
  });
}
