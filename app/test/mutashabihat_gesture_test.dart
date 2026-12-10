import 'dart:async';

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
import 'reader_chrome_test.dart' show TestSettings;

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
  Completer<void>? heldSave;
  final revealActions = <WordAction>[];
  @override
  Future<void> save(WordAction action) async {
    reveals++;
    revealActions.add(action);
    await heldSave?.future;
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
      await t.drag(find.byType(PageView), const Offset(380, 0));
      await t.pumpAndSettle();
      expect(
        t.widget<PageView>(find.byType(PageView)).controller!.page,
        targetPage,
      );
      await t.pumpWidget(const SizedBox());
      await t.runAsync(repo.close);
      debugPrint(
        'MUTASHABIHAT_PROOF offline bundle; first marks; second opens; origin once; whole Quran; navigation; no lookup writes; cleanup memory only',
      );
    },
  );
  testWidgets(
    'attached lookup respects grey, pending reveal and re-grey, and pinned edges',
    (t) async {
      if (!live) {
        t.view.physicalSize = const Size(1080, 2400);
        t.view.devicePixelRatio = 2.625;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
      }
      final semantics = t.ensureSemantics();
      try {
        final repo = (await t.runAsync(
          () => MutashabihatRepository.open(
            cache: MemoryMutashabihatCache(),
            client: MockClient((_) async => throw StateError('offline')),
          ),
        ))!;
        final bundle = (await t.runAsync(MushafBundle.open))!;
        final store = LookupStore();
        final toolbar = LookupToolbar()
          ..toolbar = const ToolbarPrefs(tools: [MarkTool.visible]);
        final settings = TestSettings()..pageEdges = true;
        Future<void> mount(String key) async {
          await t.pumpWidget(
            MaterialApp(
              home: Reader(
                key: ValueKey(key),
                pages: bundle.pages,
                bundle: bundle,
                store: store,
                settings: settings,
                toolbarSettings: toolbar,
                index: repo.index,
                mutashabihat: repo,
              ),
            ),
          );
          await t.pumpAndSettle();
        }

        await mount('grey');
        const word = WordTarget(4);
        Offset unambiguousLeftInkPoint(
          WordTarget target, {
          bool shortTap = false,
        }) {
          final hit = target.resolve(t);
          final ink = hit.model.globalRect(hit.word.ink);
          final point = ink.centerLeft + Offset(ink.width * .1, 0);
          expect(hit.model.hitAt(point, shortTap: shortTap)?.id, target.id);
          return point;
        }

        final location = word.resolve(t).word.location;
        final key = wordKey(location);
        store.heldSave = Completer<void>();
        await t.longPressAt(unambiguousLeftInkPoint(word));
        await t.pumpAndSettle();
        expect(store.state(key), greyWord);
        expect(
          testSemantics(t, word).label,
          contains('; مخفي; مرات الإظهار 0'),
        );
        expect(find.byType(MutashabihatScreen), findsNothing);
        await t.longPressAt(unambiguousLeftInkPoint(word));
        await t.pumpAndSettle();
        expect(find.byType(MutashabihatScreen), findsNothing);
        expect(store.reveals, 1);
        expect(store.revealActions.single.key, key);
        store.heldSave!.complete();
        await t.pumpAndSettle();
        expect(store.state(key), (black: true, count: 1));
        expect(
          testSemantics(t, word).label,
          contains('; ظاهر; مرات الإظهار 1'),
        );
        store.heldSave = Completer<void>();
        await t.tapAt(unambiguousLeftInkPoint(word, shortTap: true));
        await t.pumpAndSettle();
        expect(store.state(key).black, isTrue);
        await t.longPressAt(unambiguousLeftInkPoint(word));
        await t.pumpAndSettle();
        expect(find.byType(MutashabihatScreen), findsNothing);
        store.heldSave!.complete();
        await t.pumpAndSettle();
        expect(store.state(key), (black: true, count: 2));
        expect(
          testSemantics(t, word).label,
          contains('; ظاهر; مرات الإظهار 2'),
        );
        expect(store.revealActions.map((a) => a.black), [true, false, true]);
        toolbar.toolbar = const ToolbarPrefs(tools: []);
        await mount('pending-re-grey-without-tools');
        store.heldSave = Completer<void>();
        await t.tapAt(unambiguousLeftInkPoint(word, shortTap: true));
        await t.pumpAndSettle();
        expect(store.state(key), (black: true, count: 2));
        expect(store.revealActions.last.black, isFalse);
        await t.longPressAt(unambiguousLeftInkPoint(word));
        await t.pumpAndSettle();
        expect(find.byType(MutashabihatScreen), findsNothing);
        expect(store.reveals, 4);
        store.heldSave!.complete();
        await t.pumpAndSettle();
        expect(store.state(key), (black: false, count: 2));
        expect(store.revealActions.map((a) => a.black), [
          true,
          false,
          true,
          false,
        ]);
        const edge = WordTarget(1);
        final before = store.reveals;
        expect(store.state(wordKey('1:1:1')), greyWord);
        await t.longPressAt(unambiguousLeftInkPoint(edge));
        await t.pumpAndSettle();
        expect(find.byType(MutashabihatScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('mutashabihat-ayah-1:1')),
          findsOneWidget,
        );
        expect(store.reveals, before);
        expect(store.marksWritten, 0);
        await t.pageBack();
        await t.pumpAndSettle();
        await t.drag(find.byType(PageView), const Offset(380, 0));
        await t.pumpAndSettle();
        expect(t.widget<PageView>(find.byType(PageView)).controller!.page, 1);
        await t.pumpWidget(const SizedBox());
        await t.runAsync(repo.close);
        debugPrint(
          'MUTASHABIHAT_GESTURE_PROOF grey; pending reveal; pending re-grey; pending re-grey without tools; pinned edge; back; swipe',
        );
      } finally {
        semantics.dispose();
      }
    },
  );
}

void main() => lookupGestureProof();
