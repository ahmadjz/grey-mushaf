# Mutashabihat dataset — analysis (feature 1 of 2)

## Ask (verbatim, condensed thread)

> now for the words that we highlight there is some famous أخطاء شائعة which is duplicates in multiple
> places either on word or on ayah. is there some source we can gather those and include them in our app
> … if such a thing not available how would we build it …
> I think building our own this way doesn't really help because it needs to come from real memorizer …
> lookup for sites and books which we can extract information from it and convert it into our own
> dataset (maybe make this open source on gh also) … an ongoing thing …
> I want my own github list … I'm thinking of making this as an api … download it at first run and each
> time you compare version …
> we're not going to use qul exactly as is … this is a general knowledge so we're only going to benefit
> from it … find a better way to organize the dataset and fields … to build our own one.

Scope: our own dataset repo (schema, validator, seed entries, README with references), and publishing
it on the VPS with a version so the app can fetch it. Excluded: the app page and download (feature 2,
`2026-12-10-mutashabihat-page-analysis.md`); book extraction runs (ongoing, later, per R175).

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `3238e3208230bc6204d590d1a04bcfda1a159c8b`
  (rulings commits 4ea1dc3, e87c0ef, e5d2991, f8591e5 on top; ledger only).
- Dirty, not ours, exclude: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`,
  `.claude/skills/quran-quick/references/analyse.md` (untracked), `pic/` (owner screenshots, untracked).
- New repo: owner's GitHub (account per memory `gh-personal-account`), name not chosen; suggest
  `quran-mutashabihat`.

## Analysts

- Claude (Opus medium, session): own trace + prototypes.
- Astra medium · `01a25f8c-41f5-7192-8fc2-e4830af92509` (feature + gestures; returned before Claude's
  trace finished, so Claude's pass was not fully blind; Claude re-checked its claims).
- Sol medium · `01a25fae-4dde-7f42-90db-b5a3cad2d2ec` (QUL dataset validation).

## Verified findings

- Word text with stable locations exists: `imlaei.db.zip` / `imlaei-simple.db.zip` table
  `words(id, location 's:a:w', surah, ayah, word, text)`, 83,668 rows, identical ids/locations to
  `qpc-v4.db.zip`; app keys are `qul-v4-hafs:<location>` (`app/lib/reveal_store.dart:18`,
  `app/lib/main.dart:1370`). Some cells hold two tokens (`يا ايها`, `يا ابانا`, 367 cells) — ranges
  must count app cells, never whitespace tokens.
- Waqar144/Quran_Mutashabihat_Data (CC0, pushed 2026-11-14): `mutashabihat_data.json`, dict juz →
  `[{src:{ayah: 0-based global index | [..]}, muts:[{ayah}], ctx?}]`, 1,348 records, ayah-level only.
  Covers 16:84→16:89, 16:127↔27:70, 16:111↔2:281/3:161/39:70. Misses 12:11↔12:12, 16:89↔16:102,
  most Anfal يا أيها pairs.
- QUL (owner's `qul.zip`, gitignored): phrase list `phrases.json`/`phrase_verses.json` — 814 phrases,
  2,232 ayahs, ranges 1-based inclusive app cells, aligned except a few off-by-one spans (phrase 50 at
  29:17, 46:5; phrase 4970 at 48:10); stale count fields. Has 16:127↔27:70 (phrase 15528). Similar-ayah
  table: 3,552 links, ~64% identical refrains or ≤3-word matches — candidates only.
- Licence of QUL: "not yet confirmed". Per R177 neither source is copied; both are references.
- Family example (R178), counted in imlaei-simple: ما كسبت 7 (2:134 2:141 2:281 2:286 3:25 3:161
  14:51), بما كسبت 7, بما عملوا 7, ما عملوا 6, ما كسبوا 5, بما كسبوا 5, مما كسبوا 4, ما كسبتم 3,
  ما عملت 3 (3:30 16:111 39:70), مما عملوا 2, مما عملت 1, بما عملتم 1.
- Prototype "fill the blank" (same neighbours, different word) found every owner pair except Anfal
  (multi-token cell); dropped from the app by R174, may still help an agent find candidates.

Rejected/disputed: Sol's "16:96/97 has no differing word" is right but beside the point; the owner
meant families across the Quran (R178).

## Rulings

R172–R178 in `docs/rulings.md` (R172 page via long-press on a black word; R173 nothing saved; R174
sourced entries only, whole ayah, differing words highlighted, no all-occurrences list, easiest UX for
the scholar; R175 our own growing open dataset; R176 server download with version + bundled copy;
R177 own repo, own format, others are references; R178 families, not only pairs).

Claude defaults: entry indexing = app cells, 1-based inclusive, ayah-number cells excluded; every
entry carries ≥1 source and a review status, and only `verified` entries ship; dataset JSON has a
`version` (integer, bumped on publish) and a `schema` number; the VPS serves it as a static file beside
the tutorials pattern (R171) with a small `version.json`.

## Plan sketch

1. New public repo: `README` (what it is, credits Waqar144 + QUL + books as references), `LICENSE`
   (suggest CC0 or CC-BY; owner can choose later), `schema.json`, `data/*.json` split by surah,
   `tools/validate` (checks every range against the word table — the table itself stays out of the repo).
2. Entry shape (draft):
   `{id, kind: pair|family|continuation, members:[{ayah:"16:127", ranges:[[9,14]], diff:[[10,10]]}],
   note?, sources:[{type: book|list|owner, ref}], status: candidate|verified}`.
   No separate surah field: the surah is the first part of the ayah key (`16:127` → 16), so it
   can never disagree with it; the build step adds a surah → entries index for the filters.
3. Seed with entries rebuilt and checked by hand/agent: the owner's examples (Yusuf 11/12, Nahl
   84/89, 89/102, 127↔27:70, the كسبت/عملت family, Anfal يا أيها), plus Waqar/QUL pairs whose ranges
   and differing words are derived and validated.
4. Build step emits one `mutashabihat.json` + `version.json`; deploy to the VPS public path.

Route: **routine** — no auth, no synced user data, no local schema migration (SKILL.md Setup
sensitive list). Risk to watch: a wrong range highlights the wrong word; the validator gates it.

Size: new repo (5–8 files) + one VPS static path; unknown seed size.

Acceptance proofs: validator passes on every shipped entry; owner examples present with correct
differing words; JSON downloadable from the VPS URL with a version; README credits sources.

## Delivery

Mode: codex-only (owner, 2026-12-10). Next: new session, before feature 2.
Prompt: `/quran-quick --codex-only --from-analysis docs/runs/2026-12-10-mutashabihat-dataset-analysis.md mutashabihat dataset repo + VPS publish`
