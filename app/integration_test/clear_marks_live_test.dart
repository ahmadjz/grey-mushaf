import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/quran_index.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/word_target.dart';
import '../test/memory_reveal_store.dart';

class _FailedSaveStore extends MemoryRevealStore {
  bool fail = true;
  @override
  Future<void> save(WordAction action) async {
    if (fail) throw StateError('injected preceding save failure');
    await super.save(action);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('bulk clear and revised reader controls on Android', (t) async {
    final filename = path.join(await getDatabasesPath(), 'clear-marks-live.db');
    await deleteDatabase(filename);
    var store = await SqliteRevealStore.open(databasePath: filename);
    addTearDown(() async {
      await SystemChrome.setPreferredOrientations([]);
      await store.close();
      await deleteDatabase(filename);
    });
    final bundle = await MushafBundle.open();
    final index = await QuranIndex.load(rootBundle);
    Future<void> seed() async {
      for (final loc in ['1:1:1', '2:1:1', '3:1:1']) {
        final key = wordKey(loc);
        await store.save(WordAction(key, true));
        await store.saveMark(
          MarkAction(key, MarkKind.shape, (
            style: MarkStyle.circle,
            color: MarkColor.red,
          )),
        );
      }
    }

    Future<void> show() async {
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            settings: store,
            navigation: store,
            index: index,
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      debugPrint('CLEAR_SHOT_READY $name');
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
    }

    Future<void> clear() async {
      await t.tap(find.widgetWithText(TextButton, 'مسح'));
      await t.pumpAndSettle();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
    }

    Future<void> bars() async {
      if (find.byTooltip('القائمة').evaluate().isEmpty) {
        await t.tapAt(Offset(3, t.getSize(find.byType(Reader)).height / 2));
        await t.pumpAndSettle();
      }
    }

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await seed();
    await show();
    await bars();
    expect(find.byTooltip('بحث'), findsOneWidget);
    final search = t.getCenter(find.byTooltip('بحث'));
    final bookmark = t.getCenter(find.byKey(const ValueKey('bookmark-button')));
    expect((search.dx - bookmark.dx).abs(), lessThanOrEqualTo(48));
    await shot('search-bookmark');
    await t.tap(find.byTooltip('القائمة'));
    await t.pumpAndSettle();
    final menu = t.widgetList<PopupMenuItem<String>>(
      find.byType(PopupMenuItem<String>),
    );
    expect(menu.map((e) => e.value), [
      'flagged',
      'clear',
      'wird',
      'jump',
      'settings',
    ]);
    await shot('menu');
    await t.tap(find.text('مسح تعليمات الصفحة ١'));
    await t.pumpAndSettle();
    await shot('page-confirm');
    await clear();
    expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
    expect(store.marks(wordKey('1:1:1')), noMarks);
    expect(store.state(wordKey('2:1:1')).black, isTrue);

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await t.pumpAndSettle();
    await bars();
    await openMenuItem(t, 'مسح تعليمات الصفحتين ١ و٢');
    await shot('spread-confirm');
    await clear();
    expect(store.state(wordKey('2:1:1')), (black: false, count: 1));
    expect(store.state(wordKey('3:1:1')).black, isTrue);

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await t.pumpAndSettle();
    await openMenuItem(t, 'الإعدادات');
    await t.ensureVisible(find.text('مسح تعليمات القرآن كله'));
    await t.tap(find.text('مسح تعليمات القرآن كله'));
    await t.pumpAndSettle();
    await shot('quran-confirm');
    await clear();
    expect(store.state(wordKey('3:1:1')), (black: false, count: 1));
    await t.ensureVisible(find.byKey(const ValueKey('app-version')));
    await t.pumpAndSettle();
    expect(
      t.widget<Text>(find.byKey(const ValueKey('app-version'))).data,
      '1.0.11+13',
    );
    await shot('settings-end');
    await t.pumpWidget(const SizedBox());
    await store.close();
    store = await SqliteRevealStore.open(databasePath: filename);
    for (final loc in ['1:1:1', '2:1:1', '3:1:1']) {
      expect(store.state(wordKey(loc)), (black: false, count: 1));
      expect(store.marks(wordKey(loc)), noMarks);
    }
    debugPrint(
      'CLEAR_LIVE_ASSERTIONS portrait spread all menu search version reopen cleanup',
    );
  });
  testWidgets('a failed preceding save explicitly stops the accepted clear', (
    t,
  ) async {
    final bundle = await MushafBundle.open();
    final store = _FailedSaveStore();
    await t.pumpWidget(
      MaterialApp(
        home: Reader(pages: bundle.pages, bundle: bundle, store: store),
      ),
    );
    await t.pumpAndSettle();
    await longPressTarget(t, const WordTarget(1));
    await t.pumpAndSettle();
    await openMenuItem(t, 'مسح تعليمات الصفحة ١');
    await t.tap(find.widgetWithText(TextButton, 'مسح'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'تعذر الحفظ، لم تُمسح التعليمات. أعد المحاولة بعد حفظ التغييرات.',
      ),
      findsOneWidget,
    );
    expect(store.state(wordKey('1:1:1')), (black: false, count: 0));
    debugPrint('CLEAR_R1_SHOT_READY save-stopped');
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
    store.fail = false;
    await t.tap(find.text('إعادة المحاولة'));
    await t.pumpAndSettle();
    expect(store.state(wordKey('1:1:1')), (black: true, count: 1));
    await openMenuItem(t, 'مسح تعليمات الصفحة ١');
    await t.tap(find.widgetWithText(TextButton, 'مسح'));
    await t.pumpAndSettle();
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pumpAndSettle();
    expect(store.state(wordKey('1:1:1')), (black: false, count: 1));
    debugPrint('CLEAR_R1_STOPPED_SAVE retry_and_new_clear=true');
    await t.pumpWidget(const SizedBox());
  });
}
