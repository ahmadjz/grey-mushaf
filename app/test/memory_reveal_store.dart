import 'package:greymushaf/reveal_store.dart';
import 'package:greymushaf/word_marks.dart';

/// Gesture/layout tests only. Real SQLite is covered on Android.
class MemoryRevealStore implements RevealStore {
  final wordIds = <String, String>{};
  final markIds = <(String, MarkKind), String>{};
  final states = <String, WordState>{};
  final wordMarks = <String, WordMarks>{};
  @override
  WordState state(String key) => states[key] ?? greyWord;
  @override
  Future<void> save(WordAction action) async {
    wordIds[action.key] = action.uuid;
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
    markIds[(action.key, action.kind)] = action.uuid;
    wordMarks[action.key] = marks(action.key)
        .withMark(action.kind, action.mark);
  }

  String _wordId(String key) => wordIds[key] ?? 'memory-word-$key';
  String _markId(String key, MarkKind kind) =>
      markIds[(key, kind)] ?? 'memory-${kind.name}-$key';

  @override
  ClearMarksSnapshot captureMarks({
    Iterable<String> pending = const [],
    int? at,
  }) => ClearMarksSnapshot(at ?? DateTime.now().millisecondsSinceEpoch, [
    for (final key in states.keys)
      if (state(key).black) _wordId(key),
    for (final key in wordMarks.keys)
      for (final kind in MarkKind.values)
        if (marks(key).of(kind) != null) _markId(key, kind),
    ...pending,
  ]);

  @override
  Future<void> clearMarks(
    Set<String>? keys, {
    ClearMarksSnapshot? snapshot,
  }) async {
    final selected = snapshot ?? captureMarks();
    for (final key in states.keys.toList()) {
      if ((keys == null || keys.contains(key)) &&
          selected.ids.contains(_wordId(key))) {
        states[key] = (black: false, count: states[key]!.count);
      }
    }
    for (final key in wordMarks.keys.toList()) {
      if (keys != null && !keys.contains(key)) continue;
      for (final kind in MarkKind.values) {
        if (selected.ids.contains(_markId(key, kind))) {
          wordMarks[key] = marks(key).withMark(kind, null);
        }
      }
    }
  }
}
