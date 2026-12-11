# Milak al-Ta'wil full book (Shamela 1419) — 2026-12-11

Seven parallel batches over Shamela pages 1–513 (two volumes): Astra (gpt-6-astra) extracted, Sol (gpt-5.6-sol) independently checked each; Sol corrected one omission in b6 (50:39) and three entries in b7 (Tur, Muzammil, Nas ranges/diffs), all other batches passed unchanged. Merged on top of release 4 (Burhan): 135 new milak entries added; the milak source appended to 258 existing entries the book compares with exactly the same ayah set, 34 of them burhan entries that matched a new milak group (the milak entry was folded in instead of added). No cross-batch duplicates. Released as dataset version 5 (701 entries, dataset commit f8883a3).

---

# Milak al-Tawil — b1 — 2026-12-11

Reviewed Shamela 1419 page IDs 1–33 in full, plus only the continuation of Baqarah discussion 12 at the beginning of page 34, stopping before discussion 13. Pages 1–4 are title/introduction material. All source locators were checked against raw HTML titles for volume and JSONL printed pagination. This range is volume 1; the numbered discussions occupy printed pages 11–40. No source book text or word database was copied into the repository.

## Counts

- 16 numbered discussions found: 4 in Fatihah (the first is implicit before the explicit second heading), and 12 in Baqarah (the first is likewise implicit).
- 35 primary questions within those discussions: 7 in Fatihah and 28 in Baqarah. Explanatory objections and answers within a question are not counted again.
- 15 new verified entries, with 80 member records: 5 entries in `data/001.json`, 10 in `data/002.json`. Every new entry has a sourced diff on at least one member.
- 5 corroboration records covering 5 unchanged existing Durra entries, written to `corr-b1.json`.
- 1 skipped primary question (Fatihah discussion 3), listed below. No unresolved ayah identification remains.
- The 34 eligible primary questions map to 20 distinct groups (15 new and 5 corroborations), after consolidating 14 questions with the same compared places.
- All 295 pre-existing entries remain equal to their HEAD JSON objects. Final working copy: 310 entries. No exact ayah-set duplicate of a pre-existing entry was added.

## Complete discussion inventory

| Chapter / item | Primary questions | Shamela pages | Disposition |
| --- | ---: | --- | --- |
| Fatihah 1 | 4 | 5–9 | Q1: praise-order; Q2–3: praise-openings; Q4: praise-conclusions |
| Fatihah 2 | 1 | 9–13 | attribute-case |
| Fatihah 3 | 1 | 13–14 | Skipped: a question about the internal placement of the mercy attributes |
| Fatihah 4 | 1 | 14–15 | king-and-owner; the final follow-up adds 1:2 to the initial three ayahs |
| Baqarah 1 | 1 | 16–18 | opening-letters |
| Baqarah 2 | 1 | 18 | guidance-recipients |
| Baqarah 3 | 1 | 18–19 | perception-knowledge |
| Baqarah 4 | 1 | 19–20 | returning-understanding |
| Baqarah 5 | 4 | 20–22 | Q1: challenge-preposition; Q2–4: challenge-surahs-witnesses |
| Baqarah 6 | 2 | 22–24 | Both corroborate durra-baqarah-adam-eating |
| Baqarah 7 | 1 | 24 | descent-enmity |
| Baqarah 8 | 2 | 24–26 | Both consolidated into following-guidance |
| Baqarah 9 | 1 | 26 | patience-prayer |
| Baqarah 10 | 1 | 26–27 | Corroborates durra-baqarah-intercession-ransom |
| Baqarah 11 | 3 | 27–29 | Q1–2: rescue-killing; Q3 corroborates durra-baqarah-slaughter-conjunction |
| Baqarah 12 | 10 | 30–34 | Q1–6 corroborate durra-baqarah-village-commands; Q7–10 corroborate durra-baqarah-changed-command |

## Every skip

| Item | Locator | Reason |
| --- | --- | --- |
| Fatihah 3 | vol. 1, pp. 19-20, item 3; Shamela 1419 page 13-14 | Explains why the mercy attributes intervene between the descriptions of lordship and the Day of Judgment in one Fatihah passage. The citation of 28:70 illustrates a combined reference to both worlds; 9:43 and the Judgment scenes support the explanation. The author does not set up a second verbally similar passage to compare. |

The single-verse grammatical objections appended to Baqarah 4 explain the metaphor and parsing of 2:171; they are part of its answer, not additional comparison items. Likewise, the opening-letters discussion expressly excludes separate questions about the number and length of letter sequences from the book's scope.

## Entries added

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-fatihah-praise-order` | vol. 1, pp. 11-15, item 1; Shamela 1419 page 5-9 | 1:2, 6:1, 18:1, 34:1, 35:1, 45:36 | yes |
| `milak-fatihah-praise-openings` | vol. 1, pp. 11-15, item 1; Shamela 1419 page 5-9 | 1:2, 6:1, 18:1, 34:1, 35:1 | yes |
| `milak-fatihah-praise-conclusions` | vol. 1, pp. 11-15, item 1; Shamela 1419 page 5-9 | 1:2, 6:1, 6:45, 10:10, 18:1, 34:1, 35:1, 37:182, 39:75 | yes |
| `milak-fatihah-attribute-case` | vol. 1, pp. 15-19, item 2; Shamela 1419 page 9-13 | 1:2, 1:3, 1:4, 2:177, 4:162 | yes |
| `milak-fatihah-king-and-owner` | vol. 1, pp. 20-21, item 4; Shamela 1419 page 14-15 | 1:2, 1:4, 3:26, 114:2 | yes |
| `milak-baqarah-opening-letters` | vol. 1, pp. 22-24, item 1; Shamela 1419 page 16-18 | 2:1, 3:1, 7:1, 10:1, 11:1, 12:1, 13:1, 14:1, 15:1, 19:1, 20:1, 26:1, 27:1, 28:1, 29:1, 30:1, 31:1, 32:1, 36:1, 38:1, 40:1, 41:1, 42:1, 42:2, 43:1, 44:1, 45:1, 46:1, 50:1, 68:1 | yes |
| `milak-baqarah-guidance-recipients` | vol. 1, p. 24, item 2; Shamela 1419 page 18 | 2:2, 3:4 | yes |
| `milak-baqarah-perception-knowledge` | vol. 1, pp. 24-25, item 3; Shamela 1419 page 18-19 | 2:9, 2:12, 2:13 | yes |
| `milak-baqarah-returning-understanding` | vol. 1, pp. 25-26, item 4; Shamela 1419 page 19-20 | 2:18, 2:171 | yes |
| `milak-baqarah-challenge-preposition` | vol. 1, pp. 26-27, item 5; Shamela 1419 page 20-21 | 2:23, 10:38 | yes |
| `milak-baqarah-challenge-surahs-witnesses` | vol. 1, pp. 26-28, item 5; Shamela 1419 page 20-22 | 2:23, 10:38, 11:13 | yes |
| `milak-baqarah-descent-enmity` | vol. 1, p. 30, item 7; Shamela 1419 page 24 | 2:38, 7:24, 20:123 | yes |
| `milak-baqarah-following-guidance` | vol. 1, pp. 30-32, item 8; Shamela 1419 page 24-26 | 2:38, 20:123 | yes |
| `milak-baqarah-patience-prayer` | vol. 1, p. 32, item 9; Shamela 1419 page 26 | 2:45, 2:153 | yes |
| `milak-baqarah-rescue-killing` | vol. 1, pp. 33-34, item 11; Shamela 1419 page 27-28 | 2:49, 7:141 | yes |

## Corroborations (existing entries unchanged)

Diff values below describe the existing entry; no highlights or source objects were changed in those entries.

| Entry id | Milak locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-baqarah-adam-eating` | vol. 1, pp. 28-30, item 6; Shamela 1419 page 22-24 | 2:35, 7:19 | yes |
| `durra-baqarah-intercession-ransom` | vol. 1, pp. 32-33, item 10; Shamela 1419 page 26-27 | 2:48, 2:123 | yes |
| `durra-baqarah-slaughter-conjunction` | vol. 1, pp. 33-35, item 11; Shamela 1419 page 27-29 | 2:49, 14:6 | yes |
| `durra-baqarah-village-commands` | vol. 1, pp. 36-38, item 12; Shamela 1419 page 30-32 | 2:58, 7:161 | yes |
| `durra-baqarah-changed-command` | vol. 1, pp. 36-40, item 12; Shamela 1419 page 30-34 | 2:59, 7:162 | yes |

## Judgment calls

- Fatihah 1 contains three different memberships: the five praise openings plus Jathiyah for word order; the five openings for their differing descriptions; and those five openings plus the four explicitly cited concluding praises. Q2 and Q3 share the same five places and are combined. Q4's example of closing praise in Saffat is 37:182; 37:181 supplies its preceding context, not another praise member. The analogy with 40:16 explains word order and is not an additional comparison member.
- Fatihah 2 is an explicit comparison of syntactic agreement versus detached attributes, so it is included even though it is not a long repeated phrase. The named adjective heads receive diffs for the case contrast, following the Durra grammatical-case precedent. The citations from Ghafir and Najm in the answer are supporting grammatical analogies and are excluded.
- Fatihah 4 initially names three places but its final objection and answer explicitly compare a fourth, 1:2, and conclude by referring to four ayahs. That fourth member is retained. The quotation of 114:1 explains 114:2 and does not create a fifth member. King/owner cells use Hafs, even where the author discusses other readings.
- Baqarah 1 expressly asks about the assignment of letters in every letter-prefaced surah. Membership therefore includes all 29 surahs, not an arbitrary single occurrence of a repeated letter sequence. Shura supplies two ayah members (42:1 and 42:2). Diffs are limited to the letter forms the author actually names; the unenumerated forms in 20:1, 26:1, 28:1, 36:1 and 38:1 have no diff. These are sourced category members, not automated similarity matches.
- Baqarah 2's quotation crosses 3:3–4, but the compared guidance phrase is wholly in 3:4. The preceding mention of the Torah and Gospel identifies its context.
- Baqarah 3 misquotes the second passage with the fools noun. Its ordering, explicit reference to two earlier perception denials, and ensuing argument about corruption settle the intended passage as 2:12, alongside 2:9 and 2:13. No editorial correction is needed to identify it.
- Baqarah 4 compares the shared descriptions and conclusions in 2:18 and 2:171. The preceding 2:17 and the explanatory 25:44 are context, not members.
- Baqarah 5 Q1 compares 2:23 with 10:38; Q2–4 compare both with 11:13. These distinct memberships remain separate under the partial-overlap rule. The added preposition receives a cell only where present. The repeated preposition in 2:23 was resolved within the compared phrase, not by guessing a position.
- Baqarah 7 compares 2:38, 7:24 and 20:123. The earlier 2:36 explains why the enmity clause need not recur and is not added as a fourth comparison member. Baqarah 8's other examples of following are linguistic illustrations, not members.
- Baqarah 11 Q1–2 compare 2:49 and 7:141; Q3 compares 2:49 and 14:6 and is already represented by Durra. These were not merged into a three-member group, which would obscure the exact corroboration. The discussion of reading forms is mapped to the supplied Hafs text.
- Baqarah 12 has ten questions in its opening list, despite later answer-number slips. Q1–6 concern 2:58 / 7:161; Q7–10 concern 2:59 / 7:162. Its final paragraph on page 34 completes the explanation of the last contrast. Later Baqarah discussions on that page were not imported. The supporting citations of 2:57 and 7:163 explain progression from wrongdoing to transgression and do not enlarge either main pair.
- All cell numbers were derived with `tools.dataset.read_words` from the supplied Imlaei database using exact contiguous phrase matches. Every new range and diff was decoded and inspected; source IDs, diff evidence, lowest-surah placement and exact-set duplicate checks were verified. New entries are ordered by lowest member ayah within the appended Milak block; pre-existing order and entry objects are preserved.

## Validation

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 310 entries against private word table**.
- Initial pytest run: 27 passed, with the sole failure caused by the fixture looking for the database relative to the sibling Quran checkout.
- Rerun of `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/` with a temporary pytest plugin selected through `PYTEST_ADDOPTS`: **28 passed**. The plugin changed only the in-memory test module's `WORDS` path to the supplied database and was removed afterward. No tracked tests were edited.
- All 295 existing entries were compared as complete JSON objects against HEAD and are unchanged. Only `data/001.json` and `data/002.json` are dataset changes; the report and corroboration file are outside the worktree as requested.
- No build, publication, commit or push was performed.

## Independent check

I independently read `README.md`, `schema.json`, `tools/dataset.py`, R186–R187, the accepted Durra review standard, every raw Milak page ID 1–33, and page 34 only to verify the cited completion of Baqarah item 12. I decoded every proposed member range and diff with `tools.dataset.read_words` against the supplied Imlaei database. I also compared every pre-existing entry object with `HEAD`: all 295 are byte-for-byte-equivalent as parsed JSON objects, with no changed or removed existing entry.

### New entries

| Entry | Independent result |
| --- | --- |
| `milak-fatihah-praise-order` | OK — item 1 Q1 compares the five `الحمد لله` openings with 45:36 `فلله الحمد`; ranges and order diffs are exact. |
| `milak-fatihah-praise-openings` | OK — item 1 Q2–3 compare exactly the five named openings; each range contains the opening praise and its expressly named description, and only those descriptions are highlighted. |
| `milak-fatihah-praise-conclusions` | OK — item 1 Q4 contrasts the same five openings with the four expressly quoted concluding praises at 6:45, 10:10, 37:182 and 39:75; 37:181 is context, not a member. |
| `milak-fatihah-attribute-case` | OK — item 2 compares the four agreeing Fatihah attributes with the four detached attributes in 2:177 and 4:162. The highlighted whole cells are exactly the named adjective heads, consistent with the accepted Durra case-difference precedent. |
| `milak-fatihah-king-and-owner` | OK — item 4 initially names 1:4, 3:26 and 114:2, then expressly extends the comparison to 1:2 and concludes with four ayahs. Only the named king/owner cells are highlighted; 1:2 is retained without a diff. |
| `milak-baqarah-opening-letters` | OK — item 1 expressly covers every letter-prefaced surah. All 29 surahs are present, with Shura represented by 42:1 and 42:2; only the letter forms the author actually names as contrasts are highlighted. |
| `milak-baqarah-guidance-recipients` | OK — item 2 compares exactly 2:2 and 3:4; the range in 3:4 is the quoted guidance phrase, while 3:3 is only preceding context. |
| `milak-baqarah-perception-knowledge` | OK — item 3 compares the two earlier perception denials at 2:9 and 2:12 with knowledge at 2:13. The corrupt second quotation is pinned to 2:12 by its order and the answer's discussion of فساد; only the verbs are highlighted. |
| `milak-baqarah-returning-understanding` | OK — item 4 compares exactly 2:18 and 2:171; the shared description and differing final verbs are correctly ranged and highlighted. The later grammatical discussion is explanatory only. |
| `milak-baqarah-challenge-preposition` | OK — item 5 Q1 compares exactly 2:23 and 10:38 and explicitly names the added `من`; the diff is present only at its actual 2:23 cell. |
| `milak-baqarah-challenge-surahs-witnesses` | OK — item 5 Q2–4 compare 2:23, 10:38 and 11:13. The one/ten-surah, `مفتريات`, and witnesses/helpers cells are the only highlights; the separate `من` question is not duplicated here. |
| `milak-baqarah-descent-enmity` | OK — item 7 compares exactly 2:38, 7:24 and 20:123. The named enmity clause is highlighted only where present; 2:36 is explanatory context. |
| `milak-baqarah-following-guidance` | OK — item 8's two questions concern the same 2:38 / 20:123 pair; ranges reproduce `فمن تبع/اتبع هداي`, and only the named verb forms are highlighted. |
| `milak-baqarah-patience-prayer` | OK — item 9 compares exactly 2:45 and 2:153; the author expressly asks about the two different continuations, which are exactly the highlighted cells. |
| `milak-baqarah-rescue-killing` | OK — item 11 Q1–2 compare exactly 2:49 and 7:141; ranges cover the common clause and diffs are limited to the expressly contrasted rescue and killing verbs. Q3 is correctly kept separate as a corroboration. |

All 15 source objects use source ID `milak` and the required reference text exactly. Their printed pages, Shamela page IDs, item numbers, lowest-surah files, range cells, and diff evidence all check out. None has the exact ayah set of a pre-existing entry, so none was moved to the corroboration file. No dataset correction was required.

### Corroborations

All five claims in `corr-b1.json` were retained unchanged:

- `durra-baqarah-adam-eating`: OK — Milak item 6 compares exactly 2:35 / 7:19; locator pp. 28–30, Shamela 22–24.
- `durra-baqarah-intercession-ransom`: OK — item 10 compares exactly 2:48 / 2:123; locator pp. 32–33, Shamela 26–27.
- `durra-baqarah-slaughter-conjunction`: OK — item 11 Q3 compares exactly 2:49 / 14:6; locator pp. 33–35, Shamela 27–29.
- `durra-baqarah-village-commands`: OK — item 12 Q1–6 compare exactly 2:58 / 7:161; locator pp. 36–38, Shamela 30–32.
- `durra-baqarah-changed-command`: OK — item 12 Q7–10 compare exactly 2:59 / 7:162; locator pp. 36–40, Shamela 30–34.

No corroboration was removed or added.

### Missed-item scan and final counts

No eligible numbered item or primary comparison was missed in page IDs 1–33. Fatihah item 3 is correctly skipped because it asks about internal ordering in one passage and uses other verses only as explanatory support. Baqarah item 13 starts on page ID 34 and is outside this batch. The preface on page IDs 1–4 contains no numbered comparison item.

Final disposition: 15 new verified entries (5 in `data/001.json`, 10 appended to `data/002.json`), 80 new member records, 5 retained corroboration records, 0 corrected entries, 0 removed entries, and 0 missed entries added. The repository has 310 entries total: 295 unchanged pre-existing entries plus the 15 additions.

Independent validation results:

- Dataset validation: **Validated 310 entries against private word table**.
- The literal pytest command produced the documented sibling-checkout path failure only: **27 passed, 1 failed**.
- The same command with a temporary pytest plugin redirecting only the in-memory `WORDS` path to the supplied database: **28 passed**. The plugin was removed; no tracked test was edited.
- Final worktree changes remain only `data/001.json` (new) and additions to `data/002.json`. No build, publication, commit or push was performed.


---

# Milak al-Tawil — b2 — 2026-12-11

Reviewed every numbered discussion beginning on Shamela 1419 pages 34–90: Baqarah items 13–40 and Al Imran items 1–18. The continuation at the top of page 34 belongs to the preceding worker; the last owned discussion ends on page 90. No discussion from the next chapter was imported. All 57 owned pages were read, including the answers and subsidiary questions.

## Counts

- 46 numbered discussions found: 28 Baqarah and 18 Al Imran.
- 45 eligible groups: 21 added entries and 24 exact-set corroborations.
- 1 numbered discussion skipped, listed below. No unresolved ayah identification was skipped.
- 21 new verified entries: 17 pairs and 4 families, containing 48 member records. Twenty entries have book-evidenced diffs; one has none.
- Additions are confined to `data/002.json` (11 entries) and `data/003.json` (10 entries), in discussion order after the existing entries.
- All 295 pre-existing entries are unchanged. Final working-copy total: 316 entries.
- `corr-b2.json` contains 24 objects, each naming an unchanged existing entry and its Milak locator.

Counts use numbered discussions as items. Multiple questions concerning the same set of places are combined; explanatory grammar is not counted as another group.

## Source and coordinates

Every new entry uses the exact requested edition reference and source ID `milak`. Raw HTML titles were checked across every cited span and identify volume 1. Printed pages are 40–96; locators retain both printed pagination and Shamela page IDs. Sources cover each discussion through its answer, even when the next heading shares its last page.

Every new range and diff was derived by exact phrase matching against the cell maps returned by `tools.dataset.read_words` on `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Each match was required to be unique within its ayah, and its words were decoded and reviewed. Existing member ranges were also decoded for every corroboration. No book text, raw HTML, or database was copied into the dataset repository.

## Every skip

| Discussion | Locator | Reason |
| --- | --- | --- |
| Al Imran 1 | vol. 1, pp. 76-77, item 1; Shamela 1419 page 70-71 | The question contrasts two revelation verbs within 3:3 itself, rather than setting up two distinct ayahs as the principal compared places. The answer cites 4:136 as a parallel construction, 3:93 as an exception concerning the Torah, and 18:1 as an objection to a general formulation, alongside supporting quotations. These explanatory citations were not promoted into a family. A single-ayah entry cannot satisfy the member rule. |

## New entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-baqarah-springs` | vol. 1, p. 40, item 13; Shamela 1419 page 34 | 2:60, 7:160 | yes |
| `milak-baqarah-humiliation-poverty` | vol. 1, pp. 40-41, item 14; Shamela 1419 page 34-35 | 2:61, 3:112 | yes |
| `milak-baqarah-covenant-commands` | vol. 1, p. 45, item 17; Shamela 1419 page 39 | 2:63, 2:93 | yes |
| `milak-baqarah-never-wish-death` | vol. 1, p. 47, item 19; Shamela 1419 page 41 | 2:95, 62:7 | yes |
| `milak-baqarah-purifying-house` | vol. 1, pp. 49-50, item 21; Shamela 1419 page 43-44 | 2:125, 22:26 | yes |
| `milak-baqarah-teaching-purification` | vol. 1, p. 51, item 23; Shamela 1419 page 45 | 2:129, 3:164, 62:2 | yes |
| `milak-baqarah-concealment-recompense` | vol. 1, pp. 59-62, item 30; Shamela 1419 page 53-56 | 2:159, 2:174, 3:77 | yes |
| `milak-baqarah-release-separation` | vol. 1, pp. 66-67, item 34; Shamela 1419 page 60-61 | 2:231, 65:2 | yes |
| `milak-baqarah-seven-ears` | vol. 1, p. 70, item 37; Shamela 1419 page 64 | 2:261, 12:43 | yes |
| `milak-baqarah-revealing-concealing` | vol. 1, pp. 72-73, item 39; Shamela 1419 page 66-67 | 2:284, 3:29 | yes |
| `milak-baqarah-forgiving-punishing` | vol. 1, pp. 74-75, item 40; Shamela 1419 page 68-69 | 2:284, 3:129, 5:18, 5:40, 48:14 | yes |
| `milak-al-imran-divine-warning` | vol. 1, pp. 80-81, item 4; Shamela 1419 page 74-75 | 3:28, 3:30 | yes |
| `milak-al-imran-zakariyya-old-age` | vol. 1, pp. 81-82, item 5; Shamela 1419 page 75-76 | 3:40, 19:8 | no |
| `milak-al-imran-sign-days-nights` | vol. 1, p. 82, item 6; Shamela 1419 page 76 | 3:41, 19:10 | yes |
| `milak-al-imran-faith-islam` | vol. 1, p. 88, item 10; Shamela 1419 page 82 | 3:86, 9:74 | yes |
| `milak-al-imran-wronging-themselves` | vol. 1, pp. 88-89, item 11; Shamela 1419 page 82-83 | 3:117, 16:33 | yes |
| `milak-al-imran-hasten-race` | vol. 1, pp. 90-92, item 13; Shamela 1419 page 84-86 | 3:133, 57:21 | yes |
| `milak-al-imran-messenger-from-them` | vol. 1, p. 93, item 15; Shamela 1419 page 87 | 3:164, 62:2 | yes |
| `milak-al-imran-mouths-tongues` | vol. 1, p. 94, item 16; Shamela 1419 page 88 | 3:167, 48:11 | yes |
| `milak-al-imran-messengers-denied` | vol. 1, pp. 94-95, item 17; Shamela 1419 page 88-89 | 3:184, 35:4 | yes |
| `milak-al-imran-resolute-affairs` | vol. 1, pp. 95-96, item 18; Shamela 1419 page 89-90 | 3:186, 31:17, 42:43 | yes |

## Corroboration table

