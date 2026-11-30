/// Inclusive ayah bounds, shared by every page covered by a planner reference.
class AyahRange {
  const AyahRange({
    required this.firstPage,
    required this.lastPage,
    required this.start,
    required this.end,
  });
  final int firstPage, lastPage;
  final String start, end;
  bool contains(int page, String location) =>
      page >= firstPage &&
      page <= lastPage &&
      _compareAyah(location, start) >= 0 &&
      _compareAyah(location, end) <= 0;
  static int _compareAyah(String a, String b) {
    final x = a.split(':'), y = b.split(':');
    final surah = int.parse(x[0]).compareTo(int.parse(y[0]));
    return surah == 0 ? int.parse(x[1]).compareTo(int.parse(y[1])) : surah;
  }
}
