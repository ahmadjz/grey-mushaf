# Durra Baqarah pilot — 2026-12-11

Reviewed the entire author-text chapter, Shamela 1340 page IDs 215–347 inclusive (133 pages), labelled سورة البقرة. Editor-study pages 1–214 were excluded. All passage identifications and differing-word evidence come from the author's discussions, not editorial footnotes. No book text, raw HTML, or word database was copied into the dataset repository.

## Counts and disposition

- 23 numbered discussions, comprising 32 questions (مسائل). The author's closing sentence on vol. 1, p. 355 / Shamela page 347 independently gives the count 32. The inventory below counts the six questions in discussion 4 and the two questions each in discussions 11, 12, 14 and 16; the remaining discussions each count once.
- 31 eligible questions; 1 skipped question, listed below. No unresolved passage identifications remain.
- 25 new verified entries, all stored in `data/002.json`, their lowest member surah.
- No existing owner entry changed. `ma-kasabat-amilat` is restored exactly to HEAD; the identical whole ayahs 2:134 and 2:141 are recorded separately in `durra-baqarah-repeated-nation`, without diffs.
- 6 further questions consolidated into entries already representing the same places within this pilot: discussion 4 questions 2–5 join question 1; discussion 12 question 2 joins question 1; discussion 16 question 2 joins question 1. Thus 31 eligible questions map to 25 distinct new entries.
- 62 new book-sourced member records. The complete repository now has 32 verified entries (89 member records), including the seven unchanged owner entries.
- 22 new entries have book-sourced diffs. The repeated-nation pair, qiblah repetition and three contextual questions beginning “Am hasibtum” have no differing-word highlights. The unchanged owner family retains its owner-only highlights.

## Edition and page metadata

Imprint reference, preserved in every `durra` source:

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ

The local raw HTML for every page ID 215–347 contains `citation_volume="1"`. Its `citation_firstpage` agrees with `page_num` in the supplied JSONL. Locators therefore give volume 1, printed pages, and Shamela 1340 page IDs. Printed pagination jumps from 258 to 260 between IDs 251 and 252; no page was invented or source ID omitted.

The book’s own imprint states جامعة أم القرى ١٤١٨ هـ and الطبعة الأولى. In the supplied JSONL this is `page_id: 1`, printed page 2; `page_id: 2` is printed page 3 (the basmala). The edition is therefore the first edition, 1418 AH.

## Inventory of all questions

Entry suffixes below have the prefix `durra-baqarah-`.

| Numbered discussion | Questions | Printed pages (vol. 1) | Shamela page IDs | Disposition / entry suffixes |
| --- | ---: | --- | --- | --- |
| 1 | 1 | 222-225 | 215-218 | `adam-eating` |
| 2 | 1 | 226-229 | 219-222 | `intercession-ransom` |
| 3 | 1 | 230-232 | 223-225 | `slaughter-conjunction` |
| 4 | 6 | 233-245 | 226-238 | `village-commands`, `changed-command`; questions 1–5 combined, question 6 separate |
| 5 | 1 | 246-249 | 239-242 | `killing-prophets` |
| 6 | 1 | 250-258 | 243-251 | `religious-groups` |
| 7 | 1 | 260-265 | 252-257 | `numbered-days` |
| 8 | 1 | 266-269 | 258-261 | `wishing-death` |
| 9 | 1 | 270-281 | 262-273 | `following-desires` |
| 10 | 1 | 282-287 | 274-279 | `secure-city` |
| 11 | 2 | 288-297 | 280-289 | `repeated-nation`; question 1 skipped, question 2 included separately |
| 12 | 2 | 298-304 | 290-296 | `revealed-faith`; both questions combined |
| 13 | 1 | 305-309 | 297-301 | `qiblah-direction` |
| 14 | 2 | 310-315 | 302-307 | `fathers-found`, `fathers-understanding`; one entry for each question |
| 15 | 1 | 316-319 | 308-311 | `dedicated-offering` |
| 16 | 2 | 320-323 | 312-315 | `necessity-forgiveness`; both questions combined |
| 17 | 1 | 324-327 | 316-319 | `concealment-warning` |
| 18 | 1 | 328-330 | 320-322 | `divine-limits` |
| 19 | 1 | 331-334 | 323-326 | `religion-for-allah` |
| 20 | 1 | 335-340 | 327-332 | `supposed-entry` |
| 21 | 1 | 341-346 | 333-338 | `exhortation` |
| 22 | 1 | 347-348 | 339-340 | `lawful-conduct` |
| 23 | 1 | 349-355 | 341-347 | `allah-does-not-love` |

