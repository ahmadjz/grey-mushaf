import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:integration_test/integration_test.dart';

import '../test/memory_reveal_store.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Arabic menu is on the right and left arrow advances the reader',
    (tester) async {
      final bundle = await MushafBundle.open();
      final index = await QuranIndex.load(rootBundle);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            index: index,
            store: MemoryRevealStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final view = find.byType(PageView);
      final controller = tester.widget<PageView>(view).controller!;
      final size = tester.getSize(find.byType(Reader));
      expect(Directionality.of(tester.element(view)), TextDirection.ltr);
      await tester.tapAt(Offset(3, size.height / 2));
      await tester.pumpAndSettle();
      final menu = find.byTooltip('القائمة');
      expect(tester.getCenter(menu).dx, greaterThan(size.width / 2));
      expect(Directionality.of(tester.element(menu)), TextDirection.rtl);
      expect(Localizations.localeOf(tester.element(menu)), const Locale('ar'));
      expect(
        MaterialLocalizations.of(tester.element(menu)).cancelButtonLabel,
        'الإلغاء',
      );
      expect(find.byTooltip('بحث'), findsOneWidget);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      for (final label in [
        'مسح تعليمات الصفحة ١',
        'انتقال سريع',
        'الإعدادات',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(
        tester.getCenter(find.text('الإعدادات')).dx,
        greaterThan(size.width / 2),
      );
      debugPrint('ARABIC_MENU_SHOT ready');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 20)),
      );
      await tester.tapAt(Offset(3, size.height / 2));
      await tester.pumpAndSettle();
      final next = find.byKey(const ValueKey('arrow-next'));
      final previous = find.byKey(const ValueKey('arrow-previous'));
      expect(
        tester.getCenter(next).dx,
        lessThan(tester.getCenter(previous).dx),
      );
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      expect(find.text('صفحة 2، جزء 1'), findsOneWidget);
      debugPrint('ARABIC_ARROW_SHOT ready');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 20)),
      );
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(controller.page, 0);
      await tester.drag(view, const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      await tester.drag(view, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(controller.page, 0);
      binding.reportData = {
        'assertions': [
          'Arabic locale and Material cancel label',
          'RTL menu on right',
          'left arrow advances 1 to 2; right arrow returns to 1',
          'right swipe advances; left swipe returns',
        ],
        'cleanup':
            'In-memory reveal store; no accounts, tokens or records created',
      };
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