The diff column describes the unchanged existing entry. No Milak diffs or sources were inserted. Matching uses the complete ayah set, regardless of differences in question breadth or existing ranges.

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-baqarah-killing-prophets` | vol. 1, pp. 41-43, item 15; Shamela 1419 page 35-37 | 2:61, 3:21, 3:112 | yes |
| `durra-baqarah-religious-groups` | vol. 1, pp. 43-45, item 16; Shamela 1419 page 37-39 | 2:62, 5:69, 22:17 | yes |
| `durra-baqarah-numbered-days` | vol. 1, pp. 46-47, item 18; Shamela 1419 page 40-41 | 2:80, 3:24 | yes |
| `durra-baqarah-following-desires` | vol. 1, pp. 47-49, item 20; Shamela 1419 page 41-43 | 2:120, 2:145, 13:37 | yes |
| `durra-baqarah-secure-city` | vol. 1, pp. 50-51, item 22; Shamela 1419 page 44-45 | 2:126, 14:35 | yes |
| `durra-baqarah-repeated-nation` | vol. 1, pp. 51-52, item 24; Shamela 1419 page 45-46 | 2:134, 2:141 | no |
| `durra-baqarah-revealed-faith` | vol. 1, pp. 52-53, item 25; Shamela 1419 page 46-47 | 2:136, 3:84 | yes |
| `durra-baqarah-qiblah-direction` | vol. 1, pp. 53-55, item 26; Shamela 1419 page 47-49 | 2:144, 2:149, 2:150 | no |
| `durra-ankabut-earth-revived` | vol. 1, pp. 55-56, item 27; Shamela 1419 page 49-50 | 2:164, 29:63, 45:5 | yes |
| `durra-baqarah-fathers-found` | vol. 1, pp. 56-57, item 28; Shamela 1419 page 50-51 | 2:170, 31:21 | yes |
| `durra-baqarah-dedicated-offering` | vol. 1, pp. 57-59, item 29; Shamela 1419 page 51-53 | 2:173, 5:3, 6:145, 16:115 | yes |
| `durra-baqarah-divine-limits` | vol. 1, pp. 62-63, item 31; Shamela 1419 page 56-57 | 2:187, 2:229 | yes |
| `durra-baqarah-religion-for-allah` | vol. 1, pp. 63-64, item 32; Shamela 1419 page 57-58 | 2:193, 8:39 | yes |
| `durra-baqarah-supposed-entry` | vol. 1, pp. 64-66, item 33; Shamela 1419 page 58-60 | 2:214, 3:142, 9:16 | no |
| `durra-baqarah-exhortation` | vol. 1, pp. 67-68, item 35; Shamela 1419 page 61-62 | 2:232, 65:2 | yes |
| `durra-baqarah-lawful-conduct` | vol. 1, pp. 68-70, item 36; Shamela 1419 page 62-64 | 2:234, 2:240 | yes |
| `durra-baqarah-allah-does-not-love` | vol. 1, pp. 70-72, item 38; Shamela 1419 page 64-66 | 2:276, 4:36, 4:107, 57:23 | yes |
| `durra-al-imran-pharaoh-signs` | vol. 1, pp. 77-80, item 2; Shamela 1419 page 71-74 | 3:11, 8:52, 8:54 | yes |
| `durra-anam-living-and-dead` | vol. 1, p. 80, item 3; Shamela 1419 page 74 | 3:27, 6:95, 10:31, 30:19 | yes |
| `durra-al-imran-clay-birds` | vol. 1, pp. 82-85, item 7; Shamela 1419 page 76-79 | 3:49, 5:110 | yes |
| `durra-al-imran-my-lord` | vol. 1, pp. 85-87, item 8; Shamela 1419 page 79-81 | 3:51, 19:36, 43:64 | yes |
| `durra-al-imran-witness-muslims` | vol. 1, p. 87, item 9; Shamela 1419 page 81 | 3:52, 5:111 | yes |
| `durra-al-imran-glad-tidings` | vol. 1, pp. 89-90, item 12; Shamela 1419 page 83-84 | 3:126, 8:10 | yes |
| `durra-al-imran-workers-reward` | vol. 1, pp. 92-93, item 14; Shamela 1419 page 86-87 | 3:136, 29:58 | yes |

## Judgement calls

- Baqarah 19 compares the denials in 2:95 and 62:7. The invitation in 2:94 and the claim underlying 62:6 explain the different negatives; they are not the wording posed for comparison. This pair partly overlaps the four-ayah Durra entry and receives its own entry.
- Baqarah 17 includes only 2:63/2:93; 7:171 illustrates the explanation. Baqarah 23 includes exactly 2:129, 3:164 and 62:2, without inferring a fourth member from 2:151.
- Baqarah 29 combines five questions over its four introduced passages. Their set matches `durra-baqarah-dedicated-offering`, so the discussion is recorded there as corroboration. The smaller existing necessity family is not an exact match to this four-place item.
- Baqarah 30 introduces all three places, so it is a new family despite the existing Durra pair 2:174/3:77. Diffs identify the named concealment/purchase contrast and the separately discussed curse and consuming-fire threats; other differences visible in the quotations are not automatically highlighted.
- Baqarah 34 keeps 2:231/65:2; 2:229 explains the wording. Baqarah 37 is 12:43, fixed by the king’s dream opening, rather than 12:46. Baqarah 39 keeps its two principal passages; later examples of hidden and open conduct illustrate the rule.
- Baqarah 40 includes all five places expressly introduced, including both 5:18 and 5:40. The reversed clauses are highlighted as the named order contrast.
- Al Imran 2 combines its five lexical questions in the existing three-place Pharaoh group. Its sixth question is grammatical attachment of the same expression, which the author explicitly calls supplementary to the book’s purpose; it yields no additional group.
- Al Imran 5 explains the differing narration by Maryam’s verse endings, without isolating particular words as a lexical contrast. Its compared passages are retained without diffs.
- Al Imran 7 opens with 3:48 as context, but its actual pronoun and divine-permission comparisons occur in 3:49/5:110. The existing two-member group is the exact match.
- Al Imran 11: the opening quotation accidentally includes the past auxiliary in Al Imran, but the question expressly says it is absent there. The word table confirms 3:117. The answer’s quotation about earlier peoples identifies Nahl 16:33 unambiguously, excluding 16:118. Only the auxiliary present in 16:33 is highlighted.
- Al Imran 13 includes the later explicit contrast between the garden’s recipients (printed p. 92), as well as the three opening questions. Al Imran 15 keeps 3:164/62:2; 9:128 and 16:113 illustrate the explanation.
- Al Imran 17 identifies Fatir 35:4 from its quoted ending about the return of affairs to God, rather than 35:25 in the existing Durra group. Al Imran 18 includes 3:186 as well as 31:17/42:43, creating a new family. Only the Shura cell containing the additional emphatic lam has a diff.
- Opening quotations contain transcription slips. The detailed argument and private word table settle the intended wording, including 13:37 in Baqarah 20, the final conjunction in 22:26, and 3:117. Editorial brackets were not used to enlarge membership.

## New coordinate audit

Each phrase was decoded from the private word table. Ranges and diffs are 1-based inclusive app cells. This report is outside the dataset worktree.

| Entry id | Ayah | Ranges | Decoded phrase | Diff cells | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| `milak-baqarah-springs` | 2:60 | `[[9, 13]]` | فانفجرت منه اثنتا عشرة عينا | [[9, 9]] | فانفجرت |
| `milak-baqarah-springs` | 7:160 | `[[16, 20]]` | فانبجست منه اثنتا عشرة عينا | [[16, 16]] | فانبجست |
| `milak-baqarah-humiliation-poverty` | 2:61 | `[[37, 44]]` | وضربت عليهم الذلة والمسكنة وباءوا بغضب من الله | [[40, 40], [41, 44]] | والمسكنة / وباءوا بغضب من الله |
| `milak-baqarah-humiliation-poverty` | 3:112 | `[[1, 20]]` | ضربت عليهم الذلة اين ما ثقفوا الا بحبل من الله وحبل من الناس وباءوا بغضب من الله وضربت عليهم المسكنة | [[14, 17], [18, 20]] | وباءوا بغضب من الله / وضربت عليهم المسكنة |
| `milak-baqarah-covenant-commands` | 2:63 | `[[1, 15]]` | واذ اخذنا ميثاقكم ورفعنا فوقكم الطور خذوا ما اتيناكم بقوة واذكروا ما فيه لعلكم تتقون | [[11, 15]] | واذكروا ما فيه لعلكم تتقون |
| `milak-baqarah-covenant-commands` | 2:93 | `[[1, 11]]` | واذ اخذنا ميثاقكم ورفعنا فوقكم الطور خذوا ما اتيناكم بقوة واسمعوا | [[11, 11]] | واسمعوا |
| `milak-baqarah-never-wish-death` | 2:95 | `[[1, 6]]` | ولن يتمنوه ابدا بما قدمت ايديهم | [[1, 2]] | ولن يتمنوه |
| `milak-baqarah-never-wish-death` | 62:7 | `[[1, 6]]` | ولا يتمنونه ابدا بما قدمت ايديهم | [[1, 2]] | ولا يتمنونه |
| `milak-baqarah-purifying-house` | 2:125 | `[[17, 22]]` | طهرا بيتي للطايفين والعاكفين والركع السجود | [[20, 20]] | والعاكفين |
| `milak-baqarah-purifying-house` | 22:26 | `[[11, 16]]` | وطهر بيتي للطايفين والقايمين والركع السجود | [[14, 14]] | والقايمين |
| `milak-baqarah-teaching-purification` | 2:129 | `[[6, 12]]` | يتلو عليهم اياتك ويعلمهم الكتاب والحكمة ويزكيهم | [[9, 12]] | ويعلمهم الكتاب والحكمة ويزكيهم |
| `milak-baqarah-teaching-purification` | 3:164 | `[[12, 18]]` | يتلو عليهم اياته ويزكيهم ويعلمهم الكتاب والحكمة | [[15, 18]] | ويزكيهم ويعلمهم الكتاب والحكمة |
| `milak-baqarah-teaching-purification` | 62:2 | `[[8, 14]]` | يتلو عليهم اياته ويزكيهم ويعلمهم الكتاب والحكمة | [[11, 14]] | ويزكيهم ويعلمهم الكتاب والحكمة |
| `milak-baqarah-concealment-recompense` | 2:159 | `[[1, 20]]` | ان الذين يكتمون ما انزلنا من البينات والهدى من بعد ما بيناه للناس في الكتاب اولايك يلعنهم الله ويلعنهم اللاعنون | [[3, 3], [17, 20]] | يكتمون / يلعنهم الله ويلعنهم اللاعنون |
| `milak-baqarah-concealment-recompense` | 2:174 | `[[1, 29]]` | ان الذين يكتمون ما انزل الله من الكتاب ويشترون به ثمنا قليلا اولايك ما ياكلون في بطونهم الا النار ولا يكلمهم الله يوم القيامة ولا يزكيهم ولهم عذاب اليم | [[3, 3], [9, 12], [14, 19]] | يكتمون / ويشترون به ثمنا قليلا / ما ياكلون في بطونهم الا النار |
| `milak-baqarah-concealment-recompense` | 3:77 | `[[1, 27]]` | ان الذين يشترون بعهد الله وايمانهم ثمنا قليلا اولايك لا خلاق لهم في الاخرة ولا يكلمهم الله ولا ينظر اليهم يوم القيامة ولا يزكيهم ولهم عذاب اليم | [[3, 8]] | يشترون بعهد الله وايمانهم ثمنا قليلا |
| `milak-baqarah-release-separation` | 2:231 | `[[4, 10]]` | فبلغن اجلهن فامسكوهن بمعروف او سرحوهن بمعروف | [[9, 9]] | سرحوهن |
| `milak-baqarah-release-separation` | 65:2 | `[[1, 8]]` | فاذا بلغن اجلهن فامسكوهن بمعروف او فارقوهن بمعروف | [[7, 7]] | فارقوهن |
| `milak-baqarah-seven-ears` | 2:261 | `[[11, 12]]` | سبع سنابل | [[12, 12]] | سنابل |
| `milak-baqarah-seven-ears` | 12:43 | `[[11, 12]]` | وسبع سنبلات | [[12, 12]] | سنبلات |
| `milak-baqarah-revealing-concealing` | 2:284 | `[[8, 17]]` | وان تبدوا ما في انفسكم او تخفوه يحاسبكم به الله | [[9, 9], [14, 14]] | تبدوا / تخفوه |
| `milak-baqarah-revealing-concealing` | 3:29 | `[[2, 10]]` | ان تخفوا ما في صدوركم او تبدوه يعلمه الله | [[3, 3], [8, 8]] | تخفوا / تبدوه |
| `milak-baqarah-forgiving-punishing` | 2:284 | `[[18, 23]]` | فيغفر لمن يشاء ويعذب من يشاء | [[18, 23]] | فيغفر لمن يشاء ويعذب من يشاء |
| `milak-baqarah-forgiving-punishing` | 3:129 | `[[8, 13]]` | يغفر لمن يشاء ويعذب من يشاء | [[8, 13]] | يغفر لمن يشاء ويعذب من يشاء |
| `milak-baqarah-forgiving-punishing` | 5:18 | `[[17, 22]]` | يغفر لمن يشاء ويعذب من يشاء | [[17, 22]] | يغفر لمن يشاء ويعذب من يشاء |
| `milak-baqarah-forgiving-punishing` | 5:40 | `[[9, 14]]` | يعذب من يشاء ويغفر لمن يشاء | [[9, 14]] | يعذب من يشاء ويغفر لمن يشاء |
| `milak-baqarah-forgiving-punishing` | 48:14 | `[[5, 10]]` | يغفر لمن يشاء ويعذب من يشاء | [[5, 10]] | يغفر لمن يشاء ويعذب من يشاء |
| `milak-al-imran-divine-warning` | 3:28 | `[[22, 27]]` | ويحذركم الله نفسه والى الله المصير | [[25, 27]] | والى الله المصير |
| `milak-al-imran-divine-warning` | 3:30 | `[[21, 26]]` | ويحذركم الله نفسه والله رءوف بالعباد | [[24, 26]] | والله رءوف بالعباد |
| `milak-al-imran-zakariyya-old-age` | 3:40 | `[[3, 11]]` | انى يكون لي غلام وقد بلغني الكبر وامراتي عاقر | — | — |
| `milak-al-imran-zakariyya-old-age` | 19:8 | `[[3, 14]]` | انى يكون لي غلام وكانت امراتي عاقرا وقد بلغت من الكبر عتيا | — | — |
| `milak-al-imran-sign-days-nights` | 3:41 | `[[7, 14]]` | ايتك الا تكلم الناس ثلاثة ايام الا رمزا | [[11, 14]] | ثلاثة ايام الا رمزا |
| `milak-al-imran-sign-days-nights` | 19:10 | `[[7, 13]]` | ايتك الا تكلم الناس ثلاث ليال سويا | [[11, 13]] | ثلاث ليال سويا |
| `milak-al-imran-faith-islam` | 3:86 | `[[5, 7]]` | كفروا بعد ايمانهم | [[7, 7]] | ايمانهم |
| `milak-al-imran-faith-islam` | 9:74 | `[[9, 11]]` | وكفروا بعد اسلامهم | [[11, 11]] | اسلامهم |
| `milak-al-imran-wronging-themselves` | 3:117 | `[[18, 23]]` | وما ظلمهم الله ولاكن انفسهم يظلمون | — | — |
| `milak-al-imran-wronging-themselves` | 16:33 | `[[16, 22]]` | وما ظلمهم الله ولاكن كانوا انفسهم يظلمون | [[20, 20]] | كانوا |
| `milak-al-imran-hasten-race` | 3:133 | `[[1, 11]]` | وسارعوا الى مغفرة من ربكم وجنة عرضها السماوات والارض اعدت للمتقين | [[1, 1], [8, 8], [11, 11]] | وسارعوا / السماوات / للمتقين |
| `milak-al-imran-hasten-race` | 57:21 | `[[1, 15]]` | سابقوا الى مغفرة من ربكم وجنة عرضها كعرض السماء والارض اعدت للذين امنوا بالله ورسله | [[1, 1], [8, 9], [12, 15]] | سابقوا / كعرض السماء / للذين امنوا بالله ورسله |
| `milak-al-imran-messenger-from-them` | 3:164 | `[[7, 11]]` | بعث فيهم رسولا من انفسهم | [[10, 11]] | من انفسهم |
| `milak-al-imran-messenger-from-them` | 62:2 | `[[3, 7]]` | بعث في الاميين رسولا منهم | [[7, 7]] | منهم |
| `milak-al-imran-mouths-tongues` | 3:167 | `[[24, 29]]` | يقولون بافواههم ما ليس في قلوبهم | [[25, 25]] | بافواههم |
| `milak-al-imran-mouths-tongues` | 48:11 | `[[11, 16]]` | يقولون بالسنتهم ما ليس في قلوبهم | [[12, 12]] | بالسنتهم |
| `milak-al-imran-messengers-denied` | 3:184 | `[[3, 7]]` | فقد كذب رسل من قبلك | [[4, 4]] | كذب |
| `milak-al-imran-messengers-denied` | 35:4 | `[[3, 7]]` | فقد كذبت رسل من قبلك | [[4, 4]] | كذبت |
| `milak-al-imran-resolute-affairs` | 3:186 | `[[20, 24]]` | فان ذالك من عزم الامور | — | — |
| `milak-al-imran-resolute-affairs` | 31:17 | `[[13, 17]]` | ان ذالك من عزم الامور | — | — |
| `milak-al-imran-resolute-affairs` | 42:43 | `[[4, 8]]` | ان ذالك لمن عزم الامور | [[6, 6]] | لمن |

## Verification

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` — **Validated 316 entries against private word table**.
- Required tests initially produced 27 passes and one failure solely because `tests/test_dataset.py` resolves the private database relative to a sibling Quran checkout.
- Re-ran `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/` with `PYTHONPATH=.` and `PYTEST_ADDOPTS="-p milak_b2_pytest"`. A temporary plugin set that test module’s `WORDS` variable to the supplied absolute database path during collection. Result: **28 passed in 8.20s**. The plugin and task helpers were removed afterward; tracked tests were never edited.
- Compared all pre-existing entry objects with git HEAD: **295 unchanged**. Verified that every new group differs from every existing group's complete ayah set, IDs are unique, and source locators, minimum-surah storage, ranges, and diff containment are valid.
- No README or test changes. No build, publication, commit, or push.

## Independent check

Independently reread Shamela 1419 pages 34–90, checked all 57 raw HTML titles against the JSONL metadata, reconstructed the 46 numbered-discussion inventory, decoded every new range and diff with `tools.dataset.read_words`, compared every complete ayah set with git HEAD, and compared the pre-change portions of both modified data files structurally with git HEAD.

### New entries

| Entry | Independent result |
| --- | --- |
| `milak-baqarah-springs` | OK — item 13 compares exactly 2:60/7:160; locator, phrase ranges, and the two named verbs are correct. |
| `milak-baqarah-humiliation-poverty` | OK — item 14 compares exactly 2:61/3:112; the quoted spans and named order contrast are correct. |
| `milak-baqarah-covenant-commands` | OK — item 17 compares exactly 2:63/2:93; the repeated covenant span and the two command endings are correct. |
| `milak-baqarah-never-wish-death` | OK — item 19 compares exactly 2:95/62:7; the invitation and claim in the preceding ayahs are explanatory context, not members. |
| `milak-baqarah-purifying-house` | OK — item 21 compares exactly 2:125/22:26; the author names `والعاكفين`/`والقائمين`. |
| `milak-baqarah-teaching-purification` | OK — item 23 expressly gives 2:129, 3:164, and 62:2 and contrasts the order of the named teaching and purification clauses. |
| `milak-baqarah-concealment-recompense` | OK — item 30 introduces all three places 2:159, 2:174, and 3:77; the retained diffs are confined to the named concealment/purchase contrast and the separately explained curse and consuming-fire threats. |
| `milak-baqarah-release-separation` | OK — item 34 compares exactly 2:231/65:2; 2:229 is explanatory context. |
| `milak-baqarah-seven-ears` | OK — item 37 is 2:261/12:43; the king's dream wording pins Yusuf 12:43 and the two plural forms are correctly highlighted. |
| `milak-baqarah-revealing-concealing` | OK — item 39 compares exactly 2:284/3:29 and explicitly contrasts the order of the two named verbs. |
| `milak-baqarah-forgiving-punishing` | OK — item 40 expressly introduces all five places, including both Maidah ayahs; the ranges and named clause-order contrast are correct. |
| `milak-al-imran-divine-warning` | OK — item 4 compares exactly 3:28/3:30; both differing endings and the two-page locator are correct. |
| `milak-al-imran-zakariyya-old-age` | OK — item 5 compares exactly 3:40/19:8; no diff is claimed because the answer attributes the differing narration generally to Maryam's verse endings without isolating words. |
| `milak-al-imran-sign-days-nights` | OK — item 6 compares exactly 3:41/19:10; days/nights, the gesture exception, and `سويا` are explicitly discussed. |
| `milak-al-imran-faith-islam` | OK — item 10 compares exactly 3:86/9:74 and explicitly names faith versus Islam. |
| `milak-al-imran-wronging-themselves` | OK — item 11 compares 3:117/16:33; the question and answer override the opening transcription slip and explicitly identify the added past auxiliary in Nahl. |
| `milak-al-imran-hasten-race` | OK — item 13 compares exactly 3:133/57:21 and explicitly treats all retained contrasts, including the recipients named on printed page 92. |
| `milak-al-imran-messenger-from-them` | OK — item 15 compares exactly 3:164/62:2; 9:128 and 16:113 are illustrations in the answer, not members. |
| `milak-al-imran-mouths-tongues` | OK — item 16 compares exactly 3:167/48:11 and names mouths versus tongues. |
| `milak-al-imran-messengers-denied` | OK — item 17 compares 3:184 with Fatir 35:4, pinned by its quoted ending; the masculine/feminine passive forms are correct. |
| `milak-al-imran-resolute-affairs` | OK — item 18 introduces exactly 3:186, 31:17, and 42:43; only Shura's added emphatic lam is highlighted. |

All 21 entries use the exact required source reference, source ID `milak`, correct item number, printed-page span, Shamela page span, kind, and lowest-surah file. Their 48 member ranges decode to the compared wording. No new ayah set duplicates a pre-change entry.

### Corroborations

No corroboration object was removed or changed. The 24 retained objects all have the exact Milak ayah set and correct locator: `durra-baqarah-killing-prophets`, `durra-baqarah-religious-groups`, `durra-baqarah-numbered-days`, `durra-baqarah-following-desires`, `durra-baqarah-secure-city`, `durra-baqarah-repeated-nation`, `durra-baqarah-revealed-faith`, `durra-baqarah-qiblah-direction`, `durra-ankabut-earth-revived`, `durra-baqarah-fathers-found`, `durra-baqarah-dedicated-offering`, `durra-baqarah-divine-limits`, `durra-baqarah-religion-for-allah`, `durra-baqarah-supposed-entry`, `durra-baqarah-exhortation`, `durra-baqarah-lawful-conduct`, `durra-baqarah-allah-does-not-love`, `durra-al-imran-pharaoh-signs`, `durra-anam-living-and-dead`, `durra-al-imran-clay-birds`, `durra-al-imran-my-lord`, `durra-al-imran-witness-muslims`, `durra-al-imran-glad-tidings`, and `durra-al-imran-workers-reward`.

### Missed-item scan and final state

- Missed numbered items added: **0**. All 46 discussions are accounted for as 21 new entries, 24 exact-set corroborations, and the documented ineligible Al Imran item 1.
- Dataset corrections made by the independent check: **0**. The extractor's proposed data and corroboration list survived the independent audit unchanged.
- Pre-change entries touched: **0**. All 295 pre-existing objects remain byte-structurally identical as JSON objects; `git diff` contains only appended new objects in `data/002.json` and `data/003.json`.
- Final counts: **21** new verified entries (**17** pairs, **4** families), **48** new members, **20** entries with diffs, **1** without, **24** corroborations, and **316** repository entries total.
- Validator: `Validated 316 entries against private word table`.
- Tests: the unmodified command had the permitted sibling-checkout database-path failure only (27 passed, 1 failed); with a temporary collection plugin pointing `WORDS` to the supplied absolute database, **28 passed in 8.26s**. The plugin was removed afterward and tracked tests were not edited.


---

# Milak al-Tawil — batch b3 — 2026-12-11

Reviewed every numbered discussion beginning on Shamela 1419 pages 91–170: النساء items 1–16, المائدة items 1–15, and الأنعام items 1–31. The final discussion ends on page 170. All source locators below are volume 1, printed pages 97–176. The raw HTML title for every cited page was checked for volume and printed page against pages.jsonl.

## Counts

- 62 numbered discussions found; 63 comparison groups, including the separately introduced فصل in الأنعام item 2. Multiple questions about the same places are combined.
- 35 verified entries added: 11 from النساء, 8 from المائدة, 16 from الأنعام. These contain 101 member records: 25 pairs and 10 families.
- 33 added entries have book-evidenced diffs; 2 have no diff.
- 28 exact ayah-set matches recorded as corroborations in `corr-b3.json`; those existing entries were not edited.
- 0 numbered discussions or comparison groups skipped; no unresolved ayah identification remains.
- 295 pre-existing entries are unchanged as complete JSON objects, with their original relative order preserved. Working-copy total: 330 entries.
- Only `data/004.json`, `data/005.json`, and `data/006.json` were changed. New entries are inserted by their lowest member ayah without reordering old entries.

## Skips and excluded ancillary material

No numbered discussion was skipped. The following explanatory material does not create an additional comparison group:

| Page | Material | Reason |
| --- | --- | --- |
| vol. 1, p. 99; Shamela 1419 page 93; النساء item 1 | The objection about whether the livestock clause should also begin with thumma | A semantic follow-up about a clause within 39:6, already a member of the three-place group; not an additional Quran-place comparison. |
| vol. 1, pp. 127-135; Shamela 1419 page 121-129; المائدة item 12 | Extended illustrations of escalation, disbelief, injustice, and transgression | These citations support the interpretation of 5:44, 5:45, and 5:47; they are not additional mutashabih members. In particular 2:99 is explanatory evidence. |
| vol. 1, pp. 138-139; Shamela 1419 page 132-133; المائدة item 15 | The objection concerning an allegedly omitted conditional answer in 5:118 | Single-verse syntax. The principal 5:118 / 60:5 comparison is retained. |
| vol. 1, p. 160; Shamela 1419 page 154; الأنعام item 12 | The فصل about whether the additional address marker is a pronoun | Grammatical analysis of the already represented four-place group, not another comparison. |

## Added entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-nisa-single-soul` | vol. 1, pp. 97-99, item 1; Shamela 1419 page 91-93 | 4:1, 7:189, 39:6 | yes |
| `milak-nisa-provision-clothing` | vol. 1, p. 99, item 2; Shamela 1419 page 93 | 4:5, 4:8 | yes |
| `milak-nisa-gardens-reward` | vol. 1, pp. 100-102, item 3; Shamela 1419 page 94-96 | 4:13, 5:85, 5:119, 9:89, 9:100, 14:23, 18:31, 57:12, 58:22, 61:12, 65:11, 85:11, 98:8 | yes |
| `milak-nisa-indecency-loathing` | vol. 1, pp. 102-103, item 4; Shamela 1419 page 96-97 | 4:22, 17:32 | yes |
| `milak-nisa-chastity` | vol. 1, p. 103, item 5; Shamela 1419 page 97 | 4:25, 5:5 | yes |
| `milak-nisa-witness-order` | vol. 1, pp. 103-104, item 6; Shamela 1419 page 97-98 | 4:41, 16:89 | yes |
| `milak-nisa-tayammum` | vol. 1, pp. 104-105, item 7; Shamela 1419 page 98-99 | 4:43, 5:6 | yes |
| `milak-nisa-come-to-revelation` | vol. 1, pp. 106-107, item 9; Shamela 1419 page 100-101 | 4:61, 5:104 | no |
| `milak-nisa-truest-speech` | vol. 1, pp. 107-108, item 10; Shamela 1419 page 101-102 | 4:87, 4:122 | yes |
| `milak-nisa-heavens-earth-endings` | vol. 1, pp. 110-111, item 13; Shamela 1419 page 104-105 | 4:130, 4:131, 4:132 | yes |
| `milak-nisa-guidance-way` | vol. 1, pp. 111-113, item 15; Shamela 1419 page 105-107 | 4:137, 4:168 | yes |
| `milak-maidah-lawful-livestock` | vol. 1, pp. 116-117, item 1; Shamela 1419 page 110-111 | 5:1, 22:30 | yes |
| `milak-maidah-seeking-bounty` | vol. 1, pp. 117-118, item 2; Shamela 1419 page 111-112 | 5:2, 48:29, 59:8 | yes |
| `milak-maidah-hatred-justice` | vol. 1, pp. 118-119, item 3; Shamela 1419 page 112-113 | 5:2, 5:8 | yes |
| `milak-maidah-completing-favor` | vol. 1, pp. 119-120, item 4; Shamela 1419 page 113-114 | 5:6, 16:81 | yes |
| `milak-maidah-punishment-forgiveness` | vol. 1, pp. 126-127, item 11; Shamela 1419 page 120-121 | 5:40, 48:14 | yes |
| `milak-maidah-following-messengers` | vol. 1, pp. 135-136, item 13; Shamela 1419 page 129-130 | 5:46, 57:27 | yes |
| `milak-maidah-obey-and-beware` | vol. 1, pp. 136-137, item 14; Shamela 1419 page 130-131 | 5:92, 64:12 | yes |
| `milak-maidah-forgiveness-mighty-wise` | vol. 1, pp. 137-139, item 15; Shamela 1419 page 131-133 | 5:118, 60:5 | no |
| `milak-anam-seeing-conjunction` | vol. 1, pp. 140-141, item 2; Shamela 1419 page 134-135 | 6:6, 26:7 | yes |
| `milak-anam-earlier-generations` | vol. 1, pp. 141-143, item 2; Shamela 1419 page 135-137 | 6:6, 19:74, 19:98, 20:128, 32:26, 36:31, 38:3, 50:36 | yes |
| `milak-anam-clear-success` | vol. 1, p. 146, item 4; Shamela 1419 page 140 | 6:16, 45:30 | yes |
| `milak-anam-invented-lie` | vol. 1, pp. 149-151, item 6; Shamela 1419 page 143-145 | 6:21, 6:93, 7:37, 10:17, 29:68, 61:7 | yes |
| `milak-anam-worldly-life` | vol. 1, pp. 154-155, item 8; Shamela 1419 page 148-149 | 6:29, 23:37, 45:24 | yes |
| `milak-anam-play-and-diversion` | vol. 1, pp. 155-157, item 9; Shamela 1419 page 149-151 | 6:32, 6:70, 7:51, 29:64, 47:36, 57:20 | yes |
| `milak-anam-requested-signs` | vol. 1, pp. 158-159, item 11; Shamela 1419 page 152-153 | 6:37, 29:50 | yes |
| `milak-anam-supplication` | vol. 1, pp. 160-161, item 13; Shamela 1419 page 154-155 | 6:42, 7:94 | yes |
| `milak-anam-not-an-angel` | vol. 1, pp. 161-162, item 14; Shamela 1419 page 155-156 | 6:50, 11:31 | yes |
| `milak-anam-reminder-worlds` | vol. 1, pp. 162-163, item 15; Shamela 1419 page 156-157 | 6:90, 81:27 | yes |
| `milak-anam-guarding-prayers` | vol. 1, pp. 163-164, item 16; Shamela 1419 page 157-158 | 6:92, 23:9, 70:34 | yes |
| `milak-anam-coming-alone` | vol. 1, p. 164, item 17; Shamela 1419 page 158 | 6:94, 18:48 | yes |
| `milak-anam-fruit-similarity` | vol. 1, pp. 166-167, item 19; Shamela 1419 page 160-161 | 6:99, 6:141 | yes |
| `milak-anam-knowing-strayers` | vol. 1, pp. 168-169, item 22; Shamela 1419 page 162-163 | 6:117, 53:30, 68:7 | yes |
| `milak-anam-first-believers` | vol. 1, pp. 174-175, item 29; Shamela 1419 page 168-169 | 6:163, 7:143 | yes |
| `milak-anam-swift-punishment` | vol. 1, p. 176, item 31; Shamela 1419 page 170 | 6:165, 7:167 | yes |

## Corroborations

One object per matching existing entry is written to `corr-b3.json`. The diff column describes the existing entry; no new diff or source was written into it.

| Entry id | Locator | Members | Existing diff yes/no |
| --- | --- | --- | --- |
| `durra-nisa-shirk-conclusion` | vol. 1, pp. 105-106, item 8; Shamela 1419 page 99-100 | 4:48, 4:116 | yes |
| `durra-hashr-opposition` | vol. 1, pp. 108-109, item 11; Shamela 1419 page 102-103 | 4:115, 8:13, 59:4 | yes |
| `durra-nisa-marital-reconciliation` | vol. 1, pp. 109-110, item 12; Shamela 1419 page 103-104 | 4:128, 4:129 | yes |
| `durra-nisa-justice-witnesses` | vol. 1, p. 111, item 14; Shamela 1419 page 105 | 4:135, 5:8 | yes |
| `durra-nisa-disclose-conceal` | vol. 1, pp. 113-115, item 16; Shamela 1419 page 107-109 | 4:149, 33:54 | yes |
| `durra-maidah-promised-forgiveness` | vol. 1, pp. 120-122, item 5; Shamela 1419 page 114-116 | 5:9, 48:29 | yes |
| `durra-maidah-distorting-words` | vol. 1, pp. 122-123, item 6; Shamela 1419 page 116-117 | 5:13, 5:41 | yes |
| `durra-maidah-messenger-clarifies` | vol. 1, pp. 123-124, item 7; Shamela 1419 page 117-118 | 5:15, 5:19 | no |
| `durra-maidah-who-can-avert` | vol. 1, pp. 124-125, item 8; Shamela 1419 page 118-119 | 5:17, 48:11 | yes |
| `durra-maidah-dominion-conclusions` | vol. 1, pp. 125-126, item 9; Shamela 1419 page 119-120 | 5:17, 5:18 | yes |
| `durra-maidah-moses-reminds` | vol. 1, p. 126, item 10; Shamela 1419 page 120 | 5:20, 14:6 | yes |
| `durra-maidah-judgment-conclusions` | vol. 1, pp. 127-135, item 12; Shamela 1419 page 121-129 | 5:44, 5:45, 5:47 | yes |
| `durra-anam-denied-truth` | vol. 1, p. 140, item 1; Shamela 1419 page 134 | 6:5, 26:6 | yes |
| `durra-anam-travel-and-look` | vol. 1, pp. 143-146, item 3; Shamela 1419 page 137-140 | 6:11, 27:69, 29:20, 30:42 | yes |
| `durra-anam-harm-and-good` | vol. 1, pp. 146-149, item 5; Shamela 1419 page 140-143 | 6:17, 10:107 | yes |
| `durra-anam-listeners-number` | vol. 1, pp. 151-154, item 7; Shamela 1419 page 145-148 | 6:25, 10:42 | yes |
| `durra-yusuf-abode-hereafter` | vol. 1, pp. 157-158, item 10; Shamela 1419 page 151-152 | 6:32, 7:169, 12:109 | yes |
| `durra-anam-consider-address` | vol. 1, pp. 159-160, item 12; Shamela 1419 page 153-154 | 6:40, 6:46, 6:47, 10:50 | yes |
| `durra-anam-signs-audience` | vol. 1, pp. 164-166, item 18; Shamela 1419 page 158-160 | 6:97, 6:98, 6:99 | yes |
| `durra-anam-creator-order` | vol. 1, pp. 167-168, item 20; Shamela 1419 page 161-162 | 6:102, 40:62 | yes |
| `durra-anam-if-he-willed` | vol. 1, p. 168, item 21; Shamela 1419 page 162 | 6:112, 6:137 | yes |
| `durra-anam-deeds-adorned` | vol. 1, pp. 169-170, item 23; Shamela 1419 page 163-164 | 6:122, 10:12 | yes |
| `durra-anam-towns-inhabitants` | vol. 1, pp. 170-171, item 24; Shamela 1419 page 164-165 | 6:131, 11:117 | yes |
| `durra-anam-act-you-will-know` | vol. 1, pp. 171-172, item 25; Shamela 1419 page 165-166 | 6:135, 11:93, 39:39 | yes |
| `durra-anam-if-allah-willed` | vol. 1, p. 172, item 26; Shamela 1419 page 166 | 6:148, 16:35 | yes |
| `durra-anam-children-provision` | vol. 1, pp. 172-173, item 27; Shamela 1419 page 166-167 | 6:151, 17:31 | yes |
| `durra-anam-commandments-endings` | vol. 1, pp. 173-174, item 28; Shamela 1419 page 167-168 | 6:151, 6:152, 6:153 | yes |
| `durra-fatir-successors-earth` | vol. 1, pp. 175-176, item 30; Shamela 1419 page 169-170 | 6:165, 35:39 | yes |

## Complete numbered-discussion inventory

Each number is the author’s local number within its surah, not a global book count. The two rows for الأنعام item 2 are its principal comparison and its added فصل.

