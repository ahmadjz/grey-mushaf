import 'package:flutter_test/flutter_test.dart';
import 'package:greymushaf/wird_planner.dart';

void main() {
  final planner = WirdPlanner(
    QuranWords([for (var p = 1; p <= 30; p++) PlannerWord(p, '1:$p:1')]),
    now: () => DateTime(2026, 12, 6),
  );
  test(
    'quick window wraps only its own ranges and uses corrected daily logs',
    () {
      final plan = ReviewPlan([PageRange(10, 14), PageRange(20, 21)], 3, 3);
      expect(planner.quick(plan, []).pages, [10, 11, 12]);
      final logs = [
        DayLog.review('2026-12-05', [20]),
        DayLog.quick('2026-12-05', [10, 11]),
        DayLog.quick('2026-12-05', [10, 11, 12, 13, 14, 20]),
      ];
      expect(planner.quick(plan, logs).pages, [21, 10, 11]);
      expect(planner.review(plan, logs, promoted: [30]).pages, [21, 30, 10]);
      logs.add(DayLog.quick('2026-12-07', [12]));
      expect(planner.quick(plan, logs).pages, [21, 10, 11]);
    },
  );
  test('quick start timestamp and corrections behave like review', () {
    final plan = ReviewPlan(
      [PageRange(10, 14)],
      2,
      3,
      start: 13,
      startDate: '2026-12-06',
      startAt: 100,
    );
    final logs = [
      DayLog.quick('2026-12-05', [14], at: 200),
      DayLog.quick('2026-12-06', [10], at: 99),
    ];
    expect(planner.quick(plan, logs).pages, [13, 14]);
    logs.add(DayLog.quick('2026-12-06', [13, 14], at: 101));
    expect(planner.quick(plan, logs).pages, [10, 11]);
  });
  test(
    'quick weekly count is separate from all review and memorization figures',
    () {
      final plan = ReviewPlan([PageRange(10, 14)], 2, 1);
      final review = [
        DayLog.review('2026-12-06', [10, 11, 12, 13, 14]),
      ];
      final logs = [
        ...review,
        DayLog.quick('2026-12-05', [10]),
        DayLog.quick('2026-12-06', [10, 11]),
        DayLog.quick('2026-12-06', [10]),
        DayLog.quick('2026-12-07', [14]),
      ];
      final before = planner.stats(plan, null, review),
          after = planner.stats(plan, null, logs);
      expect(after.quickThisWeek, 2);
      expect(
        [
          after.thisWeek,
          after.weekStreak,
          after.pagesReviewed,
          after.reviewCycles,
          after.memorizedPages,
          after.hifzThisWeek,
          after.recentDays,
        ],
        [
          before.thisWeek,
          before.weekStreak,
          before.pagesReviewed,
          before.reviewCycles,
          before.memorizedPages,
          before.hifzThisWeek,
          before.recentDays,
        ],
      );
      expect(
        planner.weeklyReviewed(logs).map((w) => w.pages),
        planner.weeklyReviewed(review).map((w) => w.pages),
      );
    },
  );
}