## Every skip

| Question | Page | Reason |
| --- | --- | --- |
| Discussion 11, question 1 | Vol. 1, pp. 288–295; Shamela 1340 pages 280–287 | Asks what benefit the statement in 2:134 conveys when its meaning is already known. This is a question about one verse's meaning, not a comparison of at least two near-identical Quran passages. Supporting citations illustrate the explanation. The separate second question, concerning repetition at 2:134 and 2:141, is included as `durra-baqarah-repeated-nation`. |

## Entry table

“Diff” means a **Durra-sourced** diff on at least one member. The separate owner family is unchanged and is not included in this table.

| Entry id | Page | Members (ayahs) | Diff yes/no |
| --- | --- | --- | --- |
| `durra-baqarah-adam-eating` | vol. 1, pp. 222-225; Shamela 1340 page 215-218 | 2:35, 7:19 | yes |
| `durra-baqarah-intercession-ransom` | vol. 1, pp. 226-229; Shamela 1340 page 219-222 | 2:48, 2:123 | yes |
| `durra-baqarah-slaughter-conjunction` | vol. 1, pp. 230-232; Shamela 1340 page 223-225 | 2:49, 14:6 | yes |
| `durra-baqarah-village-commands` | vol. 1, pp. 223, 233-242; Shamela 1340 page 216, 226-235 | 2:58, 7:161 | yes |
| `durra-baqarah-changed-command` | vol. 1, pp. 235, 243-245; Shamela 1340 page 228, 236-238 | 2:59, 7:162 | yes |
| `durra-baqarah-killing-prophets` | vol. 1, pp. 246-249; Shamela 1340 page 239-242 | 2:61, 3:21, 3:112 | yes |
| `durra-baqarah-religious-groups` | vol. 1, pp. 250-258; Shamela 1340 page 243-251 | 2:62, 5:69, 22:17 | yes |
| `durra-baqarah-numbered-days` | vol. 1, pp. 260-265; Shamela 1340 page 252-257 | 2:80, 3:24 | yes |
| `durra-baqarah-wishing-death` | vol. 1, pp. 266-269; Shamela 1340 page 258-261 | 2:94, 2:95, 62:6, 62:7 | yes |
| `durra-baqarah-following-desires` | vol. 1, pp. 270-281; Shamela 1340 page 262-273 | 2:120, 2:145, 13:37 | yes |
| `durra-baqarah-secure-city` | vol. 1, pp. 282-287; Shamela 1340 page 274-279 | 2:126, 14:35 | yes |
| `durra-baqarah-repeated-nation` | vol. 1, pp. 288-297; Shamela 1340 page 280-289 | 2:134, 2:141 | no |
| `durra-baqarah-revealed-faith` | vol. 1, pp. 298-304; Shamela 1340 page 290-296 | 2:136, 3:84 | yes |
| `durra-baqarah-qiblah-direction` | vol. 1, pp. 305-309; Shamela 1340 page 297-301 | 2:144, 2:149, 2:150 | no |
| `durra-baqarah-fathers-found` | vol. 1, pp. 310-312; Shamela 1340 page 302-304 | 2:170, 31:21 | yes |
| `durra-baqarah-fathers-understanding` | vol. 1, pp. 310-315; Shamela 1340 page 302-307 | 2:170, 5:104 | yes |
| `durra-baqarah-dedicated-offering` | vol. 1, pp. 316-319; Shamela 1340 page 308-311 | 2:173, 5:3, 6:145, 16:115 | yes |
| `durra-baqarah-necessity-forgiveness` | vol. 1, pp. 320-323; Shamela 1340 page 312-315 | 2:173, 6:145, 16:115 | yes |
| `durra-baqarah-concealment-warning` | vol. 1, pp. 324-327; Shamela 1340 page 316-319 | 2:174, 3:77 | yes |
| `durra-baqarah-divine-limits` | vol. 1, pp. 328-330; Shamela 1340 page 320-322 | 2:187, 2:229 | yes |
| `durra-baqarah-religion-for-allah` | vol. 1, pp. 331-334; Shamela 1340 page 323-326 | 2:193, 8:39 | yes |
| `durra-baqarah-supposed-entry` | vol. 1, pp. 335-340; Shamela 1340 page 327-332 | 2:214, 3:142, 9:16 | no |
| `durra-baqarah-exhortation` | vol. 1, pp. 341-346; Shamela 1340 page 333-338 | 2:232, 65:2 | yes |
| `durra-baqarah-lawful-conduct` | vol. 1, pp. 347-348; Shamela 1340 page 339-340 | 2:234, 2:240 | yes |
| `durra-baqarah-allah-does-not-love` | vol. 1, pp. 349-355; Shamela 1340 page 341-347 | 2:276, 4:36, 4:107, 57:23 | yes |

