import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart' as app;

import 'memory_reveal_store.dart';
import 'word_target.dart';

void main() {
  testWidgets('startup failure uses bundled Tajawal', (t) async {
    const channel = MethodChannel('com.tekartik.sqflite');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'proof-open-failure'),
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await app.main();
    await t.pumpAndSettle();
    final error = find.text('تعذر فتح المصحف، أعد تشغيل التطبيق');
    expect(error, findsOneWidget);
    expect(
      Theme.of(t.element(error)).textTheme.bodyMedium!.fontFamily,
      'Tajawal',
    );
  });
  testWidgets(
    'production themes interpolate and dark mode animates without exceptions',
    (t) async {
      // Exercise the real startup error path and retain its raw MaterialApp theme.
      const channel = MethodChannel('com.tekartik.sqflite');
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'proof-open-failure'),
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await app.main();
      await t.pumpAndSettle();
      final errorTheme = t.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
      final themes = ValueNotifier(errorTheme);
      addTearDown(themes.dispose);
      final pages = (await app.loadPages())
          .where((p) => p['page'] == 1)
          .toList();
      await t.pumpWidget(
        ValueListenableBuilder<ThemeData>(
          valueListenable: themes,
          builder: (_, theme, child) => MaterialApp(theme: theme, home: child),
          child: app.Reader(pages: pages, store: MemoryRevealStore()),
        ),
      );
      await t.pumpAndSettle();
      ThemeData readerTheme() => t
          .widget<Theme>(
            find
                .descendant(
                  of: find.byType(app.Reader),
                  matching: find.byType(Theme),
                )
                .first,
          )
          .data;
      final light = readerTheme();
      await openMenuItem(t, 'الوضع الليلي');
      for (var i = 0; i < 15; i++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(t.takeException(), isNull);
      }
      final dark = readerTheme();
      expect(dark.brightness, Brightness.dark);
      expect(dark.snackBarTheme.contentTextStyle!.fontFamily, 'Tajawal');
      for (final theme in [light, dark, errorTheme]) {
        themes.value = theme;
        await t.pump();
        for (var i = 0; i < 15; i++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(t.takeException(), isNull);
        }
      }
      await openMenuItem(t, 'الوضع الليلي');
      await t.pumpAndSettle();
      expect(readerTheme().brightness, Brightness.light);
      // Reproduce the failed fixture's raw-to-localized interpolation separately.
      final localized = Theme.of(
        t.element(find.byKey(const ValueKey('page-number-1'))),
      );
      expect(
        () => ThemeData.lerp(errorTheme, localized, .5),
        throwsFlutterError,
      );
    },
  );
}
