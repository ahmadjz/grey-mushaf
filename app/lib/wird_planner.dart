/// Schedule calculations use local calendar dates and an injected clock only.
/// Positions are stable QUL word locations, including ayahs crossing pages.
class PageRange {
  PageRange(this.first, this.last) {
    if (first < 1 || last > 604 || first > last) {
      throw ArgumentError('page range');
    }
  }
  final int first, last;
}

List<int> rangePages(List<PageRange> ranges) => ({
  for (final r in ranges)
    for (var p = r.first; p <= r.last; p++) p,
}).toList()..sort();

enum HifzUnit { page, half, quarter, ayah, twoAyahs }

class ReviewPlan {
  ReviewPlan(
    this.ranges,
    this.pagesPerDay,
    this.daysPerWeek, {
    this.start,
    this.startDate,
    this.startAt,
  }) {
    if (ranges.isEmpty ||
        pagesPerDay < 1 ||
        daysPerWeek < 1 ||
        daysPerWeek > 7) {
      throw ArgumentError('review plan');
    }
  }
  final List<PageRange> ranges;
  final int pagesPerDay, daysPerWeek;
  final int? start, startAt;
  final String? startDate;

  bool afterStart(DayLog log) =>
      start == null ||
      log.date.compareTo(startDate!) > 0 ||
      (log.date == startDate && log.at != null && log.at! > startAt!);
}

class HifzPlan {
  HifzPlan(this.ranges, this.unit, this.recentPages) {
    if (ranges.isEmpty || recentPages < 0) throw ArgumentError('hifz plan');
  }
  final List<PageRange> ranges;
  final HifzUnit unit;
  final int recentPages;
}

class PlannerWord {
  PlannerWord(this.page, this.location);
  final int page;
  final String location;
  String get ayah => location.substring(0, location.lastIndexOf(':'));
}

class QuranWords {
  QuranWords(List<PlannerWord> words) : words = List.unmodifiable(words) {
    for (var i = 0; i < words.length; i++) {
      indices[words[i].location] = i;
      final page = words[i].page;
      pageWordCounts[page] = (pageWordCounts[page] ?? 0) + 1;
      pageFirst.putIfAbsent(page, () => i);
      pageLast[page] = i;
    }
  }
  factory QuranWords.fromCompact(List rows) => QuranWords([
    for (final row in rows)
      PlannerWord((row as List)[0] as int, row[1] as String),
  ]);
  final pageWordCounts = <int, int>{};
  final pageFirst = <int, int>{};
  final pageLast = <int, int>{};
  final List<PlannerWord> words;
  final indices = <String, int>{};
  static List<PlannerWord> page(Map<String, dynamic> json) => [
    for (final line in json['lines'] as List)
      for (final word in line['words'] as List)
        PlannerWord(json['page'] as int, word['location'] as String),
  ];
  int index(String location) =>
      indices[location] ?? (throw ArgumentError('Unknown word $location'));
  List<int> pages(Portion portion) => ({
    for (var i = index(portion.start); i <= index(portion.end); i++)
      words[i].page,
  }).toList();
}

class Portion {
  const Portion(this.start, this.end);
  final String start, end;
}

class DayLog {
  DayLog.review(this.date, List<int> pages, {this.at})
    : kind = 'review',
      pages = List.unmodifiable(pages),
      portion = null,
      done = true;
  DayLog.quick(this.date, List<int> pages, {this.at})
    : kind = 'quick',
      pages = List.unmodifiable(pages),
      portion = null,
      done = true;
  DayLog.hifz(this.date, this.portion)
    : at = null,
      kind = 'hifz',
      pages = const [],
      done = true;
  DayLog.recent(this.date, this.done)
    : at = null,
      kind = 'recent',
      pages = const [],
      portion = null;
  final String date, kind;
  final int? at;
  final List<int> pages;
  final Portion? portion;
  final bool done;
  DayLog extend(Portion extra) =>
      DayLog.hifz(date, Portion(portion!.start, extra.end));
}

String localDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
DateTime _week(DateTime date) =>
    DateTime(date.year, date.month, date.day - (date.weekday + 1) % 7);

class ReviewPortion {
  ReviewPortion(this.pages);
  final List<int> pages;
}

class ReviewWeek {
  const ReviewWeek(this.first, this.pages);
  final DateTime first;
  final int pages;
}

class WirdStats {
  WirdStats(
    this.thisWeek,
    this.weekStreak,
    this.pagesReviewed,
    this.reviewCycles,
    this.memorizedPages,
    this.hifzPages,
    this.recentDays, {
    this.hifzThisWeek = 0,
    this.quickThisWeek = 0,
  });
  final int hifzThisWeek, quickThisWeek;
  final int thisWeek,
      weekStreak,
      pagesReviewed,
      reviewCycles,
      memorizedPages,
      hifzPages,
      recentDays;
}

