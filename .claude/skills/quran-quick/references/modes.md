# Modes: who does each step

Policy v5 2026-12-03, the project version of the Cellusys `modes-portable.md`. Astra appears only in
codex-only (pre-check and reviewer); the other modes keep a fresh Sol medium thread wherever the
Cellusys table names Astra. Assume Claude Max whatever account is logged in. The ChatGPT bucket is
shared, so Codex use is deliberate. The owner picks the mode; the skill never measures quota or switches
mode. If `codex-bridge` is not connected or a Codex call fails on quota, stop and tell the owner.

## Picking the mode

| Flag | Mode | Spirit |
|---|---|---|
| none (also `--default`, legacy `--normal`) | **default** | Claude leads and writes; Codex is the independent second opinion |
| `--balanced` | **balanced** | Claude leads; Codex writes routine work |
| `--low-claude` | **low-claude** | Codex does the heavy work; Claude keeps rulings, gates and the finish |
| `--codex-only` | **codex-only** | Codex quota resets soon: Codex does everything it can, Claude keeps the rulings, one closing gate and the finish |

A resumed run log keeps its recorded mode unless a flag overrides it. Every report header starts with
`mode <default|balanced|low-claude|codex-only> · route <routine|sensitive> (<why>) · writer <model effort> · reviewers <model effort, ...>`,
and in codex-only adds `· gate <model effort> <base-sha>..<reviewed-sha>`.

## Effort caps (every mode, every role)

- Opus: low or medium only. Fable: medium only, and only as a review finder.
- Sol: medium only, except **high as the codex-only writer** (its own `writer-sol-high` thread).
- Astra: medium only, codex-only pre-check and reviewer; it never writes. Sonnet: medium or high.
- Never `xhigh` or `max` on any model, never `ultra` on Codex. A Codex thread keeps the effort it was
  opened with; a role that needs another effort gets its own thread.

## Roles by mode and route

The **Sensitive** list in `SKILL.md` Setup decides the route in every mode.

| Step | default | balanced | low-claude | codex-only |
|---|---|---|---|---|
| Investigate, plan, rule | Opus medium (the session) | Opus medium (the session) | Sol on the writer thread (+ Sonnet high dual exploration when its triggers hold); Opus medium rules and reconciles | Sol high on the writer thread, no dual exploration; Opus medium asks the owner's rulings, and on sensitive also rules the plan |
| Blind pre-check before code | Sol medium, fresh thread | sensitive: Sol medium, fresh thread; routine: skipped | open-items reply on the writer thread only | Astra medium, `reviewer-astra` thread, never the writer's |
| Writer, routine | Opus medium (the session) | Sol medium | Sol medium | Sol high |
| Writer, sensitive | Opus medium (the session) | Opus medium (the session) | Sol medium | Sol high |
| Review, routine | Fable medium + Sol medium (fresh) | Sonnet high | Sonnet high | Astra medium + a second Sol medium reviewer thread, cross-verified (below) |
| Review, sensitive | Fable medium + Sol medium (fresh), then the Opus medium full check | Sol medium (fresh) + Sonnet high, then the Opus medium full check | Sonnet high, then the Opus medium full check | Astra medium + a second Sol medium reviewer thread, cross-verified (below) |
| Review fixes | the writer | the writer | the writer (Sol thread first) | the writer (Sol high thread) |
| Closing gate | - | - | - | routine: Sonnet high; sensitive: Opus medium full check |
| Live proof (emulator, device, VPS) | the writer | the writer | the writer | the writer; VPS only after the gate |
| Docs, commit docs, push, report | Claude | Claude | Claude | Claude |

`--writer sonnet` (default, balanced or low-claude) makes Sonnet high the writer; any Sonnet reviewer is
then replaced by a fresh Sol medium reviewer. codex-only ignores it, and the report says
`--writer sonnet ignored (codex-only)`. `--writer sol` (default or balanced) makes Sol the writer at medium; any Sol reviewer is then replaced by Sonnet high. Opus never writes in low-claude or
codex-only except a trivial patch of five lines or fewer, logged as `Claude patched: <file:line> - <reason>`.

