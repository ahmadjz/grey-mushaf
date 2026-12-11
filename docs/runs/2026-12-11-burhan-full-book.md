# al-Karmani, al-Burhan, full book (Shamela 3580 pages 1–196) — 2026-12-11

Seven parallel batches: Astra (gpt-6-astra) extracted, Sol (gpt-5.6-sol) independently checked each. The first run was cut off by a VS Code restart; batches 1 and 4 kept their finished extraction and only re-ran the check, while the others were reset and redone. Merge added 271 entries and appended the burhan source to 188 existing entries the book compares with exactly the same ayah set (corr-b*.json). Batch 7's check named a non-existent corroboration id (durra-hadid-repeated-relative); it was corrected to durra-hadid-glorification, the entry with that exact set. Dropped 7 cross-batch duplicates with the same places: b3 araf-slaying-conjunction, b4 hud-angel-address, b4 hud-dwellings, b6 sad-adam-creation, b6 fatir-successors-earth, b7 najm-authority, b7 qalam-turning-to-one-another. Released as dataset version 4 (566 entries, dataset commit 6599d04).

---

## Burhan extraction — b1 — 2026-12-11

Reviewed Shamela 3580 page IDs 1–25, printed pp. 63–87, covering the introduction, Fatiha, and the assigned beginning of Baqarah. The introduction on pages 1–2 has no numbered items. Item 50 starts on page 25 and continues outside the assignment; its explicit comparison on page 25 alone supports the recorded group. No pages outside this range were used.

Counts: **50 numbered items found; 25 verified entries added; 16 corroboration records; 8 items skipped.** Items 33–34 share one corroboration record. New entries contain 94 members; 19 entries have book-sourced diffs.

Edition: تحقيق عبد القادر أحمد عطا، مراجعة وتعليق أحمد عبد التواب عوض، دار الفضيلة. Every new source uses the exact requested reference string. Original owner and Durra entry objects are unchanged. No source prose, raw HTML, or word table was copied into the repository.

## Every skip

| Item | Locator | Reason |
| --- | --- | --- |
| 2 | pp. 65-66, item 2; Shamela 3580 page 3-4 | Explains repetition of the pronoun within 1:5. The Duha quotations illustrate omitted objects; they are not parallel passages to the worship formula. |
| 4 | p. 66, item 4; Shamela 3580 page 4 | Both occurrences are within 1:7; the author explicitly says this is not repetition or mutashabih. |
| 8 | pp. 67-69, item 8; Shamela 3580 page 5-7 | Explains the unique command at 2:21 and Quran ordering. Other cited verses support that discussion rather than form a similar-phrase comparison. |
| 23 | p. 76, item 23; Shamela 3580 page 14 | The unnamed alternatives to 2:100 do not establish which of several لا يعلمون passages is intended. No unbounded family is inferred from وفي غيرها. |
| 29 | p. 80, item 29; Shamela 3580 page 18 | The alternative إلا الذين تابوا من بعد ذلك matches both 3:89 and 24:5, while no surah or context selects between them. The generic elsewhere wording does not settle the intended membership. |
| 44 | pp. 84-85, item 44; Shamela 3580 page 22-23 | Contrasts the two vocalizations of the marriage verb within the single ayah 2:221; there are not two distinct ayah members. |
| 45 | p. 85, item 45; Shamela 3580 page 23 | Discusses light versus doubled readings of the verb in 2:231 and unspecified other surahs. Both 7:170 and 60:10 are possible other reading comparisons; the author supplies no identifying quotation or surah. |
| 48 | p. 87, item 48; Shamela 3580 page 25 | Explains repetition of ولو شاء الله ما اقتتلوا within the single ayah 2:253, without a second ayah comparison. |

## New entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| burhan-fatiha-mercy-repeated | p. 65, item 1; Shamela 3580 page 3 | 1:1, 1:3 | no |
| burhan-fatiha-path-repeated | p. 66, item 3; Shamela 3580 page 4 | 1:6, 1:7, 42:52, 42:53 | no |
| burhan-baqarah-opening-letters | pp. 66-67, item 5; Shamela 3580 page 4-5 | 2:1, 3:1, 7:1, 13:1, 29:1, 30:1, 31:1, 32:1 | yes |
| burhan-baqarah-equal-warning | p. 67, item 6; Shamela 3580 page 5 | 2:6, 36:10 | yes |
| burhan-baqarah-faith-repeated-preposition | p. 67, item 7; Shamela 3580 page 5 | 2:8, 4:38, 9:29 | no |
| burhan-baqarah-surah-challenge | pp. 69-70, item 9; Shamela 3580 page 7-8 | 2:23, 10:38 | yes |
| burhan-baqarah-iblis-exception | p. 70, item 10; Shamela 3580 page 8 | 2:34, 7:11, 15:31, 17:61, 18:50, 20:116, 38:74 | yes |
| burhan-baqarah-descent-repeated | p. 71, item 12; Shamela 3580 page 9 | 2:36, 2:38 | no |
| burhan-baqarah-following-guidance | p. 71, item 13; Shamela 3580 page 9 | 2:38, 20:123 | yes |
| burhan-baqarah-slaughter-conjunction | p. 72, item 15; Shamela 3580 page 10 | 2:49, 7:141, 14:6 | yes |
| burhan-baqarah-wronging-themselves | p. 72, item 16; Shamela 3580 page 10 | 2:57, 3:117, 7:160 | yes |
| burhan-baqarah-village-and-changed-command | pp. 72-74, item 17; Shamela 3580 page 10-12 | 2:58, 2:59, 7:161, 7:162 | yes |
| burhan-baqarah-water-from-rock | p. 74, item 18; Shamela 3580 page 12 | 2:60, 7:160 | yes |
| burhan-baqarah-killing-prophets | pp. 74-75, item 19; Shamela 3580 page 12-13 | 2:61, 3:21, 3:181, 4:155 | yes |
| burhan-baqarah-knowledge-received | pp. 77-78, item 24; Shamela 3580 page 15-16 | 2:120, 2:145, 3:61, 13:37 | yes |
| burhan-baqarah-reminder-and-day-repeated | p. 78, item 25; Shamela 3580 page 16 | 2:47, 2:48, 2:122, 2:123 | no |
| burhan-baqarah-signs-understanding | p. 80, item 30; Shamela 3580 page 18 | 2:164, 13:4, 16:12, 24:61, 30:24 | no |
| burhan-baqarah-fathers-found | p. 80, item 31; Shamela 3580 page 18 | 2:170, 5:104, 31:21 | yes |
| burhan-baqarah-forgiving-lord | p. 82, item 35; Shamela 3580 page 20 | 2:173, 6:145 | yes |
| burhan-baqarah-bequest-conclusions | p. 83, item 37; Shamela 3580 page 21 | 2:181, 2:182 | yes |
| burhan-baqarah-illness-qualification | p. 83, item 38; Shamela 3580 page 21 | 2:184, 2:185, 2:196 | yes |
| burhan-baqarah-questions-and-answers | pp. 83-84, item 40; Shamela 3580 page 21-22 | 2:189, 2:215, 2:217, 2:219, 2:220, 2:222, 5:4, 7:187, 8:1, 17:85, 18:83, 20:105 | yes |
| burhan-baqarah-reflection-object | p. 84, item 43; Shamela 3580 page 22 | 2:219, 2:220, 2:266, 6:50 | yes |
| burhan-baqarah-expiating-sins | p. 87, item 49; Shamela 3580 page 25 | 2:271, 8:29 | yes |
| burhan-baqarah-forgiving-punishing-order | p. 87, item 50; Shamela 3580 page 25 | 2:284, 3:129, 5:18, 5:40, 48:14 | yes |

## Corroborations

These exact ayah-set matches were recorded in `corr-b1.json`; their existing ranges, highlights and sources were not edited.

| Existing entry id | Burhan locator | Members | Existing diff yes/no |
| --- | --- | --- | --- |
| durra-baqarah-adam-eating | pp. 70-71, item 11; Shamela 3580 page 8-9 | 2:35, 7:19 | yes |
| durra-baqarah-intercession-ransom | pp. 71-72, item 14; Shamela 3580 page 9-10 | 2:48, 2:123 | yes |
| durra-baqarah-religious-groups | pp. 75-76, item 20; Shamela 3580 page 13-14 | 2:62, 5:69, 22:17 | yes |
| durra-baqarah-numbered-days | p. 76, item 21; Shamela 3580 page 14 | 2:80, 3:24 | yes |
| durra-baqarah-wishing-death | p. 76, item 22; Shamela 3580 page 14 | 2:94, 2:95, 62:6, 62:7 | yes |
| durra-baqarah-secure-city | pp. 78-79, item 26; Shamela 3580 page 16-17 | 2:126, 14:35 | yes |
| durra-baqarah-revealed-faith | p. 79, item 27; Shamela 3580 page 17 | 2:136, 3:84 | yes |
| durra-baqarah-qiblah-direction | pp. 79-80, item 28; Shamela 3580 page 17-18 | 2:144, 2:149, 2:150 | no |
| durra-baqarah-fathers-understanding | p. 81, item 32; Shamela 3580 page 19 | 2:170, 5:104 | yes |
| durra-baqarah-dedicated-offering | pp. 81-82, item 33-34; Shamela 3580 page 19-20 | 2:173, 5:3, 6:145, 16:115 | yes |
| durra-baqarah-concealment-warning | pp. 82-83, item 36; Shamela 3580 page 20-21 | 2:174, 3:77 | yes |
| durra-baqarah-divine-limits | p. 83, item 39; Shamela 3580 page 21 | 2:187, 2:229 | yes |
| durra-baqarah-religion-for-allah | p. 84, item 41; Shamela 3580 page 22 | 2:193, 8:39 | yes |
| durra-baqarah-supposed-entry | p. 84, item 42; Shamela 3580 page 22 | 2:214, 3:142, 9:16 | no |
| durra-baqarah-exhortation | p. 85, item 46; Shamela 3580 page 23 | 2:232, 65:2 | yes |
| durra-baqarah-lawful-conduct | pp. 85-87, item 47; Shamela 3580 page 23-25 | 2:234, 2:240 | yes |

## Complete item inventory

| Item | Locator | Disposition | Entry or reason |
| --- | --- | --- | --- |
| 1 | p. 65, item 1; Shamela 3580 page 3 | added | burhan-fatiha-mercy-repeated |
| 2 | pp. 65-66, item 2; Shamela 3580 page 3-4 | skipped | Explains repetition of the pronoun within 1:5. The Duha quotations illustrate omitted objects; they are not parallel passages to the worship formula. |
| 3 | p. 66, item 3; Shamela 3580 page 4 | added | burhan-fatiha-path-repeated |
| 4 | p. 66, item 4; Shamela 3580 page 4 | skipped | Both occurrences are within 1:7; the author explicitly says this is not repetition or mutashabih. |
| 5 | pp. 66-67, item 5; Shamela 3580 page 4-5 | added | burhan-baqarah-opening-letters |
| 6 | p. 67, item 6; Shamela 3580 page 5 | added | burhan-baqarah-equal-warning |
| 7 | p. 67, item 7; Shamela 3580 page 5 | added | burhan-baqarah-faith-repeated-preposition |
| 8 | pp. 67-69, item 8; Shamela 3580 page 5-7 | skipped | Explains the unique command at 2:21 and Quran ordering. Other cited verses support that discussion rather than form a similar-phrase comparison. |
| 9 | pp. 69-70, item 9; Shamela 3580 page 7-8 | added | burhan-baqarah-surah-challenge |
| 10 | p. 70, item 10; Shamela 3580 page 8 | added | burhan-baqarah-iblis-exception |
| 11 | pp. 70-71, item 11; Shamela 3580 page 8-9 | corroboration | durra-baqarah-adam-eating |
| 12 | p. 71, item 12; Shamela 3580 page 9 | added | burhan-baqarah-descent-repeated |
| 13 | p. 71, item 13; Shamela 3580 page 9 | added | burhan-baqarah-following-guidance |
| 14 | pp. 71-72, item 14; Shamela 3580 page 9-10 | corroboration | durra-baqarah-intercession-ransom |
| 15 | p. 72, item 15; Shamela 3580 page 10 | added | burhan-baqarah-slaughter-conjunction |
| 16 | p. 72, item 16; Shamela 3580 page 10 | added | burhan-baqarah-wronging-themselves |
| 17 | pp. 72-74, item 17; Shamela 3580 page 10-12 | added | burhan-baqarah-village-and-changed-command |
| 18 | p. 74, item 18; Shamela 3580 page 12 | added | burhan-baqarah-water-from-rock |
| 19 | pp. 74-75, item 19; Shamela 3580 page 12-13 | added | burhan-baqarah-killing-prophets |
| 20 | pp. 75-76, item 20; Shamela 3580 page 13-14 | corroboration | durra-baqarah-religious-groups |
| 21 | p. 76, item 21; Shamela 3580 page 14 | corroboration | durra-baqarah-numbered-days |
| 22 | p. 76, item 22; Shamela 3580 page 14 | corroboration | durra-baqarah-wishing-death |
| 23 | p. 76, item 23; Shamela 3580 page 14 | skipped | The unnamed alternatives to 2:100 do not establish which of several لا يعلمون passages is intended. No unbounded family is inferred from وفي غيرها. |
| 24 | pp. 77-78, item 24; Shamela 3580 page 15-16 | added | burhan-baqarah-knowledge-received |
| 25 | p. 78, item 25; Shamela 3580 page 16 | added | burhan-baqarah-reminder-and-day-repeated |
| 26 | pp. 78-79, item 26; Shamela 3580 page 16-17 | corroboration | durra-baqarah-secure-city |
| 27 | p. 79, item 27; Shamela 3580 page 17 | corroboration | durra-baqarah-revealed-faith |
| 28 | pp. 79-80, item 28; Shamela 3580 page 17-18 | corroboration | durra-baqarah-qiblah-direction |
| 29 | p. 80, item 29; Shamela 3580 page 18 | skipped | The alternative إلا الذين تابوا من بعد ذلك matches both 3:89 and 24:5, while no surah or context selects between them. The generic elsewhere wording does not settle the intended membership. |
| 30 | p. 80, item 30; Shamela 3580 page 18 | added | burhan-baqarah-signs-understanding |
| 31 | p. 80, item 31; Shamela 3580 page 18 | added | burhan-baqarah-fathers-found |
| 32 | p. 81, item 32; Shamela 3580 page 19 | corroboration | durra-baqarah-fathers-understanding |
| 33-34 | pp. 81-82, item 33-34; Shamela 3580 page 19-20 | corroboration | durra-baqarah-dedicated-offering |
| 35 | p. 82, item 35; Shamela 3580 page 20 | added | burhan-baqarah-forgiving-lord |
| 36 | pp. 82-83, item 36; Shamela 3580 page 20-21 | corroboration | durra-baqarah-concealment-warning |
| 37 | p. 83, item 37; Shamela 3580 page 21 | added | burhan-baqarah-bequest-conclusions |
| 38 | p. 83, item 38; Shamela 3580 page 21 | added | burhan-baqarah-illness-qualification |
| 39 | p. 83, item 39; Shamela 3580 page 21 | corroboration | durra-baqarah-divine-limits |
| 40 | pp. 83-84, item 40; Shamela 3580 page 21-22 | added | burhan-baqarah-questions-and-answers |
| 41 | p. 84, item 41; Shamela 3580 page 22 | corroboration | durra-baqarah-religion-for-allah |
| 42 | p. 84, item 42; Shamela 3580 page 22 | corroboration | durra-baqarah-supposed-entry |
| 43 | p. 84, item 43; Shamela 3580 page 22 | added | burhan-baqarah-reflection-object |
| 44 | pp. 84-85, item 44; Shamela 3580 page 22-23 | skipped | Contrasts the two vocalizations of the marriage verb within the single ayah 2:221; there are not two distinct ayah members. |
| 45 | p. 85, item 45; Shamela 3580 page 23 | skipped | Discusses light versus doubled readings of the verb in 2:231 and unspecified other surahs. Both 7:170 and 60:10 are possible other reading comparisons; the author supplies no identifying quotation or surah. |
| 46 | p. 85, item 46; Shamela 3580 page 23 | corroboration | durra-baqarah-exhortation |
| 47 | pp. 85-87, item 47; Shamela 3580 page 23-25 | corroboration | durra-baqarah-lawful-conduct |
| 48 | p. 87, item 48; Shamela 3580 page 25 | skipped | Explains repetition of ولو شاء الله ما اقتتلوا within the single ayah 2:253, without a second ayah comparison. |
| 49 | p. 87, item 49; Shamela 3580 page 25 | added | burhan-baqarah-expiating-sins |
| 50 | p. 87, item 50; Shamela 3580 page 25 | added | burhan-baqarah-forgiving-punishing-order |

## Judgement calls

- Item 3 explicitly compares repeated path expressions in Fatiha and Shura; its four ayahs form one family. No lexical contrast is inferred from the explanatory interpretation.
- Item 5 includes the six identical ALM openings and the explicitly named added letters in Araf and Rad. An added letter occupies the entire word-table cell; no absent-letter highlight is invented in ALM members.
- Item 7 compares repeated prepositions in affirmative and negative faith formulas. It does not designate a differing word for highlighting, so no diff is added.
- Item 9 resolves the unnamed singular-surah counterpart uniquely to 10:38. The ten-surah challenge is explanatory context in item 8, not another member of item 9.
- Item 17 covers both 2:58 / 7:161 and 2:59 / 7:162 in one numbered discussion. Its four-member set differs from each existing Durra pair. All explicitly named changes are retained; the unmentioned final verbs are not highlighted.
- Item 19 quotes the nominal killing phrase in Al Imran, identifying 3:181, not 3:112. Its separate sound-plural quotation and discussion of the surrounding endings identify 3:21. Nisa is 4:155. The resulting four-member set differs from the Durra three-member set.
- Item 21 uses additional numbered-day examples only to explain grammatical agreement; the primary comparison remains 2:80 / 3:24. Item 22 spans the invitation and following denial in both chapters, matching the existing four-member Durra group.
- Item 24 explicitly adds 3:61 to the three passages also discussed by Durra. Only alladhi/ma and the added min before bad are highlighted; the unrelated min before al-ilm is not.
- Item 25 explicitly says the quoted ayah and its predecessor are repeated. The family therefore contains 2:47–48 and 2:122–123. Its repetition explanation supplies no extra diffs.
- Item 28 identifies the three qiblah commands from the quoted wording and contextual discussion, including 2:144 even though only the latter two begin with the departure formula.
- Item 30 includes the explicitly named Nur passage even though its wording is al-ayat laallakum taqilun. It is the only Nur passage with that reasoning conclusion. Exact phrase matching selects 30:24, not 30:28, and 16:12, not the singular-sign phrase of 16:67.
- Item 31 identifies Maidah as 5:104 from the quotation despite the faulty numerical reference in the scrape. Item 32 opens with a faulty quotation, but its explicit contrast between reason and knowledge and its concluding Baqarah wording settle 2:170 / 5:104.
- Items 33–34 name the same four ayahs. The exact-set duplicate rule makes both corroboration of the existing dedicated-offering family, even though item 34 discusses its necessity clause. Item 35 is the narrower Baqarah/Anam pair and is added separately.
- Item 40 explicitly generalizes across the question-and-qul-answer formula. All twelve ayahs with that construction are included, with both occurrences retained in 2:219 and 7:187. 79:42 has no qul answer and is outside this compared construction. Only qul/fa-qul is highlighted.
- Item 43 spans the ayah boundary at 2:219–220 and explicitly mentions Anam. The unique Anam reflection command is 6:50 (afala tatafakkarun). Only the stated object in 2:220 is highlighted.
- Item 47 uses 73:15–16 as a grammatical illustration of definiteness, not as members of the widow-conduct comparison. Item 46 similarly uses 2:52 only as an illustration of the singular address suffix.
- Item 49 names added min; the otherwise identical second-person expiation formula occurs uniquely at 8:29. The nearby charity verses explain the addition and are not extra members.
- Item 50 explicitly contrasts the order throughout the forgiving/punishing formula. The word table resolves all five occurrences, with 5:40 distinguished from 5:18 by the inverted order and theft context. The continuation beyond page 25 was not used.
- Every range and diff was derived by exact, unique phrase matching against tools.dataset.read_words. Repeated short words were located within their checked phrase. Multi-token app cells remain intact; absent words have no fabricated diff cell.

## Verification

Pending required validation and tests.

## Independent check

Independently checked every numbered item on Shamela 3580 page IDs 1–25 against the supplied book JSONL, decoded every new member range and diff from the private QUL word table, and compared every non-Burhan object with `HEAD`. All 25 entries use source id `burhan`, the exact required reference string, the correct printed-page/item/Shamela locator, and the correct lowest-surah file. The two Fatiha entries are in `data/001.json`; the other 23 are in `data/002.json`.

### New-entry results

| Entry | Independent result |
| --- | --- |
| `burhan-fatiha-mercy-repeated` | OK — item 1 compares the two occurrences of الرحمان الرحيم at 1:1 and 1:3; both ranges decode correctly and no lexical difference is claimed. |
| `burhan-fatiha-path-repeated` | OK — item 3 expressly pairs the two Fatiha path phrases and the two Shura phrases, giving exactly 1:6, 1:7, 42:52 and 42:53; ranges decode to the quoted phrases and no diff is inferred from the explanation. |
| `burhan-baqarah-opening-letters` | OK — item 5 names the six الم openings plus the added ص in Araf and ر in Rad. The eight ayahs are exact; the indivisible one-cell letter sequences are handled consistently. |
| `burhan-baqarah-equal-warning` | OK — item 6 compares only 2:6 and 36:10 and explicitly names the added waw; both full formula ranges and the one-cell highlights are correct. |
| `burhan-baqarah-faith-repeated-preposition` | OK — item 7 gives the affirmative Baqarah formula and the two negative examples in Nisa and Tawbah, exactly 2:8, 4:38 and 9:29. No unsupported diff is present. |
| `burhan-baqarah-surah-challenge` | OK — item 9's otherwise matching singular-surah formula uniquely identifies 10:38 beside 2:23 and explicitly names the added من in Baqarah. |
| `burhan-baqarah-iblis-exception` | OK — item 10 enumerates exactly the seven stored Iblis-exception passages and their stated descriptions. Every range and description highlight matches the word table. |
| `burhan-baqarah-descent-repeated` | OK — item 12 compares the two descent commands at 2:36 and 2:38; both ranges cover the repeated command and no unstated highlight is added. |
| `burhan-baqarah-following-guidance` | OK — item 13 explicitly contrasts تبع at 2:38 with اتبع at 20:123; ranges and highlights are exact. |
| `burhan-baqarah-reminder-and-day-repeated` | OK — item 25 says the quoted warning and its predecessor are repeated, yielding exactly 2:47–48 and 2:122–123. The identical reminder verses and common warning openings decode correctly. |
| `burhan-baqarah-slaughter-conjunction` | OK — item 15 expressly gives يذبحون, يقتلون and ويذبحون in 2:49, 7:141 and 14:6; membership, ranges and highlights are exact. |
| `burhan-baqarah-wronging-themselves` | OK — item 16 compares 2:57 and 7:160 with 3:117 and names the presence/absence of كانوا. Only the present cells are highlighted. |
| `burhan-baqarah-village-and-changed-command` | OK — item 17 directly compares the two village commands and the following changed-command verses, exactly 2:58–59 and 7:161–162. All stored diffs are among the changes the author names; the unmentioned final verbs remain outside the ranges. |
| `burhan-baqarah-water-from-rock` | OK — item 18 compares 2:60 and 7:160, explicitly naming انفجرت/انبجست and the added drink command in Baqarah. Both disjoint phrase ranges and conservative highlights are correct. |
| `burhan-baqarah-killing-prophets` | OK — item 19 names 2:61, both relevant Al Imran forms (3:21 and 3:181), and 4:155. The definite article and النبيين/الأنبياء highlights are explicitly supported. |
| `burhan-baqarah-knowledge-received` | OK — item 24 gives 2:120, 2:145, 3:61 and 13:37. The الذي/ما and stated added من cells are correct; no unrelated wording is highlighted. |
| `burhan-baqarah-signs-understanding` | OK — item 30 explicitly cites the corresponding passages in Rad, Nahl, Nur and Rum beside 2:164, resolving exactly to 13:4, 16:12, 24:61 and 30:24. No lexical diff is inferred. |
| `burhan-baqarah-fathers-found` | OK — item 31 expressly compares 2:170 with 5:104 and 31:21 and names ألفينا/وجدنا; all three cells are correct. |
| `burhan-baqarah-forgiving-lord` | CHANGED — membership 2:173/6:145 and the locator were correct, but the heading directly contrasts إن الله with فإن ربك. Expanded each diff from only the divine-name cell to the two quoted cells (`[[22,23]]` and `[[36,37]]`) and corrected the evidence statement accordingly. |
| `burhan-baqarah-bequest-conclusions` | OK — item 37 compares the adjacent bequest conclusions at 2:181 and 2:182 and names the hearing/knowing versus forgiving/merciful endings. Ranges and ending highlights are exact. |
| `burhan-baqarah-illness-qualification` | OK — item 38 identifies exactly 2:184, 2:185 and 2:196 and explicitly contrasts the two occurrences of منكم with its omission. Only present cells are highlighted. |
| `burhan-baqarah-questions-and-answers` | CHANGED — all original members and their قل/فقل cells were correct, but the same question-plus-قل construction at 33:63 had been missed. Added 33:63 range `[[1,5]]` (يسالك الناس عن الساعة قل) with diff `[[5,5]]`. The non-قل response at 79:42 and the non-question request at 4:153 are outside the compared قل/فقل construction. |
| `burhan-baqarah-reflection-object` | OK — item 43 compares the cross-ayah 2:219–220 expression with 2:266 and the named Anam parallel at 6:50. Only the expressly stated object في الدنيا والآخرة is highlighted. |
| `burhan-baqarah-expiating-sins` | OK — item 49's formula without من uniquely resolves to 8:29 beside 2:271; only the explicitly added من is highlighted. |
| `burhan-baqarah-forgiving-punishing-order` | OK — item 50 on page 25 expressly contrasts the usual forgiving-then-punishing order with the theft-context reversal in 5:40. The five exact formula occurrences are 2:284, 3:129, 5:18, 5:40 and 48:14, and all order highlights decode correctly. |

### Corroboration recheck

No corroboration record was removed or added. Each record's existing entry has exactly the ayah set compared by the cited Burhan item, and every locator is correct:

| Existing entry | Confirmed Burhan ayah set and locator |
| --- | --- |
| `durra-baqarah-adam-eating` | 2:35, 7:19 — pp. 70–71, item 11; Shamela pages 8–9. |
| `durra-baqarah-intercession-ransom` | 2:48, 2:123 — pp. 71–72, item 14; Shamela pages 9–10. |
| `durra-baqarah-religious-groups` | 2:62, 5:69, 22:17 — pp. 75–76, item 20; Shamela pages 13–14. |
| `durra-baqarah-numbered-days` | 2:80, 3:24 — p. 76, item 21; Shamela page 14. |
| `durra-baqarah-wishing-death` | 2:94, 2:95, 62:6, 62:7 — p. 76, item 22; Shamela page 14. |
| `durra-baqarah-secure-city` | 2:126, 14:35 — pp. 78–79, item 26; Shamela pages 16–17. |
| `durra-baqarah-revealed-faith` | 2:136, 3:84 — p. 79, item 27; Shamela page 17. |
| `durra-baqarah-qiblah-direction` | 2:144, 2:149, 2:150 — pp. 79–80, item 28; Shamela pages 17–18. |
| `durra-baqarah-fathers-understanding` | 2:170, 5:104 — p. 81, item 32; Shamela page 19. |
| `durra-baqarah-dedicated-offering` | 2:173, 5:3, 6:145, 16:115 — pp. 81–82, items 33–34; Shamela pages 19–20. Both numbered items compare this same set. |
| `durra-baqarah-concealment-warning` | 2:174, 3:77 — pp. 82–83, item 36; Shamela pages 20–21. |
| `durra-baqarah-divine-limits` | 2:187, 2:229 — p. 83, item 39; Shamela page 21. |
| `durra-baqarah-religion-for-allah` | 2:193, 8:39 — p. 84, item 41; Shamela page 22. |
| `durra-baqarah-supposed-entry` | 2:214, 3:142, 9:16 — p. 84, item 42; Shamela page 22. |
| `durra-baqarah-exhortation` | 2:232, 65:2 — p. 85, item 46; Shamela page 23. |
| `durra-baqarah-lawful-conduct` | 2:234, 2:240 — pp. 85–87, item 47; Shamela pages 23–25. |

### Completeness, diff shape, and final counts

All numbered items 1–50 are accounted for. The eight original skips remain correct: items 2, 4, 8, 23, 29, 44, 45 and 48 do not yield a confidently pinned multi-ayah comparison under the conservative rules. No wholly missed numbered item was found. One missed member, 33:63 in item 40, was added.

The extractor had globally interleaved/reformatted `data/002.json`, obscuring whether reviewed entries changed. Rebuilt it as the exact `HEAD` array followed by the 23 new Burhan objects. Final tracked diff for that file is 2,153 insertions and zero deletions; all 27 pre-existing objects are semantically and textually unchanged. Removed the untracked extraction helper `.burhan_b1.py`.

Final extraction counts: **50 numbered items; 25 new verified entries; 95 new members; 19 entries / 62 members with book-sourced diffs; 16 corroboration records covering 17 numbered items; 8 skipped items; 0 wholly missed numbered items.** Repository totals are **320 entries and 962 members**. `corr-b1.json` remains at 16 independently confirmed records.

