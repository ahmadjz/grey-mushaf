import 'word_target.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/main.dart';
import 'package:greymushaf/reveal_store.dart';

import 'memory_reveal_store.dart';

class ControlledStore extends MemoryRevealStore {
  final calls = <WordAction>[];
  Completer<void>? pending;
  @override
  Future<void> save(WordAction action) async {
    calls.add(action);
    pending = Completer<void>();
    await pending!.future;
    await super.save(action);
  }
}

void main() {
  late List<Map<String, dynamic>> pages;
  setUpAll(() async {
    pages = await loadPages();
  });
  for (final observePixels in [true, false]) {
    testWidgets(
      'durable save invalidates rendered ${observePixels ? 'pixels' : 'semantics'}',
      (tester) async {
        final store = ControlledStore();
        await tester.pumpWidget(
          MaterialApp(
            home: Reader(pages: pages, store: store),
          ),
        );
        await tester.pumpAndSettle();
        const word = WordTarget(1);
        await longPressTarget(tester, word);
        await tester.pumpAndSettle();
        expect(await wordColor(tester, word), const Color(0xffb0b0b0));
        expect(
          testSemantics(tester, word).label,
          contains('; مخفي; مرات الإظهار 0'),
        );
        store.pending!.complete();
        await tester.pumpAndSettle();
        expect(store.state(wordKey('1:1:1')), (black: true, count: 1));
        if (observePixels) {
          expect(await wordColor(tester, word), Colors.black);
        } else {
          expect(
            testSemantics(tester, word).label,
            contains('; ظاهر; مرات الإظهار 1'),
          );
        }
      },
    );
  }
  testWidgets(
    'failed save holds later long-presses until Retry commits each; moving reveals nothing',
    (tester) async {
      final store = ControlledStore();
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(pages: pages, store: store),
        ),
      );
      await tester.pumpAndSettle();
      WordTarget word(int id) => WordTarget.key(ValueKey('word-$id'));
      String label(int id) => testSemantics(tester, word(id)).label;
      void expectCommittedThrough(int last) {
        for (var id = 1; id <= 4; id++) {
          expect(
            label(id),
            contains(
              id <= last ? '; ظاهر; مرات الإظهار 1' : '; مخفي; مرات الإظهار 0',
            ),
          );
        }
      }

      final drag = await tester.startGesture(testCenter(tester, word(1)));
      await tester.pump(const Duration(milliseconds: 600));
      await drag.moveTo(testCenter(tester, word(2)));
      await tester.pump();
      expect(store.calls.length, 1);
      expectCommittedThrough(0);
      store.pending!.completeError(StateError('disk full'));
      await tester.pumpAndSettle();
      await drag.moveTo(testCenter(tester, word(3)));
      await drag.up();
      await tester.pumpAndSettle();
      for (final id in [2, 3]) {
        await longPressTarget(tester, word(id));
        await tester.pumpAndSettle();
      }
      expect(store.calls.length, 1, reason: 'later words wait for Retry');
      expectCommittedThrough(0);
      await tapTarget(tester, find.text('إعادة المحاولة'));
      await tester.pump();
      expect(store.calls[1].uuid, store.calls[0].uuid);
      for (var id = 1; id <= 3; id++) {
        expect(store.calls.length, id + 1, reason: 'word $id must be queued');
        expect(store.calls.last.key, wordKey('1:1:$id'));
        expectCommittedThrough(id - 1);
        store.pending!.complete();
        await tester.pumpAndSettle();
        expectCommittedThrough(id);
      }
      expect(store.calls.length, 4);
    },
  );
  testWidgets(
    'committed colours only; failed reveal and re-grey retry same action',
    (tester) async {
      final store = ControlledStore();
      await tester.pumpWidget(
        MaterialApp(
          home: Reader(pages: pages, store: store),
        ),
      );
      await tester.pumpAndSettle();
      final word = WordTarget.key(const ValueKey('word-1'));
      String label() => testSemantics(tester, word).label;
      expect(await wordColor(tester, word), const Color(0xffb0b0b0));
      await waitForCachedInk(tester, word);
      await longPressTarget(tester, word);
      await tester.pump();
      expect(label(), contains('; مخفي; مرات الإظهار 0'));
      expect(await wordColor(tester, word), const Color(0xffb0b0b0));
      store.pending!.completeError(StateError('disk full'));
      await tester.pumpAndSettle();
      expect(label(), contains('; مخفي; مرات الإظهار 0'));
      expect(await wordColor(tester, word), const Color(0xffb0b0b0));
      expect(find.text("تعذر الحفظ"), findsOneWidget);
      await tester.drag(find.byType(SnackBar), const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      await tapTarget(tester, find.text('إعادة المحاولة'));
      await tester.pump();
      expect(store.calls[1].uuid, store.calls[0].uuid);
      store.pending!.complete();
      await tester.pumpAndSettle();
      expect(label(), contains('; ظاهر; مرات الإظهار 1'));
      expect(await wordColor(tester, word), Colors.black);
      await waitForCachedInk(tester, word);
      await tapTarget(tester, word);
      await tester.pump();
      expect(label(), contains('; ظاهر; مرات الإظهار 1'));
      expect(await wordColor(tester, word), Colors.black);
      store.pending!.completeError(StateError('disk full'));
      await tester.pumpAndSettle();
      expect(label(), contains('; ظاهر; مرات الإظهار 1'));
      expect(await wordColor(tester, word), Colors.black);
      await tapTarget(tester, find.text('إعادة المحاولة'));
      await tester.pump();
      expect(store.calls[3].uuid, store.calls[2].uuid);
      store.pending!.complete();
      await tester.pumpAndSettle();
      expect(label(), contains('; مخفي; مرات الإظهار 1'));
      expect(await wordColor(tester, word), const Color(0xffb0b0b0));
    },
  );
}
