# Reconciliation — quick-look plan (Opus)
- No factual disagreement. Writer said no owner decisions; Sonnet listed five.
- Highest-impact shared assumption (old apps skip + advance cursor) verified: app/lib/sync.dart:257-270 returns null for !validWird; :513-518 advances cursor regardless; :442-447 existing flag resets cursor_plan only. sync.dart/wird_data.dart identical between 5d3046c (1.0.1) and 464c4a6 (1.0.2).
- Sonnet's items resolved as Claude defaults (R139–R143 block): server deploys first (technical, owner can't see); optional update (old apps don't break/lose data); kind name 'quick', reuse review field names; start/restart and correction as مراجعة; one log per day per kind.
- Remaining uncertainty: v6 table rebuild with foreign_keys ON — must be proven by a populated-v5 upgrade test.