Verification:

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` — **passed**, `Validated 320 entries against private word table`.
- The requested pytest command initially produced 27 passes and the documented single sibling-checkout path failure. Rerunning the same suite with a temporary external plugin pointing that constant at the supplied database produced **28 passed in 8.23s**. The plugin was then deleted; no tracked test was edited.
- `git diff --check` passes. No build, publication, commit or push was performed.

---

## Burhan batch b2 — pages 26–53

Reviewed all numbered items 51–118 in the assigned pages (printed pp. 88–115), covering Al Imran, Nisa, Maidah and Anam. The opening carryover from item 50 belongs to the preceding batch. Item 118 is included from its comparison on page 53; no item beginning on page 54 is imported.

- Items found: 68.
- Entries added: 29 (75 member records); all verified.
- Corroborations: 28 existing entries, covering 29 numbered items; items 57–58 share one locator.
- Skips: 10.

Source: الكرماني، البرهان في توجيه متشابه القرآن (أسرار التكرار في القرآن)، تحقيق عبد القادر أحمد عطا، دار الفضيلة. The supplied page metadata maps page IDs 26–53 to printed pages 88–115. All coordinates were derived by exact phrase lookup against tools.dataset.read_words with the supplied private QUL database, then decoded for review. Existing entries are unchanged. Author comparisons, rather than editorial verse-number lists, determine membership.

## Every skip

| Item | Locator | Reason |
| --- | --- | --- |
| 52 | p. 88, item 52; Shamela 3580 page 26 | Explains the change of grammatical person inside 3:11; 3:9 is cited as contextual motivation, not a second similar passage. |
| 53 | p. 88, item 53; Shamela 3580 page 26 | Discusses two occurrences within the single ayah 3:18; no second Quran place/ayah is compared. |
| 65 | p. 93, item 65; Shamela 3580 page 31 | The comparison says only that the waw is added relative to other places. Both 29:58 and 39:74 contain the reward formula with different conjunctions; the author does not settle which counterpart is intended. |
| 68 | p. 94, item 68; Shamela 3580 page 32 | The unnamed counterpart phrase with waw occurs at 9:73, 9:95, 13:18 and 66:9. The author gives no surah or other restriction that selects the intended counterpart(s); editorial numerals are not used to select them. |
| 69 | p. 95, item 69; Shamela 3580 page 33 | Explains the unique divine-attribute ending in 4:12 without comparing a second place. |
| 74 | pp. 96-97, item 74; Shamela 3580 page 34-35 | The alternative address to the People of the Book occurs in twelve ayahs across Al Imran, Nisa and Maidah; the author does not identify a definite counterpart or enumerate a group. Editorial verse references are excluded. |
| 91 | p. 104, item 91; Shamela 3580 page 42 | Quotes 5:119 and says its qualities are subsequently detailed, but supplies no identifiable second passage or defined comparison group. |
| 93 | pp. 104-105, item 93; Shamela 3580 page 42-43 | Discusses broad patterns of interrogative seeing with waw/fa/without either, without specifying the comparison places. The bird verse is an explanatory counterexample, not an enumerated counterpart; several Quran places could supply each pattern. |
| 101 | pp. 108-109, item 101; Shamela 3580 page 46-47 | The two emphatic addresses and intervening 6:46 are clear, but the author also compares the unqualified form elsewhere without identifying the places; many ayahs match that short formula. The item is left unresolved rather than selecting a subset. |
| 108 | pp. 111-112, item 108; Shamela 3580 page 49-50 | Contrasts created-you with originated-you without supplying a surah or a defining phrase for the former; numerous Quran places match. The adjacent Anam context identifies 6:98 but cannot settle the other members. Editorial verse numbers are not used. |

## Added entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| burhan-al-imran-divine-warning | p. 89, item 54; Shamela 3580 page 27 | 3:28, 3:30 | yes |
| burhan-al-imran-old-age-barren-wife | p. 89, item 55; Shamela 3580 page 27 | 3:40, 19:8 | yes |
| burhan-al-imran-mary-child | p. 89, item 56; Shamela 3580 page 27 | 3:47, 19:20 | yes |
| burhan-al-imran-truth-doubt | pp. 91-92, item 61; Shamela 3580 page 29-30 | 2:147, 3:60 | yes |
| burhan-al-imran-true-guidance | p. 92, item 62; Shamela 3580 page 30 | 2:120, 3:73 | yes |
| burhan-al-imran-crooked-path | p. 92, item 63; Shamela 3580 page 30 | 3:99, 7:86 | yes |
| burhan-al-imran-messenger-from-yourselves | pp. 93-94, item 66; Shamela 3580 page 31-32 | 2:151, 3:164, 9:128 | yes |
| burhan-nisa-great-success-conjunction | p. 95, item 70; Shamela 3580 page 33 | 4:13, 9:89 | yes |
| burhan-nisa-chastity-companions | pp. 95-96, item 71; Shamela 3580 page 33-34 | 4:24, 4:25, 5:5 | yes |
| burhan-nisa-tayammum-from-it | p. 96, item 72; Shamela 3580 page 34 | 4:43, 5:6 | yes |
| burhan-nisa-degree-degrees | p. 97, item 75; Shamela 3580 page 35 | 4:95, 4:96 | yes |
| burhan-nisa-heavens-earth-relative | pp. 98-99, item 79; Shamela 3580 page 36-37 | 4:126, 4:131, 4:132, 4:170, 4:171 | yes |
| burhan-nisa-asking-ruling | p. 99, item 80; Shamela 3580 page 37 | 4:127, 4:176 | yes |
| burhan-maidah-fear-me | pp. 99-100, item 81; Shamela 3580 page 37-38 | 2:150, 5:3, 5:44 | yes |
| burhan-maidah-knowing-hearts-deeds | p. 100, item 82; Shamela 3580 page 38 | 5:7, 5:8 | yes |
| burhan-maidah-forgotten-portion | p. 101, item 85; Shamela 3580 page 39 | 5:13, 5:14 | no |
| burhan-maidah-disbelief-claims | pp. 103-104, item 90; Shamela 3580 page 41-42 | 5:17, 5:72, 5:73 | no |
| burhan-anam-travel-and-look | p. 105, item 94; Shamela 3580 page 43 | 3:137, 6:11, 16:36, 27:69, 29:20, 30:42 | yes |
| burhan-anam-lost-themselves | pp. 105-106, item 95; Shamela 3580 page 43-44 | 6:12, 6:20 | no |
| burhan-anam-made-to-stand | p. 107, item 98; Shamela 3580 page 45 | 6:27, 6:30 | yes |
| burhan-anam-earthly-life-only | p. 107, item 99; Shamela 3580 page 45 | 6:29, 23:37, 45:24 | yes |
| burhan-anam-play-and-diversion | pp. 107-108, item 100; Shamela 3580 page 45-46 | 6:32, 6:70, 7:51, 29:64, 47:36, 57:20 | yes |
| burhan-anam-humble-supplication | p. 109, item 102; Shamela 3580 page 47 | 6:42, 7:94 | yes |
| burhan-anam-repeated-signs | p. 109, item 103; Shamela 3580 page 47 | 6:46, 6:65 | no |
| burhan-anam-not-an-angel | pp. 109-110, item 104; Shamela 3580 page 47-48 | 6:50, 11:31 | yes |
| burhan-anam-reminder-worlds | p. 110, item 105; Shamela 3580 page 48 | 6:90, 12:104 | yes |
| burhan-anam-similar-fruits | p. 112, item 109; Shamela 3580 page 50 | 6:99, 6:141 | yes |
| burhan-anam-successors-earth | p. 115, item 117; Shamela 3580 page 53 | 6:165, 10:14, 35:39 | yes |
| burhan-anam-swift-punishment | p. 115, item 118; Shamela 3580 page 53 | 6:165, 7:167 | yes |

## Corroborations

| Existing entry id | Burhan locator | Members |
| --- | --- | --- |
| durra-al-imran-unfailing-promise | p. 88, item 51; Shamela 3580 page 26 | 3:9, 3:194 |
| durra-al-imran-clay-birds | pp. 89-91, item 57-58; Shamela 3580 page 27-29 | 3:49, 5:110 |
| durra-al-imran-my-lord | p. 91, item 59; Shamela 3580 page 29 | 3:51, 19:36, 43:64 |
| durra-al-imran-witness-muslims | p. 91, item 60; Shamela 3580 page 29 | 3:52, 5:111 |
| durra-al-imran-glad-tidings | pp. 92-93, item 64; Shamela 3580 page 30-31 | 3:126, 8:10 |
| durra-al-imran-messengers-scriptures | p. 94, item 67; Shamela 3580 page 32 | 3:184, 35:25 |
| durra-nisa-shirk-conclusion | p. 96, item 73; Shamela 3580 page 34 | 4:48, 4:116 |
| durra-hashr-opposition | p. 97, item 76; Shamela 3580 page 35 | 4:115, 8:13, 59:4 |
| durra-nisa-justice-witnesses | p. 98, item 77; Shamela 3580 page 36 | 4:135, 5:8 |
| durra-nisa-disclose-conceal | p. 98, item 78; Shamela 3580 page 36 | 4:149, 33:54 |
| durra-maidah-promised-forgiveness | p. 100, item 83; Shamela 3580 page 38 | 5:9, 48:29 |
| durra-maidah-distorting-words | p. 101, item 84; Shamela 3580 page 39 | 5:13, 5:41 |
| durra-maidah-messenger-clarifies | pp. 101-102, item 86; Shamela 3580 page 39-40 | 5:15, 5:19 |
| durra-maidah-dominion-conclusions | p. 102, item 87; Shamela 3580 page 40 | 5:17, 5:18 |
| durra-maidah-moses-reminds | p. 103, item 88; Shamela 3580 page 41 | 5:20, 14:6 |
| durra-maidah-judgment-conclusions | p. 103, item 89; Shamela 3580 page 41 | 5:44, 5:45, 5:47 |
| durra-anam-denied-truth | p. 104, item 92; Shamela 3580 page 42 | 6:5, 26:6 |
| durra-anam-wrongdoers-criminals | p. 106, item 96; Shamela 3580 page 44 | 6:21, 10:17 |
| durra-anam-listeners-number | pp. 106-107, item 97; Shamela 3580 page 44-45 | 6:25, 10:42 |
| durra-anam-living-and-dead | pp. 110-111, item 106; Shamela 3580 page 48-49 | 3:27, 6:95, 10:31, 30:19 |
| durra-anam-signs-audience | p. 111, item 107; Shamela 3580 page 49 | 6:97, 6:98, 6:99 |
| durra-anam-creator-order | pp. 112-113, item 110; Shamela 3580 page 50-51 | 6:102, 40:62 |
| durra-anam-if-he-willed | p. 113, item 111; Shamela 3580 page 51 | 6:112, 6:137 |
| durra-anam-knowing-strayers | p. 113, item 112; Shamela 3580 page 51 | 6:117, 68:7 |
| durra-anam-act-you-will-know | pp. 113-114, item 113; Shamela 3580 page 51-52 | 6:135, 11:93, 39:39 |
| durra-anam-if-allah-willed | p. 114, item 114; Shamela 3580 page 52 | 6:148, 16:35 |
| durra-anam-children-provision | p. 114, item 115; Shamela 3580 page 52 | 6:151, 17:31 |
| durra-anam-commandments-endings | pp. 114-115, item 116; Shamela 3580 page 52-53 | 6:151, 6:152, 6:153 |

## Judgement calls

- Items 57 and 58 concern exactly the same ayahs and corroborate the existing clay-birds pair together. Other groups with partial overlap remain separate.
- Named differences are highlighted as whole app cells, including affixed particles. Absence of a word is never assigned a cell. In item 79 only the repeated relative-preposition phrase is highlighted; both occurrences in 4:131 are retained. Repetition alone does not create highlights.
- Item 56: The Maryam quotation has a reporting-word slip; the surrounding reference to Mary and the promised boy identifies 19:20, not Zakariyya in 19:8.
- Item 66: The exact quoted phrase for the otherwise unnamed counterpart occurs uniquely at 2:151.
- Item 70: The author identifies the Tawbah counterpart through its opening prepared-Allah wording, which selects 9:89 rather than 9:100.
- Item 75: The consecutive singular/plural reward statements and the explanations about fighters and those who remain behind identify 4:95-96; unrelated editorial degree references are excluded.
- Item 79: The explicit all-other-occurrences-in-this-surah scope includes both occurrences in 4:131 in a single member.
- Item 81: The quoted command occurs only in the three identified places in the supplied Hafs word table.
- Item 85: The author explains the two occurrences by their different communities without naming the conjunction difference.
- Item 90: All three repetitions of the quoted declaration in this surah are retained. The author explains differing sectarian claims but does not single out Quran words as lexical variants.
- Item 94: The author explicitly extends the contrast to all other surahs. All six imperative occurrences are included; interrogative passages about whether people travelled are outside that wording.
- Item 99: The author refers to the other surahs collectively; 23:37 and 45:24 are the two statements containing the named added clause. The opening-particle variation is not highlighted.
- Item 100: The adjacent citations from Anbiya are explanatory illustrations, not additional repeated-phrase members.
- Item 103: The author explains the reason for repetition; the following audience responses explain the point and are not highlighted as a lexical contrast.
- Item 105: Yusuf is the named counterpart; identical wording elsewhere is not added.
- Item 109: Other cited uses of the same root illustrate usage and are not members of the fruit comparison.
- Item 112: Qalam is the explicitly named counterpart. The general reference to other surahs in the grammatical explanation does not identify additional primary comparisons.
- Item 117: The Yunus wording is paraphrased with a different verbal pronoun in the book; its quoted successor phrase uniquely identifies 10:14.
- Item 118: The comparison and both contrasted words begin on printed p. 115. The explanation continues beyond the assigned page boundary; no new item from that next page is imported.

## Validation

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 324 entries against private word table**.
- `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: initially **27 passed, 1 failed**, solely because the real-data test resolved the absent sibling `wt/Quran` database path. Rerun with a temporary pytest plugin setting that test module's `WORDS` to the supplied database: **28 passed in 8.14s**. The plugin and temporary authoring/review files were removed after use; no tracked test changed.
- Every existing entry was compared as a complete JSON object with HEAD and is unchanged. Existing relative entry order is preserved; the new import batch is appended in lowest-member order, matching the prior batch append pattern. There are no duplicate exact member sets across the dataset.
- All 68 item numbers are accounted for once. Every stored source page was checked against the supplied page metadata. Every new range and diff was decoded from the private word table and reviewed.
- No README or tests changed; no build, publication, commit or push was performed.

## Independent check

Independently checked the complete source text for Shamela page IDs 26–53 against every appended entry, the private QUL word table, the pre-change dataset, and the claimed corroboration list. The exact required `burhan` source id and book reference are present in every new entry. All ranges below were decoded cell by cell; every diff is confined to the range and to wording the author explicitly contrasts.

| Entry id | Independent result |
| --- | --- |
| `burhan-al-imran-divine-warning` | OK — item 54 compares 3:28/3:30 and explicitly contrasts the two clauses following the repeated warning. |
| `burhan-al-imran-old-age-barren-wife` | OK — item 55 compares 3:40/19:8 and explicitly names the reversed order of the old-age and barren-wife clauses. |
| `burhan-al-imran-mary-child` | OK — item 56 compares 3:47/19:20; Maryam and the promised boy pin 19:20 despite the source's reporting-word slip. Only `ولد`/`غلام` is highlighted. |
| `burhan-al-imran-truth-doubt` | OK — item 61 spans pp. 91–92 and compares 2:147/3:60; the emphatic-nun cells are the sole diffs. |
| `burhan-al-imran-true-guidance` | OK — item 62 compares 2:120/3:73; the quoted guidance formulations and their decoded spans are correct. |
| `burhan-al-imran-crooked-path` | OK — item 63 compares 3:99/7:86 and explicitly names the added `به` and conjunction in Araf. |
| `burhan-al-imran-messenger-from-yourselves` | OK — item 66 compares 2:151/3:164/9:128; the quotation uniquely pins 2:151, and Tawbah is expressly included. |
| `burhan-nisa-great-success-conjunction` | OK — item 70 compares 4:13/9:89; its opening wording pins the Tawbah occurrence and the conjunction cells are correct. |
| `burhan-nisa-chastity-companions` | OK — item 71 compares exactly 4:24/4:25/5:5. Only the expressly added companion-taking clauses are highlighted. |
| `burhan-nisa-tayammum-from-it` | OK — item 72 compares 4:43/5:6 and explicitly names the added `منه` in Maidah. |
| `burhan-nisa-degree-degrees` | OK — item 75 compares the consecutive 4:95/4:96 statements; the singular/plural degree cells and locator are correct. |
| `burhan-nisa-heavens-earth-relative` | OK — item 79 makes 4:170 the exception to every other occurrence in Nisa, including both occurrences in 4:131. The repeated `وما في` spans are correctly highlighted. |
| `burhan-nisa-asking-ruling` | OK — item 80 compares 4:127/4:176 and explicitly discusses the initial conjunction and the different syntactic connections. |
| `burhan-maidah-fear-me` | OK — item 81 includes all three occurrences, 2:150/5:3/5:44; the retained/omitted final ya is the only highlighted contrast. |
| `burhan-maidah-knowing-hearts-deeds` | OK — item 82 compares 5:7/5:8 and explicitly contrasts the knowledge-of-hearts and knowledge-of-deeds endings. |
| `burhan-maidah-forgotten-portion` | OK — item 85 compares 5:13/5:14. No diff is claimed because the author explains the two communities without naming the conjunction change. |
| `burhan-maidah-disbelief-claims` | OK — item 90 covers the three repeated declarations at 5:17/5:72/5:73. No lexical diff is inferred from the sectarian explanation. |
| `burhan-anam-travel-and-look` | OK — item 94 extends from 6:11 to every other imperative travel-and-look occurrence: 3:137, 16:36, 27:69, 29:20 and 30:42. Only `ثم` versus prefixed `فـ` is highlighted. |
| `burhan-anam-lost-themselves` | OK — item 95 explicitly distinguishes the two repetitions at 6:12/6:20 by audience and names no lexical diff. |
| `burhan-anam-made-to-stand` | OK — item 98 compares 6:27/6:30 and explicitly contrasts the Fire with their Lord. |
| `burhan-anam-earthly-life-only` | OK — item 99 compares 6:29 with the two other statements containing `نموت ونحيا`, 23:37/45:24. Only that added clause is highlighted. |
| `burhan-anam-play-and-diversion` | OK — item 100 expressly accounts for all six places: 6:32, 6:70, 7:51, 29:64, 47:36 and 57:20. The play/diversion order cells are correct; the Anbiya quotations are illustrations. |
| `burhan-anam-humble-supplication` | OK — item 102 compares 6:42/7:94 and names the unassimilated/assimilated verb forms. |
| `burhan-anam-repeated-signs` | OK — item 103 compares the two repetitions at 6:46/6:65 and names no lexical contrast. |
| `burhan-anam-not-an-angel` | OK — item 104 compares 6:50/11:31; only the repeated `لكم` in Anam is highlighted, while the other Hud occurrences are explanatory context. |
| `burhan-anam-reminder-worlds` | OK — item 105 names Yusuf as the counterpart, giving exactly 6:90/12:104, and contrasts `ذكرى`/`ذكر`. |
| `burhan-anam-similar-fruits` | OK — item 109 compares 6:99/6:141 and explicitly contrasts `مشتبها`/`متشابها`; the other root examples are illustrations. |
| `burhan-anam-successors-earth` | OK — item 117 expressly names Yunus and Fatir, giving 6:165/10:14/35:39. The quotation pins 10:14 despite its verbal-pronoun paraphrase, and only added `في` is highlighted. |
| `burhan-anam-swift-punishment` | OK — item 118 begins its complete comparison on p. 115, giving 6:165/7:167; `سريع`/`لسريع` is correctly highlighted. |

### Corroborations

No corroboration change was required. All 28 objects in `corr-b2.json` were retained: each existing entry's complete ayah set is exactly the set compared by the cited Burhan item, and every printed-page/Shamela locator is correct. Items 57–58 correctly share the single `durra-al-imran-clay-birds` corroboration. No new entry has an ayah set identical to a pre-change entry, so no new entry was moved to the corroboration file; no claimed corroboration was removed.

### Missed-item scan and final counts

The independent item-by-item scan accounts for every number from 51 through 118. No eligible numbered item was missed, so zero entries were added in this pass. The ten reported skips remain justified: items 52, 53, 69 and 91 do not define a second comparable Quran place; items 65, 68, 74, 93, 101 and 108 leave the counterpart set underdetermined, so selecting a subset would not be source-grounded.

- Final new entries: **29**, containing **75 members**; **25 entries / 60 members** carry source-supported diffs.
- Final corroborations: **28 existing entries**, covering **29 numbered items**.
- Final skips: **10 numbered items**. Changes after independent review: **0 data edits, 0 corroboration removals, 0 moved duplicates, 0 missed entries added**.
- Existing entries remain byte-for-byte unchanged relative to `HEAD`; the diff contains only appended `burhan-*` entries in the five correct lowest-surah files.
- Required validation passed: **Validated 324 entries against private word table**.
- The direct test command produced only the authorized sibling-path failure (**27 passed, 1 failed**). With a temporary pytest plugin pointing that test module at the supplied database, the full suite passed: **28 passed in 8.39s**. The plugin was then removed; tracked tests were not edited.

---

## Burhan batch b3

Scope: Shamela 3580 page IDs 54-80, printed pp. 116-142; chapters al-Araf, al-Anfal, al-Tawbah and Yunus. Author text only; edition: tahqiq Abd al-Qadir Ahmad Ata, reviewed by Ahmad Abd al-Tawwab Awad, Dar al-Fadilah.

Items found: 85 (119-203). Entries added: 38 verified entries, 147 members. Corroborations: 31 existing-entry records. Skips: 6. Multiple numbered items concerning the same places are consolidated as shown below.

## Skips

| Item | Locator | Reason |
| --- | --- | --- |
| 124 | p. 119, item 124; Shamela 3580 page 57 | Single-place explanation of 7:18; no second Quran passage compared. |
| 161 | p. 131, item 161; Shamela 3580 page 69 | The author expressly rejects this as mutashabih: fear in 7:205 and secrecy in 6:63 have different roots and meanings. |
| 181 | p. 139, item 181; Shamela 3580 page 77 | The three forms of harm mentioned in this item all occur within 10:12; the preceding evil in 10:11 is explanatory context, not a second similar passage. |
| 197 | pp. 141-142, item 197; Shamela 3580 page 79-80 | The Taha counterpart is not uniquely identified: both 20:4 and 20:53 put earth before sky/heavens, while neither contains the quoted negative clause. The author gives only the surah name, so the complete group cannot be pinned down confidently. |
| 199 | p. 142, item 199; Shamela 3580 page 80 | Comparison explicitly depends on Ibn Amir omitting waw at 2:116, whereas the required Hafs word system has wa-qalu. Do not recast a reading-specific comparison as Hafs evidence. |
| 203 | p. 142, item 203; Shamela 3580 page 80 | The item begins at the bottom of page 80 but its entire comparison and explanation continue on page 81, outside the assigned page range; left for the next batch rather than importing an incomplete comparison. |

## Additions

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| burhan-araf-iblis-address | pp. 116-117, item 119, 120; Shamela 3580 page 54-55 | 7:12, 15:32, 38:75 | yes |
| burhan-araf-request-respite | pp. 117-118, item 121; Shamela 3580 page 55-56 | 7:14, 15:36, 38:79 | yes |
| burhan-araf-granted-respite | p. 118, item 122; Shamela 3580 page 56 | 7:15, 15:37, 38:80 | yes |
| burhan-araf-appointed-term | pp. 119-141, item 126, 192; Shamela 3580 page 57-79 | 7:34, 10:49, 16:61, 35:45 | yes |
| burhan-araf-messenger-speech | p. 121, item 130; Shamela 3580 page 59 | 7:59, 7:65, 11:25, 23:23 | yes |
| burhan-araf-chiefs-response | p. 121, item 131; Shamela 3580 page 59 | 7:60, 7:66, 11:27, 23:24 | yes |
| burhan-araf-messages-delivered | p. 122, item 133, 134; Shamela 3580 page 60 | 7:62, 7:68, 7:79, 7:93 | yes |
| burhan-araf-quake-cry-dwellings | p. 123, item 137; Shamela 3580 page 61 | 7:78, 7:91, 11:67, 11:94, 29:37 | yes |
| burhan-araf-revealed-authority | p. 123, item 138; Shamela 3580 page 61 | 7:71, 12:40, 53:23 | yes |
| burhan-araf-carved-houses | pp. 123-124, item 139; Shamela 3580 page 61-62 | 7:74, 15:82, 26:149 | yes |
| burhan-araf-rain-conclusions | p. 124, item 140; Shamela 3580 page 62 | 7:84, 26:173, 27:58 | yes |
| burhan-araf-lot-questions | p. 124, item 141; Shamela 3580 page 62 | 7:80, 7:81, 27:54, 27:55, 29:28, 29:29 | yes |
| burhan-araf-expulsion-magic | p. 127, item 148; Shamela 3580 page 65 | 7:110, 26:35 | yes |
| burhan-araf-sorcerer-form | p. 127, item 150; Shamela 3580 page 65 | 7:112, 26:37 | yes |
| burhan-araf-sorcerers-narrative-endings | p. 128, item 153; Shamela 3580 page 66 | 7:115, 7:120, 7:121, 7:122, 7:123, 7:124, 20:65, 20:70, 20:71, 26:46, 26:47, 26:48, 26:49 | yes |
| burhan-araf-slaying-conjunction | p. 129, item 158; Shamela 3580 page 67 | 2:49, 7:141, 14:6 | yes |
| burhan-araf-guided-ending | p. 129, item 159; Shamela 3580 page 67 | 7:178, 17:97, 18:17 | yes |
| burhan-araf-benefit-harm-order | pp. 130-139, item 160, 184; Shamela 3580 page 68-77 | 6:71, 7:188, 10:18, 10:49, 10:106, 13:16, 21:66, 25:55, 26:73, 34:42 | yes |
| burhan-anfal-striving-progressive-omission | pp. 132-133, item 164; Shamela 3580 page 70-71 | 8:72, 8:74, 8:75, 9:20 | yes |
| burhan-tawbah-cannot-escape | p. 133, item 165; Shamela 3580 page 71 | 9:2, 9:3 | no |
| burhan-tawbah-repentance-outcome | p. 133, item 166; Shamela 3580 page 71 | 9:5, 9:11 | yes |
| burhan-tawbah-how-treaty | pp. 133-134, item 167; Shamela 3580 page 71-72 | 9:7, 9:8 | yes |
| burhan-tawbah-no-covenant-regard | p. 134, item 168; Shamela 3580 page 72 | 9:8, 9:10 | yes |
| burhan-tawbah-striving-order | p. 134, item 169; Shamela 3580 page 72 | 8:72, 9:20, 9:41, 9:81 | yes |
| burhan-tawbah-great-success | pp. 136-137, item 176; Shamela 3580 page 74-75 | 9:72, 9:89, 9:100, 9:111, 10:64, 40:9, 44:57, 57:12 | yes |
| burhan-yunus-return-to-god | pp. 138-139, item 180; Shamela 3580 page 76-77 | 5:48, 10:4, 11:4 | yes |
| burhan-yunus-would-not-believe | p. 139, item 182; Shamela 3580 page 77 | 7:101, 10:13, 10:74 | yes |
| burhan-yunus-disagreement-pronoun | p. 139, item 185; Shamela 3580 page 77 | 10:19, 39:3 | yes |
| burhan-yunus-heavens-earth-repeated-preposition | pp. 139-140, item 186; Shamela 3580 page 77-78 | 10:18, 34:3, 34:22, 35:44 | no |
| burhan-yunus-rescue-request-answer | p. 140, item 187; Shamela 3580 page 78 | 10:22, 10:23 | no |
| burhan-yunus-surah-challenge-number | p. 140, item 188; Shamela 3580 page 78 | 10:38, 11:13 | yes |
| burhan-yunus-challenge-helpers | p. 140, item 189; Shamela 3580 page 78 | 2:23, 10:38, 11:13, 17:88 | yes |
| burhan-yunus-gathering-all | p. 140, item 191; Shamela 3580 page 78 | 10:4, 10:28, 10:45 | yes |
| burhan-yunus-heavens-earth-relatives | p. 141, item 193, 194, 195; Shamela 3580 page 79 | 10:55, 10:66, 10:68 | yes |
| burhan-yunus-most-ungrateful | p. 141, item 196; Shamela 3580 page 79 | 2:243, 10:60, 12:38, 27:73, 40:61 | yes |
| burhan-yunus-signs-for-listeners | p. 142, item 198; Shamela 3580 page 80 | 10:67, 30:23 | no |
| burhan-yunus-noah-rescue-and-parallels | p. 142, item 200; Shamela 3580 page 80 | 7:64, 10:73, 21:76, 26:170 | yes |
| burhan-yunus-pharaoh-chiefs-pronoun | p. 142, item 202; Shamela 3580 page 80 | 7:103, 10:75, 10:83, 10:88, 11:97, 23:46, 28:32, 43:46 | yes |

## Complete numbered-item inventory

| Item | Locator | Disposition |
| --- | --- | --- |
| 119 | p. 116, item 119; Shamela 3580 page 54 | burhan-araf-iblis-address |
| 120 | pp. 116-117, item 120; Shamela 3580 page 54-55 | burhan-araf-iblis-address |
| 121 | pp. 117-118, item 121; Shamela 3580 page 55-56 | burhan-araf-request-respite |
| 122 | p. 118, item 122; Shamela 3580 page 56 | burhan-araf-granted-respite |
| 123 | pp. 118-119, item 123; Shamela 3580 page 56-57 | corroborates durra-araf-iblis-oath |
| 124 | p. 119, item 124; Shamela 3580 page 57 | skip: Single-place explanation of 7:18; no second Quran passage compared. |
| 125 | p. 119, item 125; Shamela 3580 page 57 | corroborates durra-baqarah-adam-eating |
| 126 | p. 119, item 126; Shamela 3580 page 57 | burhan-araf-appointed-term |
| 127 | p. 119, item 127; Shamela 3580 page 57 | corroborates durra-araf-afterlife-emphasis |
| 128 | pp. 119-120, item 128; Shamela 3580 page 57-58 | corroborates durra-araf-sending-winds |
| 129 | pp. 120-121, item 129; Shamela 3580 page 58-59 | corroborates durra-araf-sending-noah |
| 130 | p. 121, item 130; Shamela 3580 page 59 | burhan-araf-messenger-speech |
| 131 | p. 121, item 131; Shamela 3580 page 59 | burhan-araf-chiefs-response |
| 132 | pp. 121-122, item 132; Shamela 3580 page 59-60 | corroborates durra-araf-sincere-adviser |
| 133 | p. 122, item 133; Shamela 3580 page 60 | burhan-araf-messages-delivered |
| 134 | p. 122, item 134; Shamela 3580 page 60 | burhan-araf-messages-delivered |
| 135 | pp. 122-123, item 135; Shamela 3580 page 60-61 | corroborates durra-araf-noah-rescue |
| 136 | p. 123, item 136; Shamela 3580 page 61 | corroborates durra-araf-she-camel-warning |
| 137 | p. 123, item 137; Shamela 3580 page 61 | burhan-araf-quake-cry-dwellings |
| 138 | p. 123, item 138; Shamela 3580 page 61 | burhan-araf-revealed-authority |
| 139 | pp. 123-124, item 139; Shamela 3580 page 61-62 | burhan-araf-carved-houses |
| 140 | p. 124, item 140; Shamela 3580 page 62 | burhan-araf-rain-conclusions |
| 141 | p. 124, item 141; Shamela 3580 page 62 | burhan-araf-lot-questions |
| 142 | pp. 124-125, item 142; Shamela 3580 page 62-63 | corroborates durra-araf-lot-rebuke |
| 143 | p. 125, item 143; Shamela 3580 page 63 | corroborates durra-araf-lot-peoples-answers |
| 144 | p. 125, item 144; Shamela 3580 page 63 | corroborates durra-araf-lot-wife |
| 145 | pp. 125-126, item 145; Shamela 3580 page 63-64 | corroborates durra-araf-sealed-hearts |
| 146 | p. 126, item 146; Shamela 3580 page 64 | corroborates durra-araf-sealed-hearts |
| 147 | pp. 126-127, item 147; Shamela 3580 page 64-65 | corroborates durra-araf-pharaoh-chiefs-speaker |
| 148 | p. 127, item 148; Shamela 3580 page 65 | burhan-araf-expulsion-magic |
| 149 | p. 127, item 149; Shamela 3580 page 65 | corroborates durra-araf-send-gatherers |
| 150 | p. 127, item 150; Shamela 3580 page 65 | burhan-araf-sorcerer-form |
| 151 | p. 127, item 151; Shamela 3580 page 65 | corroborates durra-araf-sorcerers-arrival |
| 152 | pp. 127-128, item 152; Shamela 3580 page 65-66 | corroborates durra-araf-promised-proximity |
| 153 | p. 128, item 153; Shamela 3580 page 66 | burhan-araf-sorcerers-narrative-endings |
| 154 | pp. 128-129, item 154; Shamela 3580 page 66-67 | corroborates durra-araf-pharaoh-belief-rebuke |
| 155 | p. 129, item 155; Shamela 3580 page 67 | corroborates durra-araf-pharaoh-belief-rebuke |
| 156 | p. 129, item 156; Shamela 3580 page 67 | corroborates durra-araf-crucifixion-conjunction |
| 157 | p. 129, item 157; Shamela 3580 page 67 | corroborates durra-araf-return-without-harm |
| 158 | p. 129, item 158; Shamela 3580 page 67 | burhan-araf-slaying-conjunction |
| 159 | p. 129, item 159; Shamela 3580 page 67 | burhan-araf-guided-ending |
| 160 | pp. 130-131, item 160; Shamela 3580 page 68-69 | burhan-araf-benefit-harm-order |
| 161 | p. 131, item 161; Shamela 3580 page 69 | skip: The author expressly rejects this as mutashabih: fear in 7:205 and secrecy in 6:63 have different roots and meanings. |
| 162 | p. 131, item 162; Shamela 3580 page 69 | corroborates durra-al-imran-glad-tidings, durra-hashr-opposition, durra-baqarah-religion-for-allah |
| 163 | p. 132, item 163; Shamela 3580 page 70 | corroborates durra-al-imran-pharaoh-repetition |
| 164 | pp. 132-133, item 164; Shamela 3580 page 70-71 | burhan-anfal-striving-progressive-omission |
| 165 | p. 133, item 165; Shamela 3580 page 71 | burhan-tawbah-cannot-escape |
| 166 | p. 133, item 166; Shamela 3580 page 71 | burhan-tawbah-repentance-outcome |
| 167 | pp. 133-134, item 167; Shamela 3580 page 71-72 | burhan-tawbah-how-treaty |
| 168 | p. 134, item 168; Shamela 3580 page 72 | burhan-tawbah-no-covenant-regard |
| 169 | p. 134, item 169; Shamela 3580 page 72 | burhan-tawbah-striving-order |
| 170 | p. 134, item 170; Shamela 3580 page 72 | corroborates durra-baraah-disbelief-preposition |
| 171 | pp. 134-135, item 171; Shamela 3580 page 72-73 | corroborates durra-baraah-wealth-children |
| 172 | p. 135, item 172; Shamela 3580 page 73 | corroborates durra-baraah-wealth-children |
| 173 | p. 135, item 173; Shamela 3580 page 73 | corroborates durra-baraah-wealth-children |
| 174 | pp. 135-136, item 174; Shamela 3580 page 73-74 | corroborates durra-baraah-wealth-children |
| 175 | p. 136, item 175; Shamela 3580 page 74 | corroborates durra-baraah-extinguishing-light |
| 176 | pp. 136-137, item 176; Shamela 3580 page 74-75 | burhan-tawbah-great-success |
| 177 | p. 137, item 177; Shamela 3580 page 75 | corroborates durra-baraah-sealed-hearts |
| 178 | pp. 137-138, item 178; Shamela 3580 page 75-76 | corroborates durra-baraah-deeds-return |
| 179 | p. 138, item 179; Shamela 3580 page 76 | corroborates durra-baraah-written-reward |
| 180 | pp. 138-139, item 180; Shamela 3580 page 76-77 | burhan-yunus-return-to-god |
| 181 | p. 139, item 181; Shamela 3580 page 77 | skip: The three forms of harm mentioned in this item all occur within 10:12; the preceding evil in 10:11 is explanatory context, not a second similar passage. |
| 182 | p. 139, item 182; Shamela 3580 page 77 | burhan-yunus-would-not-believe |
| 183 | p. 139, item 183; Shamela 3580 page 77 | corroborates durra-anam-wrongdoers-criminals |
| 184 | p. 139, item 184; Shamela 3580 page 77 | burhan-araf-benefit-harm-order |
| 185 | p. 139, item 185; Shamela 3580 page 77 | burhan-yunus-disagreement-pronoun |
| 186 | pp. 139-140, item 186; Shamela 3580 page 77-78 | burhan-yunus-heavens-earth-repeated-preposition |
| 187 | p. 140, item 187; Shamela 3580 page 78 | burhan-yunus-rescue-request-answer |
| 188 | p. 140, item 188; Shamela 3580 page 78 | burhan-yunus-surah-challenge-number |
| 189 | p. 140, item 189; Shamela 3580 page 78 | burhan-yunus-challenge-helpers |
| 190 | p. 140, item 190; Shamela 3580 page 78 | corroborates durra-anam-listening-looking |
| 191 | p. 140, item 191; Shamela 3580 page 78 | burhan-yunus-gathering-all |
| 192 | pp. 140-141, item 192; Shamela 3580 page 78-79 | burhan-araf-appointed-term |
| 193 | p. 141, item 193; Shamela 3580 page 79 | burhan-yunus-heavens-earth-relatives |
| 194 | p. 141, item 194; Shamela 3580 page 79 | burhan-yunus-heavens-earth-relatives |
| 195 | p. 141, item 195; Shamela 3580 page 79 | burhan-yunus-heavens-earth-relatives |
| 196 | p. 141, item 196; Shamela 3580 page 79 | burhan-yunus-most-ungrateful |
| 197 | pp. 141-142, item 197; Shamela 3580 page 79-80 | skip: The Taha counterpart is not uniquely identified: both 20:4 and 20:53 put earth before sky/heavens, while neither contains the quoted negative clause. The author gives only the surah name, so the complete group cannot be pinned down confidently. |
| 198 | p. 142, item 198; Shamela 3580 page 80 | burhan-yunus-signs-for-listeners |
| 199 | p. 142, item 199; Shamela 3580 page 80 | skip: Comparison explicitly depends on Ibn Amir omitting waw at 2:116, whereas the required Hafs word system has wa-qalu. Do not recast a reading-specific comparison as Hafs evidence. |
| 200 | p. 142, item 200; Shamela 3580 page 80 | burhan-yunus-noah-rescue-and-parallels |
| 201 | p. 142, item 201; Shamela 3580 page 80 | corroborates durra-araf-sealed-hearts |
| 202 | p. 142, item 202; Shamela 3580 page 80 | burhan-yunus-pharaoh-chiefs-pronoun |
| 203 | p. 142, item 203; Shamela 3580 page 80 | skip: The item begins at the bottom of page 80 but its entire comparison and explanation continue on page 81, outside the assigned page range; left for the next batch rather than importing an incomplete comparison. |

## Judgement calls

