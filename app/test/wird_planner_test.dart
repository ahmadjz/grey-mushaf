import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_planner.dart';

void main() {
  final today = DateTime(2026, 11, 30);
  List<PlannerWord> page(int n) => QuranWords.page(
    jsonDecode(File('assets/mushaf/$n.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final quran = QuranWords([
    for (final p in [1, 2, 3, 48, 49, 50]) ...page(p),
  ]);
  test('dated hifz rejects today collision and noncontiguous yesterday', () {
    final p = WirdPlanner(
      QuranWords([for (var i = 1; i <= 6; i++) PlannerWord(1, '1:1:$i')]),
      now: () => today,
    );
    const first = Portion('1:1:1', '1:1:2');
    const next = Portion('1:1:3', '1:1:4');
    final yesterday = DayLog.hifz('2026-11-29', first);
    expect(
      p.hifzEntry(next, [yesterday], date: '2026-11-29').portion!.start,
      first.start,
    );
    expect(p.hifzEntry(next, [], date: '2026-11-29').portion, same(next));
    expect(
      () => p.hifzEntry(next, [
        DayLog.hifz('2026-11-30', first),
      ], date: '2026-11-29'),
      throwsStateError,
    );
    expect(
      () => p.hifzEntry(first, [yesterday], date: '2026-11-29'),
      throwsStateError,
    );
    expect(
      () => p.hifzEntry(const Portion('1:1:5', '1:1:6'), [
        yesterday,
      ], date: '2026-11-29'),
      throwsStateError,
    );
  });
  test(
    'backdating follows latest dated review and quick logs in window and stats',
    () {
      final p = WirdPlanner(quran, now: () => today);
      final plan = ReviewPlan([PageRange(1, 3)], 1, 5);
      final logs = [
        DayLog.review('2026-11-29', [1]),
        DayLog.quick('2026-11-29', [2]),
      ];
      expect(p.review(plan, logs).pages, [2]);
      expect(p.quick(plan, logs).pages, [3]);
      expect(p.stats(plan, null, logs).thisWeek, 1);
      expect(p.stats(plan, null, logs).quickThisWeek, 1);
      logs.insert(0, DayLog.review('2026-11-30', [2]));
      logs.add(DayLog.review('2026-11-28', [3]));
      expect(p.review(plan, logs).pages, [3]);
      expect(logs.where((l) => l.date == '2026-11-30').single.pages, [2]);
    },
  );
  test('review start ignores earlier logs and survives plan edits', () {
    final planner = WirdPlanner(quran, now: () => DateTime(2026, 12, 2));
    final ranges = [PageRange(1, 404), PageRange(515, 537)];
    ReviewPlan plan([int amount = 10]) => ReviewPlan(
      ranges,
      amount,
      5,
      start: 201,
      startDate: '2026-12-01',
      startAt: 100,
    );
    final target = List.generate(10, (i) => 201 + i);
    expect(planner.review(plan(), []).pages, target);
    for (final at in [null, 99, 100]) {
      expect(
        planner.review(plan(), [
          DayLog.review('2026-12-01', [300], at: at),
        ]).pages,
        target,
      );
    }
    final logs = [DayLog.review('2026-12-01', target, at: 101)];
    expect(
      planner.review(plan(), logs).pages,
      List.generate(10, (i) => 211 + i),
    );
    expect(planner.review(plan(2), logs).pages, [211, 212]);
    logs.add(DayLog.review('2026-11-30', [400], at: 200));
    expect(planner.review(plan(), logs).pages.first, 211);
    final stats = planner.stats(plan(), null, []);
    expect(stats.pagesReviewed, 0);
    expect(stats.thisWeek, 0);
  });
  test('review cycle resets its partial pass at the start', () {
    final planner = WirdPlanner(quran, now: () => DateTime(2026, 12, 3));
    final ranges = [PageRange(1, 404), PageRange(515, 537)];
    final plan = ReviewPlan(
      ranges,
      10,
      5,
      start: 201,
      startDate: '2026-12-01',
      startAt: 100,
    );
    final logs = [
      DayLog.review('2026-11-30', [for (var p = 1; p <= 200; p++) p]),
      DayLog.review('2026-12-01', [
        for (final p in rangePages(ranges))
          if (p >= 201) p,
      ], at: 101),
    ];
    expect(planner.stats(plan, null, logs).reviewCycles, 0);
    logs.add(DayLog.review('2026-12-02', [for (var p = 1; p <= 199; p++) p]));
    expect(planner.stats(plan, null, logs).reviewCycles, 0);
    logs.add(DayLog.review('2026-12-03', [200]));
    expect(planner.stats(plan, null, logs).reviewCycles, 1);
    expect(
      planner
          .review(
            ReviewPlan(
              [PageRange(1, 2)],
              2,
              5,
              start: 201,
              startDate: '2026-12-01',
              startAt: 100,
            ),
            [],
            promoted: [202],
          )
          .pages,
      [202, 1],
    );
  });
  test('extra hifz must be contiguous: reject wrap, forward gap and no next portion', () {
    final p = WirdPlanner(
      QuranWords([
        PlannerWord(1, '1:1:1'),
        PlannerWord(1, '1:1:2'),
        PlannerWord(2, '1:2:1'),
        PlannerWord(2, '1:2:2'),
        PlannerWord(3, '1:3:1'),
        PlannerWord(3, '1:3:2'),
      ]),
      now: () => today,
    );
    const first = Portion('1:1:1', '1:1:2');
    const second = Portion('1:2:1', '1:2:2');
    const third = Portion('1:3:1', '1:3:2');
    expect(p.canExtendHifz(first, second), isTrue);
    expect(p.canExtendHifz(third, first), isFalse);
    expect(p.canExtendHifz(first, third), isFalse);
    expect(p.canExtendHifz(third, null), isFalse);
  });
  test('compact index reconstructs exact ordered word locations', () {
    final compact = QuranWords.fromCompact([
      [1, '1:1:1'],
      [1, '1:1:2'],
      [2, '1:1:3'],
    ]);
    expect(compact.pages(const Portion('1:1:1', '1:1:3')), [1, 2]);
    expect(compact.words[1].location, '1:1:2');
  });
  test('weekly buckets use Saturday calendar midnights across DST', () {
    final p = WirdPlanner(quran, now: () => DateTime(2026, 3, 14));
    final weeks = p.weeklyReviewed([
      DayLog.review('2026-03-06', [1]),
      DayLog.review('2026-03-07', [1, 2]),
    ]);
    expect(localDate(weeks[1].first), '2026-03-07');
    expect(weeks[1].first.hour, 0);
    expect(weeks[1].pages, 2);
  });
  test('review caps the target at available distinct pages', () {
    expect(
      WirdPlanner(
        quran,
        now: () => today,
      ).review(ReviewPlan([PageRange(1, 2)], 10, 5), []).pages,
      [1, 2],
    );
  });
  test('R113 wraps to unmemorized words behind the pointer and completes only after all words', () {
    final p = WirdPlanner(quran, now: () => today);
    final plan = HifzPlan([PageRange(1, 2)], HifzUnit.page, 10);
    final logs = [
      DayLog.hifz(
        '2026-11-28',
        Portion(page(2).first.location, page(2).last.location),
      ),
    ];
    expect(p.nextHifz(plan, logs)!.start, page(1).first.location);
    logs.add(
      DayLog.hifz(
        '2026-11-29',
        Portion(page(1).first.location, page(1).last.location),
      ),
    );
    expect(p.nextHifz(plan, logs), isNull);
    final partial = [
      DayLog.hifz(
        '2026-11-28',
        Portion(page(1)[3].location, page(2).last.location),
      ),
    ];
    expect(p.nextHifz(plan, partial)!.start, page(1).first.location);
  });
  test('1200 half-page logs compute recent, promotion and statistics under one second', () {
    final words = QuranWords([
      for (var page = 1; page <= 600; page++)
        for (var word = 1; word <= 120; word++)
          PlannerWord(
            page,
            '${(page - 1) ~/ 6 + 1}:${(page - 1) % 6 * 2 + (word <= 60 ? 1 : 2)}:${(word - 1) % 60 + 1}',
          ),
    ]);
    final logs = [
      for (var i = 0; i < 1200; i++)
        DayLog.hifz(
          localDate(DateTime(2020, 1, 1 + i)),
          Portion(
            words.words[i * 60].location,
            words.words[i * 60 + 59].location,
          ),
        ),
    ];
    final p = WirdPlanner(words, now: () => DateTime(2026, 11, 30));
    final plan = HifzPlan([PageRange(1, 600)], HifzUnit.half, 10);
    final watch = Stopwatch()..start();
    expect(p.recent(plan, logs), List.generate(10, (i) => 591 + i));
    expect(p.promoted(plan, logs).length, 590);
    expect(p.stats(null, plan, logs).memorizedPages, 600);
    watch.stop();
    // ignore: avoid_print
    print('WIRD_1200_LOGS_MS=${watch.elapsedMilliseconds}');
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
  test(
    'review skips gaps, wraps, follows actual end and ignores missed days',
    () {
      final p = WirdPlanner(quran, now: () => today);
      final plan = ReviewPlan([PageRange(1, 3), PageRange(48, 49)], 3, 5);
      expect(p.review(plan, []).pages, [1, 2, 3]);
      expect(
        p.review(plan, [
          DayLog.review('2026-11-28', [1, 2]),
        ]).pages,
        [3, 48, 49],
      );
      expect(
        p.review(plan, [
          DayLog.review('2026-11-29', [48, 49]),
        ]).pages,
        [1, 2, 3],
      );
      expect(
        p.review(ReviewPlan([PageRange(2, 3)], 1, 5), [
          DayLog.review('2026-11-29', [1, 2]),
        ]).pages,
        [3],
      );
    },
  );
  test(
    'real half/quarter portions select nearest ayah end by word progress',
    () {
      final p = WirdPlanner(quran, now: () => today);
      for (final n in [1, 2, 50]) {
        for (final unit in [HifzUnit.half, HifzUnit.quarter]) {
          final portion = p.nextHifz(HifzPlan([PageRange(n, n)], unit, 2), []);
          final words = page(n);
          final ends = [
            for (var i = 0; i < words.length; i++)
              if (i == words.length - 1 || words[i].ayah != words[i + 1].ayah)
                i + 1,
          ];
          final target = words.length / (unit == HifzUnit.half ? 2 : 4);
          ends.sort((a, b) {
            final d = (a - target).abs().compareTo((b - target).abs());
            return d == 0 ? a.compareTo(b) : d;
          });
          expect(portion!.end, words[ends.first - 1].location);
        }
      }
      final long = p.nextHifz(
        HifzPlan([PageRange(48, 48)], HifzUnit.quarter, 2),
        [],
      );
      expect(long!.end, page(48).last.location); // all of 2:282
    },
  );
  test(
    'crossing fixture uses real words and keeps the whole ayah; ties earlier',
    () {
      final real = page(48);
      final crossing = QuranWords([
        for (var i = 0; i < real.length; i++)
          PlannerWord(i < 20 ? 48 : 49, real[i].location),
      ]);
      final p = WirdPlanner(crossing, now: () => today);
      expect(
        p.nextHifz(HifzPlan([PageRange(48, 49)], HifzUnit.ayah, 2), [])!.end,
        real.last.location,
      );
      final tie = WirdPlanner(
        QuranWords([
          PlannerWord(1, '1:1:1'),
          PlannerWord(1, '1:2:1'),
          PlannerWord(1, '1:2:2'),
          PlannerWord(1, '1:3:1'),
        ]),
        now: () => today,
      );
      expect(
        tie.nextHifz(HifzPlan([PageRange(1, 1)], HifzUnit.half, 1), [])!.end,
        '1:1:1',
      );
    },
  );
  test(
    'completion holds today, extra extends, next day advances by actual end',
    () {
      final p = WirdPlanner(quran, now: () => today);
      final plan = HifzPlan([PageRange(1, 3)], HifzUnit.ayah, 1);
      final first = p.nextHifz(plan, [])!;
      final log = DayLog.hifz('2026-11-30', first);
      expect(p.todayHifz(plan, [log])!.end, first.end);
      final extra = p.nextHifz(plan, [log])!;
      expect(extra.start, isNot(first.start));
      final extended = log.extend(extra);
      expect(extended.portion!.start, first.start);
      expect(extended.portion!.end, extra.end);
      final tomorrow = WirdPlanner(
        quran,
        now: () => today.add(const Duration(days: 1)),
      );
      expect(tomorrow.todayHifz(plan, [extended])!.start, isNot(first.start));
      expect(
        p.nextHifz(HifzPlan([PageRange(1, 3)], HifzUnit.twoAyahs, 1), [])!.end,
        page(1).where((w) => w.ayah == '1:2').last.location,
      );
    },
  );
  test('recent grows, excludes today, promotes only when it leaves window', () {
    final p = WirdPlanner(quran, now: () => today);
    final logs = [
      for (final n in [1, 2, 3])
        DayLog.hifz(
          '2026-11-${27 + n}',
          Portion(page(n).first.location, page(n).last.location),
        ),
    ];
    final plan = HifzPlan([PageRange(1, 3)], HifzUnit.page, 1);
    expect(p.recent(plan, []), isEmpty);
    expect(p.recent(plan, logs), [2]);
    expect(p.promoted(plan, logs), [1]);
    expect(
      p
          .review(
            ReviewPlan([PageRange(48, 49)], 3, 5),
            [],
            promoted: p.promoted(plan, logs),
          )
          .pages,
      [1, 48, 49],
    );
  });
  test(
    'replacement and old correction keep latest dated endpoint; Saturday weeks',
    () {
      final p = WirdPlanner(quran, now: () => today);
      final logs = [
        DayLog.review('2026-11-28', [1]),
        DayLog.review('2026-11-29', [2]),
        DayLog.review('2026-11-28', [48]),
      ];
      expect(p.review(ReviewPlan([PageRange(1, 3)], 1, 2), logs).pages, [3]);
      final stats = p.stats(ReviewPlan([PageRange(1, 3)], 1, 2), null, logs);
      expect(stats.thisWeek, 2);
      expect(stats.weekStreak, 1);
      expect(stats.pagesReviewed, 2);
      expect(stats.reviewCycles, 0);
      expect(
        p.stats(ReviewPlan([PageRange(1, 3)], 1, 2), null, [
          DayLog.review('2026-11-28', [1, 2, 3]),
        ]).reviewCycles,
        1,
      );
    },
  );
  test('partial pages enter recent only when complete; old corrections recalculate', () {
    final p = WirdPlanner(quran, now: () => today);
    final words = page(1);
    final hifz = HifzPlan([PageRange(1, 3)], HifzUnit.quarter, 1);
    final firstEnd = words.lastIndexWhere((w) => w.ayah == '1:2');
    final first = DayLog.hifz(
      '2026-11-27',
      Portion(words.first.location, words[firstEnd].location),
    );
    final second = DayLog.hifz(
      '2026-11-28',
      Portion(words[firstEnd + 1].location, words.last.location),
    );
    expect(p.recent(hifz, [first]), isEmpty);
    expect(p.recent(hifz, [first, second]), [1]);
    final corrected = DayLog.hifz(
      '2026-11-27',
      Portion(words.first.location, words.first.location),
    );
    expect(p.recent(hifz, [first, second, corrected]), isEmpty);
    expect(
      p.nextHifz(hifz, [first, second, corrected])!.start,
      page(2).first.location,
    );
    final edited = HifzPlan([PageRange(3, 3)], HifzUnit.page, 0);
    expect(p.nextHifz(edited, [first, second])!.start, page(3).first.location);
    final stats = p.stats(null, hifz, [
      first,
      second,
      DayLog.recent('2026-11-29', true),
    ]);
    expect(stats.memorizedPages, 1);
    expect(stats.hifzPages, 3);
    expect(stats.recentDays, 1);
  });
  test('weekly streak survives current incomplete week but breaks on a missed week', () {
    final p = WirdPlanner(quran, now: () => today);
    final plan = ReviewPlan([PageRange(1, 3)], 1, 2);
    final logs = [
      for (final date in [
        '2026-11-14',
        '2026-11-15',
        '2026-11-21',
        '2026-11-22',
        '2026-11-28',
      ])
        DayLog.review(date, [1]),
    ];
    expect(p.stats(plan, null, logs).weekStreak, 2);
    expect(
      p
          .stats(plan, null, logs.where((l) => l.date != '2026-11-21').toList())
          .weekStreak,
      0,
    );
  });
  test('hifz logs never contribute to the review week streak', () {
    final planner = WirdPlanner(quran, now: () => today);
    final review = ReviewPlan([PageRange(1, 3)], 1, 2);
    final hifz = HifzPlan([PageRange(1, 2)], HifzUnit.page, 10);
    final logs = [
      DayLog.review('2026-11-28', [1]),
    ];
    final portion = Portion(page(1).first.location, page(1).last.location);
    expect(planner.stats(review, hifz, logs).weekStreak, 0);
    logs.add(DayLog.hifz('2026-11-29', portion));
    expect(planner.stats(review, hifz, logs).weekStreak, 0);
    logs.add(DayLog.review('2026-11-29', [2]));
    expect(planner.stats(review, hifz, logs).weekStreak, 1);
    logs.add(DayLog.hifz('2026-11-30', portion));
    expect(planner.stats(review, hifz, logs).weekStreak, 1);
  });
}