| Chapter | Item | Shamela pages | Disposition |
| --- | --- | --- | --- |
| النساء | 1 | 91-93 | added `milak-nisa-single-soul` |
| النساء | 2 | 93 | added `milak-nisa-provision-clothing` |
| النساء | 3 | 94-96 | added `milak-nisa-gardens-reward` |
| النساء | 4 | 96-97 | added `milak-nisa-indecency-loathing` |
| النساء | 5 | 97 | added `milak-nisa-chastity` |
| النساء | 6 | 97-98 | added `milak-nisa-witness-order` |
| النساء | 7 | 98-99 | added `milak-nisa-tayammum` |
| النساء | 8 | 99-100 | corroborates `durra-nisa-shirk-conclusion` |
| النساء | 9 | 100-101 | added `milak-nisa-come-to-revelation` |
| النساء | 10 | 101-102 | added `milak-nisa-truest-speech` |
| النساء | 11 | 102-103 | corroborates `durra-hashr-opposition` |
| النساء | 12 | 103-104 | corroborates `durra-nisa-marital-reconciliation` |
| النساء | 13 | 104-105 | added `milak-nisa-heavens-earth-endings` |
| النساء | 14 | 105 | corroborates `durra-nisa-justice-witnesses` |
| النساء | 15 | 105-107 | added `milak-nisa-guidance-way` |
| النساء | 16 | 107-109 | corroborates `durra-nisa-disclose-conceal` |
| المائدة | 1 | 110-111 | added `milak-maidah-lawful-livestock` |
| المائدة | 2 | 111-112 | added `milak-maidah-seeking-bounty` |
| المائدة | 3 | 112-113 | added `milak-maidah-hatred-justice` |
| المائدة | 4 | 113-114 | added `milak-maidah-completing-favor` |
| المائدة | 5 | 114-116 | corroborates `durra-maidah-promised-forgiveness` |
| المائدة | 6 | 116-117 | corroborates `durra-maidah-distorting-words` |
| المائدة | 7 | 117-118 | corroborates `durra-maidah-messenger-clarifies` |
| المائدة | 8 | 118-119 | corroborates `durra-maidah-who-can-avert` |
| المائدة | 9 | 119-120 | corroborates `durra-maidah-dominion-conclusions` |
| المائدة | 10 | 120 | corroborates `durra-maidah-moses-reminds` |
| المائدة | 11 | 120-121 | added `milak-maidah-punishment-forgiveness` |
| المائدة | 12 | 121-129 | corroborates `durra-maidah-judgment-conclusions` |
| المائدة | 13 | 129-130 | added `milak-maidah-following-messengers` |
| المائدة | 14 | 130-131 | added `milak-maidah-obey-and-beware` |
| المائدة | 15 | 131-133 | added `milak-maidah-forgiveness-mighty-wise` |
| الأنعام | 1 | 134 | corroborates `durra-anam-denied-truth` |
| الأنعام | 2 | 134-135 | added `milak-anam-seeing-conjunction` |
| الأنعام | 2 | 135-137 | added `milak-anam-earlier-generations` |
| الأنعام | 3 | 137-140 | corroborates `durra-anam-travel-and-look` |
| الأنعام | 4 | 140 | added `milak-anam-clear-success` |
| الأنعام | 5 | 140-143 | corroborates `durra-anam-harm-and-good` |
| الأنعام | 6 | 143-145 | added `milak-anam-invented-lie` |
| الأنعام | 7 | 145-148 | corroborates `durra-anam-listeners-number` |
| الأنعام | 8 | 148-149 | added `milak-anam-worldly-life` |
| الأنعام | 9 | 149-151 | added `milak-anam-play-and-diversion` |
| الأنعام | 10 | 151-152 | corroborates `durra-yusuf-abode-hereafter` |
| الأنعام | 11 | 152-153 | added `milak-anam-requested-signs` |
| الأنعام | 12 | 153-154 | corroborates `durra-anam-consider-address` |
| الأنعام | 13 | 154-155 | added `milak-anam-supplication` |
| الأنعام | 14 | 155-156 | added `milak-anam-not-an-angel` |
| الأنعام | 15 | 156-157 | added `milak-anam-reminder-worlds` |
| الأنعام | 16 | 157-158 | added `milak-anam-guarding-prayers` |
| الأنعام | 17 | 158 | added `milak-anam-coming-alone` |
| الأنعام | 18 | 158-160 | corroborates `durra-anam-signs-audience` |
| الأنعام | 19 | 160-161 | added `milak-anam-fruit-similarity` |
| الأنعام | 20 | 161-162 | corroborates `durra-anam-creator-order` |
| الأنعام | 21 | 162 | corroborates `durra-anam-if-he-willed` |
| الأنعام | 22 | 162-163 | added `milak-anam-knowing-strayers` |
| الأنعام | 23 | 163-164 | corroborates `durra-anam-deeds-adorned` |
| الأنعام | 24 | 164-165 | corroborates `durra-anam-towns-inhabitants` |
| الأنعام | 25 | 165-166 | corroborates `durra-anam-act-you-will-know` |
| الأنعام | 26 | 166 | corroborates `durra-anam-if-allah-willed` |
| الأنعام | 27 | 166-167 | corroborates `durra-anam-children-provision` |
| الأنعام | 28 | 167-168 | corroborates `durra-anam-commandments-endings` |
| الأنعام | 29 | 168-169 | added `milak-anam-first-believers` |
| الأنعام | 30 | 169-170 | corroborates `durra-fatir-successors-earth` |
| الأنعام | 31 | 170 | added `milak-anam-swift-punishment` |

## Judgement calls

- Membership follows the author’s compared passages, not every verse in the answer. Verse citations used as grammatical examples, historical context, or evidence for the explanation were excluded. Editor-supplied brackets were not used to invent a comparison.
- النساء item 3 explicitly counts thirteen garden-reward passages. The quoted surrounding verses 9:88, 18:30 and 61:10–11 supply context; the actual garden clauses are 9:89, 18:31 and 61:12. The thirteen-place group partly overlaps the seven-place Durra group and is therefore a new entry. Diffs mark the author’s named presence of abadan, the divine-approval clause, and ulaika hizbu Allah; no diff is inferred merely from every textual variation in these long passages.
- النساء item 9 has a substantive source discrepancy: it claims that 5:104 lacks wa-ila al-rasul, while QUL contains that wording in both 4:61 and 5:104. The quoted responses and the discussion of bahirah/saibah settle the second location as 5:104. The explicitly sourced pair is retained with actual Hafs coordinates, an explanatory entry note, and no diff. It is not treated as an uncertain ayah identification.
- النساء item 11’s inconsistent written form for the assimilated verb is resolved by its explicit assimilation discussion and the QUL wording in 59:4. This exactly corroborates durra-hashr-opposition.
- النساء item 13 explicitly compares three divine-attribute conclusions, including 4:130, as well as the repeated heavens-and-earth wording in 4:131–132. It is a new three-member family, not a duplicate of the existing two-member Durra group. Both occurrences in 4:131 are covered with disjoint ranges.
- النساء item 15 compares the nouns in 4:137 and 4:168. The continuation in 4:169 explains the second clause but does not supply a separate contrasted noun or passage.
- المائدة item 15 explicitly sets up 5:118 and 60:5 together, explaining their shared mighty/wise ending in forgiveness contexts. The other forgiveness and divine-power verses illustrate customary usage; they are not added as members. No lexical difference is singled out between the two target endings, so this pair has no diff.
- الأنعام item 2 has two distinct comparisons: 6:6 / 26:7, and the eight passages in the added فصل about min before qablihim. The latter is not merged with Durra’s different seeing/provision groups.
- الأنعام item 3’s opening quotation conflates al-Naml and al-Ankabut. Its ensuing separate explanations identify all four places unambiguously: 6:11, 27:69, 29:20, and 30:42. This is an exact corroboration.
- الأنعام item 6’s opening wording also conflates al-Araf and Yunus. The explicit separate explanations on page 144 settle 7:37 and 10:17. The new group has exactly six places named for comparison: 6:21, 6:93, 7:37, 10:17, 29:68 and 61:7. It excludes 6:144 and 11:18, which occur in the larger existing Durra family but are not set up in this item. No nonexistent al-mujrimun ending is assigned to 7:37.
- الأنعام item 7 compares only 6:25 / 10:42. The quoted continuation 10:43 is contextual, not a third listening passage.
- الأنعام item 9 explicitly includes six play/diversion passages, adding 6:32 and 47:36 to the four places in the existing Durra group. The quotation beginning at 7:50 is resolved to the compared play/diversion clause in 7:51.
- الأنعام item 11 discusses readings, including Hafs’s plural ayat in 29:50. Stored cells use the supplied Hafs text. In item 16 the matching prayer-guarding clause and the author’s following quotation of 70:35 settle the al-Maarij reference at 70:34, rather than the separate prayer description at 70:23.
- الأنعام item 22 expressly adds al-Najm (53:30) alongside al-Qalam (68:7); this three-member group partly overlaps Durra’s pair and is new.
- الأنعام item 24 alternates between salihun and muslihun in its quotation; the explanatory comparison and checked Hafs text identify muslihun at 11:117. The corroboration retains the existing correct location.
- The bracketed heading of الأنعام item 29 is supported by the author’s ensuing comparison and repeated quotations of 6:163 / 7:143; membership does not depend on editorial text alone.
- Prefix-only differences (waw in awalam, waw in wa-dhalika, lam in la-sari) use the whole containing app cell. Standalone added words have no diff cell in the member where they are absent. The min highlighted in the eight-place group is specifically the one before qablihim; the second lakum in 6:50 is selected by its surrounding clause.
- Exact matches are tested against all 295 existing entries by ayah set. Existing ranges and highlights were decoded and checked but never altered, even where this book asks additional questions about the same ayahs.

## Verification

- Every new range and diff was derived by exact phrase matching in the result of `tools.dataset.read_words` on `~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Ambiguous repeated words were resolved with adjacent wording, not guessed cell numbers.
- Every cited page’s raw HTML title confirms volume 1 and the printed page used by its locator. All locators use the requested reference string and local item number.
- Validation: `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` → `Validated 330 entries against private word table`.
- Initial pytest result: 27 passed, 1 failed solely because the real-data test expected `../Quran/assets-src/qul-v4/words/imlaei-simple.db`. A temporary local pytest plugin set that test module’s WORDS variable to the supplied database path; no tracked test was edited. With `PYTEST_ADDOPTS=-p milak_b3_pytest`, the requested `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/` command passed: `28 passed in 8.16s`. The temporary plugin was removed afterward.
- All pre-existing objects and their relative order were compared against HEAD and preserved. No new group exactly duplicates an existing ayah set. The corroboration file contains 28 unique existing IDs.
- No book text, raw HTML, or reference database was copied into the dataset repository. Temporary extraction/checking files were removed. No build, publication, commit, or push was performed.

## Decoded coordinate audit

This appendix records the checked Quran phrases, not book prose. For corroborations the last column is deliberately blank: existing diffs were not imported or changed.

| Entry | Ayah | Ranges | Decoded phrase | New diff text |
| --- | --- | --- | --- | --- |
| `milak-nisa-single-soul` | 4:1 | `[[6, 12]]` | خلقكم من نفس واحدة وخلق منها زوجها | وخلق |
| `milak-nisa-single-soul` | 7:189 | `[[3, 9]]` | خلقكم من نفس واحدة وجعل منها زوجها | وجعل |
| `milak-nisa-single-soul` | 39:6 | `[[1, 8]]` | خلقكم من نفس واحدة ثم جعل منها زوجها | ثم جعل |
| `milak-nisa-provision-clothing` | 4:5 | `[[10, 16]]` | وارزقوهم فيها واكسوهم وقولوا لهم قولا معروفا | واكسوهم |
| `milak-nisa-provision-clothing` | 4:8 | `[[8, 13]]` | فارزقوهم منه وقولوا لهم قولا معروفا | — |
| `milak-nisa-gardens-reward` | 4:13 | `[[9, 18]]` | جنات تجري من تحتها الانهار خالدين فيها وذالك الفوز العظيم | — |
| `milak-nisa-gardens-reward` | 5:85 | `[[5, 14]]` | جنات تجري من تحتها الانهار خالدين فيها وذالك جزاء المحسنين | — |
| `milak-nisa-gardens-reward` | 5:119 | `[[9, 24]]` | جنات تجري من تحتها الانهار خالدين فيها ابدا رضي الله عنهم ورضوا عنه ذالك الفوز العظيم | ابدا / رضي الله عنهم ورضوا عنه |
| `milak-nisa-gardens-reward` | 9:89 | `[[4, 13]]` | جنات تجري من تحتها الانهار خالدين فيها ذالك الفوز العظيم | — |
| `milak-nisa-gardens-reward` | 9:100 | `[[9, 25]]` | رضي الله عنهم ورضوا عنه واعد لهم جنات تجري تحتها الانهار خالدين فيها ابدا ذالك الفوز العظيم | رضي الله عنهم ورضوا عنه / ابدا |
| `milak-nisa-gardens-reward` | 14:23 | `[[6, 14]]` | جنات تجري من تحتها الانهار خالدين فيها باذن ربهم | — |
| `milak-nisa-gardens-reward` | 18:31 | `[[3, 8]]` | جنات عدن تجري من تحتهم الانهار | — |
| `milak-nisa-gardens-reward` | 57:12 | `[[12, 22]]` | جنات تجري من تحتها الانهار خالدين فيها ذالك هو الفوز العظيم | — |
| `milak-nisa-gardens-reward` | 58:22 | `[[31, 51]]` | جنات تجري من تحتها الانهار خالدين فيها رضي الله عنهم ورضوا عنه اولايك حزب الله الا ان حزب الله هم المفلحون | رضي الله عنهم ورضوا عنه / اولايك حزب الله |
| `milak-nisa-gardens-reward` | 61:12 | `[[5, 14]]` | جنات تجري من تحتها الانهار ومساكن طيبة في جنات عدن | — |
| `milak-nisa-gardens-reward` | 65:11 | `[[22, 34]]` | جنات تجري من تحتها الانهار خالدين فيها ابدا قد احسن الله له رزقا | ابدا |
| `milak-nisa-gardens-reward` | 85:11 | `[[7, 14]]` | جنات تجري من تحتها الانهار ذالك الفوز الكبير | — |
| `milak-nisa-gardens-reward` | 98:8 | `[[4, 17]]` | جنات عدن تجري من تحتها الانهار خالدين فيها ابدا رضي الله عنهم ورضوا عنه | ابدا / رضي الله عنهم ورضوا عنه |
| `milak-nisa-indecency-loathing` | 4:22 | `[[12, 17]]` | انه كان فاحشة ومقتا وساء سبيلا | ومقتا |
| `milak-nisa-indecency-loathing` | 17:32 | `[[4, 8]]` | انه كان فاحشة وساء سبيلا | — |
| `milak-nisa-chastity` | 4:25 | `[[29, 34]]` | محصنات غير مسافحات ولا متخذات اخدان | محصنات / مسافحات / متخذات |
| `milak-nisa-chastity` | 5:5 | `[[27, 32]]` | محصنين غير مسافحين ولا متخذي اخدان | محصنين / مسافحين / متخذي |
| `milak-nisa-witness-order` | 4:41 | `[[8, 12]]` | وجينا بك على هاولاء شهيدا | على هاولاء شهيدا |
| `milak-nisa-witness-order` | 16:89 | `[[10, 14]]` | وجينا بك شهيدا على هاولاء | شهيدا على هاولاء |
| `milak-nisa-tayammum` | 4:43 | `[[41, 48]]` | فامسحوا بوجوهكم وايديكم ان الله كان عفوا غفورا | ان الله كان عفوا غفورا |
| `milak-nisa-tayammum` | 5:6 | `[[43, 61]]` | فامسحوا بوجوهكم وايديكم منه ما يريد الله ليجعل عليكم من حرج ولاكن يريد ليطهركم وليتم نعمته عليكم لعلكم تشكرون | منه / ما يريد الله ليجعل عليكم من حرج ولاكن يريد ليطهركم وليتم نعمته عليكم لعلكم تشكرون |
| `durra-nisa-shirk-conclusion` (corroboration) | 4:48 | `[[1, 20]]` | ان الله لا يغفر ان يشرك به ويغفر ما دون ذالك لمن يشاء ومن يشرك بالله فقد افترى اثما عظيما | — |
| `durra-nisa-shirk-conclusion` (corroboration) | 4:116 | `[[1, 20]]` | ان الله لا يغفر ان يشرك به ويغفر ما دون ذالك لمن يشاء ومن يشرك بالله فقد ضل ضلالا بعيدا | — |
| `milak-nisa-come-to-revelation` | 4:61 | `[[1, 10]]` | واذا قيل لهم تعالوا الى ما انزل الله والى الرسول | — |
| `milak-nisa-come-to-revelation` | 5:104 | `[[1, 10]]` | واذا قيل لهم تعالوا الى ما انزل الله والى الرسول | — |
| `milak-nisa-truest-speech` | 4:87 | `[[13, 17]]` | ومن اصدق من الله حديثا | حديثا |
| `milak-nisa-truest-speech` | 4:122 | `[[17, 21]]` | ومن اصدق من الله قيلا | قيلا |
| `durra-hashr-opposition` (corroboration) | 4:115 | `[[1, 3]]` | ومن يشاقق الرسول | — |
| `durra-hashr-opposition` (corroboration) | 8:13 | `[[6, 9]]` | ومن يشاقق الله ورسوله | — |
| `durra-hashr-opposition` (corroboration) | 59:4 | `[[6, 8]]` | ومن يشاق الله | — |
| `durra-nisa-marital-reconciliation` (corroboration) | 4:128 | `[[21, 29]]` | وان تحسنوا وتتقوا فان الله كان بما تعملون خبيرا | — |
| `durra-nisa-marital-reconciliation` (corroboration) | 4:129 | `[[15, 22]]` | وان تصلحوا وتتقوا فان الله كان غفورا رحيما | — |
| `milak-nisa-heavens-earth-endings` | 4:130 | `[[8, 11]]` | وكان الله واسعا حكيما | واسعا حكيما |
| `milak-nisa-heavens-earth-endings` | 4:131 | `[[1, 7], [21, 32]]` | ولله ما في السماوات وما في الارض / فان لله ما في السماوات وما في الارض وكان الله غنيا حميدا | غنيا حميدا |
| `milak-nisa-heavens-earth-endings` | 4:132 | `[[1, 10]]` | ولله ما في السماوات وما في الارض وكفى بالله وكيلا | وكفى بالله وكيلا |
| `durra-nisa-justice-witnesses` (corroboration) | 4:135 | `[[1, 8]]` | يا ايها الذين امنوا كونوا قوامين بالقسط شهداء لله | — |
| `durra-nisa-justice-witnesses` (corroboration) | 5:8 | `[[1, 8]]` | يا ايها الذين امنوا كونوا قوامين لله شهداء بالقسط | — |
| `milak-nisa-guidance-way` | 4:137 | `[[13, 20]]` | لم يكن الله ليغفر لهم ولا ليهديهم سبيلا | سبيلا |
| `milak-nisa-guidance-way` | 4:168 | `[[5, 12]]` | لم يكن الله ليغفر لهم ولا ليهديهم طريقا | طريقا |
| `durra-nisa-disclose-conceal` (corroboration) | 4:149 | `[[1, 5]]` | ان تبدوا خيرا او تخفوه | — |
| `durra-nisa-disclose-conceal` (corroboration) | 33:54 | `[[1, 5]]` | ان تبدوا شييا او تخفوه | — |
| `milak-maidah-lawful-livestock` | 5:1 | `[[6, 9]]` | احلت لكم بهيمة الانعام | بهيمة |
| `milak-maidah-lawful-livestock` | 22:30 | `[[11, 13]]` | واحلت لكم الانعام | — |
| `milak-maidah-seeking-bounty` | 5:2 | `[[19, 23]]` | يبتغون فضلا من ربهم ورضوانا | ربهم |
| `milak-maidah-seeking-bounty` | 48:29 | `[[14, 18]]` | يبتغون فضلا من الله ورضوانا | الله |
| `milak-maidah-seeking-bounty` | 59:8 | `[[8, 12]]` | يبتغون فضلا من الله ورضوانا | الله |
| `milak-maidah-hatred-justice` | 5:2 | `[[27, 37]]` | ولا يجرمنكم شنان قوم ان صدوكم عن المسجد الحرام ان تعتدوا | ان صدوكم عن المسجد الحرام / ان تعتدوا |
| `milak-maidah-hatred-justice` | 5:8 | `[[9, 15]]` | ولا يجرمنكم شنان قوم على الا تعدلوا | على الا تعدلوا |
| `milak-maidah-completing-favor` | 5:6 | `[[57, 61]]` | وليتم نعمته عليكم لعلكم تشكرون | تشكرون |
| `milak-maidah-completing-favor` | 16:81 | `[[20, 25]]` | كذالك يتم نعمته عليكم لعلكم تسلمون | تسلمون |
| `durra-maidah-promised-forgiveness` (corroboration) | 5:9 | `[[1, 10]]` | وعد الله الذين امنوا وعملوا الصالحات لهم مغفرة واجر عظيم | — |
| `durra-maidah-promised-forgiveness` (corroboration) | 48:29 | `[[45, 54]]` | وعد الله الذين امنوا وعملوا الصالحات منهم مغفرة واجرا عظيما | — |
| `durra-maidah-distorting-words` (corroboration) | 5:13 | `[[8, 11]]` | يحرفون الكلم عن مواضعه | — |
| `durra-maidah-distorting-words` (corroboration) | 5:41 | `[[27, 31]]` | يحرفون الكلم من بعد مواضعه | — |
| `durra-maidah-messenger-clarifies` (corroboration) | 5:15 | `[[1, 16]]` | يا اهل الكتاب قد جاءكم رسولنا يبين لكم كثيرا مما كنتم تخفون من الكتاب ويعفو عن كثير | — |
| `durra-maidah-messenger-clarifies` (corroboration) | 5:19 | `[[1, 19]]` | يا اهل الكتاب قد جاءكم رسولنا يبين لكم على فترة من الرسل ان تقولوا ما جاءنا من بشير ولا نذير | — |
| `durra-maidah-who-can-avert` (corroboration) | 5:17 | `[[11, 18]]` | قل فمن يملك من الله شييا ان اراد | — |
| `durra-maidah-who-can-avert` (corroboration) | 48:11 | `[[17, 25]]` | قل فمن يملك لكم من الله شييا ان اراد | — |
| `durra-maidah-dominion-conclusions` (corroboration) | 5:17 | `[[29, 42]]` | ولله ملك السماوات والارض وما بينهما يخلق ما يشاء والله على كل شيء قدير | — |
| `durra-maidah-dominion-conclusions` (corroboration) | 5:18 | `[[23, 30]]` | ولله ملك السماوات والارض وما بينهما واليه المصير | — |
| `durra-maidah-moses-reminds` (corroboration) | 5:20 | `[[1, 9]]` | واذ قال موسى لقومه يا قوم اذكروا نعمة الله عليكم | — |
| `durra-maidah-moses-reminds` (corroboration) | 14:6 | `[[1, 8]]` | واذ قال موسى لقومه اذكروا نعمة الله عليكم | — |
| `milak-maidah-punishment-forgiveness` | 5:40 | `[[6, 19]]` | ملك السماوات والارض يعذب من يشاء ويغفر لمن يشاء والله على كل شيء قدير | يعذب من يشاء ويغفر لمن يشاء / والله على كل شيء قدير |
| `milak-maidah-punishment-forgiveness` | 48:14 | `[[2, 14]]` | ملك السماوات والارض يغفر لمن يشاء ويعذب من يشاء وكان الله غفورا رحيما | يغفر لمن يشاء ويعذب من يشاء / وكان الله غفورا رحيما |
| `durra-maidah-judgment-conclusions` (corroboration) | 5:44 | `[[33, 41]]` | ومن لم يحكم بما انزل الله فاولايك هم الكافرون | — |
| `durra-maidah-judgment-conclusions` (corroboration) | 5:45 | `[[23, 31]]` | ومن لم يحكم بما انزل الله فاولايك هم الظالمون | — |
| `durra-maidah-judgment-conclusions` (corroboration) | 5:47 | `[[8, 16]]` | ومن لم يحكم بما انزل الله فاولايك هم الفاسقون | — |
| `milak-maidah-following-messengers` | 5:46 | `[[1, 6]]` | وقفينا على اثارهم بعيسى ابن مريم | — |
| `milak-maidah-following-messengers` | 57:27 | `[[1, 9]]` | ثم قفينا على اثارهم برسلنا وقفينا بعيسى ابن مريم | برسلنا وقفينا |
| `milak-maidah-obey-and-beware` | 5:92 | `[[1, 13]]` | واطيعوا الله واطيعوا الرسول واحذروا فان توليتم فاعلموا انما على رسولنا البلاغ المبين | واحذروا / فاعلموا |
| `milak-maidah-obey-and-beware` | 64:12 | `[[1, 11]]` | واطيعوا الله واطيعوا الرسول فان توليتم فانما على رسولنا البلاغ المبين | — |
| `milak-maidah-forgiveness-mighty-wise` | 5:118 | `[[5, 11]]` | وان تغفر لهم فانك انت العزيز الحكيم | — |
| `milak-maidah-forgiveness-mighty-wise` | 60:5 | `[[7, 13]]` | واغفر لنا ربنا انك انت العزيز الحكيم | — |
| `durra-anam-denied-truth` (corroboration) | 6:5 | `[[1, 12]]` | فقد كذبوا بالحق لما جاءهم فسوف ياتيهم انباء ما كانوا به يستهزيون | — |
| `durra-anam-denied-truth` (corroboration) | 26:6 | `[[1, 8]]` | فقد كذبوا فسياتيهم انباء ما كانوا به يستهزيون | — |
| `milak-anam-seeing-conjunction` | 6:6 | `[[1, 15]]` | الم يروا كم اهلكنا من قبلهم من قرن مكناهم في الارض ما لم نمكن لكم | — |
| `milak-anam-seeing-conjunction` | 26:7 | `[[1, 11]]` | اولم يروا الى الارض كم انبتنا فيها من كل زوج كريم | اولم |
| `milak-anam-earlier-generations` | 6:6 | `[[3, 8]]` | كم اهلكنا من قبلهم من قرن | من |
| `milak-anam-earlier-generations` | 19:74 | `[[1, 5]]` | وكم اهلكنا قبلهم من قرن | — |
| `milak-anam-earlier-generations` | 19:98 | `[[1, 5]]` | وكم اهلكنا قبلهم من قرن | — |
| `milak-anam-earlier-generations` | 20:128 | `[[4, 8]]` | كم اهلكنا قبلهم من القرون | — |
| `milak-anam-earlier-generations` | 32:26 | `[[4, 9]]` | كم اهلكنا من قبلهم من القرون | من |
| `milak-anam-earlier-generations` | 36:31 | `[[3, 7]]` | كم اهلكنا قبلهم من القرون | — |
| `milak-anam-earlier-generations` | 38:3 | `[[1, 6]]` | كم اهلكنا من قبلهم من قرن | من |
| `milak-anam-earlier-generations` | 50:36 | `[[1, 5]]` | وكم اهلكنا قبلهم من قرن | — |
| `durra-anam-travel-and-look` (corroboration) | 6:11 | `[[1, 10]]` | قل سيروا في الارض ثم انظروا كيف كان عاقبة المكذبين | — |
| `durra-anam-travel-and-look` (corroboration) | 27:69 | `[[1, 9]]` | قل سيروا في الارض فانظروا كيف كان عاقبة المجرمين | — |
| `durra-anam-travel-and-look` (corroboration) | 29:20 | `[[1, 8]]` | قل سيروا في الارض فانظروا كيف بدا الخلق | — |
| `durra-anam-travel-and-look` (corroboration) | 30:42 | `[[1, 11]]` | قل سيروا في الارض فانظروا كيف كان عاقبة الذين من قبل | — |
| `milak-anam-clear-success` | 6:16 | `[[7, 9]]` | وذالك الفوز المبين | وذالك |
| `milak-anam-clear-success` | 45:30 | `[[10, 13]]` | ذالك هو الفوز المبين | هو |
| `durra-anam-harm-and-good` (corroboration) | 6:17 | `[[1, 17]]` | وان يمسسك الله بضر فلا كاشف له الا هو وان يمسسك بخير فهو على كل شيء قدير | — |
| `durra-anam-harm-and-good` (corroboration) | 10:107 | `[[1, 15]]` | وان يمسسك الله بضر فلا كاشف له الا هو وان يردك بخير فلا راد لفضله | — |
| `milak-anam-invented-lie` | 6:21 | `[[1, 14]]` | ومن اظلم ممن افترى على الله كذبا او كذب باياته انه لا يفلح الظالمون | كذبا / او كذب باياته / الظالمون |
| `milak-anam-invented-lie` | 6:93 | `[[1, 15]]` | ومن اظلم ممن افترى على الله كذبا او قال اوحي الي ولم يوح اليه شيء | كذبا / او قال اوحي الي ولم يوح اليه شيء |
| `milak-anam-invented-lie` | 7:37 | `[[1, 10]]` | فمن اظلم ممن افترى على الله كذبا او كذب باياته | كذبا / او كذب باياته |
| `milak-anam-invented-lie` | 10:17 | `[[1, 14]]` | فمن اظلم ممن افترى على الله كذبا او كذب باياته انه لا يفلح المجرمون | كذبا / او كذب باياته / المجرمون |
| `milak-anam-invented-lie` | 29:68 | `[[1, 12]]` | ومن اظلم ممن افترى على الله كذبا او كذب بالحق لما جاءه | كذبا / او كذب بالحق لما جاءه |
| `milak-anam-invented-lie` | 61:7 | `[[1, 11]]` | ومن اظلم ممن افترى على الله الكذب وهو يدعى الى الاسلام | الكذب / وهو يدعى الى الاسلام |
| `durra-anam-listeners-number` (corroboration) | 6:25 | `[[1, 4]]` | ومنهم من يستمع اليك | — |
| `durra-anam-listeners-number` (corroboration) | 10:42 | `[[1, 4]]` | ومنهم من يستمعون اليك | — |
| `milak-anam-worldly-life` | 6:29 | `[[1, 9]]` | وقالوا ان هي الا حياتنا الدنيا وما نحن بمبعوثين | وما نحن بمبعوثين |
| `milak-anam-worldly-life` | 23:37 | `[[1, 10]]` | ان هي الا حياتنا الدنيا نموت ونحيا وما نحن بمبعوثين | نموت ونحيا / وما نحن بمبعوثين |
| `milak-anam-worldly-life` | 45:24 | `[[1, 12]]` | وقالوا ما هي الا حياتنا الدنيا نموت ونحيا وما يهلكنا الا الدهر | نموت ونحيا / وما يهلكنا الا الدهر |
| `milak-anam-play-and-diversion` | 6:32 | `[[1, 6]]` | وما الحياة الدنيا الا لعب ولهو | لعب ولهو |
| `milak-anam-play-and-diversion` | 6:70 | `[[1, 9]]` | وذر الذين اتخذوا دينهم لعبا ولهوا وغرتهم الحياة الدنيا | لعبا ولهوا |
| `milak-anam-play-and-diversion` | 7:51 | `[[1, 8]]` | الذين اتخذوا دينهم لهوا ولعبا وغرتهم الحياة الدنيا | لهوا ولعبا |
| `milak-anam-play-and-diversion` | 29:64 | `[[1, 7]]` | وما هاذه الحياة الدنيا الا لهو ولعب | لهو ولعب |
| `milak-anam-play-and-diversion` | 47:36 | `[[1, 5]]` | انما الحياة الدنيا لعب ولهو | لعب ولهو |
| `milak-anam-play-and-diversion` | 57:20 | `[[1, 6]]` | اعلموا انما الحياة الدنيا لعب ولهو | لعب ولهو |
| `durra-yusuf-abode-hereafter` (corroboration) | 6:32 | `[[7, 13]]` | وللدار الاخرة خير للذين يتقون افلا تعقلون | — |
| `durra-yusuf-abode-hereafter` (corroboration) | 7:169 | `[[34, 40]]` | والدار الاخرة خير للذين يتقون افلا تعقلون | — |
| `durra-yusuf-abode-hereafter` (corroboration) | 12:109 | `[[23, 29]]` | ولدار الاخرة خير للذين اتقوا افلا تعقلون | — |
| `milak-anam-requested-signs` | 6:37 | `[[1, 7]]` | وقالوا لولا نزل عليه اية من ربه | نزل / اية |
| `milak-anam-requested-signs` | 29:50 | `[[1, 7]]` | وقالوا لولا انزل عليه ايات من ربه | انزل / ايات |
| `durra-anam-consider-address` (corroboration) | 6:40 | `[[1, 15]]` | قل ارايتكم ان اتاكم عذاب الله او اتتكم الساعة اغير الله تدعون ان كنتم صادقين | — |
| `durra-anam-consider-address` (corroboration) | 6:46 | `[[1, 16]]` | قل ارايتم ان اخذ الله سمعكم وابصاركم وختم على قلوبكم من الاه غير الله ياتيكم به | — |
| `durra-anam-consider-address` (corroboration) | 6:47 | `[[1, 14]]` | قل ارايتكم ان اتاكم عذاب الله بغتة او جهرة هل يهلك الا القوم الظالمون | — |
| `durra-anam-consider-address` (corroboration) | 10:50 | `[[1, 12]]` | قل ارايتم ان اتاكم عذابه بياتا او نهارا ماذا يستعجل منه المجرمون | — |
| `milak-anam-supplication` | 6:42 | `[[7, 11]]` | فاخذناهم بالباساء والضراء لعلهم يتضرعون | يتضرعون |
| `milak-anam-supplication` | 7:94 | `[[8, 13]]` | اخذنا اهلها بالباساء والضراء لعلهم يضرعون | يضرعون |
| `milak-anam-not-an-angel` | 6:50 | `[[2, 15]]` | لا اقول لكم عندي خزاين الله ولا اعلم الغيب ولا اقول لكم اني ملك | لكم |
| `milak-anam-not-an-angel` | 11:31 | `[[1, 13]]` | ولا اقول لكم عندي خزاين الله ولا اعلم الغيب ولا اقول اني ملك | — |
| `milak-anam-reminder-worlds` | 6:90 | `[[12, 16]]` | ان هو الا ذكرى للعالمين | ذكرى |
| `milak-anam-reminder-worlds` | 81:27 | `[[1, 5]]` | ان هو الا ذكر للعالمين | ذكر |
| `milak-anam-guarding-prayers` | 6:92 | `[[19, 22]]` | وهم على صلاتهم يحافظون | صلاتهم |
| `milak-anam-guarding-prayers` | 23:9 | `[[1, 5]]` | والذين هم على صلواتهم يحافظون | صلواتهم |
| `milak-anam-guarding-prayers` | 70:34 | `[[1, 5]]` | والذين هم على صلاتهم يحافظون | صلاتهم |
| `milak-anam-coming-alone` | 6:94 | `[[1, 7]]` | ولقد جيتمونا فرادى كما خلقناكم اول مرة | فرادى |
| `milak-anam-coming-alone` | 18:48 | `[[5, 10]]` | لقد جيتمونا كما خلقناكم اول مرة | — |
| `durra-anam-signs-audience` (corroboration) | 6:97 | `[[12, 16]]` | قد فصلنا الايات لقوم يعلمون | — |
| `durra-anam-signs-audience` (corroboration) | 6:98 | `[[9, 13]]` | قد فصلنا الايات لقوم يفقهون | — |
| `durra-anam-signs-audience` (corroboration) | 6:99 | `[[39, 44]]` | ان في ذالكم لايات لقوم يومنون | — |
| `milak-anam-fruit-similarity` | 6:99 | `[[28, 38]]` | والزيتون والرمان مشتبها وغير متشابه انظروا الى ثمره اذا اثمر وينعه | مشتبها / انظروا الى / وينعه |
| `milak-anam-fruit-similarity` | 6:141 | `[[12, 25]]` | والزيتون والرمان متشابها وغير متشابه كلوا من ثمره اذا اثمر واتوا حقه يوم حصاده | متشابها / كلوا من / واتوا حقه يوم حصاده |
| `durra-anam-creator-order` (corroboration) | 6:102 | `[[1, 10]]` | ذالكم الله ربكم لا الاه الا هو خالق كل شيء | — |
| `durra-anam-creator-order` (corroboration) | 40:62 | `[[1, 10]]` | ذالكم الله ربكم خالق كل شيء لا الاه الا هو | — |
| `durra-anam-if-he-willed` (corroboration) | 6:112 | `[[16, 23]]` | ولو شاء ربك ما فعلوه فذرهم وما يفترون | — |
| `durra-anam-if-he-willed` (corroboration) | 6:137 | `[[13, 20]]` | ولو شاء الله ما فعلوه فذرهم وما يفترون | — |
| `milak-anam-knowing-strayers` | 6:117 | `[[1, 8]]` | ان ربك هو اعلم من يضل عن سبيله | يضل |
| `milak-anam-knowing-strayers` | 53:30 | `[[5, 12]]` | ان ربك هو اعلم بمن ضل عن سبيله | بمن ضل |
| `milak-anam-knowing-strayers` | 68:7 | `[[1, 8]]` | ان ربك هو اعلم بمن ضل عن سبيله | بمن ضل |
| `durra-anam-deeds-adorned` (corroboration) | 6:122 | `[[19, 24]]` | كذالك زين للكافرين ما كانوا يعملون | — |
| `durra-anam-deeds-adorned` (corroboration) | 10:12 | `[[22, 27]]` | كذالك زين للمسرفين ما كانوا يعملون | — |
| `durra-anam-towns-inhabitants` (corroboration) | 6:131 | `[[1, 10]]` | ذالك ان لم يكن ربك مهلك القرى بظلم واهلها غافلون | — |
| `durra-anam-towns-inhabitants` (corroboration) | 11:117 | `[[1, 8]]` | وما كان ربك ليهلك القرى بظلم واهلها مصلحون | — |
| `durra-anam-act-you-will-know` (corroboration) | 6:135 | `[[1, 9]]` | قل يا قوم اعملوا على مكانتكم اني عامل فسوف تعلمون | — |
| `durra-anam-act-you-will-know` (corroboration) | 11:93 | `[[1, 8]]` | ويا قوم اعملوا على مكانتكم اني عامل سوف تعلمون | — |
| `durra-anam-act-you-will-know` (corroboration) | 39:39 | `[[1, 9]]` | قل يا قوم اعملوا على مكانتكم اني عامل فسوف تعلمون | — |
| `durra-anam-if-allah-willed` (corroboration) | 6:148 | `[[4, 14]]` | لو شاء الله ما اشركنا ولا اباونا ولا حرمنا من شيء | — |
| `durra-anam-if-allah-willed` (corroboration) | 16:35 | `[[4, 21]]` | لو شاء الله ما عبدنا من دونه من شيء نحن ولا اباونا ولا حرمنا من دونه من شيء | — |
| `durra-anam-children-provision` (corroboration) | 6:151 | `[[14, 21]]` | ولا تقتلوا اولادكم من املاق نحن نرزقكم واياهم | — |
| `durra-anam-children-provision` (corroboration) | 17:31 | `[[1, 8]]` | ولا تقتلوا اولادكم خشية املاق نحن نرزقهم واياكم | — |
| `durra-anam-commandments-endings` (corroboration) | 6:151 | `[[38, 42]]` | ذالكم وصاكم به لعلكم تعقلون | — |
| `durra-anam-commandments-endings` (corroboration) | 6:152 | `[[31, 35]]` | ذالكم وصاكم به لعلكم تذكرون | — |
| `durra-anam-commandments-endings` (corroboration) | 6:153 | `[[13, 17]]` | ذالكم وصاكم به لعلكم تتقون | — |
| `milak-anam-first-believers` | 6:163 | `[[6, 8]]` | وانا اول المسلمين | المسلمين |
| `milak-anam-first-believers` | 7:143 | `[[39, 41]]` | وانا اول المومنين | المومنين |
| `durra-fatir-successors-earth` (corroboration) | 6:165 | `[[1, 5]]` | وهو الذي جعلكم خلايف الارض | — |
| `durra-fatir-successors-earth` (corroboration) | 35:39 | `[[1, 6]]` | هو الذي جعلكم خلايف في الارض | — |
| `milak-anam-swift-punishment` | 6:165 | `[[15, 21]]` | ان ربك سريع العقاب وانه لغفور رحيم | — |
| `milak-anam-swift-punishment` | 7:167 | `[[13, 19]]` | ان ربك لسريع العقاب وانه لغفور رحيم | لسريع |

## Independent check

Independently re-read Shamela page IDs 91–170 against every new object and every claimed corroboration, decoded all member ranges and diffs with `tools.dataset.read_words`, checked all 80 raw HTML titles, and compared every pre-existing object and its relative order with `HEAD`. The raw titles uniformly give volume 1 and printed pages 97–176. The initially interleaved layout made Git's heuristic render unchanged repetitive lines as delete/add matches, so the new objects were mechanically grouped ahead of each file's unchanged original array. The final default diff contains additions only; all 38 pre-existing objects in the three changed files are byte-for-byte equal as parsed JSON objects to their `HEAD` versions, and their relative order is unchanged.

### New-entry results

| Entry | Independent result |
| --- | --- |
| `milak-nisa-single-soul` | OK — exactly 4:1, 7:189, 39:6; ranges cover the three spouse-creation clauses and diffs are limited to the named خلق/جعل and و/ثم distinctions. |
| `milak-nisa-provision-clothing` | OK — exactly 4:5, 4:8; only the explicitly added `واكسوهم` is highlighted. |
| `milak-nisa-gardens-reward` | OK — all and only the thirteen passages enumerated by the author; contextual preceding verses are excluded, and diffs are limited to the named `أبدا`, رضوان الله, and `أولئك حزب الله` material. |
| `milak-nisa-indecency-loathing` | OK — exactly 4:22, 17:32; only `ومقتا` is highlighted. |
| `milak-nisa-chastity` | OK — exactly 4:25, 5:5; the cited feminine/masculine forms and coordinates agree with the text and word table. |
| `milak-nisa-witness-order` | OK — exactly 4:41, 16:89; the reordered `شهيدا` / `على هؤلاء` spans are correct. |
| `milak-nisa-tayammum` | OK — exactly 4:43, 5:6; `منه` and the two explicitly contrasted conclusions are correctly bounded. |
| `milak-nisa-come-to-revelation` | OK — exactly 4:61, 5:104; the context pins 5:104 despite the source's false omission claim, and the conservative no-diff treatment and note are correct for the checked Hafs text. |
| `milak-nisa-truest-speech` | OK — exactly 4:87, 4:122; only `حديثا` / `قيلا` is highlighted. |
| `milak-nisa-heavens-earth-endings` | OK — exactly 4:130–132; both occurrences in 4:131 are covered and only the three named endings are highlighted. |
| `milak-nisa-guidance-way` | OK — exactly 4:137, 4:168; only `سبيلا` / `طريقا` is highlighted. |
| `milak-maidah-lawful-livestock` | OK — exactly 5:1, 22:30; only the named additional `بهيمة` is highlighted. |
| `milak-maidah-seeking-bounty` | OK — exactly 5:2, 48:29, 59:8; `ربهم` / `الله` coordinates are correct. |
| `milak-maidah-hatred-justice` | OK — exactly the two clauses in 5:2 and 5:8; the stated cause and the `أن تعتدوا` / `على ألا تعدلوا` contrast are the only diffs. |
| `milak-maidah-completing-favor` | OK — exactly 5:6, 16:81; only `تشكرون` / `تسلمون` is highlighted. |
| `milak-maidah-punishment-forgiveness` | OK — exactly 5:40, 48:14; both the named order reversal and conclusions are correctly highlighted. |
| `milak-maidah-following-messengers` | OK — exactly 5:46, 57:27; the diff conservatively marks the expressly added intervening messengers wording. |
| `milak-maidah-obey-and-beware` | OK — exactly 5:92, 64:12; only `واحذروا` and `فاعلموا` are highlighted. |
| `milak-maidah-forgiveness-mighty-wise` | OK — exactly 5:118, 60:5; the shared mighty/wise ending is the comparison and no lexical diff is asserted. |
| `milak-anam-seeing-conjunction` | OK — exactly 6:6, 26:7; only the explicitly named initial waw is highlighted. |
| `milak-anam-earlier-generations` | OK — the separate item-2 فصل contains exactly the listed eight places; the three occurrences of `من` before `قبلهم` are correctly highlighted. |
| `milak-anam-clear-success` | OK — exactly 6:16, 45:30; the waw-bearing app cell and added `هو` are correct. |
| `milak-anam-invented-lie` | OK — exactly 6:21, 6:93, 7:37, 10:17, 29:68, 61:7; the detailed discussion resolves the source's conflated opening wording, and the highlighted attached clauses, endings, and definite/indefinite lie forms are explicit. |
| `milak-anam-worldly-life` | OK — exactly 6:29, 23:37, 45:24; the added life/death phrase and the two named conclusions are correctly highlighted. |
| `milak-anam-play-and-diversion` | OK — exactly the six passages named by the author; the play/diversion order is correctly highlighted throughout. |
| `milak-anam-requested-signs` | OK — exactly 6:37, 29:50; the verb and singular/plural sign forms match the supplied Hafs table and the named reading. |
| `milak-anam-supplication` | OK — exactly 6:42, 7:94; only the unassimilated/assimilated verb forms are highlighted. |
| `milak-anam-not-an-angel` | OK — exactly 6:50, 11:31; the second `لكم` in 6:50 is the correctly pinned added word. |
| `milak-anam-reminder-worlds` | OK — exactly 6:90, 81:27; only `ذكرى` / `ذكر` is highlighted. |
| `milak-anam-guarding-prayers` | OK — exactly 6:92, 23:9, 70:34; the singular/plural prayer noun is correctly highlighted, and 70:34 is the matching guarding clause. |
| `milak-anam-coming-alone` | OK — exactly 6:94, 18:48; only `فرادى` is highlighted. |
| `milak-anam-fruit-similarity` | OK — exactly the two clauses in 6:99 and 6:141; the adjective, look/eat commands, ripening, and harvest-right wording are correctly and conservatively bounded. |
| `milak-anam-knowing-strayers` | OK — exactly 6:117, 53:30, 68:7; the added ba and present/past verb distinction are correctly represented. |
| `milak-anam-first-believers` | OK — exactly 6:163, 7:143; only `المسلمين` / `المؤمنين` is highlighted. |
| `milak-anam-swift-punishment` | OK — exactly 6:165, 7:167; only the emphatic-lam app cell in 7:167 is highlighted. |

### Corroborations, coverage, and final counts

All 28 objects in `corr-b3.json` were independently checked and retained unchanged: `durra-nisa-shirk-conclusion`, `durra-hashr-opposition`, `durra-nisa-marital-reconciliation`, `durra-nisa-justice-witnesses`, `durra-nisa-disclose-conceal`, `durra-maidah-promised-forgiveness`, `durra-maidah-distorting-words`, `durra-maidah-messenger-clarifies`, `durra-maidah-who-can-avert`, `durra-maidah-dominion-conclusions`, `durra-maidah-moses-reminds`, `durra-maidah-judgment-conclusions`, `durra-anam-denied-truth`, `durra-anam-travel-and-look`, `durra-anam-harm-and-good`, `durra-anam-listeners-number`, `durra-yusuf-abode-hereafter`, `durra-anam-consider-address`, `durra-anam-signs-audience`, `durra-anam-creator-order`, `durra-anam-if-he-willed`, `durra-anam-deeds-adorned`, `durra-anam-towns-inhabitants`, `durra-anam-act-you-will-know`, `durra-anam-if-allah-willed`, `durra-anam-children-provision`, `durra-anam-commandments-endings`, and `durra-fatir-successors-earth`. For each, the existing ayah set exactly equals the set compared in the cited Milak item and the locator is correct. No corroboration was removed, and no new entry has an ayah set identical to a pre-change entry.

The numbered-discussion scan independently found all 16 النساء items, all 15 المائدة items, and all 31 الأنعام items, plus the separate comparison فصل within الأنعام item 2. The other فصل on page ID 154 is grammatical analysis of the already represented item 12 rather than a new comparison. No numbered item or eligible comparison group was missed, so no entry was added or removed during this check.

Final checked batch counts: 35 new verified entries with 101 members (11 النساء, 8 المائدة, 16 الأنعام); 33 entries have book-evidenced diffs and 2 intentionally have none; 28 exact-set corroborations remain; 63 eligible comparison groups arise from 62 numbered discussions. The working dataset remains 330 entries total, with 295 pre-existing entries unchanged. Independent-check data corrections: 0. Corroboration changes: 0. Missed items added: 0.

Independent gates: the required validator passed with `Validated 330 entries against private word table`. The unmodified pytest invocation first produced 27 passes and the sole permitted sibling-checkout path failure. A temporary untracked plugin changed only `tests.test_dataset.WORDS` to `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`; with `PYTEST_ADDOPTS='-p milak_b3_pytest'`, the requested pytest command passed on the final layout with `28 passed in 8.15s`. The temporary plugin was then deleted; no tracked test or code file was edited.


---

# Milak al-Tawil — b4 — 2026-12-11

Worktree: batch 4 dataset worktree.

Read all author text on Shamela 1419 page IDs 171–246. These pages contain the complete chapters الأعراف، الأنفال، التوبة، يونس. The final Yunus discussion ends on page ID 246. Every discussion beginning in the assigned range is accounted for below.

## Counts

- 47 primary discussions found: 26 الأعراف, 1 الأنفال, 9 التوبة, 11 يونس. The sole الأنفال discussion is unnumbered in the source; its locator uses item 1. The first التوبة discussion calls itself the first discussion.
- 58 comparison groups recorded after separating comparisons involving different phrases or places and combining connected questions where appropriate.
- 26 new verified entries: 16 الأعراف, 4 التوبة, 6 يونس. All 26 have explicitly book-sourced diffs.
- 92 new member records; 86 have diffs. The other six intentionally have no highlights.
- 32 corroborations of 32 distinct existing entries, written to `corr-b4.json`. No existing entry was changed or given a new source.
- 0 skipped primary discussions and 0 unresolved place identifications.
- Dataset total after additions: 321 entries (295 pre-existing + 26 new).

## Sources and coordinates

Every new entry uses the exact requested Arabic bibliography string and source id `milak`. Raw HTML titles were checked across every cited span: all are volume 1. Printed pages run from 177 to 252 (page_id + 6). Locators retain the author’s item number, printed-page span, and Shamela page IDs. Subgroups use the full discussion span except a few self-contained follow-ups with a narrower span.

Every new range and diff was derived by exact, unique phrase matching against the cell dictionaries returned by `tools.dataset.read_words` on `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Diff matching was restricted to the selected member range; the repeated min in 10:61 was resolved by its immediate context. All decoded ranges and highlights were then reviewed. The existing member ranges for every corroboration were also decoded and checked. Attached conjunctions and multi-token cells remain whole app cells.