- The opening fragment on page 54 continues item 118 from the previous batch; it is not counted again. Verse-number artifacts such as 31, 29, 111 and 23 are not numbered author items.
- Item 203 is handed off to the page-81 batch. Page 81 was consulted only to identify the boundary; no item beginning outside the assigned range is imported.
- Bare backward references were resolved against their earlier author discussions, without creating unrelated groups: item 125 (Adam eating), item 158 (slaying), item 162 (three already-existing groups), item 183 (6:21/10:17), items 184/201 (local earlier discussions), and item 200 (rescue).
- Exact existing ayah sets are corroborations only; partial overlaps remain separate. All 295 existing entries are preserved as complete JSON objects, in their original relative order; additions are inserted by their lowest member ayah. The broad item 153 stays one family covering all explicitly compared clauses, including clauses across successive ayahs.
- Item 137 uses the author's universal earthquake-versus-cry wording and therefore includes 29:37 as well as the four places covered by the existing Durra family. Item 126 likewise includes the explicitly generalized arrival-of-term clause at 16:61 and 35:45.
- Item 141 has a broken transition after Naml. The remaining verse number 29, the explicitly contrasted inna/a-inna forms and the closing contextual quotations identify 29:28-29 uniquely: the quoted rescue and punishment statements are 29:33-34. Those contextual statements are not members. Hafs wording is retained at 7:81.
- Item 169 says two later Tawbah occurrences retain the original order; these resolve to 9:41 and 9:81. The intervening 9:44 and later 9:88 lack in-Gods-way and are not the two referenced counterparts.
- Item 176 has an internally inconsistent introductory label: its six named occurrences contain the pronoun, not its omission. The eight explicit passages across the item and its continuation resolve unambiguously, including 9:89 and 9:100 without the pronoun.
- The page 77-78 join in item 186 contains a misplaced rescue fragment, repeated clearly in item 187. Its explicit Saba (twice) and Fatir parallels nevertheless match the quoted heavens/earth clause uniquely. They are retained without diffs because all four compared clauses have the same repeated preposition.
- Item 187 compares the request and its answer across 10:22-23; no difference is claimed merely because the same rescue verb has different persons.
- Ranges and diffs were derived by exact phrase-to-cell matching through tools.dataset.read_words, not hand-numbered. Every matched span and highlighted span was decoded for review. Attached conjunctions and multi-token cells remain whole app cells.

## Coordinate audit

| Entry | Ayah | Ranges | Decoded phrase | Diff | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| burhan-araf-iblis-address | 7:12 | [[1, 5]] | قال ما منعك الا تسجد | [[4, 4]] | الا |
| burhan-araf-iblis-address | 15:32 | [[1, 8]] | قال يا ابليس ما لك الا تكون مع الساجدين | [[2, 2], [5, 5]] | يا ابليس  /  الا |
| burhan-araf-iblis-address | 38:75 | [[1, 6]] | قال يا ابليس ما منعك ان تسجد | [[2, 2], [5, 5]] | يا ابليس  /  ان |
| burhan-araf-request-respite | 7:14 | [[1, 5]] | قال انظرني الى يوم يبعثون | [[2, 2]] | انظرني |
| burhan-araf-request-respite | 15:36 | [[1, 6]] | قال رب فانظرني الى يوم يبعثون | [[2, 3]] | رب فانظرني |
| burhan-araf-request-respite | 38:79 | [[1, 6]] | قال رب فانظرني الى يوم يبعثون | [[2, 3]] | رب فانظرني |
| burhan-araf-granted-respite | 7:15 | [[1, 4]] | قال انك من المنظرين | [[2, 2]] | انك |
| burhan-araf-granted-respite | 15:37 | [[1, 4]] | قال فانك من المنظرين | [[2, 2]] | فانك |
| burhan-araf-granted-respite | 38:80 | [[1, 4]] | قال فانك من المنظرين | [[2, 2]] | فانك |
| burhan-araf-appointed-term | 7:34 | [[4, 11]] | فاذا جاء اجلهم لا يستاخرون ساعة ولا يستقدمون | [[4, 4]] | فاذا |
| burhan-araf-appointed-term | 10:49 | [[15, 22]] | اذا جاء اجلهم فلا يستاخرون ساعة ولا يستقدمون | [[15, 15]] | اذا |
| burhan-araf-appointed-term | 16:61 | [[16, 23]] | فاذا جاء اجلهم لا يستاخرون ساعة ولا يستقدمون | [[16, 16]] | فاذا |
| burhan-araf-appointed-term | 35:45 | [[18, 20]] | فاذا جاء اجلهم | [[18, 18]] | فاذا |
| burhan-araf-messenger-speech | 7:59 | [[2, 6]] | ارسلنا نوحا الى قومه فقال | [[6, 6]] | فقال |
| burhan-araf-messenger-speech | 7:65 | [[1, 5]] | والى عاد اخاهم هودا قال | [[5, 5]] | قال |
| burhan-araf-messenger-speech | 11:25 | [[2, 9]] | ارسلنا نوحا الى قومه اني لكم نذير مبين | — |  |
| burhan-araf-messenger-speech | 23:23 | [[2, 6]] | ارسلنا نوحا الى قومه فقال | [[6, 6]] | فقال |
| burhan-araf-chiefs-response | 7:60 | [[1, 4]] | قال الملا من قومه | [[1, 1]] | قال |
| burhan-araf-chiefs-response | 7:66 | [[1, 6]] | قال الملا الذين كفروا من قومه | [[1, 1]] | قال |
| burhan-araf-chiefs-response | 11:27 | [[1, 6]] | فقال الملا الذين كفروا من قومه | [[1, 1]] | فقال |
| burhan-araf-chiefs-response | 23:24 | [[1, 6]] | فقال الملا الذين كفروا من قومه | [[1, 1]] | فقال |
| burhan-araf-messages-delivered | 7:62 | [[1, 3]] | ابلغكم رسالات ربي | [[1, 1], [2, 2]] | ابلغكم  /  رسالات |
| burhan-araf-messages-delivered | 7:68 | [[1, 3]] | ابلغكم رسالات ربي | [[1, 1], [2, 2]] | ابلغكم  /  رسالات |
| burhan-araf-messages-delivered | 7:79 | [[5, 8]] | لقد ابلغتكم رسالة ربي | [[6, 6], [7, 7]] | ابلغتكم  /  رسالة |
| burhan-araf-messages-delivered | 7:93 | [[5, 8]] | لقد ابلغتكم رسالات ربي | [[6, 6], [7, 7]] | ابلغتكم  /  رسالات |
| burhan-araf-quake-cry-dwellings | 7:78 | [[1, 6]] | فاخذتهم الرجفة فاصبحوا في دارهم جاثمين | [[2, 2], [5, 5]] | الرجفة  /  دارهم |
| burhan-araf-quake-cry-dwellings | 7:91 | [[1, 6]] | فاخذتهم الرجفة فاصبحوا في دارهم جاثمين | [[2, 2], [5, 5]] | الرجفة  /  دارهم |
| burhan-araf-quake-cry-dwellings | 11:67 | [[1, 8]] | واخذ الذين ظلموا الصيحة فاصبحوا في ديارهم جاثمين | [[4, 4], [7, 7]] | الصيحة  /  ديارهم |
| burhan-araf-quake-cry-dwellings | 11:94 | [[11, 18]] | واخذت الذين ظلموا الصيحة فاصبحوا في ديارهم جاثمين | [[14, 14], [17, 17]] | الصيحة  /  ديارهم |
| burhan-araf-quake-cry-dwellings | 29:37 | [[2, 7]] | فاخذتهم الرجفة فاصبحوا في دارهم جاثمين | [[3, 3], [6, 6]] | الرجفة  /  دارهم |
| burhan-araf-revealed-authority | 7:71 | [[15, 20]] | ما نزل الله بها من سلطان | [[16, 16]] | نزل |
| burhan-araf-revealed-authority | 12:40 | [[10, 15]] | ما انزل الله بها من سلطان | [[11, 11]] | انزل |
| burhan-araf-revealed-authority | 53:23 | [[8, 13]] | ما انزل الله بها من سلطان | [[9, 9]] | انزل |
| burhan-araf-carved-houses | 7:74 | [[15, 17]] | وتنحتون الجبال بيوتا | — |  |
| burhan-araf-carved-houses | 15:82 | [[2, 5]] | ينحتون من الجبال بيوتا | [[3, 3]] | من |
| burhan-araf-carved-houses | 26:149 | [[1, 4]] | وتنحتون من الجبال بيوتا | [[2, 2]] | من |
| burhan-araf-rain-conclusions | 7:84 | [[1, 8]] | وامطرنا عليهم مطرا فانظر كيف كان عاقبة المجرمين | [[4, 8]] | فانظر كيف كان عاقبة المجرمين |
| burhan-araf-rain-conclusions | 26:173 | [[1, 6]] | وامطرنا عليهم مطرا فساء مطر المنذرين | [[4, 6]] | فساء مطر المنذرين |
| burhan-araf-rain-conclusions | 27:58 | [[1, 6]] | وامطرنا عليهم مطرا فساء مطر المنذرين | [[4, 6]] | فساء مطر المنذرين |
| burhan-araf-lot-questions | 7:80 | [[5, 6]] | اتاتون الفاحشة | [[5, 5]] | اتاتون |
| burhan-araf-lot-questions | 7:81 | [[1, 3]] | انكم لتاتون الرجال | [[1, 1]] | انكم |
| burhan-araf-lot-questions | 27:54 | [[5, 6]] | اتاتون الفاحشة | [[5, 5]] | اتاتون |
| burhan-araf-lot-questions | 27:55 | [[1, 3]] | اينكم لتاتون الرجال | [[1, 1]] | اينكم |
| burhan-araf-lot-questions | 29:28 | [[5, 7]] | انكم لتاتون الفاحشة | [[5, 5]] | انكم |
| burhan-araf-lot-questions | 29:29 | [[1, 3]] | اينكم لتاتون الرجال | [[1, 1]] | اينكم |
| burhan-araf-expulsion-magic | 7:110 | [[1, 7]] | يريد ان يخرجكم من ارضكم فماذا تامرون | — |  |
| burhan-araf-expulsion-magic | 26:35 | [[1, 8]] | يريد ان يخرجكم من ارضكم بسحره فماذا تامرون | [[6, 6]] | بسحره |
| burhan-araf-sorcerer-form | 7:112 | [[1, 4]] | ياتوك بكل ساحر عليم | [[3, 3]] | ساحر |
| burhan-araf-sorcerer-form | 26:37 | [[1, 4]] | ياتوك بكل سحار عليم | [[3, 3]] | سحار |
| burhan-araf-sorcerers-narrative-endings | 7:115 | [[3, 10]] | اما ان تلقي واما ان نكون نحن الملقين | [[9, 10]] | نحن الملقين |
| burhan-araf-sorcerers-narrative-endings | 20:65 | [[3, 11]] | اما ان تلقي واما ان نكون اول من القى | [[9, 11]] | اول من القى |
| burhan-araf-sorcerers-narrative-endings | 7:120 | [[1, 3]] | والقي السحرة ساجدين | [[3, 3]] | ساجدين |
| burhan-araf-sorcerers-narrative-endings | 26:46 | [[1, 3]] | فالقي السحرة ساجدين | [[3, 3]] | ساجدين |
| burhan-araf-sorcerers-narrative-endings | 7:121 | [[1, 4]] | قالوا امنا برب العالمين | [[3, 4]] | برب العالمين |
| burhan-araf-sorcerers-narrative-endings | 26:47 | [[1, 4]] | قالوا امنا برب العالمين | [[3, 4]] | برب العالمين |
| burhan-araf-sorcerers-narrative-endings | 7:122 | [[1, 3]] | رب موسى وهارون | — |  |
| burhan-araf-sorcerers-narrative-endings | 26:48 | [[1, 3]] | رب موسى وهارون | — |  |
| burhan-araf-sorcerers-narrative-endings | 20:70 | [[1, 8]] | فالقي السحرة سجدا قالوا امنا برب هارون وموسى | [[3, 3]] | سجدا |
| burhan-araf-sorcerers-narrative-endings | 7:123 | [[18, 19]] | فسوف تعلمون | [[18, 18]] | فسوف |
| burhan-araf-sorcerers-narrative-endings | 7:124 | [[1, 8]] | لاقطعن ايديكم وارجلكم من خلاف ثم لاصلبنكم اجمعين | [[1, 1], [8, 8]] | لاقطعن  /  اجمعين |
| burhan-araf-sorcerers-narrative-endings | 26:49 | [[13, 21]] | فلسوف تعلمون لاقطعن ايديكم وارجلكم من خلاف ولاصلبنكم اجمعين | [[13, 13], [15, 15], [21, 21]] | فلسوف  /  لاقطعن  /  اجمعين |
| burhan-araf-sorcerers-narrative-endings | 20:71 | [[13, 21]] | فلاقطعن ايديكم وارجلكم من خلاف ولاصلبنكم في جذوع النخل | [[13, 13], [19, 21]] | فلاقطعن  /  في جذوع النخل |
| burhan-araf-slaying-conjunction | 2:49 | [[6, 10]] | يسومونكم سوء العذاب يذبحون ابناءكم | — |  |
| burhan-araf-slaying-conjunction | 7:141 | [[6, 10]] | يسومونكم سوء العذاب يقتلون ابناءكم | [[9, 9]] | يقتلون |
| burhan-araf-slaying-conjunction | 14:6 | [[14, 18]] | يسومونكم سوء العذاب ويذبحون ابناءكم | — |  |
| burhan-araf-guided-ending | 7:178 | [[1, 5]] | من يهد الله فهو المهتدي | [[5, 5]] | المهتدي |
| burhan-araf-guided-ending | 17:97 | [[1, 5]] | ومن يهد الله فهو المهتد | [[5, 5]] | المهتد |
| burhan-araf-guided-ending | 18:17 | [[23, 27]] | من يهد الله فهو المهتد | [[27, 27]] | المهتد |
| burhan-araf-benefit-harm-order | 7:188 | [[2, 7]] | لا املك لنفسي نفعا ولا ضرا | [[5, 5], [7, 7]] | نفعا  /  ضرا |
| burhan-araf-benefit-harm-order | 10:49 | [[2, 7]] | لا املك لنفسي ضرا ولا نفعا | [[5, 5], [7, 7]] | ضرا  /  نفعا |
| burhan-araf-benefit-harm-order | 13:16 | [[13, 18]] | لا يملكون لانفسهم نفعا ولا ضرا | [[16, 16], [18, 18]] | نفعا  /  ضرا |
| burhan-araf-benefit-harm-order | 34:42 | [[2, 8]] | لا يملك بعضكم لبعض نفعا ولا ضرا | [[6, 6], [8, 8]] | نفعا  /  ضرا |
| burhan-araf-benefit-harm-order | 6:71 | [[6, 10]] | ما لا ينفعنا ولا يضرنا | [[8, 8], [10, 10]] | ينفعنا  /  يضرنا |
| burhan-araf-benefit-harm-order | 10:106 | [[6, 10]] | ما لا ينفعك ولا يضرك | [[8, 8], [10, 10]] | ينفعك  /  يضرك |
| burhan-araf-benefit-harm-order | 21:66 | [[6, 11]] | ما لا ينفعكم شييا ولا يضركم | [[8, 8], [11, 11]] | ينفعكم  /  يضركم |
| burhan-araf-benefit-harm-order | 25:55 | [[5, 9]] | ما لا ينفعهم ولا يضرهم | [[7, 7], [9, 9]] | ينفعهم  /  يضرهم |
| burhan-araf-benefit-harm-order | 26:73 | [[1, 4]] | او ينفعونكم او يضرون | [[2, 2], [4, 4]] | ينفعونكم  /  يضرون |
| burhan-araf-benefit-harm-order | 10:18 | [[5, 9]] | ما لا يضرهم ولا ينفعهم | [[7, 7], [9, 9]] | يضرهم  /  ينفعهم |
| burhan-anfal-striving-progressive-omission | 8:72 | [[2, 10]] | الذين امنوا وهاجروا وجاهدوا باموالهم وانفسهم في سبيل الله | [[6, 7], [8, 10]] | باموالهم وانفسهم  /  في سبيل الله |
| burhan-anfal-striving-progressive-omission | 8:74 | [[1, 7]] | والذين امنوا وهاجروا وجاهدوا في سبيل الله | [[5, 7]] | في سبيل الله |
| burhan-anfal-striving-progressive-omission | 8:75 | [[1, 7]] | والذين امنوا من بعد وهاجروا وجاهدوا معكم | — |  |
| burhan-anfal-striving-progressive-omission | 9:20 | [[1, 9]] | الذين امنوا وهاجروا وجاهدوا في سبيل الله باموالهم وانفسهم | [[5, 7], [8, 9]] | في سبيل الله  /  باموالهم وانفسهم |
| burhan-tawbah-cannot-escape | 9:2 | [[6, 10]] | واعلموا انكم غير معجزي الله | — |  |
| burhan-tawbah-cannot-escape | 9:3 | [[23, 27]] | فاعلموا انكم غير معجزي الله | — |  |
| burhan-tawbah-repentance-outcome | 9:5 | [[15, 22]] | فان تابوا واقاموا الصلاة واتوا الزكاة فخلوا سبيلهم | [[21, 22]] | فخلوا سبيلهم |
| burhan-tawbah-repentance-outcome | 9:11 | [[1, 9]] | فان تابوا واقاموا الصلاة واتوا الزكاة فاخوانكم في الدين | [[7, 9]] | فاخوانكم في الدين |
| burhan-tawbah-how-treaty | 9:7 | [[1, 8]] | كيف يكون للمشركين عهد عند الله وعند رسوله | [[2, 8]] | يكون للمشركين عهد عند الله وعند رسوله |
| burhan-tawbah-how-treaty | 9:8 | [[1, 1]] | كيف | — |  |
| burhan-tawbah-no-covenant-regard | 9:8 | [[5, 10]] | لا يرقبوا فيكم الا ولا ذمة | [[6, 6], [7, 7]] | يرقبوا  /  فيكم |
| burhan-tawbah-no-covenant-regard | 9:10 | [[1, 7]] | لا يرقبون في مومن الا ولا ذمة | [[2, 2], [3, 4]] | يرقبون  /  في مومن |
| burhan-tawbah-striving-order | 8:72 | [[5, 10]] | وجاهدوا باموالهم وانفسهم في سبيل الله | [[6, 7], [8, 10]] | باموالهم وانفسهم  /  في سبيل الله |
| burhan-tawbah-striving-order | 9:20 | [[4, 9]] | وجاهدوا في سبيل الله باموالهم وانفسهم | [[5, 7], [8, 9]] | في سبيل الله  /  باموالهم وانفسهم |
| burhan-tawbah-striving-order | 9:41 | [[4, 9]] | وجاهدوا باموالكم وانفسكم في سبيل الله | [[5, 6], [7, 9]] | باموالكم وانفسكم  /  في سبيل الله |
| burhan-tawbah-striving-order | 9:81 | [[9, 14]] | يجاهدوا باموالهم وانفسهم في سبيل الله | [[10, 11], [12, 14]] | باموالهم وانفسهم  /  في سبيل الله |
| burhan-tawbah-great-success | 9:72 | [[21, 24]] | ذالك هو الفوز العظيم | [[22, 22]] | هو |
| burhan-tawbah-great-success | 9:89 | [[11, 13]] | ذالك الفوز العظيم | — |  |
| burhan-tawbah-great-success | 9:100 | [[23, 25]] | ذالك الفوز العظيم | — |  |
| burhan-tawbah-great-success | 9:111 | [[34, 37]] | وذالك هو الفوز العظيم | [[34, 34], [35, 35]] | وذالك  /  هو |
| burhan-tawbah-great-success | 10:64 | [[12, 15]] | ذالك هو الفوز العظيم | [[13, 13]] | هو |
| burhan-tawbah-great-success | 40:9 | [[9, 12]] | وذالك هو الفوز العظيم | [[9, 9], [10, 10]] | وذالك  /  هو |
| burhan-tawbah-great-success | 44:57 | [[4, 7]] | ذالك هو الفوز العظيم | [[5, 5]] | هو |
| burhan-tawbah-great-success | 57:12 | [[19, 22]] | ذالك هو الفوز العظيم | [[20, 20]] | هو |
| burhan-yunus-return-to-god | 5:48 | [[43, 46]] | الى الله مرجعكم جميعا | [[43, 44], [46, 46]] | الى الله  /  جميعا |
| burhan-yunus-return-to-god | 10:4 | [[1, 3]] | اليه مرجعكم جميعا | [[1, 1], [3, 3]] | اليه  /  جميعا |
| burhan-yunus-return-to-god | 11:4 | [[1, 3]] | الى الله مرجعكم | [[1, 2]] | الى الله |
| burhan-yunus-would-not-believe | 10:13 | [[11, 13]] | وما كانوا ليومنوا | [[11, 11]] | وما |
| burhan-yunus-would-not-believe | 7:101 | [[11, 13]] | فما كانوا ليومنوا | [[11, 11]] | فما |
| burhan-yunus-would-not-believe | 10:74 | [[10, 12]] | فما كانوا ليومنوا | [[10, 10]] | فما |
| burhan-yunus-disagreement-pronoun | 10:19 | [[15, 17]] | فيما فيه يختلفون | — |  |
| burhan-yunus-disagreement-pronoun | 39:3 | [[21, 25]] | في ما هم فيه يختلفون | [[23, 23]] | هم |
| burhan-yunus-heavens-earth-repeated-preposition | 10:18 | [[21, 25]] | في السماوات ولا في الارض | — |  |
| burhan-yunus-heavens-earth-repeated-preposition | 34:3 | [[18, 22]] | في السماوات ولا في الارض | — |  |
| burhan-yunus-heavens-earth-repeated-preposition | 34:22 | [[12, 16]] | في السماوات ولا في الارض | — |  |
| burhan-yunus-heavens-earth-repeated-preposition | 35:44 | [[22, 26]] | في السماوات ولا في الارض | — |  |
| burhan-yunus-rescue-request-answer | 10:22 | [[35, 41]] | لين انجيتنا من هاذه لنكونن من الشاكرين | — |  |
| burhan-yunus-rescue-request-answer | 10:23 | [[1, 2]] | فلما انجاهم | — |  |
| burhan-yunus-surah-challenge-number | 10:38 | [[5, 7]] | فاتوا بسورة مثله | [[6, 6]] | بسورة |
| burhan-yunus-surah-challenge-number | 11:13 | [[5, 8]] | فاتوا بعشر سور مثله | [[6, 7]] | بعشر سور |
| burhan-yunus-challenge-helpers | 2:23 | [[13, 17]] | وادعوا شهداءكم من دون الله | [[14, 14]] | شهداءكم |
| burhan-yunus-challenge-helpers | 10:38 | [[8, 13]] | وادعوا من استطعتم من دون الله | [[9, 10]] | من استطعتم |
| burhan-yunus-challenge-helpers | 11:13 | [[10, 15]] | وادعوا من استطعتم من دون الله | [[11, 12]] | من استطعتم |
| burhan-yunus-challenge-helpers | 17:88 | [[1, 11]] | قل لين اجتمعت الانس والجن على ان ياتوا بمثل هاذا القران | [[4, 5]] | الانس والجن |
| burhan-yunus-gathering-all | 10:4 | [[1, 3]] | اليه مرجعكم جميعا | [[3, 3]] | جميعا |
| burhan-yunus-gathering-all | 10:28 | [[1, 3]] | ويوم نحشرهم جميعا | [[3, 3]] | جميعا |
| burhan-yunus-gathering-all | 10:45 | [[1, 2]] | ويوم يحشرهم | — |  |
| burhan-yunus-heavens-earth-relatives | 10:55 | [[1, 7]] | الا ان لله ما في السماوات والارض | [[4, 4]] | ما |
| burhan-yunus-heavens-earth-relatives | 10:66 | [[1, 9]] | الا ان لله من في السماوات ومن في الارض | [[4, 4], [7, 7]] | من  /  ومن |
| burhan-yunus-heavens-earth-relatives | 10:68 | [[8, 14]] | له ما في السماوات وما في الارض | [[9, 9], [12, 12]] | ما  /  وما |
| burhan-yunus-most-ungrateful | 10:60 | [[16, 19]] | ولاكن اكثرهم لا يشكرون | [[17, 17]] | اكثرهم |
| burhan-yunus-most-ungrateful | 27:73 | [[7, 10]] | ولاكن اكثرهم لا يشكرون | [[8, 8]] | اكثرهم |
| burhan-yunus-most-ungrateful | 2:243 | [[24, 28]] | ولاكن اكثر الناس لا يشكرون | [[25, 26]] | اكثر الناس |
| burhan-yunus-most-ungrateful | 12:38 | [[22, 26]] | ولاكن اكثر الناس لا يشكرون | [[23, 24]] | اكثر الناس |
| burhan-yunus-most-ungrateful | 40:61 | [[16, 20]] | ولاكن اكثر الناس لا يشكرون | [[17, 18]] | اكثر الناس |
| burhan-yunus-signs-for-listeners | 10:67 | [[10, 15]] | ان في ذالك لايات لقوم يسمعون | — |  |
| burhan-yunus-signs-for-listeners | 30:23 | [[9, 14]] | ان في ذالك لايات لقوم يسمعون | — |  |
| burhan-yunus-noah-rescue-and-parallels | 7:64 | [[2, 6]] | فانجيناه والذين معه في الفلك | [[2, 2]] | فانجيناه |
| burhan-yunus-noah-rescue-and-parallels | 10:73 | [[2, 6]] | فنجيناه ومن معه في الفلك | [[2, 2]] | فنجيناه |
| burhan-yunus-noah-rescue-and-parallels | 21:76 | [[8, 12]] | فنجيناه واهله من الكرب العظيم | [[8, 8]] | فنجيناه |
| burhan-yunus-noah-rescue-and-parallels | 26:170 | [[1, 3]] | فنجيناه واهله اجمعين | [[1, 1]] | فنجيناه |
| burhan-yunus-pharaoh-chiefs-pronoun | 7:103 | [[7, 9]] | الى فرعون ومليه | [[9, 9]] | ومليه |
| burhan-yunus-pharaoh-chiefs-pronoun | 10:75 | [[7, 9]] | الى فرعون ومليه | [[9, 9]] | ومليه |
| burhan-yunus-pharaoh-chiefs-pronoun | 10:83 | [[10, 12]] | من فرعون ومليهم | [[12, 12]] | ومليهم |
| burhan-yunus-pharaoh-chiefs-pronoun | 10:88 | [[6, 7]] | فرعون وملاه | [[7, 7]] | وملاه |
| burhan-yunus-pharaoh-chiefs-pronoun | 11:97 | [[1, 3]] | الى فرعون ومليه | [[3, 3]] | ومليه |
| burhan-yunus-pharaoh-chiefs-pronoun | 23:46 | [[1, 3]] | الى فرعون ومليه | [[3, 3]] | ومليه |
| burhan-yunus-pharaoh-chiefs-pronoun | 28:32 | [[19, 21]] | الى فرعون ومليه | [[21, 21]] | ومليه |
| burhan-yunus-pharaoh-chiefs-pronoun | 43:46 | [[5, 7]] | الى فرعون ومليه | [[7, 7]] | ومليه |

## Validation

- Validator: `Validated 333 entries against private word table`.
- Tests: `28 passed in 8.25s`. The initial run had exactly one missing-path failure because the seed test resolves a sibling Quran checkout. A temporary pytest plugin set that test module's WORDS variable to the supplied private database. The plugin was removed after the passing run; tracked tests were unchanged.
- Compared every existing JSON entry against git HEAD: all 295 unchanged. No added entry has an exact ayah-set match with an existing entry; all 31 corroboration IDs are distinct.
- All 27 assigned HTML pages have citation_firstpage equal to the printed page in the JSONL (Shamela ID + 62).
- New data: 38 verified entries, 147 member records; 34 entries have book-sourced differing-word highlights.
- No README, schema, tooling or tracked test changes. No build, publication, commit or push. No source book text or word database copied into the repository.

## Independent check

I independently read Shamela page IDs 54-80 against the JSONL, followed item 203 onto page 81 because the numbered item starts on page 80, decoded every retained member range and diff through `tools.dataset.read_words`, compared every non-`burhan` object with git HEAD, and checked every claimed corroboration against both the book discussion and the existing entry's complete ayah set.

### Entry results

| Entry | Independent result |
| --- | --- |
| `burhan-araf-appointed-term` | Correct ayah set, ranges and diffs. Locator narrowed to the actual non-contiguous discussions: pp. 119, 140-141 / Shamela 57, 78-79. |
| `burhan-araf-benefit-harm-order` | Correct ayah set, ranges and diffs. Locator narrowed to pp. 130-131, 139 / Shamela 68-69, 77. |
| `burhan-araf-carved-houses` | OK. The diff marks only the explicitly named `من`. |
| `burhan-araf-chiefs-response` | OK. All four response clauses are the places compared and only `قال`/`فقال` is highlighted. |
| `burhan-araf-expulsion-magic` | OK. The added `بسحره` is the only claimed diff. |
| `burhan-araf-granted-respite` | OK. The three answers and fa distinction match item 122. |
| `burhan-araf-guided-ending` | OK. The three occurrences and final-ya distinction match item 159. |
| `burhan-araf-iblis-address` | OK. Items 119-120 compare exactly these three clauses and name the address and negative-form differences. |
| `burhan-araf-lot-questions` | OK. The broken extraction at `29` is the Ankabut continuation; 29:28-29 are pinned by the quoted forms and the closing contextual quotations. |
| `burhan-araf-messages-delivered` | OK. Items 133-134 jointly compare these four Araf clauses and explicitly name tense and singular/plural differences. |
| `burhan-araf-messenger-speech` | Fixed under-highlighting: added the explicitly discussed `أرسلنا` cells in 7:59, 11:25 and 23:23; retained `قال`/`فقال` highlights. Ayah set and ranges are otherwise correct. |
| `burhan-araf-quake-cry-dwellings` | OK. The universal wording covers all three quake/singular-dwelling and both cry/plural-dwellings clauses. |
| `burhan-araf-rain-conclusions` | OK. All three rain conclusions and only the named endings are highlighted. |
| `burhan-araf-request-respite` | OK. The three requests and the named address/fa differences match item 121. |
| `burhan-araf-revealed-authority` | OK. These are the three exact `ما نزل/أنزل الله بها من سلطان` places. |
| `burhan-araf-slaying-conjunction` | Fixed incomplete evidence and diffs: followed item 158 back to item 15 (p. 72 / Shamela 10), cited both discussions, and highlighted the named `يذبحون`/`يقتلون` and waw variants in all three members. |
| `burhan-araf-sorcerer-form` | OK. The `ساحر`/`سحار` cells are exactly the stated difference. |
| `burhan-araf-sorcerers-narrative-endings` | Fixed under-highlighting: item 153 explicitly contrasts `رب موسى وهارون` with Taha's `برب هارون وموسى`; added those missing diff cells while preserving the already correct throwing, prostration, warning and crucifixion diffs. |
| `burhan-anfal-striving-progressive-omission` | OK. 8:72, 8:74, 8:75 and 9:20 are exactly the full, progressively omitted and reordered forms discussed. |
| `burhan-tawbah-cannot-escape` | OK. The author treats the two repetitions by place/time and names no word-level difference, so no diff is claimed. |
| `burhan-tawbah-great-success` | OK. All eight explicitly enumerated passages are present; the six with `هو`, two without it, and two added-waw forms are correctly marked despite the book's inconsistent introductory label. |
| `burhan-tawbah-how-treaty` | OK. The second bare `كيف` is explicitly explained as omitting the first sentence. |
| `burhan-tawbah-no-covenant-regard` | OK. The two clauses and the plural/singular and object differences match item 168. |
| `burhan-tawbah-repentance-outcome` | OK. The two consequences are exactly the contrast in item 166. |
| `burhan-tawbah-striving-order` | OK. The two later full-order Tawbah places pin to 9:41 and 9:81; 9:44 and 9:88 omit `في سبيل الله` and are not the stated counterparts. |
| `burhan-yunus-challenge-helpers` | OK. Item 189 explicitly scales the helpers across the one-surah, ten-surah and whole-Quran challenges. |
| `burhan-yunus-commanded-believers-muslims` | Added missed item 203. Its three places are 10:72, 10:104 and 27:91; ranges decode to `وأمرت أن أكون من المسلمين/المؤمنين`, with only the explicitly contrasted final noun highlighted. Locator includes the page-81 continuation. |
| `burhan-yunus-disagreement-pronoun` | OK. Only the explicitly added `هم` is highlighted. |
| `burhan-yunus-gathering-all` | Removed. Item 191 explains the omission in 10:45 by citing 10:28 and 10:4 as contextual support; it does not compare the three as a mutashabih family. |
| `burhan-yunus-heavens-earth-relatives` | OK. Items 193-195 are one local three-form family and the `ما`/`من` plus repetition cells are correctly marked. |
| `burhan-yunus-heavens-earth-repeated-preposition` | OK. Item 186 expressly names Yunus, both Saba places and Fatir; all four share the quoted form, so no differing-word highlight is claimed. |
| `burhan-yunus-most-ungrateful` | OK. The five named surahs resolve uniquely to the five retained clauses and all `أكثرهم`/`أكثر الناس` cells are marked. |
| `burhan-yunus-noah-rescue-and-parallels` | Fixed over-broad ranges and locator: item 200 compares the rescue verb and calls back to item 135, not the unlike companion phrases. Ranges now cover only `فأنجيناه`/`فنجيناه`, all four verb cells are highlighted, and both discussions are cited. |
| `burhan-yunus-pharaoh-chiefs-pronoun` | OK. The plural-pronoun Yunus occurrence and all seven singular-pronoun counterparts are complete. |
| `burhan-yunus-rescue-request-answer` | Fixed ranges and missing diffs: narrowed to `أنجيتنا` and `أنجاهم` and highlighted both because item 187 explicitly contrasts them. |
| `burhan-yunus-return-to-god` | OK. The Maida, Yunus and Hud clauses and the named explicit-name/pronoun and `جميعا` differences match item 180. |
| `burhan-yunus-signs-for-listeners` | OK. The two clauses are identical and item 198 names no difference. |
| `burhan-yunus-surah-challenge-number` | OK. The one-surah and ten-surah clauses and number diffs match item 188. |
| `burhan-yunus-would-not-believe` | OK. These are the only three quoted wa/fa forms and only the conjunction-bearing cells are highlighted. |

### Corroborations

All 31 records in `corr-b3.json` have exactly the ayah set compared by the cited Burhan item: `durra-araf-iblis-oath`, `durra-baqarah-adam-eating`, `durra-araf-afterlife-emphasis`, `durra-araf-sending-winds`, `durra-araf-sending-noah`, `durra-araf-sincere-adviser`, `durra-araf-noah-rescue`, `durra-araf-she-camel-warning`, `durra-araf-lot-rebuke`, `durra-araf-lot-peoples-answers`, `durra-araf-lot-wife`, `durra-araf-sealed-hearts`, `durra-araf-pharaoh-chiefs-speaker`, `durra-araf-send-gatherers`, `durra-araf-sorcerers-arrival`, `durra-araf-promised-proximity`, `durra-araf-pharaoh-belief-rebuke`, `durra-araf-crucifixion-conjunction`, `durra-araf-return-without-harm`, `durra-al-imran-glad-tidings`, `durra-hashr-opposition`, `durra-baqarah-religion-for-allah`, `durra-al-imran-pharaoh-repetition`, `durra-baraah-disbelief-preposition`, `durra-baraah-wealth-children`, `durra-baraah-extinguishing-light`, `durra-baraah-sealed-hearts`, `durra-baraah-deeds-return`, `durra-baraah-written-reward`, `durra-anam-wrongdoers-criminals`, and `durra-anam-listening-looking`. None was removed. The `durra-araf-sealed-hearts` locator was made precise as pp. 125-126, 142 / Shamela 63-64, 80 instead of implying every intervening page.

No final `burhan-*` entry has exactly the ayah set of a pre-change entry, so no new entry was moved into the corroboration file.

### Inventory, structure and final verification

