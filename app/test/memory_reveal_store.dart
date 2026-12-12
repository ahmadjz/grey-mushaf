import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';

/// Gesture/layout tests only. Real SQLite is covered on Android.
class MemoryRevealStore implements RevealStore {
  final wordTimes = <String, int>{};
  final markTimes = <(String, MarkKind), int>{};
  final states = <String, WordState>{};
  final wordMarks = <String, WordMarks>{};
  @override
  WordState state(String key) => states[key] ?? greyWord;
  @override
  Future<void> save(WordAction action) async {
    wordTimes[action.key] = action.createdAt;
    final before = state(action.key);
    if (before.black != action.black) {
      states[action.key] = (
        black: action.black,
        count: before.count + (action.black ? 1 : 0),
      );
    }
  }

  @override
  WordMarks marks(String key) => wordMarks[key] ?? noMarks;
  @override
  Future<void> saveMark(MarkAction action) async {
    markTimes[(action.key, action.kind)] = action.createdAt;
    wordMarks[action.key] = marks(action.key)
        .withMark(action.kind, action.mark);
  }

  @override
  Future<void> clearMarks(Set<String>? keys, {int? through}) async {
    final at = through ?? DateTime.now().millisecondsSinceEpoch;
    for (final key in states.keys.toList()) {
      if ((keys == null || keys.contains(key)) && (wordTimes[key] ?? 0) <= at) {
        states[key] = (black: false, count: states[key]!.count);
      }
    }
    for (final key in wordMarks.keys.toList()) {
      if (keys != null && !keys.contains(key)) continue;
      for (final kind in MarkKind.values) {
        if ((markTimes[(key, kind)] ?? 0) <= at) {
          wordMarks[key] = marks(key).withMark(kind, null);
        }
      }
    }
  }
}