## Every skip

None. Every one of the 47 primary discussions compares identifiable Quran passages. Rhetorical questions about the general explanation, narrative background, and verses quoted only as evidence for an explanation were not treated as independent comparison groups.

## New entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-araf-iblis-refusal` | vol. 1, pp. 177-178, item 1; Shamela 1419 page 171-172 | 7:12, 7:13, 15:32, 15:33, 15:34 | yes |
| `milak-araf-iblis-respite` | vol. 1, pp. 178-179, item 2; Shamela 1419 page 172-173 | 7:14, 7:15, 15:36, 15:37, 15:38, 38:79, 38:80, 38:81 | yes |
| `milak-araf-iblis-temptation` | vol. 1, pp. 179-180, item 3; Shamela 1419 page 173-174 | 7:16, 7:17, 15:39, 15:40 | yes |
| `milak-araf-curse-particle` | vol. 1, pp. 181-182, item 5; Shamela 1419 page 175-176 | 7:44, 11:18 | yes |
| `milak-araf-winds-rain-revival` | vol. 1, pp. 182-189, item 6; Shamela 1419 page 176-183 | 7:57, 25:48, 25:49, 30:48, 35:9 | yes |
| `milak-araf-noah-mission-warning` | vol. 1, pp. 189-192, item 7; Shamela 1419 page 183-186 | 7:59, 11:25, 11:26, 23:23 | yes |
| `milak-araf-chiefs-disbelief` | vol. 1, p. 198, item 9; Shamela 1419 page 192 | 7:60, 7:66 | yes |
| `milak-araf-dwelling-number` | vol. 1, pp. 200-202, item 12; Shamela 1419 page 194-196 | 7:78, 7:91, 11:65, 11:94 | yes |
| `milak-araf-messages-number` | vol. 1, pp. 202-205, item 13; Shamela 1419 page 196-199 | 7:62, 7:68, 7:79, 7:93 | yes |
| `milak-araf-lot-indecency` | vol. 1, pp. 205-211, item 14; Shamela 1419 page 199-205 | 7:80, 27:54, 29:28 | yes |
| `milak-araf-lot-rebuke` | vol. 1, pp. 205-211, item 14; Shamela 1419 page 199-205 | 7:81, 27:55, 29:29 | yes |
| `milak-araf-lot-wife` | vol. 1, pp. 205-211, item 14; Shamela 1419 page 199-205 | 7:83, 15:60, 27:57 | yes |
| `milak-araf-lot-rain` | vol. 1, pp. 205-211, item 14; Shamela 1419 page 199-205 | 7:84, 27:58 | yes |
| `milak-araf-denial-sealing-recompense` | vol. 1, pp. 212-214, item 16; Shamela 1419 page 206-208 | 7:101, 10:13, 10:74 | yes |
| `milak-araf-expulsion-by-magic` | vol. 1, pp. 214-217, item 17; Shamela 1419 page 208-211 | 7:110, 26:35 | yes |
| `milak-araf-sorcerers-gathering` | vol. 1, pp. 214-217, item 17; Shamela 1419 page 208-211 | 7:113, 26:38, 26:39, 26:40, 26:41 | yes |
| `milak-tawbah-repentance-attributes` | vol. 1, pp. 226-227, item 1; Shamela 1419 page 220-221 | 9:15, 9:27 | yes |
| `milak-tawbah-unguided-people` | vol. 1, pp. 227-228, item 2; Shamela 1419 page 221-222 | 9:19, 9:24, 9:37, 9:80 | yes |
| `milak-tawbah-knowing-witnessing-lies` | vol. 1, pp. 229-230, item 4; Shamela 1419 page 223-224 | 9:42, 9:107, 59:11, 63:1 | yes |
| `milak-tawbah-abraham-attributes-order` | vol. 1, p. 236, item 9; Shamela 1419 page 230 | 9:114, 11:75 | yes |
| `milak-yunus-book-openings` | vol. 1, pp. 237-240, item 1; Shamela 1419 page 231-234 | 10:1, 12:1, 31:1, 31:2 | yes |
| `milak-yunus-harm-benefit-order` | vol. 1, p. 240, item 2; Shamela 1419 page 234 | 10:18, 21:66, 25:55 | yes |
| `milak-yunus-provision-heaven-number` | vol. 1, pp. 240-241, item 3; Shamela 1419 page 234-235 | 10:31, 34:24 | yes |
| `milak-yunus-heavens-relative-pronouns` | vol. 1, pp. 243-244, item 5; Shamela 1419 page 237-238 | 10:55, 10:66, 10:68 | yes |
| `milak-yunus-judgment-justice-truth` | vol. 1, pp. 244-246, item 6; Shamela 1419 page 238-240 | 10:47, 10:54, 39:69, 39:75 | yes |
| `milak-yunus-earth-heaven-order` | vol. 1, pp. 246-248, item 8; Shamela 1419 page 240-242 | 10:61, 14:38, 27:75, 34:3, 34:22 | yes |

## Corroborations

These exact ayah-set matches are recorded only in `corr-b4.json`. The diff column describes the existing entry and does not claim that its existing highlights were edited or newly sourced to Milak.

| Entry id | Milak locator | Members | Existing diff yes/no |
| --- | --- | --- | --- |
| `durra-anfal-taste-punishment` | vol. 1, pp. 180-181, item 4; Shamela 1419 page 174-175 | 7:39, 8:35 | yes |
| `durra-araf-afterlife-emphasis` | vol. 1, pp. 181-182, item 5; Shamela 1419 page 175-176 | 7:45, 11:19 | yes |
| `durra-araf-chiefs-response` | vol. 1, pp. 192-196, item 8; Shamela 1419 page 186-190 | 7:60, 11:27, 23:24 | yes |
| `durra-araf-sincere-adviser` | vol. 1, pp. 196-198, item 9; Shamela 1419 page 190-192 | 7:62, 7:68 | yes |
| `durra-araf-noah-rescue` | vol. 1, pp. 198-200, item 10; Shamela 1419 page 192-194 | 7:64, 10:73 | yes |
| `durra-araf-she-camel-warning` | vol. 1, p. 200, item 11; Shamela 1419 page 194 | 7:73, 11:64, 26:156 | yes |
| `durra-araf-shuayb-punishment` | vol. 1, pp. 201-202, item 12; Shamela 1419 page 195-196 | 7:91, 11:94, 26:189 | yes |
| `durra-araf-lot-peoples-answers` | vol. 1, pp. 205-211, item 14; Shamela 1419 page 199-205 | 7:82, 27:56, 29:29 | yes |
| `durra-hud-shuayb-said` | vol. 1, pp. 211-212, item 15; Shamela 1419 page 205-206 | 7:85, 11:84, 29:36 | yes |
| `durra-araf-pharaoh-chiefs-speaker` | vol. 1, pp. 214-217, item 17; Shamela 1419 page 208-211 | 7:109, 26:34 | yes |
| `durra-araf-send-gatherers` | vol. 1, pp. 214-217, item 17; Shamela 1419 page 208-211 | 7:111, 26:36 | yes |
| `durra-araf-promised-proximity` | vol. 1, pp. 217-218, item 18; Shamela 1419 page 211-212 | 7:114, 26:42 | yes |
| `durra-araf-sorcerers-arrival` | vol. 1, pp. 217-218, item 18; Shamela 1419 page 211-212 | 7:113, 26:41 | yes |
| `durra-araf-first-to-throw` | vol. 1, p. 218, item 19; Shamela 1419 page 212 | 7:115, 20:65 | yes |
| `durra-araf-lord-moses-aaron` | vol. 1, pp. 218-219, item 20; Shamela 1419 page 212-213 | 7:121, 7:122, 20:70, 26:47, 26:48 | yes |
| `durra-araf-pharaoh-belief-rebuke` | vol. 1, pp. 219-220, item 21; Shamela 1419 page 213-214 | 7:123, 20:71, 26:49 | yes |
| `durra-araf-pharaoh-threat` | vol. 1, p. 220, item 22; Shamela 1419 page 214 | 7:123, 7:124, 20:71, 26:49 | yes |
| `durra-araf-crucifixion-conjunction` | vol. 1, p. 221, item 23; Shamela 1419 page 215 | 7:124, 20:71, 26:49 | yes |
| `durra-araf-return-without-harm` | vol. 1, pp. 221-222, item 24; Shamela 1419 page 215-216 | 7:125, 26:50 | yes |
| `durra-araf-benefit-harm-order` | vol. 1, pp. 222-223, item 25; Shamela 1419 page 216-217 | 7:188, 10:49 | yes |
| `durra-araf-refuge-hearing-knowing` | vol. 1, pp. 223-224, item 26; Shamela 1419 page 217-218 | 7:200, 41:36 | yes |
| `durra-anfal-striving-order` | vol. 1, p. 225, item 1; Shamela 1419 page 219 | 8:72, 9:20 | yes |
| `durra-baraah-extinguishing-light` | vol. 1, pp. 228-229, item 3; Shamela 1419 page 222-223 | 9:32, 61:8 | yes |
| `durra-baraah-disbelief-preposition` | vol. 1, pp. 230-231, item 5; Shamela 1419 page 224-225 | 9:54, 9:80, 9:84 | yes |
| `durra-baraah-wealth-children` | vol. 1, pp. 231-232, item 6; Shamela 1419 page 225-226 | 9:55, 9:85 | yes |
| `durra-baraah-sealed-hearts` | vol. 1, pp. 232-233, item 7; Shamela 1419 page 226-227 | 9:87, 9:93 | yes |
| `durra-baraah-deeds-return` | vol. 1, pp. 233-236, item 8; Shamela 1419 page 227-230 | 9:94, 9:105 | yes |
| `durra-yunus-word-fulfilled` | vol. 1, pp. 241-243, item 4; Shamela 1419 page 235-237 | 10:33, 40:6 | yes |
| `durra-mumin-most-people-ungrateful` | vol. 1, p. 246, item 7; Shamela 1419 page 240 | 10:60, 40:61 | yes |
| `durra-jathiyah-israel-disagreement` | vol. 1, pp. 248-250, item 9; Shamela 1419 page 242-244 | 10:93, 45:16, 45:17 | yes |
| `durra-yunus-commanded-faith` | vol. 1, pp. 250-251, item 10; Shamela 1419 page 244-245 | 10:104, 27:91 | yes |
| `durra-yunus-guidance-straying` | vol. 1, pp. 251-252, item 11; Shamela 1419 page 245-246 | 10:108, 27:92 | yes |

## Inventory of all primary discussions

| Chapter | Item | Shamela pages | Disposition / entry ids |
| --- | ---: | --- | --- |
| الأعراف | 1 | 171-172 | new: `milak-araf-iblis-refusal` |
| الأعراف | 2 | 172-173 | new: `milak-araf-iblis-respite` |
| الأعراف | 3 | 173-174 | new: `milak-araf-iblis-temptation` |
| الأعراف | 4 | 174-175 | corroboration: `durra-anfal-taste-punishment` |
| الأعراف | 5 | 175-176 | corroboration: `durra-araf-afterlife-emphasis`; new: `milak-araf-curse-particle` |
| الأعراف | 6 | 176-183 | new: `milak-araf-winds-rain-revival` |
| الأعراف | 7 | 183-186 | new: `milak-araf-noah-mission-warning` |
| الأعراف | 8 | 186-190 | corroboration: `durra-araf-chiefs-response` |
| الأعراف | 9 | 190-192, 192 | corroboration: `durra-araf-sincere-adviser`; new: `milak-araf-chiefs-disbelief` |
| الأعراف | 10 | 192-194 | corroboration: `durra-araf-noah-rescue` |
| الأعراف | 11 | 194 | corroboration: `durra-araf-she-camel-warning` |
| الأعراف | 12 | 194-196, 195-196 | new: `milak-araf-dwelling-number`; corroboration: `durra-araf-shuayb-punishment` |
| الأعراف | 13 | 196-199 | new: `milak-araf-messages-number` |
| الأعراف | 14 | 199-205 | new: `milak-araf-lot-indecency`; new: `milak-araf-lot-rebuke`; corroboration: `durra-araf-lot-peoples-answers`; new: `milak-araf-lot-wife`; new: `milak-araf-lot-rain` |
| الأعراف | 15 | 205-206 | corroboration: `durra-hud-shuayb-said` |
| الأعراف | 16 | 206-208 | new: `milak-araf-denial-sealing-recompense` |
| الأعراف | 17 | 208-211 | corroboration: `durra-araf-pharaoh-chiefs-speaker`; new: `milak-araf-expulsion-by-magic`; corroboration: `durra-araf-send-gatherers`; new: `milak-araf-sorcerers-gathering` |
| الأعراف | 18 | 211-212 | corroboration: `durra-araf-promised-proximity`; corroboration: `durra-araf-sorcerers-arrival` |
| الأعراف | 19 | 212 | corroboration: `durra-araf-first-to-throw` |
| الأعراف | 20 | 212-213 | corroboration: `durra-araf-lord-moses-aaron` |
| الأعراف | 21 | 213-214 | corroboration: `durra-araf-pharaoh-belief-rebuke` |
| الأعراف | 22 | 214 | corroboration: `durra-araf-pharaoh-threat` |
| الأعراف | 23 | 215 | corroboration: `durra-araf-crucifixion-conjunction` |
| الأعراف | 24 | 215-216 | corroboration: `durra-araf-return-without-harm` |
| الأعراف | 25 | 216-217 | corroboration: `durra-araf-benefit-harm-order` |
| الأعراف | 26 | 217-218 | corroboration: `durra-araf-refuge-hearing-knowing` |
| الأنفال | 1 | 219 | corroboration: `durra-anfal-striving-order` |
| التوبة | 1 | 220-221 | new: `milak-tawbah-repentance-attributes` |
| التوبة | 2 | 221-222 | new: `milak-tawbah-unguided-people` |
| التوبة | 3 | 222-223 | corroboration: `durra-baraah-extinguishing-light` |
| التوبة | 4 | 223-224 | new: `milak-tawbah-knowing-witnessing-lies` |
| التوبة | 5 | 224-225 | corroboration: `durra-baraah-disbelief-preposition` |
| التوبة | 6 | 225-226 | corroboration: `durra-baraah-wealth-children` |
| التوبة | 7 | 226-227 | corroboration: `durra-baraah-sealed-hearts` |
| التوبة | 8 | 227-230 | corroboration: `durra-baraah-deeds-return` |
| التوبة | 9 | 230 | new: `milak-tawbah-abraham-attributes-order` |
| يونس | 1 | 231-234 | new: `milak-yunus-book-openings` |
| يونس | 2 | 234 | new: `milak-yunus-harm-benefit-order` |
| يونس | 3 | 234-235 | new: `milak-yunus-provision-heaven-number` |
| يونس | 4 | 235-237 | corroboration: `durra-yunus-word-fulfilled` |
| يونس | 5 | 237-238 | new: `milak-yunus-heavens-relative-pronouns` |
| يونس | 6 | 238-240 | new: `milak-yunus-judgment-justice-truth` |
| يونس | 7 | 240 | corroboration: `durra-mumin-most-people-ungrateful` |
| يونس | 8 | 240-242 | new: `milak-yunus-earth-heaven-order` |
| يونس | 9 | 242-244 | corroboration: `durra-jathiyah-israel-disagreement` |
| يونس | 10 | 244-245 | corroboration: `durra-yunus-commanded-faith` |
| يونس | 11 | 245-246 | corroboration: `durra-yunus-guidance-straying` |

