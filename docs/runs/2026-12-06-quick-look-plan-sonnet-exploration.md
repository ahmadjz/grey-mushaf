# Sonnet high exploration — quick-look plan
Same findings as the writer on Q1–Q6 (closed kinds at 4 layers; old apps skip + advance cursor at sync.dart:515-520; window at wird_planner.dart:162-185 hardwired to review/promoted; stats filter by exact kind; wird_screen.dart:329 binary label; _logs dedupe on kind:date at wird_planner.dart:131; SQLite v6 rebuild needed, FK + foreign_keys ON; PB select migration + hook; second replay flag resetting cursor_plan + cursor_dayLog).
Raised for owner: rollout order, required-update or not, kind name, start/restart behaviour, one log per day.