- The numbered-item scan is complete for 119-203. Final skips are 124 (single place), 161 (expressly not mutashabih), 181 (one ayah), 191 (contextual illustrations only), 197 (Taha place cannot be pinned uniquely), and 199 (Ibn Amir-only reading). Item 203 is no longer skipped and was added as described above.
- Final Burhan additions: 38 verified entries, 147 members; 35 entries / 132 members carry book-sourced diffs. Corroborations: 31, all retained. Repository total: 333 entries (295 pre-change plus 38 additions).
- Every source has id `burhan` and exactly the required reference string. Every entry is stored under its lowest member surah. Decoded ranges are valid app cells and cover the cited similar wording.
- Rebuilt the seven changed data files as audited additions followed by the exact git-HEAD objects. `git diff --numstat` is 3,822 additions and 0 deletions; all 295 pre-change objects compare equal to HEAD and `git diff --check` passes.
- Required validator passed: `Validated 333 entries against private word table`.
- The first test run had only the permitted sibling-checkout path failure (27 passed, 1 failed). With a temporary pytest plugin pointing that constant at the supplied database, the exact requested command passed: `28 passed in 8.04s`. The plugin and its bytecode were removed; tracked tests were not edited.
- No build, publication, commit or push was performed. No book text, database, code comment or temporary plugin remains in the repository.

---

## Burhan import — b4 — 2026-12-11

Reviewed Shamela 3580 page IDs 81-110, printed pp. 143-172, chapters Hud through Maryam. Edition: تحقيق عبد القادر أحمد عطا، مراجعة وتعليق أحمد عبد التواب عوض، دار الفضيلة. All 30 printed-page values agree with the raw HTML citation metadata. Authorial discussion supplies the groups and differences; editorial material is not evidence.

## Counts

- 88 numbered items found: 204-292, excluding absent numbers 231 and 248, plus supplementary 267 m. Two additional unnumbered discussions give 90 discussion units. The opening continuation of item 203 belongs to the preceding page range and was not imported here.
- 52 verified entries added, with 135 members: 33 pairs, 19 familys.
- 39 new entries have source-backed differences; all coordinates were derived by matching phrases against tools.dataset.read_words, not guessed.
- 22 existing entries corroborated, covering 24 item references. The corroboration JSON has one object per existing entry; references 215/244 and 220/255 are consolidated.
- 12 skipped items, listed below. Two further backward references (264 and 265) are covered by the new prostration group for item 236. Thus 52 new + 24 corroborating + 2 covered + 12 skipped = 90 discussion units.
- All 295 pre-existing entry objects are unchanged. No exact-ayah-set duplicate was added. New entries are appended as a block ordered by lowest member ayah, preserving the existing blocks and their order.

## Every skip

| Item | Locator | Reason |
| --- | --- | --- |
| 205 | p. 143, item 205; Shamela 3580 page 81 | Bare backward reference; no second Quran place is identified in this item. |
| 207 | p. 144, item 207; Shamela 3580 page 82 | Backward reference concerning Noah and the chiefs, with no second surah identified; the transmitted quotation also attributes fa to a phrase lacking it in Hafs. |
| 218 | p. 147, item 218; Shamela 3580 page 85 | General grammatical explanation of the declension of Thamud; no specific comparison verses are identified. |
| 221 | p. 148, item 221; Shamela 3580 page 86 | Single-verse explanation of 12:6, explicitly described as unique. |
| 237 | p. 152, item 237; Shamela 3580 page 90 | Bare backward reference to benefit/harm wording; the item does not specify another place. |
| 238 | p. 152, item 238; Shamela 3580 page 90 | Explains repetition within the single ayah 13:17; the schema requires at least two distinct ayah members. |
| 243 | p. 153, item 243; Shamela 3580 page 91 | Bare backward reference to wa-yudhabbihuna, with no comparison verse identified here. |
| 249 | p. 154, item 249; Shamela 3580 page 92 | Contrasts lawma with unspecified lawla occurrences; no unique second Quran place can be pinned from the text. |
| 263 | p. 160, item 263; Shamela 3580 page 98 | Bare backward reference to the divine-will objection; no second place identified in this item. |
| 278 | p. 166, item 278; Shamela 3580 page 104 | The contrast is araytaka versus unspecified arayta; many arayta verses fit. The two Anam araytakum examples explain emphatic address, but do not identify the unaugmented comparison place. |
| 283 | pp. 168-169, item 283; Shamela 3580 page 106-107 | The comparison concerns three clauses of 18:22, not two ayahs. Other verses are grammatical evidence for waw, not a near-identical passage group. |
| 290 | p. 171, item 290; Shamela 3580 page 109 | Compares two verb forms within the single ayah 18:97; the schema requires two distinct ayahs. Reading-variant discussion adds no second place. |

## New entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| burhan-hud-response-address | p. 143, item 204; Shamela 3580 page 81 | 11:14, 28:50 | yes |
| burhan-hud-mercy-provision-order | p. 144, item 208; Shamela 3580 page 82 | 11:28, 11:63, 11:88 | yes |
| burhan-hud-payment | p. 144, item 209; Shamela 3580 page 82 | 11:29, 11:51 | yes |
| burhan-hud-angel-address | p. 145, item 210; Shamela 3580 page 83 | 6:50, 11:31 | yes |
| burhan-hud-harm-inflection | p. 145, item 211; Shamela 3580 page 83 | 9:39, 11:57 | yes |
| burhan-hud-command-conjunction | p. 145, item 212; Shamela 3580 page 83 | 11:58, 11:66, 11:82, 11:94 | yes |
| burhan-hud-verse-endings | p. 146, item 214; Shamela 3580 page 84 | 9:114, 11:61, 11:75, 11:90 | yes |
| burhan-hud-dwellings | p. 146, item 217; Shamela 3580 page 84 | 7:78, 7:91, 11:67, 11:94, 29:37 | yes |
| burhan-yusuf-beautiful-patience | p. 148, item 222; Shamela 3580 page 86 | 12:18, 12:83 | no |
| burhan-yusuf-refuge | p. 148, item 224; Shamela 3580 page 86 | 12:23, 12:79 | no |
| burhan-yusuf-women-exclamation | p. 148, item 225; Shamela 3580 page 86 | 12:31, 12:51 | no |
| burhan-yusuf-benefactors | p. 149, item 226; Shamela 3580 page 87 | 12:36, 12:78 | no |
| burhan-yusuf-prison-companions | p. 149, item 227; Shamela 3580 page 87 | 12:39, 12:41 | no |
| burhan-yusuf-repeated-hope | p. 149, item 228; Shamela 3580 page 87 | 12:46, 12:62 | no |
| burhan-yusuf-oaths | pp. 149-150, item 229; Shamela 3580 page 87-88 | 12:73, 12:85, 12:91, 12:95 | no |
| burhan-yusuf-messengers-before | p. 150, item 230; Shamela 3580 page 88 | 12:109, 21:7 | yes |
| burhan-yusuf-travel-conjunction | p. 150; Shamela 3580 page 88 | 12:109, 30:9, 35:44 | yes |
| burhan-yusuf-abode-hereafter | p. 150, item 232; Shamela 3580 page 88 | 7:169, 12:109 | yes |
| burhan-rad-appointed-course | p. 151, item 233; Shamela 3580 page 89 | 13:2, 31:29, 35:13, 36:38 | yes |
| burhan-rad-requested-sign | p. 151, item 235; Shamela 3580 page 89 | 13:7, 13:27 | no |
| burhan-rad-prostration-relatives | p. 152, item 236; Shamela 3580 page 90 | 13:15, 16:49, 22:18 | yes |
| burhan-rad-ransom | pp. 152-153, item 239; Shamela 3580 page 90-91 | 5:36, 13:18 | yes |
| burhan-rad-joining-command | p. 153, item 240; Shamela 3580 page 91 | 13:21, 13:25 | yes |
| burhan-rad-earlier-messengers | p. 153, item 241; Shamela 3580 page 91 | 13:38, 40:78 | no |
| burhan-rad-conditional-spelling | p. 153, item 242; Shamela 3580 page 91 | 10:46, 13:40, 40:77 | yes |
| burhan-ibrahim-reliance | p. 154, item 245; Shamela 3580 page 92 | 14:11, 14:12 | yes |
| burhan-ibrahim-earnings-order | p. 154, item 246; Shamela 3580 page 92 | 2:264, 14:18 | yes |
| burhan-hijr-creation-announcement | pp. 154-155, item 250; Shamela 3580 page 92-93 | 2:30, 15:28, 38:71 | yes |
| burhan-hijr-angels-prostration | p. 155, item 251; Shamela 3580 page 93 | 15:30, 38:73 | no |
| burhan-hijr-brotherhood | p. 155, item 253; Shamela 3580 page 93 | 7:43, 15:47 | yes |
| burhan-hijr-abraham-guests | p. 156, item 254; Shamela 3580 page 94 | 11:69, 11:70, 15:52 | yes |
| burhan-hijr-rain-target | p. 156, item 256; Shamela 3580 page 94 | 11:82, 15:74 | yes |
| burhan-hijr-signs-number | pp. 156-157, item 257; Shamela 3580 page 94-95 | 15:75, 15:77, 29:44 | yes |
| burhan-nahl-seven-signs | pp. 157-158, item 258; Shamela 3580 page 95-96 | 16:11, 16:12, 16:13, 16:65, 16:67, 16:69, 16:79 | yes |
| burhan-nahl-revelation-replies | pp. 158-159, item 260; Shamela 3580 page 96-97 | 16:24, 16:30 | yes |
| burhan-nahl-dwellings-praise-blame | p. 159, item 261; Shamela 3580 page 97 | 16:29, 16:30 | no |
| burhan-nahl-deeds-earned | p. 159, item 262; Shamela 3580 page 97 | 16:34, 39:48, 39:51, 45:33 | yes |
| burhan-nahl-after-insertion | pp. 161-162, item 267 m; Shamela 3580 page 99-100 | 16:65, 16:70, 22:5, 29:63 | yes |
| burhan-nahl-repeated-inna | pp. 162-163, item 270; Shamela 3580 page 100-101 | 16:110, 16:119 | no |
| burhan-isra-good-reward | pp. 163-164, item 272; Shamela 3580 page 101-102 | 17:9, 18:2 | yes |
| burhan-isra-blame-endings | p. 164, item 273; Shamela 3580 page 102 | 17:22, 17:29, 17:39 | yes |
| burhan-isra-resurrection-objection | p. 165, item 275; Shamela 3580 page 103 | 17:49, 17:98 | no |
| burhan-isra-recompense-hell | pp. 165-166, item 276; Shamela 3580 page 103-104 | 17:98, 18:106 | yes |
| burhan-isra-believe-seek-forgiveness | pp. 166-167, item 279; Shamela 3580 page 104-105 | 17:94, 18:55 | yes |
| burhan-isra-witness-order | p. 167, item 280; Shamela 3580 page 105 | 13:43, 17:96, 29:52 | yes |
| burhan-isra-creator-able | pp. 167-168, item 281; Shamela 3580 page 105-106 | 17:99, 36:81, 46:33 | yes |
| burhan-isra-moses-pharaoh-response | p. 168, item 282; Shamela 3580 page 106 | 17:101, 17:102 | yes |
| burhan-kahf-fish-course | p. 170, item 286; Shamela 3580 page 108 | 18:61, 18:63 | yes |
| burhan-kahf-intention-agents | pp. 170-171, item 289; Shamela 3580 page 108-109 | 18:79, 18:81, 18:82 | yes |
| burhan-kahf-patience-verb | p. 171; Shamela 3580 page 109 | 18:78, 18:82 | yes |
| burhan-maryam-tyrant-endings | pp. 171-172, item 291; Shamela 3580 page 109-110 | 19:14, 19:32 | yes |
| burhan-maryam-peace-definiteness | p. 172, item 292; Shamela 3580 page 110 | 19:15, 19:33 | yes |

## Corroborations

No existing ranges, differences, status, or sources were modified. The diff column below describes the unchanged existing entry; the corroboration file supplies only the new source locator.

| Entry id | Locator | Members | Existing diff yes/no |
| --- | --- | --- | --- |
| durra-hud-losers | pp. 143-144, item 206; Shamela 3580 page 81-82 | 11:22, 16:109 | yes |
| durra-hud-worldly-curse | p. 145, item 213; Shamela 3580 page 83 | 11:60, 11:99 | yes |
| durra-hud-doubt-address | pp. 146-153, items 215, 244; Shamela 3580 page 84-91 | 11:62, 14:9 | yes |
| durra-hud-seized-by-cry | p. 146, item 216; Shamela 3580 page 84 | 11:67, 11:94 | yes |
| durra-hud-destroying-towns | p. 147, item 219; Shamela 3580 page 85 | 11:117, 28:59 | yes |
| durra-hud-night-departure | pp. 147-156, items 220, 255; Shamela 3580 page 85-94 | 11:81, 15:65 | yes |
| durra-yusuf-maturity | p. 148, item 223; Shamela 3580 page 86 | 12:22, 28:14 | yes |
| durra-rad-reflection-understanding | p. 151, item 234; Shamela 3580 page 89 | 13:3, 13:4 | yes |
| durra-ibrahim-rain-for-you | p. 154, item 247; Shamela 3580 page 92 | 14:32, 27:60 | yes |
| durra-hijr-curse-possession | p. 155, item 252; Shamela 3580 page 93 | 15:35, 38:78 | yes |
| durra-nahl-ships-order | p. 158, item 259; Shamela 3580 page 96 | 16:14, 35:12 | yes |
| durra-nahl-enjoyment-warning | p. 160, item 266; Shamela 3580 page 98 | 16:55, 29:66, 30:34 | yes |
| durra-nahl-accountability | pp. 160-161, item 267; Shamela 3580 page 98-99 | 16:61, 35:45 | yes |
| durra-nahl-cattle-pronoun | p. 162, item 268; Shamela 3580 page 100 | 16:66, 23:21 | yes |
| durra-nahl-denying-favor | p. 162, item 269; Shamela 3580 page 100 | 16:72, 29:67 | yes |
| nahl-naml-grief | p. 163, item 271; Shamela 3580 page 101 | 16:127, 27:70 | no |
| durra-bani-israil-varied-examples | pp. 164-165, item 274; Shamela 3580 page 102-103 | 17:41, 17:89, 18:54 | yes |
| durra-saba-invoke-besides-him | p. 166, item 277; Shamela 3580 page 104 | 17:56, 34:22 | yes |
| durra-kahf-returned-to-lord | p. 169, item 284; Shamela 3580 page 107 | 18:36, 41:50 | yes |
| durra-kahf-turning-away | pp. 169-170, item 285; Shamela 3580 page 107-108 | 18:57, 32:22 | yes |
| durra-kahf-grave-deed | p. 170, item 287; Shamela 3580 page 108 | 18:71, 18:74 | yes |
| durra-kahf-did-i-not-tell | p. 170, item 288; Shamela 3580 page 108 | 18:72, 18:75 | yes |

## Complete discussion inventory

| Item | Locator | Disposition | Entry or explanation |
| --- | --- | --- | --- |
| 204 | p. 143, item 204; Shamela 3580 page 81 | added | burhan-hud-response-address |
| 205 | p. 143, item 205; Shamela 3580 page 81 | skipped | Bare backward reference; no second Quran place is identified in this item. |
| 206 | pp. 143-144, item 206; Shamela 3580 page 81-82 | corroboration | durra-hud-losers |
| 207 | p. 144, item 207; Shamela 3580 page 82 | skipped | Backward reference concerning Noah and the chiefs, with no second surah identified; the transmitted quotation also attributes fa to a phrase lacking it in Hafs. |
| 208 | p. 144, item 208; Shamela 3580 page 82 | added | burhan-hud-mercy-provision-order |
| 209 | p. 144, item 209; Shamela 3580 page 82 | added | burhan-hud-payment |
| 210 | p. 145, item 210; Shamela 3580 page 83 | added | burhan-hud-angel-address |
| 211 | p. 145, item 211; Shamela 3580 page 83 | added | burhan-hud-harm-inflection |
| 212 | p. 145, item 212; Shamela 3580 page 83 | added | burhan-hud-command-conjunction |
| 213 | p. 145, item 213; Shamela 3580 page 83 | corroboration | durra-hud-worldly-curse |
| 214 | p. 146, item 214; Shamela 3580 page 84 | added | burhan-hud-verse-endings |
| 215 | p. 146, item 215; Shamela 3580 page 84 | corroboration | durra-hud-doubt-address |
| 216 | p. 146, item 216; Shamela 3580 page 84 | corroboration | durra-hud-seized-by-cry |
| 217 | p. 146, item 217; Shamela 3580 page 84 | added | burhan-hud-dwellings |
| 218 | p. 147, item 218; Shamela 3580 page 85 | skipped | General grammatical explanation of the declension of Thamud; no specific comparison verses are identified. |
| 219 | p. 147, item 219; Shamela 3580 page 85 | corroboration | durra-hud-destroying-towns |
| 220 | pp. 147-148, item 220; Shamela 3580 page 85-86 | corroboration | durra-hud-night-departure |
| 221 | p. 148, item 221; Shamela 3580 page 86 | skipped | Single-verse explanation of 12:6, explicitly described as unique. |
| 222 | p. 148, item 222; Shamela 3580 page 86 | added | burhan-yusuf-beautiful-patience |
| 223 | p. 148, item 223; Shamela 3580 page 86 | corroboration | durra-yusuf-maturity |
| 224 | p. 148, item 224; Shamela 3580 page 86 | added | burhan-yusuf-refuge |
| 225 | p. 148, item 225; Shamela 3580 page 86 | added | burhan-yusuf-women-exclamation |
| 226 | p. 149, item 226; Shamela 3580 page 87 | added | burhan-yusuf-benefactors |
| 227 | p. 149, item 227; Shamela 3580 page 87 | added | burhan-yusuf-prison-companions |
| 228 | p. 149, item 228; Shamela 3580 page 87 | added | burhan-yusuf-repeated-hope |
| 229 | pp. 149-150, item 229; Shamela 3580 page 87-88 | added | burhan-yusuf-oaths |
| 230 | p. 150, item 230; Shamela 3580 page 88 | added | burhan-yusuf-messengers-before |
| unnumbered | p. 150; Shamela 3580 page 88 | added | burhan-yusuf-travel-conjunction |
| 232 | p. 150, item 232; Shamela 3580 page 88 | added | burhan-yusuf-abode-hereafter |
| 233 | p. 151, item 233; Shamela 3580 page 89 | added | burhan-rad-appointed-course |
| 234 | p. 151, item 234; Shamela 3580 page 89 | corroboration | durra-rad-reflection-understanding |
| 235 | p. 151, item 235; Shamela 3580 page 89 | added | burhan-rad-requested-sign |
| 236 | p. 152, item 236; Shamela 3580 page 90 | added | burhan-rad-prostration-relatives |
| 237 | p. 152, item 237; Shamela 3580 page 90 | skipped | Bare backward reference to benefit/harm wording; the item does not specify another place. |
| 238 | p. 152, item 238; Shamela 3580 page 90 | skipped | Explains repetition within the single ayah 13:17; the schema requires at least two distinct ayah members. |
| 239 | pp. 152-153, item 239; Shamela 3580 page 90-91 | added | burhan-rad-ransom |
| 240 | p. 153, item 240; Shamela 3580 page 91 | added | burhan-rad-joining-command |
| 241 | p. 153, item 241; Shamela 3580 page 91 | added | burhan-rad-earlier-messengers |
| 242 | p. 153, item 242; Shamela 3580 page 91 | added | burhan-rad-conditional-spelling |
| 243 | p. 153, item 243; Shamela 3580 page 91 | skipped | Bare backward reference to wa-yudhabbihuna, with no comparison verse identified here. |
| 244 | p. 153, item 244; Shamela 3580 page 91 | back-reference covered | 215 (same pair; durra-hud-doubt-address) |
| 245 | p. 154, item 245; Shamela 3580 page 92 | added | burhan-ibrahim-reliance |
| 246 | p. 154, item 246; Shamela 3580 page 92 | added | burhan-ibrahim-earnings-order |
| 247 | p. 154, item 247; Shamela 3580 page 92 | corroboration | durra-ibrahim-rain-for-you |
| 249 | p. 154, item 249; Shamela 3580 page 92 | skipped | Contrasts lawma with unspecified lawla occurrences; no unique second Quran place can be pinned from the text. |
| 250 | pp. 154-155, item 250; Shamela 3580 page 92-93 | added | burhan-hijr-creation-announcement |
| 251 | p. 155, item 251; Shamela 3580 page 93 | added | burhan-hijr-angels-prostration |
| 252 | p. 155, item 252; Shamela 3580 page 93 | corroboration | durra-hijr-curse-possession |
| 253 | p. 155, item 253; Shamela 3580 page 93 | added | burhan-hijr-brotherhood |
| 254 | p. 156, item 254; Shamela 3580 page 94 | added | burhan-hijr-abraham-guests |
| 255 | p. 156, item 255; Shamela 3580 page 94 | back-reference covered | 220 (same pair; durra-hud-night-departure) |
| 256 | p. 156, item 256; Shamela 3580 page 94 | added | burhan-hijr-rain-target |
| 257 | pp. 156-157, item 257; Shamela 3580 page 94-95 | added | burhan-hijr-signs-number |
| 258 | pp. 157-158, item 258; Shamela 3580 page 95-96 | added | burhan-nahl-seven-signs |
| 259 | p. 158, item 259; Shamela 3580 page 96 | corroboration | durra-nahl-ships-order |
| 260 | pp. 158-159, item 260; Shamela 3580 page 96-97 | added | burhan-nahl-revelation-replies |
| 261 | p. 159, item 261; Shamela 3580 page 97 | added | burhan-nahl-dwellings-praise-blame |
| 262 | p. 159, item 262; Shamela 3580 page 97 | added | burhan-nahl-deeds-earned |
| 263 | p. 160, item 263; Shamela 3580 page 98 | skipped | Bare backward reference to the divine-will objection; no second place identified in this item. |
| 264 | p. 160, item 264; Shamela 3580 page 98 | back-reference covered | 236 (same prostration comparison) |
| 265 | p. 160, item 265; Shamela 3580 page 98 | back-reference covered | 236 (same prostration comparison) |
| 266 | p. 160, item 266; Shamela 3580 page 98 | corroboration | durra-nahl-enjoyment-warning |
| 267 | pp. 160-161, item 267; Shamela 3580 page 98-99 | corroboration | durra-nahl-accountability |
| 267 m | pp. 161-162, item 267 m; Shamela 3580 page 99-100 | added | burhan-nahl-after-insertion |
| 268 | p. 162, item 268; Shamela 3580 page 100 | corroboration | durra-nahl-cattle-pronoun |
| 269 | p. 162, item 269; Shamela 3580 page 100 | corroboration | durra-nahl-denying-favor |
| 270 | pp. 162-163, item 270; Shamela 3580 page 100-101 | added | burhan-nahl-repeated-inna |
| 271 | p. 163, item 271; Shamela 3580 page 101 | corroboration | nahl-naml-grief |
| 272 | pp. 163-164, item 272; Shamela 3580 page 101-102 | added | burhan-isra-good-reward |
| 273 | p. 164, item 273; Shamela 3580 page 102 | added | burhan-isra-blame-endings |
| 274 | pp. 164-165, item 274; Shamela 3580 page 102-103 | corroboration | durra-bani-israil-varied-examples |
| 275 | p. 165, item 275; Shamela 3580 page 103 | added | burhan-isra-resurrection-objection |
| 276 | pp. 165-166, item 276; Shamela 3580 page 103-104 | added | burhan-isra-recompense-hell |
| 277 | p. 166, item 277; Shamela 3580 page 104 | corroboration | durra-saba-invoke-besides-him |
| 278 | p. 166, item 278; Shamela 3580 page 104 | skipped | The contrast is araytaka versus unspecified arayta; many arayta verses fit. The two Anam araytakum examples explain emphatic address, but do not identify the unaugmented comparison place. |
| 279 | pp. 166-167, item 279; Shamela 3580 page 104-105 | added | burhan-isra-believe-seek-forgiveness |
| 280 | p. 167, item 280; Shamela 3580 page 105 | added | burhan-isra-witness-order |
| 281 | pp. 167-168, item 281; Shamela 3580 page 105-106 | added | burhan-isra-creator-able |
| 282 | p. 168, item 282; Shamela 3580 page 106 | added | burhan-isra-moses-pharaoh-response |
| 283 | pp. 168-169, item 283; Shamela 3580 page 106-107 | skipped | The comparison concerns three clauses of 18:22, not two ayahs. Other verses are grammatical evidence for waw, not a near-identical passage group. |
| 284 | p. 169, item 284; Shamela 3580 page 107 | corroboration | durra-kahf-returned-to-lord |
| 285 | pp. 169-170, item 285; Shamela 3580 page 107-108 | corroboration | durra-kahf-turning-away |
| 286 | p. 170, item 286; Shamela 3580 page 108 | added | burhan-kahf-fish-course |
| 287 | p. 170, item 287; Shamela 3580 page 108 | corroboration | durra-kahf-grave-deed |
| 288 | p. 170, item 288; Shamela 3580 page 108 | corroboration | durra-kahf-did-i-not-tell |
| 289 | pp. 170-171, item 289; Shamela 3580 page 108-109 | added | burhan-kahf-intention-agents |
| unnumbered | p. 171; Shamela 3580 page 109 | added | burhan-kahf-patience-verb |
| 290 | p. 171, item 290; Shamela 3580 page 109 | skipped | Compares two verb forms within the single ayah 18:97; the schema requires two distinct ayahs. Reading-variant discussion adds no second place. |
| 291 | pp. 171-172, item 291; Shamela 3580 page 109-110 | added | burhan-maryam-tyrant-endings |
| 292 | p. 172, item 292; Shamela 3580 page 110 | added | burhan-maryam-peace-definiteness |

## Judgement calls

- Numbering: the travel discussion on p. 150 is unnumbered between 230 and 232; its locator does not invent item 231. No item 248 appears. The patience-verb discussion on p. 171 follows item 289 without a number. The isolated 63, 49, 28 and 74 embedded after quotations are verse references, not additional item headings. Supplement 267 m is retained as printed.
- Item 246: part of its explanation appears before its heading, following item 245 on the same page. Both subjects are distinguishable and are recorded separately.
- One entry per item: item 214 includes both pairs of verse endings; supplementary 267 m includes both min-insertion pairs. The unnumbered patience-verb paragraph has different places from item 289 and therefore has its own entry.
- Scope of generic comparisons: item 209’s quoted continuation in ajri uniquely identifies 11:51. Item 217’s singular dwelling with the earthquake identifies 7:78, 7:91 and 29:37, producing a five-member group rather than duplicating the four-member Durra group. Item 242 identifies the three conditional nurrika/nurinaka passages by their shared wording, with joined versus separate spelling represented in actual app cells.
- Item 233 explicitly extends the celestial-course comparison to 36:38. Its submission-to-God examples explain the preposition and are not comparison members. Item 257 explicitly adds 29:44, so its three-member group differs from the existing Durra pair. Item 258’s own count and wording identify all seven sign endings in Nahl.
- Item 262: the author’s generic kasabu counterparts resolve to 39:48 and both occurrences in 39:51. The ma amilat and atom-weight verses explain word choice and are not included as additional members.
- Explanatory quotations are distinguished from compared places: 46:15 in item 223 explains maturity; 23:35 in item 270 illustrates syntactic resumption; the restoration of Hud clauses in item 254 is explicitly the comparison and therefore includes both 11:69 and 11:70. Item 280 compares the three bayni wa-baynakum passages; 48:28 and the nasiran/hasiban examples only demonstrate the predicate construction.
- Text problems: item 204’s quote is normalized against the actual Hafs spelling/cells. Supplement 267 m’s prose says min is omitted from Nahl although its supplied quotation contains it; the verse cells confirm omission. The unnumbered p. 171 patience paragraph reverses the quotations, but its full-form/short-form explanation and the word table uniquely establish 18:78 versus 18:82. Item 262 quotes the Nahl opening while saying the same in Jathiyah; 45:33 has wa-bada lahum, and its actual cells are used.
- Repeated identical phrases have no diff unless the author names differing words. Attached particles occupy the complete word cell. The ya sah ibay al-sijn address uses two app cells, including the multi-token opening. No source wording, database, or raw HTML is added to the repository.

## Validation

Pending final validator and pytest results.

## Independent check

All 52 new entries were checked against the cited Arabic page and the QUL word cells. The ayah sets, ranges, diff cells, source reference, ownership file, and printed/Shamela pagination are correct except for the locator correction recorded below. No new entry duplicates the exact ayah set of a pre-change entry, and every pre-change entry object remains byte-for-byte unchanged within its JSON array.

| Entry | Result |
| --- | --- |
| burhan-hud-response-address | OK |
| burhan-hud-mercy-provision-order | OK |
| burhan-hud-payment | OK |
| burhan-hud-angel-address | OK |
| burhan-hud-harm-inflection | OK |
| burhan-hud-command-conjunction | OK |
| burhan-hud-verse-endings | OK |
| burhan-hud-dwellings | OK |
| burhan-yusuf-beautiful-patience | OK |
| burhan-yusuf-refuge | OK |
| burhan-yusuf-women-exclamation | OK |
| burhan-yusuf-benefactors | OK |
| burhan-yusuf-prison-companions | OK |
| burhan-yusuf-repeated-hope | OK |
| burhan-yusuf-oaths | OK |
| burhan-yusuf-messengers-before | OK |
| burhan-yusuf-travel-conjunction | OK |
| burhan-yusuf-abode-hereafter | OK |
| burhan-rad-appointed-course | OK |
| burhan-rad-requested-sign | OK |
| burhan-rad-prostration-relatives | Changed locator and all three diff-evidence locators to include the explicit back-references at items 264 and 265: `pp. 152-160, items 236, 264, 265; Shamela 3580 page 90-98`. Members and diffs were already correct. |
| burhan-rad-ransom | OK |
| burhan-rad-joining-command | OK |
| burhan-rad-earlier-messengers | OK |
| burhan-rad-conditional-spelling | OK |
| burhan-ibrahim-reliance | OK |
| burhan-ibrahim-earnings-order | OK |
| burhan-hijr-creation-announcement | OK |
| burhan-hijr-angels-prostration | OK |
| burhan-hijr-brotherhood | OK |
| burhan-hijr-abraham-guests | OK |
| burhan-hijr-rain-target | OK |
| burhan-hijr-signs-number | OK |
| burhan-nahl-seven-signs | OK |
| burhan-nahl-revelation-replies | OK |
| burhan-nahl-dwellings-praise-blame | OK |
| burhan-nahl-deeds-earned | OK |
| burhan-nahl-after-insertion | OK |
| burhan-nahl-repeated-inna | OK |
| burhan-isra-good-reward | OK |
| burhan-isra-blame-endings | OK |
| burhan-isra-resurrection-objection | OK |
| burhan-isra-recompense-hell | OK |
| burhan-isra-believe-seek-forgiveness | OK |
| burhan-isra-witness-order | OK |
| burhan-isra-creator-able | OK |
| burhan-isra-moses-pharaoh-response | OK |
| burhan-kahf-fish-course | OK |
| burhan-kahf-intention-agents | OK |
| burhan-kahf-patience-verb | OK |
| burhan-maryam-tyrant-endings | OK |
| burhan-maryam-peace-definiteness | OK |

### Corroboration check

All 22 originally claimed corroborations have the exact ayah set compared by the Burhan discussion and the correct locator; none was removed. Two numbered back-references had been misclassified as skips and were added to `corr-b4.json` after checking their full earlier discussions:

- `durra-araf-afterlife-emphasis`: items 127 and 205 compare exactly 7:45 and 11:19; locator `pp. 119-143, items 127, 205; Shamela 3580 page 57-81`.
- `durra-anam-if-allah-willed`: items 114 and 263 compare exactly 6:148 and 16:35; locator `pp. 114-160, items 114, 263; Shamela 3580 page 52-98`.

The final corroboration file therefore has 24 existing-entry records, covering 26 discussion units in the assigned page range. Items 264 and 265 remain covered by the new item-236 prostration family and are now included in that entry's locator.

### Missed items and final counts

No omitted numbered or unnumbered discussion required another new dataset entry. The only missed eligible items were the two corroborations above. The final disposition of the 90 discussion units is 52 new entries, 26 corroborating units, 2 later back-references covered by the item-236 entry, and 10 conservative skips. The 52 new entries comprise 33 pairs and 19 families, 135 member records, and 39 entries with source-backed diffs. The repository has 347 entries after these additions.

Validation passed against `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` (`Validated 347 entries against private word table`). The complete test suite passed (`28 passed`); the allowed temporary pytest hook only redirected the sibling-checkout word-database constant to that path and was removed afterward. The three extractor helper scripts were also removed, leaving only the 15 intended tracked JSON files modified, with additions after unchanged pre-change arrays.

---

## Burhan al-Karmani — b5 — 2026-12-11

Reviewed Shamela 3580 page IDs 111–138 inclusive, printed pages 173–200, from the supplied local author text. Edition: تحقيق عبد القادر أحمد عطا، مراجعة وتعليق أحمد عبد التواب عوض، دار الفضيلة. The two Maryam items before the Taha heading on page 111 are included. No source book text, raw HTML, or word database is copied into the dataset repository.

## Counts

- **93 numbered items found:** 293–385. Item 308 is printed/scraped as 208 on page 116; isolated 33 and 14 before continuation prose are ayah references, not extra numbered items.
- **42 new verified entries**, representing 45 eligible items after three consolidations; **136 member records**, in 14 data files. 32 entries have book-sourced diffs.
- **29 corroboration records**, representing 34 items, in `corr-b5.json`. One record per existing entry; repeated corroborations are combined in its locator.
- **14 whole-item skips**, all listed below. Item 349 also has an unresolved general backward pointer, separately listed as a partial omission.
- Accounting: 45 items added/consolidated + 34 corroborating items + 14 skips = 93.
- All **295 pre-existing entries remain unchanged** as complete JSON objects. Final working-copy total: 337 entries. No exact ayah-set duplicate of a pre-existing entry was added.

## Every skip