## Judgement calls

- **Araf 1–3:** Membership follows this author’s actual comparison, not the larger Durra families. Item 1 compares Araf with Hijr, without adding Sad or the following curse verse. Item 2 includes the explicitly quoted continuations 15:38 and 38:81; those continuations receive no diff because the question names only the vocative and attached fa. Item 3 compares the two complete quoted speeches; the highlights are confined to the contrasted intentions discussed in the answer.
- **Araf 5:** The main pronoun comparison corroborates the existing 7:45 / 11:19 pair. The answer additionally contrasts an / ala in the preceding curse announcements, giving the separate 7:44 / 11:18 pair.
- **Araf 6–7:** Connected multi-ayah comparisons remain families. Item 6 expressly discusses the revival clause in 25:49, giving a five-member group rather than the existing four-member winds family. Item 7 combines the six connected questions about Noah’s mission and speech, including both 11:25 and 11:26. These exact member sets do not duplicate the existing Durra groups.
- **Araf 8–9:** Noah’s denial of error in 7:61 introduces his reply but is not itself the target of item 8’s three comparisons. That item therefore corroborates 7:60 / 11:27 / 23:24. The separately posed follow-up in item 9 (page 192) expressly compares 7:60 with 7:66 and receives a new pair. Other prophetic responses used only to support the explanation are not added.
- **Araf 11–12:** The she-camel description at 26:155 supplies context; the actual contrasted warning is 26:156. Item 12 explicitly quotes 11:65 when contrasting singular dwelling with plural dwellings, so that ayah is retained; 11:67 is not silently substituted. The follow-up discussing the three punishments of Shuayb separately corroborates the existing 7:91 / 11:94 / 26:189 family.
- **Araf 13:** The follow-up explicitly asks about the plural in Noah’s and Hud’s speeches, so 7:62 and 7:68 join 7:79 and 7:93. The concluding general discussion of prophetic dialogue supplies explanatory examples, not additional members.
- **Araf 14:** Seven questions yield five groups: opening accusation (questions 1–2), rebuke (3), replies and conjunction (4 and 7, corroboration), Lot’s wife (5), and rain (6). The wife comparison expressly adds 15:60. The quoted prayer at 29:30 is not independently contrasted and is not included. Verse wording and coordinates follow Hafs despite variant wording or transcription in the book.
- **Araf 16:** The author expressly includes the earlier 10:13 in his fourth question, so the resulting group has three members, not the existing two-member sealing family.
- **Araf 17–18:** Item 17 is separated into its four actual comparisons. The Taha magic passages on page 210 support the explanation of the added phrase in 26:35 and are not extra members. The gathering question expressly includes the intervening invitation and expectation at 26:39–40; the differing ساحر / سحار wording is not independently named as a question and receives no separate group. Item 18’s two comparisons are exact existing matches.
- **Anfal 1:** The only discussion in the chapter is the order of the striving phrases, exactly matching the existing pair.
- **Tawbah 2 and 4:** The final unguided-people example is unambiguously 9:80 from the author’s quoted context. The witnessing comparison resolves to 9:42, 9:107, 59:11, and 63:1. The supplied table confirms all four; the author’s abbreviated quotation of the final one is not copied in place of its actual wording.
- **Tawbah 9:** Only the explicitly compared order of compassionate and forbearing is highlighted. The additional munib in 11:75 is retained in the range but is not highlighted.
- **Yunus 1:** The follow-up explicitly contrasts the opening letters, requiring 31:1 alongside the book description in 31:2. The single multi-token-free letter cell is kept intact.
- **Yunus 3:** The discussion of 34:22 explains why the nearby provision question uses the plural; 34:22 is not itself a provision-question member.
- **Yunus 5:** The author sets up all three ownership statements together; the resulting three-member family partly overlaps the two existing Durra pairs without duplicating either set.
- **Yunus 8:** The opening comparison covers 10:61 and the two Saba passages. On page 242 the author explicitly develops the Ibrahim parallel, poses the Naml wording as a counter-question against the two earlier examples, and resolves the order and number differences across those passages. Accordingly 14:38 and 27:75 are retained as compared places, unlike unrelated illustrative citations. This five-member family differs from the existing three-member Durra group.
- **Yunus 11:** The Zumar reference is used only to explain the meaning of the Yunus wording; it is not added to the main Yunus / Naml pair.
- New entries were appended in the book’s discussion order within the appropriate lowest-surah files, preserving the original entry order and every original entry object. Only `data/007.json`, `data/009.json`, and `data/010.json` changed.

## Verification

`~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`

Passed: `Validated 321 entries against private word table`.

`~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`

Passed: `28 passed`. A temporary pytest plugin supplied the explicit private word-table path because the real-data test defaults to a nonexistent sibling `Quran` checkout. It was loaded through `PYTEST_PLUGINS`; no tracked test was edited. The plugin and temporary authoring/review files were removed after use.

Checked that every pre-existing entry is identical to its HEAD object, every new entry belongs to its lowest member surah file, no new ayah set exactly duplicates an original entry, every source has the required bibliography and locator, and `git diff --check` passes. No book text or reference database remains in the worktree. No release build, publication, commit, or push was performed.

## Independent check

Independently reread Shamela 1419 page IDs 171–246 against the 26 new entries, rendered every cited range and diff from the private QUL word table, compared every new ayah set with all 295 pre-change entries, and checked all 32 claimed corroborations against both the book and the existing dataset objects. No dataset or corroboration correction was required.

### New entries

- `milak-araf-iblis-refusal` — OK: the five members are exactly the Araf/Hijr places quoted in item 1; the five posed contrasts and ranges agree with pp. 177–178.
- `milak-araf-iblis-respite` — OK: item 2 compares Araf with both Hijr and Sad, including the identical continuation verses; highlights are limited to `رب` and the attached fa forms.
- `milak-araf-iblis-temptation` — OK: the two complete quoted speeches are represented, while highlights remain confined to the intentions the answer contrasts.
- `milak-araf-curse-particle` — OK: the added comparison in item 5 is exactly 7:44/11:18, with only `أن`/`ألا` highlighted.
- `milak-araf-winds-rain-revival` — OK: all five expressly compared passages, including 25:49, are present; the long ranges and highlighted clauses match the item’s enumerated questions.
- `milak-araf-noah-mission-warning` — OK: all six questions concern the four represented ayahs; the conjunction, speeches, warnings, vocative, and ordering highlights are source-supported.
- `milak-araf-chiefs-disbelief` — OK: the follow-up in item 9 compares 7:60/7:66 and explicitly names the added description `الذين كفروا`.
- `milak-araf-dwelling-number` — OK: item 12 expressly uses 7:78, 7:91, 11:65, and 11:94 for singular/plural dwelling and earthquake/cry; the rendered spans are correct.
- `milak-araf-messages-number` — OK: the author first compares 7:79/7:93 and then expressly brings in 7:62/7:68; only singular/plural `رسالة/رسالات` is highlighted.
- `milak-araf-lot-indecency` — OK: questions 1–2 compare exactly 7:80, 27:54, and 29:28, with the interrogative/emphatic openings and the two named descriptions highlighted.
- `milak-araf-lot-rebuke` — OK: question 3 compares exactly 7:81, 27:55, and the opening clause of 29:29; the excess/ignorance and named offence clauses are correctly bounded.
- `milak-araf-lot-wife` — OK: question 5 expressly compares 7:83, 15:60, and 27:57; the three named constructions are highlighted and no context-only place is included.
- `milak-araf-lot-rain` — OK: question 6 is exactly 7:84/27:58 and contrasts the two clauses after the rain statement.
- `milak-araf-denial-sealing-recompense` — OK: all four questions in item 16 resolve to 7:101, 10:13, and 10:74; every highlighted pronoun, verb, description, and recompense clause is named by the author.
- `milak-araf-expulsion-by-magic` — OK: question 2 is exactly 7:110/26:35 and highlights only the added `بسحره`; the Taha citations are explanatory illustrations and remain excluded.
- `milak-araf-sorcerers-gathering` — OK: question 4 expressly contrasts the immediate Araf arrival with 26:38–41, including the intervening gathering and invitation; all ranges stop at the relevant clauses.
- `milak-tawbah-repentance-attributes` — OK: item 1 is exactly 9:15/9:27 and highlights only the two pairs of concluding attributes.
- `milak-tawbah-unguided-people` — OK: item 2 contains the four endings at 9:19, 9:24, 9:37, and 9:80; the final place is pinned by its quoted context.
- `milak-tawbah-knowing-witnessing-lies` — OK: item 4 expressly compares 9:42, 9:107, 59:11, and 63:1; only `يعلم/يشهد` is highlighted.
- `milak-tawbah-abraham-attributes-order` — OK: item 9 is exactly 9:114/11:75; the order of `أواه/حليم` is highlighted and the extra `منيب` is not.
- `milak-yunus-book-openings` — OK: item 1 compares the three book descriptions and then the opening letters, requiring 10:1, 12:1, 31:1, and 31:2; all four spans are correct.
- `milak-yunus-harm-benefit-order` — OK: item 2 is exactly 10:18, 21:66, and 25:55, with only the named harm/benefit ordering highlighted.
- `milak-yunus-provision-heaven-number` — OK: item 3 is exactly 10:31/34:24; 34:22 only explains the plural and is correctly excluded from this entry.
- `milak-yunus-heavens-relative-pronouns` — OK: item 5 sets up all three ownership statements at 10:55, 10:66, and 10:68; `ما/من` and the expressed repetition are correctly highlighted.
- `milak-yunus-judgment-justice-truth` — OK: item 6 expressly compares both Yunus and both Zumar places; ranges and highlights isolate `بالقسط/بالحق` and preserve the shorter 39:75 wording.
- `milak-yunus-earth-heaven-order` — OK: item 8 begins with 10:61 and the two Saba passages, directly equates 14:38 with the Yunus construction, and poses 27:75 as a counter-question; only the named `من`, order, and number differences are highlighted.

### Corroborations

All 32 records remain in `corr-b4.json`; each existing entry has exactly the ayah set compared by Milak, and every locator has the correct volume, printed page(s), item number, and Shamela page ID(s). Individually confirmed OK: `durra-anfal-taste-punishment`, `durra-araf-afterlife-emphasis`, `durra-araf-chiefs-response`, `durra-araf-sincere-adviser`, `durra-araf-noah-rescue`, `durra-araf-she-camel-warning`, `durra-araf-shuayb-punishment`, `durra-araf-lot-peoples-answers`, `durra-hud-shuayb-said`, `durra-araf-pharaoh-chiefs-speaker`, `durra-araf-send-gatherers`, `durra-araf-promised-proximity`, `durra-araf-sorcerers-arrival`, `durra-araf-first-to-throw`, `durra-araf-lord-moses-aaron`, `durra-araf-pharaoh-belief-rebuke`, `durra-araf-pharaoh-threat`, `durra-araf-crucifixion-conjunction`, `durra-araf-return-without-harm`, `durra-araf-benefit-harm-order`, `durra-araf-refuge-hearing-knowing`, `durra-anfal-striving-order`, `durra-baraah-extinguishing-light`, `durra-baraah-disbelief-preposition`, `durra-baraah-wealth-children`, `durra-baraah-sealed-hearts`, `durra-baraah-deeds-return`, `durra-yunus-word-fulfilled`, `durra-mumin-most-people-ungrateful`, `durra-jathiyah-israel-disagreement`, `durra-yunus-commanded-faith`, and `durra-yunus-guidance-straying`.

### Completeness and final counts

- The scan accounts for all 47 numbered primary discussions: Araf 1–26, Anfal 1, Tawbah 1–9, and Yunus 1–11. No numbered item or separately posed comparison was missed, so no missed entry was added.
- No new ayah set exactly duplicates a pre-change entry. The 26 new entries remain additions in their lowest-surah files: 16 in `data/007.json`, 4 in `data/009.json`, and 6 in `data/010.json`.
- Final new-entry count: 26 entries, 92 member records, and 86 member records with source-supported diffs. Corroboration count: 32. Repository count after additions: 321 entries (295 pre-change entries unchanged).
- `git diff` contains only appended entry objects in the three data files; comparison against `HEAD` confirms every pre-existing entry object is unchanged. `git diff --check` passes.
- Validation passed: `Validated 321 entries against private word table`.
- Tests passed: `28 passed in 8.15s`. The first run had only the documented nonexistent sibling word-table path failure; a temporary pytest plugin redirected that test to the required private database, then was removed. No tracked test was edited.


---

# Milak al-Tawil — batch b5

Reviewed every author-numbered discussion whose heading starts on Shamela 1419 pages 247–338, covering Hud, Yusuf, Rad, Ibrahim, Hijr, Nahl, Isra, Kahf, Maryam and Taha. The last discussion ends on page 338; no later discussion was imported. All inspected raw HTML titles identify volume 2. Printed pagination is 253–344.

## Counts

- 78 numbered discussions; 81 comparison units after separating distinct member sets in Rad 1, Nahl 5 and Nahl 8.
- 35 new verified entries, with 92 member records; 35 entries have author-sourced diffs.
- 43 exact-set corroborations recorded in `corr-b5.json`; existing entries were not edited.
- 3 skips; no unresolved verse identifications.

## Skips

| Chapter / item | Locator | Reason |
| --- | --- | --- |
| hud 10 | vol. 2, pp. 260-261, item 10; Shamela 1419 page 254-255 | Declension of two occurrences of Thamud within 11:68; no second ayah/place for a dataset group, and the contrast concerns other readings. |
| kahf 1 | vol. 2, pp. 317-318, item 1; Shamela 1419 page 311-312 | The waw and three reported counts are compared inside 18:22 only; other citations illustrate grammar, not a second compared passage. |
| kahf 6 | vol. 2, pp. 323-324, item 6; Shamela 1419 page 317-318 | Contrasts istau and istatau within 18:97 only, without a second ayah/place. |

## New entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| milak-hud-command-came | vol. 2, pp. 257-258, item 6; Shamela 1419 page 251-252 | 11:58, 11:66, 11:82, 11:94 | yes |
| milak-hud-rained-upon | vol. 2, pp. 262-263, item 13; Shamela 1419 page 256-257 | 11:82, 15:74 | yes |
| milak-hud-moses-authority | vol. 2, pp. 263-264, item 14; Shamela 1419 page 257-258 | 7:103, 10:75, 11:96, 23:45, 40:23, 43:46 | yes |
| milak-yusuf-arabic-quran | vol. 2, pp. 266-267, item 1; Shamela 1419 page 260-261 | 12:2, 43:3 | yes |
| milak-yusuf-messengers-before | vol. 2, pp. 268-269, item 3; Shamela 1419 page 262-263 | 12:109, 16:43, 21:7, 25:20 | yes |
| milak-rad-opening-letters | vol. 2, pp. 272-278, item 1; Shamela 1419 page 266-272 | 10:1, 11:1, 12:1, 13:1, 14:1, 15:1 | yes |
| milak-rad-book-quran | vol. 2, pp. 272-278, item 1; Shamela 1419 page 266-272 | 13:1, 15:1, 27:1 | yes |
| milak-rad-prostration | vol. 2, pp. 278-279, item 3; Shamela 1419 page 272-273 | 13:15, 16:49 | yes |
| milak-rad-punishment | vol. 2, pp. 281-282, item 6; Shamela 1419 page 275-276 | 13:32, 22:44 | yes |
| milak-rad-arabic-revelation | vol. 2, pp. 282-283, item 7; Shamela 1419 page 276-277 | 13:37, 20:113 | yes |
| milak-rad-messengers-order | vol. 2, pp. 283-284, item 8; Shamela 1419 page 277-278 | 13:38, 30:47 | yes |
| milak-ibrahim-path-of-praise | vol. 2, pp. 285-286, item 1; Shamela 1419 page 279-280 | 14:1, 22:24, 34:6 | yes |
| milak-ibrahim-counting-favors | vol. 2, pp. 287-288, item 3; Shamela 1419 page 281-282 | 14:34, 16:18 | yes |
| milak-ibrahim-remember | vol. 2, p. 288, item 4; Shamela 1419 page 282 | 14:52, 38:29 | yes |
| milak-hijr-book-quran | vol. 2, p. 289, item 1; Shamela 1419 page 283 | 15:1, 27:1 | yes |
| milak-hijr-mocked-messengers | vol. 2, p. 289, item 2; Shamela 1419 page 283 | 15:11, 43:7 | yes |
| milak-hijr-enter-hearts | vol. 2, pp. 289-290, item 3; Shamela 1419 page 283-284 | 15:12, 26:200 | yes |
| milak-hijr-promised-son | vol. 2, p. 291, item 5; Shamela 1419 page 285 | 15:53, 37:101, 51:28 | yes |
| milak-hijr-lower-wing | vol. 2, pp. 292-293, item 7; Shamela 1419 page 286-287 | 15:88, 26:215 | yes |
| milak-nahl-deeds-consequences | vol. 2, p. 298, item 4; Shamela 1419 page 292 | 16:34, 39:51 | yes |
| milak-nahl-some-associate | vol. 2, pp. 298-299, item 5; Shamela 1419 page 292-293 | 16:54, 29:65, 30:33 | yes |
| milak-nahl-highest-example | vol. 2, pp. 299-300, item 6; Shamela 1419 page 293-294 | 16:60, 30:27 | yes |
| milak-nahl-hearing-sight-thanks | vol. 2, pp. 304-305, item 11; Shamela 1419 page 298-299 | 16:78, 23:78, 67:23 | yes |
| milak-isra-prevented-belief | vol. 2, pp. 315-316, item 4; Shamela 1419 page 309-310 | 17:94, 18:55 | yes |
| milak-isra-recompense-hell | vol. 2, p. 316, item 5; Shamela 1419 page 310 | 17:98, 18:106 | yes |
| milak-kahf-human-messenger | vol. 2, p. 324, item 7; Shamela 1419 page 318 | 18:110, 21:108 | yes |
| milak-maryam-not-rebellious | vol. 2, pp. 325-326, item 1; Shamela 1419 page 319-320 | 19:14, 19:32 | yes |
| milak-maryam-day-warning | vol. 2, pp. 327-328, item 3; Shamela 1419 page 321-322 | 19:39, 40:18 | yes |
| milak-maryam-aaron-status | vol. 2, pp. 328-330, item 4; Shamela 1419 page 322-324 | 19:53, 25:35 | yes |
| milak-taha-fire-news | vol. 2, pp. 331-335, item 1; Shamela 1419 page 325-329 | 20:10, 27:7, 28:29 | yes |
| milak-taha-hour-coming | vol. 2, pp. 335-336, item 2; Shamela 1419 page 329-330 | 20:15, 40:59 | yes |
| milak-taha-two-messengers | vol. 2, pp. 338-340, item 4; Shamela 1419 page 332-334 | 20:47, 26:16, 26:17 | yes |
| milak-taha-earth-paths | vol. 2, pp. 340-341, item 5; Shamela 1419 page 334-335 | 20:53, 43:10 | yes |
| milak-taha-righteous-work | vol. 2, pp. 341-342, item 6; Shamela 1419 page 335-336 | 20:112, 21:94 | yes |
| milak-taha-patience-praise | vol. 2, pp. 343-344, item 8; Shamela 1419 page 337-338 | 20:130, 38:17, 50:39, 52:48, 52:49 | yes |

## Complete discussion inventory

| Chapter / item | Shamela pages | Disposition | Members |
| --- | --- | --- | --- |
| hud 1 | 247-247 | corroborates durra-fussilat-mercy-after-hardship | 11:10, 41:50 |
| hud 2 | 247-248 | corroborates durra-sajdah-doubt-taku-takun | 11:17, 11:109, 32:23 |
| hud 3 | 248-249 | corroborates durra-hud-losers | 11:22, 16:109 |
| hud 4 | 249-250 | corroborates durra-hud-mercy-order | 11:28, 11:63 |
| hud 5 | 250-251 | corroborates durra-muminun-ark-loading | 11:40, 23:27 |
| hud 6 | 251-252 | added milak-hud-command-came | 11:58, 11:66, 11:82, 11:94 |
| hud 7 | 252-252 | corroborates durra-hud-worldly-curse | 11:60, 11:99 |
| hud 8 | 253-253 | corroborates durra-hud-doubt-address | 11:62, 14:9 |
| hud 9 | 253-254 | corroborates durra-hud-seized-by-cry | 11:67, 11:94 |
| hud 10 | 254-255 | skip | — |
| hud 11 | 255-255 | corroborates durra-ankabut-messengers-to-lot | 11:77, 29:33 |
| hud 12 | 256-256 | corroborates durra-hud-night-departure | 11:81, 15:65 |
| hud 13 | 256-257 | added milak-hud-rained-upon | 11:82, 15:74 |
| hud 14 | 257-258 | added milak-hud-moses-authority | 7:103, 10:75, 11:96, 23:45, 40:23, 43:46 |
| hud 15 | 258-259 | corroborates durra-hud-destroying-towns | 11:117, 28:59 |
| yusuf 1 | 260-261 | added milak-yusuf-arabic-quran | 12:2, 43:3 |
| yusuf 2 | 261-262 | corroborates durra-yusuf-maturity | 12:22, 28:14 |
| yusuf 3 | 262-263 | added milak-yusuf-messengers-before | 12:109, 16:43, 21:7, 25:20 |
| yusuf 4 | 263-265 | corroborates durra-yusuf-travel-conjunction | 12:109, 22:46, 30:9, 35:44, 40:21, 40:82, 47:10 |
| rad 1 | 266-272 | added milak-rad-opening-letters | 10:1, 11:1, 12:1, 13:1, 14:1, 15:1 |
| rad 1 | 266-272 | added milak-rad-book-quran | 13:1, 15:1, 27:1 |
| rad 2 | 272-272 | corroborates durra-rad-reflection-understanding | 13:3, 13:4 |
| rad 3 | 272-273 | added milak-rad-prostration | 13:15, 16:49 |
| rad 4 | 273-274 | corroborates durra-furqan-benefit-harm-order | 13:16, 25:3 |
| rad 5 | 274-275 | corroborates durra-ankabut-provision-expanded | 13:26, 28:82, 29:62, 34:39, 42:12 |
| rad 6 | 275-276 | added milak-rad-punishment | 13:32, 22:44 |
| rad 7 | 276-277 | added milak-rad-arabic-revelation | 13:37, 20:113 |
| rad 8 | 277-278 | added milak-rad-messengers-order | 13:38, 30:47 |
| ibrahim 1 | 279-280 | added milak-ibrahim-path-of-praise | 14:1, 22:24, 34:6 |
| ibrahim 2 | 280-281 | corroborates durra-ibrahim-rain-for-you | 14:32, 27:60 |
| ibrahim 3 | 281-282 | added milak-ibrahim-counting-favors | 14:34, 16:18 |
| ibrahim 4 | 282-282 | added milak-ibrahim-remember | 14:52, 38:29 |
| hijr 1 | 283-283 | added milak-hijr-book-quran | 15:1, 27:1 |
| hijr 2 | 283-283 | added milak-hijr-mocked-messengers | 15:11, 43:7 |
| hijr 3 | 283-284 | added milak-hijr-enter-hearts | 15:12, 26:200 |
| hijr 4 | 284-284 | corroborates durra-hijr-curse-possession | 15:35, 38:78 |
| hijr 5 | 285-285 | added milak-hijr-promised-son | 15:53, 37:101, 51:28 |
| hijr 6 | 285-286 | corroborates durra-hijr-signs-number | 15:75, 15:77 |
| hijr 7 | 286-287 | added milak-hijr-lower-wing | 15:88, 26:215 |
| nahl 1 | 288-289 | corroborates durra-nahl-signs-reflection | 16:11, 16:12, 16:13 |
| nahl 2 | 289-291 | corroborates durra-nahl-ships-order | 16:14, 35:12 |
| nahl 3 | 291-291 | corroborates durra-nahl-hell-dwelling | 16:29, 39:72, 40:76 |
| nahl 4 | 292-292 | added milak-nahl-deeds-consequences | 16:34, 39:51 |
| nahl 5 | 292-293 | corroborates durra-nahl-enjoyment-warning | 16:55, 29:66, 30:34 |
| nahl 5 | 292-293 | added milak-nahl-some-associate | 16:54, 29:65, 30:33 |
| nahl 6 | 293-294 | added milak-nahl-highest-example | 16:60, 30:27 |
| nahl 7 | 294-294 | corroborates durra-nahl-accountability | 16:61, 35:45 |
| nahl 8 | 295-296 | corroborates durra-nahl-hearing-understanding-reflection | 16:65, 16:67, 16:69 |
| nahl 8 | 295-296 | corroborates durra-nahl-cattle-pronoun | 16:66, 23:21 |
| nahl 9 | 296-297 | corroborates durra-nahl-old-age | 16:70, 22:5 |
| nahl 10 | 297-298 | corroborates durra-nahl-denying-favor | 16:72, 29:67 |
| nahl 11 | 298-299 | added milak-nahl-hearing-sight-thanks | 16:78, 23:78, 67:23 |
| nahl 12 | 299-300 | corroborates durra-anam-birds-conjunction | 16:79, 67:19 |
| nahl 13 | 300-302 | corroborates nahl-witness | 16:84, 16:89 |
| nahl 14 | 302-303 | corroborates nahl-guidance | 16:89, 16:102 |
| nahl 15 | 303-304 | corroborates durra-zumar-best-deeds-relative | 16:96, 16:97, 39:35 |
| isra 1 | 305-306 | corroborates durra-bani-israil-varied-examples | 17:41, 17:89, 18:54 |
| isra 2 | 306-307 | corroborates durra-saba-invoke-besides-him | 17:56, 34:22 |
| isra 3 | 307-309 | corroborates durra-bani-israil-no-protector | 17:68, 17:69, 17:75, 17:86 |
| isra 4 | 309-310 | added milak-isra-prevented-belief | 17:94, 18:55 |
| isra 5 | 310-310 | added milak-isra-recompense-hell | 17:98, 18:106 |
| kahf 1 | 311-312 | skip | — |
| kahf 2 | 312-314 | corroborates durra-kahf-returned-to-lord | 18:36, 41:50 |
| kahf 3 | 314-316 | corroborates durra-kahf-turning-away | 18:57, 32:22 |
| kahf 4 | 316-316 | corroborates durra-kahf-grave-deed | 18:71, 18:74 |
| kahf 5 | 316-317 | corroborates durra-kahf-did-i-not-tell | 18:72, 18:75 |
| kahf 6 | 317-318 | skip | — |
| kahf 7 | 318-318 | added milak-kahf-human-messenger | 18:110, 21:108 |
| maryam 1 | 319-320 | added milak-maryam-not-rebellious | 19:14, 19:32 |
| maryam 2 | 320-321 | corroborates durra-maryam-differing-factions | 19:37, 43:65 |
| maryam 3 | 321-322 | added milak-maryam-day-warning | 19:39, 40:18 |
| maryam 4 | 322-324 | added milak-maryam-aaron-status | 19:53, 25:35 |
| maryam 5 | 324-324 | corroborates durra-maryam-repentance-deed | 19:60, 25:70 |
| taha 1 | 325-329 | added milak-taha-fire-news | 20:10, 27:7, 28:29 |
| taha 2 | 329-330 | added milak-taha-hour-coming | 20:15, 40:59 |
| taha 3 | 330-332 | corroborates durra-taha-moses-commission | 20:24, 20:25, 20:26, 20:27, 20:28, 20:29, 20:30, 20:31, 20:32, 20:36, 26:10, 26:11, 26:12, 26:13, 26:14, 28:32, 28:33, 28:34, 28:35 |
| taha 4 | 332-334 | added milak-taha-two-messengers | 20:47, 26:16, 26:17 |
| taha 5 | 334-335 | added milak-taha-earth-paths | 20:53, 43:10 |
| taha 6 | 335-336 | added milak-taha-righteous-work | 20:112, 21:94 |
| taha 7 | 336-337 | corroborates durra-taha-former-generations | 20:128, 32:26 |
| taha 8 | 337-338 | added milak-taha-patience-praise | 20:130, 38:17, 50:39, 52:48, 52:49 |

## Judgement calls

- Membership follows the author’s comparison and answer, not every verse in a long introductory quotation. Contextual, grammatical and theological illustrations were excluded. Several questions concerning the same ayahs are combined. Nahl 5 separates the enjoyment-warning verses from the faction-versus-all comparison; Nahl 8 separates the three sign endings from the cattle pronouns.
- Hud 6 is the four Hud passages, narrower than the existing six-member Durra group. Hud 14 explicitly expands the comparison to Araf and Yunus; the sending clauses are members, while the subsequent reactions explain the choice of wording. Yusuf 3 does not add Hajj 22:52, which is not part of this author’s four-place setup.
- Rad 1 has two comparisons: the six opening-letter cells and the three book/Quran openings. The author develops an explicit three-way distinction and ordering comparison on pages 268–269; this is more than a supporting citation. Hijr 1 later explicitly poses the narrower two-place comparison, retained separately. The mim cannot be highlighted separately within the single opening-letter app cell; only the cell containing the additional mim has a diff.
- Hud 10, Kahf 1 and Kahf 6 discuss internal differences within a single ayah. They cannot form a group with two distinct ayah members; the validator forbids duplicating an ayah as a second member.
- Taha 1 quotes a long scene but its enumerated lexical questions and answers concern the three announcements about the fire (20:10, 27:7, 28:29). This narrower family differs from the existing Durra scene group. Taha 3 compares the commissioning, requests and response; the prayer-purpose clauses 20:33–35 are surrounding context, so its places corroborate the existing Durra commission group.
- Taha 4 retains 26:17 as the continuation of the command quoted alongside 20:47. The author names the pronoun/name, messenger number and divine-title differences; no highlight was inferred for the unmentioned conjunction difference.
- Taha 8 includes Tur 52:48–49 from the opening setup and Sad 38:17 from the explicit supplementary comparison on page 338. Its wider membership differs from the existing two-verse sunset entry. The Tur continuation has no inferred diff.
- Resolved source slips using the quoted wording and argument: Hud 12’s opening Hijr 85 reference is 15:65; Hud 13’s repeated singular pronoun in the explanatory text is contradicted by its correct opening quotation and explicit plural-pronoun explanation, giving 15:74 alayhim; Nahl 3 is 16:29 despite the opening reference 12; Nahl 5’s Rum quotation is 30:33–34 despite the repeated Nahl label; Nahl 7’s duplicated Nahl quotation is resolved by its named Fatir chapter and explicit bima kasabu / ala zahriha contrast to 35:45. Hud 2’s printed quotations expand taku to takun, but the prose explicitly states nun omission in Hud; the word table confirms 11:17 and 11:109. Kahf 5’s unnamed second rebuke is uniquely 18:75 by the quoted wording.
- All new range and diff coordinates were derived by exact, unique matching of reviewed phrases against app cells returned by tools.dataset.read_words. Attached prefixes remain whole cells, and missing words receive no fabricated cell. Every existing corroborated member range was decoded against the same table and reviewed. Existing entry data, order and formatting, README and tests remain unchanged. New entries follow the existing append-by-source/discussion ordering rather than reordering older entries.