## Passage and highlight decisions

- The author's main compared passages determine membership; verses quoted only as grammatical examples, surrounding context, or explanatory evidence are not automatically additional members. The supporting 2:58 / 7:161 comparison in discussion 1 is explicitly retained in the village entry and cited to p. 223, alongside discussion 4.
- Discussion 4's sixth question is a separate pair, 2:59 / 7:162, because it compares different ayahs. Only the added word in 7:162 has a diff; absence in 2:59 cannot have a word cell. The first five questions share 2:58 / 7:161 and are combined without duplicate membership records.
- Discussion 8 compares passages spanning 2:94–95 and 62:6–7. Its four ayah members retain the identical invitation from 2:94 / 62:6 and the following denial from 2:95 / 62:7. It is a `family` under the requested member-count rule.
- Discussion 12 identifies 3:84 by its quoted wording and surrounding argument, despite the transposed reference 3:48 at p. 298. Only the second occurrence of the verb “uti” in 2:136 is highlighted for its repetition, found using the local phrase before the prophets.
- Discussion 13 is identifiable between numbered discussions 12 and 14 even though the supplied text lacks its numbered heading. It compares 2:144, 2:149 and 2:150. The repeated directional commands are retained; the author explains the occasions of repetition without designating a lexical contrast for highlighting.
- Discussion 14's opening reference 2:180 and its opening quotation are inconsistent. The detailed argument on pp. 311–315, its concluding explicit reference to 2:170, and the QUL wording resolve the place to 2:170. Question 1 compares that verse with 31:21; question 2 compares it with 5:104, so they receive separate entries.
- Discussions 15 and 16 overlap in some ayahs but compare different phrases, and discussion 15 additionally includes 5:3. Their ranges therefore remain in separate entries.
- Discussion 19's quoted wording varies between readings and contains scraping errors. The author explicitly discusses the second- and third-person readings on p. 333; stored coordinates use the supplied Hafs text in 8:39. The named addition and contrasted concluding clauses are retained.
- Discussion 20 compares the opening questions and their conditions in 2:214, 3:142 and 9:16. The author explains contextual distinctions without singling out individual differing words for highlighting; no diff was inferred merely from unequal wording.
- Discussion 23's final explanatory recap at p. 354 quotes the Hadid formula inconsistently with its opening at p. 349. The opening identification 57:23 and QUL agree; the entry uses that actual wording. The references to the following verses 4:37 and 57:24 provide context for the explanation, not extra members of the compared formula.
- Attached conjunction differences use their whole app cell. Multi-token cells, such as the Adam vocatives, are not split or renumbered. Words absent from one passage have no fabricated diff cell.

## Coordinate review and checks

Used `tools.dataset.read_words` on the private `imlaei-simple.db`. Each of the original 60 new member phrases was hand-selected from the author's compared passages, then matched exactly and uniquely to a contiguous sequence of app cells. Each diff was matched inside that member's range; ambiguous repeated words were resolved using their surrounding phrase, not guessed cell numbers. The independent check below additionally verifies the two new repeated-nation members against the complete identical ayah text; the owner members are restored. Extracted ranges and highlights were then printed and reviewed. Source prose and QUL orthographic spellings were not used interchangeably to assign coordinates.

The seed test was restored to HEAD, then its entry-loading line alone was changed to select owner-sourced entries. All original assertions remain, checking the seven owner entries, their exact phrases and their original diff evidence independently of the growing dataset total. No code comments were added.

Validation passed:

```text
python3 tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 32 entries against private word table
```

The default system Python lacks `jsonschema`, so this command ran inside the ephemeral dependency environment supplied by `~/.local/bin/uv run --no-project --with jsonschema`; no system package installation was performed.

```text
~/.local/bin/uv run --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed
```

