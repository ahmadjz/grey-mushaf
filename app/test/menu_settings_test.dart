import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'memory_reveal_store.dart';
import 'navigation_test.dart' show MemoryNavigation;

void main() {
  late List<Map<String, dynamic>> pages;
  late QuranIndex index;
  setUpAll(() async {
    if (kIsWeb) {
      pages = [
        for (final p in [1, 2])
          {
            'page': p,
            'font': {
              'unitsPerEm': 1000,
              'yMax': 800,
              'yMin': -200,
              'ascent': 800,
              'descent': -200,
            },
            'lines': [
              {
                'number': 1,
                'type': 'ayah',
                'centered': true,
                'surah': 1,
                'words': [
                  {
                    'id': p,
                    'location': '1:$p:1',
                    'text': 'A',
                    'ink': [
                      [0, 1000],
                    ],
                  },
                ],
              },
            ],
          },
      ];
      index = QuranIndex.fromJson({
        'surahs': [
          for (var i = 0; i < 114; i++)
            {'page': 1, 'ayahPages': List.filled(300, 1)},
        ],
        'pages': List.generate(604, (_) => [1, 1]),
      });
    } else {
      pages = (await loadPages()).take(2).toList();
      index = await QuranIndex.load(rootBundle);
    }
  });
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'proof',
      packageName: 'proof',
      version: '2.3.4',
      buildNumber: '56',
      buildSignature: '',
    );
  });
  for (final web in [false, true]) {
    testWidgets('short menu and ordered Settings use build version web=$web', (
      t,
    ) async {
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: pages,
            store: MemoryRevealStore(),
            index: index,
            navigation: MemoryNavigation(),
            web: web,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tapAt(const Offset(3, 450));
      await t.pumpAndSettle();
      final search = find.byTooltip('بحث');
      final bookmark = find.byKey(const ValueKey('bookmark-button'));
      expect(search, findsOneWidget);
      expect(
        (t.getCenter(search).dx - t.getCenter(bookmark).dx).abs(),
        lessThanOrEqualTo(48),
      );
      await t.tap(find.byTooltip('القائمة'));
      await t.pumpAndSettle();
      final entries = t.widgetList<PopupMenuItem<String>>(
        find.byType(PopupMenuItem<String>),
      );
      expect(entries.map((e) => e.value), [
        'flagged',
        'clear',
        'jump',
        'settings',
      ]);
      await t.tap(find.text('الإعدادات'));
      await t.pumpAndSettle();
      final night = find.widgetWithText(SwitchListTile, 'الوضع الليلي');
      await t.tap(night);
      await t.pumpAndSettle();
      expect(t.widget<SwitchListTile>(night).value, isTrue);
      expect(find.text('سطوع النص في الوضع الليلي'), findsOneWidget);
      final labels = [
        'الوضع الليلي',
        'أسهم تقليب الصفحات',
        'حجم أسهم التقليب',
        'أبيض وأسود',
        'إظهار أول وآخر كلمة في الصفحة',
        'سطوع النص في الوضع الليلي',
        'مسح تعليمات القرآن كله',
        'مصحف التثبيت',
        'شروحات',
        web ? 'تحميل تطبيق أندرويد' : 'النسخة على المتصفح',
        '2.3.4+56',
      ];
      for (var i = 1; i < labels.length; i++) {
        expect(
          t.getTopLeft(find.text(labels[i])).dy,
          greaterThan(t.getTopLeft(find.text(labels[i - 1])).dy),
        );
      }
      await t.ensureVisible(find.text(labels.last));
      expect(find.text(labels.last).hitTestable(), findsOneWidget);
      final version = find.byKey(const ValueKey('app-version'));
      expect(t.widget<Text>(version).textDirection, TextDirection.ltr);
      final paragraph = t.renderObject<RenderParagraph>(
        find.descendant(of: version, matching: find.byType(RichText)),
      );
      final positions = [
        for (var i = 0; i < labels.last.length; i++)
          paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: i, extentOffset: i + 1),
              )
              .single
              .left,
      ];
      for (var i = 1; i < positions.length; i++) {
        expect(
          positions[i],
          greaterThan(positions[i - 1]),
          reason: 'version glyphs read left to right',
        );
      }
    });
  }
}
