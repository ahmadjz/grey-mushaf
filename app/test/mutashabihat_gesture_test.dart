import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/mushaf_bundle.dart';
import 'package:greymushaf/mutashabihat.dart';
import 'package:greymushaf/mutashabihat_screen.dart';
import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';
import 'package:http/testing.dart';

import 'memory_reveal_store.dart';
import 'mutashabihat_test.dart' show MemoryMutashabihatCache;
import 'word_target.dart';

class LookupToolbar implements ToolbarSettings {
  @override
  ToolbarPrefs toolbar = const ToolbarPrefs(
    tools: [MarkTool.visible, MarkTool.singleLine],
  );
  @override
  Future<void> saveToolbar(ToolbarPrefs value) async => toolbar = value;
}

class LookupStore extends MemoryRevealStore {
  int reveals = 0, marksWritten = 0;
  @override
  Future<void> save(WordAction action) async {
    reveals++;
    await super.save(action);
  }

  @override
  Future<void> saveMark(MarkAction action) async {
    marksWritten++;
    await super.saveMark(action);
  }
}

void lookupGestureProof({bool live = false}) {
  testWidgets(
    'lookup marks first, opens second, filters and navigates without reveal writes',
    (t) async {
      if (!live) {
        t.view.physicalSize = const Size(1080, 2400);
        t.view.devicePixelRatio = 2.625;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
      }
      final repo = (await t.runAsync(
        () => MutashabihatRepository.open(
          cache: MemoryMutashabihatCache(),
          client: MockClient((_) async => throw StateError('offline')),
        ),
      ))!;
      await t.runAsync(repo.check);
      expect(repo.data.version, 1);
      final location = repo.data.byWord.keys.firstWhere(
        (key) => key.startsWith('16:127:'),
      );
      final page = repo.index.pageOf(16, 127)!;
      final bundle = (await t.runAsync(() => MushafBundle.open(near: page)))!;
      final word = (bundle.pages[page - 1]['lines'] as List)
          .expand((line) => line['words'] as List)
          .singleWhere((word) => word['location'] == location);
      final store = LookupStore();
      final key = wordKey(location);
      store.states[key] = (black: true, count: 1);
      final toolbar = LookupToolbar();
      await t.pumpWidget(
        MaterialApp(
          home: Reader(
            pages: bundle.pages,
            bundle: bundle,
            store: store,
            index: repo.index,
            toolbarSettings: toolbar,
            mutashabihat: repo,
          ),
        ),
      );
      await t.pumpAndSettle();
      t
          .widget<PageView>(find.byType(PageView))
          .controller!
          .jumpToPage(page - 1);
      await t.pumpAndSettle();
      final target = WordTarget(word['id'] as int);
      await longPressTarget(t, target);
      await t.pumpAndSettle();
      expect(store.marksWritten, 1);
      expect(find.byType(MutashabihatScreen), findsNothing);
      await longPressTarget(t, target);
      await t.pumpAndSettle();
      expect(find.byType(MutashabihatScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mutashabihat-ayah-16:127')),
        findsOneWidget,
      );
      await t.tap(find.text('القرآن كله'));
      await t.pumpAndSettle();
      final other = find.byKey(const ValueKey('mutashabihat-ayah-27:70'));
      await t.ensureVisible(other);
      expect(other, findsOneWidget);
      if (live) {
        debugPrint('MUTASHABIHAT_SHOT_READY');
        await t.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 15)),
        );
      }
      await t.tap(other);
      await t.pumpAndSettle();
      expect(find.byType(MutashabihatScreen), findsNothing);
      expect(store.reveals, 0);
      expect(store.marksWritten, 1);
      expect(store.state(key), (black: true, count: 1));
      final targetPage = repo.index.pageOf(27, 70)!;
      expect(
        t.widget<PageView>(find.byType(PageView)).controller!.page,
        targetPage - 1,
      );
      await t.pumpWidget(const SizedBox());
      await t.runAsync(repo.close);
      debugPrint(
        'MUTASHABIHAT_PROOF offline bundle; first marks; second opens; origin once; whole Quran; navigation; no lookup writes; cleanup memory only',
      );
    },
  );
}

void main() => lookupGestureProof();