## Coordinate audit

New entries show the exact selected phrase and highlighted words. Existing corroborations were decoded for review but their ranges and diffs were not changed.

| Entry | Ayah | Selected phrase | Diff words |
| --- | --- | --- | --- |
| milak-hud-command-came | 11:58 | ولما جاء امرنا | ولما |
| milak-hud-command-came | 11:66 | فلما جاء امرنا | فلما |
| milak-hud-command-came | 11:82 | فلما جاء امرنا | فلما |
| milak-hud-command-came | 11:94 | ولما جاء امرنا | ولما |
| milak-hud-rained-upon | 11:82 | وامطرنا عليها حجارة من سجيل | عليها |
| milak-hud-rained-upon | 15:74 | وامطرنا عليهم حجارة من سجيل | عليهم |
| milak-hud-moses-authority | 7:103 | ثم بعثنا من بعدهم موسى باياتنا الى فرعون ومليه | — |
| milak-hud-moses-authority | 10:75 | ثم بعثنا من بعدهم موسى وهارون الى فرعون ومليه باياتنا | وهارون |
| milak-hud-moses-authority | 11:96 | ولقد ارسلنا موسى باياتنا وسلطان مبين | وسلطان مبين |
| milak-hud-moses-authority | 23:45 | ثم ارسلنا موسى واخاه هارون باياتنا وسلطان مبين | واخاه هارون / وسلطان مبين |
| milak-hud-moses-authority | 40:23 | ولقد ارسلنا موسى باياتنا وسلطان مبين | وسلطان مبين |
| milak-hud-moses-authority | 43:46 | ولقد ارسلنا موسى باياتنا الى فرعون ومليه | — |
| milak-yusuf-arabic-quran | 12:2 | انا انزلناه قرانا عربيا لعلكم تعقلون | انزلناه |
| milak-yusuf-arabic-quran | 43:3 | انا جعلناه قرانا عربيا لعلكم تعقلون | جعلناه |
| milak-yusuf-messengers-before | 12:109 | وما ارسلنا من قبلك الا رجالا نوحي اليهم | من |
| milak-yusuf-messengers-before | 16:43 | وما ارسلنا من قبلك الا رجالا نوحي اليهم | من |
| milak-yusuf-messengers-before | 21:7 | وما ارسلنا قبلك الا رجالا نوحي اليهم | — |
| milak-yusuf-messengers-before | 25:20 | وما ارسلنا قبلك من المرسلين الا انهم لياكلون الطعام ويمشون في الاسواق | — |
| milak-rad-opening-letters | 10:1 | الر | — |
| milak-rad-opening-letters | 11:1 | الر | — |
| milak-rad-opening-letters | 12:1 | الر | — |
| milak-rad-opening-letters | 13:1 | المر | المر |
| milak-rad-opening-letters | 14:1 | الر | — |
| milak-rad-opening-letters | 15:1 | الر | — |
| milak-rad-book-quran | 13:1 | تلك ايات الكتاب والذي انزل اليك من ربك الحق | والذي انزل اليك من ربك الحق |
| milak-rad-book-quran | 15:1 | تلك ايات الكتاب وقران مبين | الكتاب وقران |
| milak-rad-book-quran | 27:1 | تلك ايات القران وكتاب مبين | القران وكتاب |
| milak-rad-prostration | 13:15 | ولله يسجد من في السماوات والارض طوعا وكرها | من |
| milak-rad-prostration | 16:49 | ولله يسجد ما في السماوات وما في الارض من دابة والملايكة | ما / والملايكة |
| milak-rad-punishment | 13:32 | فامليت للذين كفروا ثم اخذتهم فكيف كان عقاب | عقاب |
| milak-rad-punishment | 22:44 | فامليت للكافرين ثم اخذتهم فكيف كان نكير | نكير |
| milak-rad-arabic-revelation | 13:37 | وكذالك انزلناه حكما عربيا | حكما |
| milak-rad-arabic-revelation | 20:113 | وكذالك انزلناه قرانا عربيا | قرانا |
| milak-rad-messengers-order | 13:38 | ولقد ارسلنا رسلا من قبلك | رسلا من قبلك |
| milak-rad-messengers-order | 30:47 | ولقد ارسلنا من قبلك رسلا | من قبلك رسلا |
| milak-ibrahim-path-of-praise | 14:1 | الى صراط العزيز الحميد | العزيز |
| milak-ibrahim-path-of-praise | 22:24 | الى صراط الحميد | — |
| milak-ibrahim-path-of-praise | 34:6 | الى صراط العزيز الحميد | العزيز |
| milak-ibrahim-counting-favors | 14:34 | وان تعدوا نعمت الله لا تحصوها ان الانسان لظلوم كفار | ان الانسان لظلوم كفار |
| milak-ibrahim-counting-favors | 16:18 | وان تعدوا نعمة الله لا تحصوها ان الله لغفور رحيم | ان الله لغفور رحيم |
| milak-ibrahim-remember | 14:52 | وليذكر اولو الالباب | وليذكر |
| milak-ibrahim-remember | 38:29 | وليتذكر اولو الالباب | وليتذكر |
| milak-hijr-book-quran | 15:1 | تلك ايات الكتاب وقران مبين | الكتاب وقران |
| milak-hijr-book-quran | 27:1 | تلك ايات القران وكتاب مبين | القران وكتاب |
| milak-hijr-mocked-messengers | 15:11 | وما ياتيهم من رسول الا كانوا به يستهزيون | رسول |
| milak-hijr-mocked-messengers | 43:7 | وما ياتيهم من نبي الا كانوا به يستهزيون | نبي |
| milak-hijr-enter-hearts | 15:12 | كذالك نسلكه في قلوب المجرمين | نسلكه |
| milak-hijr-enter-hearts | 26:200 | كذالك سلكناه في قلوب المجرمين | سلكناه |
| milak-hijr-promised-son | 15:53 | انا نبشرك بغلام عليم | عليم |
| milak-hijr-promised-son | 37:101 | فبشرناه بغلام حليم | حليم |
| milak-hijr-promised-son | 51:28 | وبشروه بغلام عليم | عليم |
| milak-hijr-lower-wing | 15:88 | واخفض جناحك للمومنين | — |
| milak-hijr-lower-wing | 26:215 | واخفض جناحك لمن اتبعك من المومنين | لمن اتبعك |
| milak-nahl-deeds-consequences | 16:34 | فاصابهم سييات ما عملوا | عملوا |
| milak-nahl-deeds-consequences | 39:51 | فاصابهم سييات ما كسبوا | كسبوا |
| milak-nahl-some-associate | 16:54 | اذا فريق منكم بربهم يشركون | فريق منكم |
| milak-nahl-some-associate | 29:65 | اذا هم يشركون | هم |
| milak-nahl-some-associate | 30:33 | اذا فريق منهم بربهم يشركون | فريق منهم |
| milak-nahl-highest-example | 16:60 | ولله المثل الاعلى وهو العزيز الحكيم | — |
| milak-nahl-highest-example | 30:27 | وله المثل الاعلى في السماوات والارض وهو العزيز الحكيم | في السماوات والارض |
| milak-nahl-hearing-sight-thanks | 16:78 | وجعل لكم السمع والابصار والافيدة لعلكم تشكرون | لعلكم |
| milak-nahl-hearing-sight-thanks | 23:78 | وهو الذي انشا لكم السمع والابصار والافيدة قليلا ما تشكرون | قليلا ما |
| milak-nahl-hearing-sight-thanks | 67:23 | قل هو الذي انشاكم وجعل لكم السمع والابصار والافيدة قليلا ما تشكرون | قليلا ما |
| milak-isra-prevented-belief | 17:94 | وما منع الناس ان يومنوا اذ جاءهم الهدى | — |
| milak-isra-prevented-belief | 18:55 | وما منع الناس ان يومنوا اذ جاءهم الهدى ويستغفروا ربهم | ويستغفروا ربهم |
| milak-isra-recompense-hell | 17:98 | ذالك جزاوهم بانهم كفروا باياتنا | — |
| milak-isra-recompense-hell | 18:106 | ذالك جزاوهم جهنم بما كفروا واتخذوا اياتي ورسلي هزوا | جهنم |
| milak-kahf-human-messenger | 18:110 | قل انما انا بشر مثلكم يوحى الي انما الاهكم الاه واحد | انا بشر |
| milak-kahf-human-messenger | 21:108 | قل انما يوحى الي انما الاهكم الاه واحد | — |
| milak-maryam-not-rebellious | 19:14 | وبرا بوالديه ولم يكن جبارا عصيا | عصيا |
| milak-maryam-not-rebellious | 19:32 | وبرا بوالدتي ولم يجعلني جبارا شقيا | شقيا |
| milak-maryam-day-warning | 19:39 | وانذرهم يوم الحسرة | الحسرة |
| milak-maryam-day-warning | 40:18 | وانذرهم يوم الازفة | الازفة |
| milak-maryam-aaron-status | 19:53 | ووهبنا له من رحمتنا اخاه هارون نبيا | نبيا |
| milak-maryam-aaron-status | 25:35 | وجعلنا معه اخاه هارون وزيرا | وزيرا |
| milak-taha-fire-news | 20:10 | فقال لاهله امكثوا اني انست نارا لعلي اتيكم منها بقبس او اجد على النار هدى | امكثوا / لعلي / بقبس / او اجد على النار هدى |
| milak-taha-fire-news | 27:7 | اذ قال موسى لاهله اني انست نارا ساتيكم منها بخبر او اتيكم بشهاب قبس لعلكم تصطلون | ساتيكم / بخبر / او اتيكم / بشهاب قبس / لعلكم تصطلون |
| milak-taha-fire-news | 28:29 | قال لاهله امكثوا اني انست نارا لعلي اتيكم منها بخبر او جذوة من النار لعلكم تصطلون | امكثوا / لعلي / بخبر / جذوة من النار / لعلكم تصطلون |
| milak-taha-hour-coming | 20:15 | ان الساعة اتية اكاد اخفيها | اكاد اخفيها |
| milak-taha-hour-coming | 40:59 | ان الساعة لاتية لا ريب فيها | لاتية / لا ريب فيها |
| milak-taha-two-messengers | 20:47 | فاتياه فقولا انا رسولا ربك فارسل معنا بني اسراييل | فاتياه / رسولا ربك |
| milak-taha-two-messengers | 26:16 | فاتيا فرعون فقولا انا رسول رب العالمين | فاتيا فرعون / رسول رب العالمين |
| milak-taha-two-messengers | 26:17 | ان ارسل معنا بني اسراييل | — |
| milak-taha-earth-paths | 20:53 | الذي جعل لكم الارض مهدا وسلك لكم فيها سبلا | وسلك |
| milak-taha-earth-paths | 43:10 | الذي جعل لكم الارض مهدا وجعل لكم فيها سبلا | وجعل |
| milak-taha-righteous-work | 20:112 | ومن يعمل من الصالحات وهو مومن فلا يخاف ظلما ولا هضما | ومن / فلا يخاف ظلما ولا هضما |
| milak-taha-righteous-work | 21:94 | فمن يعمل من الصالحات وهو مومن فلا كفران لسعيه | فمن / فلا كفران لسعيه |
| milak-taha-patience-praise | 20:130 | فاصبر على ما يقولون وسبح بحمد ربك قبل طلوع الشمس وقبل غروبها | وسبح بحمد ربك / غروبها |
| milak-taha-patience-praise | 38:17 | اصبر على ما يقولون واذكر عبدنا داوود | واذكر عبدنا داوود |
| milak-taha-patience-praise | 50:39 | فاصبر على ما يقولون وسبح بحمد ربك قبل طلوع الشمس وقبل الغروب | وسبح بحمد ربك / الغروب |
| milak-taha-patience-praise | 52:48 | واصبر لحكم ربك فانك باعيننا وسبح بحمد ربك حين تقوم | وسبح بحمد ربك |
| milak-taha-patience-praise | 52:49 | ومن الليل فسبحه وادبار النجوم | — |

## Validation

- Dataset validator: `Validated 330 entries against private word table`.
- Tests: `28 passed in 8.22s`. The initial run had 27 passes and one failure solely because the test expected a sibling Quran database. A temporary pytest plugin set the collected test module’s WORDS path to the supplied database; tracked tests were not edited. The plugin and all working helper files were removed after verification.
- All 295 pre-existing entries were compared structurally with HEAD and are unchanged; their original serialized order and formatting are preserved. All 92 raw page titles independently confirm volume 2 and printed pages 253–344.
- No build, publication, commit or push was performed.

## Independent check

Independently read `README.md`, `schema.json`, `tools/dataset.py`, the accepted Durra review standard, and owner rulings R186–R187. Opened all 92 raw author-text pages from Shamela page IDs 247–338, checked the printed page and chapter title on each, and inventoried all 78 numbered discussions. The extractor report and correspondence list were treated only as claims. Printed every new range and diff from the supplied private word table and compared the resulting app cells with the cited discussion. Also compared all 295 pre-change entries structurally with `HEAD`; they remain unchanged and every tracked diff is an append-only new object.

### New entries

| Entry | Independent result |
| --- | --- |
| `milak-hud-command-came` | OK — item 6 explicitly compares Hud/Shuayb waw with Salih/Lot fa; all four Hud places and only the attached conjunction cells are retained. |
| `milak-hud-rained-upon` | OK — item 13 compares 11:82 with 15:74 and expressly explains `عليها`/`عليهم`; the opening OCR slip is resolved by the quoted wording and plural-pronoun explanation. |
| `milak-hud-moses-authority` | OK — item 14 expressly brings all six accounts into the comparison and discusses Aaron and `سلطان مبين`; ranges and highlights match those named distinctions. |
| `milak-yusuf-arabic-quran` | OK — item 1 compares only 12:2/43:3 and names `أنزلناه`/`جعلناه`. |
| `milak-yusuf-messengers-before` | OK — item 3 lists all four places and asks specifically about `من` before `قبلك`; no unrelated difference is highlighted. |
| `milak-rad-opening-letters` | OK — item 1's first question compares Rad with the five surrounding Alif-Lam-Ra openings; the indivisible opening-letter cell is handled conservatively. |
| `milak-rad-book-quran` | OK — item 1's second question and answer directly compare 13:1, 15:1 and 27:1, including the separate relative clause and reversed book/Quran order. |
| `milak-rad-prostration` | OK — item 3 compares only 13:15/16:49 and explicitly names `من`/`ما` and the added angels. |
| `milak-rad-punishment` | OK — item 6 compares only 13:32/22:44 and names `عقاب`/`نكير`. |
| `milak-rad-arabic-revelation` | OK — item 7 compares only 13:37/20:113 and names `حكما`/`قرآنا`. |
| `milak-rad-messengers-order` | OK — item 8 compares only 13:38/30:47 and expressly asks about the position of `من قبلك`; the phrase-order highlights are supported. |
| `milak-ibrahim-path-of-praise` | OK — item 1 lists all three places and asks why `العزيز` occurs in Ibrahim and Saba but not Hajj. |
| `milak-ibrahim-counting-favors` | OK — item 3 compares only 14:34/16:18 and expressly contrasts their complete concluding clauses. |
| `milak-ibrahim-remember` | OK — item 4 compares only 14:52/38:29 and names the two verb forms. |
| `milak-hijr-book-quran` | OK — Hijr item 1 is the narrower direct pair 15:1/27:1; it is not identical to the separate three-member Rad discussion. |
| `milak-hijr-mocked-messengers` | OK — item 2 compares only 15:11/43:7 and names messenger/prophet. |
| `milak-hijr-enter-hearts` | OK — item 3 compares only 15:12/26:200 and names the present/past verb forms. |
| `milak-hijr-promised-son` | OK — item 5 directly lists all three announcements and contrasts `عليم` with `حليم`; varying surrounding verbs are not highlighted. |
| `milak-hijr-lower-wing` | OK — item 7 compares only 15:88/26:215 and expressly asks about the added `لمن اتبعك`. |
| `milak-nahl-deeds-consequences` | OK — item 4 compares only 16:34/39:51 and names `عملوا`/`كسبوا`. |
| `milak-nahl-some-associate` | OK — item 5's second question compares the three pronoun formulations in 16:54, 29:65 and 30:33; the adjacent consequence verses belong to the separate existing match. |
| `milak-nahl-highest-example` | OK — item 6 compares only 16:60/30:27 and asks specifically about the added heavens-and-earth phrase; `ولله`/`وله` is conservatively unhighlighted. |
| `milak-nahl-hearing-sight-thanks` | OK — item 11 lists exactly 16:78, 23:78 and 67:23 and contrasts hoped-for gratitude with little/no gratitude. |
| `milak-isra-prevented-belief` | OK — item 4 compares only 17:94/18:55 and asks about the added request for forgiveness. |
| `milak-isra-recompense-hell` | OK — item 5 compares only 17:98/18:106 and asks specifically about the explicit `جهنم`. |
| `milak-kahf-human-messenger` | OK — item 7 compares only 18:110/21:108 and asks about the added `أنا بشر مثلكم`; the stored range uses the shared revelation/unitary-God wording as well. |
| `milak-maryam-not-rebellious` | OK — item 1 compares only 19:14/19:32; its explanation directly distinguishes `عصيا`/`شقيا`, while other wording is not inferred as a diff. |
| `milak-maryam-day-warning` | OK — item 3 compares only 19:39/40:18 and names the two day descriptions. |
| `milak-maryam-aaron-status` | OK — item 4 compares only 19:53/25:35 and explicitly contrasts prophet/minister. |
| `milak-taha-fire-news` | OK — item 1's enumerated questions concern exactly the three fire announcements at 20:10, 27:7 and 28:29; every highlighted clause is named in those questions. |
| `milak-taha-hour-coming` | OK — item 2 compares only 20:15/40:59 and separately asks about the two concluding clauses and emphatic lam. |
| `milak-taha-two-messengers` | OK — item 4 compares the Taha line with the two-ayah continuation 26:16–17; the three named contrasts are highlighted and the common send-Israel clause is retained without an inferred diff. |
| `milak-taha-earth-paths` | OK — item 5 compares only 20:53/43:10 and names `سلك`/`جعل`. |
| `milak-taha-righteous-work` | OK — item 6 compares only 20:112/21:94 and expressly names waw/fa and the two concluding assurances. |
| `milak-taha-patience-praise` | OK — item 8 directly quotes Taha, Qaf and Tur, including 52:49, then explicitly adds the Sad problem; the sunset forms and glorify/remember commands are the only highlighted differences. |

All 35 new entries retain the required `milak` source ID and exact imprint reference. All locators agree with raw volume 2, printed pp. 253–344 and Shamela page IDs 247–338. Their 92 member records decode to the intended phrases, are stored in the lowest member-surah file, and have valid contained diffs. No new entry has exactly the ayah set of a pre-change entry, so none was moved to the correspondence file.

### Existing-entry corroborations

All 43 claims in `corr-b5.json` were independently confirmed and retained unchanged. Each listed locator spans the actual numbered discussion, and each existing entry's ayah set is exactly the author's main compared set; explanatory examples and surrounding context were not promoted to members.

| Existing entry | Result |
| --- | --- |
| `durra-fussilat-mercy-after-hardship` | OK — Hud item 1, 11:10/41:50. |
| `durra-sajdah-doubt-taku-takun` | OK — Hud item 2, 11:17/11:109/32:23. |
| `durra-hud-losers` | OK — Hud item 3, 11:22/16:109. |
| `durra-hud-mercy-order` | OK — Hud item 4, 11:28/11:63. |
| `durra-muminun-ark-loading` | OK — Hud item 5, 11:40/23:27. |
| `durra-hud-worldly-curse` | OK — Hud item 7, 11:60/11:99. |
| `durra-hud-doubt-address` | OK — Hud item 8, 11:62/14:9. |
| `durra-hud-seized-by-cry` | OK — Hud item 9, 11:67/11:94. |
| `durra-ankabut-messengers-to-lot` | OK — Hud item 11, 11:77/29:33. |
| `durra-hud-night-departure` | OK — Hud item 12, 11:81/15:65; quoted wording resolves the faulty Hijr verse number. |
| `durra-hud-destroying-towns` | OK — Hud item 15, 11:117/28:59. |
| `durra-yusuf-maturity` | OK — Yusuf item 2, 12:22/28:14. |
| `durra-yusuf-travel-conjunction` | OK — Yusuf item 4, all seven listed travel questions. |
| `durra-rad-reflection-understanding` | OK — Rad item 2, 13:3/13:4. |
| `durra-furqan-benefit-harm-order` | OK — Rad item 4, 13:16/25:3. |
| `durra-ankabut-provision-expanded` | OK — Rad item 5, all five listed provision formulas. |
| `durra-ibrahim-rain-for-you` | OK — Ibrahim item 2, 14:32/27:60. |
| `durra-hijr-curse-possession` | OK — Hijr item 4, 15:35/38:78. |
| `durra-hijr-signs-number` | OK — Hijr item 6, 15:75/15:77. |
| `durra-nahl-signs-reflection` | OK — Nahl item 1, 16:11/16:12/16:13. |
| `durra-nahl-ships-order` | OK — Nahl item 2, 16:14/35:12. |
| `durra-nahl-hell-dwelling` | OK — Nahl item 3, 16:29/39:72/40:76; the quoted formula and argument resolve the Nahl reference slip. |
| `durra-nahl-enjoyment-warning` | OK — Nahl item 5's first question, 16:55/29:66/30:34. |
| `durra-nahl-accountability` | OK — Nahl item 7, 16:61/35:45; the named Fatir chapter and exact contrast resolve the duplicated Nahl quotation. |
| `durra-nahl-hearing-understanding-reflection` | OK — Nahl item 8, 16:65/16:67/16:69. |
| `durra-nahl-cattle-pronoun` | OK — Nahl item 8's separate pronoun comparison, 16:66/23:21. |
| `durra-nahl-old-age` | OK — Nahl item 9, 16:70/22:5. |
| `durra-nahl-denying-favor` | OK — Nahl item 10, 16:72/29:67. |
| `durra-anam-birds-conjunction` | OK — Nahl item 12, 16:79/67:19. |
| `nahl-witness` | OK — Nahl item 13, 16:84/16:89; the Nisa citation is explanatory evidence. |
| `nahl-guidance` | OK — Nahl item 14, 16:89/16:102. |
| `durra-zumar-best-deeds-relative` | OK — Nahl item 15, 16:96/16:97/39:35. |
| `durra-bani-israil-varied-examples` | OK — Isra item 1, 17:41/17:89/18:54. |
| `durra-saba-invoke-besides-him` | OK — Isra item 2, 17:56/34:22. |
| `durra-bani-israil-no-protector` | OK — Isra item 3, 17:68/17:69/17:75/17:86. |
| `durra-kahf-returned-to-lord` | OK — Kahf item 2, 18:36/41:50. |
| `durra-kahf-turning-away` | OK — Kahf item 3, 18:57/32:22. |
| `durra-kahf-grave-deed` | OK — Kahf item 4, 18:71/18:74. |
| `durra-kahf-did-i-not-tell` | OK — Kahf item 5, 18:72/18:75. |
| `durra-maryam-differing-factions` | OK — Maryam item 2, 19:37/43:65. |
| `durra-maryam-repentance-deed` | OK — Maryam item 5, 19:60/25:70. |
| `durra-taha-moses-commission` | OK — Taha item 3's seven stated commissioning matters; 20:33–35 are quoted surrounding purpose clauses rather than additional compared matters. |
| `durra-taha-former-generations` | OK — Taha item 7, 20:128/32:26. |

### Missed-item and final audit

No eligible numbered item was missed. Hud item 10 concerns two readings within one ayah, while Kahf items 1 and 6 concern internal wording within a single ayah; none can form the schema's required two-distinct-ayah group. The remaining numbered discussions are represented either by a new entry or a confirmed existing entry. No item was removed from `corr-b5.json`, no new entry was removed or altered, and no dataset correction was required.

Final counts: 92 pages checked; 78 numbered discussions inventoried; 35 new entries (23 pairs, 12 families), 92 new member records, and 43 confirmed existing-entry corroborations. Repository total: 330 entries, up from 295. Validator: `Validated 330 entries against private word table`. Tests: the unmodified suite first produced the permitted sibling-path-only failure (27 passed, 1 failed); a temporary pytest plugin redirected that module's `WORDS` constant to the supplied database, after which `28 passed in 8.23s`. The temporary plugin was removed, tracked tests were not edited, and no build, publication, commit or push was performed.


---

# Milak al-Tawil: batch b6

Reviewed every author discussion starting on Shamela 1419 pages 339–417, from Anbiya through Sad, including the complete answers. Sad item 3 ends on 417; no continuation beyond the assigned range was needed. All 79 raw-page titles identify volume 2, with printed pages 345–423.

- 56 discussions found: 55 numbered discussions and the sole unnumbered Saba discussion (recorded as item 1).
- 60 comparison units reviewed, including separately compared places within a discussion.
- 16 verified entries added; 67 member records; 15 entries with diffs.
- 43 distinct existing entries corroborated. The Sajdah/Saba relative-pronoun pair is discussed both within Hajj item 2 and in Sajdah item 1; its one corroboration record uses the dedicated Sajdah discussion.
- 0 whole discussions skipped. 1 ambiguous comparator within Sad item 3 is excluded; every discussion still compares at least two identifiable Quran places.
- All pre-existing entries remain unchanged; exact member-set matches were not inserted.

## Every skip

| Discussion | Page | Reason |
| --- | --- | --- |
| Sad item 3, one supporting comparator only | vol. 2, p. 419; Shamela 1419 page 413 | The partial patience-and-praise quotation matches both 20:130 and 50:39. The author does not name its surah or quote distinguishing words. The supplied parenthetical citation points to Qaf, but editorial verse references are not used to resolve authorial ambiguity. Neither candidate is included on this basis. The six other explicit, identifiable members are retained. |

## Added entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-anbiya-deaf-hearing` | vol. 2, pp. 347-348, item 3; Shamela 1419 page 341-342 | 21:45, 27:80, 30:52 | yes |
| `milak-anbiya-abraham-worship-question` | vol. 2, pp. 348-349, item 4; Shamela 1419 page 342-343 | 21:52, 26:70 | yes |
| `milak-anbiya-job-affliction` | vol. 2, pp. 350-351, item 6; Shamela 1419 page 344-345 | 21:83, 38:41 | yes |
| `milak-hajj-creation-stages` | vol. 2, pp. 357-358, item 1; Shamela 1419 page 351-352 | 22:5, 40:67 | yes |
| `milak-muminun-believers-qualities` | vol. 2, pp. 364-367, item 1; Shamela 1419 page 358-361 | 23:2, 23:3, 23:4, 23:5, 23:6, 23:7, 23:8, 23:9, 70:23, 70:24, 70:25, 70:26, 70:27, 70:28, 70:29, 70:30, 70:31, 70:32, 70:33, 70:34 | yes |
| `milak-nur-clarifying-signs` | vol. 2, pp. 372-373, item 2; Shamela 1419 page 366-367 | 2:219, 2:221, 24:58, 24:59 | yes |
| `milak-furqan-deities-besides-him` | vol. 2, p. 374, item 1; Shamela 1419 page 368 | 25:3, 36:74 | yes |
| `milak-naml-moses-reassurance` | vol. 2, pp. 379-380, item 1; Shamela 1419 page 373-374 | 27:10, 27:11, 28:31 | yes |
| `milak-ankabut-confession-conclusions` | vol. 2, pp. 391-393, item 5; Shamela 1419 page 385-387 | 29:61, 29:63, 31:25, 43:9 | yes |
| `milak-ahzab-truthful-recompense` | vol. 2, p. 405, item 1; Shamela 1419 page 399 | 33:8, 33:24 | yes |
| `milak-ahzab-divine-practice-endings` | vol. 2, pp. 405-407, item 2; Shamela 1419 page 399-401 | 33:38, 33:62 | yes |
| `milak-saba-sign-singular-plural` | vol. 2, pp. 408-409, item 1; Shamela 1419 page 402-403 | 34:9, 34:19 | yes |
| `milak-saffat-child-qualities` | vol. 2, pp. 411-412, item 3; Shamela 1419 page 405-406 | 37:101, 51:28 | yes |
| `milak-saffat-watch-them` | vol. 2, pp. 412-413, item 4; Shamela 1419 page 406-407 | 37:175, 37:179 | yes |
| `milak-sad-denying-nations-order` | vol. 2, pp. 415-419, item 2; Shamela 1419 page 409-413 | 22:42, 22:43, 22:44, 38:12, 38:13, 38:14, 50:12, 50:13, 50:14 | yes |
| `milak-sad-patience-instructions` | vol. 2, pp. 419-423, item 3; Shamela 1419 page 413-417 | 16:127, 18:28, 38:17, 46:35, 52:48, 68:48 | no |

## Complete discussion inventory