Only `data/002.json`, `README.md`, and `tests/test_dataset.py` were changed in the dataset repository. This report is outside that repository at the requested path. No release build, publication, commit, or push was performed. The required existing test suite creates and exercises temporary test artifacts locally.

## Independent check

Read README.md, schema.json and tools/dataset.py first, then owner rulings R186–R187. Independently opened every cited author-text page in the supplied JSONL (IDs 215–347), including the full discussion around each comparison; the extractor’s report was not treated as evidence. Printed every member range and every diff through `tools.dataset.read_words` and compared them with the author’s wording. Each source locator’s printed-page list was also checked programmatically against JSONL `page_num`; all 25 match, including the pagination jump after p. 258. Each existing diff_evidence statement is supported by its cited pages. No unsupported existing diff or incorrect membership/range was found in the original 24 entries.

Required corrections: restored `ma-kasabat-amilat` exactly to its committed object (including note, sources, ranges and diffs); added the separate repeated-nation pair; restored the test to HEAD and changed only its entry selection; shortened the README book bullet to three sentences; corrected the report’s obsolete merge/count claims and replaced the edition-discrepancy paragraph with the verified 1418 first-edition imprint. The imprint locator is printed p. 2 / JSONL page_id 1, not page_id 2.

| Entry | Result and reason |
| --- | --- |
| `durra-baqarah-adam-eating` | OK — only 2:35 / 7:19; p. 222 explicitly contrasts the conjunction on the eating command. The separately discussed village pair is recorded in its own entry. |
| `durra-baqarah-intercession-ransom` | OK — only 2:48 / 2:123; pp. 226 and 229 explicitly compare the order and wording of accepting intercession, taking ransom and intercession benefiting a person. Other citations illustrate the explanation. |
| `durra-baqarah-slaughter-conjunction` | OK — only 2:49 / 14:6; p. 230 explicitly identifies the presence/absence of waw on the slaughter verb. |
| `durra-baqarah-village-commands` | OK — 2:58 / 7:161; all five combined questions and their highlighted conjunctions, abundance word, forgiveness plural and reordered command are explicit on pp. 233–239. The additional p. 223 citation is also correct. |
| `durra-baqarah-changed-command` | OK — 2:59 / 7:162; pp. 235 and 243 explicitly name the added minhum. Only 7:162 has a diff; no cell is invented for absence. |
| `durra-baqarah-killing-prophets` | OK — all three places 2:61, 3:21, 3:112 are explicitly compared on pp. 246–249. Only definite/indefinite haqq is highlighted; other wording differences are not inferred. |
| `durra-baqarah-religious-groups` | OK — 2:62, 5:69, 22:17 are the three compared lists. The ranges retain their common opening; pp. 250, 253–257 explicitly discuss order and the nominative/accusative Sabians. |
| `durra-baqarah-numbered-days` | OK — only 2:80 / 3:24; p. 260 explicitly names madudah/madudat. The other day phrases on p. 263 are grammatical illustrations, not additional compared places. |
| `durra-baqarah-wishing-death` | OK — the opening comparison on p. 266 spans 2:94–95 / 62:6–7, so all four members belong. Only the denial particle and its verb are highlighted, as explicitly discussed on pp. 266–268. |
| `durra-baqarah-following-desires` | OK — all three places 2:120, 2:145, 13:37; pp. 270 and 277–279 name alladhi/ma and the added min, and pp. 280–281 explicitly contrast the concluding threats. Existing clause-level diffs are supported. |
| `durra-baqarah-secure-city` | OK — only 2:126 / 14:35; p. 282 expressly contrasts indefinite/definite city. 14:37 supplies context, not another member. |
| `durra-baqarah-repeated-nation` | ADDED — separate 2:134 / 2:141 pair, whole-ayah cells 1–15 in each, durra source only, no diff. Discussion 11 question 2 is introduced on p. 289 and answered on pp. 295–297; the requested whole-discussion locator pp. 288–297 / IDs 280–289 is correct. The owner family was restored exactly to HEAD. |
| `durra-baqarah-revealed-faith` | OK — 2:136 / 3:84; quotation and argument resolve the printed reference transposition. The author names ila/ala, links them to qulu/qul on pp. 299–302, and explicitly identifies repeated uti on p. 303. Only its second occurrence is highlighted. |
| `durra-baqarah-qiblah-direction` | OK — 2:144, 2:149, 2:150 explicitly compared on p. 305; ranges retain the directional commands and no lexical diff is inferred from the explanation of repetition. |
| `durra-baqarah-fathers-found` | OK — 2:170 / 31:21; pp. 310–312 expressly contrast alfayna/wajadna. The detailed argument and p. 315 resolve the faulty opening reference and quotation. |
| `durra-baqarah-fathers-understanding` | OK — 2:170 / 5:104; pp. 311–315 expressly contrast yaqilun/yalamun. The separate question concerns the final clause and has its own pair. |
| `durra-baqarah-dedicated-offering` | OK — all four places 2:173, 5:3, 6:145, 16:115 are explicitly listed on p. 316. The shared offering phrase and the reordered bihi / li-ghayri Allah highlight are correct. 2:172 is introductory context. |
| `durra-baqarah-necessity-forgiveness` | OK — all three places 2:173, 6:145, 16:115; pp. 320–321 explicitly contrast the removal-of-sin clause with the forgiveness clauses and Allah/rabbuka. Both questions and existing highlights are supported. |
| `durra-baqarah-concealment-warning` | OK — only 2:174 / 3:77; pp. 324–327 explicitly compare these threats and discuss each highlighted clause. 2:175 and 3:187 are supporting context, not missing members. |
| `durra-baqarah-divine-limits` | OK — only 2:187 / 2:229; p. 328 explicitly contrasts approaching/transgressing the limits. The Adam verse is an explanatory example. |
| `durra-baqarah-religion-for-allah` | OK — only 2:193 / 8:39; p. 331 explicitly names the added emphasis and contrasting conclusions. P. 333 discusses both readings; the stored words use the supplied Hafs table. |
| `durra-baqarah-supposed-entry` | OK — all three questions 2:214, 3:142, 9:16 are explicitly compared on p. 335. Opening/condition ranges are valid; no lexical highlight is inferred from the contextual explanations. Other cited ayahs are illustrations or context. |
| `durra-baqarah-exhortation` | OK — only 2:232 / 65:2; pp. 341–342 and 346 expressly contrast singular/plural address. Other demonstratives are grammatical examples. No unsupported minhum highlight is added. |
| `durra-baqarah-lawful-conduct` | OK — only 2:234 / 2:240; pp. 347–348 explicitly contrast bi plus the definite noun and min plus the indefinite noun. The word-table distinction between joined/separate fi-ma cells is respected. |
| `durra-baqarah-allah-does-not-love` | OK — all four formulas 2:276, 4:36, 4:107, 57:23; pp. 349–355 explicitly compare the named descriptions and waw/inna. Following 4:37 / 57:24 are explanatory context. The opening identification and actual 57:23 wording resolve the inconsistent recap on p. 354. |

