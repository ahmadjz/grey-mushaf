import 'dart:convert';
import 'dart:io' show pid;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/loaded_page_controller.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/wird_planner.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../test/word_target.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment('FLAGGED_PHASE', defaultValue: 'read');
  testWidgets('flagged pages sparse turns and normal resume ($phase)', (
    t,
  ) async {
    final filename = path.join(
      await getDatabasesPath(),
      'flagged-pages-proof.db',
    );
    if (phase == 'write') await deleteDatabase(filename);
    if (phase == 'read') {
      expect(
        await databaseExists(filename),
        isTrue,
        reason:
            'Run scripts/flagged_pages_proof.sh; drive must retain app data',
      );
    }
    final store = await SqliteRevealStore.open(databasePath: filename);
    final quran = QuranWords.fromCompact(
      jsonDecode(await rootBundle.loadString('assets/index/planner.json'))
          as List,
    );
    String key(int page) =>
        wordKey(quran.words[quran.pageFirst[page]!].location);
    final assertions = <String>[];
    try {
      if (phase == 'write') {
        await store.saveLastPage(22);
        await store.save(WordAction(key(50), true));
        await store.saveMark(
          MarkAction(key(300), MarkKind.shape, (
            style: MarkStyle.circle,
            color: MarkColor.red,
          )),
        );
        await store.save(WordAction(key(604), true));
      }
      expect(store.lastPage, 22);
      expect(store.state(key(50)).black, isTrue);
      expect(store.state(key(604)).black, isTrue);
      expect(store.marks(key(300)).shape?.style, MarkStyle.circle);
      assertions.add('persisted page 22 and all three flagged records exist');
      final bundle = await MushafBundle.open(near: store.lastPage);
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            settings: store,
            navigation: store,
            toolbarSettings: store,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('page-22')), findsOneWidget);
      assertions.add('normal reader opens at pre-mode page 22');
      await t.tapAt(const Offset(3, 350));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('القائمة'));
      await t.pumpAndSettle();
      await t.tap(find.text('صفحات الكلمات المعلّمة'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('page-50')), findsOneWidget);
      assertions.add('R148 enters at flagged page 50 after page 22');
      Future<void> next(int number) async {
        await t.tap(find.byKey(const ValueKey('arrow-next')));
        await t.pumpAndSettle();
        final controller = t.widget<PageView>(find.byType(PageView)).controller;
        if (controller is LoadedPageController) {
          await controller.pending;
        }
        await t.pumpAndSettle();
        expect(find.byKey(ValueKey('page-$number')), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(store.lastPage, 22);
        assertions.add('distant turn to $number loaded; lastPage remains 22');
      }

      await next(300);
      expect(find.byKey(const ValueKey('exit-flagged')), findsOneWidget);
      expect(find.text('صفحات الكلمات المعلّمة'), findsOneWidget);
      final marked = WordTarget(40587).resolve(t);
      expect(marked.word.location, '18:54:1');
      expect(
        marked.model.store.marks(wordKey(marked.word.location)).shape?.style,
        MarkStyle.circle,
      );
      final wordRect = marked.model.globalRect(marked.word.box);
      final pageRect = t.getRect(find.byKey(const ValueKey('page-300')));
      final labelRect = t.getRect(find.byKey(const ValueKey('exit-flagged')));
      expect(pageRect.contains(wordRect.topLeft), isTrue);
      expect(pageRect.contains(wordRect.bottomRight), isTrue);
      expect(labelRect.overlaps(pageRect), isFalse);
      expect(labelRect.overlaps(wordRect), isFalse);
      assertions.add(
        'visible word 40587 / 18:54:1 has red circle; label is outside page and word',
      );
      if (phase == 'write') {
        debugPrint(
          'FLAGGED_SHOT_READY page=300 label+exit word=40587 red-circle',
        );
        await t.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 2)),
        );
        await next(604);
        assertions.add('mode remains active for separate-process resume check');
      } else {
        await t.tap(find.byKey(const ValueKey('exit-flagged')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('page-22')), findsOneWidget);
        expect(find.byKey(const ValueKey('exit-flagged')), findsNothing);
        assertions.add('exit restores normal page 22');
      }
      final db = await openDatabase(filename);
      binding.reportData = {
        'phase': phase,
        'pid': pid,
        'last_page': store.lastPage,
        'assertions': assertions,
        'database': 'flagged-pages-proof.db',
        'device_id': store.deviceId,
        'word_actions': await db.query(
          'word_actions',
          columns: ['action_uuid', 'word_key'],
        ),
        'mark_actions': await db.query(
          'mark_actions',
          columns: ['action_uuid', 'word_key'],
        ),
        'cleanup': phase == 'read'
            ? 'database deleted at teardown'
            : 'retained for read process',
      };
    } finally {
      await t.pumpWidget(const SizedBox());
      await store.close();
      if (phase == 'read') await deleteDatabase(filename);
    }
  });
}