| Item | Locator | Reason |
| --- | --- | --- |
| 299 | p. 175, item 299; Shamela 3580 page 113 | The Taha quotation only says “to Pharaoh”; both 20:24 and 20:43 fit. The item does not settle which commission is intended, so its group is not added. |
| 311 | p. 179, item 311; Shamela 3580 page 117 | The quotation uses the waw form of rescue but the prose says it has fa. Anbiya 21:71 has the former, while 21:76 has the latter; the backward reference does not resolve this inconsistency. |
| 315 | p. 180, item 315; Shamela 3580 page 118 | Both principal expressions are in 22:2, so they cannot make two ayah members. The abbreviated ship example does not identify a unique second place (16:14 and 35:12 both fit). |
| 338 | p. 187, item 338; Shamela 3580 page 125 | Single-verse remark about 24:30; the author expressly says it has no counterpart. |
| 340 | p. 187, item 340; Shamela 3580 page 125 | Explains the added address in 24:55 without naming another place. Both 5:9 and 48:29 contain related promises, and the abbreviated wording does not settle a second member. |
| 344 | p. 189, item 344; Shamela 3580 page 127 | Explains the order in 25:3 and points backward without identifying the contrasting place. Multiple benefit/harm formulas elsewhere could be intended. |
| 345 | p. 189, item 345; Shamela 3580 page 127 | Explains the order in 25:55 using its context and an unspecified backward reference. No second compared place is identified in this range. |
| 361 | p. 193, item 361; Shamela 3580 page 131 | Only “and sent down for you” and an unspecified backward reference are given. The counterpart is not identified in this range. |
| 373 | p. 197, item 373; Shamela 3580 page 135 | Both repeated expressions occur inside 28:82; this supplies only one ayah, not the required two members. |
| 376 | p. 198, item 376; Shamela 3580 page 136 | Explains the order of punishment and mercy in 29:21 but supplies no identifiable counterpart. The exact mercy formula occurs only here; several punishment/forgiveness formulas differ elsewhere. |
| 379 | p. 199, item 379; Shamela 3580 page 137 | The item gives only an interrogative fragment and a backward reference to Araf. It does not settle the intended set of question ayahs; no group is reconstructed from that pointer. |
| 381 | p. 200, item 381; Shamela 3580 page 138 | A grammatical explanation connecting 29:36 to 29:14, without a comparison of similar Quran passages. |
| 382 | p. 200, item 382; Shamela 3580 page 138 | The witness formula in 29:52 is compared only through a backward reference. Both 13:43 and 17:96 have the alternate order, and this item does not select or enumerate them. |
| 384 | p. 200, item 384; Shamela 3580 page 138 | The Rum reference to “after its death” fits 30:19, 30:24, and 30:50. The text does not select one or explicitly enumerate all, so the complete proposed group cannot be pinned with confidence. |
| 349 (partial pointer only) | p. 189, item 349; Shamela 3580 page 127 | The general pointer to the Moses/Pharaoh material in Araf supplies no quoted phrase or bounded set of verses. Its two specific Anam comparisons are retained; this general pointer is not expanded into guessed members. |

## Added entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `burhan-taha-moses-fire` | pp. 173-174, item 295; Shamela 3580 page 111-112 | 20:10, 27:7, 28:29 | yes |
| `burhan-taha-arrival-at-fire` | pp. 174-191, items 296, 355; Shamela 3580 page 112-129 | 20:11, 27:8, 28:30 | yes |
| `burhan-taha-returned-to-mother` | p. 174, item 297; Shamela 3580 page 112 | 20:40, 28:13 | yes |
| `burhan-taha-paths` | p. 175, item 298; Shamela 3580 page 113 | 20:53, 43:10 | yes |
| `burhan-taha-tongue` | p. 175, item 300; Shamela 3580 page 113 | 20:27, 26:13, 28:34 | yes |
| `burhan-taha-fear-of-killing` | p. 176, item 301; Shamela 3580 page 114 | 26:14, 28:33 | no |
| `burhan-taha-aaron-helper` | p. 176, item 302; Shamela 3580 page 114 | 20:29, 20:30, 26:13, 28:34 | yes |
| `burhan-taha-two-messengers` | p. 176, item 303; Shamela 3580 page 114 | 20:47, 26:16 | yes |
| `burhan-anbiya-messengers-before` | p. 177, item 306; Shamela 3580 page 115 | 21:7, 21:25, 25:20 | yes |
| `burhan-anbiya-return-after-death` | p. 177, item 307; Shamela 3580 page 115 | 21:35, 29:57 | yes |
| `burhan-anbiya-community-divided` | p. 179, item 313; Shamela 3580 page 117 | 21:92, 21:93, 23:52, 23:53 | yes |
| `burhan-hajj-disputing-without-knowledge` | p. 180, item 316; Shamela 3580 page 118 | 22:8, 31:20 | no |
| `burhan-hajj-hands-sent-before` | p. 180, item 318; Shamela 3580 page 118 | 3:182, 8:51, 22:10 | yes |
| `burhan-hajj-religious-groups` | pp. 180-181, item 319; Shamela 3580 page 118-119 | 2:62, 22:17 | yes |
| `burhan-hajj-prostration` | p. 181, item 320; Shamela 3580 page 119 | 13:15, 22:18 | no |
| `burhan-hajj-gardens-repeated` | p. 181, item 323; Shamela 3580 page 119 | 22:14, 22:23 | no |
| `burhan-hajj-house-worshippers` | p. 182, item 324; Shamela 3580 page 120 | 2:125, 22:26 | yes |
| `burhan-hajj-eat-and-feed` | p. 182, item 325; Shamela 3580 page 120 | 22:28, 22:36 | no |
| `burhan-hajj-emphatic-pronouns` | pp. 182-183, item 327; Shamela 3580 page 120-121 | 22:62, 22:64, 31:26, 31:30 | yes |
| `burhan-muminun-fruit-and-eating` | p. 183, item 328; Shamela 3580 page 121 | 23:19, 23:21, 43:73 | yes |
| `burhan-muminun-angels-divine-name` | p. 184, item 330; Shamela 3580 page 122 | 23:24, 41:14 | yes |
| `burhan-muminun-deeds-knowing-seeing` | p. 184, item 331; Shamela 3580 page 122 | 23:51, 34:11 | yes |
| `burhan-muminun-signs-recited` | p. 185, item 335; Shamela 3580 page 123 | 23:66, 23:105 | no |
| `burhan-nur-revealed-signs` | p. 187, item 339; Shamela 3580 page 125 | 24:34, 24:46 | yes |
| `burhan-furqan-blessed-refrain` | p. 188, item 342; Shamela 3580 page 126 | 23:14, 25:1, 25:10, 25:61, 40:64, 67:1 | no |
| `burhan-furqan-creation-and-throne` | p. 189, item 347; Shamela 3580 page 127 | 25:59, 32:4 | yes |
| `burhan-shuara-denial-and-seeing` | p. 189, item 349; Shamela 3580 page 127 | 6:5, 6:6, 26:6, 26:7 | no |
| `burhan-shuara-repeated-sign` | pp. 189-190, item 350; Shamela 3580 page 127-128 | 26:8, 26:67, 26:103, 26:121, 26:139, 26:158, 26:174, 26:190 | no |
| `burhan-shuara-messengers-refrain` | p. 190, item 351; Shamela 3580 page 128 | 26:106, 26:107, 26:108, 26:109, 26:110, 26:124, 26:125, 26:126, 26:127, 26:131, 26:142, 26:143, 26:144, 26:145, 26:150, 26:161, 26:162, 26:163, 26:164, 26:177, 26:178, 26:179, 26:180 | no |
| `burhan-shuara-divine-actions-emphasis` | p. 190, item 353; Shamela 3580 page 128 | 26:78, 26:79, 26:80, 26:81 | yes |
| `burhan-naml-staff-and-reassurance` | pp. 191-192, items 356, 357; Shamela 3580 page 129-130 | 27:10, 28:31 | yes |
| `burhan-naml-hand-and-commission` | p. 192, items 358, 359; Shamela 3580 page 130 | 27:12, 28:32 | yes |
| `burhan-naml-saved-believers` | pp. 192-193, item 360; Shamela 3580 page 130-131 | 27:53, 41:18 | yes |
| `burhan-naml-trumpet-response` | p. 193, item 363; Shamela 3580 page 131 | 27:87, 39:68 | yes |
| `burhan-qasas-righteous-patient` | p. 195, item 366; Shamela 3580 page 133 | 28:27, 37:102 | yes |
| `burhan-qasas-lord-knows` | p. 195, item 367; Shamela 3580 page 133 | 28:37, 28:85 | yes |
| `burhan-qasas-pharaoh-ascent` | p. 195, item 368; Shamela 3580 page 133 | 28:38, 40:36, 40:37 | yes |
| `burhan-qasas-pharaoh-liar` | p. 196, item 369; Shamela 3580 page 134 | 28:38, 40:37 | yes |
| `burhan-ankabut-parents-counsel` | pp. 197-198, item 374; Shamela 3580 page 135-136 | 29:8, 31:14, 46:15 | yes |
| `burhan-ankabut-parents-pressure` | p. 198, item 375; Shamela 3580 page 136 | 29:8, 31:15 | yes |
| `burhan-ankabut-cannot-escape` | pp. 198-199, item 377; Shamela 3580 page 136-137 | 29:22, 39:51, 42:31 | yes |
| `burhan-ankabut-provision-expanded` | p. 200, item 383; Shamela 3580 page 138 | 13:26, 28:82, 29:62, 42:12 | yes |

## Corroborations

| Existing entry id | Burhan locator | Members |
| --- | --- | --- |
| `durra-maryam-differing-factions` | p. 173, item 293; Shamela 3580 page 111 | 19:37, 43:65 |
| `durra-maryam-repentance-deed` | pp. 173-189, items 294, 346; Shamela 3580 page 111-127 | 19:60, 25:70 |
| `durra-taha-former-generations` | p. 176, item 304; Shamela 3580 page 114 | 20:128, 32:26 |
| `durra-shuara-new-reminder` | pp. 176-189, items 305, 348; Shamela 3580 page 114-127 | 21:2, 26:5 |
| `durra-anbiya-mocking-the-prophet` | p. 178, item 308; Shamela 3580 page 116 | 21:36, 25:41 |
| `durra-anbiya-fathers-worship` | p. 178, item 309; Shamela 3580 page 116 | 21:53, 26:74 |
| `durra-anbiya-abraham-plot` | pp. 178-179, item 310; Shamela 3580 page 116-117 | 21:70, 37:98 |
| `durra-anbiya-job-mercy` | p. 179, item 312; Shamela 3580 page 117 | 21:84, 38:43 |
| `durra-anbiya-mary-breath` | pp. 179-180, item 314; Shamela 3580 page 117-118 | 21:91, 66:12 |
| `durra-nahl-old-age` | p. 180, item 317; Shamela 3580 page 118 | 16:70, 22:5 |
| `durra-hajj-escape-distress` | p. 181, items 321, 322; Shamela 3580 page 119 | 22:22, 32:20 |
| `durra-hajj-towns-destroyed-respite` | p. 182, item 326; Shamela 3580 page 120 | 22:45, 22:48 |
| `durra-muminun-chiefs-word-order` | pp. 183-184, item 329; Shamela 3580 page 121-122 | 23:24, 23:33 |
| `durra-muminun-away-with-people` | p. 184, item 332; Shamela 3580 page 122 | 23:41, 23:44 |
| `durra-muminun-promised-word-order` | pp. 184-185, item 333; Shamela 3580 page 122-123 | 23:83, 27:68 |
| `durra-muminun-confession-endings` | p. 185, item 334; Shamela 3580 page 123 | 23:85, 23:87, 23:89 |
| `durra-nur-favor-endings` | pp. 186-187, items 336, 337; Shamela 3580 page 124-125 | 24:10, 24:20 |
| `durra-nur-clarifying-signs` | pp. 187-188, item 341; Shamela 3580 page 125-126 | 24:18, 24:58, 24:59, 24:61 |
| `durra-yasin-gods-besides-allah` | pp. 188-189, item 343; Shamela 3580 page 126-127 | 19:81, 25:3, 36:74 |
| `durra-shuara-what-you-worship` | p. 190, item 352; Shamela 3580 page 128 | 26:70, 37:85 |
| `durra-shuara-human-messenger` | pp. 190-191, item 354; Shamela 3580 page 128-129 | 26:154, 26:186 |
| `durra-naml-god-beside-allah` | p. 193, item 362; Shamela 3580 page 131 | 27:60, 27:61, 27:62, 27:63, 27:64 |
| `durra-yusuf-maturity` | p. 194, item 364; Shamela 3580 page 132 | 12:22, 28:14 |
| `durra-yasin-farthest-city` | p. 194, item 365; Shamela 3580 page 132 | 28:20, 36:20 |
| `durra-qasas-worldly-enjoyment` | p. 196, items 370, 371; Shamela 3580 page 134 | 28:60, 42:36 |
| `durra-qasas-perpetual-night-day` | pp. 196-197, item 372; Shamela 3580 page 134-135 | 28:71, 28:72 |
| `durra-ankabut-signs-for-believers` | p. 199, item 378; Shamela 3580 page 137 | 29:24, 29:44 |
| `durra-ankabut-messengers-to-lot` | p. 199, item 380; Shamela 3580 page 137 | 11:77, 29:33 |
| `durra-al-imran-workers-reward` | p. 200, item 385; Shamela 3580 page 138 | 3:136, 29:58 |

## Complete item inventory

| Item | Locator | Disposition | Entry |
| --- | --- | --- | --- |
| 293 | p. 173, item 293; Shamela 3580 page 111 | corroboration | `durra-maryam-differing-factions` |
| 294 | p. 173, item 294; Shamela 3580 page 111 | corroboration | `durra-maryam-repentance-deed` |
| 295 | pp. 173-174, item 295; Shamela 3580 page 111-112 | addition / consolidation | `burhan-taha-moses-fire` |
| 296 | p. 174, item 296; Shamela 3580 page 112 | addition / consolidation | `burhan-taha-arrival-at-fire` |
| 297 | p. 174, item 297; Shamela 3580 page 112 | addition / consolidation | `burhan-taha-returned-to-mother` |
| 298 | p. 175, item 298; Shamela 3580 page 113 | addition / consolidation | `burhan-taha-paths` |
| 299 | p. 175, item 299; Shamela 3580 page 113 | skipped | — |
| 300 | p. 175, item 300; Shamela 3580 page 113 | addition / consolidation | `burhan-taha-tongue` |
| 301 | p. 176, item 301; Shamela 3580 page 114 | addition / consolidation | `burhan-taha-fear-of-killing` |
| 302 | p. 176, item 302; Shamela 3580 page 114 | addition / consolidation | `burhan-taha-aaron-helper` |
| 303 | p. 176, item 303; Shamela 3580 page 114 | addition / consolidation | `burhan-taha-two-messengers` |
| 304 | p. 176, item 304; Shamela 3580 page 114 | corroboration | `durra-taha-former-generations` |
| 305 | pp. 176-177, item 305; Shamela 3580 page 114-115 | corroboration | `durra-shuara-new-reminder` |
| 306 | p. 177, item 306; Shamela 3580 page 115 | addition / consolidation | `burhan-anbiya-messengers-before` |
| 307 | p. 177, item 307; Shamela 3580 page 115 | addition / consolidation | `burhan-anbiya-return-after-death` |
| 308 | p. 178, item 308; Shamela 3580 page 116 | corroboration | `durra-anbiya-mocking-the-prophet` |
| 309 | p. 178, item 309; Shamela 3580 page 116 | corroboration | `durra-anbiya-fathers-worship` |
| 310 | pp. 178-179, item 310; Shamela 3580 page 116-117 | corroboration | `durra-anbiya-abraham-plot` |
| 311 | p. 179, item 311; Shamela 3580 page 117 | skipped | — |
| 312 | p. 179, item 312; Shamela 3580 page 117 | corroboration | `durra-anbiya-job-mercy` |
| 313 | p. 179, item 313; Shamela 3580 page 117 | addition / consolidation | `burhan-anbiya-community-divided` |
| 314 | pp. 179-180, item 314; Shamela 3580 page 117-118 | corroboration | `durra-anbiya-mary-breath` |
| 315 | p. 180, item 315; Shamela 3580 page 118 | skipped | — |
| 316 | p. 180, item 316; Shamela 3580 page 118 | addition / consolidation | `burhan-hajj-disputing-without-knowledge` |
| 317 | p. 180, item 317; Shamela 3580 page 118 | corroboration | `durra-nahl-old-age` |
| 318 | p. 180, item 318; Shamela 3580 page 118 | addition / consolidation | `burhan-hajj-hands-sent-before` |
| 319 | pp. 180-181, item 319; Shamela 3580 page 118-119 | addition / consolidation | `burhan-hajj-religious-groups` |
| 320 | p. 181, item 320; Shamela 3580 page 119 | addition / consolidation | `burhan-hajj-prostration` |
| 321 | p. 181, item 321; Shamela 3580 page 119 | corroboration | `durra-hajj-escape-distress` |
| 322 | p. 181, item 322; Shamela 3580 page 119 | corroboration | `durra-hajj-escape-distress` |
| 323 | p. 181, item 323; Shamela 3580 page 119 | addition / consolidation | `burhan-hajj-gardens-repeated` |
| 324 | p. 182, item 324; Shamela 3580 page 120 | addition / consolidation | `burhan-hajj-house-worshippers` |
| 325 | p. 182, item 325; Shamela 3580 page 120 | addition / consolidation | `burhan-hajj-eat-and-feed` |
| 326 | p. 182, item 326; Shamela 3580 page 120 | corroboration | `durra-hajj-towns-destroyed-respite` |
| 327 | pp. 182-183, item 327; Shamela 3580 page 120-121 | addition / consolidation | `burhan-hajj-emphatic-pronouns` |
| 328 | p. 183, item 328; Shamela 3580 page 121 | addition / consolidation | `burhan-muminun-fruit-and-eating` |
| 329 | pp. 183-184, item 329; Shamela 3580 page 121-122 | corroboration | `durra-muminun-chiefs-word-order` |
| 330 | p. 184, item 330; Shamela 3580 page 122 | addition / consolidation | `burhan-muminun-angels-divine-name` |
| 331 | p. 184, item 331; Shamela 3580 page 122 | addition / consolidation | `burhan-muminun-deeds-knowing-seeing` |
| 332 | p. 184, item 332; Shamela 3580 page 122 | corroboration | `durra-muminun-away-with-people` |
| 333 | pp. 184-185, item 333; Shamela 3580 page 122-123 | corroboration | `durra-muminun-promised-word-order` |
| 334 | p. 185, item 334; Shamela 3580 page 123 | corroboration | `durra-muminun-confession-endings` |
| 335 | p. 185, item 335; Shamela 3580 page 123 | addition / consolidation | `burhan-muminun-signs-recited` |
| 336 | p. 186, item 336; Shamela 3580 page 124 | corroboration | `durra-nur-favor-endings` |
| 337 | pp. 186-187, item 337; Shamela 3580 page 124-125 | corroboration | `durra-nur-favor-endings` |
| 338 | p. 187, item 338; Shamela 3580 page 125 | skipped | — |
| 339 | p. 187, item 339; Shamela 3580 page 125 | addition / consolidation | `burhan-nur-revealed-signs` |
| 340 | p. 187, item 340; Shamela 3580 page 125 | skipped | — |
| 341 | pp. 187-188, item 341; Shamela 3580 page 125-126 | corroboration | `durra-nur-clarifying-signs` |
| 342 | p. 188, item 342; Shamela 3580 page 126 | addition / consolidation | `burhan-furqan-blessed-refrain` |
| 343 | pp. 188-189, item 343; Shamela 3580 page 126-127 | corroboration | `durra-yasin-gods-besides-allah` |
| 344 | p. 189, item 344; Shamela 3580 page 127 | skipped | — |
| 345 | p. 189, item 345; Shamela 3580 page 127 | skipped | — |
| 346 | p. 189, item 346; Shamela 3580 page 127 | corroboration | `durra-maryam-repentance-deed` |
| 347 | p. 189, item 347; Shamela 3580 page 127 | addition / consolidation | `burhan-furqan-creation-and-throne` |
| 348 | p. 189, item 348; Shamela 3580 page 127 | corroboration | `durra-shuara-new-reminder` |
| 349 | p. 189, item 349; Shamela 3580 page 127 | addition / consolidation | `burhan-shuara-denial-and-seeing` |
| 350 | pp. 189-190, item 350; Shamela 3580 page 127-128 | addition / consolidation | `burhan-shuara-repeated-sign` |
| 351 | p. 190, item 351; Shamela 3580 page 128 | addition / consolidation | `burhan-shuara-messengers-refrain` |
| 352 | p. 190, item 352; Shamela 3580 page 128 | corroboration | `durra-shuara-what-you-worship` |
| 353 | p. 190, item 353; Shamela 3580 page 128 | addition / consolidation | `burhan-shuara-divine-actions-emphasis` |
| 354 | pp. 190-191, item 354; Shamela 3580 page 128-129 | corroboration | `durra-shuara-human-messenger` |
| 355 | p. 191, item 355; Shamela 3580 page 129 | addition / consolidation | `burhan-taha-arrival-at-fire` |
| 356 | p. 191, item 356; Shamela 3580 page 129 | addition / consolidation | `burhan-naml-staff-and-reassurance` |
| 357 | pp. 191-192, item 357; Shamela 3580 page 129-130 | addition / consolidation | `burhan-naml-staff-and-reassurance` |
| 358 | p. 192, item 358; Shamela 3580 page 130 | addition / consolidation | `burhan-naml-hand-and-commission` |
| 359 | p. 192, item 359; Shamela 3580 page 130 | addition / consolidation | `burhan-naml-hand-and-commission` |
| 360 | pp. 192-193, item 360; Shamela 3580 page 130-131 | addition / consolidation | `burhan-naml-saved-believers` |
| 361 | p. 193, item 361; Shamela 3580 page 131 | skipped | — |
| 362 | p. 193, item 362; Shamela 3580 page 131 | corroboration | `durra-naml-god-beside-allah` |
| 363 | p. 193, item 363; Shamela 3580 page 131 | addition / consolidation | `burhan-naml-trumpet-response` |
| 364 | p. 194, item 364; Shamela 3580 page 132 | corroboration | `durra-yusuf-maturity` |
| 365 | p. 194, item 365; Shamela 3580 page 132 | corroboration | `durra-yasin-farthest-city` |
| 366 | p. 195, item 366; Shamela 3580 page 133 | addition / consolidation | `burhan-qasas-righteous-patient` |
| 367 | p. 195, item 367; Shamela 3580 page 133 | addition / consolidation | `burhan-qasas-lord-knows` |
| 368 | p. 195, item 368; Shamela 3580 page 133 | addition / consolidation | `burhan-qasas-pharaoh-ascent` |
| 369 | p. 196, item 369; Shamela 3580 page 134 | addition / consolidation | `burhan-qasas-pharaoh-liar` |
| 370 | p. 196, item 370; Shamela 3580 page 134 | corroboration | `durra-qasas-worldly-enjoyment` |
| 371 | p. 196, item 371; Shamela 3580 page 134 | corroboration | `durra-qasas-worldly-enjoyment` |
| 372 | pp. 196-197, item 372; Shamela 3580 page 134-135 | corroboration | `durra-qasas-perpetual-night-day` |
| 373 | p. 197, item 373; Shamela 3580 page 135 | skipped | — |
| 374 | pp. 197-198, item 374; Shamela 3580 page 135-136 | addition / consolidation | `burhan-ankabut-parents-counsel` |
| 375 | p. 198, item 375; Shamela 3580 page 136 | addition / consolidation | `burhan-ankabut-parents-pressure` |
| 376 | p. 198, item 376; Shamela 3580 page 136 | skipped | — |
| 377 | pp. 198-199, item 377; Shamela 3580 page 136-137 | addition / consolidation | `burhan-ankabut-cannot-escape` |
| 378 | p. 199, item 378; Shamela 3580 page 137 | corroboration | `durra-ankabut-signs-for-believers` |
| 379 | p. 199, item 379; Shamela 3580 page 137 | skipped | — |
| 380 | p. 199, item 380; Shamela 3580 page 137 | corroboration | `durra-ankabut-messengers-to-lot` |
| 381 | p. 200, item 381; Shamela 3580 page 138 | skipped | — |
| 382 | p. 200, item 382; Shamela 3580 page 138 | skipped | — |
| 383 | p. 200, item 383; Shamela 3580 page 138 | addition / consolidation | `burhan-ankabut-provision-expanded` |
| 384 | p. 200, item 384; Shamela 3580 page 138 | skipped | — |
| 385 | p. 200, item 385; Shamela 3580 page 138 | corroboration | `durra-al-imran-workers-reward` |

## Judgement calls

- Membership follows the author’s compared phrases. Context, grammatical illustrations, and supporting proof verses are not automatically members: for example 20:26 in item 301, 24:14/21 and the exhortative examples in items 336–337, and 12:96 in item 380 remain explanatory references.
- Item 295 compares the three fire-sighting ayahs, not the introductory question in 20:9. The added command to approach in item 357 receives a diff only where it exists. In item 356 the extra conjunction/preposition cell in 28:31 has no fabricated counterpart in 27:10.
- Items 296/355, 356/357, and 358/359 are consolidated because each pair of discussions has the same ayah members. Nonadjacent source items use the enclosing page span plus their explicit item numbers; the inventory above identifies each actual discussion’s pages.
- Item 306’s “after it” resolves to 21:25 within Anbiya; the author also explicitly names 25:20. The broader Durra group has different membership and was not reused. Item 313 includes both consecutive ayah pairs, and item 327 includes both comparisons within its single numbered discussion.
- Item 318’s generic reference to the other plural-address occurrences is represented by both exact formula matches, 3:182 and 8:51. Item 319 explicitly names Baqarah, so its group is 2:62/22:17; Maidah is not silently added. Item 320’s Rad pointer has a unique matching prostration clause, 13:15.
- Item 328 explicitly compares the later cattle-benefits clause as well, so 23:21 joins 23:19 and 43:73. The named fruit forms and conjunctions receive diffs; the word for benefits is not highlighted merely because it differs.
- Item 342 includes the three Furqan occurrences and all three further formulas the author expressly compares. The formula beginning with fa and ending with Lord of the worlds identifies 40:64; 7:54 lacks that opening fa and is not substituted.
- Item 343’s author wording and its description of preceding divine plural speech identify 19:81 alongside 25:3 and 36:74. The stray editorial/scraped reference 48 is not followed; the same ayah set already exists and is only corroborated.
- Item 349’s specific Anam pointers resolve to 6:5/26:6 and 6:6/26:7. They are one family under the one-entry-per-item rule. No diff is inferred from the backward pointers alone. The broader unquoted Moses pointer is recorded as a partial omission.
- Item 350 retains all eight stated repetitions. Item 351 retains all five four-ayah blocks and the three extra repetitions of the obedience command: 23 members in one family. Item 353 explicitly discusses creation as well as death/life, so 26:78 joins 26:79–81; only the pronouns singled out for feeding and healing are highlighted.
- Item 374 covers the three parental-counsel openings, while item 375 is the separate pair about pressure to associate others with God. Item 377 expressly adds the form in 39:51 without either earth or heaven, so its group differs from the existing two-place Durra entry. Item 383 includes only the four surahs named by the author; 34:39 is not added from the broader Durra family.
- Item 385’s explicit absence of waw identifies 3:136 as the counterpart to 29:58. The fa-prefixed 39:74 is not the contrast named here.
- No lexical diff is inferred for explanations of repetition alone. All added diffs have short English paraphrases citing the book page and item. Affixes attached to a word use its whole app cell; absent standalone words receive no substitute cell.

## Coordinate and preservation checks

Every new and corroborating member was located by matching the intended Quran phrase against `tools.dataset.read_words` on `~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Cell boundaries were derived from the returned table, never from whitespace counts. Unique phrase matching was required, including scoped matching for repeated prepositions; all stored new ranges and diffs were decoded and reviewed. All 28 JSONL page numbers were checked against raw HTML `citation_firstpage` metadata. The numbered-item inventory was checked against all source headings, allowing only the documented 208/308 typo.

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 337 entries against private word table**.
- The first exact pytest invocation had 27 passes and one failure solely because its sibling-relative private database path does not exist in this worktree layout. A temporary root-level `b5_pytest_paths.py` plugin set the collected test module’s `WORDS` variable to the supplied database path.
- `PYTEST_PLUGINS=b5_pytest_paths ~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: **28 passed in 8.29s**. No tracked tests were edited. The temporary plugin and its bytecode were removed afterward.
- Compared every pre-existing entry with its complete JSON object at `HEAD`: **295 unchanged**. Checked all 42 new groups against every existing ayah set and each other: no exact-set duplicates. The tracked diff contains additions only; the new `data/025.json` supplies the remaining addition.
- Temporary extraction and checking files were removed. Final repository changes are confined to `data/*.json`; README, schema, tools, and tests are unchanged. The corroboration JSON and this report are at the requested paths outside the worktree.
- No dataset build, publication, commit, or push was performed.

## Decoded coordinate audit for additions

