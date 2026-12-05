import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/reader_settings.dart';

import 'memory_reveal_store.dart';
import 'word_target.dart';

class FailingSettings implements ReaderSettings {
  @override
  bool darkMode = false;
  @override
  Future<void> saveDarkMode(bool dark) async => darkMode = dark;

  @override
  bool arrowsShown = true;
  @override
  final arrowSpots = <String, Offset>{};
  @override
  bool? blackWhite;
  @override
  Future<void> saveBlackWhite(bool on) async => blackWhite = on;
  @override
  Future<void> saveArrowsShown(bool shown) async => arrowsShown = shown;
  @override
  double? arrowSize;
  @override
  Future<void> saveArrowSize(double size) async => arrowSize = size;
  @override
  bool pageEdges = false;
  @override
  Future<void> savePageEdges(bool on) async => pageEdges = on;
  @override
  Future<void> saveArrowSpot(String key, Offset spot) async =>
      arrowSpots[key] = spot;
  @override
  int greyLevel = 176;
  @override
  int darkLevel = 80;
  @override
  Future<void> saveDarkLevel(int level) async {
    pending = Completer<void>();
    await pending!.future;
    darkLevel = level;
  }

  Completer<void>? pending;
  @override
  Future<void> saveGreyLevel(int level) async {
    pending = Completer<void>();
    await pending!.future;
    greyLevel = level;
  }
}

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async => pages = await loadPages());
  testWidgets(
    'dark saves serialize and retry the dark level after switching light',
    (tester) async {
      tester.view.physicalSize = const Size(411, 914);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = FailingSettings();
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            settings: settings,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'الوضع الليلي');
      await openMenuItem(tester, 'الإعدادات');
      var slider = tester.widget<Slider>(
        find.byKey(const ValueKey('visibility-slider')),
      );
      slider.onChanged!(32);
      slider.onChangeEnd!(32);
      await tester.pump();
      final first = settings.pending!;
      slider = tester.widget<Slider>(
        find.byKey(const ValueKey('visibility-slider')),
      );
      slider.onChanged!(128);
      slider.onChangeEnd!(128);
      await tester.pump();
      expect(identical(settings.pending, first), true);
      first.complete();
      await tester.pump();
      expect(settings.darkLevel, 32);
      expect(identical(settings.pending, first), false);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'الوضع الليلي');
      await openMenuItem(tester, 'الإعدادات');
      settings.pending!.completeError(StateError('dark save failure'));
      await tester.pumpAndSettle();
      expect(
        find.text("تعذر حفظ درجة النص الليلي").hitTestable(),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
            .value,
        79,
      );
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      settings.pending!.complete();
      await tester.pumpAndSettle();
      expect(settings.darkLevel, 128);
      expect(settings.greyLevel, 176);
      expect(find.text("تعذر حفظ درجة النص الليلي"), findsNothing);
    },
  );

  testWidgets(
    'failed grey save offers visible Retry inside the open Settings page',
    (tester) async {
      tester.view.physicalSize = const Size(411, 914);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = FailingSettings();
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            settings: settings,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMenuItem(tester, 'الإعدادات');
      final slider = tester.widget<Slider>(
        find.byKey(const ValueKey('visibility-slider')),
      );
      slider.onChanged!(31);
      slider.onChangeEnd!(31);
      await tester.pump();
      settings.pending!.completeError(StateError('injected write failure'));
      await tester.pumpAndSettle();
      final sheet = find.byType(Scaffold).last;
      final error = find.descendant(
        of: sheet,
        matching: find.text("تعذر حفظ درجة النص الرمادي"),
      );
      final retry = find.descendant(
        of: sheet,
        matching: find.text('إعادة المحاولة'),
      );
      expect(error.hitTestable(), findsOneWidget);
      expect(retry.hitTestable(), findsOneWidget);
      expect(settings.greyLevel, 176);
      expect(
        tester
            .widget<Slider>(find.byKey(const ValueKey('visibility-slider')))
            .value,
        31,
      );
      await tester.tap(retry);
      await tester.pump();
      settings.pending!.complete();
      await tester.pumpAndSettle();
      expect(settings.greyLevel, 224);
      expect(error, findsNothing);
      expect(find.byType(Scaffold).last, findsOneWidget);
      // If the sheet closes before a pending write fails, feedback belongs
      // to the reader instead, and its retry must still work.
      final next = tester.widget<Slider>(
        find.byKey(const ValueKey('visibility-slider')),
      );
      next.onChanged!(127);
      next.onChangeEnd!(127);
      await tester.pump();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      settings.pending!.completeError(StateError('late write failure'));
      await tester.pumpAndSettle();
      expect(
        find.text("تعذر حفظ درجة النص الرمادي").hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.text('إعادة المحاولة').hitTestable());
      await tester.pump();
      settings.pending!.complete();
      await tester.pumpAndSettle();
      expect(settings.greyLevel, 128);
    },
  );
}