| Chapter / item | Shamela pages | Entry id | Disposition |
| --- | --- | --- | --- |
| anbiya 1 | 339-340 | `durra-shuara-new-reminder` | corroborated |
| anbiya 2 | 340-341 | `durra-anbiya-mocking-the-prophet` | corroborated |
| anbiya 3 | 341-342 | `milak-anbiya-deaf-hearing` | added |
| anbiya 4 | 342-343 | `durra-anbiya-fathers-worship` | corroborated |
| anbiya 4 | 342-343 | `milak-anbiya-abraham-worship-question` | added |
| anbiya 5 | 343-344 | `durra-anbiya-abraham-plot` | corroborated |
| anbiya 6 | 344-345 | `durra-anbiya-job-mercy` | corroborated |
| anbiya 6 | 344-345 | `milak-anbiya-job-affliction` | added |
| anbiya 7 | 345-346 | `durra-anbiya-mary-breath` | corroborated |
| anbiya 8 | 347-350 | `durra-anbiya-one-community` | corroborated |
| anbiya 8 | 347-350 | `durra-anbiya-divided-affair` | corroborated |
| hajj 1 | 351-352 | `milak-hajj-creation-stages` | added |
| hajj 2 | 352-353 | `durra-hajj-escape-distress` | corroborated |
| hajj 2 | 353 | `durra-sajdah-fire-relative` | corroborated again in Sajdah 1 |
| hajj 3 | 353-354 | `durra-hajj-towns-destroyed-respite` | corroborated |
| hajj 4 | 354-355 | `durra-sajdah-day-measure` | corroborated |
| hajj 5 | 355-356 | `durra-hajj-believers-reward` | corroborated |
| hajj 6 | 356-357 | `durra-hajj-false-deities` | corroborated |
| hajj 7 | 357 | `durra-hajj-rich-praiseworthy` | corroborated |
| muminun 1 | 358-361 | `milak-muminun-believers-qualities` | added |
| muminun 2 | 361-362 | `durra-muminun-chiefs-word-order` | corroborated |
| muminun 3 | 362-363 | `durra-muminun-away-with-people` | corroborated |
| muminun 4 | 363-364 | `durra-muminun-promised-word-order` | corroborated |
| muminun 5 | 364-365 | `durra-muminun-confession-endings` | corroborated |
| nur 1 | 366 | `durra-nur-favor-endings` | corroborated |
| nur 2 | 366-367 | `milak-nur-clarifying-signs` | added |
| furqan 1 | 368 | `milak-furqan-deities-besides-him` | added |
| shuara 1 | 369 | `durra-zukhruf-returning-to-lord` | corroborated |
| shuara 2 | 369-371 | `durra-shuara-what-you-worship` | corroborated |
| shuara 3 | 371 | `durra-shuara-divine-actions-emphasis` | corroborated |
| shuara 4 | 371-372 | `durra-shuara-human-messenger` | corroborated |
| naml 1 | 373-374 | `milak-naml-moses-reassurance` | added |
| naml 2 | 374-376 | `durra-naml-god-beside-allah` | corroborated |
| qasas 1 | 377-378 | `durra-yasin-farthest-city` | corroborated |
| qasas 2 | 378-380 | `durra-qasas-worldly-enjoyment` | corroborated |
| qasas 3 | 380 | `durra-qasas-perpetual-night-day` | corroborated |
| ankabut 1 | 381-383 | `durra-ankabut-parents-counsel` | corroborated |
| ankabut 2 | 383-384 | `durra-ankabut-cannot-escape` | corroborated |
| ankabut 3 | 384 | `durra-ankabut-signs-for-believers` | corroborated |
| ankabut 4 | 385 | `durra-ankabut-denying-signs` | corroborated |
| ankabut 5 | 385-387 | `milak-ankabut-confession-conclusions` | added |
| rum 1 | 388-391 | `durra-rum-earlier-nations` | corroborated |
| rum 2 | 392-393 | `durra-rum-signs-endings` | corroborated |
| rum 3 | 393-394 | `durra-rum-seeing-knowing-provision` | corroborated |
| rum 4 | 394-395 | `durra-shura-irrevocable-day` | corroborated |
| rum 5 | 395 | `durra-rum-ships-therein` | corroborated |
| luqman 1 | 396 | `durra-jathiyah-arrogant-hearer` | corroborated |
| luqman 2 | 396-397 | `durra-shura-resolute-affairs` | corroborated |
| luqman 3 | 397 | `durra-luqman-appointed-term` | corroborated |
| sajdah 1 | 398 | `durra-sajdah-fire-relative` | corroborated |
| ahzab 1 | 399 | `milak-ahzab-truthful-recompense` | added |
| ahzab 2 | 399-401 | `milak-ahzab-divine-practice-endings` | added |
| saba 1 | 402-403 | `milak-saba-sign-singular-plural` | added |
| saffat 1 | 404 | `durra-saffat-raised-recompensed` | corroborated |
| saffat 2 | 404-405 | `durra-saffat-reward-good-doers` | corroborated |
| saffat 3 | 405-406 | `milak-saffat-child-qualities` | added |
| saffat 4 | 406-407 | `milak-saffat-watch-them` | added |
| sad 1 | 408-409 | `durra-sad-astonished-speech` | corroborated |
| sad 2 | 409-413 | `milak-sad-denying-nations-order` | added |
| sad 3 | 413-417 | `milak-sad-patience-instructions` | added |

## Corroboration locators

| Existing entry id | Locator | Members |
| --- | --- | --- |
| `durra-shuara-new-reminder` | vol. 2, pp. 345-346, item 1; Shamela 1419 page 339-340 | 21:2, 26:5 |
| `durra-anbiya-mocking-the-prophet` | vol. 2, pp. 346-347, item 2; Shamela 1419 page 340-341 | 21:36, 25:41 |
| `durra-anbiya-fathers-worship` | vol. 2, pp. 348-349, item 4; Shamela 1419 page 342-343 | 21:53, 26:74 |
| `durra-anbiya-abraham-plot` | vol. 2, pp. 349-350, item 5; Shamela 1419 page 343-344 | 21:70, 37:98 |
| `durra-anbiya-job-mercy` | vol. 2, pp. 350-351, item 6; Shamela 1419 page 344-345 | 21:84, 38:43 |
| `durra-anbiya-mary-breath` | vol. 2, pp. 351-352, item 7; Shamela 1419 page 345-346 | 21:91, 66:12 |
| `durra-anbiya-one-community` | vol. 2, pp. 353-356, item 8; Shamela 1419 page 347-350 | 21:92, 23:52 |
| `durra-anbiya-divided-affair` | vol. 2, pp. 353-356, item 8; Shamela 1419 page 347-350 | 21:93, 23:53 |
| `durra-hajj-escape-distress` | vol. 2, pp. 358-359, item 2; Shamela 1419 page 352-353 | 22:22, 32:20 |
| `durra-hajj-towns-destroyed-respite` | vol. 2, pp. 359-360, item 3; Shamela 1419 page 353-354 | 22:45, 22:48 |
| `durra-sajdah-day-measure` | vol. 2, pp. 360-361, item 4; Shamela 1419 page 354-355 | 22:47, 32:5, 70:4 |
| `durra-hajj-believers-reward` | vol. 2, pp. 361-362, item 5; Shamela 1419 page 355-356 | 22:50, 22:56 |
| `durra-hajj-false-deities` | vol. 2, pp. 362-363, item 6; Shamela 1419 page 356-357 | 22:62, 31:30 |
| `durra-hajj-rich-praiseworthy` | vol. 2, p. 363, item 7; Shamela 1419 page 357 | 22:64, 31:26 |
| `durra-muminun-chiefs-word-order` | vol. 2, pp. 367-368, item 2; Shamela 1419 page 361-362 | 23:24, 23:33 |
| `durra-muminun-away-with-people` | vol. 2, pp. 368-369, item 3; Shamela 1419 page 362-363 | 23:41, 23:44 |
| `durra-muminun-promised-word-order` | vol. 2, pp. 369-370, item 4; Shamela 1419 page 363-364 | 23:83, 27:68 |
| `durra-muminun-confession-endings` | vol. 2, pp. 370-371, item 5; Shamela 1419 page 364-365 | 23:85, 23:87, 23:89 |
| `durra-nur-favor-endings` | vol. 2, p. 372, item 1; Shamela 1419 page 366 | 24:10, 24:20 |
| `durra-zukhruf-returning-to-lord` | vol. 2, p. 375, item 1; Shamela 1419 page 369 | 26:50, 43:14 |
| `durra-shuara-what-you-worship` | vol. 2, pp. 375-377, item 2; Shamela 1419 page 369-371 | 26:70, 37:85 |
| `durra-shuara-divine-actions-emphasis` | vol. 2, p. 377, item 3; Shamela 1419 page 371 | 26:79, 26:80, 26:81 |
| `durra-shuara-human-messenger` | vol. 2, pp. 377-378, item 4; Shamela 1419 page 371-372 | 26:154, 26:186 |
| `durra-naml-god-beside-allah` | vol. 2, pp. 380-382, item 2; Shamela 1419 page 374-376 | 27:60, 27:61, 27:62, 27:63, 27:64 |
| `durra-yasin-farthest-city` | vol. 2, pp. 383-384, item 1; Shamela 1419 page 377-378 | 28:20, 36:20 |
| `durra-qasas-worldly-enjoyment` | vol. 2, pp. 384-386, item 2; Shamela 1419 page 378-380 | 28:60, 42:36 |
| `durra-qasas-perpetual-night-day` | vol. 2, p. 386, item 3; Shamela 1419 page 380 | 28:71, 28:72 |
| `durra-ankabut-parents-counsel` | vol. 2, pp. 387-389, item 1; Shamela 1419 page 381-383 | 29:8, 31:14, 31:15, 46:15 |
| `durra-ankabut-cannot-escape` | vol. 2, pp. 389-390, item 2; Shamela 1419 page 383-384 | 29:22, 42:31 |
| `durra-ankabut-signs-for-believers` | vol. 2, p. 390, item 3; Shamela 1419 page 384 | 29:24, 29:44 |
| `durra-ankabut-denying-signs` | vol. 2, p. 391, item 4; Shamela 1419 page 385 | 29:47, 29:49 |
| `durra-rum-earlier-nations` | vol. 2, pp. 394-397, item 1; Shamela 1419 page 388-391 | 30:9, 35:44, 40:21, 40:82 |
| `durra-rum-signs-endings` | vol. 2, pp. 398-399, item 2; Shamela 1419 page 392-393 | 30:21, 30:22, 30:23, 30:24 |
| `durra-rum-seeing-knowing-provision` | vol. 2, pp. 399-400, item 3; Shamela 1419 page 393-394 | 30:37, 39:52 |
| `durra-shura-irrevocable-day` | vol. 2, pp. 400-401, item 4; Shamela 1419 page 394-395 | 30:43, 42:47 |
| `durra-rum-ships-therein` | vol. 2, p. 401, item 5; Shamela 1419 page 395 | 30:46, 45:12 |
| `durra-jathiyah-arrogant-hearer` | vol. 2, p. 402, item 1; Shamela 1419 page 396 | 31:7, 45:8 |
| `durra-shura-resolute-affairs` | vol. 2, pp. 402-403, item 2; Shamela 1419 page 396-397 | 31:17, 42:43 |
| `durra-luqman-appointed-term` | vol. 2, p. 403, item 3; Shamela 1419 page 397 | 31:29, 35:13, 39:5 |
| `durra-sajdah-fire-relative` | vol. 2, p. 404, item 1; Shamela 1419 page 398 | 32:20, 34:42 |
| `durra-saffat-raised-recompensed` | vol. 2, p. 410, item 1; Shamela 1419 page 404 | 37:16, 37:53 |
| `durra-saffat-reward-good-doers` | vol. 2, pp. 410-411, item 2; Shamela 1419 page 404-405 | 37:80, 37:105, 37:110, 37:121, 37:131 |
| `durra-sad-astonished-speech` | vol. 2, pp. 414-415, item 1; Shamela 1419 page 408-409 | 38:4, 50:2 |

## Judgement calls and coordinate review

- The author’s comparison setup and explicit comparisons in answers determine membership. Verses used merely as contextual, grammatical or theological evidence are excluded. Fatir and Yasin have only a backward reference on page 403, not additional discussions to invent or skip.
- Anbiya item 4 separates the ancestors’ response (existing entry) from Abraham’s two questions (new pair). Item 6 separates the existing mercy pair from the explicitly contrasted pleas. Item 8 has two existing pairs, corresponding to the two consecutive compared clauses.
- Nur item 2 includes Baqarah 2:219 and 2:221 because the author expressly compares the same definite/possessive alternation. His aside on omitted conditional answers in Nur item 1 concerns the same existing pair, so it requires no additional entry.
- The Mu’minun qualities family includes 23:2-9 and 70:23-34. Openings and reward descriptions supply context; the author asks about the qualities. Shared qualities receive no diff. His named distinct qualities receive their exact cells, including the continuation ayahs 70:25 and 70:28.
- Naml item 1 does not compare Qasas 28:32. Saffat item 4 does not compare 37:174 or 37:178. Their narrower memberships therefore form new entries under the partial-overlap rule.
- Ankabut item 5 explicitly compares all four confessions and endings, a broader set than the existing two-verse praise entry.
- Ahzab item 1 is retained because it explicitly compares two Quran places, although the author calls it similar to, rather than strictly part of, his main type. Its named differing conclusions supply the diffs.
- Sad item 2 explicitly adds Hajj 22:42-44 in an objection and answer about ordering. Its general references to the long narratives in Araf, Hud and Shuara do not establish additional short comparison members. Sad item 3 includes three uniquely identifiable ordinary patience instructions and the three prophet-related instructions; the fourth ordinary quotation is ambiguous as detailed above. No lexical diff is asserted for this contextual comparison.
- Coordinates were derived by unique contiguous phrase matching against tools.dataset.read_words, not by counting Arabic tokens. Every resulting range and diff was decoded and reviewed; attached particles and multi-token vocatives remain whole app cells. Absent words receive no diff cell. The Saffat watch-pair highlights only the word carrying the added object pronoun.
- Corroborations do not change existing sources or highlights. The source ref string follows the requested edition verbatim. Source page endpoints use the JSONL printed pagination and raw HTML volume metadata.

## Validation