### Printed coordinate audit

The following phrases are decoded from the private word table, preserving its spellings and app-cell numbering. The table records the final coordinates, not source-book prose. Semicolons separate distinct diff spans; an em dash means no highlight. Source page locators are listed in the entry table above and checked as described here.

| Entry suffix | Ayah | Ranges | Decoded range | Diff ranges | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| `adam-eating` | 2:35 | `[[1, 18]]` | وقلنا يا ادم اسكن انت وزوجك الجنة وكلا منها رغدا حيث شيتما ولا تقربا هاذه الشجرة فتكونا من الظالمين | `[[7, 7]]` | وكلا |
| `adam-eating` | 7:19 | `[[1, 16]]` | ويا ادم اسكن انت وزوجك الجنة فكلا من حيث شيتما ولا تقربا هاذه الشجرة فتكونا من الظالمين | `[[6, 6]]` | فكلا |
| `intercession-ransom` | 2:48 | `[[1, 19]]` | واتقوا يوما لا تجزي نفس عن نفس شييا ولا يقبل منها شفاعة ولا يوخذ منها عدل ولا هم ينصرون | `[[10, 12], [14, 16]]` | يقبل منها شفاعة; يوخذ منها عدل |
| `intercession-ransom` | 2:123 | `[[1, 18]]` | واتقوا يوما لا تجزي نفس عن نفس شييا ولا يقبل منها عدل ولا تنفعها شفاعة ولا هم ينصرون | `[[10, 12], [14, 15]]` | يقبل منها عدل; تنفعها شفاعة |
| `slaughter-conjunction` | 2:49 | `[[6, 12]]` | يسومونكم سوء العذاب يذبحون ابناءكم ويستحيون نساءكم | `[[9, 9]]` | يذبحون |
| `slaughter-conjunction` | 14:6 | `[[14, 20]]` | يسومونكم سوء العذاب ويذبحون ابناءكم ويستحيون نساءكم | `[[17, 17]]` | ويذبحون |
| `village-commands` | 2:58 | `[[1, 20]]` | واذ قلنا ادخلوا هاذه القرية فكلوا منها حيث شيتم رغدا وادخلوا الباب سجدا وقولوا حطة نغفر لكم خطاياكم وسنزيد المحسنين | `[[6, 6], [10, 10], [14, 15], [18, 18], [19, 19]]` | فكلوا; رغدا; وقولوا حطة; خطاياكم; وسنزيد |
| `village-commands` | 7:161 | `[[1, 20]]` | واذ قيل لهم اسكنوا هاذه القرية وكلوا منها حيث شيتم وقولوا حطة وادخلوا الباب سجدا نغفر لكم خطيياتكم سنزيد المحسنين | `[[7, 7], [11, 12], [18, 18], [19, 19]]` | وكلوا; وقولوا حطة; خطيياتكم; سنزيد |
| `changed-command` | 2:59 | `[[1, 8]]` | فبدل الذين ظلموا قولا غير الذي قيل لهم | — | — |
| `changed-command` | 7:162 | `[[1, 9]]` | فبدل الذين ظلموا منهم قولا غير الذي قيل لهم | `[[4, 4]]` | منهم |
| `killing-prophets` | 2:61 | `[[51, 54]]` | ويقتلون النبيين بغير الحق | `[[54, 54]]` | الحق |
| `killing-prophets` | 3:21 | `[[6, 9]]` | ويقتلون النبيين بغير حق | `[[9, 9]]` | حق |
| `killing-prophets` | 3:112 | `[[27, 30]]` | ويقتلون الانبياء بغير حق | `[[30, 30]]` | حق |
| `religious-groups` | 2:62 | `[[1, 7]]` | ان الذين امنوا والذين هادوا والنصارى والصابيين | `[[6, 7]]` | والنصارى والصابيين |
| `religious-groups` | 5:69 | `[[1, 7]]` | ان الذين امنوا والذين هادوا والصابيون والنصارى | `[[6, 7]]` | والصابيون والنصارى |
| `religious-groups` | 22:17 | `[[1, 7]]` | ان الذين امنوا والذين هادوا والصابيين والنصارى | `[[6, 7]]` | والصابيين والنصارى |
| `numbered-days` | 2:80 | `[[2, 7]]` | لن تمسنا النار الا اياما معدودة | `[[7, 7]]` | معدودة |
| `numbered-days` | 3:24 | `[[4, 9]]` | لن تمسنا النار الا اياما معدودات | `[[9, 9]]` | معدودات |
| `wishing-death` | 2:94 | `[[13, 17]]` | فتمنوا الموت ان كنتم صادقين | — | — |
| `wishing-death` | 2:95 | `[[1, 9]]` | ولن يتمنوه ابدا بما قدمت ايديهم والله عليم بالظالمين | `[[1, 2]]` | ولن يتمنوه |
| `wishing-death` | 62:6 | `[[13, 17]]` | فتمنوا الموت ان كنتم صادقين | — | — |
| `wishing-death` | 62:7 | `[[1, 9]]` | ولا يتمنونه ابدا بما قدمت ايديهم والله عليم بالظالمين | `[[1, 2]]` | ولا يتمنونه |
| `following-desires` | 2:120 | `[[16, 31]]` | ولين اتبعت اهواءهم بعد الذي جاءك من العلم ما لك من الله من ولي ولا نصير | `[[20, 20], [24, 31]]` | الذي; ما لك من الله من ولي ولا نصير |
| `following-desires` | 2:145 | `[[20, 32]]` | ولين اتبعت اهواءهم من بعد ما جاءك من العلم انك اذا لمن الظالمين | `[[23, 23], [25, 25], [29, 32]]` | من; ما; انك اذا لمن الظالمين |
| `following-desires` | 13:37 | `[[5, 20]]` | ولين اتبعت اهواءهم بعد ما جاءك من العلم ما لك من الله من ولي ولا واق | `[[9, 9], [13, 20]]` | ما; ما لك من الله من ولي ولا واق |
| `secure-city` | 2:126 | `[[1, 8]]` | واذ قال ابراهيم رب اجعل هاذا بلدا امنا | `[[7, 7]]` | بلدا |
| `secure-city` | 14:35 | `[[1, 8]]` | واذ قال ابراهيم رب اجعل هاذا البلد امنا | `[[7, 7]]` | البلد |
| `repeated-nation` | 2:134 | `[[1, 15]]` | تلك امة قد خلت لها ما كسبت ولكم ما كسبتم ولا تسالون عما كانوا يعملون | — | — |
| `repeated-nation` | 2:141 | `[[1, 15]]` | تلك امة قد خلت لها ما كسبت ولكم ما كسبتم ولا تسالون عما كانوا يعملون | — | — |
| `revealed-faith` | 2:136 | `[[1, 31]]` | قولوا امنا بالله وما انزل الينا وما انزل الى ابراهيم واسماعيل واسحاق ويعقوب والاسباط وما اوتي موسى وعيسى وما اوتي النبيون من ربهم لا نفرق بين احد منهم ونحن له مسلمون | `[[1, 1], [6, 6], [9, 9], [20, 20]]` | قولوا; الينا; الى; اوتي |
| `revealed-faith` | 3:84 | `[[1, 29]]` | قل امنا بالله وما انزل علينا وما انزل على ابراهيم واسماعيل واسحاق ويعقوب والاسباط وما اوتي موسى وعيسى والنبيون من ربهم لا نفرق بين احد منهم ونحن له مسلمون | `[[1, 1], [6, 6], [9, 9]]` | قل; علينا; على |
| `qiblah-direction` | 2:144 | `[[10, 20]]` | فول وجهك شطر المسجد الحرام وحيث ما كنتم فولوا وجوهكم شطره | — | — |
| `qiblah-direction` | 2:149 | `[[1, 8]]` | ومن حيث خرجت فول وجهك شطر المسجد الحرام | — | — |
| `qiblah-direction` | 2:150 | `[[1, 14]]` | ومن حيث خرجت فول وجهك شطر المسجد الحرام وحيث ما كنتم فولوا وجوهكم شطره | — | — |
| `fathers-found` | 2:170 | `[[1, 14]]` | واذا قيل لهم اتبعوا ما انزل الله قالوا بل نتبع ما الفينا عليه اباءنا | `[[12, 12]]` | الفينا |
| `fathers-found` | 31:21 | `[[1, 14]]` | واذا قيل لهم اتبعوا ما انزل الله قالوا بل نتبع ما وجدنا عليه اباءنا | `[[12, 12]]` | وجدنا |
| `fathers-understanding` | 2:170 | `[[15, 22]]` | اولو كان اباوهم لا يعقلون شييا ولا يهتدون | `[[19, 19]]` | يعقلون |
| `fathers-understanding` | 5:104 | `[[17, 24]]` | اولو كان اباوهم لا يعلمون شييا ولا يهتدون | `[[21, 21]]` | يعلمون |
| `dedicated-offering` | 2:173 | `[[9, 12]]` | اهل به لغير الله | `[[10, 12]]` | به لغير الله |
| `dedicated-offering` | 5:3 | `[[8, 11]]` | اهل لغير الله به | `[[9, 11]]` | لغير الله به |
| `dedicated-offering` | 6:145 | `[[26, 29]]` | اهل لغير الله به | `[[27, 29]]` | لغير الله به |
| `dedicated-offering` | 16:115 | `[[9, 12]]` | اهل لغير الله به | `[[10, 12]]` | لغير الله به |
| `necessity-forgiveness` | 2:173 | `[[13, 25]]` | فمن اضطر غير باغ ولا عاد فلا اثم عليه ان الله غفور رحيم | `[[19, 21], [22, 23]]` | فلا اثم عليه; ان الله |
| `necessity-forgiveness` | 6:145 | `[[30, 39]]` | فمن اضطر غير باغ ولا عاد فان ربك غفور رحيم | `[[36, 37]]` | فان ربك |
| `necessity-forgiveness` | 16:115 | `[[13, 22]]` | فمن اضطر غير باغ ولا عاد فان الله غفور رحيم | `[[19, 20]]` | فان الله |
| `concealment-warning` | 2:174 | `[[13, 29]]` | اولايك ما ياكلون في بطونهم الا النار ولا يكلمهم الله يوم القيامة ولا يزكيهم ولهم عذاب اليم | `[[14, 19]]` | ما ياكلون في بطونهم الا النار |
| `concealment-warning` | 3:77 | `[[9, 27]]` | اولايك لا خلاق لهم في الاخرة ولا يكلمهم الله ولا ينظر اليهم يوم القيامة ولا يزكيهم ولهم عذاب اليم | `[[10, 14], [18, 20]]` | لا خلاق لهم في الاخرة; ولا ينظر اليهم |
| `divine-limits` | 2:187 | `[[54, 58]]` | تلك حدود الله فلا تقربوها | `[[58, 58]]` | تقربوها |
| `divine-limits` | 2:229 | `[[35, 39]]` | تلك حدود الله فلا تعتدوها | `[[39, 39]]` | تعتدوها |
| `religion-for-allah` | 2:193 | `[[1, 15]]` | وقاتلوهم حتى لا تكون فتنة ويكون الدين لله فان انتهوا فلا عدوان الا على الظالمين | `[[11, 15]]` | فلا عدوان الا على الظالمين |
| `religion-for-allah` | 8:39 | `[[1, 16]]` | وقاتلوهم حتى لا تكون فتنة ويكون الدين كله لله فان انتهوا فان الله بما يعملون بصير | `[[8, 8], [12, 16]]` | كله; فان الله بما يعملون بصير |
| `supposed-entry` | 2:214 | `[[1, 12]]` | ام حسبتم ان تدخلوا الجنة ولما ياتكم مثل الذين خلوا من قبلكم | — | — |
| `supposed-entry` | 3:142 | `[[1, 13]]` | ام حسبتم ان تدخلوا الجنة ولما يعلم الله الذين جاهدوا منكم ويعلم الصابرين | — | — |
| `supposed-entry` | 9:16 | `[[1, 20]]` | ام حسبتم ان تتركوا ولما يعلم الله الذين جاهدوا منكم ولم يتخذوا من دون الله ولا رسوله ولا المومنين وليجة | — | — |
| `exhortation` | 2:232 | `[[15, 24]]` | ذالك يوعظ به من كان منكم يومن بالله واليوم الاخر | `[[15, 15]]` | ذالك |
| `exhortation` | 65:2 | `[[16, 24]]` | ذالكم يوعظ به من كان يومن بالله واليوم الاخر | `[[16, 16]]` | ذالكم |
| `lawful-conduct` | 2:234 | `[[14, 21]]` | فلا جناح عليكم فيما فعلن في انفسهن بالمعروف | `[[21, 21]]` | بالمعروف |
| `lawful-conduct` | 2:240 | `[[15, 24]]` | فلا جناح عليكم في ما فعلن في انفسهن من معروف | `[[23, 24]]` | من معروف |
| `allah-does-not-love` | 2:276 | `[[6, 11]]` | والله لا يحب كل كفار اثيم | `[[6, 6], [10, 11]]` | والله; كفار اثيم |
| `allah-does-not-love` | 4:36 | `[[25, 32]]` | ان الله لا يحب من كان مختالا فخورا | `[[25, 25], [31, 32]]` | ان; مختالا فخورا |
| `allah-does-not-love` | 4:107 | `[[7, 14]]` | ان الله لا يحب من كان خوانا اثيما | `[[7, 7], [13, 14]]` | ان; خوانا اثيما |
| `allah-does-not-love` | 57:23 | `[[10, 15]]` | والله لا يحب كل مختال فخور | `[[10, 10], [14, 15]]` | والله; مختال فخور |

### Final counts and verification

- 25 new verified Durra entries, containing 62 members; 22 entries / 51 members have book-sourced diffs. Three entries have no diffs.
- Seven owner entries remain unchanged. Repository total: 32 verified entries, 89 member records, no candidates. No existing entry was merged or expanded.
- The 23 discussions contain 32 questions: 31 included questions map to 25 Durra entries after six consolidations; discussion 11 question 1 remains excluded as a single-ayah explanation.
- The requested direct `python3 tools/dataset.py validate --words ...` failed only because system Python lacks `jsonschema`. The authorized fallback `~/.local/bin/uv run --no-project --with jsonschema python tools/dataset.py validate --words /home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` passed: `Validated 32 entries against private word table`.
- `~/.local/bin/uv run --no-project --with pytest --with jsonschema python -m pytest -q tests/`: **28 passed in 1.35s**.
- No code comments, book text or word-table assets were added to the dataset repository. No release build, publication, commit or push was performed; only the required tests exercised temporary build artifacts.