## Rules that hold in every mode

- **Pre-check skips.** A skill may keep its own documented skip rule for a small, clear, low-risk fix (known cause at `file:line`, nothing on the sensitive list); every other default pre-check runs.
- **Local commits** follow each skill's steps (a Codex writer may commit locally); push, MR and the report stay with Claude.
- **Other vendor reviews.** At least one reviewer is from the other vendor than the writer, and no
  reviewer runs in the writer's thread or context. Fable reviewing Opus is a different model, never the
  cross-vendor reviewer.
- **Every finding is verified** against the code by Claude before it counts, whatever model found it.
  Never act on a Fable finding unread. codex-only suspends this and the rule above until the closing
  gate (below).
- **Reviews read the affected code, not only the diff.** Start from the diff, then read the callers and
  callees of every changed symbol, the module's existing patterns and invariants the change must
  follow, and the tests covering it. Stop at unrelated modules.
- **Astra never writes code.** Sol is the only Codex writer.
- Codex calls follow the thread registry, rotation and worker-rules setup in `SKILL.md`.

## codex-only: the exceptions and the gate

codex-only relaxes these **for the reviews before the closing gate only**:

1. the other-vendor rule (Astra reviews Sol);
2. the second finder is Sol, the writer's model, on its own reviewer thread, never the writer's;
3. Claude verifying every finding: instead **Astra verifies the Sol reviewer's findings and the Sol
   reviewer verifies Astra's**, each on its own reviewer thread. Agreed findings go to the writer. A
   finding the verifier rejects is **kept as disputed** and carried to the gate, never dropped.

The **closing gate** restores the other-vendor rule and Claude verifying every finding. It is one closing review phase, not one call:

- Scope: cumulative `<base-sha>..HEAD` (the implementation and every fix commit), plus uncommitted and
  untracked files the run created, plus the run log. The base is the Step 0 sha, minus files already
  dirty then. A resumed run keeps its original base.
- Reviewer: Sonnet high (routine) or the session as Opus medium full check (sensitive), reading the
  affected code, re-checking every disputed finding and every agreed finding the writer said it fixed.
- Gate findings are verified by Claude, fixed by the writer, then the gate re-reads the fixed lines
  only. It closes when nothing open is left.
- It sits at Step 8, before the run log commit and the push. Any change after the gate closed reopens
  it for the new lines; recording the gate in the run log does not.
- The VPS is remote: before the gate closes the writer proves locally only and changes nothing on the
  VPS, even when the task names it; a proof that needs the VPS change is `pending gate`. After the gate
  closes the writer applies the VPS change from the gated sha and runs those proofs, still before the
  push; a VPS step that edits repo files reopens the gate for those lines.
- The report and run log record `gate <model effort> <base-sha>..<reviewed-sha>`, plus
  `dirty <{ git diff HEAD; git ls-files -o --exclude-standard -z | xargs -0 -r cat; } | sha256sum | cut -c1-12>` and the untracked file list when the gate read
  uncommitted work, and the disputed findings with their outcomes.
- If Codex is unavailable or out of quota at any step, stop and tell the owner; no Sonnet or Opus
  fallback.

## How to launch each model

- Opus writer, investigator, full check or gate: the skill session itself (start it on Opus at medium).
- Fable finder: `Agent` with `subagent_type: code-reviewer`, `model: fable`, `run_in_background: true`,
  report only, the review brief plus "think hard".
- Sonnet reviewer, writer or gate: `Agent` with `model: sonnet` and "think hard" for high.
- Sol: `mcp__codex-bridge__codex` / `codex-reply`, model `gpt-6.1-sol`, effort in
  `config.model_reasoning_effort`.
- Astra (codex-only only): same bridge, model `gpt-6-astra` (never `gpt-6.1-astra`), effort medium.