| Entry | Ayah | Ranges | Checked phrase | Diff | Checked diff words |
| --- | --- | --- | --- | --- | --- |
| `burhan-taha-moses-fire` | 20:10 | `[[1, 18]]` | اذ راى نارا فقال لاهله امكثوا اني انست نارا لعلي اتيكم منها بقبس او اجد على النار هدى | [[1, 3], [6, 6], [13, 18]] | اذ راى نارا / امكثوا / بقبس او اجد على النار هدى |
| `burhan-taha-moses-fire` | 27:7 | `[[1, 16]]` | اذ قال موسى لاهله اني انست نارا ساتيكم منها بخبر او اتيكم بشهاب قبس لعلكم تصطلون | [[8, 8], [10, 10], [13, 14]] | ساتيكم / بخبر / بشهاب قبس |
| `burhan-taha-moses-fire` | 28:29 | `[[1, 27]]` | فلما قضى موسى الاجل وسار باهله انس من جانب الطور نارا قال لاهله امكثوا اني انست نارا لعلي اتيكم منها بخبر او جذوة من النار لعلكم تصطلون | [[1, 11], [14, 14], [18, 18], [21, 21], [23, 26]] | فلما قضى موسى الاجل وسار باهله انس من جانب الطور نارا / امكثوا / لعلي / بخبر / جذوة من النار لعلكم |
| `burhan-taha-arrival-at-fire` | 20:11 | `[[1, 3]]` | فلما اتاها نودي | [[2, 2]] | اتاها |
| `burhan-taha-arrival-at-fire` | 27:8 | `[[1, 3]]` | فلما جاءها نودي | [[2, 2]] | جاءها |
| `burhan-taha-arrival-at-fire` | 28:30 | `[[1, 3]]` | فلما اتاها نودي | [[2, 2]] | اتاها |
| `burhan-taha-returned-to-mother` | 20:40 | `[[10, 17]]` | فرجعناك الى امك كي تقر عينها ولا تحزن | [[10, 10]] | فرجعناك |
| `burhan-taha-returned-to-mother` | 28:13 | `[[1, 8]]` | فرددناه الى امه كي تقر عينها ولا تحزن | [[1, 1]] | فرددناه |
| `burhan-taha-paths` | 20:53 | `[[6, 9]]` | وسلك لكم فيها سبلا | [[6, 6]] | وسلك |
| `burhan-taha-paths` | 43:10 | `[[6, 9]]` | وجعل لكم فيها سبلا | [[6, 6]] | وجعل |
| `burhan-taha-tongue` | 20:27 | `[[1, 4]]` | واحلل عقدة من لساني | [[2, 2]] | عقدة |
| `burhan-taha-tongue` | 26:13 | `[[3, 5]]` | ولا ينطلق لساني | [[3, 5]] | ولا ينطلق لساني |
| `burhan-taha-tongue` | 28:34 | `[[1, 6]]` | واخي هارون هو افصح مني لسانا | [[4, 6]] | افصح مني لسانا |
| `burhan-taha-fear-of-killing` | 26:14 | `[[1, 6]]` | ولهم علي ذنب فاخاف ان يقتلون | — | — |
| `burhan-taha-fear-of-killing` | 28:33 | `[[3, 9]]` | اني قتلت منهم نفسا فاخاف ان يقتلون | — | — |
| `burhan-taha-aaron-helper` | 20:29 | `[[1, 5]]` | واجعل لي وزيرا من اهلي | [[3, 3]] | وزيرا |
| `burhan-taha-aaron-helper` | 20:30 | `[[1, 2]]` | هارون اخي | — | — |
| `burhan-taha-aaron-helper` | 26:13 | `[[6, 8]]` | فارسل الى هارون | [[6, 8]] | فارسل الى هارون |
| `burhan-taha-aaron-helper` | 28:34 | `[[7, 10]]` | فارسله معي ردءا يصدقني | [[9, 9]] | ردءا |
| `burhan-taha-two-messengers` | 20:47 | `[[2, 5]]` | فقولا انا رسولا ربك | [[4, 4]] | رسولا |
| `burhan-taha-two-messengers` | 26:16 | `[[3, 7]]` | فقولا انا رسول رب العالمين | [[5, 5]] | رسول |
| `burhan-anbiya-messengers-before` | 21:7 | `[[1, 5]]` | وما ارسلنا قبلك الا رجالا | — | — |
| `burhan-anbiya-messengers-before` | 21:25 | `[[1, 6]]` | وما ارسلنا من قبلك من رسول | [[3, 3], [5, 5]] | من / من |
| `burhan-anbiya-messengers-before` | 25:20 | `[[1, 5]]` | وما ارسلنا قبلك من المرسلين | [[4, 4]] | من |
| `burhan-anbiya-return-after-death` | 21:35 | `[[1, 10]]` | كل نفس ذايقة الموت ونبلوكم بالشر والخير فتنة والينا ترجعون | [[5, 9]] | ونبلوكم بالشر والخير فتنة والينا |
| `burhan-anbiya-return-after-death` | 29:57 | `[[1, 7]]` | كل نفس ذايقة الموت ثم الينا ترجعون | [[5, 5]] | ثم |
| `burhan-anbiya-community-divided` | 21:92 | `[[1, 8]]` | ان هاذه امتكم امة واحدة وانا ربكم فاعبدون | [[8, 8]] | فاعبدون |
| `burhan-anbiya-community-divided` | 21:93 | `[[1, 3]]` | وتقطعوا امرهم بينهم | [[1, 1]] | وتقطعوا |
| `burhan-anbiya-community-divided` | 23:52 | `[[1, 8]]` | وان هاذه امتكم امة واحدة وانا ربكم فاتقون | [[8, 8]] | فاتقون |
| `burhan-anbiya-community-divided` | 23:53 | `[[1, 3]]` | فتقطعوا امرهم بينهم | [[1, 1]] | فتقطعوا |
| `burhan-hajj-disputing-without-knowledge` | 22:8 | `[[1, 13]]` | ومن الناس من يجادل في الله بغير علم ولا هدى ولا كتاب منير | — | — |
| `burhan-hajj-disputing-without-knowledge` | 31:20 | `[[18, 30]]` | ومن الناس من يجادل في الله بغير علم ولا هدى ولا كتاب منير | — | — |
| `burhan-hajj-hands-sent-before` | 3:182 | `[[1, 4]]` | ذالك بما قدمت ايديكم | [[4, 4]] | ايديكم |
| `burhan-hajj-hands-sent-before` | 8:51 | `[[1, 4]]` | ذالك بما قدمت ايديكم | [[4, 4]] | ايديكم |
| `burhan-hajj-hands-sent-before` | 22:10 | `[[1, 4]]` | ذالك بما قدمت يداك | [[4, 4]] | يداك |
| `burhan-hajj-religious-groups` | 2:62 | `[[1, 7]]` | ان الذين امنوا والذين هادوا والنصارى والصابيين | [[7, 7]] | والصابيين |
| `burhan-hajj-religious-groups` | 22:17 | `[[1, 7]]` | ان الذين امنوا والذين هادوا والصابيين والنصارى | [[6, 6]] | والصابيين |
| `burhan-hajj-prostration` | 13:15 | `[[1, 6]]` | ولله يسجد من في السماوات والارض | — | — |
| `burhan-hajj-prostration` | 22:18 | `[[3, 12]]` | ان الله يسجد له من في السماوات ومن في الارض | — | — |
| `burhan-hajj-gardens-repeated` | 22:14 | `[[1, 12]]` | ان الله يدخل الذين امنوا وعملوا الصالحات جنات تجري من تحتها الانهار | — | — |
| `burhan-hajj-gardens-repeated` | 22:23 | `[[1, 12]]` | ان الله يدخل الذين امنوا وعملوا الصالحات جنات تجري من تحتها الانهار | — | — |
| `burhan-hajj-house-worshippers` | 2:125 | `[[17, 22]]` | طهرا بيتي للطايفين والعاكفين والركع السجود | [[20, 20]] | والعاكفين |
| `burhan-hajj-house-worshippers` | 22:26 | `[[11, 16]]` | وطهر بيتي للطايفين والقايمين والركع السجود | [[14, 14]] | والقايمين |
| `burhan-hajj-eat-and-feed` | 22:28 | `[[16, 20]]` | فكلوا منها واطعموا البايس الفقير | — | — |
| `burhan-hajj-eat-and-feed` | 22:36 | `[[18, 22]]` | فكلوا منها واطعموا القانع والمعتر | — | — |
| `burhan-hajj-emphatic-pronouns` | 22:62 | `[[6, 12]]` | وان ما يدعون من دونه هو الباطل | [[11, 11]] | هو |
| `burhan-hajj-emphatic-pronouns` | 22:64 | `[[8, 12]]` | وان الله لهو الغني الحميد | [[10, 10]] | لهو |
| `burhan-hajj-emphatic-pronouns` | 31:26 | `[[6, 10]]` | ان الله هو الغني الحميد | [[8, 8]] | هو |
| `burhan-hajj-emphatic-pronouns` | 31:30 | `[[6, 11]]` | وان ما يدعون من دونه الباطل | — | — |
| `burhan-muminun-fruit-and-eating` | 23:19 | `[[8, 13]]` | لكم فيها فواكه كثيرة ومنها تاكلون | [[10, 10], [12, 12]] | فواكه / ومنها |
| `burhan-muminun-fruit-and-eating` | 23:21 | `[[10, 15]]` | ولكم فيها منافع كثيرة ومنها تاكلون | [[14, 14]] | ومنها |
| `burhan-muminun-fruit-and-eating` | 43:73 | `[[1, 6]]` | لكم فيها فاكهة كثيرة منها تاكلون | [[3, 3], [5, 5]] | فاكهة / منها |
| `burhan-muminun-angels-divine-name` | 23:24 | `[[16, 20]]` | ولو شاء الله لانزل ملايكة | [[18, 18]] | الله |
| `burhan-muminun-angels-divine-name` | 41:14 | `[[14, 18]]` | لو شاء ربنا لانزل ملايكة | [[16, 16]] | ربنا |
| `burhan-muminun-deeds-knowing-seeing` | 23:51 | `[[6, 11]]` | واعملوا صالحا اني بما تعملون عليم | [[11, 11]] | عليم |
| `burhan-muminun-deeds-knowing-seeing` | 34:11 | `[[7, 12]]` | واعملوا صالحا اني بما تعملون بصير | [[12, 12]] | بصير |
| `burhan-muminun-signs-recited` | 23:66 | `[[1, 5]]` | قد كانت اياتي تتلى عليكم | — | — |
| `burhan-muminun-signs-recited` | 23:105 | `[[1, 5]]` | الم تكن اياتي تتلى عليكم | — | — |
| `burhan-nur-revealed-signs` | 24:34 | `[[1, 5]]` | ولقد انزلنا اليكم ايات مبينات | [[1, 1], [3, 3]] | ولقد / اليكم |
| `burhan-nur-revealed-signs` | 24:46 | `[[1, 4]]` | لقد انزلنا ايات مبينات | [[1, 1]] | لقد |
| `burhan-furqan-blessed-refrain` | 23:14 | `[[18, 21]]` | فتبارك الله احسن الخالقين | — | — |
| `burhan-furqan-blessed-refrain` | 25:1 | `[[1, 6]]` | تبارك الذي نزل الفرقان على عبده | — | — |
| `burhan-furqan-blessed-refrain` | 25:10 | `[[1, 9]]` | تبارك الذي ان شاء جعل لك خيرا من ذالك | — | — |
| `burhan-furqan-blessed-refrain` | 25:61 | `[[1, 6]]` | تبارك الذي جعل في السماء بروجا | — | — |
| `burhan-furqan-blessed-refrain` | 40:64 | `[[18, 21]]` | فتبارك الله رب العالمين | — | — |
| `burhan-furqan-blessed-refrain` | 67:1 | `[[1, 4]]` | تبارك الذي بيده الملك | — | — |
| `burhan-furqan-creation-and-throne` | 25:59 | `[[1, 14]]` | الذي خلق السماوات والارض وما بينهما في ستة ايام ثم استوى على العرش الرحمان | [[14, 14]] | الرحمان |
| `burhan-furqan-creation-and-throne` | 32:4 | `[[2, 22]]` | الذي خلق السماوات والارض وما بينهما في ستة ايام ثم استوى على العرش ما لكم من دونه من ولي ولا شفيع | [[15, 18]] | ما لكم من دونه |
| `burhan-shuara-denial-and-seeing` | 6:5 | `[[1, 12]]` | فقد كذبوا بالحق لما جاءهم فسوف ياتيهم انباء ما كانوا به يستهزيون | — | — |
| `burhan-shuara-denial-and-seeing` | 6:6 | `[[1, 2]]` | الم يروا | — | — |
| `burhan-shuara-denial-and-seeing` | 26:6 | `[[1, 8]]` | فقد كذبوا فسياتيهم انباء ما كانوا به يستهزيون | — | — |
| `burhan-shuara-denial-and-seeing` | 26:7 | `[[1, 2]]` | اولم يروا | — | — |
| `burhan-shuara-repeated-sign` | 26:8 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:67 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:103 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:121 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:139 | `[[3, 10]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:158 | `[[3, 10]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:174 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-repeated-sign` | 26:190 | `[[1, 8]]` | ان في ذالك لاية وما كان اكثرهم مومنين | — | — |
| `burhan-shuara-messengers-refrain` | 26:106 | `[[6, 7]]` | الا تتقون | — | — |
| `burhan-shuara-messengers-refrain` | 26:107 | `[[1, 4]]` | اني لكم رسول امين | — | — |
| `burhan-shuara-messengers-refrain` | 26:108 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:109 | `[[1, 11]]` | وما اسالكم عليه من اجر ان اجري الا على رب العالمين | — | — |
| `burhan-shuara-messengers-refrain` | 26:110 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:124 | `[[6, 7]]` | الا تتقون | — | — |
| `burhan-shuara-messengers-refrain` | 26:125 | `[[1, 4]]` | اني لكم رسول امين | — | — |
| `burhan-shuara-messengers-refrain` | 26:126 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:127 | `[[1, 11]]` | وما اسالكم عليه من اجر ان اجري الا على رب العالمين | — | — |
| `burhan-shuara-messengers-refrain` | 26:131 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:142 | `[[6, 7]]` | الا تتقون | — | — |
| `burhan-shuara-messengers-refrain` | 26:143 | `[[1, 4]]` | اني لكم رسول امين | — | — |
| `burhan-shuara-messengers-refrain` | 26:144 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:145 | `[[1, 11]]` | وما اسالكم عليه من اجر ان اجري الا على رب العالمين | — | — |
| `burhan-shuara-messengers-refrain` | 26:150 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:161 | `[[6, 7]]` | الا تتقون | — | — |
| `burhan-shuara-messengers-refrain` | 26:162 | `[[1, 4]]` | اني لكم رسول امين | — | — |
| `burhan-shuara-messengers-refrain` | 26:163 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:164 | `[[1, 11]]` | وما اسالكم عليه من اجر ان اجري الا على رب العالمين | — | — |
| `burhan-shuara-messengers-refrain` | 26:177 | `[[5, 6]]` | الا تتقون | — | — |
| `burhan-shuara-messengers-refrain` | 26:178 | `[[1, 4]]` | اني لكم رسول امين | — | — |
| `burhan-shuara-messengers-refrain` | 26:179 | `[[1, 3]]` | فاتقوا الله واطيعون | — | — |
| `burhan-shuara-messengers-refrain` | 26:180 | `[[1, 11]]` | وما اسالكم عليه من اجر ان اجري الا على رب العالمين | — | — |
| `burhan-shuara-divine-actions-emphasis` | 26:78 | `[[1, 4]]` | الذي خلقني فهو يهدين | — | — |
| `burhan-shuara-divine-actions-emphasis` | 26:79 | `[[1, 4]]` | والذي هو يطعمني ويسقين | [[2, 2]] | هو |
| `burhan-shuara-divine-actions-emphasis` | 26:80 | `[[1, 4]]` | واذا مرضت فهو يشفين | [[3, 3]] | فهو |
| `burhan-shuara-divine-actions-emphasis` | 26:81 | `[[1, 4]]` | والذي يميتني ثم يحيين | — | — |
| `burhan-naml-staff-and-reassurance` | 27:10 | `[[1, 2], [12, 19]]` | والق عصاك / يا موسى لا تخف اني لا يخاف لدي المرسلون | — | — |
| `burhan-naml-staff-and-reassurance` | 28:31 | `[[1, 3], [13, 19]]` | وان الق عصاك / يا موسى اقبل ولا تخف انك من الامنين | [[1, 1], [14, 14]] | وان / اقبل |
| `burhan-naml-hand-and-commission` | 27:12 | `[[1, 9], [13, 19]]` | وادخل يدك في جيبك تخرج بيضاء من غير سوء / الى فرعون وقومه انهم كانوا قوما فاسقين | [[1, 1], [15, 15]] | وادخل / وقومه |
| `burhan-naml-hand-and-commission` | 28:32 | `[[1, 9], [19, 25]]` | اسلك يدك في جيبك تخرج بيضاء من غير سوء / الى فرعون ومليه انهم كانوا قوما فاسقين | [[1, 1], [21, 21]] | اسلك / ومليه |
| `burhan-naml-saved-believers` | 27:53 | `[[1, 5]]` | وانجينا الذين امنوا وكانوا يتقون | [[1, 1]] | وانجينا |
| `burhan-naml-saved-believers` | 41:18 | `[[1, 5]]` | ونجينا الذين امنوا وكانوا يتقون | [[1, 1]] | ونجينا |
| `burhan-naml-trumpet-response` | 27:87 | `[[1, 15]]` | ويوم ينفخ في الصور ففزع من في السماوات ومن في الارض الا من شاء الله | [[5, 5]] | ففزع |
| `burhan-naml-trumpet-response` | 39:68 | `[[1, 14]]` | ونفخ في الصور فصعق من في السماوات ومن في الارض الا من شاء الله | [[4, 4]] | فصعق |
| `burhan-qasas-righteous-patient` | 28:27 | `[[24, 29]]` | ستجدني ان شاء الله من الصالحين | [[29, 29]] | الصالحين |
| `burhan-qasas-righteous-patient` | 37:102 | `[[21, 26]]` | ستجدني ان شاء الله من الصابرين | [[26, 26]] | الصابرين |
| `burhan-qasas-lord-knows` | 28:37 | `[[3, 7]]` | ربي اعلم بمن جاء بالهدى | [[5, 5]] | بمن |
| `burhan-qasas-lord-knows` | 28:85 | `[[10, 14]]` | ربي اعلم من جاء بالهدى | [[12, 12]] | من |
| `burhan-qasas-pharaoh-ascent` | 28:38 | `[[19, 23]]` | لعلي اطلع الى الاه موسى | [[20, 20]] | اطلع |
| `burhan-qasas-pharaoh-ascent` | 40:36 | `[[7, 9]]` | لعلي ابلغ الاسباب | [[8, 9]] | ابلغ الاسباب |
| `burhan-qasas-pharaoh-ascent` | 40:37 | `[[1, 6]]` | اسباب السماوات فاطلع الى الاه موسى | [[1, 3]] | اسباب السماوات فاطلع |
| `burhan-qasas-pharaoh-liar` | 28:38 | `[[24, 27]]` | واني لاظنه من الكاذبين | [[26, 27]] | من الكاذبين |
| `burhan-qasas-pharaoh-liar` | 40:37 | `[[7, 9]]` | واني لاظنه كاذبا | [[9, 9]] | كاذبا |
| `burhan-ankabut-parents-counsel` | 29:8 | `[[1, 4]]` | ووصينا الانسان بوالديه حسنا | [[4, 4]] | حسنا |
| `burhan-ankabut-parents-counsel` | 31:14 | `[[1, 15]]` | ووصينا الانسان بوالديه حملته امه وهنا على وهن وفصاله في عامين ان اشكر لي ولوالديك | [[4, 4], [12, 15]] | حملته / ان اشكر لي ولوالديك |
| `burhan-ankabut-parents-counsel` | 46:15 | `[[1, 9]]` | ووصينا الانسان بوالديه احسانا حملته امه كرها ووضعته كرها | [[4, 5], [8, 8]] | احسانا حملته / ووضعته |
| `burhan-ankabut-parents-pressure` | 29:8 | `[[5, 15]]` | وان جاهداك لتشرك بي ما ليس لك به علم فلا تطعهما | [[7, 7]] | لتشرك |
| `burhan-ankabut-parents-pressure` | 31:15 | `[[1, 13]]` | وان جاهداك على ان تشرك بي ما ليس لك به علم فلا تطعهما | [[3, 5]] | على ان تشرك |
| `burhan-ankabut-cannot-escape` | 29:22 | `[[1, 8]]` | وما انتم بمعجزين في الارض ولا في السماء | [[4, 8]] | في الارض ولا في السماء |
| `burhan-ankabut-cannot-escape` | 39:51 | `[[13, 15]]` | وما هم بمعجزين | — | — |
| `burhan-ankabut-cannot-escape` | 42:31 | `[[1, 5]]` | وما انتم بمعجزين في الارض | [[4, 5]] | في الارض |
| `burhan-ankabut-provision-expanded` | 13:26 | `[[1, 6]]` | الله يبسط الرزق لمن يشاء ويقدر | — | — |
| `burhan-ankabut-provision-expanded` | 28:82 | `[[8, 15]]` | الله يبسط الرزق لمن يشاء من عباده ويقدر | [[13, 14]] | من عباده |
| `burhan-ankabut-provision-expanded` | 29:62 | `[[1, 9]]` | الله يبسط الرزق لمن يشاء من عباده ويقدر له | [[6, 7], [9, 9]] | من عباده / له |
| `burhan-ankabut-provision-expanded` | 42:12 | `[[5, 9]]` | يبسط الرزق لمن يشاء ويقدر | — | — |

## Independent check

Independently checked every numbered item 293–385 against the cited JSONL pages, every new member range against `tools.dataset.read_words`, every claimed diff against the author's wording, every locator and owning surah file, and every pre-change object against `HEAD`. This section supersedes the earlier counts and skip dispositions where noted.

### Entry results

| Entry | Result |
| --- | --- |
| `burhan-taha-moses-fire` | CHANGED — 28:29 diff `[[23, 26]]` was narrowed to `[[23, 25]]`; the author names `جذوة من النار`, while the following `لعلكم` is shared with 27:7 and is not part of that differing expression. All members, ranges, and the locator otherwise check. |
| `burhan-taha-arrival-at-fire` | OK |
| `burhan-taha-returned-to-mother` | OK |
| `burhan-taha-paths` | OK |
| `burhan-taha-tongue` | OK |
| `burhan-taha-fear-of-killing` | OK |
| `burhan-taha-aaron-helper` | OK |
| `burhan-taha-two-messengers` | OK |
| `burhan-anbiya-messengers-before` | OK |
| `burhan-anbiya-return-after-death` | OK |
| `burhan-anbiya-community-divided` | OK |
| `burhan-hajj-disputing-without-knowledge` | OK |
| `burhan-hajj-hands-sent-before` | OK |
| `burhan-hajj-religious-groups` | OK |
| `burhan-hajj-prostration` | OK |
| `burhan-hajj-gardens-repeated` | OK |
| `burhan-hajj-house-worshippers` | OK |
| `burhan-hajj-eat-and-feed` | OK |
| `burhan-hajj-emphatic-pronouns` | OK |
| `burhan-muminun-fruit-and-eating` | OK |
| `burhan-muminun-angels-divine-name` | OK |
| `burhan-muminun-deeds-knowing-seeing` | OK |
| `burhan-muminun-signs-recited` | OK |
| `burhan-nur-revealed-signs` | OK |
| `burhan-furqan-blessed-refrain` | OK |
| `burhan-furqan-creation-and-throne` | OK |
| `burhan-shuara-denial-and-seeing` | OK — item 349 makes the two adjacent Anam backward comparisons together; the unquoted general Araf pointer remains unexpanded. |
| `burhan-shuara-repeated-sign` | OK |
| `burhan-shuara-messengers-refrain` | OK |
| `burhan-shuara-divine-actions-emphasis` | OK |
| `burhan-naml-staff-and-reassurance` | OK |
| `burhan-naml-hand-and-commission` | OK |
| `burhan-naml-saved-believers` | OK |
| `burhan-naml-trumpet-response` | OK |
| `burhan-qasas-righteous-patient` | OK |
| `burhan-qasas-lord-knows` | OK |
| `burhan-qasas-pharaoh-ascent` | OK |
| `burhan-qasas-pharaoh-liar` | OK |
| `burhan-ankabut-parents-counsel` | OK |
| `burhan-ankabut-parents-pressure` | OK |
| `burhan-ankabut-cannot-escape` | OK |
| `burhan-ankabut-provision-expanded` | OK |
| `burhan-ankabut-lot-interrogative` | ADDED — item 379's pointer resolves through item 141 to the repeated `إنكم` / `أئنكم لتأتون الرجال` openings at 7:81, 27:55, and 29:29. The range is cells 1–3 in each member and the explicitly contrasted first cell is the diff. Locator: pp. 124–199, items 141, 379; Shamela 3580 pages 62–137. |
| `burhan-ankabut-witness-order` | ADDED — item 382 resolves through item 280 to 17:96 and 29:52. Ranges are cells 1–6; cells 4–6 capture the explicitly reversed `شهيدا` / `بيني وبينكم` order. Locator: pp. 167–200, items 280, 382; Shamela 3580 pages 105–138. |
| `burhan-ankabut-earth-after-death` | ADDED — item 384 explicitly names Baqarah, Jathiyah, and Rum against Ankabut. The wording with `به الأرض` pins Rum to 30:24, not 30:19 or 30:50. Members are 2:164, 29:63, 30:24, 45:5; only Ankabut's cell `من` is highlighted. Locator: p. 200, item 384; Shamela 3580 page 138. |

### Corroborations and missed items

All 29 originally claimed corroboration records have the exact ayah set compared by the Burhan item and the correct locator; none was removed. Added a 30th record, `durra-ibrahim-rain-for-you`, for item 361. Its `قد سبق` resolves to item 247 under Surat Ibrahim, which explicitly compares 14:32 with 27:60; the combined locator is pp. 154–193, items 247, 361; Shamela 3580 pages 92–131. It is corroboration rather than a new entry because the existing ayah set is exact.

The three wholly missed additions are items 379, 382, and 384 as listed above. The final whole-item skips are therefore items 299, 311, 315, 338, 340, 344, 345, 373, 376, and 381. Item 349's general unquoted Araf pointer remains a documented partial omission. No other numbered item in pages 111–138 is missing.

### Final counts and checks

- 93 numbered items: 48 addition/consolidation items mapped to 45 new verified entries, 35 corroborating items mapped to 30 records, and 10 whole-item skips.
- 45 new entries with 145 member records; 35 entries contain book-sourced diffs.
- 295 pre-change entries remain byte-for-byte equivalent as parsed JSON objects; repository total is 340 entries. The tracked diff consists only of appended new objects, apart from the correction inside the newly added `burhan-taha-moses-fire`; `data/025.json` is the one new file.
- Every burhan entry uses source id `burhan` and the required source reference verbatim. Every entry is stored under its lowest member surah. No new entry has exactly the ayah set of a pre-existing entry.
- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 340 entries against private word table**.
- The literal pytest command produced the permitted sibling-path-only failure (27 passed, 1 failed). With a temporary root plugin pointing that test's `WORDS` variable at the supplied database, `PYTEST_PLUGINS=b5_pytest_paths ~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: **28 passed in 8.25s**. The plugin and its bytecode were removed; no tracked test was edited.
- No build, publication, commit, or push was performed.

---

## Burhan al-Karmani — batch b6

Reviewed every numbered author discussion on Shamela 3580 page IDs 139–164, printed pp. 201–226, in the supplied edition (تحقيق عبد القادر أحمد عطا، مراجعة وتعليق أحمد عبد التواب عوض، دار الفضيلة). The main chapters are Rum through Jathiyah. The Ahqaf heading and item 480 at the bottom of page 164 were also reviewed and are listed among the skips. All source locators use the exact requested reference string.

## Counts

- 94 numbered items found: 386–480, with no item 425 in the supplied text. The item between 468 and 470 is printed 419 and is identified here as 469 [printed 419]. Standalone Quran verse numbers such as 4, 105 and 46 are not counted as items.
- 42 verified entries added: 30 pairs and 12 families, with 106 member records. 33 entries have Burhan-evidenced diffs; 9 have no diff.
- 36 distinct existing entries corroborated, covering 41 item/reference dispositions. The corroboration JSON has one object per existing entry; repeated citations are consolidated into a page span with the contributing item numbers.
- 11 items fully skipped; 2 further items have a partially omitted, unresolved reference (411 and 457). Both partially omitted items still produce a verified entry from their identifiable passages.
- Items 388–390 are combined as the four Rum sign endings. Item 419 contains three backward references: one new successors family, plus corroborations of the existing travel and accountability families. With these consolidations and multiple references, all 94 numbered items are accounted for.
- All 295 pre-existing entries are unchanged as complete JSON objects. The final worktree contains 337 entries. No new entry has an ayah set identical to a pre-existing entry.

## Every full or partial skip

| Item | Locator | Reason |
| --- | --- | --- |
| 391 | p. 203, item 391; Shamela 3580 page 141 | Single-verse grammatical explanations of 30:24; no second Quran place is compared. |
| 397 | p. 205, item 397; Shamela 3580 page 143 | Explains thumma in 32:22 alone, without identifying or quoting a second passage. |
| 400 | p. 205, item 400; Shamela 3580 page 143 | Explains the plural signs and hearing conclusion of 32:26; no second passage is compared. |
| 407 | p. 208, item 407; Shamela 3580 page 146 | Explains the unique fa in 34:9 from its preceding context; no second comparison passage is specified. |
| 411 (partial) | p. 209, item 411 (partial); Shamela 3580 page 147 | The additional bare qablaka comparison is ambiguous among earlier-messenger formulas, including 21:7 and 25:20. The uniquely matching village-and-warner comparison 34:34 / 43:23 is included. |
| 446 | p. 219, item 446; Shamela 3580 page 157 | 39:41 is certain, but the unnamed other passage matches both 10:108 and 27:92. The wording and mistaken same-surah reference do not distinguish them. |
| 457 (partial) | p. 222, item 457; Shamela 3580 page 160 | The unnamed elsewhere reference is not expanded into additional members. The quoted plural arrival form is a reading of 43:38; only the explicitly named Zukhruf verse and Fussilat verse are included. |
| 465 | p. 224, item 465; Shamela 3580 page 162 | Explains the unique ending of 42:51, explicitly without a counterpart. |
| 467 | p. 224, item 467; Shamela 3580 page 162 | Bare backward reference quoting only jaala lakum; this occurs in numerous verses and the item supplies no uniquely identifiable companion. |
| 475 | p. 226, item 475; Shamela 3580 page 164 | Identifies the Jews in 45:17 and refers backward without quoting another comparison passage; no group inferred from the isolated clause. |
| 476 | p. 226, item 476; Shamela 3580 page 164 | Single-verse explanations of dying and living in 45:24, not a comparison of Quran places. |
| 479 | p. 226, item 479; Shamela 3580 page 164 | Explains the emphatic success formula in 45:30 alone; no other passage is identified. |
| 480 | p. 226, item 480; Shamela 3580 page 164 | Ahqaf heading at the end of the assigned page: a backward reference and orthographic observation about 46:14, not a two-place comparison. |

## New entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `burhan-luqman-appointed-term` | p. 204, item 395; Shamela 3580 page 142 | 31:29, 39:5 | yes |
| `burhan-sajdah-day-measure` | pp. 204-205, item 396; Shamela 3580 page 142-143 | 32:5, 70:4 | yes |
| `burhan-ahzab-truthful-question-reward` | p. 206, item 401; Shamela 3580 page 144 | 33:8, 33:24 | yes |
| `burhan-ahzab-remembering` | p. 206, item 402; Shamela 3580 page 144 | 33:9, 33:41 | yes |
| `burhan-ahzab-wives-address` | p. 206, item 403; Shamela 3580 page 144 | 33:28, 33:59 | no |
| `burhan-ahzab-divine-precedent` | p. 207, item 404; Shamela 3580 page 145 | 33:38, 33:62, 40:85, 48:23 | yes |
| `burhan-ahzab-kana-endings` | p. 207, item 405; Shamela 3580 page 145 | 33:25, 33:34, 33:51, 33:52 | no |
| `burhan-saba-sign-number` | p. 208, item 409; Shamela 3580 page 146 | 34:9, 34:19 | yes |
| `burhan-saba-provision-servants` | pp. 208-209, item 410; Shamela 3580 page 146-147 | 34:36, 34:39 | yes |
| `burhan-saba-earlier-warners` | p. 209, item 411; Shamela 3580 page 147 | 34:34, 43:23 | yes |
| `burhan-saba-questioned-deeds` | p. 209, item 412; Shamela 3580 page 147 | 16:93, 34:25 | yes |
| `burhan-fatir-colors-pronouns` | p. 210, item 417; Shamela 3580 page 148 | 35:27, 35:28 | yes |
| `burhan-fatir-aware-seeing` | p. 210, item 418; Shamela 3580 page 148 | 35:31, 42:27 | yes |
| `burhan-fatir-successors-earth` | p. 210, item 419; Shamela 3580 page 148 | 6:165, 10:14, 35:39 | no |
| `burhan-fatir-unchanging-precedent` | pp. 210-211, item 420; Shamela 3580 page 148-149 | 17:77, 35:43, 48:23 | yes |
| `burhan-yasin-single-cry` | pp. 211-212, item 422; Shamela 3580 page 149-150 | 36:29, 36:53 | no |
| `burhan-yasin-speech-grief` | p. 212, item 423; Shamela 3580 page 150 | 10:65, 36:76 | no |
| `burhan-yasin-messengers-confirmed` | p. 212, item 424; Shamela 3580 page 150 | 36:52, 37:37 | yes |
| `burhan-saffat-turning-to-one-another` | pp. 212-213, item 427; Shamela 3580 page 150-151 | 37:27, 37:50, 68:30 | yes |
| `burhan-saffat-criminals-recompense` | p. 213, item 428; Shamela 3580 page 151 | 37:34, 77:18 | yes |
| `burhan-saffat-no-deity` | p. 213, item 429; Shamela 3580 page 151 | 37:35, 47:19 | yes |
| `burhan-saffat-prophetic-greetings` | p. 214, item 430; Shamela 3580 page 152 | 37:79, 37:109, 37:120, 37:130 | no |
| `burhan-saffat-promised-boy` | pp. 214-215, item 432; Shamela 3580 page 152-153 | 15:53, 37:101, 51:28 | yes |
| `burhan-saffat-watch-and-eat` | p. 215, item 433; Shamela 3580 page 153 | 37:91, 37:175, 37:179, 51:27 | yes |
| `burhan-sad-reminder-sent` | p. 216, item 435; Shamela 3580 page 154 | 38:8, 54:25 | yes |
| `burhan-sad-rhyming-endings` | p. 217, item 437; Shamela 3580 page 155 | 37:48, 38:12, 38:13, 38:14, 38:52, 50:12, 50:13, 50:14 | yes |
| `burhan-sad-adam-creation` | p. 217, item 438; Shamela 3580 page 155 | 2:30, 15:28, 38:71 | no |
| `burhan-zumar-sincere-religion` | p. 218, item 441; Shamela 3580 page 156 | 39:11, 39:14 | yes |
| `burhan-zumar-best-deeds` | p. 218, item 442; Shamela 3580 page 156 | 16:96, 39:35 | yes |
| `burhan-ghafir-messenger-pronoun` | pp. 219-220, item 448; Shamela 3580 page 157-158 | 40:22, 64:6 | yes |
| `burhan-ghafir-truth-arrival` | p. 220, item 449; Shamela 3580 page 158 | 10:76, 28:48, 40:25, 43:30 | yes |
| `burhan-ghafir-hour-coming` | p. 220, item 450; Shamela 3580 page 158 | 20:15, 40:59 | yes |
| `burhan-ghafir-lord-of-worlds` | pp. 220-221, item 454; Shamela 3580 page 158-159 | 40:64, 40:65, 40:66 | no |
| `burhan-ghafir-losers` | p. 221, item 455; Shamela 3580 page 159 | 40:78, 40:85 | yes |
| `burhan-fussilat-creation-days` | p. 221, item 456; Shamela 3580 page 159 | 41:9, 41:10 | yes |
| `burhan-fussilat-arrival-particle` | p. 222, item 457; Shamela 3580 page 160 | 41:20, 43:38 | yes |
| `burhan-fussilat-harm-response` | p. 223, item 460; Shamela 3580 page 161 | 41:49, 41:51 | yes |
| `burhan-shura-no-protector-way` | p. 224, item 464; Shamela 3580 page 162 | 42:44, 42:46 | yes |
| `burhan-shura-hour-near` | p. 224, item 466; Shamela 3580 page 162 | 33:63, 42:17 | yes |
| `burhan-dukhan-first-death` | p. 225, item 472; Shamela 3580 page 163 | 37:59, 44:35 | yes |
| `burhan-dukhan-chosen-favored` | pp. 225-226, item 473; Shamela 3580 page 163-164 | 44:32, 45:16 | yes |
| `burhan-jathiyah-recompense-earned` | p. 226, item 477; Shamela 3580 page 164 | 45:14, 45:22 | no |

## Corroborations

These entries were not edited. Their existing ranges and highlights were decoded during review; this report does not attribute their existing Durra highlights to Burhan. The JSON is `corr-b6.json` alongside this report.

| Existing entry id | Burhan locator | Members |
| --- | --- | --- |
| `durra-yusuf-travel-conjunction` | pp. 201-219, item 386, 419 (travel reference), 447; Shamela 3580 page 139-157 | 12:109, 22:46, 30:9, 35:44, 40:21, 40:82, 47:10 |
| `durra-rum-earlier-nations` | pp. 201-202, item 387; Shamela 3580 page 139-140 | 30:9, 35:44, 40:21, 40:82 |
| `durra-rum-signs-endings` | pp. 202-203, item 388-390; Shamela 3580 page 140-141 | 30:21, 30:22, 30:23, 30:24 |
| `durra-rum-seeing-knowing-provision` | p. 203, item 392; Shamela 3580 page 141 | 30:37, 39:52 |
| `durra-rum-ships-therein` | pp. 203-226, item 393, 474; Shamela 3580 page 141-164 | 30:46, 45:12 |
| `durra-jathiyah-arrogant-hearer` | p. 204, item 394; Shamela 3580 page 142 | 31:7, 45:8 |
| `durra-sajdah-fire-relative` | pp. 205-209, item 398, 413; Shamela 3580 page 143-147 | 32:20, 34:42 |
| `durra-taha-former-generations` | p. 205, item 399; Shamela 3580 page 143 | 20:128, 32:26 |
| `durra-saba-heavens-earth-order` | pp. 207-208, item 406; Shamela 3580 page 145-146 | 10:61, 34:3, 34:22 |
| `durra-saba-invoke-besides-him` | p. 208, item 408; Shamela 3580 page 146 | 17:56, 34:22 |
| `durra-araf-sending-winds` | p. 209, item 414; Shamela 3580 page 147 | 7:57, 25:48, 30:48, 35:9 |
| `durra-nahl-ships-order` | pp. 209-210, item 415; Shamela 3580 page 147-148 | 16:14, 35:12 |
| `durra-al-imran-messengers-scriptures` | p. 210, item 416; Shamela 3580 page 148 | 3:184, 35:25 |
| `durra-nahl-accountability` | p. 210, item 419 (accountability reference); Shamela 3580 page 148 | 16:61, 35:45 |
| `durra-yasin-farthest-city` | p. 211, item 421; Shamela 3580 page 149 | 28:20, 36:20 |
| `durra-saffat-raised-recompensed` | p. 212, item 426; Shamela 3580 page 150 | 37:16, 37:53 |
| `durra-saffat-reward-good-doers` | p. 214, item 431; Shamela 3580 page 152 | 37:80, 37:105, 37:110, 37:121, 37:131 |
| `durra-sad-astonished-speech` | p. 216, item 434; Shamela 3580 page 154 | 38:4, 50:2 |
| `durra-anbiya-job-mercy` | pp. 216-217, item 436; Shamela 3580 page 154-155 | 21:84, 38:43 |
| `durra-zumar-revealed-to-upon` | pp. 217-218, item 439; Shamela 3580 page 155-156 | 4:105, 39:2, 39:41 |
| `durra-zumar-commanded-purpose` | p. 218, item 440; Shamela 3580 page 156 | 39:11, 39:12 |
| `durra-zumar-evils-earned-done` | pp. 218-226, item 443, 478; Shamela 3580 page 156-164 | 39:48, 45:33 |
| `durra-hadid-dry-stubble` | p. 219, item 444; Shamela 3580 page 157 | 39:21, 57:20 |
| `durra-zumar-opened-gates` | p. 219, item 445; Shamela 3580 page 157 | 39:71, 39:73 |
| `durra-mumin-most-people-ungrateful` | p. 220, item 451; Shamela 3580 page 158 | 10:60, 40:61 |
| `durra-mumin-most-people-endings` | p. 220, item 452; Shamela 3580 page 158 | 40:57, 40:59, 40:61 |
| `durra-anam-creator-order` | p. 220, item 453; Shamela 3580 page 158 | 6:102, 40:62 |
| `durra-araf-refuge-hearing-knowing` | p. 222, item 458; Shamela 3580 page 160 | 7:200, 41:36 |
| `durra-fussilat-deferred-word` | p. 222, item 459; Shamela 3580 page 160 | 41:45, 42:14 |
| `durra-fussilat-mercy-after-hardship` | p. 223, item 461; Shamela 3580 page 161 | 11:10, 41:50 |
| `durra-fussilat-disbelief-conjunction` | p. 223, item 462; Shamela 3580 page 161 | 41:52, 46:10 |
| `durra-shura-resolute-affairs` | pp. 223-224, item 463; Shamela 3580 page 161-162 | 31:17, 42:43 |
| `durra-zukhruf-conjecture-endings` | p. 224, item 468; Shamela 3580 page 162 | 43:20, 45:24 |
| `durra-zukhruf-following-fathers` | p. 225, item 469 [printed 419]; Shamela 3580 page 163 | 43:22, 43:23 |
| `durra-zukhruf-returning-to-lord` | p. 225, item 470; Shamela 3580 page 163 | 26:50, 43:14 |
| `durra-al-imran-my-lord` | p. 225, item 471; Shamela 3580 page 163 | 3:51, 19:36, 43:64 |

## Complete numbered-item disposition

| Item | Outcome | Entry |
| --- | --- | --- |
| 386 | corroboration | `durra-yusuf-travel-conjunction` |
| 387 | corroboration | `durra-rum-earlier-nations` |
| 388-390 | corroboration | `durra-rum-signs-endings` |
| 392 | corroboration | `durra-rum-seeing-knowing-provision` |
| 393 | corroboration | `durra-rum-ships-therein` |
| 394 | corroboration | `durra-jathiyah-arrogant-hearer` |
| 395 | added | `burhan-luqman-appointed-term` |
| 396 | added | `burhan-sajdah-day-measure` |
| 398 | corroboration | `durra-sajdah-fire-relative` |
| 399 | corroboration | `durra-taha-former-generations` |
| 401 | added | `burhan-ahzab-truthful-question-reward` |
| 402 | added | `burhan-ahzab-remembering` |
| 403 | added | `burhan-ahzab-wives-address` |
| 404 | added | `burhan-ahzab-divine-precedent` |
| 405 | added | `burhan-ahzab-kana-endings` |
| 406 | corroboration | `durra-saba-heavens-earth-order` |
| 408 | corroboration | `durra-saba-invoke-besides-him` |
| 409 | added | `burhan-saba-sign-number` |
| 410 | added | `burhan-saba-provision-servants` |
| 411 | added | `burhan-saba-earlier-warners` |
| 412 | added | `burhan-saba-questioned-deeds` |
| 413 | corroboration | `durra-sajdah-fire-relative` |
| 414 | corroboration | `durra-araf-sending-winds` |
| 415 | corroboration | `durra-nahl-ships-order` |
| 416 | corroboration | `durra-al-imran-messengers-scriptures` |
| 417 | added | `burhan-fatir-colors-pronouns` |
| 418 | added | `burhan-fatir-aware-seeing` |
| 419 | added | `burhan-fatir-successors-earth` |
| 419 (travel reference) | corroboration | `durra-yusuf-travel-conjunction` |
| 419 (accountability reference) | corroboration | `durra-nahl-accountability` |
| 420 | added | `burhan-fatir-unchanging-precedent` |
| 421 | corroboration | `durra-yasin-farthest-city` |
| 422 | added | `burhan-yasin-single-cry` |
| 423 | added | `burhan-yasin-speech-grief` |
| 424 | added | `burhan-yasin-messengers-confirmed` |
| 426 | corroboration | `durra-saffat-raised-recompensed` |
| 427 | added | `burhan-saffat-turning-to-one-another` |
| 428 | added | `burhan-saffat-criminals-recompense` |
| 429 | added | `burhan-saffat-no-deity` |
| 430 | added | `burhan-saffat-prophetic-greetings` |
| 431 | corroboration | `durra-saffat-reward-good-doers` |
| 432 | added | `burhan-saffat-promised-boy` |
| 433 | added | `burhan-saffat-watch-and-eat` |
| 434 | corroboration | `durra-sad-astonished-speech` |
| 435 | added | `burhan-sad-reminder-sent` |
| 436 | corroboration | `durra-anbiya-job-mercy` |
| 437 | added | `burhan-sad-rhyming-endings` |
| 438 | added | `burhan-sad-adam-creation` |
| 439 | corroboration | `durra-zumar-revealed-to-upon` |
| 440 | corroboration | `durra-zumar-commanded-purpose` |
| 441 | added | `burhan-zumar-sincere-religion` |
| 442 | added | `burhan-zumar-best-deeds` |
| 443 | corroboration | `durra-zumar-evils-earned-done` |
| 444 | corroboration | `durra-hadid-dry-stubble` |
| 445 | corroboration | `durra-zumar-opened-gates` |
| 447 | corroboration | `durra-yusuf-travel-conjunction` |
| 448 | added | `burhan-ghafir-messenger-pronoun` |
| 449 | added | `burhan-ghafir-truth-arrival` |
| 450 | added | `burhan-ghafir-hour-coming` |
| 451 | corroboration | `durra-mumin-most-people-ungrateful` |
| 452 | corroboration | `durra-mumin-most-people-endings` |
| 453 | corroboration | `durra-anam-creator-order` |
| 454 | added | `burhan-ghafir-lord-of-worlds` |
| 455 | added | `burhan-ghafir-losers` |
| 456 | added | `burhan-fussilat-creation-days` |
| 457 | added | `burhan-fussilat-arrival-particle` |
| 458 | corroboration | `durra-araf-refuge-hearing-knowing` |
| 459 | corroboration | `durra-fussilat-deferred-word` |
| 460 | added | `burhan-fussilat-harm-response` |
| 461 | corroboration | `durra-fussilat-mercy-after-hardship` |
| 462 | corroboration | `durra-fussilat-disbelief-conjunction` |
| 463 | corroboration | `durra-shura-resolute-affairs` |
| 464 | added | `burhan-shura-no-protector-way` |
| 466 | added | `burhan-shura-hour-near` |
| 468 | corroboration | `durra-zukhruf-conjecture-endings` |
| 469 [printed 419] | corroboration | `durra-zukhruf-following-fathers` |
| 470 | corroboration | `durra-zukhruf-returning-to-lord` |
| 471 | corroboration | `durra-al-imran-my-lord` |
| 472 | added | `burhan-dukhan-first-death` |
| 473 | added | `burhan-dukhan-chosen-favored` |
| 474 | corroboration | `durra-rum-ships-therein` |
| 477 | added | `burhan-jathiyah-recompense-earned` |
| 478 | corroboration | `durra-zumar-evils-earned-done` |
| 391 | skipped | See skip table |
| 397 | skipped | See skip table |
| 400 | skipped | See skip table |
| 407 | skipped | See skip table |
| 411 (partial) | partial omission; identified comparison retained | See skip table |
| 446 | skipped | See skip table |
| 465 | skipped | See skip table |
| 467 | skipped | See skip table |
| 475 | skipped | See skip table |
| 476 | skipped | See skip table |
| 479 | skipped | See skip table |
| 480 | skipped | See skip table |
| 457 (partial) | partial omission; identified comparison retained | See skip table |

## Judgement calls

- Membership follows the author, not editorial brackets or footnotes. Contextual quotations used only to explain a comparison are not added as members. For example, 37:181 explains the greetings in item 430; the individual prophet-story openings do not become additional greeting members. Likewise the surrounding clauses in item 420 explain the repetition rather than enlarging the group.
- Items 395, 396, 442 and 450 compare narrower sets than the existing Durra families: respectively 31:29 / 39:5, 32:5 / 70:4, 16:96 / 39:35, and 20:15 / 40:59. They are additions, not exact-set corroborations. No extra member was borrowed from Durra.
- Backward references were resolved where the earlier author discussion was identifiable. Item 414 points to the four wind formulas explained in item 128; item 415 to the Nahl/Fatir ship ordering; item 416 to Al Imran/Fatir messenger scriptures; item 419 to item 117 (Anam, Yunus and Fatir successors), the travel discussion already covered here, and Nahl/Fatir accountability; item 438 to item 250 (Baqarah, Hijr and Sad creation); item 453 to item 110 (Anam/Ghafir creator ordering). Earlier pages were consulted only to resolve these in-range references; no out-of-range item was imported.
- The added backward-reference families in items 419 and 438 have no diff: their in-range wording does not explicitly restate a differing term. Short and genuinely unresolved references in items 467 and 475 remain skips.
- Item 386 explicitly includes the other occurrences of the travel formula, so all seven matching occurrences are retained as a corroboration. Item 449 likewise contrasts Ghafir with all other truth-arrival occurrences; a full word-table search of the formula identifies 10:76, 28:48 and 43:30 alongside 40:25.
- Item 411 has one uniquely identifiable village-and-warner counterpart at 43:23. Its additional bare qablaka wording does not identify a unique additional verse, so that part is explicitly omitted.
- Per the requested one-entry-per-numbered-item rule, item 433 retains both its watching pair and appended eating pair in one four-member family. Item 437 retains the six denial-list ayahs and its appended two gazing-companion ayahs in one eight-member family. Their subcomparisons and highlighted terms remain distinct within their member ranges; these are partly overlapping additions rather than exact-set duplicates of Durra.
- The author calls some Ahzab examples elementary and some examples grammatical rather than true mutashabih. They still explicitly compare Quran places (items 401–405, 424 and 472), so they are retained. The grammatical difference in item 472 is a case ending on mawtatuna: the undiacritized QUL cells look identical, but the author explicitly names the distinction.
- Item 456 explicitly compares the two-day wording in 41:9 with the four-day wording in 41:10, explaining that the latter includes the former. It therefore supplies a two-place comparison despite its extended grammatical explanation. Item 477 compares two recompense clauses but names no differing term, so it has no highlight.
- Absence has no invented diff cell. Attached particles use the whole existing app cell. The two alwanuha occurrences in 35:27 are separate ranges in one member, while the multi-token vocatives and Al Yasin cell retain QUL numbering.
- Existing entry order is preserved. New entries are appended within each lowest-member-surah file in minimum-member-ayah order. No book text, raw HTML, database, or helper script remains in the dataset repository.

## Coordinate review and checks

Every new range was obtained by matching its selected phrase to contiguous cells returned by `tools.dataset.read_words` on `~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Every diff was matched within the selected ranges. Repeated words were resolved against those ranges, not by guessing a cell number. All decoded new ranges and highlights were reviewed; the audit below records them. All 26 page numbers were checked against `pages.jsonl`.

- Required validator: `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` → **Validated 337 entries against private word table**.
- Initial pytest run: 27 passed, one failed only because the real-data test expected a sibling `Quran` checkout.
- Required pytest command rerun with a temporary local plugin supplied through `PYTEST_ADDOPTS`, changing only the imported test module’s `WORDS` value to the authorized database path: **28 passed in 8.62s**. The plugin and helper files were removed. No tracked tests were edited.
- All 295 original entries were compared against HEAD as full JSON objects and are unchanged. New member sets were checked against every original member set; none is an exact duplicate. All entries use the requested source reference and are stored under their lowest member surah.
- No README or test changes, build, publication, commit, or push.

## New-cell audit

| Entry | Ayah | Ranges | Decoded phrase | Diff cells | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| `burhan-luqman-appointed-term` | 31:29 | `[[16, 20]]` | كل يجري الى اجل مسمى | `[[18, 18]]` | الى |
| `burhan-luqman-appointed-term` | 39:5 | `[[16, 19]]` | كل يجري لاجل مسمى | `[[18, 18]]` | لاجل |
| `burhan-sajdah-day-measure` | 32:5 | `[[10, 15]]` | في يوم كان مقداره الف سنة | `[]` | — |
| `burhan-sajdah-day-measure` | 70:4 | `[[5, 11]]` | في يوم كان مقداره خمسين الف سنة | `[[9, 9]]` | خمسين |
| `burhan-ahzab-truthful-question-reward` | 33:8 | `[[1, 6]]` | ليسال الصادقين عن صدقهم واعد للكافرين | `[[1, 1], [3, 4], [5, 6]]` | ليسال / عن صدقهم / واعد للكافرين |
| `burhan-ahzab-truthful-question-reward` | 33:24 | `[[1, 6]]` | ليجزي الله الصادقين بصدقهم ويعذب المنافقين | `[[1, 2], [4, 4], [5, 6]]` | ليجزي الله / بصدقهم / ويعذب المنافقين |
| `burhan-ahzab-remembering` | 33:9 | `[[1, 7]]` | يا ايها الذين امنوا اذكروا نعمة الله عليكم | `[[5, 7]]` | نعمة الله عليكم |
| `burhan-ahzab-remembering` | 33:41 | `[[1, 7]]` | يا ايها الذين امنوا اذكروا الله ذكرا كثيرا | `[[5, 7]]` | الله ذكرا كثيرا |
| `burhan-ahzab-wives-address` | 33:28 | `[[1, 6]]` | يا ايها النبي قل لازواجك ان كنتن | `[]` | — |
| `burhan-ahzab-wives-address` | 33:59 | `[[1, 5]]` | يا ايها النبي قل لازواجك وبناتك | `[]` | — |
| `burhan-ahzab-divine-precedent` | 33:38 | `[[11, 17]]` | سنة الله في الذين خلوا من قبل | `[[13, 17]]` | في الذين خلوا من قبل |
| `burhan-ahzab-divine-precedent` | 33:62 | `[[1, 7]]` | سنة الله في الذين خلوا من قبل | `[[3, 7]]` | في الذين خلوا من قبل |
| `burhan-ahzab-divine-precedent` | 40:85 | `[[8, 14]]` | سنت الله التي قد خلت في عباده | `[[10, 14]]` | التي قد خلت في عباده |
| `burhan-ahzab-divine-precedent` | 48:23 | `[[1, 7]]` | سنة الله التي قد خلت من قبل | `[[3, 7]]` | التي قد خلت من قبل |
| `burhan-ahzab-kana-endings` | 33:25 | `[[13, 16]]` | وكان الله قويا عزيزا | `[]` | — |
| `burhan-ahzab-kana-endings` | 33:34 | `[[10, 14]]` | ان الله كان لطيفا خبيرا | `[]` | — |
| `burhan-ahzab-kana-endings` | 33:51 | `[[32, 35]]` | وكان الله عليما حليما | `[]` | — |
| `burhan-ahzab-kana-endings` | 33:52 | `[[20, 25]]` | وكان الله على كل شيء رقيبا | `[]` | — |
| `burhan-saba-sign-number` | 34:9 | `[[23, 29]]` | ان في ذالك لاية لكل عبد منيب | `[[26, 26]]` | لاية |
| `burhan-saba-sign-number` | 34:19 | `[[13, 19]]` | ان في ذالك لايات لكل صبار شكور | `[[16, 16]]` | لايات |
| `burhan-saba-provision-servants` | 34:36 | `[[1, 8]]` | قل ان ربي يبسط الرزق لمن يشاء ويقدر | `[]` | — |
| `burhan-saba-provision-servants` | 34:39 | `[[1, 11]]` | قل ان ربي يبسط الرزق لمن يشاء من عباده ويقدر له | `[[8, 9], [11, 11]]` | من عباده / له |
| `burhan-saba-earlier-warners` | 34:34 | `[[1, 6]]` | وما ارسلنا في قرية من نذير | `[]` | — |
| `burhan-saba-earlier-warners` | 43:23 | `[[2, 9]]` | ما ارسلنا من قبلك في قرية من نذير | `[[4, 5]]` | من قبلك |
| `burhan-saba-questioned-deeds` | 16:93 | `[[14, 17]]` | ولتسالن عما كنتم تعملون | `[[16, 16]]` | كنتم |
| `burhan-saba-questioned-deeds` | 34:25 | `[[6, 9]]` | ولا نسال عما تعملون | `[]` | — |
| `burhan-fatir-colors-pronouns` | 35:27 | `[[12, 13], [19, 20]]` | مختلفا الوانها / مختلف الوانها | `[[13, 13], [20, 20]]` | الوانها / الوانها |
| `burhan-fatir-colors-pronouns` | 35:28 | `[[5, 6]]` | مختلف الوانه | `[[6, 6]]` | الوانه |
| `burhan-fatir-aware-seeing` | 35:31 | `[[12, 16]]` | ان الله بعباده لخبير بصير | `[[13, 13], [15, 15]]` | الله / لخبير |
| `burhan-fatir-aware-seeing` | 42:27 | `[[14, 17]]` | انه بعباده خبير بصير | `[[14, 14], [16, 16]]` | انه / خبير |
| `burhan-fatir-successors-earth` | 6:165 | `[[3, 5]]` | جعلكم خلايف الارض | `[]` | — |
| `burhan-fatir-successors-earth` | 10:14 | `[[2, 5]]` | جعلناكم خلايف في الارض | `[]` | — |
| `burhan-fatir-successors-earth` | 35:39 | `[[3, 6]]` | جعلكم خلايف في الارض | `[]` | — |
| `burhan-fatir-unchanging-precedent` | 17:77 | `[[8, 11]]` | ولا تجد لسنتنا تحويلا | `[[11, 11]]` | تحويلا |
| `burhan-fatir-unchanging-precedent` | 35:43 | `[[17, 26]]` | فلن تجد لسنت الله تبديلا ولن تجد لسنت الله تحويلا | `[[21, 21], [26, 26]]` | تبديلا / تحويلا |
| `burhan-fatir-unchanging-precedent` | 48:23 | `[[8, 12]]` | ولن تجد لسنة الله تبديلا | `[[12, 12]]` | تبديلا |
| `burhan-yasin-single-cry` | 36:29 | `[[1, 5]]` | ان كانت الا صيحة واحدة | `[]` | — |
| `burhan-yasin-single-cry` | 36:53 | `[[1, 5]]` | ان كانت الا صيحة واحدة | `[]` | — |
| `burhan-yasin-speech-grief` | 10:65 | `[[1, 7]]` | ولا يحزنك قولهم ان العزة لله جميعا | `[]` | — |
| `burhan-yasin-speech-grief` | 36:76 | `[[1, 5]]` | فلا يحزنك قولهم انا نعلم | `[]` | — |
| `burhan-yasin-messengers-confirmed` | 36:52 | `[[11, 12]]` | وصدق المرسلون | `[[12, 12]]` | المرسلون |
| `burhan-yasin-messengers-confirmed` | 37:37 | `[[4, 5]]` | وصدق المرسلين | `[[5, 5]]` | المرسلين |
| `burhan-saffat-turning-to-one-another` | 37:27 | `[[1, 5]]` | واقبل بعضهم على بعض يتساءلون | `[[1, 1]]` | واقبل |
| `burhan-saffat-turning-to-one-another` | 37:50 | `[[1, 5]]` | فاقبل بعضهم على بعض يتساءلون | `[[1, 1]]` | فاقبل |
| `burhan-saffat-turning-to-one-another` | 68:30 | `[[1, 5]]` | فاقبل بعضهم على بعض يتلاومون | `[[1, 1]]` | فاقبل |
| `burhan-saffat-criminals-recompense` | 37:34 | `[[1, 4]]` | انا كذالك نفعل بالمجرمين | `[[1, 1]]` | انا |
| `burhan-saffat-criminals-recompense` | 77:18 | `[[1, 3]]` | كذالك نفعل بالمجرمين | `[]` | — |
| `burhan-saffat-no-deity` | 37:35 | `[[3, 9]]` | اذا قيل لهم لا الاه الا الله | `[]` | — |
| `burhan-saffat-no-deity` | 47:19 | `[[1, 6]]` | فاعلم انه لا الاه الا الله | `[[2, 2]]` | انه |
| `burhan-saffat-prophetic-greetings` | 37:79 | `[[1, 5]]` | سلام على نوح في العالمين | `[]` | — |
| `burhan-saffat-prophetic-greetings` | 37:109 | `[[1, 3]]` | سلام على ابراهيم | `[]` | — |
| `burhan-saffat-prophetic-greetings` | 37:120 | `[[1, 4]]` | سلام على موسى وهارون | `[]` | — |
| `burhan-saffat-prophetic-greetings` | 37:130 | `[[1, 3]]` | سلام على ال ياسين | `[]` | — |
| `burhan-saffat-promised-boy` | 15:53 | `[[6, 7]]` | بغلام عليم | `[[7, 7]]` | عليم |
| `burhan-saffat-promised-boy` | 37:101 | `[[2, 3]]` | بغلام حليم | `[[3, 3]]` | حليم |
| `burhan-saffat-promised-boy` | 51:28 | `[[8, 9]]` | بغلام عليم | `[[9, 9]]` | عليم |
| `burhan-saffat-watch-and-eat` | 37:91 | `[[4, 6]]` | فقال الا تاكلون | `[[4, 4]]` | فقال |
| `burhan-saffat-watch-and-eat` | 37:175 | `[[1, 3]]` | وابصرهم فسوف يبصرون | `[[1, 1]]` | وابصرهم |
| `burhan-saffat-watch-and-eat` | 37:179 | `[[1, 3]]` | وابصر فسوف يبصرون | `[[1, 1]]` | وابصر |
| `burhan-saffat-watch-and-eat` | 51:27 | `[[3, 5]]` | قال الا تاكلون | `[[3, 3]]` | قال |
| `burhan-sad-reminder-sent` | 38:8 | `[[1, 5]]` | اانزل عليه الذكر من بيننا | `[[1, 1]]` | اانزل |
| `burhan-sad-reminder-sent` | 54:25 | `[[1, 5]]` | االقي الذكر عليه من بيننا | `[[1, 1]]` | االقي |
| `burhan-sad-rhyming-endings` | 37:48 | `[[1, 4]]` | وعندهم قاصرات الطرف عين | `[[4, 4]]` | عين |
| `burhan-sad-rhyming-endings` | 38:12 | `[[1, 8]]` | كذبت قبلهم قوم نوح وعاد وفرعون ذو الاوتاد | `[[8, 8]]` | الاوتاد |
| `burhan-sad-rhyming-endings` | 38:13 | `[[1, 7]]` | وثمود وقوم لوط واصحاب الايكة اولايك الاحزاب | `[[7, 7]]` | الاحزاب |
| `burhan-sad-rhyming-endings` | 38:14 | `[[1, 7]]` | ان كل الا كذب الرسل فحق عقاب | `[[7, 7]]` | عقاب |
| `burhan-sad-rhyming-endings` | 38:52 | `[[1, 4]]` | وعندهم قاصرات الطرف اتراب | `[[4, 4]]` | اتراب |
| `burhan-sad-rhyming-endings` | 50:12 | `[[1, 7]]` | كذبت قبلهم قوم نوح واصحاب الرس وثمود | `[[7, 7]]` | وثمود |
| `burhan-sad-rhyming-endings` | 50:13 | `[[1, 4]]` | وعاد وفرعون واخوان لوط | `[]` | — |
| `burhan-sad-rhyming-endings` | 50:14 | `[[1, 9]]` | واصحاب الايكة وقوم تبع كل كذب الرسل فحق وعيد | `[[9, 9]]` | وعيد |
| `burhan-sad-adam-creation` | 2:30 | `[[1, 9]]` | واذ قال ربك للملايكة اني جاعل في الارض خليفة | `[]` | — |
| `burhan-sad-adam-creation` | 15:28 | `[[1, 7]]` | واذ قال ربك للملايكة اني خالق بشرا | `[]` | — |
| `burhan-sad-adam-creation` | 38:71 | `[[1, 7]]` | اذ قال ربك للملايكة اني خالق بشرا | `[]` | — |
| `burhan-zumar-sincere-religion` | 39:11 | `[[5, 9]]` | اعبد الله مخلصا له الدين | `[[9, 9]]` | الدين |
| `burhan-zumar-sincere-religion` | 39:14 | `[[2, 6]]` | الله اعبد مخلصا له ديني | `[[6, 6]]` | ديني |
| `burhan-zumar-best-deeds` | 16:96 | `[[11, 15]]` | اجرهم باحسن ما كانوا يعملون | `[[13, 13]]` | ما |
| `burhan-zumar-best-deeds` | 39:35 | `[[8, 12]]` | اجرهم باحسن الذي كانوا يعملون | `[[10, 10]]` | الذي |
| `burhan-ghafir-messenger-pronoun` | 40:22 | `[[1, 5]]` | ذالك بانهم كانت تاتيهم رسلهم | `[[2, 2]]` | بانهم |
| `burhan-ghafir-messenger-pronoun` | 64:6 | `[[1, 5]]` | ذالك بانه كانت تاتيهم رسلهم | `[[2, 2]]` | بانه |
| `burhan-ghafir-truth-arrival` | 10:76 | `[[1, 5]]` | فلما جاءهم الحق من عندنا | `[[3, 3]]` | الحق |
| `burhan-ghafir-truth-arrival` | 28:48 | `[[1, 5]]` | فلما جاءهم الحق من عندنا | `[[3, 3]]` | الحق |
| `burhan-ghafir-truth-arrival` | 40:25 | `[[1, 5]]` | فلما جاءهم بالحق من عندنا | `[[3, 3]]` | بالحق |
| `burhan-ghafir-truth-arrival` | 43:30 | `[[1, 3]]` | ولما جاءهم الحق | `[[3, 3]]` | الحق |
| `burhan-ghafir-hour-coming` | 20:15 | `[[1, 3]]` | ان الساعة اتية | `[[3, 3]]` | اتية |
| `burhan-ghafir-hour-coming` | 40:59 | `[[1, 3]]` | ان الساعة لاتية | `[[3, 3]]` | لاتية |
| `burhan-ghafir-lord-of-worlds` | 40:64 | `[[20, 21]]` | رب العالمين | `[]` | — |
| `burhan-ghafir-lord-of-worlds` | 40:65 | `[[13, 14]]` | رب العالمين | `[]` | — |
| `burhan-ghafir-lord-of-worlds` | 40:66 | `[[19, 20]]` | لرب العالمين | `[]` | — |
| `burhan-ghafir-losers` | 40:78 | `[[30, 32]]` | وخسر هنالك المبطلون | `[[32, 32]]` | المبطلون |
| `burhan-ghafir-losers` | 40:85 | `[[15, 17]]` | وخسر هنالك الكافرون | `[[17, 17]]` | الكافرون |
| `burhan-fussilat-creation-days` | 41:9 | `[[5, 8]]` | خلق الارض في يومين | `[[8, 8]]` | يومين |
| `burhan-fussilat-creation-days` | 41:10 | `[[8, 13]]` | وقدر فيها اقواتها في اربعة ايام | `[[12, 13]]` | اربعة ايام |
| `burhan-fussilat-arrival-particle` | 41:20 | `[[1, 4]]` | حتى اذا ما جاءوها | `[[3, 3]]` | ما |
| `burhan-fussilat-arrival-particle` | 43:38 | `[[1, 3]]` | حتى اذا جاءنا | `[]` | — |
| `burhan-fussilat-harm-response` | 41:49 | `[[7, 11]]` | وان مسه الشر فييوس قنوط | `[[10, 11]]` | فييوس قنوط |
| `burhan-fussilat-harm-response` | 41:51 | `[[8, 13]]` | واذا مسه الشر فذو دعاء عريض | `[[11, 13]]` | فذو دعاء عريض |
| `burhan-shura-no-protector-way` | 42:44 | `[[1, 7]]` | ومن يضلل الله فما له من ولي | `[[7, 7]]` | ولي |
| `burhan-shura-no-protector-way` | 42:46 | `[[10, 16]]` | ومن يضلل الله فما له من سبيل | `[[16, 16]]` | سبيل |
| `burhan-shura-hour-near` | 33:63 | `[[12, 15]]` | لعل الساعة تكون قريبا | `[[14, 14]]` | تكون |
| `burhan-shura-hour-near` | 42:17 | `[[9, 11]]` | لعل الساعة قريب | `[]` | — |
| `burhan-dukhan-first-death` | 37:59 | `[[1, 3]]` | الا موتتنا الاولى | `[[2, 2]]` | موتتنا |
| `burhan-dukhan-first-death` | 44:35 | `[[1, 5]]` | ان هي الا موتتنا الاولى | `[[4, 4]]` | موتتنا |
| `burhan-dukhan-chosen-favored` | 44:32 | `[[1, 6]]` | ولقد اخترناهم على علم على العالمين | `[[3, 4]]` | على علم |
| `burhan-dukhan-chosen-favored` | 45:16 | `[[11, 13]]` | وفضلناهم على العالمين | `[]` | — |
| `burhan-jathiyah-recompense-earned` | 45:14 | `[[10, 14]]` | ليجزي قوما بما كانوا يكسبون | `[]` | — |
| `burhan-jathiyah-recompense-earned` | 45:22 | `[[6, 10]]` | ولتجزى كل نفس بما كسبت | `[]` | — |

## Independent check

I independently read Shamela 3580 pages 139-164, checked the complete numbered-item sequence, decoded every retained range and diff with `tools.dataset.read_words`, compared every claimed exact-set corroboration with the existing entry, and verified that all pre-existing JSON objects remain exactly equal as parsed JSON objects. The final tracked diff contains additions only; the five new surah files contain only new entries.

### Entry results

| Final entry | Result |
| --- | --- |
| `burhan-luqman-appointed-term` | OK — item 395 set, ranges, preposition cells, and locator confirmed. |
| `burhan-sajdah-day-measure` | OK — item 396 pair and the added `خمسين` cell confirmed. |
| `burhan-ahzab-truthful-question-reward` | OK — item 401 set and all explicitly named contrasts confirmed. |
| `burhan-ahzab-remembering` | OK — item 402 pair, tails, and highlights confirmed. |
| `burhan-ahzab-wives-address` | OK — item 403 pair and ranges confirmed; no unsupported diff. |
| `burhan-ahzab-divine-precedent` | OK — item 404's two Ahzab places, Fath, and Ghafir confirmed with the named clause differences. |
| `burhan-ahzab-kana-endings` | OK — item 405's four Ahzab conclusions confirmed; no unsupported diff. |
| `burhan-saba-sign-number` | OK — item 409 singular/plural pair and diff confirmed. |
| `burhan-saba-provision-servants` | OK — item 410 pair and the named `من عباده` / `له` additions confirmed. |
| `burhan-saba-earlier-warners` | OK — item 411's uniquely pinned 34:34 / 43:23 pair confirmed; the unresolved bare `قبلك` reference remains omitted. |
| `burhan-saba-questioned-deeds` | OK — item 412's uniquely matching 16:93 / 34:25 pair and `كنتم` diff confirmed. |
| `burhan-fatir-colors-pronouns` | OK — item 417's two feminine ranges in 35:27 and masculine range in 35:28 confirmed. |
| `burhan-fatir-aware-seeing` | OK — item 418 pair and both named differences confirmed. |
| `burhan-fatir-successors-earth` | OK — item 419's backward reference resolves exactly to the three places in item 117; no current-page diff was inferred. |
| `burhan-fatir-unchanging-precedent` | OK — item 420 three-place set, ranges, and `تبديلا` / `تحويلا` highlights confirmed. |
| `burhan-yasin-single-cry` | OK — item 422's two identical occurrences confirmed. |
| `burhan-yasin-speech-grief` | OK — item 423 Yunus/Yasin pair and ranges confirmed; no unsupported diff. |
| `burhan-yasin-messengers-confirmed` | OK — item 424 grammatical contrast and cells confirmed. |
| `burhan-saffat-turning-to-one-another` | OK — item 427's two Saffat places and Qalam place confirmed; only the named conjunction cell is highlighted. |
| `burhan-saffat-criminals-recompense` | OK — item 428 pair and added pronoun cell confirmed. |
| `burhan-saffat-no-deity` | OK — item 429 pair and added `أنه` cell confirmed. |
| `burhan-saffat-prophetic-greetings` | OK — item 430's four actual greeting verses confirmed; explanatory non-greeting illustrations remain excluded. |
| `burhan-saffat-promised-boy` | OK — item 432's three announcements and `حليم` / `عليم` cells confirmed. |
| `burhan-saffat-eating-question` | Changed — split from former `burhan-saffat-watch-and-eat`; item 433 compares 37:91 only with 51:27 in this subcomparison. |
| `burhan-saffat-watch-pronoun` | Changed — split from former `burhan-saffat-watch-and-eat`; item 433 separately compares 37:175 with 37:179. |
| `burhan-sad-reminder-sent` | OK — item 435 pair, reordered phrase ranges, verb cells, and locator confirmed. |
| `burhan-sad-gazing-companions` | Changed — former `burhan-sad-rhyming-endings` improperly joined two independent comparisons; the new entry retains only item 437's 37:48 / 38:52 pair and its named endings. |
| `burhan-sad-adam-creation` | OK — item 438's backward reference resolves exactly to the three places in item 250; no current-page diff was inferred. |
| `burhan-zumar-sincere-religion` | OK — item 441 pair and `الدين` / `ديني` cells confirmed. |
| `burhan-zumar-best-deeds` | OK — item 442 explicitly pins 16:96 against 39:35; relative-pronoun cells confirmed. |
| `burhan-ghafir-messenger-pronoun` | OK — item 448 pair, page span, and pronoun cells confirmed. |
| `burhan-ghafir-truth-arrival` | Changed — removed 43:30. Item 449 quotes the `فلما ... من عندنا` formula, whose other two places are 10:76 and 28:48; 43:30 has `ولما` and lacks `من عندنا`. The final three-member set and `الحق` / `بالحق` cells are confirmed. |
| `burhan-ghafir-hour-coming` | OK — item 450 explicitly names Taha and Ghafir; lam cells confirmed. |
| `burhan-ghafir-lord-of-worlds` | OK — item 454's three consecutive Ghafir endings confirmed. |
| `burhan-ghafir-losers` | OK — item 455 pair and final noun cells confirmed. |
| `burhan-fussilat-creation-days` | OK — item 456's two explicitly compared places and number cells confirmed. |
| `burhan-fussilat-arrival-particle` | OK after evidence wording correction — item 457 explicitly names Zukhruf and the added `ما`; the earlier claim that both quoted forms were readings of one verse was not established by the page and was removed. The unresolved `وغيره` reference remains conservatively omitted. |
| `burhan-fussilat-harm-response` | OK — item 460 pair and explicitly contrasted response tails confirmed. |
| `burhan-shura-no-protector-way` | OK — item 464 pair and `ولي` / `سبيل` cells confirmed. |
| `burhan-shura-hour-near` | OK — item 466 pair and added `تكون` cell confirmed. |
| `burhan-dukhan-first-death` | OK — item 472 pair and explicitly named grammatical distinction confirmed despite identical undiacritized cell text. |
| `burhan-dukhan-chosen-favored` | OK — item 473 pair, page span, and named `على علم` addition confirmed. |
| `burhan-jathiyah-recompense-earned` | OK — item 477's two clauses confirmed; the author names no differing word, so no diff is retained. |

The former IDs `burhan-saffat-watch-and-eat` and `burhan-sad-rhyming-endings` were removed because each mixed two unrelated subcomparisons. No retained entry contains a passing illustration as a member.

### Corroborations

All 36 originally claimed corroborations were checked against both the Burhan item and the existing member set and retained as exact-set matches: `durra-yusuf-travel-conjunction`, `durra-rum-earlier-nations`, `durra-rum-signs-endings`, `durra-rum-seeing-knowing-provision`, `durra-rum-ships-therein`, `durra-jathiyah-arrogant-hearer`, `durra-sajdah-fire-relative`, `durra-taha-former-generations`, `durra-saba-heavens-earth-order`, `durra-saba-invoke-besides-him`, `durra-araf-sending-winds`, `durra-nahl-ships-order`, `durra-al-imran-messengers-scriptures`, `durra-nahl-accountability`, `durra-yasin-farthest-city`, `durra-saffat-raised-recompensed`, `durra-saffat-reward-good-doers`, `durra-sad-astonished-speech`, `durra-anbiya-job-mercy`, `durra-zumar-revealed-to-upon`, `durra-zumar-commanded-purpose`, `durra-zumar-evils-earned-done`, `durra-hadid-dry-stubble`, `durra-zumar-opened-gates`, `durra-mumin-most-people-ungrateful`, `durra-mumin-most-people-endings`, `durra-anam-creator-order`, `durra-araf-refuge-hearing-knowing`, `durra-fussilat-deferred-word`, `durra-fussilat-mercy-after-hardship`, `durra-fussilat-disbelief-conjunction`, `durra-shura-resolute-affairs`, `durra-zukhruf-conjecture-endings`, `durra-zukhruf-following-fathers`, `durra-zukhruf-returning-to-lord`, and `durra-al-imran-my-lord`. Their locators are correct.

Added `durra-sad-denying-nations` with locator `p. 217, item 437; Shamela 3580 page 155`: the six denial-list ayahs separated from the former mixed new family are exactly the existing Durra entry's member set. The corroboration file therefore finishes with 37 items; none of its original items was removed.

### Missed-item scan and final checks

No numbered item was missed entirely. Pages 139-164 contain 94 numbered items, 386-480 with no item 425; the standalone verse numbers 4, 105, and 46 are not item numbers. The 11 full skips and the unresolved portions of items 411 and 457 remain justified after re-reading. Items 433 and 437 each contain two distinct comparisons and are now represented without merging unrelated phrases.

- Final new entries: 43 verified entries (33 pairs, 10 families), 99 member records.
- Diff disposition: 34 entries with Burhan-evidenced diffs; 9 without diffs.
- Exact-set corroborations: 37.
- Repository total: 338 entries; all 295 pre-change entries remain unchanged.
- Required validator: `Validated 338 entries against private word table`.
- Required pytest command first produced the permitted sibling-checkout-path-only failure (27 passed, 1 failed). With a temporary local plugin pointing only the imported test module's `WORDS` constant to the authorized database, the same command produced `28 passed in 8.70s`. The temporary plugin was removed and no tracked test was edited.
- `git diff --check` passes. Tracked data diffs have zero deleted lines and contain only appended new entries; no code, tests, book text, helper, build, publication, commit, or push was added.

---

## Burhan al-Karmani — pages 165–196 (b7)

Reviewed the complete assigned author text, Shamela 3580 page IDs 165–196, printed pp. 227–258, from Muhammad (al-Qital) through al-Nas. Edition: تحقيق عبد القادر أحمد عطا، مراجعة وتعليق أحمد عبد التواب عوض، دار الفضيلة. All 32 printed page numbers were checked against both pages.jsonl and the raw HTML citation metadata.

## Counts

- 109 visibly numbered discussions, plus the unnumbered follow-up occupying the expected item 579: **110 review units** (logical items 481–590). Item 554 is misprinted as 544; both the actual earlier 544 and this misnumbered item are separately accounted for.
- **46 new verified entries**, 181 member records, in 39 data files. 25 new entries have book-evidenced diffs.
- **42 corroborations** of exact pre-existing ayah sets, written to `corr-b7.json`. All 295 pre-existing entries, including owner and Durra entries, remain structurally identical to HEAD.
- **21 skipped discussions**, listed below. One further discussion (532) is combined with 494 because both address the same two places. Thus 46 + 42 + 21 + 1 = 110.
- The incomplete opening sentence of retained item 589 is also left unresolved; its explicit four-evil comparison is included. This is a partial omission, separate from the 21 wholly skipped discussions.
- Final worktree dataset: 341 entries. No build, publication, commit, or push.

## Every skipped discussion

| Item | Locator | Reason |
| --- | --- | --- |
| 481 | p. 227, item 481; Shamela 3580 page 165 | The main contrast is nuzzilat/unzilat within 47:20, not two ayahs. The earlier forms in the chapter are explanatory support. |
| 485 | p. 228, item 485; Shamela 3580 page 166 | Explains the unique plural kadhalikum at 48:15 and names no second Quran place. |
| 497 | p. 230, item 497; Shamela 3580 page 168 | General observation about the warnings in four narratives; no specific repeated wording or compared verses are identified. |
| 506 | p. 233, item 506; Shamela 3580 page 171 | Explains huwa in 57:12 but does not identify a contrasting place; many victory formulas occur elsewhere. |
| 512 | p. 234, item 512; Shamela 3580 page 172 | Explains the fa in 58:8; no second place is identified. |
| 513 | p. 235, item 513; Shamela 3580 page 173 | Explains the absent fa before ulaika at 58:17 through surrounding clauses; it does not identify another version of the compared formula. |
| 516 | p. 235, item 516; Shamela 3580 page 173 | Both compared phrases occur within 60:1; the schema requires at least two distinct ayah members. |
| 520 | p. 236, item 520; Shamela 3580 page 174 | Single-verse grammatical explanation of 61:12; the unnamed alternatives with min or khalidin cannot be pinned to a unique compared place. |
| 526 | p. 238, item 526; Shamela 3580 page 176 | Explains the adjectives and final conjunction within 66:5, without another compared ayah. |
| 530 | p. 239, item 530; Shamela 3580 page 177 | Counts the nine consecutive attributes in 68:10-13 to reject the grammatical claim about a conjunction; it does not compare similar Quran passages. |
| 539 | p. 242, item 539; Shamela 3580 page 180 | Both repeated reading commands occur within 73:20; no second distinct ayah member. |
| 557 | p. 248, item 557; Shamela 3580 page 186 | Single-verse grammatical explanation of 85:11, expressly described as having no parallel. |
| 558 | p. 248, item 558; Shamela 3580 page 186 | The repeated respite commands and rawayda all occur within 86:17; no second distinct ayah. |
| 561 | p. 249, item 561; Shamela 3580 page 187 | Remarks on conjunctions and dependent phrases in 88:14-15 and 88:18-19, with an unspecified backward reference; no definite second similar passage is identified. |
| 564 | p. 250, item 564; Shamela 3580 page 188 | Single-verse explanation of the singular ashqaha in 91:12. |
| 573 | p. 253, item 573; Shamela 3580 page 191 | Counts three oaths and three responses in al-Adiyat but does not identify a repeated or similar phrase to compare. |
| 578 | p. 254, item 578; Shamela 3580 page 192 | Exegesis of 103:1-3 naming purported referents, without a repeated Quran phrase comparison. |
| 579 (unnumbered) | pp. 254-255, item 579 (unnumbered); Shamela 3580 page 192-193 | The unnumbered follow-up compares the two tawasaw clauses within 103:3, not distinct ayahs. |
| 580 | p. 255, item 580; Shamela 3580 page 193 | Single-verse syntactic analysis of alladhi jama at 104:2; no comparison of two Quran places. |
| 586 | p. 256, item 586; Shamela 3580 page 194 | Explanation of the name and implied response of Surat al-Nasr, without a repeated-passage comparison. |
| 587 | p. 257, item 587; Shamela 3580 page 195 | Both tabbat and tabba occur within 111:1; no second distinct ayah member. |
| 589, incomplete opening only | p. 257, item 589; Shamela 3580 page 195 | The statement about five surah openings omits the word being discussed. No extra opening-family membership is inferred. The four explicitly repeated min sharr clauses are retained. |

## Added entries

“Diff” below means a Burhan-evidenced highlight in the new entry. Every range and diff was matched uniquely to contiguous cells returned by `tools.dataset.read_words`; coordinates were not guessed.

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| burhan-muhammad-guidance-clear | p. 227, item 482; Shamela 3580 page 165 | 47:25, 47:32 | no |
| burhan-fath-knowing-mighty | p. 227, item 483; Shamela 3580 page 165 | 48:4, 48:7, 48:19 | yes |
| burhan-hujurat-addresses | p. 228, item 486; Shamela 3580 page 166 | 49:1, 49:2, 49:6, 49:11, 49:12, 49:13 | yes |
| burhan-tur-repeated-challenges | p. 229, item 492; Shamela 3580 page 167 | 52:30, 52:32, 52:33, 52:35, 52:36, 52:37, 52:38, 52:39, 52:40, 52:41, 52:42, 52:43 | no |
| burhan-tur-circulating-servants | pp. 229-230, item 493; Shamela 3580 page 167-168 | 52:24, 56:17, 76:19 | yes |
| burhan-tur-patience-command | pp. 230-239, items 494, 532; Shamela 3580 page 168-177 | 52:48, 68:48 | yes |
| burhan-najm-authority | p. 230, item 496; Shamela 3580 page 168 | 7:71, 12:40, 53:23 | yes |
| burhan-waqiah-three-companies | pp. 231-232, item 501; Shamela 3580 page 169-170 | 56:8, 56:9, 56:10 | yes |
| burhan-waqiah-ordered-signs | p. 232, item 502; Shamela 3580 page 170 | 56:58, 56:60, 56:63, 56:65, 56:68, 56:70, 56:71, 56:73 | no |
| burhan-hadid-glorification-forms | p. 232, item 503; Shamela 3580 page 170 | 17:1, 57:1, 59:1, 61:1, 62:1, 64:1, 87:1 | yes |
| burhan-hadid-repeated-relative | pp. 232-233, item 504; Shamela 3580 page 170-171 | 57:1, 59:1, 59:24, 61:1, 62:1, 64:1 | yes |
| burhan-hadid-messengers | p. 233, item 507; Shamela 3580 page 171 | 57:25, 57:26 | yes |
| burhan-hadid-calamity | pp. 233-234, item 509; Shamela 3580 page 171-172 | 57:22, 64:11 | yes |
| burhan-mujadilah-zihar | p. 234, item 510; Shamela 3580 page 172 | 58:2, 58:3 | yes |
| burhan-hashr-restored-property | p. 235, item 514; Shamela 3580 page 173 | 59:6, 59:7 | yes |
| burhan-saff-invented-lie | p. 236, item 518; Shamela 3580 page 174 | 6:21, 6:93, 6:144, 7:37, 10:17, 11:18, 18:15, 29:68, 61:7 | yes |
| burhan-jumuah-wishing-death | p. 236, item 521; Shamela 3580 page 174 | 2:95, 62:7 | yes |
| burhan-mulk-return-gaze | p. 238, item 528; Shamela 3580 page 176 | 67:3, 67:4 | no |
| burhan-qalam-turning-to-one-another | p. 239, item 531; Shamela 3580 page 177 | 37:27, 37:50, 68:30 | yes |
| burhan-haqqah-book-received | pp. 239-240, item 533; Shamela 3580 page 177-178 | 69:19, 69:25 | yes |
| burhan-maarij-believer-qualities | pp. 240-241, item 535; Shamela 3580 page 178-179 | 23:1, 23:2, 23:3, 23:4, 23:5, 23:6, 23:7, 23:8, 23:9, 70:22, 70:23, 70:24, 70:25, 70:26, 70:27, 70:28, 70:29, 70:30, 70:31, 70:32, 70:33, 70:34 | yes |
| burhan-nuh-speech-conjunction | p. 241, item 536; Shamela 3580 page 179 | 71:21, 71:26 | yes |
| burhan-jinn-repeated-anna | pp. 241-242, item 538; Shamela 3580 page 179-180 | 72:3, 72:4, 72:5, 72:6, 72:7, 72:8, 72:9, 72:10, 72:11, 72:12, 72:13, 72:14 | no |
| burhan-muddaththir-reminder-gender | p. 242, item 541; Shamela 3580 page 180 | 74:54, 80:11 | yes |
| burhan-qiyamah-oaths | p. 243, item 542; Shamela 3580 page 181 | 75:1, 75:2 | no |
| burhan-insan-drink-mixtures | p. 244, item 546; Shamela 3580 page 182 | 76:5, 76:17 | yes |
| burhan-infitar-day-of-judgment | p. 247, item 553; Shamela 3580 page 185 | 82:17, 82:18 | no |
| burhan-mutaffifin-inscribed-records | p. 247, item 554 (printed 544); Shamela 3580 page 185 | 83:7, 83:8, 83:9, 83:10, 83:18, 83:19, 83:20, 83:21 | yes |
| burhan-ala-name-and-creation | p. 248, item 559; Shamela 3580 page 186 | 87:1, 87:2, 96:1, 96:2 | yes |
| burhan-ghashiyah-faces | p. 249, item 560; Shamela 3580 page 187 | 88:2, 88:8 | no |
| burhan-fajr-trial | p. 249, item 562; Shamela 3580 page 187 | 89:15, 89:16 | yes |
| burhan-layl-ease-hardship | p. 250, item 565; Shamela 3580 page 188 | 92:7, 92:10 | yes |
| burhan-duha-three-commands | pp. 250-251, item 566; Shamela 3580 page 188-189 | 93:9, 93:10, 93:11 | no |
| burhan-alaq-reading-creation-teaching | p. 252, item 569; Shamela 3580 page 190 | 96:1, 96:2, 96:3, 96:4, 96:5 | no |
| burhan-qadr-night-repetition | p. 252, item 570; Shamela 3580 page 190 | 97:1, 97:2, 97:3 | no |
| burhan-bayyinah-repeated-names | p. 253, item 571; Shamela 3580 page 191 | 98:1, 98:4, 98:6, 98:7 | no |
| burhan-zalzalah-deed-weight | p. 253, item 572; Shamela 3580 page 191 | 99:7, 99:8 | yes |
| burhan-qariah-scales | p. 253, item 574; Shamela 3580 page 191 | 101:6, 101:8 | no |
| burhan-takathur-three-rebukes | pp. 253-254, item 575; Shamela 3580 page 191-192 | 102:3, 102:4, 102:5 | no |
| burhan-takathur-seeing-hell | p. 254, item 577; Shamela 3580 page 192 | 102:6, 102:7 | no |
| burhan-fil-divine-action | p. 255, item 581; Shamela 3580 page 193 | 89:6, 105:1 | no |
| burhan-quraysh-ilaf | p. 255, item 582; Shamela 3580 page 193 | 106:1, 106:2 | no |
| burhan-maun-repeated-relative | p. 255, item 583; Shamela 3580 page 193 | 107:5, 107:6 | no |
| burhan-kawthar-emphasis | p. 256, item 584; Shamela 3580 page 194 | 108:1, 108:3 | no |
| burhan-ikhlas-divine-name | p. 257, item 588; Shamela 3580 page 195 | 112:1, 112:2 | no |
| burhan-falaq-four-evils | p. 257, item 589; Shamela 3580 page 195 | 113:2, 113:3, 113:4, 113:5 | no |

## Corroborations

These exact ayah-set matches were not inserted or edited. Each member was checked against the word table. The diff column describes the unchanged existing entry; no Burhan highlight was applied to it.

| Entry id | Burhan locator | Members | Existing diff yes/no |
| --- | --- | --- | --- |
| durra-maidah-who-can-avert | pp. 227-228, item 484; Shamela 3580 page 165-166 | 5:17, 48:11 | yes |
| durra-sad-astonished-speech | p. 228, item 487; Shamela 3580 page 166 | 38:4, 50:2 | yes |
| durra-qaf-companion-said | pp. 228-229, item 488; Shamela 3580 page 166-167 | 50:23, 50:27 | yes |
| durra-qaf-sunset | p. 229, item 489; Shamela 3580 page 167 | 20:130, 50:39 | yes |
| durra-dhariyat-gardens | p. 229, item 490; Shamela 3580 page 167 | 51:15, 51:16, 52:17, 52:18 | no |
| durra-dhariyat-clear-warner | p. 229, item 491; Shamela 3580 page 167 | 51:50, 51:51 | no |
| durra-najm-following-conjecture | p. 230, item 495; Shamela 3580 page 168 | 53:23, 53:28 | yes |
| durra-qamar-ad-warning | p. 230, item 498; Shamela 3580 page 168 | 54:18, 54:21 | no |
| durra-rahman-balance | p. 231, item 499; Shamela 3580 page 169 | 55:7, 55:8, 55:9 | no |
| durra-rahman-repeated-favors | p. 231, item 500; Shamela 3580 page 169 | 55:13, 55:16, 55:18, 55:21, 55:23, 55:25, 55:28, 55:30, 55:32, 55:34, 55:36, 55:38, 55:40, 55:42, 55:45, 55:47, 55:49, 55:51, 55:53, 55:55, 55:57, 55:59, 55:61, 55:63, 55:65, 55:67, 55:69, 55:71, 55:73, 55:75, 55:77 | no |
| durra-hadid-sovereignty | p. 233, item 505; Shamela 3580 page 171 | 57:2, 57:5 | yes |
| durra-hadid-dry-stubble | p. 233, item 508; Shamela 3580 page 171 | 39:21, 57:20 | yes |
| durra-mujadilah-punishment | p. 234, item 511; Shamela 3580 page 172 | 58:4, 58:5 | yes |
| durra-hashr-understanding-reason | p. 235, item 515; Shamela 3580 page 173 | 59:13, 59:14 | yes |
| durra-mumtahanah-example | p. 236, item 517; Shamela 3580 page 174 | 60:4, 60:6 | no |
| durra-baraah-extinguishing-light | p. 236, item 519; Shamela 3580 page 174 | 9:32, 61:8 | yes |
| durra-munafiqun-understanding-knowledge | pp. 236-237, item 522; Shamela 3580 page 174-175 | 63:7, 63:8 | yes |
| durra-taghabun-repeated-relative | p. 237, item 523; Shamela 3580 page 175 | 64:1, 64:4 | yes |
| durra-taghabun-remission | p. 237, item 524; Shamela 3580 page 175 | 64:9, 65:11 | yes |
| durra-talaq-rewards-of-piety | pp. 237-238, item 525; Shamela 3580 page 175-176 | 65:2, 65:3, 65:4, 65:5 | yes |
| durra-anbiya-mary-breath | p. 238, item 527; Shamela 3580 page 176 | 21:91, 66:12 | yes |
| durra-mulk-two-threats | p. 239, item 529; Shamela 3580 page 177 | 67:16, 67:17 | yes |
| durra-haqqah-believing-remembering | p. 240, item 534; Shamela 3580 page 178 | 69:41, 69:42 | yes |
| durra-nuh-increase | p. 241, item 537; Shamela 3580 page 179 | 71:24, 71:28 | yes |
| durra-muddaththir-repeated-estimate | p. 242, item 540; Shamela 3580 page 180 | 74:18, 74:19, 74:20 | no |
| durra-qiyamah-moon-repetition | p. 243, item 543; Shamela 3580 page 181 | 75:8, 75:9 | no |
| durra-qiyamah-repeated-warning | pp. 243-244, item 544; Shamela 3580 page 181-182 | 75:34, 75:35 | no |
| durra-insan-circulating | p. 244, item 545; Shamela 3580 page 182 | 76:15, 76:19 | yes |
| durra-mursalat-repeated-woe | pp. 244-245, item 547; Shamela 3580 page 182-183 | 77:15, 77:19, 77:24, 77:28, 77:34, 77:37, 77:40, 77:45, 77:47, 77:49 | no |
| durra-naba-repeated-warning | p. 245, item 548; Shamela 3580 page 183 | 78:4, 78:5 | no |
| durra-naba-recompense | p. 245, item 549; Shamela 3580 page 183 | 78:26, 78:36 | yes |
| durra-naziat-overwhelming-cry | pp. 245-246, item 550; Shamela 3580 page 183-184 | 79:34, 80:33 | yes |
| durra-takwir-seas | p. 246, item 551; Shamela 3580 page 184 | 81:6, 82:3 | yes |
| durra-takwir-soul-knows | p. 246, item 552; Shamela 3580 page 184 | 81:14, 82:5 | yes |
| durra-inshiqaq-obedience | p. 247, item 555; Shamela 3580 page 185 | 84:2, 84:5 | no |
| durra-inshiqaq-denial | p. 247, item 556; Shamela 3580 page 185 | 84:22, 85:19 | yes |
| durra-balad-this-city | pp. 249-250, item 563; Shamela 3580 page 187-188 | 90:1, 90:2 | no |
| durra-sharh-ease | p. 251, item 567; Shamela 3580 page 189 | 94:5, 94:6 | no |
| durra-balad-human-creation | p. 251, item 568; Shamela 3580 page 189 | 90:4, 95:4 | yes |
| durra-takathur-repeated-warning | p. 254, item 576; Shamela 3580 page 192 | 102:3, 102:4 | no |
| durra-kafirun-worship | p. 256, item 585; Shamela 3580 page 194 | 109:2, 109:3, 109:4, 109:5 | no |
| durra-nas-repeated-people | pp. 257-258, item 590; Shamela 3580 page 195-196 | 114:1, 114:2, 114:3, 114:5, 114:6 | no |

## Judgment calls

- Exact ayah sets determine corroboration even when the compared ranges or highlighted terms differ. Partial overlaps remain separate entries. Existing entry order is preserved; additions follow the author’s item order in each lowest-surah file.
- Item 483 explicitly discusses three occurrences of the closing formula, so 48:19 joins 48:4 and 48:7. This is larger than the existing Durra pair.
- Item 486’s supplied opening quotation is inconsistent with its count. The five believer addresses and sixth universal address uniquely resolve to 49:1, 2, 6, 11, 12 and 13. The addressee words are the explicitly contrasted terms.
- Item 492 has fifteen am cells across twelve ayahs (52:30, 32, 33, 35–43). The doubled cells occur in 52:32, 35 and 37. Ayahs 31 and 34 have no am and are not members.
- Items 494 and 532 identify the al-Tur/al-Qalam waw/fa command pair and are combined. The similar but unmentioned 76:24 is excluded. The shared source locator spans the two item pages; member diff evidence identifies the relevant individual page.
- Terse backward references were checked against the earlier author discussions solely to resolve the assigned items: 487 → 434 (38:4/50:2); 508 → 444 (39:21/57:20); 519 → 175 (9:32/61:8); 527 → 314 (21:91/66:12); 531 → 427 (37:27/37:50/68:30). No additional out-of-range item was imported.
- Item 501 expressly identifies an omitted interrogative ma in the third company description. Only the two present ma cells receive diffs; nothing is fabricated for the omission.
- Item 502 includes the four questions and the four quoted follow-ups; unlike the Durra entry it does not add the intervening creator questions. Item 503 includes the noun and imperative forms explicitly named alongside the past and present verbs.
- Item 504 explicitly compares the al-Hadid opening and al-Hashr ending with the other glorification openings. Its reference to five other surahs is inconsistent with the four identifiable opening formulas; no fifth place is invented. Creation and sovereignty verses are explanatory context.
- Item 518’s general comparison of the man azlam formula includes 18:15, which the existing Durra family lacks. Sentences with iftara ala Allah but without the compared man azlam construction are excluded.
- Item 535 compares the opening believer qualities as sequences, including both prayer clauses. The full stated sequences, 23:1–9 and 70:22–34, are retained; only the expressly added testimony clause receives a diff. The reward verses are not members.
- Item 538 uses the twelve stated anna/annahu clauses in 72:3–14. The app’s Hafs cells are retained without importing distinctions between alternative readings as lexical diffs.
- Item 546 compares the two drink-mixture formulas. The mention of Salsabil explains the second spring rather than supplying a third mixture formula.
- Item 554 (printed 544) quotes both complete record sequences, so its membership is broader than the existing Durra inscribed-book group. The locator preserves the numbering anomaly.
- Item 569 combines the three repeated themes (reading, creation and teaching) in one five-ayah entry. Item 571 similarly retains both explicitly named repeated nouns in one family, following the one-entry-per-item instruction.
- Repeated words and whole clauses receive no inferred diff merely because their contexts differ. Attached conjunctions use the complete app cell. Supporting citations and illustrative context are not automatically additional members.

## Validation and preservation

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 341 entries against private word table**.
- `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: the first run produced 27 passes and the expected missing sibling word-database failure. The rerun used `PYTEST_PLUGINS=b7_pytest_paths` to set the existing test module’s `WORDS` variable to the supplied database: **28 passed in 10.04s**. The temporary plugin was removed afterward; tracked tests were not edited.
- Compared every pre-existing entry with `git show HEAD:data/NNN.json`: all 295 are unchanged. Confirmed every new id is unique, every corroboration has exactly the existing member set, all new entries use the requested source reference and verified status, and every logical item 481–590 has a disposition.
- New entry ranges and highlighted cells were decoded from `tools.dataset.read_words` and reviewed against the source-selected phrases. The final validator confirms cell existence, inclusive bounds, source references and lowest-surah placement.
- Temporary import and audit files were removed. The worktree changes are data JSON additions only; no source book text, raw HTML, database, README or test changes are retained.

## Independent check

Independently checked every logical item 481–590 against `pages.jsonl` pages 165–196, decoded every retained range and diff from the supplied QUL word table, and rechecked every locator. The initial additions were not accepted on trust. Four grouping problems and four incomplete conjunction highlights were corrected. The pre-existing 295 entries remain structurally identical to `HEAD`; tracked-file changes are append-only and the new surah files contain only Burhan additions.

### Entry results

| Final entry | Independent result |
| --- | --- |
| `burhan-jumuah-wishing-death` | OK — item 521 compares only 2:95 / 62:7; the highlighted attached particles are the expressly explained `lan` / `la` contrast. |
| `burhan-saff-invented-lie` | OK — all nine and only the exact `man azlam mimman iftara ala Allah` places are retained; item 518 expressly contrasts definite `al-kadhib` with indefinite `kadhiban`. |
| `burhan-najm-authority` | OK — 7:71, 12:40 and 53:23 exhaust the quoted formula; `nazzala` / `anzala` is the named difference. |
| `burhan-hadid-glorification-forms` | OK — the named verbal noun, past, present and imperative forms resolve to the seven retained places. |
| `burhan-qalam-turning-to-one-another` | OK — item 531's backward reference to item 427 confirms 37:27, 37:50 and 68:30, with only the named waw/fa cell highlighted. |
| `burhan-muhammad-guidance-clear` | OK — item 482 directly compares 47:25 / 47:32; the shared quoted phrase is covered and no unsupported continuation diff is asserted. |
| `burhan-fath-knowing-mighty` | OK — item 483 explicitly identifies 48:4 and the two later `azizan hakiman` endings at 48:7 / 48:19. |
| `burhan-hujurat-addresses` | OK — the five believer addresses and sixth universal address uniquely resolve to 49:1, 2, 6, 11, 12 and 13. |
| `burhan-tur-repeated-challenges` | OK — fifteen `am` cells occur in the twelve retained ayahs; 52:31 and 52:34 contain none and are correctly excluded. |
| `burhan-tur-circulating-servants` | CHANGED — 56:17 now also highlights its `yatufu` cell. Item 493 expressly contrasts `wa-yatufu` at 52:24 / 76:19 with `yatufu` without waw at 56:17, so all three corresponding app cells require diffs. |
| `burhan-tur-patience-command` | OK — items 494 and 532 are the two halves of the exact 52:48 / 68:48 waw/fa comparison; the similar but unmentioned 76:24 remains excluded. |
| `burhan-waqiah-three-companies` | OK — item 501 names all three companies and the omitted interrogative `ma`; only the two present `ma` cells are highlighted. |
| `burhan-waqiah-ordered-signs` | OK — the four questions and their four expressly quoted follow-ups are all retained; intervening creator questions are not. |
| `burhan-hadid-messengers` | CHANGED — 57:25 now highlights `laqad` as well as 57:26's `wa-laqad`; item 507 contrasts the initial clause with the conjunctive clause. |
| `burhan-hadid-calamity` | OK — item 509 directly contrasts the detailed 57:22 calamity clause with the general 64:11 clause, and the quoted differing tails are correctly highlighted. |
| `burhan-mujadilah-zihar` | OK — only 58:2 / 58:3; the expressly added `minkum` is highlighted only where present. |
| `burhan-hashr-restored-property` | CHANGED — 59:7 now also highlights its opening `ma`; item 514 expressly contrasts `wa-ma afa` with `ma afa` without waw. |
| `burhan-mulk-return-gaze` | OK — item 528 compares exactly 67:3 / 67:4; no lexical diff is inferred from its count explanation. |
| `burhan-haqqah-book-received` | OK — item 533 explicitly contrasts the fa and waw openings at 69:19 / 69:25; both cells are highlighted. |
| `burhan-nuh-speech-conjunction` | CHANGED — 71:21 now highlights `qala` as well as 71:26's `wa-qala`; item 536 expressly names the added waw. |
| `burhan-jinn-repeated-anna` | OK — the stated twelve clauses run exactly from 72:3 through 72:14; variant readings are not converted into unsupported lexical diffs. |
| `burhan-muddaththir-reminder-gender` | OK — item 541 compares 74:54 / 80:11 and explicitly names masculine `innahu` versus feminine `innaha`. |
| `burhan-qiyamah-oaths` | OK — item 542 compares the two adjacent oath clauses at 75:1 / 75:2 without naming a lexical highlight. |
| `burhan-insan-drink-mixtures` | OK — item 546 compares the two `kana mizajuha` formulas at 76:5 / 76:17; Salsabil explains the second spring and is not a third formula. |
| `burhan-infitar-day-of-judgment` | OK — item 553 repeats the full question at 82:17 / 82:18; no unsupported diff is added. |
| `burhan-mutaffifin-inscribed-records` | OK — the misprinted item 544 (logical 554) quotes both complete 83:7–10 / 83:18–21 sequences and explicitly contrasts their records, locations and conclusions. |
| `burhan-ala-name-and-creation` | OK — item 559 compares the two quoted two-ayah sequences; `al-ala` and the creation-clause tails are the expressly named differences. |
| `burhan-ghashiyah-faces` | OK — item 560 compares exactly the two `wujuhun yawmaidhin` openings at 88:2 / 88:8. |
| `burhan-fajr-trial` | OK — item 562 compares 89:15 / 89:16 and explicitly identifies the omitted `al-insan`; no less-clear conjunction highlight is inferred. |
| `burhan-fil-divine-action` | OK — item 581 says the exact `alam tara kayfa faala rabbuka` formula occurs in multiple places and this is its last; only 89:6 / 105:1 match it. |
| `burhan-layl-ease-hardship` | OK — item 565 compares 92:7 / 92:10 and names the easy/hard destinations. |
| `burhan-duha-three-commands` | OK — item 566 explicitly treats the three `amma` commands at 93:9–11 as the repeated structure; no lexical diff is asserted. |
| `burhan-alaq-reading` | CHANGED — split from the over-broad five-ayah family. Item 569 separately compares the reading commands at 96:1 / 96:3; ranges now cover only the quoted command phrases. |
| `burhan-alaq-teaching` | CHANGED — split from the over-broad five-ayah family. Item 569 separately compares `allama bil-qalam` at 96:4 with `allama al-insan` at 96:5. |
| `burhan-qadr-night-repetition` | OK — item 570 explicitly repeats `laylat al-qadr` at 97:1, 2 and 3. |
| `burhan-bayyinah-repeated-proof` | CHANGED — item 571's two independent repeated nouns are no longer merged; this pair contains only `al-bayyinah` at 98:1 / 98:4. |
| `burhan-bayyinah-repeated-created-beings` | CHANGED — the second item 571 pair contains only `al-bariyyah` at 98:6 / 98:7. |
| `burhan-zalzalah-deed-weight` | OK — item 572 compares 99:7 / 99:8 and explicitly contrasts good with evil in the repeated formula. |
| `burhan-qariah-scales` | OK — item 574 compares exactly the heavy/light scale clauses at 101:6 / 101:8. |
| `burhan-takathur-three-rebukes` | OK — item 575 expressly counts the three `kalla` occurrences at 102:3–5. |
| `burhan-takathur-seeing-hell` | OK — item 577 compares exactly the two seeing clauses at 102:6 / 102:7. |
| `burhan-quraysh-ilaf` | OK — item 582 explicitly compares `li-ilaf` at 106:1 with `ilafihim` at 106:2. |
| `burhan-maun-repeated-relative` | OK — item 583 compares the two `alladhina hum` openings at 107:5 / 107:6. |
| `burhan-kawthar-emphasis` | OK — item 584 explicitly treats the two emphatic `inna` openings at 108:1 / 108:3. |
| `burhan-ikhlas-divine-name` | OK — item 588 compares the repeated expressed divine name at 112:1 / 112:2. |
| `burhan-falaq-four-evils` | OK — the retained part of item 589 explicitly counts the four `min sharr` clauses at 113:2–5; the incomplete five-opening statement remains unresolved and contributes no member. |

The following initial entries were removed as entries rather than silently narrowed:

- `burhan-hadid-repeated-relative`: 59:24 is explanatory support, not one of the glorification openings compared in item 504. Removing it makes the exact ayah set equal to existing `durra-hadid-repeated-relative`, so item 504 is now a corroboration.
- `burhan-maarij-believer-qualities`: the early, nonparallel virtues were context. The actual shared sequence is 23:5–9 / 70:29–34, exactly the existing `durra-maarij-testimonies`, so item 535 is now a corroboration.
- `burhan-alaq-reading-creation-teaching`: item 569 contains three separate pairs, not one five-ayah family. The reading and teaching pairs replace it; the creation pair 96:1 / 96:2 exactly corroborates `durra-alaq-created`.
- `burhan-bayyinah-repeated-names`: item 571 names two separate repetitions, so it was replaced by the two precise pairs above.

### Corroborations and missed-item scan

All 42 originally claimed corroborations were independently confirmed to have exactly the ayah set compared by the cited Burhan item, and all 42 locators are correct. None was removed from `corr-b7.json`. Three exact-set corroborations were added after correcting the inflated/merged additions:

| Existing entry | Burhan locator | Reason added |
| --- | --- | --- |
| `durra-hadid-repeated-relative` | pp. 232–233, item 504; Shamela 3580 pages 170–171 | Exact opening set after excluding explanatory 59:24. |
| `durra-maarij-testimonies` | pp. 240–241, item 535; Shamela 3580 pages 178–179 | Exact shared chastity-to-prayer sequence after excluding contextual earlier virtues. |
| `durra-alaq-created` | p. 252, item 569; Shamela 3580 page 190 | Exact 96:1 / 96:2 creation pair after splitting the three separate comparisons. |

The full numbered/unnumbered scan found no wholly omitted logical item. The 21 full skips in the original report remain justified. Items 569 and 571 were present but mis-grouped, so their precise pairs were added by splitting rather than counted as entirely missed discussions. The incomplete opening statement in item 589 remains excluded; its explicit four-evil comparison remains included.

### Final counts and checks

- **46 new verified Burhan entries**, now containing **152 member records**, across 38 changed/new data files. **23 entries / 69 members** carry Burhan-evidenced diffs.
- **45 corroborations** in `corr-b7.json`: the 42 original claims plus the three exact-set matches above.
- Repository total: **341 entries / 1,019 member records**. The pre-change baseline remains **295 entries / 867 members**, structurally identical to `HEAD`.
- Every final Burhan entry uses source id `burhan`, the exact required source reference, a checked printed-page/item/Shamela locator, and the lowest-member-surah file.
- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: **Validated 341 entries against private word table**.
- The direct required pytest command produced the documented sibling-checkout path failure only: **27 passed, 1 failed** because that sibling database path does not exist. A temporary plugin redirected only the test module's `WORDS` variable to the supplied database; the rerun passed: **28 passed in 9.90s**. The plugin was removed and tracked tests were not edited.
- No build, publication, commit or push was performed. No source-book text, database, temporary plugin or audit script remains in the worktree.
