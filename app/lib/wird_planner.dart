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
  ReviewPlan(this.ranges, this.pagesPerDay, this.daysPerWeek) {
    if (ranges.isEmpty ||
        pagesPerDay < 1 ||
        daysPerWeek < 1 ||
        daysPerWeek > 7) {
      throw ArgumentError('review plan');
    }
  }
  final List<PageRange> ranges;
  final int pagesPerDay, daysPerWeek;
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
    }
  }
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
  DayLog.review(this.date, List<int> pages)
    : kind = 'review',
      pages = List.unmodifiable(pages),
      portion = null,
      done = true;
  DayLog.hifz(this.date, this.portion)
    : kind = 'hifz',
      pages = const [],
      done = true;
  DayLog.recent(this.date, this.done)
    : kind = 'recent',
      pages = const [],
      portion = null;
  final String date, kind;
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

class WirdStats {
  WirdStats(
    this.thisWeek,
    this.weekStreak,
    this.pagesReviewed,
    this.reviewCycles,
    this.memorizedPages,
    this.hifzPages,
    this.recentDays,
  );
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
  }) {
    final pages = ({...rangePages(plan.ranges), ...promoted}).toList()..sort();
    final read = _logs(logs)
        .where((l) => l.kind == 'review' && l.pages.isNotEmpty);
    final end = read.isEmpty ? 0 : read.last.pages.last;
    var start = pages.indexWhere((p) => p > end);
    if (start < 0) start = 0;
    return ReviewPortion([
      for (var i = 0; i < plan.pagesPerDay; i++)
        pages[(start + i) % pages.length],
    ]);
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
    var start = after + 1;
    while (start < quran.words.length &&
        !allowed.contains(quran.words[start].page)) {
      start++;
    }
    if (start == quran.words.length) return null;
    final words = quran.words;
    final page = words[start].page;
    var pageEnd = start;
    while (pageEnd + 1 < words.length && words[pageEnd + 1].page == page) {
      pageEnd++;
    }
    var pageStart = start;
    while (pageStart > 0 && words[pageStart - 1].page == page) {
      pageStart--;
    }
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

  Set<int> _memorized(List<DayLog> logs, {bool beforeToday = false}) {
    final covered = <int>{};
    final today = localDate(now());
    for (final log in _logs(logs)) {
      if (log.kind != 'hifz' ||
          log.portion == null ||
          (beforeToday && log.date == today)) {
        continue;
      }
      for (
        var i = quran.index(log.portion!.start);
        i <= quran.index(log.portion!.end);
        i++
      ) {
        covered.add(i);
      }
    }
    final pages = <int, List<int>>{};
    for (var i = 0; i < quran.words.length; i++) {
      (pages[quran.words[i].page] ??= []).add(i);
    }
    return {
      for (final e in pages.entries)
        if (e.value.every(covered.contains)) e.key,
    };
  }

  List<int> _completionOrder(List<DayLog> logs) {
    final order = <int>[];
    final seen = <int>{};
    final prior = <DayLog>[];
    for (final log in _logs(
      logs,
    ).where((l) => l.kind == 'hifz' && l.date != localDate(now()))) {
      prior.add(log);
      final newly = _memorized(prior).difference(seen).toList()..sort();
      order.addAll(newly);
      seen.addAll(newly);
    }
    return order;
  }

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
    for (final l in entries) {
      if (!l.done) continue;
      if (l.kind == 'review' && l.pages.isNotEmpty) {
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
    final memorized = _memorized(logs);
    return WirdStats(
      thisWeek,
      streak,
      reviewed,
      cycles,
      memorized.length,
      hifzPlan == null ? 0 : rangePages(hifzPlan.ranges).length,
      recentDays,
    );
  }
}