The required validator passed:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 311 entries against private word table
```

The literal pytest command initially produced 27 passes and one failure solely because the existing real-data fixture resolves its database relative to a sibling Quran checkout, absent from this worktree. No assertion failed and no tracked test was edited. A temporary pytest plugin changed only that test module's WORDS path to the supplied database:

```text
PYTEST_PLUGINS=milak_b6_test_env ~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 8.62s
```

The temporary plugin, extraction helper and audit scratch file were removed. The bare test command still requires the same database-path setup in this isolated worktree. All 295 pre-existing entries were compared as complete JSON objects against HEAD and are unchanged. All 16 additions have distinct member sets, none matching a pre-existing entry. Every raw-page title in 339–417 was checked as volume 2, and every printed page number equals its Shamela page ID plus six. A heading scan independently counted 55 numbered discussions, plus the unnumbered Saba discussion.

Only data files changed. README, schema, tools and tests were not modified. No book text, raw HTML or word table was copied into the repository. No build, publication, commit or push was performed.

## New coordinate audit

| Entry id | Ayah | Ranges | Diff ranges | Decoded diff |
| --- | --- | --- | --- | --- |
| `milak-anbiya-deaf-hearing` | 21:45 | `[[5, 11]]` | `[[10, 11]]` | ما ينذرون |
| `milak-anbiya-deaf-hearing` | 27:80 | `[[5, 11]]` | `[[10, 11]]` | ولوا مدبرين |
| `milak-anbiya-deaf-hearing` | 30:52 | `[[5, 11]]` | `[[10, 11]]` | ولوا مدبرين |
| `milak-anbiya-abraham-worship-question` | 21:52 | `[[1, 11]]` | `[[6, 11]]` | هاذه التماثيل التي انتم لها عاكفون |
| `milak-anbiya-abraham-worship-question` | 26:70 | `[[1, 6]]` | `[[6, 6]]` | تعبدون |
| `milak-anbiya-job-affliction` | 21:83 | `[[2, 10]]` | `[[7, 7]]` | الضر |
| `milak-anbiya-job-affliction` | 38:41 | `[[4, 11]]` | `[[9, 11]]` | الشيطان بنصب وعذاب |
| `milak-hajj-creation-stages` | 22:5 | `[[9, 49]]` | `[[19, 34]]` | ثم من مضغة مخلقة وغير مخلقة لنبين لكم ونقر في الارحام ما نشاء الى اجل مسمى |
| `milak-hajj-creation-stages` | 40:67 | `[[1, 30]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 23:2 | `[[1, 5]]` | `[[3, 5]]` | في صلاتهم خاشعون |
| `milak-muminun-believers-qualities` | 23:3 | `[[1, 5]]` | `[[3, 5]]` | عن اللغو معرضون |
| `milak-muminun-believers-qualities` | 23:4 | `[[1, 4]]` | `[[3, 4]]` | للزكاة فاعلون |
| `milak-muminun-believers-qualities` | 23:5 | `[[1, 4]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 23:6 | `[[1, 10]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 23:7 | `[[1, 7]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 23:8 | `[[1, 5]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 23:9 | `[[1, 5]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 70:23 | `[[1, 5]]` | `[[3, 5]]` | على صلاتهم دايمون |
| `milak-muminun-believers-qualities` | 70:24 | `[[1, 5]]` | `[[2, 5]]` | في اموالهم حق معلوم |
| `milak-muminun-believers-qualities` | 70:25 | `[[1, 2]]` | `[[1, 2]]` | للسايل والمحروم |
| `milak-muminun-believers-qualities` | 70:26 | `[[1, 4]]` | `[[2, 4]]` | يصدقون بيوم الدين |
| `milak-muminun-believers-qualities` | 70:27 | `[[1, 6]]` | `[[3, 6]]` | من عذاب ربهم مشفقون |
| `milak-muminun-believers-qualities` | 70:28 | `[[1, 5]]` | `[[1, 5]]` | ان عذاب ربهم غير مامون |
| `milak-muminun-believers-qualities` | 70:29 | `[[1, 4]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 70:30 | `[[1, 10]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 70:31 | `[[1, 7]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 70:32 | `[[1, 5]]` | `[]` | — |
| `milak-muminun-believers-qualities` | 70:33 | `[[1, 4]]` | `[[3, 4]]` | بشهاداتهم قايمون |
| `milak-muminun-believers-qualities` | 70:34 | `[[1, 5]]` | `[]` | — |
| `milak-nur-clarifying-signs` | 2:219 | `[[20, 24]]` | `[[24, 24]]` | الايات |
| `milak-nur-clarifying-signs` | 2:221 | `[[35, 37]]` | `[[36, 36]]` | اياته |
| `milak-nur-clarifying-signs` | 24:58 | `[[42, 49]]` | `[[46, 46]]` | الايات |
| `milak-nur-clarifying-signs` | 24:59 | `[[12, 19]]` | `[[16, 16]]` | اياته |
| `milak-furqan-deities-besides-him` | 25:3 | `[[1, 4]]` | `[[3, 3]]` | دونه |
| `milak-furqan-deities-besides-him` | 36:74 | `[[1, 5]]` | `[[3, 4]]` | دون الله |
| `milak-naml-moses-reassurance` | 27:10 | `[[3, 19]]` | `[[15, 19]]` | اني لا يخاف لدي المرسلون |
| `milak-naml-moses-reassurance` | 27:11 | `[[1, 11]]` | `[[1, 11]]` | الا من ظلم ثم بدل حسنا بعد سوء فاني غفور رحيم |
| `milak-naml-moses-reassurance` | 28:31 | `[[4, 19]]` | `[[17, 19]]` | انك من الامنين |
| `milak-ankabut-confession-conclusions` | 29:61 | `[[1, 13]]` | `[[12, 13]]` | فانى يوفكون |
| `milak-ankabut-confession-conclusions` | 29:63 | `[[1, 22]]` | `[[16, 22]]` | قل الحمد لله بل اكثرهم لا يعقلون |
| `milak-ankabut-confession-conclusions` | 31:25 | `[[1, 15]]` | `[[9, 15]]` | قل الحمد لله بل اكثرهم لا يعلمون |
| `milak-ankabut-confession-conclusions` | 43:9 | `[[1, 10]]` | `[[8, 10]]` | خلقهن العزيز العليم |
| `milak-ahzab-truthful-recompense` | 33:8 | `[[1, 8]]` | `[[5, 8]]` | واعد للكافرين عذابا اليما |
| `milak-ahzab-truthful-recompense` | 33:24 | `[[1, 11]]` | `[[5, 11]]` | ويعذب المنافقين ان شاء او يتوب عليهم |
| `milak-ahzab-divine-practice-endings` | 33:38 | `[[11, 22]]` | `[[18, 22]]` | وكان امر الله قدرا مقدورا |
| `milak-ahzab-divine-practice-endings` | 33:62 | `[[1, 12]]` | `[[8, 12]]` | ولن تجد لسنة الله تبديلا |
| `milak-saba-sign-singular-plural` | 34:9 | `[[23, 29]]` | `[[26, 26]]` | لاية |
| `milak-saba-sign-singular-plural` | 34:19 | `[[13, 19]]` | `[[16, 16]]` | لايات |
| `milak-saffat-child-qualities` | 37:101 | `[[1, 3]]` | `[[3, 3]]` | حليم |
| `milak-saffat-child-qualities` | 51:28 | `[[7, 9]]` | `[[9, 9]]` | عليم |
| `milak-saffat-watch-them` | 37:175 | `[[1, 3]]` | `[[1, 1]]` | وابصرهم |
| `milak-saffat-watch-them` | 37:179 | `[[1, 3]]` | `[]` | — |
| `milak-sad-denying-nations-order` | 22:42 | `[[4, 9]]` | `[[6, 9]]` | قوم نوح وعاد وثمود |
| `milak-sad-denying-nations-order` | 22:43 | `[[1, 4]]` | `[[1, 4]]` | وقوم ابراهيم وقوم لوط |
| `milak-sad-denying-nations-order` | 22:44 | `[[1, 8]]` | `[[1, 4]]` | واصحاب مدين وكذب موسى |
| `milak-sad-denying-nations-order` | 38:12 | `[[1, 8]]` | `[[3, 8]]` | قوم نوح وعاد وفرعون ذو الاوتاد |
| `milak-sad-denying-nations-order` | 38:13 | `[[1, 7]]` | `[[1, 5]]` | وثمود وقوم لوط واصحاب الايكة |
| `milak-sad-denying-nations-order` | 38:14 | `[[1, 7]]` | `[[7, 7]]` | عقاب |
| `milak-sad-denying-nations-order` | 50:12 | `[[1, 7]]` | `[[3, 7]]` | قوم نوح واصحاب الرس وثمود |
| `milak-sad-denying-nations-order` | 50:13 | `[[1, 4]]` | `[[1, 4]]` | وعاد وفرعون واخوان لوط |
| `milak-sad-denying-nations-order` | 50:14 | `[[1, 9]]` | `[[1, 4], [9, 9]]` | واصحاب الايكة وقوم تبع ; وعيد |
| `milak-sad-patience-instructions` | 16:127 | `[[1, 5]]` | `[]` | — |
| `milak-sad-patience-instructions` | 18:28 | `[[1, 10]]` | `[]` | — |
| `milak-sad-patience-instructions` | 38:17 | `[[1, 11]]` | `[]` | — |
| `milak-sad-patience-instructions` | 46:35 | `[[1, 7]]` | `[]` | — |
| `milak-sad-patience-instructions` | 52:48 | `[[1, 5]]` | `[]` | — |
| `milak-sad-patience-instructions` | 68:48 | `[[1, 7]]` | `[]` | — |

## Independent check

I independently checked the uncommitted objects against `HEAD`, all raw book pages from Shamela page IDs 339–417, the QUL word table through `tools.dataset.read_words`, the dataset contract, the reviewed Durra examples, and R186–R187. The source metadata in all 79 raw HTML pages says volume 2, and each `citation_firstpage` agrees with the JSONL `page_num`. All 16 additions use the required `milak` source id and exact edition reference, have the right item/page locator, and are stored under the lowest member surah. A structural comparison against `HEAD` confirms that all 295 pre-existing entry objects are byte-for-byte equivalent as parsed JSON; the changes only add new objects.

### New entries

| Entry | Independent disposition |
| --- | --- |
| `milak-anbiya-deaf-hearing` | OK. Item 3 compares exactly 21:45, 27:80 and 30:52; the ranges reproduce the hearing clauses and the diffs reproduce only the named endings. |
| `milak-anbiya-abraham-worship-question` | OK. Item 4's second question compares exactly 21:52 and 26:70; the separate ancestors' answer remains a corroboration of the existing Durra pair. |
| `milak-anbiya-job-affliction` | OK. Item 6 explicitly contrasts the two pleas at 21:83 and 38:41; the mercy/remembrance conclusions remain a separate corroboration. |
| `milak-hajj-creation-stages` | OK. Item 1 compares 22:5 and 40:67, and the only highlight is the block of additional stages the author explicitly identifies in Hajj. |
| `milak-muminun-believers-qualities` | OK. Item 1 compares the qualities at 23:2–9 and 70:23–34; shared qualities are unhighlighted and only the explicitly enumerated distinct qualities carry diffs. |
| `milak-nur-clarifying-signs` | OK. Item 2 compares 24:58/59 and explicitly adduces the same definite/possessive alternation at 2:219/221. |
| `milak-furqan-deities-besides-him` | OK. Item 1 compares exactly 25:3 and 36:74 and names the pronoun versus the explicit divine name. |
| `milak-naml-moses-reassurance` | OK. Item 1 compares 27:10–11 with 28:31; 28:32 is not part of this question. The ranges and detailed/concise reassurance diffs match the text. |
| `milak-ankabut-confession-conclusions` | OK. Item 5 explicitly treats 29:61, 29:63, 31:25 and 43:9; only the named conclusions are highlighted. |
| `milak-ahzab-truthful-recompense` | OK. Item 1 expressly compares 33:8 and 33:24, while noting that the example resembles rather than belongs to the author's principal category; the differing conclusions are the only diffs. |
| `milak-ahzab-divine-practice-endings` | OK. Item 2 compares exactly 33:38 and 33:62 and explicitly contrasts their endings. |
| `milak-saba-sign-singular-plural` | OK. The sole, unnumbered Saba discussion compares exactly 34:9 and 34:19; positional `item 1` is the correct locator and the singular/plural cells are exact. |
| `milak-saffat-child-qualities` | OK. Item 3 compares exactly 37:101 and 51:28 and names `halim` versus `alim`. |
| `milak-saffat-watch-them` | OK. Item 4 compares only 37:175 and 37:179; only the existing cell carrying the added object pronoun is highlighted. |
| `milak-sad-denying-nations-order` | OK. Item 2 compares the lists at 38:12–14 and 50:12–14, explicitly brings 22:42–44 into the objection and answer, and separately names `iqab` versus `waid`. Passing narrative references are not members. |
| `milak-sad-patience-instructions` | Corrected. The source explicitly cites Qaf 50:39 after quoting `فاصبر على ما يقولون وسبح بحمد ربك`; it is not ambiguous with 20:130. I added member `50:39` with range `[[1, 7]]`, decoded as `فاصبر على ما يقولون وسبح بحمد ربك`, and replaced the erroneous ambiguity note. The final set is the three prophet-related instructions at 38:17, 46:35 and 68:48 plus the four ordinary examples at 16:127, 18:28, 50:39 and 52:48. No lexical diff is asserted. |

All 68 final member ranges decode to the compared wording. Every diff is contained in its member range and is limited to wording the author explicitly contrasts. None of the 16 final ayah sets equals a pre-change entry's ayah set.

### Corroborations

All 43 claimed corroborations have exactly the ayah set compared by the cited Milak discussion and the correct volume, printed-page, item and Shamela locator. No item was removed from or added to `corr-b6.json`:

- Anbiya: `durra-shuara-new-reminder`, `durra-anbiya-mocking-the-prophet`, `durra-anbiya-fathers-worship`, `durra-anbiya-abraham-plot`, `durra-anbiya-job-mercy`, `durra-anbiya-mary-breath`, `durra-anbiya-one-community`, `durra-anbiya-divided-affair`.
- Hajj: `durra-hajj-escape-distress`, `durra-hajj-towns-destroyed-respite`, `durra-sajdah-day-measure`, `durra-hajj-believers-reward`, `durra-hajj-false-deities`, `durra-hajj-rich-praiseworthy`.
- Muminun and Nur: `durra-muminun-chiefs-word-order`, `durra-muminun-away-with-people`, `durra-muminun-promised-word-order`, `durra-muminun-confession-endings`, `durra-nur-favor-endings`.
- Shuara through Qasas: `durra-zukhruf-returning-to-lord`, `durra-shuara-what-you-worship`, `durra-shuara-divine-actions-emphasis`, `durra-shuara-human-messenger`, `durra-naml-god-beside-allah`, `durra-yasin-farthest-city`, `durra-qasas-worldly-enjoyment`, `durra-qasas-perpetual-night-day`.
- Ankabut: `durra-ankabut-parents-counsel`, `durra-ankabut-cannot-escape`, `durra-ankabut-signs-for-believers`, `durra-ankabut-denying-signs`.
- Rum through Sajdah: `durra-rum-earlier-nations`, `durra-rum-signs-endings`, `durra-rum-seeing-knowing-provision`, `durra-shura-irrevocable-day`, `durra-rum-ships-therein`, `durra-jathiyah-arrogant-hearer`, `durra-shura-resolute-affairs`, `durra-luqman-appointed-term`, `durra-sajdah-fire-relative`.
- Saffat and Sad: `durra-saffat-raised-recompensed`, `durra-saffat-reward-good-doers`, `durra-sad-astonished-speech`.

### Completeness and final counts

The page scan finds 55 numbered discussions plus the unnumbered Saba discussion. Every one is represented. There are 59 entry dispositions for those 56 discussions because Anbiya items 4, 6 and 8 each correctly split into two distinct phrase groups. No numbered discussion was missed entirely; the only missed material was the 50:39 member added to the existing new patience entry.

Final counts are 16 new `milak-*` entries, 68 new member records, 43 retained corroborations, 295 unchanged pre-existing entries, and 311 repository entries after the additions. `corr-b6.json` remains at 43 records.

The required validator passes:

```text
Validated 311 entries against private word table
```

The literal pytest command produced 27 passes and one failure solely because `tests/test_dataset.py` resolves its real word database under an absent sibling checkout. A temporary pytest plugin redirected only that module's `WORDS` variable to the supplied database; it was removed immediately after the run. The permitted rerun passes:

```text
28 passed in 8.34s
```

No tracked code or test was edited. No build, publication, commit or push was performed.


---

# Milak al-Tawil — b7 — pages 418–513

Read all 96 supplied Shamela 1419 pages 418–513, from al-Zumar through al-Nas, including the complete answers. The last discussion ends on page 513; no later page was needed. Every heading beginning in this range is accounted for below. All 96 raw HTML titles identify volume 2 and agree with the JSONL printed pagination, pp. 424–519.

## Counts

- 71 discussions found, counting an unnumbered sole discussion as item 1 and retaining the author’s chapter numbering where supplied.
- 73 disposition records: Waqiah has separate ordered-signs and remember/thank comparisons; Mursalat has separate internal-repetition and cross-surah comparisons.
- 21 new verified entries: 7 pairs and 14 families, containing 64 member records. 17 entries have book-evidenced diffs; 4 have none.
- 49 corroborations of 49 distinct existing entries, written to `corr-b7.json` beside this report.
- 3 skipped discussions, listed individually below.
- All 295 pre-existing entries are unchanged as complete JSON objects. Their relative order within each file is preserved. No new entry has an ayah set identical to an existing entry or another new entry. Final dataset count: 316.

## Every skip

| Chapter / item | Locator | Reason |
| --- | --- | --- |
| fussilat / 1 | vol. 2, p. 434, item 1; Shamela 1419 page 428 | Cross-reference only: the author sends the creation discussion to the earlier Araf chapter; no second place is specified here. The substantive discussion belongs to the earlier heading owner. |
| muhammad / 2 | vol. 2, pp. 443-444, item 2; Shamela 1419 page 437-438 | Both nuzzilat and unzilat occur within 47:20. This is a one-ayah grammatical comparison, so it cannot supply the two distinct ayah members required by the dataset. |
| ikhlas / 1 | vol. 2, pp. 514-516, item 1; Shamela 1419 page 508-510 | Single-verse lexical exposition of ahad in 112:1. The other quotations illustrate grammatical uses of ahad and wahid; they are not set up as parallel passages being explained. |

The bare chapter cross-references for al-Ahqaf (page 436), al-Hujurat (page 440), and al-Maarij (page 477) do not introduce numbered discussions or new comparison groups. They are not additional items.

## Added entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `milak-zumar-revealed-to-upon` | vol. 2, p. 424, item 1; Shamela 1419 page 418 | 39:2, 39:41 | yes |
| `milak-zumar-evils-earned-done` | vol. 2, pp. 426-428, item 4; Shamela 1419 page 420-422 | 16:34, 39:48, 45:33 | yes |
| `milak-mumin-angels-intercession` | vol. 2, pp. 431-432, item 1; Shamela 1419 page 425-426 | 40:7, 42:5 | yes |
| `milak-jathiyah-signs-endings` | vol. 2, pp. 441-442, item 1; Shamela 1419 page 435-436 | 2:164, 45:3, 45:4, 45:5 | yes |
| `milak-muhammad-revelation-forms` | vol. 2, p. 443, item 1; Shamela 1419 page 437 | 47:9, 47:26 | yes |
| `milak-fath-laggards-address` | vol. 2, pp. 445-446, item 2; Shamela 1419 page 439-440 | 48:11, 48:15 | yes |
| `milak-dhariyat-oath-answers` | vol. 2, pp. 448-449, item 1; Shamela 1419 page 442-443 | 51:5, 51:6, 52:7, 52:8, 77:7 | yes |
| `milak-dhariyat-wealth-right` | vol. 2, p. 450, item 3; Shamela 1419 page 444 | 51:19, 70:24, 70:25 | yes |
| `milak-tur-servants` | vol. 2, pp. 453-454, item 1; Shamela 1419 page 447-448 | 52:24, 56:17, 76:19 | yes |
| `milak-tur-unseen-continuations` | vol. 2, pp. 454-456, item 2; Shamela 1419 page 448-450 | 52:41, 52:42, 68:47, 68:48 | no |
| `milak-qamar-repeated-warning` | vol. 2, pp. 459-460, item 1; Shamela 1419 page 453-454 | 54:16, 54:18, 54:21, 54:30 | no |
| `milak-hadid-light-order` | vol. 2, p. 468, item 3; Shamela 1419 page 462 | 57:12, 66:8 | yes |
| `milak-hadid-affliction` | vol. 2, pp. 468-469, item 4; Shamela 1419 page 462-463 | 57:22, 64:11 | yes |
| `milak-mulk-threats-order` | vol. 2, p. 479, item 1; Shamela 1419 page 473 | 6:65, 67:16, 67:17 | yes |
| `milak-qalam-tales-continuations` | vol. 2, pp. 480-481, item 1; Shamela 1419 page 474-475 | 68:15, 68:16, 83:13, 83:14 | yes |
| `milak-jinn-unseen-scope` | vol. 2, pp. 484-490, item 1; Shamela 1419 page 478-484 | 27:65, 72:26 | no |
| `milak-muzzammil-address-and-command` | vol. 2, pp. 491-492, item 1; Shamela 1419 page 485-486 | 73:1, 73:2, 74:1, 74:2 | yes |
| `milak-muddaththir-reminder-and-choice` | vol. 2, pp. 493-494, item 3; Shamela 1419 page 487-488 | 74:54, 74:55, 76:29 | yes |
| `milak-insan-circulation-and-vessels` | vol. 2, p. 497, item 1; Shamela 1419 page 491 | 56:17, 56:18, 76:15, 76:19 | yes |
| `milak-falaq-qualified-evils` | vol. 2, pp. 517-518, item 1; Shamela 1419 page 511-512 | 113:3, 113:4, 113:5 | yes |
| `milak-nas-repeated-people` | vol. 2, p. 519, item 1; Shamela 1419 page 513 | 114:1, 114:2, 114:3 | no |

## Corroborations

No existing entry was edited. This table’s diff column describes the existing entry’s unchanged highlights; no Milak diff evidence was added to those entries.

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-zumar-commanded-purpose` | vol. 2, pp. 424-426, item 2; Shamela 1419 page 418-420 | 39:11, 39:12 | yes |
| `durra-hadid-dry-stubble` | vol. 2, p. 426, item 3; Shamela 1419 page 420 | 39:21, 57:20 | yes |
| `durra-zumar-opened-gates` | vol. 2, pp. 428-430, item 5; Shamela 1419 page 422-424 | 39:71, 39:73 | yes |
| `durra-mumin-most-people-endings` | vol. 2, pp. 432-433, item 2; Shamela 1419 page 426-427 | 40:57, 40:59, 40:61 | yes |
| `durra-fussilat-arrival-emphasis` | vol. 2, p. 434, item 2; Shamela 1419 page 428 | 39:71, 39:73, 41:20, 43:38 | yes |
| `durra-fussilat-deferred-word` | vol. 2, p. 435, item 3; Shamela 1419 page 429 | 41:45, 42:14 | yes |
| `durra-fussilat-disbelief-conjunction` | vol. 2, pp. 435-436, item 4; Shamela 1419 page 429-430 | 41:52, 46:10 | yes |
| `durra-shura-divine-attributes` | vol. 2, pp. 437-438, item 1; Shamela 1419 page 431-432 | 42:50, 42:51 | yes |
| `durra-zukhruf-conjecture-endings` | vol. 2, pp. 439-440, item 1; Shamela 1419 page 433-434 | 43:20, 45:24 | yes |
| `durra-zukhruf-following-fathers` | vol. 2, p. 440, item 2; Shamela 1419 page 434 | 43:22, 43:23 | yes |
| `durra-fath-knowing-mighty` | vol. 2, p. 445, item 1; Shamela 1419 page 439 | 48:4, 48:7 | yes |
| `durra-fath-aware-seeing` | vol. 2, p. 446, item 3; Shamela 1419 page 440 | 48:11, 48:24 | yes |
| `durra-qaf-companion-said` | vol. 2, p. 447, item 1; Shamela 1419 page 441 | 50:23, 50:27 | yes |
| `durra-dhariyat-gardens` | vol. 2, pp. 449-450, item 2; Shamela 1419 page 443-444 | 51:15, 51:16, 52:17, 52:18 | no |
| `durra-dhariyat-clear-warner` | vol. 2, pp. 450-452, item 4; Shamela 1419 page 444-446 | 51:50, 51:51 | no |
| `durra-najm-following-conjecture` | vol. 2, pp. 457-458, item 1; Shamela 1419 page 451-452 | 53:23, 53:28 | yes |
| `durra-rahman-balance` | vol. 2, pp. 461-463, item 1; Shamela 1419 page 455-457 | 55:7, 55:8, 55:9 | no |
| `durra-rahman-repeated-favors` | vol. 2, pp. 463-465, item 2; Shamela 1419 page 457-459 | 55:13, 55:16, 55:18, 55:21, 55:23, 55:25, 55:28, 55:30, 55:32, 55:34, 55:36, 55:38, 55:40, 55:42, 55:45, 55:47, 55:49, 55:51, 55:53, 55:55, 55:57, 55:59, 55:61, 55:63, 55:65, 55:67, 55:69, 55:71, 55:73, 55:75, 55:77 | no |
| `durra-waqiah-ordered-signs` | vol. 2, p. 466, item 1; Shamela 1419 page 460 | 56:58, 56:59, 56:63, 56:64, 56:68, 56:69, 56:71, 56:72 | no |
| `durra-waqiah-remember-thank` | vol. 2, p. 466, item 1; Shamela 1419 page 460 | 56:62, 56:70 | yes |
| `durra-hadid-glorification` | vol. 2, p. 467, item 1; Shamela 1419 page 461 | 57:1, 59:1, 61:1, 62:1, 64:1 | yes |
| `durra-hadid-sovereignty` | vol. 2, pp. 467-468, item 2; Shamela 1419 page 461-462 | 57:2, 57:5 | yes |
| `durra-mujadilah-punishment` | vol. 2, p. 470, item 1; Shamela 1419 page 464 | 58:4, 58:5 | yes |
| `durra-hashr-understanding-reason` | vol. 2, p. 471, item 1; Shamela 1419 page 465 | 59:13, 59:14 | yes |
| `durra-mumtahanah-example` | vol. 2, pp. 472-473, item 1; Shamela 1419 page 466-467 | 60:4, 60:6 | no |
| `durra-munafiqun-understanding-knowledge` | vol. 2, p. 474, item 1; Shamela 1419 page 468 | 63:7, 63:8 | yes |
| `durra-taghabun-repeated-relative` | vol. 2, p. 475, item 1; Shamela 1419 page 469 | 64:1, 64:4 | yes |
| `durra-taghabun-remission` | vol. 2, pp. 475-476, item 2; Shamela 1419 page 469-470 | 64:9, 65:11 | yes |
| `durra-talaq-rewards-of-piety` | vol. 2, pp. 477-478, item 1; Shamela 1419 page 471-472 | 65:2, 65:3, 65:4, 65:5 | yes |
| `durra-haqqah-believing-remembering` | vol. 2, p. 482, item 1; Shamela 1419 page 476 | 69:41, 69:42 | yes |
| `durra-nuh-increase` | vol. 2, p. 483, item 1; Shamela 1419 page 477 | 71:24, 71:28 | yes |
| `durra-muddaththir-repeated-estimate` | vol. 2, pp. 492-493, item 2; Shamela 1419 page 486-487 | 74:18, 74:19, 74:20 | no |
| `durra-qiyamah-moon-repetition` | vol. 2, p. 495, item 1; Shamela 1419 page 489 | 75:8, 75:9 | no |
| `durra-qiyamah-repeated-warning` | vol. 2, pp. 495-496, item 2; Shamela 1419 page 489-490 | 75:34, 75:35 | no |
| `durra-mursalat-repeated-woe` | vol. 2, pp. 498-499, item 1; Shamela 1419 page 492-493 | 77:15, 77:19, 77:24, 77:28, 77:34, 77:37, 77:40, 77:45, 77:47, 77:49 | no |
| `durra-mutaffifin-woe-comparison` | vol. 2, pp. 498-499, item 1; Shamela 1419 page 492-493 | 77:15, 77:19, 77:24, 77:28, 77:34, 77:37, 77:40, 77:45, 77:47, 77:49, 83:10 | no |
| `durra-naba-repeated-warning` | vol. 2, p. 500, item 1; Shamela 1419 page 494 | 78:4, 78:5 | no |
| `durra-naba-recompense` | vol. 2, pp. 500-501, item 2; Shamela 1419 page 494-495 | 78:26, 78:36 | yes |
| `durra-naziat-overwhelming-cry` | vol. 2, p. 502, item 1; Shamela 1419 page 496 | 79:34, 80:33 | yes |
| `durra-takwir-seas` | vol. 2, p. 503, item 1; Shamela 1419 page 497 | 81:6, 82:3 | yes |
| `durra-takwir-soul-knows` | vol. 2, pp. 503-504, item 2; Shamela 1419 page 497-498 | 81:14, 82:5 | yes |
| `durra-inshiqaq-obedience` | vol. 2, p. 505, item 1; Shamela 1419 page 499 | 84:2, 84:5 | no |
| `durra-inshiqaq-denial` | vol. 2, p. 505, item 2; Shamela 1419 page 499 | 84:22, 85:19 | yes |
| `durra-balad-this-city` | vol. 2, pp. 506-507, item 1; Shamela 1419 page 500-501 | 90:1, 90:2 | no |
| `durra-balad-human-creation` | vol. 2, p. 507, item 2; Shamela 1419 page 501 | 90:4, 95:4 | yes |
| `durra-sharh-ease` | vol. 2, p. 508, item 1; Shamela 1419 page 502 | 94:5, 94:6 | no |
| `durra-alaq-created` | vol. 2, p. 509, item 1; Shamela 1419 page 503 | 96:1, 96:2 | no |
| `durra-takathur-repeated-warning` | vol. 2, p. 510, item 1; Shamela 1419 page 504 | 102:3, 102:4 | no |
| `durra-kafirun-worship` | vol. 2, pp. 511-513, item 1; Shamela 1419 page 505-507 | 109:2, 109:3, 109:4, 109:5 | no |

## Judgement calls

- References use the exact requested edition string. Locators cover the complete discussion span and use actual printed endpoints and the author’s item number. Unnumbered sole discussions use item 1; subcomparisons retain their parent number.
- The chapter labelled السجدة is Fussilat, identified from its quotations. The late chapter labelled سورة القلم on page 503 quotes 96:1–2 and is recorded as al-Alaq. The earlier سورة القلم on pages 474–475 is al-Qalam. The combined Muzammil/Muddaththir opening counts as item 1, followed by explicitly numbered Muddaththir items 2 and 3.
- Zumar item 4 explicitly extends the kasabu/amilu discussion to 16:34 on page 421, making a three-member family. Jathiyah item 1 explicitly compares the conclusion in 2:164 with the three Jathiyah endings on page 436, making a four-member family. These are extensions of the comparison, not unrelated illustrations; partial overlap with existing groups is retained.
- Dhariyat item 2 uses the existing garden group’s four ayahs: the repeated garden formula and immediate description in 51:15–16 and 52:17–18. Subsequent descriptions of works and rewards explain context and are not separate repeated-phrase members. Waqiah’s ordered signs retain the paired questions across eight ayahs, following the worked Durra example.
- Qamar’s opening question compares the two Ad occurrences with the single Noah and Thamud occurrences: 54:16, 18, 21, 30. Later references to Lot and Pharaoh explain narrative context and supply no further occurrence of this exact phrase.
- Tur item 2 compares 52:41 and 68:47 with their following ayahs. Its four members differ from the existing Durra entry, which includes 52:40 and 68:46. Qalam compares 68:16 with 83:14, whereas the existing Durra group includes later punishment ayahs. Muddaththir item 3 adds the gendered reminder clause in 74:54 to the choice formula in 74:55 / 76:29; surrounding quotations are context.
- Insan explicitly compares its separate vessel and servant descriptions with their joined description in 56:17–18, making a four-member family. Nas asks specifically about the repeated noun in 114:1–3; the later occurrences in 114:5–6 are outside the question. These partially overlap existing groups.
- Jinn explicitly contrasts the scope of 72:26 with 27:65; other unseen-knowledge passages are supporting illustrations. No lexical substitution is claimed for this contextual pair. Repeated Qamar and Nas words and the contextual Tur continuation comparison also have no diffs.
- Highlights contain only words explicitly identified by the author. No cell is invented for an absent word. Attached particles occupy whole app cells. In Muzammil/Muddaththir, the vocative يا ايها is one app cell. Short English evidence paraphrases cite the relevant book pages.
- Every new range and diff was resolved by unique contiguous phrase matching against `tools.dataset.read_words` on the supplied private database. Decoded ranges and highlights were printed and reviewed. Corroborated member phrases were also decoded and checked. No coordinates came from counting whitespace in the book.

## Coordinate audit of additions

| Entry id | Ayah | Ranges | Decoded phrase | Diff | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| `milak-zumar-revealed-to-upon` | 39:2 | `[[1, 5]]` | انا انزلنا اليك الكتاب بالحق | [[3, 3]] | اليك |
| `milak-zumar-revealed-to-upon` | 39:41 | `[[1, 6]]` | انا انزلنا عليك الكتاب للناس بالحق | [[3, 3]] | عليك |
| `milak-zumar-evils-earned-done` | 16:34 | `[[1, 4]]` | فاصابهم سييات ما عملوا | [[4, 4]] | عملوا |
| `milak-zumar-evils-earned-done` | 39:48 | `[[1, 5]]` | وبدا لهم سييات ما كسبوا | [[5, 5]] | كسبوا |
| `milak-zumar-evils-earned-done` | 45:33 | `[[1, 5]]` | وبدا لهم سييات ما عملوا | [[5, 5]] | عملوا |
| `milak-mumin-angels-intercession` | 40:7 | `[[6, 13]]` | يسبحون بحمد ربهم ويومنون به ويستغفرون للذين امنوا | [[12, 13]] | للذين امنوا |
| `milak-mumin-angels-intercession` | 42:5 | `[[7, 13]]` | يسبحون بحمد ربهم ويستغفرون لمن في الارض | [[11, 13]] | لمن في الارض |
| `milak-jathiyah-signs-endings` | 2:164 | `[[41, 43]]` | لايات لقوم يعقلون | [[42, 43]] | لقوم يعقلون |
| `milak-jathiyah-signs-endings` | 45:3 | `[[5, 6]]` | لايات للمومنين | [[6, 6]] | للمومنين |
| `milak-jathiyah-signs-endings` | 45:4 | `[[7, 9]]` | ايات لقوم يوقنون | [[8, 9]] | لقوم يوقنون |
| `milak-jathiyah-signs-endings` | 45:5 | `[[18, 20]]` | ايات لقوم يعقلون | [[19, 20]] | لقوم يعقلون |
| `milak-muhammad-revelation-forms` | 47:9 | `[[3, 6]]` | كرهوا ما انزل الله | [[5, 5]] | انزل |
| `milak-muhammad-revelation-forms` | 47:26 | `[[5, 8]]` | كرهوا ما نزل الله | [[7, 7]] | نزل |
| `milak-fath-laggards-address` | 48:11 | `[[1, 3]]` | سيقول لك المخلفون | [[2, 2]] | لك |
| `milak-fath-laggards-address` | 48:15 | `[[1, 2]]` | سيقول المخلفون | — | — |
| `milak-dhariyat-oath-answers` | 51:5 | `[[1, 3]]` | انما توعدون لصادق | [[3, 3]] | لصادق |
| `milak-dhariyat-oath-answers` | 51:6 | `[[1, 3]]` | وان الدين لواقع | [[2, 2]] | الدين |
| `milak-dhariyat-oath-answers` | 52:7 | `[[1, 4]]` | ان عذاب ربك لواقع | [[2, 3]] | عذاب ربك |
| `milak-dhariyat-oath-answers` | 52:8 | `[[1, 4]]` | ما له من دافع | — | — |
| `milak-dhariyat-oath-answers` | 77:7 | `[[1, 3]]` | انما توعدون لواقع | [[3, 3]] | لواقع |
| `milak-dhariyat-wealth-right` | 51:19 | `[[1, 5]]` | وفي اموالهم حق للسايل والمحروم | — | — |
| `milak-dhariyat-wealth-right` | 70:24 | `[[1, 5]]` | والذين في اموالهم حق معلوم | [[5, 5]] | معلوم |
| `milak-dhariyat-wealth-right` | 70:25 | `[[1, 2]]` | للسايل والمحروم | — | — |
| `milak-tur-servants` | 52:24 | `[[1, 4]]` | ويطوف عليهم غلمان لهم | [[3, 4]] | غلمان لهم |
| `milak-tur-servants` | 56:17 | `[[1, 4]]` | يطوف عليهم ولدان مخلدون | [[3, 3]] | ولدان |
| `milak-tur-servants` | 76:19 | `[[1, 4]]` | ويطوف عليهم ولدان مخلدون | [[3, 3]] | ولدان |
| `milak-tur-unseen-continuations` | 52:41 | `[[1, 5]]` | ام عندهم الغيب فهم يكتبون | — | — |
| `milak-tur-unseen-continuations` | 52:42 | `[[1, 7]]` | ام يريدون كيدا فالذين كفروا هم المكيدون | — | — |
| `milak-tur-unseen-continuations` | 68:47 | `[[1, 5]]` | ام عندهم الغيب فهم يكتبون | — | — |
| `milak-tur-unseen-continuations` | 68:48 | `[[1, 11]]` | فاصبر لحكم ربك ولا تكن كصاحب الحوت اذ نادى وهو مكظوم | — | — |
| `milak-qamar-repeated-warning` | 54:16 | `[[1, 4]]` | فكيف كان عذابي ونذر | — | — |
| `milak-qamar-repeated-warning` | 54:18 | `[[3, 6]]` | فكيف كان عذابي ونذر | — | — |
| `milak-qamar-repeated-warning` | 54:21 | `[[1, 4]]` | فكيف كان عذابي ونذر | — | — |
| `milak-qamar-repeated-warning` | 54:30 | `[[1, 4]]` | فكيف كان عذابي ونذر | — | — |
| `milak-hadid-light-order` | 57:12 | `[[5, 9]]` | يسعى نورهم بين ايديهم وبايمانهم | [[5, 6]] | يسعى نورهم |
| `milak-hadid-light-order` | 66:8 | `[[29, 33]]` | نورهم يسعى بين ايديهم وبايمانهم | [[29, 30]] | نورهم يسعى |
| `milak-hadid-affliction` | 57:22 | `[[1, 16]]` | ما اصاب من مصيبة في الارض ولا في انفسكم الا في كتاب من قبل ان نبراها | [[5, 9], [11, 16]] | في الارض ولا في انفسكم; في كتاب من قبل ان نبراها |
| `milak-hadid-affliction` | 64:11 | `[[1, 7]]` | ما اصاب من مصيبة الا باذن الله | [[6, 7]] | باذن الله |
| `milak-mulk-threats-order` | 6:65 | `[[4, 14]]` | على ان يبعث عليكم عذابا من فوقكم او من تحت ارجلكم | [[9, 10], [12, 14]] | من فوقكم; من تحت ارجلكم |
| `milak-mulk-threats-order` | 67:16 | `[[1, 8]]` | اامنتم من في السماء ان يخسف بكم الارض | [[6, 8]] | يخسف بكم الارض |
| `milak-mulk-threats-order` | 67:17 | `[[1, 9]]` | ام امنتم من في السماء ان يرسل عليكم حاصبا | [[7, 9]] | يرسل عليكم حاصبا |
| `milak-qalam-tales-continuations` | 68:15 | `[[1, 7]]` | اذا تتلى عليه اياتنا قال اساطير الاولين | — | — |
| `milak-qalam-tales-continuations` | 68:16 | `[[1, 3]]` | سنسمه على الخرطوم | [[1, 3]] | سنسمه على الخرطوم |
| `milak-qalam-tales-continuations` | 83:13 | `[[1, 7]]` | اذا تتلى عليه اياتنا قال اساطير الاولين | — | — |
| `milak-qalam-tales-continuations` | 83:14 | `[[1, 8]]` | كلا بل ران على قلوبهم ما كانوا يكسبون | [[1, 8]] | كلا بل ران على قلوبهم ما كانوا يكسبون |
| `milak-jinn-unseen-scope` | 27:65 | `[[1, 10]]` | قل لا يعلم من في السماوات والارض الغيب الا الله | — | — |
| `milak-jinn-unseen-scope` | 72:26 | `[[1, 7]]` | عالم الغيب فلا يظهر على غيبه احدا | — | — |
| `milak-muzzammil-address-and-command` | 73:1 | `[[1, 2]]` | يا ايها المزمل | [[2, 2]] | المزمل |
| `milak-muzzammil-address-and-command` | 73:2 | `[[1, 4]]` | قم الليل الا قليلا | [[2, 2]] | الليل |
| `milak-muzzammil-address-and-command` | 74:1 | `[[1, 2]]` | يا ايها المدثر | [[2, 2]] | المدثر |
| `milak-muzzammil-address-and-command` | 74:2 | `[[1, 2]]` | قم فانذر | [[2, 2]] | فانذر |
| `milak-muddaththir-reminder-and-choice` | 74:54 | `[[1, 3]]` | كلا انه تذكرة | [[2, 2]] | انه |
| `milak-muddaththir-reminder-and-choice` | 74:55 | `[[1, 3]]` | فمن شاء ذكره | [[3, 3]] | ذكره |
| `milak-muddaththir-reminder-and-choice` | 76:29 | `[[1, 9]]` | ان هاذه تذكرة فمن شاء اتخذ الى ربه سبيلا | [[2, 2], [6, 9]] | هاذه; اتخذ الى ربه سبيلا |
| `milak-insan-circulation-and-vessels` | 56:17 | `[[1, 4]]` | يطوف عليهم ولدان مخلدون | [[1, 1]] | يطوف |
| `milak-insan-circulation-and-vessels` | 56:18 | `[[1, 5]]` | باكواب واباريق وكاس من معين | — | — |
| `milak-insan-circulation-and-vessels` | 76:15 | `[[1, 8]]` | ويطاف عليهم بانية من فضة واكواب كانت قواريرا | [[1, 1]] | ويطاف |
| `milak-insan-circulation-and-vessels` | 76:19 | `[[1, 4]]` | ويطوف عليهم ولدان مخلدون | [[1, 1]] | ويطوف |
| `milak-falaq-qualified-evils` | 113:3 | `[[1, 5]]` | ومن شر غاسق اذا وقب | [[4, 5]] | اذا وقب |
| `milak-falaq-qualified-evils` | 113:4 | `[[1, 5]]` | ومن شر النفاثات في العقد | — | — |
| `milak-falaq-qualified-evils` | 113:5 | `[[1, 5]]` | ومن شر حاسد اذا حسد | [[4, 5]] | اذا حسد |
| `milak-nas-repeated-people` | 114:1 | `[[3, 4]]` | برب الناس | — | — |
| `milak-nas-repeated-people` | 114:2 | `[[1, 2]]` | ملك الناس | — | — |
| `milak-nas-repeated-people` | 114:3 | `[[1, 2]]` | الاه الناس | — | — |

## Validation

The required validator passed:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 316 entries against private word table
```

The literal required pytest command initially returned 27 passed and one failure because `tests/test_dataset.py` resolves its private database relative to a sibling Quran checkout absent from this worktree. No assertion failed before that missing-file error. A temporary pytest plugin changed only the collected test module’s `WORDS` variable to the supplied path. With that plugin:

```text
PYTEST_PLUGINS=_milak_b7_test_env ~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed
```

The temporary plugin and extraction/report helpers were removed. README, schema, tools, and tests are unchanged. Only data JSON files remain changed in the worktree, including the new files 047.json, 073.json, and 113.json. No book text, raw HTML, or reference database was copied into the repository. No build, publication, commit, or push was performed.

## Independent check

Independently read the governing README, schema, validator, R186–R187, and the accepted Durra review standard. Opened all author-text pages with Shamela page IDs 418–513 and checked every numbered discussion and complete answer rather than relying on the extraction report. Raw HTML metadata for all 96 pages independently confirms volume 2 and printed pages 424–519. Programmatic endpoint checks found that all 70 locators below (21 additions and 49 corroborations) match the raw printed pages and Shamela IDs.

Printed every final member range and diff with `tools.dataset.read_words`. Every member is the cited ayah, every range covers the compared phrase, and every retained diff is supported by the author's question or answer. A structural comparison against `HEAD` confirms that all 295 pre-existing entry objects are unchanged; the worktree adds exactly 21 `milak-*` objects.

| New entry | Independent result |
| --- | --- |
| `milak-zumar-revealed-to-upon` | OK — exactly 39:2 / 39:41; the author names `ilayka` / `alayka`, and item 1 is wholly on printed p. 424 / Shamela 418. |
| `milak-zumar-evils-earned-done` | OK — exactly 39:48 / 45:33 plus the author's explicit extension to 16:34; only `kasabu` / `amilu` is highlighted. |
| `milak-mumin-angels-intercession` | OK — exactly 40:7 / 42:5; the two expressly contrasted recipients of the angels' request are highlighted. |
| `milak-jathiyah-signs-endings` | OK — 45:3–5 plus the author's explicit comparison with the combined ending at 2:164; all four endings and no illustrative verse are retained. |
| `milak-muhammad-revelation-forms` | OK — exactly 47:9 / 47:26 and only the named `anzala` / doubled `nazzala` contrast is highlighted. The separate one-ayah question at 47:20 remains an ineligible skip. |
| `milak-fath-laggards-address` | OK — exactly 48:11 / 48:15; only the present singular addressee `laka` has a diff cell. |
| `milak-dhariyat-oath-answers` | OK — the compared oath answers are 51:5–6, 52:7–8, and 77:7; the ranges and conservative word-level highlights match the author's formulations. |
| `milak-dhariyat-wealth-right` | OK — exactly 51:19 / 70:24–25; only the expressly named added adjective `malum` is highlighted. |
| `milak-tur-servants` | OK — exactly 52:24 / 56:17 / 76:19; `ghilman lahum` and `wildan` are the named contrast, with no inferred highlight on `mukhalladun`. |
| `milak-tur-unseen-continuations` | CHANGED — membership and locator were right, but the compared continuation ranges were over-broad and lacked the R187 highlights. Narrowed 52:42 and 68:48 to cells 1–3 and added Milak-sourced diffs for `am yuriduna kaydan` / `fasbir li-hukmi rabbika`; 52:41 / 68:47 remain the identical lead-in without diffs. |
| `milak-qamar-repeated-warning` | OK — exactly the two Ad occurrences and the single Noah and Thamud occurrences at 54:16, 18, 21, 30; the repeated wording is identical, so there is no diff. |
| `milak-hadid-light-order` | OK — exactly 57:12 / 66:8, with the explicitly reversed `yas'a nuruhum` / `nuruhum yas'a` highlighted. |
| `milak-hadid-affliction` | OK — exactly 57:22 / 64:11; the detailed Hadid additions and concise Taghabun permission clause are the author's stated contrast. |
| `milak-mulk-threats-order` | OK — exactly 6:65 / 67:16–17; the author explicitly compares the above/below order and the corresponding threats. |
| `milak-qalam-tales-continuations` | OK — exactly the identical statements at 68:15 / 83:13 and their expressly contrasted continuations at 68:16 / 83:14. |
| `milak-jinn-unseen-scope` | OK — exactly 27:65 / 72:26. Other unseen-knowledge verses are explanatory illustrations; no unsupported lexical diff is asserted. |
| `milak-muzzammil-address-and-command` | CHANGED — membership, locator, and diffs were right, but 73:2 extended past the compared command. Narrowed its range from cells 1–4 to 1–2 (`qum al-layla`), matching 74:2's compared command. |
| `milak-muddaththir-reminder-and-choice` | OK — exactly 74:54–55 / 76:29; masculine/feminine reference and `dhakarahu` / `ittakhadha ila rabbihi sabila` are the named differences. |
| `milak-insan-circulation-and-vessels` | OK — exactly the separate 76:15 / 76:19 descriptions and their joined 56:17–18 form; only the explicitly contrasted passive/active verbs are highlighted. |
| `milak-falaq-qualified-evils` | OK — exactly 113:3–5; only the two expressly named temporal qualifications have diffs. |
| `milak-nas-repeated-people` | CHANGED — membership and locator were right, but the ranges included `rabb` / `malik` / `ilah` although the question is specifically about repetition of `al-nas`. Narrowed the ranges to 114:1 cell 4 and 114:2–3 cell 2. The later occurrences in 114:5–6 are not part of this question. |

All 49 objects in `corr-b7.json` were checked independently against the author's main comparison and locator. Each has exactly the compared ayah set under the established phrase-member convention; supporting illustrations were not counted. No claimed correspondence was removed, and no new entry has an ayah set identical to a pre-existing entry, so no addition was moved into `corr-b7.json`.

The complete 418–513 scan accounts for 71 discussions through 73 disposition records: the one Waqiah discussion has two distinct existing groups, and the one Mursalat discussion has an internal-repetition group plus its cross-surah group. No numbered item was missed. The three skips remain correct: Fussilat item 1 is only a backward cross-reference, Muhammad item 2 compares two forms within 47:20 alone, and Ikhlas item 1 is single-verse lexical exposition.

Final counts: 21 new verified entries, 64 new member records, 18 entries with book-evidenced diffs and 3 without; 49 retained corroborations; 3 skips; 316 total dataset entries. The exact-source reference and `milak` source ID are uniform on all additions, ownership files use the lowest member surah, and the only data changes are additions of those 21 objects.

Final validation passed:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 316 entries against private word table
```

The literal pytest invocation again produced 27 passes and only the permitted sibling-checkout database-path failure. A temporary plugin redirected the collected test module's `WORDS` variable to the supplied database without editing tracked tests; it was removed immediately after this successful run:

```text
PYTEST_PLUGINS=_milak_b7_test_env ~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 8.49s
```

No build, publication, commit, or push was performed.


---