class WirdPlanner {
  WirdPlanner(this.quran, {required this.now});
  final QuranWords quran;
  final DateTime Function() now;

  // Store projections are already replaced per key; also accept raw ordered edits.
  List<DayLog> _logs(List<DayLog> logs) {
    final winners = <String, DayLog>{};
    final date = localDate(now());
    for (final log in logs) {
      if (log.date.compareTo(date) <= 0) {
        winners['${log.kind}:${log.date}'] = log;
      }
    }
    return winners.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  ReviewPortion review(
    ReviewPlan plan,
    List<DayLog> logs, {
    List<int> promoted = const [],
  }) => _window(plan, logs, 'review', promoted);

  ReviewPortion quick(ReviewPlan plan, List<DayLog> logs) =>
      _window(plan, logs, 'quick', const []);

  ReviewPortion _window(
    ReviewPlan plan,
    List<DayLog> logs,
    String kind,
    List<int> promoted,
  ) {
    final pages = ({...rangePages(plan.ranges), ...promoted}).toList()..sort();
    final read = _logs(
      logs,
    ).where((l) => l.kind == kind && l.pages.isNotEmpty && plan.afterStart(l));
    final end = read.isEmpty ? 0 : read.last.pages.last;
    var start = read.isEmpty && plan.start != null
        ? pages.indexWhere((p) => p >= plan.start!)
        : pages.indexWhere((p) => p > end);
    if (start < 0) start = 0;
    return ReviewPortion([
      for (var i = 0; i < plan.pagesPerDay && i < pages.length; i++)
        pages[(start + i) % pages.length],
    ]);
  }

  /// A single daily log can extend only to the immediately following word.
  bool canExtendHifz(Portion current, Portion? extra) =>
      extra != null && quran.index(current.end) + 1 == quran.index(extra.start);

  /// Build a dated entry without allowing yesterday to overwrite later progress.
  DayLog hifzEntry(Portion portion, List<DayLog> logs, {required String date}) {
    final entries = _logs(logs).where((l) => l.kind == 'hifz');
    final today = localDate(now());
    if (date != today && entries.any((l) => l.date == today)) {
      throw StateError('لا يمكن تسجيل حفظ أمس بعد تسجيل حفظ اليوم');
    }
    final existing = entries.where((l) => l.date == date);
    if (existing.isEmpty) return DayLog.hifz(date, portion);
    final previous = existing.last;
    if (!canExtendHifz(previous.portion!, portion)) {
      throw StateError(
        'لا يمكن زيادة الحفظ: المقطع غير متصل بالحفظ المسجل لهذا اليوم',
      );
    }
    return previous.extend(portion);
  }

  Portion? todayHifz(HifzPlan plan, List<DayLog> logs) {
    final today = _logs(logs)
        .where((l) => l.kind == 'hifz' && l.date == localDate(now()));
    return today.isEmpty ? nextHifz(plan, logs) : today.last.portion;
  }

  Portion? nextHifz(HifzPlan plan, List<DayLog> logs) {
    final completed = _logs(logs)
        .where((l) => l.kind == 'hifz' && l.portion != null);
    final after = completed.isEmpty
        ? -1
        : quran.index(completed.last.portion!.end);
    final allowed = rangePages(plan.ranges).toSet();
    final covered = _progress(logs).covered;
    bool pending(int i) =>
        allowed.contains(quran.words[i].page) && !covered.contains(i);
    var start = after + 1;
    while (start < quran.words.length && !pending(start)) {
      start++;
    }
    if (start == quran.words.length) {
      start = 0;
      while (start < quran.words.length && !pending(start)) {
        start++;
      }
    }
    if (start == quran.words.length) return null;
    final words = quran.words;
    final page = words[start].page;
    final pageEnd = quran.pageLast[page]!;
    final pageStart = quran.pageFirst[page]!;
    int ayahEnd(int i) {
      while (i + 1 < words.length && words[i + 1].ayah == words[i].ayah) {
        i++;
      }
      return i;
    }

    int end;
    if (plan.unit == HifzUnit.ayah || plan.unit == HifzUnit.twoAyahs) {
      end = ayahEnd(start);
      if (plan.unit == HifzUnit.twoAyahs &&
          end + 1 < words.length &&
          allowed.contains(words[end + 1].page)) {
        end = ayahEnd(end + 1);
      }
    } else if (plan.unit == HifzUnit.page) {
      end = ayahEnd(pageEnd);
    } else {
      final fraction = plan.unit == HifzUnit.half ? 2 : 4;
      final target = start + (pageEnd - pageStart + 1) / fraction - 1;
      // The first ayah is always taken whole, even when longer than the target.
      end = ayahEnd(start);
      var candidate = end;
      while (candidate < pageEnd) {
        candidate = ayahEnd(candidate + 1);
        if ((candidate - target).abs() < (end - target).abs()) end = candidate;
      }
    }
    return Portion(words[start].location, words[end].location);
  }

  // Each word contributes at most once, even when corrected logs overlap.
  // Page counts are built once by QuranWords, not on every historical prefix.
  ({Set<int> covered, Set<int> memorized, List<int> order}) _progress(
    List<DayLog> logs,
  ) {
    final covered = <int>{}, memorized = <int>{};
    final counts = <int, int>{};
    final order = <int>[];
    final today = localDate(now());
    for (final log in _logs(logs)) {
      if (log.kind != 'hifz' || log.portion == null) continue;
      final newly = <int>[];
      final end = quran.index(log.portion!.end);
      for (var i = quran.index(log.portion!.start); i <= end; i++) {
        if (!covered.add(i)) continue;
        final page = quran.words[i].page;
        final count = (counts[page] ?? 0) + 1;
        counts[page] = count;
        if (count == quran.pageWordCounts[page]) {
          memorized.add(page);
          if (log.date != today) newly.add(page);
        }
      }
      newly.sort();
      order.addAll(newly);
    }
    return (covered: covered, memorized: memorized, order: order);
  }

  List<int> _completionOrder(List<DayLog> logs) => _progress(logs).order;

  List<int> recent(HifzPlan plan, List<DayLog> logs) {
    final order = _completionOrder(logs);
    final window = order
        .skip(
          order.length > plan.recentPages ? order.length - plan.recentPages : 0,
        )
        .toList();
    final todayPages = {
      for (final l in _logs(logs))
        if (l.kind == 'hifz' && l.date == localDate(now()) && l.portion != null)
          ...quran.pages(l.portion!),
    };
    return window.where((p) => !todayPages.contains(p)).toList();
  }

  List<int> promoted(HifzPlan plan, List<DayLog> logs) {
    final order = _completionOrder(logs);
    return order
        .take(
          order.length > plan.recentPages ? order.length - plan.recentPages : 0,
        )
        .toList();
  }

  List<ReviewWeek> weeklyReviewed(List<DayLog> logs, {int count = 8}) {
    final week = _week(now());
    final totals = <String, int>{};
    for (final log in _logs(logs)) {
      if (log.kind != 'review') continue;
      final key = localDate(_week(DateTime.parse(log.date)));
      totals[key] = (totals[key] ?? 0) + log.pages.length;
    }
    return [
      for (var i = 0; i < count; i++)
        ReviewWeek(
          DateTime(week.year, week.month, week.day - i * 7),
          totals[localDate(
                DateTime(week.year, week.month, week.day - i * 7),
              )] ??
              0,
        ),
    ];
  }

  WirdStats stats(
    ReviewPlan? reviewPlan,
    HifzPlan? hifzPlan,
    List<DayLog> logs,
  ) {
    final entries = _logs(logs);
    final weeks = <String, Set<String>>{};
    var reviewed = 0, cycles = 0, recentDays = 0;
    final cyclePages = <int>{
      if (reviewPlan != null) ...rangePages(reviewPlan.ranges),
      if (hifzPlan != null) ...promoted(hifzPlan, logs),
    };
    final pass = <int>{};
    var reset = false;
    for (final l in entries) {
      if (!l.done) continue;
      if (l.kind == 'review' && l.pages.isNotEmpty) {
        if (!reset && reviewPlan?.start != null && reviewPlan!.afterStart(l)) {
          pass.clear();
          reset = true;
        }
        (weeks[localDate(_week(DateTime.parse(l.date)))] ??= {}).add(l.date);
        reviewed += l.pages.length;
        for (final page in l.pages) {
          if (cyclePages.contains(page)) pass.add(page);
          if (cyclePages.isNotEmpty && pass.containsAll(cyclePages)) {
            cycles++;
            pass.clear();
          }
        }
      }
      if (l.kind == 'recent') recentDays++;
    }
    final current = _week(_day(now()));
    final target = reviewPlan?.daysPerWeek ?? 7;
    final thisWeek = weeks[localDate(current)]?.length ?? 0;
    var week = thisWeek >= target
        ? current
        : DateTime(current.year, current.month, current.day - 7);
    var streak = 0;
    while ((weeks[localDate(week)]?.length ?? 0) >= target) {
      streak++;
      week = DateTime(week.year, week.month, week.day - 7);
    }
    final memorized = _progress(logs).memorized;
    return WirdStats(
      thisWeek,
      streak,
      reviewed,
      cycles,
      memorized.length,
      hifzPlan == null ? 0 : rangePages(hifzPlan.ranges).length,
      recentDays,
      quickThisWeek: entries
          .where(
            (l) =>
                l.kind == 'quick' &&
                l.done &&
                _week(DateTime.parse(l.date)) == current,
          )
          .length,
      hifzThisWeek: entries
          .where(
            (l) =>
                l.kind == 'hifz' &&
                l.done &&
                _week(DateTime.parse(l.date)) == current,
          )
          .map((l) => l.date)
          .toSet()
          .length,
    );
  }
}
