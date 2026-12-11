# Durra full book (pages 348–1361) — 2026-12-11

Seven parallel batches: Astra (gpt-6-astra) extracted, Sol (gpt-5.6-sol) independently checked each. Merge added 263 entries and dropped 4 cross-batch duplicates with the same places (b5 ankabut-workers-reward, b5 furqan-worship-benefit-harm, b6 fussilat-refuge-hearing-knowing, b7 fath-who-controls). Released as dataset version 3.

---

## Durra extraction — b1 — 2026-12-11

Reviewed all 120 supplied pages, Shamela 1340 page IDs 348–467, covering آل عمران، النساء، المائدة (numbered discussions 24–42). The source is the first edition, جامعة أم القرى ١٤١٨ هـ، تحقيق محمد مصطفى آيدن. Only author-text comparisons supply membership and differing-word evidence.

## Counts

- 19 numbered discussions; **36 questions / مسائل found**: 15 in Al Imran, 8 in Nisa, 13 in Maidah. This counts separately stated follow-up questions, including the grammatical appendix and the single-verse partitivity objection.
- **24 verified entries added**, containing **60 member records**: 19 pairs and 5 families. 23 entries have book-sourced diffs; one has none.
- **0 already covered** by an existing entry with exactly the same ayah members.
- **2 questions skipped**, listed below. The remaining 34 questions map to 24 entries after 10 consolidations of questions with the same places.
- All **32 pre-existing entries are unchanged**, checked as complete JSON objects against HEAD. Total working-copy count is 56 entries. No exact-place duplicate of an existing entry was added.
- Files: 9 new entries in `data/003.json`, 6 in `data/004.json`, 7 in `data/005.json`, 1 in `data/008.json`, and 1 in `data/011.json`. New entries are ordered by their lowest member ayah, preserving the existing entries themselves.

## Complete question inventory

| Discussion | Chapter | Questions | Shamela pages | Disposition (entry suffixes) |
| --- | --- | ---: | --- | --- |
| 24 | Al Imran | 5 | 348–363 | Q1: `unfailing-promise` (explicit comparison embedded in its explanation); Q2 skipped; Q3: `pharaoh-divine-name`; Q4: `pharaoh-signs`; Q5: `pharaoh-repetition` |
| 25 | Al Imran | 2 | 364–370 | Pronoun gender and repeated permission: both in `clay-birds` |
| 26 | Al Imran | 1 | 371–375 | `my-lord` |
| 27 | Al Imran | 2 | 376–380 | Main question: `witness-muslims`; grammatical appendix: `first-person-forms` |
| 28 | Al Imran | 3 | 381–387 | Added recipient, word order, and divine attributes combined in `glad-tidings` |
| 29 | Al Imran | 1 | 388–392 | `workers-reward` |
| 30 | Al Imran | 1 | 393–394 | `messengers-scriptures`; chapter closes on 395, editorial continuation on 396 excluded |
| 31 | Nisa | 2 | 396–400 | Repetition and conclusion combined in `shirk-conclusion` |
| 32 | Nisa | 2 | 401–405 | Conditional verb and conclusion combined in `marital-reconciliation` |
| 33 | Nisa | 2 | 406–410 | Repetition and conclusions combined in `heavens-earth` |
| 34 | Nisa | 1 | 411–416 | `justice-witnesses` |
| 35 | Nisa | 1 | 417–419 | `disclose-conceal`; scrape duplication on 418 counted once |
| 36 | Maidah | 3 | 420–425 | Initial case question and later nominal-clause/single-object question combined in `promised-forgiveness`; intervening partitivity objection skipped |
| 37 | Maidah | 1 | 426–432 | `distorting-words` |
| 38 | Maidah | 1 | 433–435 | `messenger-clarifies` |
| 39 | Maidah | 3 | 436–442 | Repetition and conclusions combined in `dominion-conclusions`; added recipient is the separate pair `who-can-avert` |
| 40 | Maidah | 1 | 443–451 | `moses-reminds` |
| 41 | Maidah | 1 | 452–458 | `judgment-conclusions`; editorial discussion on 457 excluded as evidence |
| 42 | Maidah | 3 | 459–467 | Preposition, perpetuity, and success formula combined in `gardens-success` |

The closing author tallies are 13, 7, and 8 questions. The inventory above uses the questions actually present rather than those totals. For example, Nisa discussion 31 asks both about repetition and about the different conclusion; Maidah discussion 39 explicitly adds a third question, and discussion 42 explicitly enumerates three. Editorial observations about counts do not supply dataset content.

## Every skip

| Question | Page | Reason |
| --- | --- | --- |
| 24, Q2 | vol. 1, pp. 357, 362–363; Shamela 1340 page 349, 354–355 | Asks about the syntactic attachment and grammatical case of the comparison particle in 3:11. It does not compare two Quran passages. |
| 36, intervening objection (Q2 in this inventory) | vol. 1, pp. 431–432; Shamela 1340 page 422–423 | Asks how the preposition in 48:29 can imply partition when the companions are all promised forgiveness. This is a single-verse semantic objection. The illustrative 22:30 quotation explains the preposition; it is not a near-identical passage comparison. |

No question was skipped for an unresolved Quran location.

## Entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-al-imran-pharaoh-divine-name` | vol. 1, pp. 356-365; Shamela 1340 page 348-357 | 3:11, 8:52 | yes |
| `durra-al-imran-pharaoh-repetition` | vol. 1, pp. 356-371; Shamela 1340 page 348-363 | 8:52, 8:54 | yes |
| `durra-al-imran-pharaoh-signs` | vol. 1, pp. 356-366; Shamela 1340 page 348-358 | 3:11, 8:52, 8:54 | yes |
| `durra-al-imran-unfailing-promise` | vol. 1, pp. 358-361; Shamela 1340 page 350-353 | 3:9, 3:194 | yes |
| `durra-al-imran-clay-birds` | vol. 1, pp. 372-378; Shamela 1340 page 364-370 | 3:49, 5:110 | yes |
| `durra-al-imran-my-lord` | vol. 1, pp. 379-383; Shamela 1340 page 371-375 | 3:51, 19:36, 43:64 | yes |
| `durra-al-imran-witness-muslims` | vol. 1, pp. 384-386; Shamela 1340 page 376-378 | 3:52, 5:111 | yes |
| `durra-al-imran-first-person-forms` | vol. 1, pp. 386-388; Shamela 1340 page 378-380 | 11:62, 12:61, 20:10, 20:12, 20:14, 28:7 | yes |
| `durra-al-imran-glad-tidings` | vol. 1, pp. 389-395; Shamela 1340 page 381-387 | 3:126, 8:10 | yes |
| `durra-al-imran-workers-reward` | vol. 1, pp. 396-400; Shamela 1340 page 388-392 | 3:136, 29:58 | yes |
| `durra-al-imran-messengers-scriptures` | vol. 1, pp. 401-402; Shamela 1340 page 393-394 | 3:184, 35:25 | yes |
| `durra-nisa-shirk-conclusion` | vol. 1, pp. 404-408; Shamela 1340 page 396-400 | 4:48, 4:116 | yes |
| `durra-nisa-marital-reconciliation` | vol. 1, pp. 409-413; Shamela 1340 page 401-405 | 4:128, 4:129 | yes |
| `durra-nisa-heavens-earth` | vol. 1, pp. 414-418; Shamela 1340 page 406-410 | 4:131, 4:132 | yes |
| `durra-nisa-justice-witnesses` | vol. 1, pp. 419-424; Shamela 1340 page 411-416 | 4:135, 5:8 | yes |
| `durra-nisa-disclose-conceal` | vol. 1, pp. 426-428; Shamela 1340 page 417-419 | 4:149, 33:54 | yes |
| `durra-maidah-promised-forgiveness` | vol. 1, pp. 429-434; Shamela 1340 page 420-425 | 5:9, 48:29 | yes |
| `durra-maidah-distorting-words` | vol. 1, pp. 435-441; Shamela 1340 page 426-432 | 5:13, 5:41 | yes |
| `durra-maidah-messenger-clarifies` | vol. 1, pp. 442-444; Shamela 1340 page 433-435 | 5:15, 5:19 | no |
| `durra-maidah-dominion-conclusions` | vol. 1, pp. 445-452; Shamela 1340 page 436-442 | 5:17, 5:18 | yes |
| `durra-maidah-who-can-avert` | vol. 1, pp. 445-446; Shamela 1340 page 436-437 | 5:17, 48:11 | yes |
| `durra-maidah-moses-reminds` | vol. 1, pp. 453-461; Shamela 1340 page 443-451 | 5:20, 14:6 | yes |
| `durra-maidah-judgment-conclusions` | vol. 1, pp. 462-468; Shamela 1340 page 452-458 | 5:44, 5:45, 5:47 | yes |
| `durra-maidah-gardens-success` | vol. 1, pp. 469-477; Shamela 1340 page 459-467 | 4:13, 5:119, 9:89, 9:100, 57:12, 58:22, 65:11 | yes |

## Judgement calls and source checks

- Discussion 24's three main comparison questions have different memberships: 3:11 / 8:52, the three-place family adding 8:54, and the two Anfal occurrences. They remain separate under the requested partial-overlap rule. Q1's intraverse change of person in 3:11 is discussed in the first pair's source, while its explicit parallel comparison of 3:9 / 3:194 receives its own entry.
- Discussion 27's second مسألة is a morphological comparison rather than a long repeated passage. All six Quran examples explicitly supplied by the author are retained as a family; ranges contain their short quoted clauses, and only the named shortened/full first-person forms have diffs. The singular and plural forms are not confused with each other in the evidence.
- Three repetitions in discussion 33 occupy just two ayahs. Both occurrences in 4:131 share one member with two disjoint ranges; 4:132 is the other member. 4:130 supplies the preceding marital context.
- Discussion 38 explains the different purposes of the two clarification statements, without identifying a lexical substitution to highlight. It has ranges but no diff, following the pilot's treatment of contextual comparisons.
- Discussion 36 explicitly names a case contrast. Its whole-word cells remain highlighted even where the simplified database omits the distinguishing vowels, notably the forgiveness noun.
- Discussion 42 names seven garden passages. 9:88, 4:14, 5:116–117, and 58:21 are explanatory context, not additional garden members. In 9:100 the stored Hafs phrase omits the preposition, agreeing with the initial comparison despite its accidental inclusion in a later quotation. In 57:12 the emphatic pronoun is present, agreeing with the opening list and detailed explanation despite omission in the question's repeated quotation. No highlight is fabricated for an absent word.
- The first discussion's displayed divine names, the bird pronouns and all remaining ayahs were resolved from the author's quoted wording and argument, using the supplied Hafs text. Editorial notes were not used to invent members or highlights. The duplicated material on page 418 is one discussion.
- Every raw page 348–467 has volume 1 metadata and a first-page value matching the JSONL. Printed pagination jumps from 424 to 426 and from 448 to 450; the source locators use actual endpoint values. Each entry's locator was checked against these values.
- Short English `diff_evidence` paraphrases cite the author's relevant pages. Attached particles and multi-token vocatives use whole app cells. Each range was matched to an exact, unique contiguous cell sequence returned by `tools.dataset.read_words`; disjoint ranges were matched separately. Every decoded range and diff was printed and reviewed.

## Validation

The required validator command passed:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 56 entries against private word table
```

The literal pytest command initially produced 27 passes and one failure because its existing real-data fixture resolves the database relative to a sibling `Quran` checkout, absent from this isolated worktree. No assertion failed and no tracked test was edited. A temporary local pytest plugin set only that test module's `WORDS` path to the exact supplied private database. With `PYTEST_PLUGINS=_durra_test_env`, the requested command passed:

```text
~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 1.80s
```

The temporary plugin and extraction helper were removed afterwards. The bare command will still need the same database-path setup when rerun in this isolated worktree. No README, schema, tools, or tests changed; no book text or word database was added to the repository. No build, publication, commit, or push was performed. The required tests exercise temporary test artifacts as usual.

## Final coordinate audit

These are app-cell coordinates decoded and checked using the supplied private word table; no cells were guessed. A dash means no differing-word highlight is claimed.

| Entry id | Ayah | Ranges | Diff ranges | Decoded diff |
| --- | --- | --- | --- | --- |
| `durra-al-imran-clay-birds` | 3:49 | `[[11, 30]]` | `[[19, 19], [22, 23], [29, 30]]` | فيه; باذن الله; باذن الله |
| `durra-al-imran-clay-birds` | 5:110 | `[[27, 46]]` | `[[33, 33], [35, 35], [38, 38], [42, 42], [46, 46]]` | باذني; فيها; باذني; باذني; باذني |
| `durra-al-imran-first-person-forms` | 11:62 | `[[15, 21]]` | `[[15, 15]]` | واننا |
| `durra-al-imran-first-person-forms` | 12:61 | `[[5, 6]]` | `[[5, 5]]` | وانا |
| `durra-al-imran-first-person-forms` | 20:10 | `[[7, 9]]` | `[[7, 7]]` | اني |
| `durra-al-imran-first-person-forms` | 20:12 | `[[1, 3]]` | `[[1, 1]]` | اني |
| `durra-al-imran-first-person-forms` | 20:14 | `[[1, 3]]` | `[[1, 1]]` | انني |
| `durra-al-imran-first-person-forms` | 28:7 | `[[17, 19]]` | `[[17, 17]]` | انا |
| `durra-al-imran-glad-tidings` | 3:126 | `[[1, 17]]` | `[[6, 6], [8, 9], [16, 17]]` | لكم; قلوبكم به; العزيز الحكيم |
| `durra-al-imran-glad-tidings` | 8:10 | `[[1, 18]]` | `[[7, 8], [15, 18]]` | به قلوبكم; ان الله عزيز حكيم |
| `durra-al-imran-messengers-scriptures` | 3:184 | `[[1, 12]]` | `[[2, 2], [4, 4], [10, 11]]` | كذبوك; كذب; والزبر والكتاب |
| `durra-al-imran-messengers-scriptures` | 35:25 | `[[1, 13]]` | `[[2, 2], [4, 4], [11, 12]]` | يكذبوك; كذب; وبالزبر وبالكتاب |
| `durra-al-imran-my-lord` | 3:51 | `[[1, 8]]` | `[]` | — |
| `durra-al-imran-my-lord` | 19:36 | `[[1, 8]]` | `[]` | — |
| `durra-al-imran-my-lord` | 43:64 | `[[1, 9]]` | `[[3, 3]]` | هو |
| `durra-al-imran-pharaoh-divine-name` | 3:11 | `[[1, 11]]` | `[[7, 8]]` | كذبوا باياتنا |
| `durra-al-imran-pharaoh-divine-name` | 8:52 | `[[1, 12]]` | `[[7, 9]]` | كفروا بايات الله |
| `durra-al-imran-pharaoh-repetition` | 8:52 | `[[1, 17]]` | `[[7, 9], [10, 12]]` | كفروا بايات الله; فاخذهم الله بذنوبهم |
| `durra-al-imran-pharaoh-repetition` | 8:54 | `[[1, 17]]` | `[[7, 9], [10, 14]]` | كذبوا بايات ربهم; فاهلكناهم بذنوبهم واغرقنا ال فرعون |
| `durra-al-imran-pharaoh-signs` | 3:11 | `[[1, 8]]` | `[[8, 8]]` | باياتنا |
| `durra-al-imran-pharaoh-signs` | 8:52 | `[[1, 9]]` | `[[8, 9]]` | بايات الله |
| `durra-al-imran-pharaoh-signs` | 8:54 | `[[1, 9]]` | `[[8, 9]]` | بايات ربهم |
| `durra-al-imran-unfailing-promise` | 3:9 | `[[9, 13]]` | `[[9, 10], [12, 12]]` | ان الله; يخلف |
| `durra-al-imran-unfailing-promise` | 3:194 | `[[11, 14]]` | `[[11, 11], [13, 13]]` | انك; تخلف |
| `durra-al-imran-witness-muslims` | 3:52 | `[[18, 20]]` | `[[19, 19]]` | بانا |
| `durra-al-imran-witness-muslims` | 5:111 | `[[11, 13]]` | `[[12, 12]]` | باننا |
| `durra-al-imran-workers-reward` | 3:136 | `[[7, 15]]` | `[[13, 13]]` | ونعم |
| `durra-al-imran-workers-reward` | 29:58 | `[[9, 17]]` | `[[15, 15]]` | نعم |
| `durra-maidah-distorting-words` | 5:13 | `[[8, 11]]` | `[[10, 10]]` | عن |
| `durra-maidah-distorting-words` | 5:41 | `[[27, 31]]` | `[[29, 30]]` | من بعد |
| `durra-maidah-dominion-conclusions` | 5:17 | `[[29, 42]]` | `[[35, 42]]` | يخلق ما يشاء والله على كل شيء قدير |
| `durra-maidah-dominion-conclusions` | 5:18 | `[[23, 30]]` | `[[29, 30]]` | واليه المصير |
| `durra-maidah-gardens-success` | 4:13 | `[[9, 18]]` | `[[11, 11], [16, 16]]` | من; وذالك |
| `durra-maidah-gardens-success` | 5:119 | `[[9, 24]]` | `[[11, 11], [16, 16], [22, 22]]` | من; ابدا; ذالك |
| `durra-maidah-gardens-success` | 9:89 | `[[4, 13]]` | `[[6, 6], [11, 11]]` | من; ذالك |
| `durra-maidah-gardens-success` | 9:100 | `[[16, 25]]` | `[[22, 22], [23, 23]]` | ابدا; ذالك |
| `durra-maidah-gardens-success` | 57:12 | `[[12, 22]]` | `[[14, 14], [19, 20]]` | من; ذالك هو |
| `durra-maidah-gardens-success` | 58:22 | `[[31, 37]]` | `[[33, 33]]` | من |
| `durra-maidah-gardens-success` | 65:11 | `[[22, 29]]` | `[[24, 24], [29, 29]]` | من; ابدا |
| `durra-maidah-judgment-conclusions` | 5:44 | `[[33, 41]]` | `[[41, 41]]` | الكافرون |
| `durra-maidah-judgment-conclusions` | 5:45 | `[[23, 31]]` | `[[31, 31]]` | الظالمون |
| `durra-maidah-judgment-conclusions` | 5:47 | `[[8, 16]]` | `[[16, 16]]` | الفاسقون |
| `durra-maidah-messenger-clarifies` | 5:15 | `[[1, 16]]` | `[]` | — |
| `durra-maidah-messenger-clarifies` | 5:19 | `[[1, 19]]` | `[]` | — |
| `durra-maidah-moses-reminds` | 5:20 | `[[1, 9]]` | `[[5, 5]]` | يا قوم |
| `durra-maidah-moses-reminds` | 14:6 | `[[1, 8]]` | `[]` | — |
| `durra-maidah-promised-forgiveness` | 5:9 | `[[1, 10]]` | `[[7, 10]]` | لهم مغفرة واجر عظيم |
| `durra-maidah-promised-forgiveness` | 48:29 | `[[45, 54]]` | `[[51, 54]]` | منهم مغفرة واجرا عظيما |
| `durra-maidah-who-can-avert` | 5:17 | `[[11, 18]]` | `[]` | — |
| `durra-maidah-who-can-avert` | 48:11 | `[[17, 25]]` | `[[20, 20]]` | لكم |
| `durra-nisa-disclose-conceal` | 4:149 | `[[1, 5]]` | `[[3, 3]]` | خيرا |
| `durra-nisa-disclose-conceal` | 33:54 | `[[1, 5]]` | `[[3, 3]]` | شييا |
| `durra-nisa-heavens-earth` | 4:131 | `[[1, 7], [21, 32]]` | `[[29, 32]]` | وكان الله غنيا حميدا |
| `durra-nisa-heavens-earth` | 4:132 | `[[1, 10]]` | `[[8, 10]]` | وكفى بالله وكيلا |
| `durra-nisa-justice-witnesses` | 4:135 | `[[1, 8]]` | `[[6, 6], [8, 8]]` | بالقسط; لله |
| `durra-nisa-justice-witnesses` | 5:8 | `[[1, 8]]` | `[[6, 6], [8, 8]]` | لله; بالقسط |
| `durra-nisa-marital-reconciliation` | 4:128 | `[[21, 29]]` | `[[22, 22], [27, 29]]` | تحسنوا; بما تعملون خبيرا |
| `durra-nisa-marital-reconciliation` | 4:129 | `[[15, 22]]` | `[[16, 16], [21, 22]]` | تصلحوا; غفورا رحيما |
| `durra-nisa-shirk-conclusion` | 4:48 | `[[1, 20]]` | `[[17, 20]]` | فقد افترى اثما عظيما |
| `durra-nisa-shirk-conclusion` | 4:116 | `[[1, 20]]` | `[[17, 20]]` | فقد ضل ضلالا بعيدا |

## Independent check

Independently read `README.md`, `schema.json`, `tools/dataset.py`, the accepted `durra-baqarah-*` entries and pilot report, and owner rulings R186–R187. Opened every supplied author-text page from Shamela page ID 348 through 467, including discussion boundaries and the author/editor count notes. Printed every one of the 60 member ranges and all diff ranges through `tools.dataset.read_words`; checked each phrase, highlight and `diff_evidence` against the cited pages. The extractor report above was not used as evidence.

| Entry | Independent result |
| --- | --- |
| `durra-al-imran-unfailing-promise` | OK — pp. 358–361 explicitly compare 3:9 with 3:194 while explaining the same shift of grammatical person; the divine-name/address and verb-person cells are the only highlights. |
| `durra-al-imran-pharaoh-divine-name` | OK — discussion 24 question 3 compares only 3:11 / 8:52; the denial/disbelief and divine designation are explicitly contrasted. |
| `durra-al-imran-pharaoh-signs` | OK — question 4 expressly compares all three designations in 3:11, 8:52 and 8:54; no punishment wording is imported into this entry. |
| `durra-al-imran-pharaoh-repetition` | OK — question 5 is specifically the two Anfal occurrences, 8:52 / 8:54; the named sign and punishment clauses are correctly highlighted and the entry is correctly owned by `data/008.json`. |
| `durra-al-imran-clay-birds` | OK — 3:49 / 5:110 are the two places; both the masculine/feminine pronoun question and the explicit two-versus-four permission comparison are supported. Absent permission receives no invented cell. |
| `durra-al-imran-my-lord` | OK — 3:51, 19:36 and 43:64 are all explicitly listed; only the added emphatic `هو` is named as different. |
| `durra-al-imran-witness-muslims` | OK — only 3:52 / 5:111; the shortened and full `بأنا` / `بأننا` cells are exactly the named difference. |
| `durra-al-imran-first-person-forms` | OK — the grammatical appendix explicitly supplies all six examples at 11:62, 12:61, 20:10, 20:12, 20:14 and 28:7; ranges reproduce the cited clauses and only the named first-person forms are highlighted. |
| `durra-al-imran-glad-tidings` | OK — 3:126 / 8:10; the recipient, order of `به` and `قلوبكم`, and adjectival versus independent divine-attribute statement are the three explicit contrasts. |
| `durra-al-imran-workers-reward` | OK — only 3:136 / 29:58; the attached versus absent waw on `نعم` is the stated difference. |
| `durra-al-imran-messengers-scriptures` | OK — only 3:184 / 35:25; the author expressly uses the conditional tense, passive/active response and repeated prepositions to explain the contrast. The editorial continuation on printed p. 404 is not source evidence. |
| `durra-nisa-shirk-conclusion` | OK — 4:48 / 4:116; both the repetition and the two explicitly contrasted concluding clauses are covered. |
| `durra-nisa-marital-reconciliation` | OK — 4:128 / 4:129; `تحسنوا` / `تصلحوا` and the two conclusions are exactly the two stated questions. |
| `durra-nisa-heavens-earth` | OK — all three repetitions occupy two ayahs, with two disjoint ranges in 4:131 and one in 4:132; only the two present concluding formulas are highlighted. |
| `durra-nisa-justice-witnesses` | OK — 4:135 / 5:8; the two reordered prepositional phrases around `شهداء` are explicitly analyzed and correctly use whole app cells. |
| `durra-nisa-disclose-conceal` | OK — only 4:149 / 33:54; the author contrasts specific `خيرا` with general `شيئا`. The duplicated scrape on page ID 418 is one discussion. |
| `durra-maidah-promised-forgiveness` | OK — 5:9 / 48:29; the first and third questions concern the same pair and explicitly distinguish `لهم` / `منهم`, grammatical case, and nominal clause versus direct object. |
| `durra-maidah-distorting-words` | OK — only 5:13 / 5:41; `عن` versus `من بعد` is the explicit question. Other quoted verses are explanatory illustrations. |
| `durra-maidah-messenger-clarifies` | OK — 5:15 / 5:19; the author compares the contextual purposes without naming a lexical substitution, so the entry correctly has no diff. |
| `durra-maidah-dominion-conclusions` | OK — 5:17 / 5:18; the repeated dominion statement and its two explicitly named conclusions are covered in one pair. |
| `durra-maidah-who-can-avert` | OK — 5:17 / 48:11; only the added `لكم` in Fath is explicitly identified and only that existing cell is highlighted. |
| `durra-maidah-moses-reminds` | OK — 5:20 / 14:6; only the added multi-token vocative `يا قوم` is named. The later kingship discussion adds no compared place. |
| `durra-maidah-judgment-conclusions` | OK — 5:44, 5:45 and 5:47 are the exact three formulas; only `الكافرون` / `الظالمون` / `الفاسقون` differ. Printed p. 467 is editorial and was not used as evidence. |
| `durra-maidah-gardens-success` | OK — all seven explicitly listed garden passages are present: 4:13, 5:119, 9:89, 9:100, 57:12, 58:22 and 65:11. The author names `من`, `أبدا`, attached waw and emphatic `هو`; actual Hafs wording resolves the source's later inconsistent quotations. Context verses 9:88, 4:14, 5:116–117 and 58:21 are not members. |

No dataset correction was required. The full page scan found no missed eligible مسألة. Discussion 24 question 2 is a single-verse question about the syntax of the comparison particle in 3:11; discussion 36's intervening objection is a single-verse question about partitivity in 48:29, with 22:30 only an illustration. Those are the only two exclusions.

All 24 locators independently resolve to volume 1 and the stated printed-page endpoints; the pagination jumps from 424 to 426 and from 448 to 450 are real. Every entry is stored under its numerically lowest member surah. `data/003.json`, `data/004.json`, `data/005.json` and `data/011.json` are wholly new; the tracked `data/008.json` diff is a 68-line insertion only, and removing that one new object leaves its two pre-existing objects exactly equal to HEAD. No pre-change entry in any file was altered.

Final new-data counts: 24 verified entries, 60 members, 19 pairs and 5 families. Twenty-three entries have Durra-sourced diffs (54 diff-bearing member records); `durra-maidah-messenger-clarifies` is the sole entry without a diff. The 19 discussions contain 36 actual questions: 34 eligible questions map to 24 entries after 10 same-place consolidations, and the two single-passage questions above remain excluded. Repository totals are 56 verified entries and 149 member records, with no candidates. No missed entry was added and no candidate was removed.

Required checks passed without auxiliary setup:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 56 entries against private word table

~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 1.78s
```

No code comments, book text or word-table assets were added to the repository. No build, publication, commit or push was performed.

---

## Durra Anam — Shamela pages 468–557

Reviewed every supplied page in the assigned Anam chapter, Shamela 1340 page IDs 468–557 inclusive (90 pages). Comparisons and highlight evidence come from the author’s text, not editorial footnotes. No book text, raw HTML or word database was copied into the dataset repository.

## Counts and disposition

- 19 numbered discussions, comprising 25 questions (مسائل). Discussion 2 has its main question and three subsequent objections/questions; discussions 5, 6 and 17 have two questions each; the other discussions count once. Unnumbered subsidiary wording within a single question is counted with that question.
- 24 new verified entries, containing 67 member records. All 24 entries (all 67 members) have author-sourced diffs.
- 0 already-covered groups. Each proposed member set was checked against every existing entry; no exact member-set duplicate was found. Partly overlapping sets remain separate.
- 0 skipped questions. All passages were resolved; backward references in discussion 2 are documented below.
- Discussion 17’s two questions compare the same places and are combined, so 25 questions map to 24 entries.
- All 32 pre-existing entries are unchanged. The resulting working copy contains 56 verified entries and 156 member records.
- Additions are in data/003.json (1 entry), data/006.json (20 entries), data/010.json (1 entry), and data/016.json (2 entries). No README, schema, tools or tests changed.

## Edition and page metadata

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ — first edition.
All 90 raw HTML metadata records were checked: citation_volume is 2 throughout, and citation_firstpage agrees with the JSONL page_num. Printed pagination runs 478–569, skipping 480 and 549 in the supplied records. No missing printed page was invented.

## Inventory of all questions

Entry suffixes below use the prefix `durra-anam-`.

| Discussion | Questions | Shamela pages | Disposition / entry suffixes |
| --- | ---: | --- | --- |
| 1 | 1 | 468–470 | denied-truth |
| 2 | 4 | 470–478 | seeing-conjunction; birds-conjunction; provision-conjunction; seeing-fa |
| 3 | 1 | 479–481 | travel-and-look |
| 4 | 1 | 482–486 | harm-and-good |
| 5 | 2 | 487–491 | who-more-unjust; wrongdoers-criminals |
| 6 | 2 | 492–496 | listeners-number; listening-looking |
| 7 | 1 | 497–504 | consider-address |
| 8 | 1 | 505–514 | play-and-diversion |
| 9 | 1 | 515–518 | living-and-dead |
| 10 | 1 | 519–523 | signs-audience |
| 11 | 1 | 524–525 | creator-order |
| 12 | 1 | 526–528 | if-he-willed |
| 13 | 1 | 529–533 | knowing-strayers |
| 14 | 1 | 534–536 | deeds-adorned |
| 15 | 1 | 537–538 | towns-inhabitants |
| 16 | 1 | 539–542 | act-you-will-know |
| 17 | 2 | 543–548 | if-allah-willed; both questions combined |
| 18 | 1 | 549–551 | children-provision |
| 19 | 1 | 552–557 | commandments-endings |

## Every skip

None.

## Already covered

None.

## Entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-anam-denied-truth` | vol. 2, pp. 478-481; Shamela 1340 page 468-470 | 6:5, 26:6 | yes |
| `durra-anam-seeing-conjunction` | vol. 2, pp. 481-484; Shamela 1340 page 470-473 | 6:6, 16:48, 26:7, 36:31, 67:19 | yes |
| `durra-anam-birds-conjunction` | vol. 2, pp. 485-486; Shamela 1340 page 474-475 | 16:79, 67:19 | yes |
| `durra-anam-provision-conjunction` | vol. 2, pp. 481-487; Shamela 1340 page 470-476 | 6:6, 30:37, 36:31 | yes |
| `durra-anam-seeing-fa` | vol. 2, pp. 481-489; Shamela 1340 page 470-478 | 16:48, 26:7, 30:37, 34:9, 67:19 | yes |
| `durra-anam-travel-and-look` | vol. 2, pp. 490-492; Shamela 1340 page 479-481 | 6:11, 27:69, 29:20, 30:42 | yes |
| `durra-anam-harm-and-good` | vol. 2, pp. 493-497; Shamela 1340 page 482-486 | 6:17, 10:107 | yes |
| `durra-anam-who-more-unjust` | vol. 2, pp. 498-500; Shamela 1340 page 487-489 | 6:21, 7:37, 10:17 | yes |
| `durra-anam-wrongdoers-criminals` | vol. 2, pp. 498-502; Shamela 1340 page 487-491 | 6:21, 10:17 | yes |
| `durra-anam-listeners-number` | vol. 2, pp. 503-506; Shamela 1340 page 492-495 | 6:25, 10:42 | yes |
| `durra-anam-listening-looking` | vol. 2, pp. 506-507; Shamela 1340 page 495-496 | 10:42, 10:43 | yes |
| `durra-anam-consider-address` | vol. 2, pp. 508-515; Shamela 1340 page 497-504 | 6:40, 6:46, 6:47, 10:50 | yes |
| `durra-anam-play-and-diversion` | vol. 2, pp. 516-525; Shamela 1340 page 505-514 | 6:70, 7:51, 29:64, 57:20 | yes |
| `durra-anam-living-and-dead` | vol. 2, pp. 526-529; Shamela 1340 page 515-518 | 3:27, 6:95, 10:31, 30:19 | yes |
| `durra-anam-signs-audience` | vol. 2, pp. 530-534; Shamela 1340 page 519-523 | 6:97, 6:98, 6:99 | yes |
| `durra-anam-creator-order` | vol. 2, pp. 535-536; Shamela 1340 page 524-525 | 6:102, 40:62 | yes |
| `durra-anam-if-he-willed` | vol. 2, pp. 537-539; Shamela 1340 page 526-528 | 6:112, 6:137 | yes |
| `durra-anam-knowing-strayers` | vol. 2, pp. 540-544; Shamela 1340 page 529-533 | 6:117, 68:7 | yes |
| `durra-anam-deeds-adorned` | vol. 2, pp. 545-547; Shamela 1340 page 534-536 | 6:122, 10:12 | yes |
| `durra-anam-towns-inhabitants` | vol. 2, pp. 548-550; Shamela 1340 page 537-538 | 6:131, 11:117 | yes |
| `durra-anam-act-you-will-know` | vol. 2, pp. 551-554; Shamela 1340 page 539-542 | 6:135, 11:93, 39:39 | yes |
| `durra-anam-if-allah-willed` | vol. 2, pp. 555-560; Shamela 1340 page 543-548 | 6:148, 16:35 | yes |
| `durra-anam-children-provision` | vol. 2, pp. 561-563; Shamela 1340 page 549-551 | 6:151, 17:31 | yes |
| `durra-anam-commandments-endings` | vol. 2, pp. 564-569; Shamela 1340 page 552-557 | 6:151, 6:152, 6:153 | yes |

## Judgement calls

- Discussion 2’s main comparison includes its expressly assigned examples: 6:6 and 36:31 without waw; 26:7, 16:48 and 67:19 with waw. The bird objection expressly compares 16:79 with 67:19 and is a separate pair. The provision objection compares 30:37 against the just-defined class illustrated by 6:6 and 36:31. The final fa question expressly refers back to the places with waw, resolved to 16:48, 26:7, 30:37 and 67:19, and compares them with 34:9. The membership of the latter two entries therefore uses the author’s backward references, rather than a new explicit verse list. These entries partly overlap, but none has an identical set of places. Only the opening particle-bearing cells are highlighted.
- Discussion 5 expressly extends its opening waw/fa question to Araf (7:37) on Shamela page 489. Its second question concerns only the concluding descriptions of 6:21 and 10:17, so it remains a separate pair.
- Discussion 6’s follow-up asks about 10:43 versus 10:42. This is separate from the initial 6:25/10:42 pair.
- Discussion 9 says the verb forms occur in other surahs before and after Anam. Searching and reading the complete phrase in the private word table resolves the earlier occurrence to 3:27 and the later occurrences to 10:31 and 30:19. Only the second nominal/verbal predicate is highlighted; no independent person contrast is asserted.
- Supporting contextual or grammatical citations are not additional groups: for example 39:38 in discussion 4, 17:45 in discussion 6, 4:140 and 21:16–17 in discussion 8, 6:119 in discussion 13, and 11:112, 18:30, 27:67 and 23:35 in discussion 17. They illustrate the explanation rather than introduce new comparison questions.
- Source-text inconsistencies were resolved from the detailed argument and QUL wording: Naml is 27:69 in discussion 3; discussion 7 distinguishes araaytakum in 6:40/6:47 from araaytum in 6:46/10:50 despite dropped kaf in its opening; discussion 18 identifies 17:31 through khashyata imlaq in its explanation; discussion 19’s third member is 6:153 despite the final mistaken reference.
- Shamela page 544 repeats the opening of discussion 17. It is not counted twice. That discussion’s two questions are merged, with only existing words receiving cells for its additions.
- New entries retain chapter/discussion order, following the Baqarah pilot; original entries remain in their original order. Files are chosen by lowest member surah. Members within each new entry are ordered by numeric surah and ayah.
- Every range and diff was derived by exact phrase matching over tools.dataset.read_words output. Repeated phrases were explicitly scoped by occurrence: the second yamsaska in 6:17, the second wa-tukhriju in 3:27, and the second min dunihi in 16:35. Multi-token app cells, including ya qawm, were never split.
- No highlight was inferred solely from unequal wording: for example yudillu/dalla in discussion 13, sayaqulu/wa-qala and kadhdhaba/faala in discussion 17, and the unasked differences between conclusions in discussion 3 remain unhighlighted.

## Coordinate audit

Decoded Quran phrases below are a private verification record outside the dataset repository. They are not book prose or an imported word table.

| Entry suffix | Ayah | Ranges | Decoded range | Diff | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| `denied-truth` | 6:5 | `[[1, 12]]` | فقد كذبوا بالحق لما جاءهم فسوف ياتيهم انباء ما كانوا به يستهزيون | `[[3, 5], [6, 6]]` | بالحق لما جاءهم; فسوف |
| `denied-truth` | 26:6 | `[[1, 8]]` | فقد كذبوا فسياتيهم انباء ما كانوا به يستهزيون | `[[3, 3]]` | فسياتيهم |
| `seeing-conjunction` | 6:6 | `[[1, 2]]` | الم يروا | `[[1, 1]]` | الم |
| `seeing-conjunction` | 16:48 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `seeing-conjunction` | 26:7 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `seeing-conjunction` | 36:31 | `[[1, 2]]` | الم يروا | `[[1, 1]]` | الم |
| `seeing-conjunction` | 67:19 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `birds-conjunction` | 16:79 | `[[1, 8]]` | الم يروا الى الطير مسخرات في جو السماء | `[[1, 1]]` | الم |
| `birds-conjunction` | 67:19 | `[[1, 7]]` | اولم يروا الى الطير فوقهم صافات ويقبضن | `[[1, 1]]` | اولم |
| `provision-conjunction` | 6:6 | `[[1, 2]]` | الم يروا | `[[1, 1]]` | الم |
| `provision-conjunction` | 30:37 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `provision-conjunction` | 36:31 | `[[1, 2]]` | الم يروا | `[[1, 1]]` | الم |
| `seeing-fa` | 16:48 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `seeing-fa` | 26:7 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `seeing-fa` | 30:37 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `seeing-fa` | 34:9 | `[[1, 2]]` | افلم يروا | `[[1, 1]]` | افلم |
| `seeing-fa` | 67:19 | `[[1, 2]]` | اولم يروا | `[[1, 1]]` | اولم |
| `travel-and-look` | 6:11 | `[[1, 10]]` | قل سيروا في الارض ثم انظروا كيف كان عاقبة المكذبين | `[[5, 5]]` | ثم |
| `travel-and-look` | 27:69 | `[[1, 9]]` | قل سيروا في الارض فانظروا كيف كان عاقبة المجرمين | `[[5, 5]]` | فانظروا |
| `travel-and-look` | 29:20 | `[[1, 8]]` | قل سيروا في الارض فانظروا كيف بدا الخلق | `[[5, 5]]` | فانظروا |
| `travel-and-look` | 30:42 | `[[1, 11]]` | قل سيروا في الارض فانظروا كيف كان عاقبة الذين من قبل | `[[5, 5]]` | فانظروا |
| `harm-and-good` | 6:17 | `[[1, 17]]` | وان يمسسك الله بضر فلا كاشف له الا هو وان يمسسك بخير فهو على كل شيء قدير | `[[11, 11], [13, 17]]` | يمسسك; فهو على كل شيء قدير |
| `harm-and-good` | 10:107 | `[[1, 15]]` | وان يمسسك الله بضر فلا كاشف له الا هو وان يردك بخير فلا راد لفضله | `[[11, 11], [13, 15]]` | يردك; فلا راد لفضله |
| `who-more-unjust` | 6:21 | `[[1, 10]]` | ومن اظلم ممن افترى على الله كذبا او كذب باياته | `[[1, 1]]` | ومن |
| `who-more-unjust` | 7:37 | `[[1, 10]]` | فمن اظلم ممن افترى على الله كذبا او كذب باياته | `[[1, 1]]` | فمن |
| `who-more-unjust` | 10:17 | `[[1, 10]]` | فمن اظلم ممن افترى على الله كذبا او كذب باياته | `[[1, 1]]` | فمن |
| `wrongdoers-criminals` | 6:21 | `[[11, 14]]` | انه لا يفلح الظالمون | `[[14, 14]]` | الظالمون |
| `wrongdoers-criminals` | 10:17 | `[[11, 14]]` | انه لا يفلح المجرمون | `[[14, 14]]` | المجرمون |
| `listeners-number` | 6:25 | `[[1, 4]]` | ومنهم من يستمع اليك | `[[3, 3]]` | يستمع |
| `listeners-number` | 10:42 | `[[1, 4]]` | ومنهم من يستمعون اليك | `[[3, 3]]` | يستمعون |
| `listening-looking` | 10:42 | `[[1, 4]]` | ومنهم من يستمعون اليك | `[[3, 3]]` | يستمعون |
| `listening-looking` | 10:43 | `[[1, 4]]` | ومنهم من ينظر اليك | `[[3, 3]]` | ينظر |
| `consider-address` | 6:40 | `[[1, 15]]` | قل ارايتكم ان اتاكم عذاب الله او اتتكم الساعة اغير الله تدعون ان كنتم صادقين | `[[2, 2]]` | ارايتكم |
| `consider-address` | 6:46 | `[[1, 16]]` | قل ارايتم ان اخذ الله سمعكم وابصاركم وختم على قلوبكم من الاه غير الله ياتيكم به | `[[2, 2]]` | ارايتم |
| `consider-address` | 6:47 | `[[1, 14]]` | قل ارايتكم ان اتاكم عذاب الله بغتة او جهرة هل يهلك الا القوم الظالمون | `[[2, 2]]` | ارايتكم |
| `consider-address` | 10:50 | `[[1, 12]]` | قل ارايتم ان اتاكم عذابه بياتا او نهارا ماذا يستعجل منه المجرمون | `[[2, 2]]` | ارايتم |
| `play-and-diversion` | 6:70 | `[[2, 9]]` | الذين اتخذوا دينهم لعبا ولهوا وغرتهم الحياة الدنيا | `[[5, 6]]` | لعبا ولهوا |
| `play-and-diversion` | 7:51 | `[[1, 8]]` | الذين اتخذوا دينهم لهوا ولعبا وغرتهم الحياة الدنيا | `[[4, 5]]` | لهوا ولعبا |
| `play-and-diversion` | 29:64 | `[[1, 7]]` | وما هاذه الحياة الدنيا الا لهو ولعب | `[[6, 7]]` | لهو ولعب |
| `play-and-diversion` | 57:20 | `[[1, 6]]` | اعلموا انما الحياة الدنيا لعب ولهو | `[[5, 6]]` | لعب ولهو |
| `living-and-dead` | 3:27 | `[[9, 16]]` | وتخرج الحي من الميت وتخرج الميت من الحي | `[[13, 13]]` | وتخرج |
| `living-and-dead` | 6:95 | `[[6, 13]]` | يخرج الحي من الميت ومخرج الميت من الحي | `[[10, 10]]` | ومخرج |
| `living-and-dead` | 10:31 | `[[12, 19]]` | يخرج الحي من الميت ويخرج الميت من الحي | `[[16, 16]]` | ويخرج |
| `living-and-dead` | 30:19 | `[[1, 8]]` | يخرج الحي من الميت ويخرج الميت من الحي | `[[5, 5]]` | ويخرج |
| `signs-audience` | 6:97 | `[[12, 16]]` | قد فصلنا الايات لقوم يعلمون | `[[16, 16]]` | يعلمون |
| `signs-audience` | 6:98 | `[[9, 13]]` | قد فصلنا الايات لقوم يفقهون | `[[13, 13]]` | يفقهون |
| `signs-audience` | 6:99 | `[[39, 44]]` | ان في ذالكم لايات لقوم يومنون | `[[44, 44]]` | يومنون |
| `creator-order` | 6:102 | `[[1, 10]]` | ذالكم الله ربكم لا الاه الا هو خالق كل شيء | `[[4, 7], [8, 10]]` | لا الاه الا هو; خالق كل شيء |
| `creator-order` | 40:62 | `[[1, 10]]` | ذالكم الله ربكم خالق كل شيء لا الاه الا هو | `[[4, 6], [7, 10]]` | خالق كل شيء; لا الاه الا هو |
| `if-he-willed` | 6:112 | `[[16, 23]]` | ولو شاء ربك ما فعلوه فذرهم وما يفترون | `[[18, 18]]` | ربك |
| `if-he-willed` | 6:137 | `[[13, 20]]` | ولو شاء الله ما فعلوه فذرهم وما يفترون | `[[15, 15]]` | الله |
| `knowing-strayers` | 6:117 | `[[1, 11]]` | ان ربك هو اعلم من يضل عن سبيله وهو اعلم بالمهتدين | `[[5, 5]]` | من |
| `knowing-strayers` | 68:7 | `[[1, 11]]` | ان ربك هو اعلم بمن ضل عن سبيله وهو اعلم بالمهتدين | `[[5, 5]]` | بمن |
| `deeds-adorned` | 6:122 | `[[19, 24]]` | كذالك زين للكافرين ما كانوا يعملون | `[[21, 21]]` | للكافرين |
| `deeds-adorned` | 10:12 | `[[22, 27]]` | كذالك زين للمسرفين ما كانوا يعملون | `[[24, 24]]` | للمسرفين |
| `towns-inhabitants` | 6:131 | `[[1, 10]]` | ذالك ان لم يكن ربك مهلك القرى بظلم واهلها غافلون | `[[10, 10]]` | غافلون |
| `towns-inhabitants` | 11:117 | `[[1, 8]]` | وما كان ربك ليهلك القرى بظلم واهلها مصلحون | `[[8, 8]]` | مصلحون |
| `act-you-will-know` | 6:135 | `[[1, 9]]` | قل يا قوم اعملوا على مكانتكم اني عامل فسوف تعلمون | `[[8, 8]]` | فسوف |
| `act-you-will-know` | 11:93 | `[[1, 8]]` | ويا قوم اعملوا على مكانتكم اني عامل سوف تعلمون | `[[7, 7]]` | سوف |
| `act-you-will-know` | 39:39 | `[[1, 9]]` | قل يا قوم اعملوا على مكانتكم اني عامل فسوف تعلمون | `[[8, 8]]` | فسوف |
| `if-allah-willed` | 6:148 | `[[4, 14]]` | لو شاء الله ما اشركنا ولا اباونا ولا حرمنا من شيء | `[[8, 8]]` | اشركنا |
| `if-allah-willed` | 16:35 | `[[4, 21]]` | لو شاء الله ما عبدنا من دونه من شيء نحن ولا اباونا ولا حرمنا من دونه من شيء | `[[8, 8], [9, 13], [18, 19]]` | عبدنا; من دونه من شيء نحن; من دونه |
| `children-provision` | 6:151 | `[[14, 21]]` | ولا تقتلوا اولادكم من املاق نحن نرزقكم واياهم | `[[17, 17], [20, 21]]` | من; نرزقكم واياهم |
| `children-provision` | 17:31 | `[[1, 8]]` | ولا تقتلوا اولادكم خشية املاق نحن نرزقهم واياكم | `[[4, 4], [7, 8]]` | خشية; نرزقهم واياكم |
| `commandments-endings` | 6:151 | `[[38, 42]]` | ذالكم وصاكم به لعلكم تعقلون | `[[42, 42]]` | تعقلون |
| `commandments-endings` | 6:152 | `[[31, 35]]` | ذالكم وصاكم به لعلكم تذكرون | `[[35, 35]]` | تذكرون |
| `commandments-endings` | 6:153 | `[[13, 17]]` | ذالكم وصاكم به لعلكم تتقون | `[[17, 17]]` | تتقون |

## Validation and tests

- Required validator passed: `Validated 56 entries against private word table`.
- The initial exact pytest command reached all tests: 27 passed, and the real-data seed test failed only because its hardcoded sibling `../Quran/assets-src/qul-v4/words/imlaei-simple.db` does not exist beside this worktree.
- The exact pytest command was then run from the worktree inside a temporary Bubblewrap mount namespace, exposing the actual private Quran directory read-only at that expected sibling path. Result: **28 passed in 1.68s**. No assertion, test source, or dataset loader was changed. No sibling directory or symlink was created on the host filesystem.
- A separate structural comparison against HEAD confirmed all 32 original entries remain identical. Only the four data files listed above were changed/added.
- No release build, publication, commit or push was performed. The required tests exercise temporary build artifacts internally.

Validator command:

```sh
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
```

Passing test command (the mounts exist only for this process):

```sh
bwrap --bind / / --dev-bind /dev /dev --proc /proc \
  --tmpfs /tmp/claude-1000/s/617835728466/scratchpad/durra/wt \
  --bind /tmp/claude-1000/s/617835728466/scratchpad/durra/wt/b2 /tmp/claude-1000/s/617835728466/scratchpad/durra/wt/b2 \
  --ro-bind /home/ahmadjz/Documents/Quran /tmp/claude-1000/s/617835728466/scratchpad/durra/wt/Quran \
  --chdir /tmp/claude-1000/s/617835728466/scratchpad/durra/wt/b2 \
  /home/ahmadjz/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
```

## Independent check

Independently reviewed the full source interval, Shamela page IDs 468–557, against the 24 proposed entries, the private QUL word table, the accepted Baqarah conventions, and R186–R187. All 90 source records are in volume 2, and every `page_num` agrees with the corresponding raw-page `citation_firstpage`; the printed-page gaps at 480 and 549 are real source gaps. No dataset correction was required.

| Entry | Independent result |
| --- | --- |
| `durra-anam-denied-truth` | OK — 6:5/26:6 are the exact pair; the explicit object of denial and `sawfa`/prefixed `sin` are the only highlights. |
| `durra-anam-seeing-conjunction` | OK — the discussion expressly classifies 6:6, 16:48, 26:7, 36:31 and 67:19 under `alam`/`awalam`; the opening-cell highlights and short ranges match that comparison. |
| `durra-anam-birds-conjunction` | OK — the objection directly compares 16:79/67:19, separately from the broader opening classification. |
| `durra-anam-provision-conjunction` | OK — 30:37 is expressly tested against the immediately established non-waw class illustrated by 6:6/36:31; no unrelated `alam yaraw` occurrence is added. |
| `durra-anam-seeing-fa` | OK — the final question contrasts 34:9 with the four preceding, named waw places: 16:48, 26:7, 30:37 and 67:19. |
| `durra-anam-travel-and-look` | OK — all four commands are listed; the quotation identifies 27:69 despite the faulty printed numerical reference, and only `thumma`/prefixed `fa` is highlighted. |
| `durra-anam-harm-and-good` | OK — 6:17/10:107 and both explicitly contrasted parts of the second condition and answer are covered. |
| `durra-anam-who-more-unjust` | OK — 7:37 is expressly brought under the fa explanation alongside 6:21/10:17; only the opening waw/fa cell is highlighted. |
| `durra-anam-wrongdoers-criminals` | OK — the second question is exactly the 6:21/10:17 concluding pair and explicitly names `al-zalimun`/`al-mujrimun`. |
| `durra-anam-listeners-number` | OK — 6:25/10:42 and singular/plural `yastami` are explicit. |
| `durra-anam-listening-looking` | OK — the follow-up objection directly compares 10:42/10:43 and their plural/singular predicates. |
| `durra-anam-consider-address` | OK — the grammatical answer resolves the defective opening quotations and explicitly distinguishes 6:40/6:47 from 6:46/10:50 by the added address kaf. |
| `durra-anam-play-and-diversion` | OK — all four passages are named and the order of play/diversion is the explicit issue; contextual citations are excluded. |
| `durra-anam-living-and-dead` | OK — the author's plural reference to surahs before and after Anam resolves to 3:27, 10:31 and 30:19; the second nominal/verbal predicate alone is highlighted. |
| `durra-anam-signs-audience` | OK — 6:97–99 and the three explicitly contrasted audience predicates are exact. |
| `durra-anam-creator-order` | OK — 6:102/40:62 and both reordered clauses are explicit. |
| `durra-anam-if-he-willed` | OK — the repeated 6:112/6:137 wording and `rabbuka`/`Allah` distinction are exact. |
| `durra-anam-knowing-strayers` | OK — 6:117/68:7 are the stated pair; only the expressly asked omission/presence of ba is highlighted, not the unasked verbal difference. |
| `durra-anam-deeds-adorned` | OK — 6:122/10:12 and `al-kafirin`/`al-musrifin` are explicit. |
| `durra-anam-towns-inhabitants` | OK — 6:131/11:117 and `ghafilun`/`muslihun` are explicit; the locator correctly spans the source's missing printed p. 549. |
| `durra-anam-act-you-will-know` | OK — 6:135, 11:93 and 39:39 are all listed; only the presence/absence of fa on `sawfa` is highlighted. |
| `durra-anam-if-allah-willed` | OK — both questions concern the same 6:148/16:35 pair; the named verb/object additions and emphatic `nahnu` are highlighted, while the later contextual examples are excluded. |
| `durra-anam-children-provision` | OK — the explanation explicitly resolves the faulty opening quotation to 17:31 through `khashyata imlaq`; the cause expression and reversed recipient pronouns are the named differences. |
| `durra-anam-commandments-endings` | OK — the opening list and Quran wording resolve the final bad reference to 6:153; all three conclusions and their named predicates are exact. |

Missed مسائل added: none. The 19 numbered discussions contain 25 questions after counting the three subsidiary questions in discussion 2 and the second questions in discussions 5, 6 and 17. All are represented; discussion 17's two questions correctly share one entry because they compare the same pair. Thus 25 questions map to 24 entries.

Final independent counts: 24 new verified entries, 67 new members, and 67 members with book-sourced diffs. The repository total is 56 verified entries and 156 members. All 32 pre-change entries remain structurally identical: `data/016.json` preserves its original three-entry prefix and only appends two entries, while `data/003.json`, `data/006.json` and `data/010.json` are new files containing only new entries. No existing entry, code, schema, README or test was changed.

The required validator passed with `Validated 56 entries against private word table`. The required pytest command passed with `28 passed in 1.67s`; a temporary sibling `Quran` symlink exposed the private word table at the test's hard-coded path and was removed immediately afterward. No build, publication, commit or push was performed.

---

## Durra — Araf, Shamela 1340 pages 558–674

Reviewed every supplied page in the assigned range, including the heading-only pages and the closing count. Sources are the author’s discussions, not editorial footnotes. All additions are in `wt/b3/data/007.json`, the lowest member surah for every group. No existing dataset entry was modified.

## Counts

- **38 principal مسائل**, in **29 numbered discussions** (global numbers 62–90). This agrees with the author’s closing statement at vol. 2, p. 689 / Shamela 674. Discussions 3, 14, 15 and 24 contain respectively 2, 6, 3 and 2 principal questions; the other discussions contain one each.
- **35 new verified entries**, **107 member records**. The 38 principal questions yield 33 entries after five consolidations of questions about exactly the same places; two explicit subsidiary comparisons add two entries.
- **Already covered: 0.** No new complete member-place set equals any of the 32 existing entries, or any other new entry. Partial overlaps are retained as requested.
- **Principal skips: 0.** One subsidiary single-ayah chronology objection is excluded as an independent entry, and is listed below. Subsidiary objections revisiting an existing comparison remain part of that comparison rather than additional principal questions.
- **34 entries / 99 members have diffs**. The expanded gathering account has no lexical diff. Absence of a word receives no invented diff cell.
- Repository totals after this task: **67 verified entries, 196 member records**. All 32 previous entries, including the seven owner entries and all Baqarah entries, remain byte-for-byte unchanged.

## Edition and locators

Every source uses the exact Baqarah reference string:

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ

This is the first edition, جامعة أم القرى، ١٤١٨ هـ، تحقيق محمد مصطفى آيدن. Raw HTML metadata was checked for all 117 assigned pages: every `citation_volume` is 2 and every printed page agrees with `page_num`. The range is vol. 2, pp. 571–689. Printed pagination jumps from 672 to 674 and from 685 to 687; no missing printed number was invented. The shared source ID is `durra`, type `book`.

## Inventory of principal questions

Entry suffixes in this table have the prefix `durra-araf-`.

| Discussion | Global no. | Principal questions | Shamela pages | Disposition |
| --- | --- | ---: | --- | --- |
| 1 | 62 | 1 | 558–562 | iblis-refusal |
| 2 | 63 | 1 | 563–565 | iblis-respite |
| 3 | 64 | 2 | 566–571 | iblis-oath; both questions combined |
| 4 | 65 | 1 | 572–574 | afterlife-emphasis |
| 5 | 66 | 1 | 575–579 | sending-winds |
| 6 | 67 | 1 | 580–584 | sending-noah |
| 7 | 68 | 1 | 585–587 | noah-warning |
| 8 | 69 | 1 | 588–590 | chiefs-response |
| 9 | 70 | 1 | 591–593 | sincere-adviser |
| 10 | 71 | 1 | 594–598 | noah-rescue |
| 11 | 72 | 1 | 599–603 | she-camel-warning |
| 12 | 73 | 1 | 604–609 | dwelling-number |
| 13 | 74 | 1 | 610–615 | message-number; subsidiary comparison adds shuayb-punishment |
| 14 | 75 | 6 | 616–627 | lot-rebuke; lot-expulsion (questions 2–3 combined); lot-wife; lot-indecency; lot-peoples-answers |
| 15 | 76 | 3 | 628–633 | sealed-hearts; all three questions combined |
| 16 | 77 | 1 | 634–637 | pharaoh-chiefs-speaker |
| 17 | 78 | 1 | 638–640 | expulsion-by-magic |
| 18 | 79 | 1 | 641–642 | send-gatherers |
| 19 | 80 | 1 | 643–645 | sorcerers-gathering |
| 20 | 81 | 1 | 646–647 | sorcerers-arrival |
| 21 | 82 | 1 | 648–649 | promised-proximity |
| 22 | 83 | 1 | 650–652 | first-to-throw; subsidiary comparison adds sorcerers-prostration; Moses/Aaron comparison joins discussion 23 |
| 23 | 84 | 1 | 653–654 | lord-moses-aaron |
| 24 | 85 | 2 | 655–659 | pharaoh-belief-rebuke; both questions combined |
| 25 | 86 | 1 | 660–663 | pharaoh-threat |
| 26 | 87 | 1 | 664–665 | crucifixion-conjunction |
| 27 | 88 | 1 | 666–667 | return-without-harm |
| 28 | 89 | 1 | 668–671 | benefit-harm-order |
| 29 | 90 | 1 | 672–674 | refuge-hearing-knowing |

## Every exclusion / skip

| Location | Question | Reason |
| --- | --- | --- |
| Discussion 10, subsidiary objection; vol. 2, p. 611; Shamela 598 | Why is making the survivors successors mentioned before the drowning? | This asks about the ordering within 10:73, not a new comparison of two Quran places. It is not counted among the 38 principal questions. The parent comparison, including the added successor clause, is fully retained in `durra-araf-noah-rescue`. |

No principal question was skipped for uncertain identification. No exact-place duplicate needed exclusion.

## Entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-araf-iblis-refusal` | vol. 2, pp. 571-575; Shamela 1340 page 558-562 | 7:12, 7:13, 15:32, 15:33, 15:34, 15:35, 38:75, 38:76, 38:77, 38:78 | yes |
| `durra-araf-iblis-respite` | vol. 2, pp. 576-578; Shamela 1340 page 563-565 | 7:14, 7:15, 15:36, 15:37, 38:79, 38:80 | yes |
| `durra-araf-iblis-oath` | vol. 2, pp. 579-584; Shamela 1340 page 566-571 | 7:16, 15:39, 38:82 | yes |
| `durra-araf-afterlife-emphasis` | vol. 2, pp. 585-587; Shamela 1340 page 572-574 | 7:45, 11:19 | yes |
| `durra-araf-sending-winds` | vol. 2, pp. 588-592; Shamela 1340 page 575-579 | 7:57, 25:48, 30:48, 35:9 | yes |
| `durra-araf-sending-noah` | vol. 2, pp. 593-597; Shamela 1340 page 580-584 | 7:59, 11:25, 23:23 | yes |
| `durra-araf-noah-warning` | vol. 2, pp. 598-600; Shamela 1340 page 585-587 | 7:59, 11:26, 23:23 | yes |
| `durra-araf-chiefs-response` | vol. 2, pp. 601-603; Shamela 1340 page 588-590 | 7:60, 7:66, 11:27, 23:24 | yes |
| `durra-araf-sincere-adviser` | vol. 2, pp. 604-606; Shamela 1340 page 591-593 | 7:62, 7:68 | yes |
| `durra-araf-noah-rescue` | vol. 2, pp. 607-611; Shamela 1340 page 594-598 | 7:64, 10:73 | yes |
| `durra-araf-she-camel-warning` | vol. 2, pp. 612-616; Shamela 1340 page 599-603 | 7:73, 11:64, 26:156 | yes |
| `durra-araf-dwelling-number` | vol. 2, pp. 617-622; Shamela 1340 page 604-609 | 7:78, 7:91, 11:65, 11:67, 11:94, 29:37 | yes |
| `durra-araf-message-number` | vol. 2, pp. 623-628; Shamela 1340 page 610-615 | 7:79, 7:93 | yes |
| `durra-araf-shuayb-punishment` | vol. 2, pp. 627-628; Shamela 1340 page 614-615 | 7:91, 11:94, 26:189 | yes |
| `durra-araf-lot-rebuke` | vol. 2, pp. 630-634; Shamela 1340 page 617-621 | 7:81, 27:55 | yes |
| `durra-araf-lot-expulsion` | vol. 2, pp. 630-636; Shamela 1340 page 617-623 | 7:82, 27:56 | yes |
| `durra-araf-lot-wife` | vol. 2, pp. 630-637; Shamela 1340 page 617-624 | 7:83, 27:57 | yes |
| `durra-araf-lot-indecency` | vol. 2, pp. 630-638; Shamela 1340 page 617-625 | 7:80, 27:54 | yes |
| `durra-araf-lot-peoples-answers` | vol. 2, pp. 630-640; Shamela 1340 page 617-627 | 7:82, 27:56, 29:29 | yes |
| `durra-araf-sealed-hearts` | vol. 2, pp. 641-646; Shamela 1340 page 628-633 | 7:101, 10:74 | yes |
| `durra-araf-pharaoh-chiefs-speaker` | vol. 2, pp. 647-650; Shamela 1340 page 634-637 | 7:109, 26:34 | yes |
| `durra-araf-expulsion-by-magic` | vol. 2, pp. 651-653; Shamela 1340 page 638-640 | 7:110, 20:63, 26:35 | yes |
| `durra-araf-send-gatherers` | vol. 2, pp. 654-655; Shamela 1340 page 641-642 | 7:111, 26:36 | yes |
| `durra-araf-sorcerers-gathering` | vol. 2, pp. 656-658; Shamela 1340 page 643-645 | 7:113, 20:59, 26:38, 26:41 | no |
| `durra-araf-sorcerers-arrival` | vol. 2, pp. 659-660; Shamela 1340 page 646-647 | 7:113, 26:41 | yes |
| `durra-araf-promised-proximity` | vol. 2, pp. 661-662; Shamela 1340 page 648-649 | 7:114, 26:42 | yes |
| `durra-araf-first-to-throw` | vol. 2, pp. 663-665; Shamela 1340 page 650-652 | 7:115, 20:65 | yes |
| `durra-araf-sorcerers-prostration` | vol. 2, pp. 664-665; Shamela 1340 page 651-652 | 7:120, 20:70, 26:46 | yes |
| `durra-araf-lord-moses-aaron` | vol. 2, pp. 664-667; Shamela 1340 page 651-654 | 7:121, 7:122, 20:70, 26:47, 26:48 | yes |
| `durra-araf-pharaoh-belief-rebuke` | vol. 2, pp. 668-672; Shamela 1340 page 655-659 | 7:123, 20:71, 26:49 | yes |
| `durra-araf-pharaoh-threat` | vol. 2, pp. 674-677; Shamela 1340 page 660-663 | 7:123, 7:124, 20:71, 26:49 | yes |
| `durra-araf-crucifixion-conjunction` | vol. 2, pp. 678-679; Shamela 1340 page 664-665 | 7:124, 20:71, 26:49 | yes |
| `durra-araf-return-without-harm` | vol. 2, pp. 680-681; Shamela 1340 page 666-667 | 7:125, 26:50 | yes |
| `durra-araf-benefit-harm-order` | vol. 2, pp. 682-685; Shamela 1340 page 668-671 | 7:188, 10:49 | yes |
| `durra-araf-refuge-hearing-knowing` | vol. 2, pp. 687-689; Shamela 1340 page 672-674 | 7:200, 41:36 | yes |

## Judgement calls

- **Question granularity:** The five consolidations are discussion 3’s two questions, discussion 14’s questions 2–3, discussion 15’s three questions, and discussion 24’s two questions. Discussion 14’s two-place expulsion pair and three-place response family both remain because their complete place sets differ. Discussions 19 and 20 also have different complete place sets.
- **Iblis dialogue:** Discussion 1 compares the question, answer, expulsion and curse across Araf, Hijr and Sad; its ten ayah members preserve that whole comparison. Differing clauses explicitly quoted and contrasted by the author receive clause-level diffs, as in the Baqarah pilot. Discussion 2 retains the requests and answers; the subsequent time-limit verses are explanatory context for that question about fa. Discussion 3 compares the three oath formulas; the surrounding threats and exceptions are not separate comparisons.
- **Supporting comparisons:** Discussion 8 expressly compares the chiefs’ response in 7:66 with the same unprefixed speech verb in 7:60, so both join 11:27 and 23:24. Its quotation of 29:31–32 is an illustration of dialogue syntax, not another instance of the compared chiefs formula. Discussion 12’s universal singular/plural explanation also invokes the Ankabut account on p. 619; its matching dwelling statement is 29:37. The opening list expressly includes 11:65, so the singular second-person dwelling form is retained alongside the collapse formulas.
- **Subsidiary additions:** The objection on pp. 627–628 explicitly compares the quake, cry and canopy-day punishment of Shuayb’s people, yielding 7:91 / 11:94 / 26:189. The comparison on p. 664 explicitly contrasts the prostration forms at 7:120 / 20:70 / 26:46. These are additional explicit comparisons beyond the 38 principal questions. The adjacent Moses/Aaron comparison is incorporated into the following discussion’s same-place group.
- **Magic accusation:** Discussion 17’s subsidiary objection expressly introduces 20:63 and its dual possessive magic phrase, so it joins 7:110 / 26:35. The earlier Taha verses quoted to explain who is speaking are contextual, not extra members.
- **Gathering versus arrival:** Discussion 19 compares 7:113 with the expanded gathering and arrival in 26:38 / 26:41; on p. 657 the author expressly equates 20:59 with 26:38, so 20:59 is included. The audience summons and hope in 26:39–40 are surrounding narrative, not distinct matching phrases. No lexical diff is inferred from this question about narrative expansion. Discussion 20 separately names the arrival and temporal-opening constructions; its two-place group highlights those openings, not the unasked-about interrogative or Pharaoh-name placement.
- **Moses and Aaron:** Discussion 23 spans two ayahs in Araf and Shuara and part of one in Taha. Its five members include the repeated Lord and the named reversal of Moses/Aaron from p. 664. Only the belief statement is selected from 20:70; its prostration statement belongs to the separate group.
- **Threats:** Discussion 25 spans 7:123–124 and compares the future warning, cutting threat, and emphatic knowing verb with 20:71 and 26:49. Discussion 26 is a distinct three-place group concerning only the crucifixion conjunction. Attached conjunctions occupy their whole app cell; standalone thumma has its own cell.
- **Transcription problems:** Actual QUL wording and the author’s explanations resolve the opening omission of waw in the Muminun quotation (23:23), the camel passage mislabelled as Noah / 7:72 (actually Salih, 7:73), the later 26:165 reference (26:156), and the singular transcription at 11:67 (actual plural). Other recoverable slips include Araf 132 for 123, the duplicated passage on Shamela 658–659, the duplicated benefit-first quotation where the question and explanation identify 10:49’s harm-first order, and malformed quotations of 26:50 and 41:36. None required guessing a verse or app cell.
- **Other citations:** Surrounding verses used to explain tense, rhyme, pronouns or narrative order are not automatically group members. In particular, 29:28 is part of the introductory Lot narrative, while question 14.5 explicitly compares 7:80 and 27:54; question 14.6 concerns the three replies including 29:29. The extra time-limit verses, rhyming examples in Ahzab, and contextual passages in discussions 28–29 do not create additional groups.

## Coordinate review and checks

Every range and diff was derived from `tools.dataset.read_words` on `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Hand-selected phrases were matched exactly and uniquely to contiguous app-cell sequences; no cell numbers were guessed. All decoded ranges and highlights were printed and reviewed. Multi-token vocatives remain single app cells. A separate audit checked membership-set uniqueness, diff containment, lowest-surah ownership, and byte identity of all previous data files.

- Required validator command: `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` — **passed, 67 entries**.
- Required test command: `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/` — **28 passed in 1.46s**, with the temporary database-path configuration below.
- The initial test invocation returned 27 passed / 1 failed solely because the unmodified seed test expects the private DB under `../Quran`, which does not exist beside this worktree. A temporary root `conftest.py` assigned the supplied private DB path to that test module’s `WORDS` variable during collection; the same command then passed all 28 tests. No assertions, test files, or validation code were changed. The temporary configuration and authoring scripts were removed afterward. A plain invocation without that environment adjustment still needs the expected sibling database layout.
- No README or tests were edited. No build, publication, commit or push was performed; the required existing test suite exercised its own temporary build fixtures. No book text, raw HTML or word database was copied into the dataset repository.

## Final coordinate inventory

Each range is 1-based inclusive in `qul-v4-hafs`; separate spans are separated by semicolons. The phrase text remains in the private word table.

| Entry suffix | Ayah | Range cells | Diff cells |
| --- | --- | --- | --- |
| iblis-refusal | 7:12 | 1–17 | 2–5; 9–17 |
| iblis-refusal | 7:13 | 1–13 | 2–3; 10–13 |
| iblis-refusal | 15:32 | 1–8 | 3–8 |
| iblis-refusal | 15:33 | 1–11 | 2–11 |
| iblis-refusal | 15:34 | 1–5 | 2–5 |
| iblis-refusal | 15:35 | 1–6 | 3–3 |
| iblis-refusal | 38:75 | 1–14 | 3–6; 7–14 |
| iblis-refusal | 38:76 | 1–10 | 2–10 |
| iblis-refusal | 38:77 | 1–5 | 2–5 |
| iblis-refusal | 38:78 | 1–6 | 3–3 |
| iblis-respite | 7:14 | 1–5 | 2–2 |
| iblis-respite | 7:15 | 1–4 | 2–2 |
| iblis-respite | 15:36 | 1–6 | 3–3 |
| iblis-respite | 15:37 | 1–4 | 2–2 |
| iblis-respite | 38:79 | 1–6 | 3–3 |
| iblis-respite | 38:80 | 1–4 | 2–2 |
| iblis-oath | 7:16 | 1–7 | 2–3 |
| iblis-oath | 15:39 | 1–10 | 2–4 |
| iblis-oath | 38:82 | 1–4 | 2–2 |
| afterlife-emphasis | 7:45 | 1–10 | — |
| afterlife-emphasis | 11:19 | 1–11 | 10–10 |
| sending-winds | 7:57 | 1–4 | 3–3 |
| sending-winds | 25:48 | 1–4 | 3–3 |
| sending-winds | 30:48 | 1–4 | 3–3 |
| sending-winds | 35:9 | 1–4 | 3–3 |
| sending-noah | 7:59 | 1–5 | 1–1 |
| sending-noah | 11:25 | 1–5 | 1–1 |
| sending-noah | 23:23 | 1–5 | 1–1 |
| noah-warning | 7:59 | 8–20 | 20–20 |
| noah-warning | 11:26 | 1–11 | 11–11 |
| noah-warning | 23:23 | 8–16 | 15–16 |
| chiefs-response | 7:60 | 1–4 | 1–1 |
| chiefs-response | 7:66 | 1–6 | 1–1 |
| chiefs-response | 11:27 | 1–6 | 1–1 |
| chiefs-response | 23:24 | 1–6 | 1–1 |
| sincere-adviser | 7:62 | 1–5 | 4–5 |
| sincere-adviser | 7:68 | 1–7 | 4–7 |
| noah-rescue | 7:64 | 1–10 | 2–2; 3–3 |
| noah-rescue | 10:73 | 1–12 | 2–2; 3–3; 7–8 |
| she-camel-warning | 7:73 | 29–34 | 34–34 |
| she-camel-warning | 11:64 | 12–17 | 17–17 |
| she-camel-warning | 26:156 | 1–7 | 6–7 |
| dwelling-number | 7:78 | 3–6 | 5–5 |
| dwelling-number | 7:91 | 3–6 | 5–5 |
| dwelling-number | 11:65 | 3–7 | 5–5 |
| dwelling-number | 11:67 | 5–8 | 7–7 |
| dwelling-number | 11:94 | 15–18 | 17–17 |
| dwelling-number | 29:37 | 4–7 | 6–6 |
| message-number | 7:79 | 1–10 | 7–7 |
| message-number | 7:93 | 1–10 | 7–7 |
| shuayb-punishment | 7:91 | 1–2 | 2–2 |
| shuayb-punishment | 11:94 | 11–14 | 14–14 |
| shuayb-punishment | 26:189 | 1–5 | 3–5 |
| lot-rebuke | 7:81 | 1–11 | 11–11 |
| lot-rebuke | 27:55 | 1–11 | 11–11 |
| lot-expulsion | 7:82 | 1–13 | 1–1; 8–8 |
| lot-expulsion | 27:56 | 1–15 | 1–1; 8–10 |
| lot-wife | 7:83 | 1–7 | 5–5 |
| lot-wife | 27:57 | 1–7 | 5–5 |
| lot-indecency | 7:80 | 1–13 | 7–13 |
| lot-indecency | 27:54 | 1–8 | 7–8 |
| lot-peoples-answers | 7:82 | 1–10 | 8–10 |
| lot-peoples-answers | 27:56 | 1–12 | 8–12 |
| lot-peoples-answers | 29:29 | 10–23 | 17–23 |
| sealed-hearts | 7:101 | 11–23 | 19–20; 23–23 |
| sealed-hearts | 10:74 | 10–22 | 15–15; 19–19; 22–22 |
| pharaoh-chiefs-speaker | 7:109 | 1–9 | 2–5 |
| pharaoh-chiefs-speaker | 26:34 | 1–7 | 2–3 |
| expulsion-by-magic | 7:110 | 1–7 | — |
| expulsion-by-magic | 20:63 | 5–10 | 10–10 |
| expulsion-by-magic | 26:35 | 1–8 | 6–6 |
| send-gatherers | 7:111 | 1–7 | 4–4 |
| send-gatherers | 26:36 | 1–7 | 4–4 |
| sorcerers-gathering | 7:113 | 1–11 | — |
| sorcerers-gathering | 20:59 | 1–8 | — |
| sorcerers-gathering | 26:38 | 1–5 | — |
| sorcerers-gathering | 26:41 | 1–12 | — |
| sorcerers-arrival | 7:113 | 1–11 | 1–1 |
| sorcerers-arrival | 26:41 | 1–12 | 1–2 |
| promised-proximity | 7:114 | 1–5 | — |
| promised-proximity | 26:42 | 1–6 | 4–4 |
| first-to-throw | 7:115 | 1–10 | 9–10 |
| first-to-throw | 20:65 | 1–11 | 9–11 |
| sorcerers-prostration | 7:120 | 1–3 | 3–3 |
| sorcerers-prostration | 20:70 | 1–3 | 3–3 |
| sorcerers-prostration | 26:46 | 1–3 | 3–3 |
| lord-moses-aaron | 7:121 | 1–4 | 4–4 |
| lord-moses-aaron | 7:122 | 1–3 | 1–1; 2–3 |
| lord-moses-aaron | 20:70 | 4–8 | 7–8 |
| lord-moses-aaron | 26:47 | 1–4 | 4–4 |
| lord-moses-aaron | 26:48 | 1–3 | 1–1; 2–3 |
| pharaoh-belief-rebuke | 7:123 | 1–8 | 2–2; 4–4 |
| pharaoh-belief-rebuke | 20:71 | 1–7 | 3–3 |
| pharaoh-belief-rebuke | 26:49 | 1–7 | 3–3 |
| pharaoh-threat | 7:123 | 18–19 | 18–18 |
| pharaoh-threat | 7:124 | 1–5 | 1–1 |
| pharaoh-threat | 20:71 | 13–26 | 13–13; 22–22 |
| pharaoh-threat | 26:49 | 13–19 | 13–13; 15–15 |
| crucifixion-conjunction | 7:124 | 6–8 | 6–6 |
| crucifixion-conjunction | 20:71 | 18–21 | 18–18 |
| crucifixion-conjunction | 26:49 | 20–21 | 20–20 |
| return-without-harm | 7:125 | 1–5 | — |
| return-without-harm | 26:50 | 1–7 | 2–3 |
| benefit-harm-order | 7:188 | 1–11 | 5–5; 7–7 |
| benefit-harm-order | 10:49 | 1–11 | 5–5; 7–7 |
| refuge-hearing-knowing | 7:200 | 1–10 | 9–10 |
| refuge-hearing-knowing | 41:36 | 1–11 | 9–11 |

## Independent check

Independently read `README.md`, `schema.json`, `tools/dataset.py`, the accepted `durra-baqarah-*` entries and their review, and owner rulings R186–R187. Opened every author-text page from Shamela page ID 558 through 674, including each full question, answer and subsidiary objection. Printed every retained range and diff through `tools.dataset.read_words`; all 100 retained member ranges decode to the intended passages, and all 93 retained member diffs are contained in those ranges and name only contrasts supported by the cited discussion. Checked all 34 locator endpoints against `page_num`; every printed page and Shamela range is correct, including the pagination jumps, and this section is in volume 2. Every entry contains surah 7 and is correctly stored in `data/007.json`. No prior data file or existing entry changed.

The accepted Baqarah standard makes the author's compared passages the members and excludes a verse used only as explanatory support. Applying that rule removed seven unsupported member records: 7:66 from `chiefs-response`; 11:65 and 29:37 from `dwelling-number`; 20:59 from `sorcerers-gathering`; and the three members of the removed `sorcerers-prostration` entry. The Taha member 20:63 remains in `expulsion-by-magic`: unlike a passing illustration, it is the subject of an explicit subsidiary objection and answer applying the same named `بسحره` / `بسحرهما` contrast.

| Entry | Independent result |
| --- | --- |
| `durra-araf-iblis-refusal` | OK — the three refusal questions, differently worded replies, expulsion commands and curse forms are the places compared on pp. 571–575; ranges and conservative named diffs are supported. |
| `durra-araf-iblis-respite` | OK — all six request/answer members belong; pp. 576–578 explicitly discuss fa on both the request and response. |
| `durra-araf-iblis-oath` | OK — 7:16, 15:39 and 38:82 are the three oath formulas in the two questions; the highlighted formula and conjunction/address cells are explicit on pp. 580–584. |
| `durra-araf-afterlife-emphasis` | OK — only 7:45 / 11:19; the added independent `هم` is the named contrast on pp. 585–587. |
| `durra-araf-sending-winds` | OK — the four places are listed at the opening and the present/past sending verbs are the precise subject of pp. 588–592. |
| `durra-araf-sending-noah` | OK — the three openings are compared on pp. 593–597; only their first cells carry the named waw contrast. |
| `durra-araf-noah-warning` | OK — the three conclusions are the compared warnings on p. 598; `عظيم`, `أليم`, and `أفلا تتقون` are correctly ranged and highlighted. |
| `durra-araf-chiefs-response` | CHANGED — removed 7:66, which p. 603 adduces only as corroborating explanatory evidence. The principal comparison is exactly 7:60 / 11:27 / 23:24, with `قال` / `فقال` highlighted. |
| `durra-araf-sincere-adviser` | OK — only 7:62 / 7:68; pp. 604–606 explicitly contrast the verbal advice with the nominal adviser formula. |
| `durra-araf-noah-rescue` | OK — only 7:64 / 10:73; pp. 607–611 expressly contrast the rescue verbs, relative forms and added successor clause. The chronological objection on p. 611 is internal to 10:73 and creates no additional member. |
| `durra-araf-she-camel-warning` | OK — the three warning clauses are compared on pp. 612–616 and the differing conclusions are exactly the highlighted cells. |
| `durra-araf-dwelling-number` | CHANGED — removed 11:65, which is setup text rather than an `فأصبحوا في دارهم/ديارهم` destruction formula, and 29:37, which is referenced only in the general explanatory premise. The four directly compared formulas 7:78, 7:91, 11:67 and 11:94 remain with only the dwelling noun highlighted. |
| `durra-araf-message-number` | OK — 7:79 / 7:93 and singular/plural `رسالة/رسالات` are the exact question on pp. 623–626. |
| `durra-araf-shuayb-punishment` | OK — the explicit subsidiary question on pp. 627–628 compares the quake, cry and canopy-day punishment; all three named forms are retained. |
| `durra-araf-lot-rebuke` | OK — question 1 of discussion 75 compares only 7:81 / 27:55 and explicitly names `مسرفون/تجهلون`. |
| `durra-araf-lot-expulsion` | OK — questions 2–3 compare the same 7:82 / 27:56 formulas; the conjunction and pronoun/named-household contrasts are explicit. |
| `durra-araf-lot-wife` | OK — question 4 compares only 7:83 / 27:57 and explicitly contrasts `كانت/قدرناها`. |
| `durra-araf-lot-indecency` | OK — question 5 compares only 7:80 / 27:54; the two differing clauses are fully and correctly ranged. |
| `durra-araf-lot-peoples-answers` | OK — question 6 explicitly compares the expulsion replies in 7:82 / 27:56 with the punishment demand in 29:29; its answer clauses, not the separately handled conjunction, are highlighted. |
| `durra-araf-sealed-hearts` | OK — all three questions compare 7:101 / 10:74; the added `به`, subject form and `الكافرين/المعتدين` cells are exactly the named contrasts. |
| `durra-araf-pharaoh-chiefs-speaker` | OK — only 7:109 / 26:34; pp. 647–650 explicitly compare the chiefs speaking with Pharaoh speaking to the chiefs. |
| `durra-araf-expulsion-by-magic` | OK — 7:110 / 26:35 are the principal pair and 20:63 is explicitly tested in the subsidiary objection on p. 653. Only the named added means `بسحره/بسحرهما` is highlighted; no unsupported dual-verb diff is inferred. |
| `durra-araf-send-gatherers` | OK — only 7:111 / 26:36; `وأرسل/وابعث` is the explicit question on pp. 654–655. |
| `durra-araf-sorcerers-gathering` | CHANGED — removed 20:59, which is explanatory evidence introduced by `كما قال`, not part of the principal Araf/Shuara comparison. The retained 7:113, 26:38 and 26:41 ranges cover the compressed arrival and the expanded gathering-to-arrival sequence; the author designates no lexical diff. |
| `durra-araf-sorcerers-arrival` | OK — only 7:113 / 26:41; pp. 659–660 expressly equate `وجاء` with `فلما جاء` to explain the construction. |
| `durra-araf-promised-proximity` | OK — only 7:114 / 26:42; the added `إذا` is the named difference on pp. 661–662. |
| `durra-araf-first-to-throw` | OK — only 7:115 / 20:65; the two alternative final formulas are explicitly compared on p. 663. |
| `durra-araf-lord-moses-aaron` | OK — discussion 84 directly compares the Araf and Shuara two-ayah formulas with Taha; repetition of `رب`, omission of `العالمين`, and Moses/Aaron order are all explicitly discussed and correctly highlighted. |
| `durra-araf-pharaoh-belief-rebuke` | OK — the two questions compare 7:123, 20:71 and 26:49; naming Pharaoh and `به/له` are the exact contrasts on pp. 668–672. |
| `durra-araf-pharaoh-threat` | OK — 7:123–124, 20:71 and 26:49 supply the compared threat sequence; the future-warning particles, fa on the cutting threat and Taha's concluding emphatic knowing verb are explicit on pp. 674–677. |
| `durra-araf-crucifixion-conjunction` | OK — 7:124, 20:71 and 26:49 are the three direct places; only `ثم/و` is highlighted as named on pp. 678–679. |
| `durra-araf-return-without-harm` | OK — only 7:125 / 26:50; `لا ضير` is the explicit addition on pp. 680–681. |
| `durra-araf-benefit-harm-order` | OK — only 7:188 / 10:49; the reversed `نفعا/ضرا` cells are exactly the subject of pp. 682–685. |
| `durra-araf-refuge-hearing-knowing` | OK — only 7:200 / 41:36; indefinite/definite attributes and the added `هو` are explicitly named on pp. 687–689. |

Removed entry: `durra-araf-sorcerers-prostration`. Page 664 introduces the three prostration forms only with `ومثله` as a passing illustration while answering the preceding first-to-throw question. It is not a principal or subsidiary question, so under the accepted standard it is not an independent dataset entry.

Missed مسائل added: none. All 38 principal مسائل counted by the author are represented. They map to 33 principal entries after five same-place consolidations; the explicit Shuayb-punishment subsidiary comparison adds one entry. The single-place chronology objection at p. 611 remains correctly excluded.

Final counts: 34 new verified entries, 100 member records, 33 entries / 93 members with book-sourced diffs, and one entry without a diff. Repository totals are 66 verified entries and 189 member records; all 32 pre-existing entries are untouched. No exact member set duplicates a prior entry.

Final verification:

- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: `Validated 66 entries against private word table`.
- `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: `28 passed in 1.47s`.
- No build, publication, commit or push was performed.

---

## Durra pages 675–851 — b4

Reviewed every author-text discussion within Shamela 1340 page IDs 675–851, from Anfal through the first two Bani Israil discussions. No editor footnote supplies membership or diff evidence.

## Counts

- 43 numbered discussions containing 59 questions (مسائل), counted from the questions actually present.
- 44 verified entries added; 58 eligible questions, with 14 further questions consolidated into entries for the same places.
- 0 groups already covered by an existing entry; all 32 pre-existing entries are unchanged.
- 1 skipped question; no unresolved passage identifications.
- 113 new member records; all 44 entries have a book-sourced diff on at least one member.

## Complete question inventory

Numbers 91–123 are the global numbers printed in the source; Nahl and Bani Israil use their local discussion numbers. Entry suffixes are shown below; the entry table gives full IDs. Adjacent chapter labels in the scraped metadata sometimes change before the prior discussion ends; the author’s actual headings and closing sentences determine chapter membership.

| Chapter / discussion | Shamela pages | Questions | Disposition / suffix |
| --- | --- | ---: | --- |
| Anfal 91 | 676–680 | 1 | taste-punishment |
| Anfal 92 | 681–683 | 1 | striving-order |
| Baraah 93 | 685–688 | 1 | unguided-people |
| Baraah 94 | 689–694 | 1 | extinguishing-light |
| Baraah 95 | 695–696 | 1 | disbelief-preposition |
| Baraah 96 | 697–703 | 4 | wealth-children |
| Baraah 97 | 704–708 | 2 | sealed-hearts |
| Baraah 98 | 709–713 | 2 | deeds-return |
| Baraah 99 | 714–717 | 2 | written-reward |
| Yunus 100 | 718–720 | 1 | harm-benefit |
| Yunus 101 | 721–726 | 3 | word-fulfilled |
| Yunus 102 | 727–732 | 3 | heavens-ma-man (questions 1–2); heavens-repeated-ma (question 3) |
| Yunus 103 | 733–734 | 1 | commanded-faith |
| Yunus 104 | 735–737 | 1 | guidance-straying |
| Hud 105 | 738–740 | 1 | losers |
| Hud 106 | 741–743 | 1 | mercy-order |
| Hud 107 | 744–744 | 1 | worldly-curse |
| Hud 108 | 745–748 | 1 | doubt-address |
| Hud 109 | 749–752 | 1 | seized-by-cry |
| Hud 110 | 753–754 | 1 | SKIPPED: intra-ayah inflection |
| Hud 111 | 755–757 | 2 | night-departure |
| Hud 112 | 758–762 | 1 | shuayb-said |
| Hud 113 | 763–767 | 1 | moses-authority |
| Hud 114 | 768–774 | 1 | destroying-towns |
| Hud 115 | 775–778 | 1 | when-command-came |
| Yusuf 116 | 780–783 | 1 | maturity |
| Yusuf 117 | 784–787 | 1 | messengers-before |
| Yusuf 118 | 788–792 | 1 | travel-conjunction |
| Yusuf 119 | 793–796 | 3 | abode-hereafter |
| Rad 120 | 797–798 | 1 | reflection-understanding |
| Ibrahim 121 | 799–800 | 1 | rain-for-you |
| Hijr 122 | 801–802 | 1 | curse-possession |
| Hijr 123 | 803–805 | 1 | signs-number |
| Nahl 1 | 806–812 | 2 | signs-reflection |
| Nahl 2 | 813–821 | 1 | ships-order |
| Nahl 3 | 822–824 | 1 | hell-dwelling |
| Nahl 4 | 825–827 | 1 | enjoyment-warning |
| Nahl 5 | 828–832 | 1 | accountability |
| Nahl 6 | 833–838 | 3 | hearing-understanding-reflection (questions 1–2); cattle-pronoun (question 3) |
| Nahl 7 | 839–841 | 1 | old-age |
| Nahl 8 | 842–843 | 1 | denying-favor |
| Bani Israil 1 | 844–846 | 1 | varied-examples |
| Bani Israil 2 | 847–851 | 1 | no-protector |

The closing Yusuf count at page 796 says five questions, but discussion 119 explicitly adds a third question after its initial two (page 795). Counting all questions actually present gives six in Yusuf and 59 in this range. Nahl discussion 2 poses the two linked word-order/conjunction contrasts as one question, matching the chapter’s closing total of eleven. Pages 675, 684 and 779 are introductory/closing material, not additional questions.

## Every skip

| Discussion | Locator | Reason |
| --- | --- | --- |
| Hud 6 (global 110) | vol. 2, pp. 768-769; Shamela 1340 page 753-754 | The question compares inflection of the two occurrences of Thamud within 11:68, not two Quran places. The citation of 11:95 explains the tribe-wide destruction; it is supporting evidence, not a second near-identical passage under comparison. |

## Entries

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| durra-anfal-taste-punishment | vol. 2, pp. 691-695; Shamela 1340 page 676-680 | 7:39, 8:35 | yes |
| durra-anfal-striving-order | vol. 2, pp. 696-698; Shamela 1340 page 681-683 | 8:72, 9:20 | yes |
| durra-baraah-unguided-people | vol. 2, pp. 700-703; Shamela 1340 page 685-688 | 9:19, 9:24, 9:37 | yes |
| durra-baraah-extinguishing-light | vol. 2, pp. 704-709; Shamela 1340 page 689-694 | 9:32, 61:8 | yes |
| durra-baraah-disbelief-preposition | vol. 2, pp. 710-711; Shamela 1340 page 695-696 | 9:54, 9:80, 9:84 | yes |
| durra-baraah-wealth-children | vol. 2, pp. 712-718; Shamela 1340 page 697-703 | 9:55, 9:85 | yes |
| durra-baraah-sealed-hearts | vol. 2, pp. 719-723; Shamela 1340 page 704-708 | 9:87, 9:93 | yes |
| durra-baraah-deeds-return | vol. 2, pp. 724-728; Shamela 1340 page 709-713 | 9:94, 9:105 | yes |
| durra-baraah-written-reward | vol. 2, pp. 729-732; Shamela 1340 page 714-717 | 9:120, 9:121 | yes |
| durra-yunus-harm-benefit | vol. 2, pp. 733-735; Shamela 1340 page 718-720 | 10:18, 25:55 | yes |
| durra-yunus-word-fulfilled | vol. 2, pp. 736-741; Shamela 1340 page 721-726 | 10:33, 40:6 | yes |
| durra-yunus-heavens-ma-man | vol. 2, pp. 742-745; Shamela 1340 page 727-730 | 10:55, 10:66 | yes |
| durra-yunus-heavens-repeated-ma | vol. 2, pp. 742-747; Shamela 1340 page 727-732 | 10:55, 10:68 | yes |
| durra-yunus-commanded-faith | vol. 2, pp. 748-749; Shamela 1340 page 733-734 | 10:104, 27:91 | yes |
| durra-yunus-guidance-straying | vol. 2, pp. 750-752; Shamela 1340 page 735-737 | 10:108, 27:92 | yes |
| durra-hud-losers | vol. 2, pp. 753-755; Shamela 1340 page 738-740 | 11:22, 16:109 | yes |
| durra-hud-mercy-order | vol. 2, pp. 756-758; Shamela 1340 page 741-743 | 11:28, 11:63 | yes |
| durra-hud-worldly-curse | vol. 2, pp. 759-759; Shamela 1340 page 744-744 | 11:60, 11:99 | yes |
| durra-hud-doubt-address | vol. 2, pp. 760-763; Shamela 1340 page 745-748 | 11:62, 14:9 | yes |
| durra-hud-seized-by-cry | vol. 2, pp. 764-767; Shamela 1340 page 749-752 | 11:67, 11:94 | yes |
| durra-hud-night-departure | vol. 2, pp. 770-772; Shamela 1340 page 755-757 | 11:81, 15:65 | yes |
| durra-hud-shuayb-said | vol. 2, pp. 773-777; Shamela 1340 page 758-762 | 7:85, 11:84, 29:36 | yes |
| durra-hud-moses-authority | vol. 2, pp. 778-782; Shamela 1340 page 763-767 | 11:96, 23:45, 40:23, 43:46 | yes |
| durra-hud-destroying-towns | vol. 2, pp. 783-789; Shamela 1340 page 768-774 | 11:117, 28:59 | yes |
| durra-hud-when-command-came | vol. 2, pp. 790-793; Shamela 1340 page 775-778 | 11:58, 11:66, 11:82, 11:94, 29:31, 29:33 | yes |
| durra-yusuf-maturity | vol. 2, pp. 795-798; Shamela 1340 page 780-783 | 12:22, 28:14 | yes |
| durra-yusuf-messengers-before | vol. 2, pp. 799-802; Shamela 1340 page 784-787 | 12:109, 16:43, 21:7, 22:52, 25:20 | yes |
| durra-yusuf-travel-conjunction | vol. 2, pp. 803-807; Shamela 1340 page 788-792 | 12:109, 22:46, 30:9, 35:44, 40:21, 40:82, 47:10 | yes |
| durra-yusuf-abode-hereafter | vol. 2, pp. 808-811; Shamela 1340 page 793-796 | 6:32, 7:169, 12:109 | yes |
| durra-rad-reflection-understanding | vol. 2, pp. 812-813; Shamela 1340 page 797-798 | 13:3, 13:4 | yes |
| durra-ibrahim-rain-for-you | vol. 2, pp. 814-815; Shamela 1340 page 799-800 | 14:32, 27:60 | yes |
| durra-hijr-curse-possession | vol. 2, pp. 816-817; Shamela 1340 page 801-802 | 15:35, 38:78 | yes |
| durra-hijr-signs-number | vol. 2, pp. 818-820; Shamela 1340 page 803-805 | 15:75, 15:77 | yes |
| durra-nahl-signs-reflection | vol. 1, pp. 821-827; Shamela 1340 page 806-812 | 16:11, 16:12, 16:13 | yes |
| durra-nahl-ships-order | vol. 1, pp. 828-836; Shamela 1340 page 813-821 | 16:14, 35:12 | yes |
| durra-nahl-hell-dwelling | vol. 1, pp. 837-839; Shamela 1340 page 822-824 | 16:29, 39:72, 40:76 | yes |
| durra-nahl-enjoyment-warning | vol. 1, pp. 840-842; Shamela 1340 page 825-827 | 16:55, 29:66, 30:34 | yes |
| durra-nahl-accountability | vol. 1, pp. 843-847; Shamela 1340 page 828-832 | 16:61, 35:45 | yes |
| durra-nahl-hearing-understanding-reflection | vol. 1, pp. 848-852; Shamela 1340 page 833-837 | 16:65, 16:67, 16:69 | yes |
| durra-nahl-cattle-pronoun | vol. 1, pp. 848-853; Shamela 1340 page 833-838 | 16:66, 23:21 | yes |
| durra-nahl-old-age | vol. 1, pp. 854-856; Shamela 1340 page 839-841 | 16:70, 22:5 | yes |
| durra-nahl-denying-favor | vol. 1, pp. 857-858; Shamela 1340 page 842-843 | 16:72, 29:67 | yes |
| durra-bani-israil-varied-examples | vol. 1, pp. 859-861; Shamela 1340 page 844-846 | 17:41, 17:89, 18:54 | yes |
| durra-bani-israil-no-protector | vol. 1, pp. 862-866; Shamela 1340 page 847-851 | 17:68, 17:69, 17:75, 17:86 | yes |

## Edition, metadata and judgement calls

- Every source uses the exact Baqarah reference string: الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ. This is the first edition specified for the task.
- Checked `citation_volume` and `citation_firstpage` in every cited raw HTML page. IDs 675–805 identify volume 2, printed pp. 690–820. IDs 806–851 identify volume 1, printed pp. 821–866. The volume reset is unusual, but both the raw title and citation metadata agree. Locators preserve the supplied volume value, and the Shamela IDs identify the pages unambiguously; no alternative physical-volume attribution was guessed.
- The 14 consolidations are Baraah discussions 96 (three additional questions), 97–99 (one each); Yunus 101 (two), 102 questions 1–2 (one); Hud 111 (one); Yusuf 119 (two); Nahl 1 (one) and Nahl 6 questions 1–2 (one). Yunus 102 question 3 and Nahl 6 question 3 compare different places, so they have separate entries.
- Misprinted or corrupted references are resolved by the quoted wording, the author’s explanation and the private Hafs word table: Baraah 95 is 9:54, not the printed 9:45; Baraah 98’s second verse is 9:105 despite repeating 9:94; Hud 106’s Salih verse is 11:63, not 11:23; Nahl 6’s Muminun comparison is 23:21. The omitted `wa-sturaddun`/believers wording in Baraah 98’s opening quotation is restored by the author’s explicitly named contrasts and subsequent explanation. No corrupted quotation was used as Quran text.
- Explicit extensions of the lexical comparison are retained: Hud 113 includes 23:45 (page 766), Hud 115 includes 29:31 and 29:33 (pages 777–778), Yusuf 117 includes 25:20 and 22:52 (pages 785–787), Yusuf 118 includes all seven individually discussed travel passages, and Yusuf 119 retains the explicitly recalled 6:32 parallel. Hud 114 compares both clauses in 28:59, stored as two disjoint ranges in its single member record.
- Supporting context is not automatically membership. Examples include the other punishments used to explain feminine agreement in Hud 109, the earlier wife exception at 15:60 explaining Hud 111, 46:15 explaining maturity, and the singular warning at 39:8 explaining the plural command in Nahl 4. Nahl 4’s focal comparison is the three enjoyment warnings (16:55, 29:66, 30:34); their preceding narrative verses provide context. Bani Israil 2’s explanatory citations likewise do not become additional members.
- Ranges cover the compared phrases, not unrelated surrounding narrative. Diffs identify only the named contrasts; no highlighting was inferred from other unequal words. Missing words have no diff on the member lacking them. Nahl 6 questions 1–2 share the three sign-formula verses: the explanation of their common singular noun adds no diff, while the named hearing/understanding/reflection terms do. The passive/active distinction in Baraah 97 occupies the same undiacritized app cell; its position is still the correct cell for the named verbal contrast.
- Existing arrays retain their prior entry order and objects; appended book entries follow source discussion order, as in Baqarah. Every new entry is in its lowest member surah file. The report’s coordinate audit is outside the dataset repository; no book text, raw HTML or word table was added to the repository.

## Verification

- Required validator command passed: `Validated 76 entries against private word table` (32 original + 44 new).
- The initial required pytest command had 27 passes and one environment failure: its hard-coded sibling `Quran` word-table path does not exist beside this worktree. The tests themselves were not changed. A temporary pytest plugin supplied the task’s actual private database path to the test module, then the same command was rerun with `PYTHONPATH` and `PYTEST_PLUGINS` selecting that configuration: **28 passed in 2.26s**. The temporary plugin was removed afterward. No test assertions were disabled or changed.
- Compared every original entry against git HEAD by ID and full object equality: all 32 are unchanged. README, schema, tools and tests are untouched. `git diff --check` passes.
- No release build, publish, commit or push was performed. The required tests use their own temporary build fixtures.

## Coordinate audit

All ranges were found by exact contiguous phrase matching against tools.dataset.read_words on the supplied private QUL database; every range match was required to be unique. Diff coordinates were matched independently within those ranges. Only the single named min cell is retained in the two verses with more than one min.

| Entry id | Ayah | Ranges | Decoded range | Diff | Decoded diff |
| --- | --- | --- | --- | --- | --- |
| durra-anfal-taste-punishment | 7:39 | [[10, 14]] | فذوقوا العذاب بما كنتم تكسبون | [[14, 14]] | تكسبون |
| durra-anfal-taste-punishment | 8:35 | [[9, 13]] | فذوقوا العذاب بما كنتم تكفرون | [[13, 13]] | تكفرون |
| durra-anfal-striving-order | 8:72 | [[2, 10]] | الذين امنوا وهاجروا وجاهدوا باموالهم وانفسهم في سبيل الله | [[6, 7], [8, 10]] | باموالهم وانفسهم; في سبيل الله |
| durra-anfal-striving-order | 9:20 | [[1, 9]] | الذين امنوا وهاجروا وجاهدوا في سبيل الله باموالهم وانفسهم | [[5, 7], [8, 9]] | في سبيل الله; باموالهم وانفسهم |
| durra-baraah-unguided-people | 9:19 | [[20, 24]] | والله لا يهدي القوم الظالمين | [[24, 24]] | الظالمين |
| durra-baraah-unguided-people | 9:24 | [[29, 33]] | والله لا يهدي القوم الفاسقين | [[33, 33]] | الفاسقين |
| durra-baraah-unguided-people | 9:37 | [[27, 31]] | والله لا يهدي القوم الكافرين | [[31, 31]] | الكافرين |
| durra-baraah-extinguishing-light | 9:32 | [[1, 6]] | يريدون ان يطفيوا نور الله بافواههم | [[2, 3]] | ان يطفيوا |
| durra-baraah-extinguishing-light | 61:8 | [[1, 5]] | يريدون ليطفيوا نور الله بافواههم | [[2, 2]] | ليطفيوا |
| durra-baraah-disbelief-preposition | 9:54 | [[9, 11]] | كفروا بالله وبرسوله | [[11, 11]] | وبرسوله |
| durra-baraah-disbelief-preposition | 9:80 | [[18, 20]] | كفروا بالله ورسوله | [[20, 20]] | ورسوله |
| durra-baraah-disbelief-preposition | 9:84 | [[13, 15]] | كفروا بالله ورسوله | [[15, 15]] | ورسوله |
| durra-baraah-wealth-children | 9:55 | [[1, 17]] | فلا تعجبك اموالهم ولا اولادهم انما يريد الله ليعذبهم بها في الحياة الدنيا وتزهق انفسهم وهم كافرون | [[1, 1], [4, 4], [9, 9], [12, 12]] | فلا; ولا; ليعذبهم; الحياة |
| durra-baraah-wealth-children | 9:85 | [[1, 16]] | ولا تعجبك اموالهم واولادهم انما يريد الله ان يعذبهم بها في الدنيا وتزهق انفسهم وهم كافرون | [[1, 1], [8, 9]] | ولا; ان يعذبهم |
| durra-baraah-sealed-hearts | 9:87 | [[1, 11]] | رضوا بان يكونوا مع الخوالف وطبع على قلوبهم فهم لا يفقهون | [[6, 6], [11, 11]] | وطبع; يفقهون |
| durra-baraah-sealed-hearts | 9:93 | [[8, 19]] | رضوا بان يكونوا مع الخوالف وطبع الله على قلوبهم فهم لا يعلمون | [[13, 14], [19, 19]] | وطبع الله; يعلمون |
| durra-baraah-deeds-return | 9:94 | [[17, 30]] | وسيرى الله عملكم ورسوله ثم تردون الى عالم الغيب والشهادة فينبيكم بما كنتم تعملون | [[21, 22]] | ثم تردون |
| durra-baraah-deeds-return | 9:105 | [[3, 16]] | فسيرى الله عملكم ورسوله والمومنون وستردون الى عالم الغيب والشهادة فينبيكم بما كنتم تعملون | [[7, 7], [8, 8]] | والمومنون; وستردون |
| durra-baraah-written-reward | 9:120 | [[41, 52]] | الا كتب لهم به عمل صالح ان الله لا يضيع اجر المحسنين | [[44, 46], [47, 52]] | به عمل صالح; ان الله لا يضيع اجر المحسنين |
| durra-baraah-written-reward | 9:121 | [[10, 18]] | الا كتب لهم ليجزيهم الله احسن ما كانوا يعملون | [[13, 18]] | ليجزيهم الله احسن ما كانوا يعملون |
| durra-yunus-harm-benefit | 10:18 | [[1, 9]] | ويعبدون من دون الله ما لا يضرهم ولا ينفعهم | [[7, 7], [9, 9]] | يضرهم; ينفعهم |
| durra-yunus-harm-benefit | 25:55 | [[1, 9]] | ويعبدون من دون الله ما لا ينفعهم ولا يضرهم | [[7, 7], [9, 9]] | ينفعهم; يضرهم |
| durra-yunus-word-fulfilled | 10:33 | [[1, 10]] | كذالك حقت كلمت ربك على الذين فسقوا انهم لا يومنون | [[1, 1], [7, 7], [9, 10]] | كذالك; فسقوا; لا يومنون |
| durra-yunus-word-fulfilled | 40:6 | [[1, 10]] | وكذالك حقت كلمت ربك على الذين كفروا انهم اصحاب النار | [[1, 1], [7, 7], [9, 10]] | وكذالك; كفروا; اصحاب النار |
| durra-yunus-heavens-ma-man | 10:55 | [[1, 7]] | الا ان لله ما في السماوات والارض | [[4, 4]] | ما |
| durra-yunus-heavens-ma-man | 10:66 | [[1, 9]] | الا ان لله من في السماوات ومن في الارض | [[4, 4], [7, 7]] | من; ومن |
| durra-yunus-heavens-repeated-ma | 10:55 | [[3, 7]] | لله ما في السماوات والارض | [] | — |
| durra-yunus-heavens-repeated-ma | 10:68 | [[8, 14]] | له ما في السماوات وما في الارض | [[12, 12]] | وما |
| durra-yunus-commanded-faith | 10:104 | [[22, 26]] | وامرت ان اكون من المومنين | [[26, 26]] | المومنين |
| durra-yunus-commanded-faith | 27:91 | [[13, 17]] | وامرت ان اكون من المسلمين | [[17, 17]] | المسلمين |
| durra-yunus-guidance-straying | 10:108 | [[9, 22]] | فمن اهتدى فانما يهتدي لنفسه ومن ضل فانما يضل عليها وما انا عليكم بوكيل | [[16, 22]] | فانما يضل عليها وما انا عليكم بوكيل |
| durra-yunus-guidance-straying | 27:92 | [[4, 15]] | فمن اهتدى فانما يهتدي لنفسه ومن ضل فقل انما انا من المنذرين | [[11, 15]] | فقل انما انا من المنذرين |
| durra-hud-losers | 11:22 | [[1, 7]] | لا جرم انهم في الاخرة هم الاخسرون | [[7, 7]] | الاخسرون |
| durra-hud-losers | 16:109 | [[1, 7]] | لا جرم انهم في الاخرة هم الخاسرون | [[7, 7]] | الخاسرون |
| durra-hud-mercy-order | 11:28 | [[1, 13]] | قال يا قوم ارايتم ان كنت على بينة من ربي واتاني رحمة من عنده | [[11, 13]] | رحمة من عنده |
| durra-hud-mercy-order | 11:63 | [[1, 12]] | قال يا قوم ارايتم ان كنت على بينة من ربي واتاني منه رحمة | [[11, 12]] | منه رحمة |
| durra-hud-worldly-curse | 11:60 | [[1, 7]] | واتبعوا في هاذه الدنيا لعنة ويوم القيامة | [[4, 4]] | الدنيا |
| durra-hud-worldly-curse | 11:99 | [[1, 6]] | واتبعوا في هاذه لعنة ويوم القيامة | [] | — |
| durra-hud-doubt-address | 11:62 | [[15, 21]] | واننا لفي شك مما تدعونا اليه مريب | [[15, 15], [19, 19]] | واننا; تدعونا |
| durra-hud-doubt-address | 14:9 | [[31, 37]] | وانا لفي شك مما تدعوننا اليه مريب | [[31, 31], [35, 35]] | وانا; تدعوننا |
| durra-hud-seized-by-cry | 11:67 | [[1, 8]] | واخذ الذين ظلموا الصيحة فاصبحوا في ديارهم جاثمين | [[1, 1]] | واخذ |
| durra-hud-seized-by-cry | 11:94 | [[11, 18]] | واخذت الذين ظلموا الصيحة فاصبحوا في ديارهم جاثمين | [[11, 11]] | واخذت |
| durra-hud-night-departure | 11:81 | [[9, 19]] | فاسر باهلك بقطع من الليل ولا يلتفت منكم احد الا امراتك | [[18, 19]] | الا امراتك |
| durra-hud-night-departure | 15:65 | [[1, 11]] | فاسر باهلك بقطع من الليل واتبع ادبارهم ولا يلتفت منكم احد | [[6, 7]] | واتبع ادبارهم |
| durra-hud-shuayb-said | 7:85 | [[1, 8]] | والى مدين اخاهم شعيبا قال يا قوم اعبدوا الله | [[5, 5]] | قال |
| durra-hud-shuayb-said | 11:84 | [[1, 8]] | والى مدين اخاهم شعيبا قال يا قوم اعبدوا الله | [[5, 5]] | قال |
| durra-hud-shuayb-said | 29:36 | [[1, 8]] | والى مدين اخاهم شعيبا فقال يا قوم اعبدوا الله | [[5, 5]] | فقال |
| durra-hud-moses-authority | 11:96 | [[1, 6]] | ولقد ارسلنا موسى باياتنا وسلطان مبين | [[5, 6]] | وسلطان مبين |
| durra-hud-moses-authority | 23:45 | [[1, 8]] | ثم ارسلنا موسى واخاه هارون باياتنا وسلطان مبين | [[7, 8]] | وسلطان مبين |
| durra-hud-moses-authority | 40:23 | [[1, 6]] | ولقد ارسلنا موسى باياتنا وسلطان مبين | [[5, 6]] | وسلطان مبين |
| durra-hud-moses-authority | 43:46 | [[1, 4]] | ولقد ارسلنا موسى باياتنا | [] | — |
| durra-hud-destroying-towns | 11:117 | [[1, 5]] | وما كان ربك ليهلك القرى | [[4, 4]] | ليهلك |
| durra-hud-destroying-towns | 28:59 | [[1, 5], [14, 17]] | وما كان ربك مهلك القرى; وما كنا مهلكي القرى | [[4, 4], [16, 16]] | مهلك; مهلكي |
| durra-hud-when-command-came | 11:58 | [[1, 5]] | ولما جاء امرنا نجينا هودا | [[1, 1]] | ولما |
| durra-hud-when-command-came | 11:66 | [[1, 5]] | فلما جاء امرنا نجينا صالحا | [[1, 1]] | فلما |
| durra-hud-when-command-came | 11:82 | [[1, 6]] | فلما جاء امرنا جعلنا عاليها سافلها | [[1, 1]] | فلما |
| durra-hud-when-command-came | 11:94 | [[1, 5]] | ولما جاء امرنا نجينا شعيبا | [[1, 1]] | ولما |
| durra-hud-when-command-came | 29:31 | [[1, 5]] | ولما جاءت رسلنا ابراهيم بالبشرى | [[1, 1]] | ولما |
| durra-hud-when-command-came | 29:33 | [[1, 5]] | ولما ان جاءت رسلنا لوطا | [[1, 1]] | ولما |
| durra-yusuf-maturity | 12:22 | [[1, 9]] | ولما بلغ اشده اتيناه حكما وعلما وكذالك نجزي المحسنين | [] | — |
| durra-yusuf-maturity | 28:14 | [[1, 10]] | ولما بلغ اشده واستوى اتيناه حكما وعلما وكذالك نجزي المحسنين | [[4, 4]] | واستوى |
| durra-yusuf-messengers-before | 12:109 | [[1, 8]] | وما ارسلنا من قبلك الا رجالا نوحي اليهم | [[3, 3]] | من |
| durra-yusuf-messengers-before | 16:43 | [[1, 8]] | وما ارسلنا من قبلك الا رجالا نوحي اليهم | [[3, 3]] | من |
| durra-yusuf-messengers-before | 21:7 | [[1, 7]] | وما ارسلنا قبلك الا رجالا نوحي اليهم | [] | — |
| durra-yusuf-messengers-before | 22:52 | [[1, 8]] | وما ارسلنا من قبلك من رسول ولا نبي | [[3, 3]] | من |
| durra-yusuf-messengers-before | 25:20 | [[1, 5]] | وما ارسلنا قبلك من المرسلين | [] | — |
| durra-yusuf-travel-conjunction | 12:109 | [[12, 22]] | افلم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم | [[12, 12]] | افلم |
| durra-yusuf-travel-conjunction | 22:46 | [[1, 4]] | افلم يسيروا في الارض | [[1, 1]] | افلم |
| durra-yusuf-travel-conjunction | 30:9 | [[1, 11]] | اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم | [[1, 1]] | اولم |
| durra-yusuf-travel-conjunction | 35:44 | [[1, 11]] | اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم | [[1, 1]] | اولم |
| durra-yusuf-travel-conjunction | 40:21 | [[1, 12]] | اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين كانوا من قبلهم | [[1, 1]] | اولم |
| durra-yusuf-travel-conjunction | 40:82 | [[1, 11]] | افلم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم | [[1, 1]] | افلم |
| durra-yusuf-travel-conjunction | 47:10 | [[1, 11]] | افلم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم | [[1, 1]] | افلم |
| durra-yusuf-abode-hereafter | 6:32 | [[7, 13]] | وللدار الاخرة خير للذين يتقون افلا تعقلون | [[7, 8], [11, 11]] | وللدار الاخرة; يتقون |
| durra-yusuf-abode-hereafter | 7:169 | [[34, 40]] | والدار الاخرة خير للذين يتقون افلا تعقلون | [[34, 35], [38, 38]] | والدار الاخرة; يتقون |
| durra-yusuf-abode-hereafter | 12:109 | [[23, 29]] | ولدار الاخرة خير للذين اتقوا افلا تعقلون | [[23, 24], [27, 27]] | ولدار الاخرة; اتقوا |
| durra-rad-reflection-understanding | 13:3 | [[19, 24]] | ان في ذالك لايات لقوم يتفكرون | [[24, 24]] | يتفكرون |
| durra-rad-reflection-understanding | 13:4 | [[22, 27]] | ان في ذالك لايات لقوم يعقلون | [[27, 27]] | يعقلون |
| durra-ibrahim-rain-for-you | 14:32 | [[3, 15]] | خلق السماوات والارض وانزل من السماء ماء فاخرج به من الثمرات رزقا لكم | [[15, 15]] | لكم |
| durra-ibrahim-rain-for-you | 27:60 | [[2, 14]] | خلق السماوات والارض وانزل لكم من السماء ماء فانبتنا به حدايق ذات بهجة | [[6, 6]] | لكم |
| durra-hijr-curse-possession | 15:35 | [[1, 6]] | وان عليك اللعنة الى يوم الدين | [[3, 3]] | اللعنة |
| durra-hijr-curse-possession | 38:78 | [[1, 6]] | وان عليك لعنتي الى يوم الدين | [[3, 3]] | لعنتي |
| durra-hijr-signs-number | 15:75 | [[1, 5]] | ان في ذالك لايات للمتوسمين | [[4, 4]] | لايات |
| durra-hijr-signs-number | 15:77 | [[1, 5]] | ان في ذالك لاية للمومنين | [[4, 4]] | لاية |
| durra-nahl-signs-reflection | 16:11 | [[11, 16]] | ان في ذالك لاية لقوم يتفكرون | [[14, 14], [16, 16]] | لاية; يتفكرون |
| durra-nahl-signs-reflection | 16:12 | [[10, 15]] | ان في ذالك لايات لقوم يعقلون | [[13, 13], [15, 15]] | لايات; يعقلون |
| durra-nahl-signs-reflection | 16:13 | [[8, 13]] | ان في ذالك لاية لقوم يذكرون | [[11, 11], [13, 13]] | لاية; يذكرون |
| durra-nahl-ships-order | 16:14 | [[13, 21]] | وترى الفلك مواخر فيه ولتبتغوا من فضله ولعلكم تشكرون | [[15, 16], [17, 17]] | مواخر فيه; ولتبتغوا |
| durra-nahl-ships-order | 35:12 | [[20, 28]] | وترى الفلك فيه مواخر لتبتغوا من فضله ولعلكم تشكرون | [[22, 23], [24, 24]] | فيه مواخر; لتبتغوا |
| durra-nahl-hell-dwelling | 16:29 | [[1, 8]] | فادخلوا ابواب جهنم خالدين فيها فلبيس مثوى المتكبرين | [[6, 6]] | فلبيس |
| durra-nahl-hell-dwelling | 39:72 | [[2, 9]] | ادخلوا ابواب جهنم خالدين فيها فبيس مثوى المتكبرين | [[7, 7]] | فبيس |
| durra-nahl-hell-dwelling | 40:76 | [[1, 8]] | ادخلوا ابواب جهنم خالدين فيها فبيس مثوى المتكبرين | [[6, 6]] | فبيس |
| durra-nahl-enjoyment-warning | 16:55 | [[1, 6]] | ليكفروا بما اتيناهم فتمتعوا فسوف تعلمون | [[4, 4]] | فتمتعوا |
| durra-nahl-enjoyment-warning | 29:66 | [[1, 6]] | ليكفروا بما اتيناهم وليتمتعوا فسوف يعلمون | [[4, 4]] | وليتمتعوا |
| durra-nahl-enjoyment-warning | 30:34 | [[1, 6]] | ليكفروا بما اتيناهم فتمتعوا فسوف تعلمون | [[4, 4]] | فتمتعوا |
| durra-nahl-accountability | 16:61 | [[1, 15]] | ولو يواخذ الله الناس بظلمهم ما ترك عليها من دابة ولاكن يوخرهم الى اجل مسمى | [[5, 5], [8, 8]] | بظلمهم; عليها |
| durra-nahl-accountability | 35:45 | [[1, 17]] | ولو يواخذ الله الناس بما كسبوا ما ترك على ظهرها من دابة ولاكن يوخرهم الى اجل مسمى | [[5, 6], [9, 10]] | بما كسبوا; على ظهرها |
| durra-nahl-hearing-understanding-reflection | 16:65 | [[11, 16]] | ان في ذالك لاية لقوم يسمعون | [[16, 16]] | يسمعون |
| durra-nahl-hearing-understanding-reflection | 16:67 | [[10, 15]] | ان في ذالك لاية لقوم يعقلون | [[15, 15]] | يعقلون |
| durra-nahl-hearing-understanding-reflection | 16:69 | [[19, 24]] | ان في ذالك لاية لقوم يتفكرون | [[24, 24]] | يتفكرون |
| durra-nahl-cattle-pronoun | 16:66 | [[1, 9]] | وان لكم في الانعام لعبرة نسقيكم مما في بطونه | [[9, 9]] | بطونه |
| durra-nahl-cattle-pronoun | 23:21 | [[1, 9]] | وان لكم في الانعام لعبرة نسقيكم مما في بطونها | [[9, 9]] | بطونها |
| durra-nahl-old-age | 16:70 | [[5, 16]] | ومنكم من يرد الى ارذل العمر لكي لا يعلم بعد علم شييا | [] | — |
| durra-nahl-old-age | 22:5 | [[44, 55]] | ومنكم من يرد الى ارذل العمر لكيلا يعلم من بعد علم شييا | [[52, 52]] | من |
| durra-nahl-denying-favor | 16:72 | [[16, 21]] | افبالباطل يومنون وبنعمت الله هم يكفرون | [[20, 20]] | هم |
| durra-nahl-denying-favor | 29:67 | [[11, 15]] | افبالباطل يومنون وبنعمة الله يكفرون | [] | — |
| durra-bani-israil-varied-examples | 17:41 | [[1, 6]] | ولقد صرفنا في هاذا القران ليذكروا | [] | — |
| durra-bani-israil-varied-examples | 17:89 | [[1, 9]] | ولقد صرفنا للناس في هاذا القران من كل مثل | [[3, 3], [7, 9]] | للناس; من كل مثل |
| durra-bani-israil-varied-examples | 18:54 | [[1, 9]] | ولقد صرفنا في هاذا القران للناس من كل مثل | [[6, 6], [7, 9]] | للناس; من كل مثل |
| durra-bani-israil-no-protector | 17:68 | [[11, 15]] | ثم لا تجدوا لكم وكيلا | [[15, 15]] | وكيلا |
| durra-bani-israil-no-protector | 17:69 | [[16, 22]] | ثم لا تجدوا لكم علينا به تبيعا | [[22, 22]] | تبيعا |
| durra-bani-israil-no-protector | 17:75 | [[7, 12]] | ثم لا تجد لك علينا نصيرا | [[12, 12]] | نصيرا |
| durra-bani-israil-no-protector | 17:86 | [[7, 13]] | ثم لا تجد لك به علينا وكيلا | [[13, 13]] | وكيلا |

## Independent check

Independently read `README.md`, `schema.json`, `tools/dataset.py`, the accepted Baqarah entries and review report, and owner rulings R186–R187 before auditing this batch. Opened every author-text page ID 675–851 and checked every cited page against both the JSONL and the raw HTML metadata. All locator spans agree with their page IDs, printed pages, and `citation_volume`: IDs 675–805 are volume 2 and IDs 806–851 are volume 1. Decoded every final member range and diff with `tools.dataset.read_words`; all final ranges cover the compared phrases and every retained diff is contained in its range and expressly supported by the cited discussion.

| Entry | Independent result |
| --- | --- |
| `durra-anfal-taste-punishment` | OK — the author compares only 7:39/8:35 and expressly contrasts `تكسبون`/`تكفرون`; both ranges and diffs are correct. |
| `durra-anfal-striving-order` | OK — 8:72/9:20 are the exact pair, and both reordered phrase spans are expressly discussed. |
| `durra-baraah-unguided-people` | OK — all and only 9:19, 9:24 and 9:37; the three final descriptions are the named differences. |
| `durra-baraah-extinguishing-light` | OK — only 9:32/61:8; `أن يطفئوا`/`ليطفئوا` is the express contrast. |
| `durra-baraah-disbelief-preposition` | OK — 9:54, 9:80 and 9:84 are the intended places despite the source's faulty first verse number; only the repeated preposition is highlighted. |
| `durra-baraah-wealth-children` | OK — the four questions compare the same two verses and support exactly the retained opening conjunction, repeated `لا`, purpose construction and added `الحياة` diffs. |
| `durra-baraah-sealed-hearts` | OK — only 9:87/9:93; passive/active attribution and `يفقهون`/`يعلمون` are explicit. |
| `durra-baraah-deeds-return` | OK — only 9:94/9:105; the added believers and `ثم تردون`/`وستردون` are explicit. |
| `durra-baraah-written-reward` | CHANGED — narrowed the 9:120 first diff from `[[44,46]]` (`به عمل صالح`) to `[[45,46]]` (`عمل صالح`) and corrected the evidence wording. The author expressly names `عمل صالح` as the addition; the preceding `به` is not securely named as differing because the opening question reproduces it in both quotations. The contrasted concluding promises remain supported. |
| `durra-yunus-harm-benefit` | OK — only 10:18/25:55; the reversed order of harm and benefit is explicit. |
| `durra-yunus-word-fulfilled` | OK — only 10:33/40:6; all three questions support waw, `فسقوا`/`كفروا`, and the two conclusions. |
| `durra-yunus-heavens-ma-man` | OK — only 10:55/10:66 for the first two questions; `ما`/`من` and repeated `ومن` are explicit. |
| `durra-yunus-heavens-repeated-ma` | OK — the third question is a separate 10:55/10:68 pair and supports only the repeated `وما` cell in 10:68. |
| `durra-yunus-commanded-faith` | OK — only 10:104/27:91; `المؤمنين`/`المسلمين` is explicit. |
| `durra-yunus-guidance-straying` | OK — only 10:108/27:92; the two differing conclusions are quoted and explained in full. |
| `durra-hud-losers` | OK — only 11:22/16:109; `الأخسرون`/`الخاسرون` is explicit. |
| `durra-hud-mercy-order` | OK — only 11:28/11:63; the order of `رحمة` and the prepositional phrase is explicit. |
| `durra-hud-worldly-curse` | OK — only 11:60/11:99; the added `الدنيا` is explicit. |
| `durra-hud-doubt-address` | OK — only 11:62/14:9; both `إننا`/`إنا` and singular/plural address are explicit. |
| `durra-hud-seized-by-cry` | OK — only 11:67/11:94; the feminine ending on the verb is the named difference. Other punishment citations are explanatory illustrations. |
| `durra-hud-night-departure` | OK — only 11:81/15:65; the wife exception and command to follow behind them are the two explicit questions. |
| `durra-hud-shuayb-said` | OK — all and only 7:85, 11:84 and 29:36; `قال`/`فقال` is explicit. |
| `durra-hud-moses-authority` | OK — 11:96, 40:23 and 43:46 are the opening comparison, and 23:45 is expressly added in the author's objection; only `وسلطان مبين` is highlighted. |
| `durra-hud-destroying-towns` | OK — only 11:117 and both compared clauses in 28:59; the finite verb and two participles are explicit. |
| `durra-hud-when-command-came` | OK — all four Hud places and the two expressly extended Ankabut places are included; only `ولما`/`فلما` is highlighted. |
| `durra-yusuf-maturity` | OK — only 12:22/28:14; `واستوى` is expressly named. 46:15 is explanatory evidence, not another member. |
| `durra-yusuf-messengers-before` | OK — the author quotes the three main places, identifies the only two bare-`قبل` occurrences, and expressly discusses Hajj and Furqan; all five members and only the present `من` cells are correct. |
| `durra-yusuf-travel-conjunction` | OK — all seven travel formulas are individually treated; only the opening fa/waw cells are named as differing. |
| `durra-yusuf-abode-hereafter` | CHANGED — retained 6:32 as an expressly recalled `نظيرتها`, but removed its `diff`, `diff_source_ids` and `diff_evidence`. The author explicitly discusses the definite/construct form, tense and emphatic lam only for 7:169/12:109; extending those highlights to the recalled Anam parallel was not conservative. The two discussed members and their diffs remain correct. |
| `durra-rad-reflection-understanding` | OK — only 13:3/13:4; `يتفكرون`/`يعقلون` is explicit. |
| `durra-ibrahim-rain-for-you` | OK — only 14:32/27:60; the two placements of `لكم` are both expressly discussed. |
| `durra-hijr-curse-possession` | OK — only 15:35/38:78; definite `اللعنة` versus possessive `لعنتي` is explicit. |
| `durra-hijr-signs-number` | OK — only 15:75/15:77; plural `لآيات` versus singular `لآية` is explicit. |
| `durra-nahl-signs-reflection` | OK — the first two questions share 16:11–13 and support singular/plural `آية` plus the three expressly named endings. |
| `durra-nahl-ships-order` | OK — only 16:14/35:12; the `مواخر`/`فيه` order and waw on `ولتبتغوا` are explicit. |
| `durra-nahl-hell-dwelling` | OK — all and only 16:29, 39:72 and 40:76; the added lam in `فلبئس` is explicit. |
| `durra-nahl-enjoyment-warning` | OK — all and only 16:55, 29:66 and 30:34; `فتمتعوا`/`وليتمتعوا` is explicit. The singular warning at 39:8 is explanatory context. |
| `durra-nahl-accountability` | OK — only 16:61/35:45; both `بظلمهم`/`بما كسبوا` and `عليها`/`على ظهرها` are explicit. |
| `durra-nahl-hearing-understanding-reflection` | OK — 16:65, 16:67 and 16:69 share the first two questions; the shared singular `آية` needs no diff, while the three endings are explicit. |
| `durra-nahl-cattle-pronoun` | OK — the third question is a separate 16:66/23:21 pair; `بطونه`/`بطونها` is explicit. |
| `durra-nahl-old-age` | OK — only 16:70/22:5; the author asks specifically about added `من`, so no other orthographic or inferred diff is asserted. |
| `durra-nahl-denying-favor` | OK — only 16:72/29:67; added `هم` is explicit. |
| `durra-bani-israil-varied-examples` | OK — all and only 17:41, 17:89 and 18:54; the shorter first wording, added audience/examples, and position of `للناس` are explicit. |
| `durra-bani-israil-no-protector` | OK — all four endings at 17:68, 17:69, 17:75 and 17:86 are the stated comparison; only the explicitly explained final nouns are highlighted. |

The complete page scan accounts for 43 numbered discussions containing 59 actual questions. Fifty-eight questions are dataset-eligible and consolidate into the 44 entries above. No eligible مسألة was missed, so no additional entry was added. The sole exclusion remains Hud discussion 110 (pp. 768–769 / IDs 753–754): it compares two inflections of `ثمود` inside 11:68, while 11:95 is only supporting explanation, so it is not a multi-place mutashabihat group.

Final counts: 44 new verified entries, 113 new members, 44 entries with at least one book-sourced diff, and 103 diff-bearing member records. Repository total: 76 entries and 202 member records. All 32 pre-change entries are object-identical to HEAD; tracked modified files contain additions only (`67/0`, `323/0`, and `627/0` added/deleted lines), and every untracked data file contains only new `durra-*` entries in the numerically lowest member-surah file. No source text or word-table asset was copied into the repository.

Final verification passed after the corrections: `Validated 76 entries against private word table`; the exact requested pytest command reports `28 passed in 2.23s`; `git diff --check` passes. No code, tests, release artifacts, commits, pushes or publication actions were made.

---

## Durra b5 — Kahf through Ankabut — 2026-12-11

Reviewed every supplied page in Shamela 1340 page IDs 852–1018, inclusive, in the assigned b5 worktree. This covers the author’s chapters الكهف إلى العنكبوت. The source text and raw HTML were read in their private source location and were not copied into the dataset repository. Editorial footnotes were excluded from comparison and highlight decisions.

## Counts

- 48 numbered discussions (مسائل at discussion level), containing 54 questions when separately posed topics are counted. The extra questions are in Taha 3, Anbiya 4 and 6, Hajj 5, and Qasas 1 and 2. This is an explicit inventory convention, not a quoted total from the book.
- 2 primary questions skipped because each compares wording within one ayah. No uncertain place identifications remain.
- 52 eligible primary questions map to 47 entries after five same-place consolidations. One additional entry preserves the explicit secondary gates comparison in Kahf 1, making **48 new verified entries**.
- **0 already covered** by an existing entry with exactly the same member places. All 32 pre-existing entries, including owner entries and every `durra-baqarah-*` entry, remain deeply equal to their HEAD objects.
- **143 new members**, in 38 pairs and 10 families. **45 entries have diffs**; the two Taha narrative families and the parents-counsel family have none.
- Final local dataset: **80 entries**. No commits, pushes, publication, release builds, README changes, or test changes were made.

## Source and coordinate method

Every new source uses the exact existing Baqarah reference:

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ

This is the first edition. All 167 raw pages were checked for `citation_volume` and `citation_firstpage`: volume 1 throughout, with printed pages 867–1033 matching the JSONL. Shamela 977 / printed p. 992 is explicitly blank. Each entry gives the complete discussion locator (excluding that blank page where appropriate).

Used `tools.dataset.read_words` on `~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Printed and inspected the indexed cells for every selected ayah, selected the compared phrases, then matched each selected phrase to one unique contiguous sequence of app cells. Diff selections were resolved within those ranges; repeated words were disambiguated by surrounding text. Every resulting range and diff was printed and reviewed. No cell was inferred from whitespace counts, and multiword vocatives retain their single app-cell coordinate.

Highlights follow the author’s named lexical differences, not an automatic text comparison. Attached conjunctions use the whole cell. An absent word has no fabricated cell. Every diff evidence locator was checked to fall within its entry’s source locator.

## Complete discussion inventory

| Chapter / discussion | Questions | Printed pages (vol. 1) | Shamela pages | Disposition |
| --- | ---: | --- | --- | --- |
| Kahf 1 | 1 | 867-873 | 852-858 | Primary question skipped (single ayah); secondary pair `durra-kahf-gates-conjunction` added |
| Kahf 2 | 1 | 874-875 | 859-860 | `durra-kahf-returned-to-lord` |
| Kahf 3 | 1 | 876-877 | 861-862 | `durra-kahf-turning-away` |
| Kahf 4 | 1 | 878-880 | 863-865 | `durra-kahf-grave-deed` |
| Kahf 5 | 1 | 881-882 | 866-867 | `durra-kahf-did-i-not-tell` |
| Kahf 6 | 1 | 883-884 | 868-869 | Skipped (single ayah) |
| Maryam 1 | 1 | 885-886 | 870-871 | `durra-maryam-differing-factions` |
| Maryam 2 | 1 | 887-888 | 872-873 | `durra-maryam-repentance-deed` |
| Taha 1 | 1 | 889-892 | 874-877 | `durra-taha-moses-fire-call` |
| Taha 2 | 1 | 893-896 | 878-881 | `durra-taha-moses-commission` |
| Taha 3 | 2 | 897-900 | 882-885 | `durra-taha-former-generations` (two questions combined) |
| Anbiya 1 | 1 | 901-902 | 886-887 | `durra-anbiya-mocking-the-prophet` |
| Anbiya 2 | 1 | 903-904 | 888-889 | `durra-anbiya-fathers-worship` |
| Anbiya 3 | 1 | 905-906 | 890-891 | `durra-anbiya-abraham-plot` |
| Anbiya 4 | 2 | 907-911 | 892-896 | `durra-anbiya-job-mercy` (two questions combined) |
| Anbiya 5 | 1 | 912-913 | 897-898 | `durra-anbiya-mary-breath` |
| Anbiya 6 | 2 | 914-920 | 899-905 | `durra-anbiya-one-community`; `durra-anbiya-divided-affair` |
| Hajj 1 | 1 | 921-925 | 906-910 | `durra-hajj-escape-distress` |
| Hajj 2 | 1 | 926-927 | 911-912 | `durra-hajj-towns-destroyed-respite` |
| Hajj 3 | 1 | 928-929 | 913-914 | `durra-hajj-believers-reward` |
| Hajj 4 | 1 | 930-931 | 915-916 | `durra-hajj-false-deities` |
| Hajj 5 | 2 | 932-933 | 917-918 | `durra-hajj-rich-praiseworthy` (two questions combined) |
| Muminun 1 | 1 | 934-936 | 919-921 | `durra-muminun-chiefs-word-order` |
| Muminun 2 | 1 | 937-939 | 922-924 | `durra-muminun-ark-loading` |
| Muminun 3 | 1 | 940-942 | 925-927 | `durra-muminun-away-with-people` |
| Muminun 4 | 1 | 943-945 | 928-930 | `durra-muminun-promised-word-order` |
| Muminun 5 | 1 | 946-949 | 931-934 | `durra-muminun-confession-endings` |
| Nur 1 | 1 | 950-953 | 935-938 | `durra-nur-favor-endings` |
| Nur 2 | 1 | 954-956 | 939-941 | `durra-nur-clarifying-signs` |
| Furqan 1 | 1 | 957-958 | 942-943 | `durra-furqan-benefit-harm-order` |
| Furqan 2 | 1 | 959-960 | 944-945 | `durra-furqan-worship-benefit-harm` |
| Shuara 1 | 1 | 961-964 | 946-949 | `durra-shuara-new-reminder` |
| Shuara 2 | 1 | 965-966 | 950-951 | `durra-shuara-what-you-worship` |
| Shuara 3 | 1 | 967-968 | 952-953 | `durra-shuara-divine-actions-emphasis` |
| Shuara 4 | 1 | 969-974 | 954-959 | `durra-shuara-human-messenger` |
| Naml 1 | 1 | 975-978 | 960-963 | `durra-naml-moses-reassurance` |
| Naml 2 | 1 | 979-986 | 964-971 | `durra-naml-god-beside-allah` |
| Qasas 1 | 2 | 987-991 | 972-976 | `durra-qasas-worldly-enjoyment` (two questions combined) |
| Qasas 2 | 2 | 993-994 | 978-979 | `durra-qasas-perpetual-night-day` (two questions combined) |
| Ankabut 1 | 1 | 995-1004 | 980-989 | `durra-ankabut-parents-counsel` |
| Ankabut 2 | 1 | 1005-1009 | 990-994 | `durra-ankabut-cannot-escape` |
| Ankabut 3 | 1 | 1010-1011 | 995-996 | `durra-ankabut-signs-for-believers` |
| Ankabut 4 | 1 | 1012-1013 | 997-998 | `durra-ankabut-denying-signs` |
| Ankabut 5 | 1 | 1014-1017 | 999-1002 | `durra-ankabut-workers-reward` |
| Ankabut 6 | 1 | 1018-1023 | 1003-1008 | `durra-ankabut-provision-expanded` |
| Ankabut 7 | 1 | 1024-1025 | 1009-1010 | `durra-ankabut-earth-revived` |
| Ankabut 8 | 1 | 1026-1028 | 1011-1013 | `durra-ankabut-praise-understanding` |
| Ankabut 9 | 1 | 1029-1033 | 1014-1018 | `durra-ankabut-messengers-to-lot` |

## Every skip

| Question | Locator | Reason |
| --- | --- | --- |
| Kahf 1, primary question | vol. 1, pp. 867-873; Shamela 1340 page 852-858 | The conjunction contrast among the three companion-count clauses is entirely inside 18:22. It cannot supply two distinct ayah members; the schema prohibits duplicate ayah members. The explicit secondary comparison 39:71 / 39:73 at pp. 870-871 is retained separately as `durra-kahf-gates-conjunction`. The lists at 9:112 and 66:5 illustrate the proposed grammar, rather than forming another near-identical pair. |
| Kahf 6 | vol. 1, pp. 883-884; Shamela 1340 page 868-869 | The two forms of the ability verb both occur in 18:97. No second Quran place is compared in this question. |

## Entries added

Member brackets give inclusive app-cell ranges, making the stored similar phrases reviewable without copying a word table into the repository.

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-kahf-gates-conjunction` | vol. 1, pp. 867-873; Shamela 1340 page 852-858 | 39:71[7-11], 39:73[8-12] | yes |
| `durra-kahf-returned-to-lord` | vol. 1, pp. 874-875; Shamela 1340 page 859-860 | 18:36[1-8], 41:50[12-19] | yes |
| `durra-kahf-turning-away` | vol. 1, pp. 876-877; Shamela 1340 page 861-862 | 18:57[1-8], 32:22[1-9] | yes |
| `durra-kahf-grave-deed` | vol. 1, pp. 878-880; Shamela 1340 page 863-865 | 18:71[12-15], 18:74[13-16] | yes |
| `durra-kahf-did-i-not-tell` | vol. 1, pp. 881-882; Shamela 1340 page 866-867 | 18:72[2-8], 18:75[2-9] | yes |
| `durra-maryam-differing-factions` | vol. 1, pp. 885-886; Shamela 1340 page 870-871 | 19:37[1-7], 43:65[1-7] | yes |
| `durra-maryam-repentance-deed` | vol. 1, pp. 887-888; Shamela 1340 page 872-873 | 19:60[1-6], 25:70[1-7] | yes |
| `durra-taha-moses-fire-call` | vol. 1, pp. 889-892; Shamela 1340 page 874-877 | 20:10[4-18], 20:11[1-4], 20:12[1-9], 20:13[1-5], 20:14[1-8], 20:17[1-4], 20:18[1-13], 20:19[1-3], 20:20[1-5], 20:21[1-7], 27:7[1-16], 27:8[1-14], 27:9[1-6], 27:10[1-2], 28:29[12-25], 28:30[1-19], 28:31[1-10] | no |
| `durra-taha-moses-commission` | vol. 1, pp. 893-896; Shamela 1340 page 878-881 | 20:24[1-5], 20:25[1-5], 20:26[1-3], 20:27[1-4], 20:28[1-2], 20:29[1-5], 20:30[1-2], 20:31[1-3], 20:32[1-3], 20:36[1-5], 26:10[5-8], 26:11[1-4], 26:12[1-6], 26:13[1-8], 26:14[1-6], 28:32[19-25], 28:33[1-9], 28:34[1-14], 28:35[1-15] | no |
| `durra-taha-former-generations` | vol. 1, pp. 897-900; Shamela 1340 page 882-885 | 20:128[1-11], 32:26[1-12] | yes |
| `durra-anbiya-mocking-the-prophet` | vol. 1, pp. 901-902; Shamela 1340 page 886-887 | 21:36[1-8], 25:41[1-6] | yes |
| `durra-anbiya-fathers-worship` | vol. 1, pp. 903-904; Shamela 1340 page 888-889 | 21:53[1-5], 26:74[1-6] | yes |
| `durra-anbiya-abraham-plot` | vol. 1, pp. 905-906; Shamela 1340 page 890-891 | 21:70[1-5], 37:98[1-5] | yes |
| `durra-anbiya-job-mercy` | vol. 1, pp. 907-911; Shamela 1340 page 892-896 | 21:84[8-16], 38:43[1-10] | yes |
| `durra-anbiya-mary-breath` | vol. 1, pp. 912-913; Shamela 1340 page 897-898 | 21:91[1-7], 66:12[4-10] | yes |
| `durra-anbiya-one-community` | vol. 1, pp. 914-920; Shamela 1340 page 899-905 | 21:92[1-8], 23:52[1-8] | yes |
| `durra-anbiya-divided-affair` | vol. 1, pp. 914-920; Shamela 1340 page 899-905 | 21:93[1-3], 23:53[1-4] | yes |
| `durra-hajj-escape-distress` | vol. 1, pp. 921-925; Shamela 1340 page 906-910 | 22:22[1-9], 32:20[6-12] | yes |
| `durra-hajj-towns-destroyed-respite` | vol. 1, pp. 926-927; Shamela 1340 page 911-912 | 22:45[1-6], 22:48[1-7] | yes |
| `durra-hajj-believers-reward` | vol. 1, pp. 928-929; Shamela 1340 page 913-914 | 22:50[1-8], 22:56[6-12] | yes |
| `durra-hajj-false-deities` | vol. 1, pp. 930-931; Shamela 1340 page 915-916 | 22:62[1-17], 31:30[1-16] | yes |
| `durra-hajj-rich-praiseworthy` | vol. 1, pp. 932-933; Shamela 1340 page 917-918 | 22:64[1-12], 31:26[1-10] | yes |
| `durra-muminun-chiefs-word-order` | vol. 1, pp. 934-936; Shamela 1340 page 919-921 | 23:24[1-11], 23:33[1-18] | yes |
| `durra-muminun-ark-loading` | vol. 1, pp. 937-939; Shamela 1340 page 922-924 | 11:40[1-13], 23:27[8-18] | yes |
| `durra-muminun-away-with-people` | vol. 1, pp. 940-942; Shamela 1340 page 925-927 | 23:41[6-8], 23:44[16-19] | yes |
| `durra-muminun-promised-word-order` | vol. 1, pp. 943-945; Shamela 1340 page 928-930 | 23:83[1-12], 27:68[1-12] | yes |
| `durra-muminun-confession-endings` | vol. 1, pp. 946-949; Shamela 1340 page 931-934 | 23:85[1-5], 23:87[1-5], 23:89[1-5] | yes |
| `durra-nur-favor-endings` | vol. 1, pp. 950-953; Shamela 1340 page 935-938 | 24:10[1-9], 24:20[1-9] | yes |
| `durra-nur-clarifying-signs` | vol. 1, pp. 954-956; Shamela 1340 page 939-941 | 24:18[1-7], 24:58[42-49], 24:59[12-19], 24:61[70-76] | yes |
| `durra-furqan-benefit-harm-order` | vol. 1, pp. 957-958; Shamela 1340 page 942-943 | 13:16[13-18], 25:3[10-15] | yes |
| `durra-furqan-worship-benefit-harm` | vol. 1, pp. 959-960; Shamela 1340 page 944-945 | 10:18[1-9], 25:55[1-9] | yes |
| `durra-shuara-new-reminder` | vol. 1, pp. 961-964; Shamela 1340 page 946-949 | 21:2[1-7], 26:5[1-7] | yes |
| `durra-shuara-what-you-worship` | vol. 1, pp. 965-966; Shamela 1340 page 950-951 | 26:70[1-6], 37:85[1-6] | yes |
| `durra-shuara-divine-actions-emphasis` | vol. 1, pp. 967-968; Shamela 1340 page 952-953 | 26:79[1-4], 26:80[1-4], 26:81[1-4] | yes |
| `durra-shuara-human-messenger` | vol. 1, pp. 969-974; Shamela 1340 page 954-959 | 26:154[1-5], 26:186[1-5] | yes |
| `durra-naml-moses-reassurance` | vol. 1, pp. 975-978; Shamela 1340 page 960-963 | 27:10[3-19], 27:11[1-11], 28:31[4-19], 28:32[1-9] | yes |
| `durra-naml-god-beside-allah` | vol. 1, pp. 979-986; Shamela 1340 page 964-971 | 27:60[21-27], 27:61[15-21], 27:62[11-16], 27:63[14-20], 27:64[11-19] | yes |
| `durra-qasas-worldly-enjoyment` | vol. 1, pp. 987-991; Shamela 1340 page 972-976 | 28:60[1-13], 42:36[1-12] | yes |
| `durra-qasas-perpetual-night-day` | vol. 1, pp. 993-994; Shamela 1340 page 978-979 | 28:71[1-19], 28:72[1-21] | yes |
| `durra-ankabut-parents-counsel` | vol. 1, pp. 995-1004; Shamela 1340 page 980-989 | 29:8[1-21], 31:14[1-17], 31:15[1-29], 46:15[1-45] | no |
| `durra-ankabut-cannot-escape` | vol. 1, pp. 1005-1009; Shamela 1340 page 990-994 | 29:22[1-17], 42:31[1-14] | yes |
| `durra-ankabut-signs-for-believers` | vol. 1, pp. 1010-1011; Shamela 1340 page 995-996 | 29:24[15-20], 29:44[6-10] | yes |
| `durra-ankabut-denying-signs` | vol. 1, pp. 1012-1013; Shamela 1340 page 997-998 | 29:47[15-19], 29:49[10-14] | yes |
| `durra-ankabut-workers-reward` | vol. 1, pp. 1014-1017; Shamela 1340 page 999-1002 | 3:136[7-15], 29:58[9-17] | yes |
| `durra-ankabut-provision-expanded` | vol. 1, pp. 1018-1023; Shamela 1340 page 1003-1008 | 13:26[2-6], 28:82[9-15], 29:62[2-9], 34:39[4-11], 42:12[5-9] | yes |
| `durra-ankabut-earth-revived` | vol. 1, pp. 1024-1025; Shamela 1340 page 1009-1010 | 2:164[24-28], 29:63[8-13], 45:5[11-15] | yes |
| `durra-ankabut-praise-understanding` | vol. 1, pp. 1026-1028; Shamela 1340 page 1011-1013 | 29:63[14-22], 31:25[7-15] | yes |
| `durra-ankabut-messengers-to-lot` | vol. 1, pp. 1029-1033; Shamela 1340 page 1014-1018 | 11:77[1-9], 29:33[1-10] | yes |

## Judgement calls

- The two questions in Anbiya 6 concern different ayah pairs, so they have separate entries. Taha 3, Anbiya 4, Hajj 5, and both Qasas discussions each combine two questions about the same places.
- Taha 1 and 2 are comparisons of narrative passages across three surahs, not just isolated synonyms. Their expressly compared clauses are retained across multiple ayah members. Introductory story labels and unrelated proof citations are omitted; 20:17–21 is included because the answer expressly continues the staff passage through the restoration promise. No word-level highlights are inferred from the general question of differing narrative selection.
- Taha 2 retains the commission, requests and quoted responses in 20:24–32, 20:36, 26:10–14, and 28:32–35. The singular/dual command examples in the last paragraph explain how one addressee can include another; they do not form another primary lexical question. Only the mission clause of 28:32 belongs to this group.
- Nur 2 explicitly extends its al-ayat / ayatihi contrast to 24:61 and 24:18 in the answer; all four places are included. Ankabut 6 explicitly adds 34:39 to the four opening provision passages; all five places are included.
- Naml 1 explicitly names additional clauses, so its highlights include the exception in 27:11 and the approach/reassurance and hand clauses quoted from 28:31–32. The source’s wording of 27:11 differs from the supplied Hafs text; coordinates always use the supplied Hafs cells. The broader Taha group partly overlaps this narrative but has a different member set and is retained.
- The parents-counsel discussion spans 29:8, 31:14–15 and 46:15. It explains scope and family circumstances without selecting individual lexical differences, so it has no diff. The nursing verse 2:233 is explanatory evidence and is not another counsel member.
- The surrounding questions in Muminun 5 support its comparison of the three reply endings; members are 23:85, 23:87 and 23:89. Likewise Naml 2 concerns the five endings after the shared question, so members are 27:60–64, not its introductory 27:59.
- The excerpts about salvation from darkness in Naml 2, the signs in Rum in Ankabut 8, and the bearer of good news in Ankabut 9 support the explanations. They do not enlarge the main compared formulas. Supporting contrasts are not automatically merged into unrelated groups.
- Kahf 1’s explicit secondary gates pair is included, following the pilot’s practice of retaining an expressly contrasted supporting pair. The primary intra-ayah question remains transparently listed as a skip. This pair may overlap work from the later Zumar chapter in another worktree; no other worktree was inspected or modified.
- Existing entries are preserved exactly as objects. Within each affected file, owner entries retain precedence and book entries are ordered by their earliest numerical member, range start and ID. Each entry is stored under its lowest member surah.

## Verification

Both required commands passed in the assigned worktree:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 80 entries against private word table

~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 3.00s
```

Additional checks confirmed that every original entry equals HEAD, every new source locator matches the page metadata, every diff evidence page lies inside its source interval, every new member set differs from existing sets, and the discussion inventory accounts for all 167 pages (including the blank page). No source book files or private word assets were added to the repository.

## Independent check

Independently read `README.md`, `schema.json`, `tools/dataset.py`, the accepted `durra-baqarah-*` objects and pilot report, and owner rulings R186–R187 before checking this batch. Opened all 167 supplied author-text pages, Shamela IDs 852–1018, rather than relying on the extraction report. The page scan found 48 numbered discussions: every eligible primary comparison is represented, while Kahf discussions 1 and 6 remain excluded because their primary differences occur within a single ayah. Shamela ID 977 / printed p. 992 is blank. No primary مسألة was missed.

Every final member range and diff was decoded with `tools.dataset.read_words` from the supplied `imlaei-simple.db` and its words were printed for comparison with the cited discussion. All retained ranges cover the author's compared phrase; all retained highlights are confined to differences the author identifies. Every locator resolves to volume 1 and the stated printed-page endpoints in `pages.jsonl`; every diff-evidence page lies within its source locator. All 32 objects present in HEAD remain deeply equal to their committed versions, and every new entry is stored under its numerically lowest member surah.

Two corrections were required:

- Removed `durra-kahf-gates-conjunction` and its otherwise empty `data/039.json`. The gates of Hell and Paradise on pp. 870–871 / Shamela 855–856 are one of several examples quoted while presenting a grammatical explanation for the intra-ayah question at 18:22. They are not a Durra question comparing 39:71 and 39:73 and therefore fail the rule excluding passing illustrations.
- Corrected `durra-naml-moses-reassurance`. Added the explicitly contrasted Naml reassurance at 27:10[15–19], narrowed the Qasas diff from 28:31[14–19] to 28:31[14] and [17–19], and updated the evidence to pp. 975–976 / Shamela 960–961. This highlights `اني لا يخاف لدي المرسلون` against `اقبل` and `انك من الامنين` without incorrectly highlighting the shared `لا تخف`; the separately named Naml exception and Qasas hand command remain highlighted.

The directly extended same-form comparisons in Nur discussion 2 (24:18 and 24:61) and Ankabut discussion 6 (34:39) remain members: unlike the removed gates analogy, the author expressly brings these places into the answer as further instances of the exact lexical distinction being resolved.

### Per-entry result

| Entry | Independent result |
| --- | --- |
| `durra-kahf-gates-conjunction` | REMOVED — 39:71 / 39:73 are a passing grammatical illustration inside the answer to an ineligible single-ayah question, not the question's compared places. |
| `durra-kahf-returned-to-lord` | OK — exactly 18:36 / 41:50; `رددت` / `رجعت` is the named contrast. |
| `durra-kahf-turning-away` | OK — exactly 18:57 / 32:22; attached fa / `ثم` is the named contrast. |
| `durra-kahf-grave-deed` | OK — exactly 18:71 / 18:74; `امرا` / `نكرا` is the named contrast. |
| `durra-kahf-did-i-not-tell` | OK — exactly 18:72 / 18:75; only added `لك` is highlighted. |
| `durra-maryam-differing-factions` | OK — exactly 19:37 / 43:65; `كفروا` / `ظلموا` is the named contrast. |
| `durra-maryam-repentance-deed` | OK — exactly 19:60 / 25:70; only added `عملا` is highlighted. |
| `durra-taha-moses-fire-call` | OK — the 17 retained members are the expressly compared fire, call and staff narrative across 20:10–21, 27:7–10 and 28:29–31; no word diff is inferred from the broad narrative question. |
| `durra-taha-moses-commission` | OK — the 19 retained members are the expressly compared commission, requests and responses across 20:24–36, 26:10–14 and 28:32–35; no word diff is inferred. |
| `durra-taha-former-generations` | OK — exactly 20:128 / 32:26; fa/waw and added `من` are the two named differences. |
| `durra-anbiya-mocking-the-prophet` | OK — exactly 21:36 / 25:41; the expressed subject versus plural verb is the named contrast. |
| `durra-anbiya-fathers-worship` | OK — exactly 21:53 / 26:74; only added `بل` is highlighted. |
| `durra-anbiya-abraham-plot` | OK — exactly 21:70 / 37:98; `الاخسرين` / `الاسفلين` is the named contrast. |
| `durra-anbiya-job-mercy` | OK — exactly 21:84 / 38:43; both named concluding contrasts are highlighted. |
| `durra-anbiya-mary-breath` | OK — exactly 21:91 / 66:12; `فيها` / `فيه` is the named contrast. |
| `durra-anbiya-one-community` | OK — exactly 21:92 / 23:52; `فاعبدون` / `فاتقون` is the first named contrast. |
| `durra-anbiya-divided-affair` | OK — exactly 21:93 / 23:53; waw/fa on the division verb is the separate second named contrast. |
| `durra-hajj-escape-distress` | OK — exactly 22:22 / 32:20; only added `من غم` is highlighted. |
| `durra-hajj-towns-destroyed-respite` | OK — exactly 22:45 / 22:48; `اهلكناها` / `امليت لها` is the named contrast. |
| `durra-hajj-believers-reward` | OK — exactly 22:50 / 22:56; the two explicitly compared reward clauses are highlighted. |
| `durra-hajj-false-deities` | OK — exactly 22:62 / 31:30; only added emphatic `هو` is highlighted. |
| `durra-hajj-rich-praiseworthy` | OK — exactly 22:64 / 31:26; repeated `ما` and `لهو` / `هو` are the two named differences. |
| `durra-muminun-chiefs-word-order` | OK — exactly 23:24 / 23:33; only the moved `من قومه` is highlighted. |
| `durra-muminun-ark-loading` | OK — exactly 11:40 / 23:27; `قلنا احمل` / `فاسلك` is the named contrast. |
| `durra-muminun-away-with-people` | OK — exactly 23:41 / 23:44; the two explicitly compared people descriptions are highlighted. |
| `durra-muminun-promised-word-order` | OK — exactly 23:83 / 27:68; the reordered `هذا` and `نحن واباؤنا` cells are highlighted. |
| `durra-muminun-confession-endings` | OK — exactly 23:85, 23:87 and 23:89; the three named reply endings are highlighted. |
| `durra-nur-favor-endings` | OK — exactly 24:10 / 24:20; `تواب حكيم` / `رءوف رحيم` is the named contrast. |
| `durra-nur-clarifying-signs` | OK — 24:58 / 24:59 are the opening pair and 24:61 / 24:18 are expressly added in the answer as the same `الايات` / `اياته` distinction; only those noun cells are highlighted. |
| `durra-furqan-benefit-harm-order` | OK — exactly 13:16 / 25:3; the reversed benefit/harm words are highlighted. |
| `durra-furqan-worship-benefit-harm` | OK — exactly 10:18 / 25:55; the question expressly repeats the same reversed verb-order issue. |
| `durra-shuara-new-reminder` | OK — exactly 21:2 / 26:5; `ربهم` / `الرحمان` is the named contrast. |
| `durra-shuara-what-you-worship` | OK — exactly 26:70 / 37:85; `ما` / `ماذا` is the named contrast. |
| `durra-shuara-divine-actions-emphasis` | OK — exactly 26:79–81; the author names `هو` in the feeding and healing clauses against its absence from death and life. |
| `durra-shuara-human-messenger` | OK — exactly 26:154 / 26:186; the opening `ما` / `وما` cell is the named contrast. |
| `durra-naml-moses-reassurance` | CORRECTED — member set remains 27:10–11 / 28:31–32; the reassurance highlights are now symmetric and exclude shared `لا تخف`, while the explicitly named exception, `اقبل`, and hand command remain highlighted. |
| `durra-naml-god-beside-allah` | OK — exactly the five endings at 27:60–64 after `االاه مع الله`; each distinct ending is explicitly compared. |
| `durra-qasas-worldly-enjoyment` | OK — exactly 28:60 / 42:36; opening waw/fa and added `وزينتها` are the two named differences. |
| `durra-qasas-perpetual-night-day` | OK — exactly 28:71 / 28:72; night/day order and `تسمعون` / `تبصرون` are the two named questions. |
| `durra-ankabut-parents-counsel` | OK — exactly 29:8, 31:14–15 and 46:15; the author compares the three counsels contextually without naming lexical highlights. The 2:233 nursing verse is explanatory evidence only. |
| `durra-ankabut-cannot-escape` | OK — exactly 29:22 / 42:31; only added `ولا في السماء` is highlighted. |
| `durra-ankabut-signs-for-believers` | OK — exactly 29:24 / 29:44; the plural/singular sign and audience phrases are explicitly compared. |
| `durra-ankabut-denying-signs` | OK — exactly 29:47 / 29:49; `الكافرون` / `الظالمون` is the named contrast. |
| `durra-ankabut-workers-reward` | OK — exactly 3:136 / 29:58; `ونعم` / `نعم` is the named conjunction contrast. |
| `durra-ankabut-provision-expanded` | OK — the opening four places plus expressly added 34:39 form the five-member family; only `من عباده` and `له` where present are highlighted. |
| `durra-ankabut-earth-revived` | OK — exactly 2:164, 29:63 and 45:5; only added `من` in 29:63 is highlighted. |
| `durra-ankabut-praise-understanding` | OK — exactly 29:63 / 31:25; `يعقلون` / `يعلمون` is the named contrast. The Rum citation is explanatory only. |
| `durra-ankabut-messengers-to-lot` | OK — exactly 11:77 / 29:33; only added `ان` after `لما` is highlighted. The Yusuf citation is a grammatical illustration only. |

### Missed discussions and final counts

No missed مسألة was added. The final batch contains **47 verified entries**, **141 member records**, **37 pairs**, and **10 families**. **44 entries have Durra-sourced diffs**; the two broad Taha narrative entries and the parents-counsel family intentionally have none. Together with the 32 unchanged pre-existing entries, the worktree contains **79 entries and 230 member records**.

Final repository state is additions only: `data/002.json` has one appended object; the other 46 entries are in new surah files. No committed object, code, test, README, schema, build artifact, or private source asset was changed or added. The test suite's fixed sibling asset lookup required a non-repository symlink at `.../durra/wt/Quran` pointing to `~/Documents/Quran`; no asset was copied into the worktree.

Final checks:

```text
~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db
Validated 79 entries against private word table

~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/
28 passed in 2.98s
```

---

## Durra: al-Rum through al-Jathiyah — b6

Reviewed every page of the assigned author-text range, Shamela 1340 page IDs **1019–1174**, printed pp. **1034–1189**. The private source files were read in place; no book text, raw HTML, or word database was copied into the dataset repository. All dataset edits are inside the b6 worktree.

## Counts

- **41 numbered discussions** (the headings call them آيات), containing **44 substantive questions (مسائل)** when the two questions each in Saffat discussion 3 and Sad discussion 2, and the separately introduced grammatical follow-up in Fussilat discussion 1, are counted individually. Routine objections within an answer are not counted again.
- **42 eligible formal questions** map to **40 entries** after combining the two questions about the same passages in Saffat 3 and Sad 2.
- **Two additional explicit paired comparisons** embedded in the Sad 2 answer receive their own entries. Thus the inventory has 44 formal questions plus two embedded comparisons, with **42 entries added** overall.
- **Already covered: 0.** No proposed group has exactly the same ayah members as any pre-existing entry, or as another new group.
- **Skips: 2 questions**, both in Fussilat discussion 1; see the complete skip table below.
- **110 new member records**: 25 pairs and 17 families. All 42 entries are verified and have at least one book-sourced diff; 98 members have diffs and 12 do not.
- The 32 pre-existing entries, including all owner and Baqarah entries, remain structurally identical to HEAD. Final dataset total: **74 verified entries**, 199 member records.

## Edition and locators

Every new source uses the exact reference string from the Baqarah entries:

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ

This is the first edition. All 156 raw pages were checked: citation_volume is 1 throughout, and citation_firstpage agrees with the JSONL page_num. Printed pagination is continuous, page_num = page_id + 15. Locators record both numbering systems. Blank pages 1050, 1134 and 1168 add no questions. The Ahzab notice on page 1059 and Dukhan notice on page 1163 explicitly say that those chapters have no such material; the same pages then start Saba and Jathiyah respectively.

## Full discussion inventory

IDs below omit the `durra-` prefix. Page ranges are Shamela IDs; the entry table supplies printed locators.

| Chapter / discussion | Questions | Pages | Disposition |
| --- | ---: | --- | --- |
| Rum 1 | 1 | 1019–1025 | rum-earlier-nations |
| Rum 2 | 1 | 1026–1032 | rum-signs-endings |
| Rum 3 | 1 | 1033–1038 | rum-seeing-knowing-provision |
| Rum 4 | 1 | 1039–1040 | rum-ships-therein |
| Luqman 1 | 1 | 1041–1044 | luqman-appointed-term |
| Sajdah 1 | 1 | 1045–1049 | sajdah-day-measure |
| Sajdah 2 | 1 | 1051–1052 | sajdah-fire-relative |
| Sajdah 3 | 1 | 1053–1058 | sajdah-doubt-taku-takun |
| Saba 1 | 1 | 1059–1061 | saba-heavens-earth-order |
| Saba 2 | 1 | 1062–1064 | saba-invoke-besides-him |
| Fatir 1 | 1 | 1065–1067 | fatir-successors-earth |
| Yasin 1 | 1 | 1068–1070 | yasin-farthest-city |
| Yasin 2 | 1 | 1071–1073 | yasin-gods-besides-allah |
| Saffat 1 | 1 | 1074–1076 | saffat-raised-recompensed |
| Saffat 2 | 1 | 1077–1080 | saffat-reward-good-doers |
| Saffat 3 | 2 | 1081–1084 | saffat-watch-them; both questions combined |
| Sad 1 | 1 | 1085–1086 | sad-astonished-speech |
| Sad 2 | 2 | 1087–1089 | sad-denying-nations; both questions combined. Embedded pairs: sad-restrained-gaze (1088), sad-moses-aaron-order (1089). |
| Zumar 1 | 1 | 1090–1094 | zumar-revealed-to-upon |
| Zumar 2 | 1 | 1095–1096 | zumar-commanded-purpose |
| Zumar 3 | 1 | 1097–1101 | zumar-best-deeds-relative |
| Zumar 4 | 1 | 1102–1103 | zumar-evils-earned-done |
| Zumar 5 | 1 | 1104–1109 | zumar-opened-gates |
| Mumin 1 | 1 | 1110–1112 | mumin-hour-coming |
| Mumin 2 | 1 | 1113–1116 | mumin-most-people-ungrateful |
| Mumin 3 | 1 | 1117–1119 | mumin-most-people-endings |
| Fussilat 1 | 2 | 1120–1126 | Both questions skipped; see reasons below. |
| Fussilat 2 | 1 | 1127–1129 | fussilat-arrival-emphasis |
| Fussilat 3 | 1 | 1130–1133 | fussilat-refuge-hearing-knowing |
| Fussilat 4 | 1 | 1135–1137 | fussilat-deferred-word |
| Fussilat 5 | 1 | 1138–1139 | fussilat-mercy-after-hardship |
| Fussilat 6 | 1 | 1140–1142 | fussilat-disbelief-conjunction |
| Shura 1 | 1 | 1143–1145 | shura-resolute-affairs |
| Shura 2 | 1 | 1146–1148 | shura-irrevocable-day |
| Shura 3 | 1 | 1149–1155 | shura-divine-attributes |
| Zukhruf 1 | 1 | 1156–1157 | zukhruf-returning-to-lord |
| Zukhruf 2 | 1 | 1158–1159 | zukhruf-conjecture-endings |
| Zukhruf 3 | 1 | 1160–1162 | zukhruf-following-fathers |
| Jathiyah 1 | 1 | 1163–1167 | jathiyah-signs-endings |
| Jathiyah 2 | 1 | 1169–1170 | jathiyah-arrogant-hearer |
| Jathiyah 3 | 1 | 1171–1174 | jathiyah-israel-disagreement |

## Every skip

| Question | Locator | Reason |
| --- | --- | --- |
| Fussilat 1, first question | vol. 1, pp. 1135–1137; Shamela 1340 page 1120–1122 | The author compares the creation-day totals in 41:9–12 with an unnamed other passage saying that the heavens, earth and what lies between were created in six days. The cited wording fits at least 25:59 and 32:4, with a related formulation at 50:38. The author gives no surah or other distinguishing context. The opposite side cannot be uniquely pinned without guessing or adding unclaimed members; the whole comparison is therefore skipped. |
| Fussilat 1, separately introduced follow-up | vol. 1, pp. 1138–1141; Shamela 1340 page 1123–1126 | Asks why the four-day total is expressed cumulatively instead of stating a hypothetical separate two-day duration. The answer analyzes syntax and an implicit repeated verb within 41:9–10; it supplies no independently identifiable second parallel passage. |

## Entry table

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-rum-earlier-nations` | vol. 1, pp. 1034-1040; Shamela 1340 page 1019-1025 | 30:9, 35:44, 40:21, 40:82 | yes |
| `durra-rum-signs-endings` | vol. 1, pp. 1041-1047; Shamela 1340 page 1026-1032 | 30:21, 30:22, 30:23, 30:24 | yes |
| `durra-rum-seeing-knowing-provision` | vol. 1, pp. 1048-1053; Shamela 1340 page 1033-1038 | 30:37, 39:52 | yes |
| `durra-rum-ships-therein` | vol. 1, pp. 1054-1055; Shamela 1340 page 1039-1040 | 30:46, 45:12 | yes |
| `durra-luqman-appointed-term` | vol. 1, pp. 1056-1059; Shamela 1340 page 1041-1044 | 31:29, 35:13, 39:5 | yes |
| `durra-sajdah-day-measure` | vol. 1, pp. 1060-1064; Shamela 1340 page 1045-1049 | 22:47, 32:5, 70:4 | yes |
| `durra-sajdah-fire-relative` | vol. 1, pp. 1066-1067; Shamela 1340 page 1051-1052 | 32:20, 34:42 | yes |
| `durra-sajdah-doubt-taku-takun` | vol. 1, pp. 1068-1073; Shamela 1340 page 1053-1058 | 11:17, 11:109, 32:23 | yes |
| `durra-saba-heavens-earth-order` | vol. 1, pp. 1074-1076; Shamela 1340 page 1059-1061 | 10:61, 34:3, 34:22 | yes |
| `durra-saba-invoke-besides-him` | vol. 1, pp. 1077-1079; Shamela 1340 page 1062-1064 | 17:56, 34:22 | yes |
| `durra-fatir-successors-earth` | vol. 1, pp. 1080-1082; Shamela 1340 page 1065-1067 | 6:165, 35:39 | yes |
| `durra-yasin-farthest-city` | vol. 1, pp. 1083-1085; Shamela 1340 page 1068-1070 | 28:20, 36:20 | yes |
| `durra-yasin-gods-besides-allah` | vol. 1, pp. 1086-1088; Shamela 1340 page 1071-1073 | 19:81, 25:3, 36:74 | yes |
| `durra-saffat-raised-recompensed` | vol. 1, pp. 1089-1091; Shamela 1340 page 1074-1076 | 37:16, 37:53 | yes |
| `durra-saffat-reward-good-doers` | vol. 1, pp. 1092-1095; Shamela 1340 page 1077-1080 | 37:80, 37:105, 37:110, 37:121, 37:131 | yes |
| `durra-saffat-watch-them` | vol. 1, pp. 1096-1099; Shamela 1340 page 1081-1084 | 37:174, 37:175, 37:178, 37:179 | yes |
| `durra-sad-astonished-speech` | vol. 1, pp. 1100-1101; Shamela 1340 page 1085-1086 | 38:4, 50:2 | yes |
| `durra-sad-denying-nations` | vol. 1, pp. 1102-1104; Shamela 1340 page 1087-1089 | 38:12, 38:13, 38:14, 50:12, 50:13, 50:14 | yes |
| `durra-sad-restrained-gaze` | vol. 1, p. 1103; Shamela 1340 page 1088 | 37:48, 38:52 | yes |
| `durra-sad-moses-aaron-order` | vol. 1, p. 1104; Shamela 1340 page 1089 | 20:70, 26:48 | yes |
| `durra-zumar-revealed-to-upon` | vol. 1, pp. 1105-1109; Shamela 1340 page 1090-1094 | 4:105, 39:2, 39:41 | yes |
| `durra-zumar-commanded-purpose` | vol. 1, pp. 1110-1111; Shamela 1340 page 1095-1096 | 39:11, 39:12 | yes |
| `durra-zumar-best-deeds-relative` | vol. 1, pp. 1112-1116; Shamela 1340 page 1097-1101 | 16:96, 16:97, 39:35 | yes |
| `durra-zumar-evils-earned-done` | vol. 1, pp. 1117-1118; Shamela 1340 page 1102-1103 | 39:48, 45:33 | yes |
| `durra-zumar-opened-gates` | vol. 1, pp. 1119-1124; Shamela 1340 page 1104-1109 | 39:71, 39:73 | yes |
| `durra-mumin-hour-coming` | vol. 1, pp. 1125-1127; Shamela 1340 page 1110-1112 | 15:85, 20:15, 40:59 | yes |
| `durra-mumin-most-people-ungrateful` | vol. 1, pp. 1128-1131; Shamela 1340 page 1113-1116 | 10:60, 40:61 | yes |
| `durra-mumin-most-people-endings` | vol. 1, pp. 1132-1134; Shamela 1340 page 1117-1119 | 40:57, 40:59, 40:61 | yes |
| `durra-fussilat-arrival-emphasis` | vol. 1, pp. 1142-1144; Shamela 1340 page 1127-1129 | 39:71, 39:73, 41:20, 43:38 | yes |
| `durra-fussilat-refuge-hearing-knowing` | vol. 1, pp. 1145-1148; Shamela 1340 page 1130-1133 | 7:200, 41:36 | yes |
| `durra-fussilat-deferred-word` | vol. 1, pp. 1150-1152; Shamela 1340 page 1135-1137 | 41:45, 42:14 | yes |
| `durra-fussilat-mercy-after-hardship` | vol. 1, pp. 1153-1154; Shamela 1340 page 1138-1139 | 11:10, 41:50 | yes |
| `durra-fussilat-disbelief-conjunction` | vol. 1, pp. 1155-1157; Shamela 1340 page 1140-1142 | 41:52, 46:10 | yes |
| `durra-shura-resolute-affairs` | vol. 1, pp. 1158-1160; Shamela 1340 page 1143-1145 | 31:17, 42:43 | yes |
| `durra-shura-irrevocable-day` | vol. 1, pp. 1161-1163; Shamela 1340 page 1146-1148 | 30:43, 42:47 | yes |
| `durra-shura-divine-attributes` | vol. 1, pp. 1164-1170; Shamela 1340 page 1149-1155 | 42:50, 42:51 | yes |
| `durra-zukhruf-returning-to-lord` | vol. 1, pp. 1171-1172; Shamela 1340 page 1156-1157 | 26:50, 43:14 | yes |
| `durra-zukhruf-conjecture-endings` | vol. 1, pp. 1173-1174; Shamela 1340 page 1158-1159 | 43:20, 45:24 | yes |
| `durra-zukhruf-following-fathers` | vol. 1, pp. 1175-1177; Shamela 1340 page 1160-1162 | 43:22, 43:23 | yes |
| `durra-jathiyah-signs-endings` | vol. 1, pp. 1178-1182; Shamela 1340 page 1163-1167 | 45:3, 45:4, 45:5 | yes |
| `durra-jathiyah-arrogant-hearer` | vol. 1, pp. 1184-1185; Shamela 1340 page 1169-1170 | 31:7, 45:8 | yes |
| `durra-jathiyah-israel-disagreement` | vol. 1, pp. 1186-1189; Shamela 1340 page 1171-1174 | 10:93, 45:16, 45:17 | yes |

## Judgment calls

- Main compared passages determine membership. Quotations used only for surrounding context, grammatical analogies or explanatory evidence do not automatically become members. In Rum 1, 47:10 and 22:46 illustrate concision rather than the four-way lexical comparison. In Sajdah 3, 19:4, 19:9 and 19:67 illustrate the grammatical treatment of nun, while the actual repeated warning is 11:17 / 11:109 / 32:23. In Jathiyah 1, 29:44, 38:27 and 2:164 support the rationale for the three endings rather than extending the opening comparison.
- The Sad answer explicitly juxtaposes two further near-identical pairs with different endings or name order (37:48 / 38:52 and 20:70 / 26:48). They are retained separately, analogous to the Baqarah pilot retaining an explicit comparison introduced within another answer. They are not combined with the unrelated list of denying nations. No extra 7:122 member is inferred for the Moses/Aaron pair.
- Zumar 1 includes 4:105 because page 1093 directly contrasts its wording and obligation with 39:41. The broader examples of revelation vocabulary (18:1, 16:2, 26:193–194, 16:89, 4:174 and 16:44) illustrate the prepositions rather than the specifically compared formula. Mumin 1 includes 15:85 because page 1111 explicitly places its emphatic coming-of-the-Hour formula together with 40:59 against 20:15.
- Saffat 2 includes 37:105: the author expressly compares its inna with the omission at 37:110. The surrounding greetings and statements of faith provide context, not additional compared formulas. Saffat 3 includes both two-ayah sequences (37:174–175 and 37:178–179), since the repetition question explicitly concerns both commands. Only the named object-pronoun contrast is highlighted.
- Sad 2 retains all six ayahs in the two three-ayah lists, so the reordered nations and the differing conclusions remain within the ranges. Highlights are restricted to the endings the answer expressly names, rather than automatically highlighting every unequal word. Jathiyah 3 likewise retains 10:93 and both 45:16–17; the two-ayah presentation is the actual comparison, not separate unrelated pairs.
- The printed/Scraped Rum 1 recap omits kanu in one citation, but the opening quotation, explanation on pages 1023–1024 and word database resolve 40:21. Jathiyah 3 has a corrupted intermediate transcription of the four-word expression on page 1173; the explicit recap on 1174 and the QUL cells agree on illa min badi ma.
- Fussilat 4 contains only 41:45 / 42:14; identical or similar passages elsewhere are not silently added. Fussilat 5 contains only 11:10 / 41:50. The author quotes 11:9 to explain why minna is not repeated in 11:10; it is context for omission rather than another member of the compared after-hardship formula. Rahmah versus nama is not highlighted because the question names only minna and min.
- The six-days comparison was not resolved using the editor’s footnotes, a guess about the nearest surah, or an all-occurrences expansion. The skip deliberately preserves that uncertainty.
- Attached letters use whole app cells. Omitted standalone words receive no placeholder highlight. Ranges were selected from the actual QUL spellings, and every range and diff was derived by exact matching through tools.dataset.read_words. Repeated kanu in 40:21 was disambiguated by its neighboring words. No app-cell number was guessed.
- New records follow the existing book-discussion order within their lowest-member-surah files; pre-existing arrays and records retain their order. Only data/016.json was extended among previously tracked data files; the remaining additions create 23 new surah files.

## Verification

- Required validator command passed: `Validated 74 entries against private word table`.
- The first required pytest invocation produced 27 passes and one environment failure: tests/test_dataset.py hard-codes a sibling Quran directory that is absent beside this worktree. No assertion or test file was changed.
- Reran the same pytest command with `PYTEST_ADDOPTS="-p b6_word_path"`. The temporary collection plugin changed only the test module’s WORDS path to the supplied `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`. Result: **28 passed in 3.73s** (final rerun). The temporary plugin was removed afterward.
- Compared all pre-existing entry objects with git HEAD: all 32 are unchanged. Checked exact ayah-set duplicates against both HEAD and the new batch: none. Verified each kind against member count and every range/diff cell against the private word table.
- README.md, tests/, schema.json and tools/ are unchanged. No direct build, publication, commit or push was performed. The required tests exercise temporary build artifacts as part of the existing suite.

## Coordinate audit

The following compact audit lists stored 1-based inclusive cells. A dash means no diff. It contains coordinates only, not copied book text.

| Entry id | Ayah | Ranges | Diff |
| --- | --- | --- | --- |
| `durra-rum-earlier-nations` | 30:9 | 1–15 | 1–1; 12–12 |
| `durra-rum-earlier-nations` | 35:44 | 1–15 | 1–1; 12–12 |
| `durra-rum-earlier-nations` | 40:21 | 1–17 | 1–1; 10–10; 13–14 |
| `durra-rum-earlier-nations` | 40:82 | 1–16 | 1–1; 12–12 |
| `durra-rum-signs-endings` | 30:21 | 15–20 | 20–20 |
| `durra-rum-signs-endings` | 30:22 | 9–13 | 13–13 |
| `durra-rum-signs-endings` | 30:23 | 9–14 | 14–14 |
| `durra-rum-signs-endings` | 30:24 | 16–21 | 21–21 |
| `durra-rum-seeing-knowing-provision` | 30:37 | 1–15 | 2–2 |
| `durra-rum-seeing-knowing-provision` | 39:52 | 1–15 | 2–2 |
| `durra-rum-ships-therein` | 30:46 | 10–17 | — |
| `durra-rum-ships-therein` | 45:12 | 6–14 | 8–8 |
| `durra-luqman-appointed-term` | 31:29 | 13–20 | 18–18 |
| `durra-luqman-appointed-term` | 35:13 | 9–15 | 14–14 |
| `durra-luqman-appointed-term` | 39:5 | 13–19 | 18–18 |
| `durra-sajdah-day-measure` | 22:47 | 7–14 | 11–11 |
| `durra-sajdah-day-measure` | 32:5 | 10–17 | 14–14 |
| `durra-sajdah-day-measure` | 70:4 | 5–11 | 9–10 |
| `durra-sajdah-fire-relative` | 32:20 | 15–21 | 18–18; 20–20 |
| `durra-sajdah-fire-relative` | 34:42 | 12–18 | 15–15; 17–17 |
| `durra-sajdah-doubt-taku-takun` | 11:17 | 26–30 | 27–27 |
| `durra-sajdah-doubt-taku-takun` | 11:109 | 1–7 | 2–2 |
| `durra-sajdah-doubt-taku-takun` | 32:23 | 5–10 | 6–6 |
| `durra-saba-heavens-earth-order` | 10:61 | 26–32 | 29–29; 32–32 |
| `durra-saba-heavens-earth-order` | 34:3 | 16–22 | 19–19; 22–22 |
| `durra-saba-heavens-earth-order` | 34:22 | 10–16 | 13–13; 16–16 |
| `durra-saba-invoke-besides-him` | 17:56 | 1–6 | 6–6 |
| `durra-saba-invoke-besides-him` | 34:22 | 1–7 | 6–7 |
| `durra-fatir-successors-earth` | 6:165 | 1–5 | — |
| `durra-fatir-successors-earth` | 35:39 | 1–6 | 5–5 |
| `durra-yasin-farthest-city` | 28:20 | 1–6 | 2–2; 3–5 |
| `durra-yasin-farthest-city` | 36:20 | 1–6 | 2–4; 5–5 |
| `durra-yasin-gods-besides-allah` | 19:81 | 1–5 | 3–4 |
| `durra-yasin-gods-besides-allah` | 25:3 | 1–4 | 3–3 |
| `durra-yasin-gods-besides-allah` | 36:74 | 1–5 | 3–4 |
| `durra-saffat-raised-recompensed` | 37:16 | 1–7 | 7–7 |
| `durra-saffat-raised-recompensed` | 37:53 | 1–7 | 7–7 |
| `durra-saffat-reward-good-doers` | 37:80 | 1–4 | 1–1 |
| `durra-saffat-reward-good-doers` | 37:105 | 4–7 | 4–4 |
| `durra-saffat-reward-good-doers` | 37:110 | 1–3 | — |
| `durra-saffat-reward-good-doers` | 37:121 | 1–4 | 1–1 |
| `durra-saffat-reward-good-doers` | 37:131 | 1–4 | 1–1 |
| `durra-saffat-watch-them` | 37:174 | 1–4 | — |
| `durra-saffat-watch-them` | 37:175 | 1–3 | 1–1 |
| `durra-saffat-watch-them` | 37:178 | 1–4 | — |
| `durra-saffat-watch-them` | 37:179 | 1–3 | 1–1 |
| `durra-sad-astonished-speech` | 38:4 | 1–10 | 6–6 |
| `durra-sad-astonished-speech` | 50:2 | 1–11 | 7–7 |
| `durra-sad-denying-nations` | 38:12 | 1–8 | 7–8 |
| `durra-sad-denying-nations` | 38:13 | 1–7 | — |
| `durra-sad-denying-nations` | 38:14 | 1–7 | 7–7 |
| `durra-sad-denying-nations` | 50:12 | 1–7 | 5–7 |
| `durra-sad-denying-nations` | 50:13 | 1–4 | — |
| `durra-sad-denying-nations` | 50:14 | 1–9 | 9–9 |
| `durra-sad-restrained-gaze` | 37:48 | 1–4 | 4–4 |
| `durra-sad-restrained-gaze` | 38:52 | 1–4 | 4–4 |
| `durra-sad-moses-aaron-order` | 20:70 | 6–8 | 7–8 |
| `durra-sad-moses-aaron-order` | 26:48 | 1–3 | 2–3 |
| `durra-zumar-revealed-to-upon` | 4:105 | 1–5 | 3–3 |
| `durra-zumar-revealed-to-upon` | 39:2 | 1–5 | 3–3 |
| `durra-zumar-revealed-to-upon` | 39:41 | 1–6 | 3–3 |
| `durra-zumar-commanded-purpose` | 39:11 | 3–9 | 4–4 |
| `durra-zumar-commanded-purpose` | 39:12 | 1–5 | 2–2 |
| `durra-zumar-best-deeds-relative` | 16:96 | 11–15 | 13–13 |
| `durra-zumar-best-deeds-relative` | 16:97 | 14–18 | 16–16 |
| `durra-zumar-best-deeds-relative` | 39:35 | 8–12 | 10–10 |
| `durra-zumar-evils-earned-done` | 39:48 | 1–11 | 5–5 |
| `durra-zumar-evils-earned-done` | 45:33 | 1–11 | 5–5 |
| `durra-zumar-opened-gates` | 39:71 | 7–14 | 10–10 |
| `durra-zumar-opened-gates` | 39:73 | 8–15 | 11–11 |
| `durra-mumin-hour-coming` | 15:85 | 9–11 | 11–11 |
| `durra-mumin-hour-coming` | 20:15 | 1–3 | 3–3 |
| `durra-mumin-hour-coming` | 40:59 | 1–3 | 3–3 |
| `durra-mumin-most-people-ungrateful` | 10:60 | 10–19 | 17–17 |
| `durra-mumin-most-people-ungrateful` | 40:61 | 10–20 | 17–18 |
| `durra-mumin-most-people-endings` | 40:57 | 8–12 | 12–12 |
| `durra-mumin-most-people-endings` | 40:59 | 7–11 | 11–11 |
| `durra-mumin-most-people-endings` | 40:61 | 16–20 | 20–20 |
| `durra-fussilat-arrival-emphasis` | 39:71 | 7–9 | — |
| `durra-fussilat-arrival-emphasis` | 39:73 | 8–10 | — |
| `durra-fussilat-arrival-emphasis` | 41:20 | 1–4 | 3–3 |
| `durra-fussilat-arrival-emphasis` | 43:38 | 1–3 | — |
| `durra-fussilat-refuge-hearing-knowing` | 7:200 | 1–10 | 9–10 |
| `durra-fussilat-refuge-hearing-knowing` | 41:36 | 1–11 | 9–9; 10–11 |
| `durra-fussilat-deferred-word` | 41:45 | 7–13 | — |
| `durra-fussilat-deferred-word` | 42:14 | 11–20 | 16–18 |
| `durra-fussilat-mercy-after-hardship` | 11:10 | 1–6 | — |
| `durra-fussilat-mercy-after-hardship` | 41:50 | 1–8 | 4–4; 5–5 |
| `durra-fussilat-disbelief-conjunction` | 41:52 | 1–10 | 8–8 |
| `durra-fussilat-disbelief-conjunction` | 46:10 | 1–9 | 8–8 |
| `durra-shura-resolute-affairs` | 31:17 | 13–17 | 15–15 |
| `durra-shura-resolute-affairs` | 42:43 | 4–8 | 6–6 |
| `durra-shura-irrevocable-day` | 30:43 | 5–16 | 15–16 |
| `durra-shura-irrevocable-day` | 42:47 | 3–21 | 13–17 |
| `durra-shura-divine-attributes` | 42:50 | 9–11 | 10–11 |
| `durra-shura-divine-attributes` | 42:51 | 20–22 | 21–22 |
| `durra-zukhruf-returning-to-lord` | 26:50 | 4–7 | 7–7 |
| `durra-zukhruf-returning-to-lord` | 43:14 | 1–4 | 4–4 |
| `durra-zukhruf-conjecture-endings` | 43:20 | 7–15 | 15–15 |
| `durra-zukhruf-conjecture-endings` | 45:24 | 13–21 | 21–21 |
| `durra-zukhruf-following-fathers` | 43:22 | 3–11 | 11–11 |
| `durra-zukhruf-following-fathers` | 43:23 | 13–21 | 21–21 |
| `durra-jathiyah-signs-endings` | 45:3 | 5–6 | 6–6 |
| `durra-jathiyah-signs-endings` | 45:4 | 7–9 | 9–9 |
| `durra-jathiyah-signs-endings` | 45:5 | 18–20 | 20–20 |
| `durra-jathiyah-arrogant-hearer` | 31:7 | 1–16 | 5–5; 10–13 |
| `durra-jathiyah-arrogant-hearer` | 45:8 | 1–14 | 7–7 |
| `durra-jathiyah-israel-disagreement` | 10:93 | 1–24 | 5–6; 12–12 |
| `durra-jathiyah-israel-disagreement` | 45:16 | 1–13 | 5–7 |
| `durra-jathiyah-israel-disagreement` | 45:17 | 1–24 | 7–10; 13–14 |

## Independent check

Independently checked the complete Shamela page-ID range 1019–1174 against the 156 JSONL pages, the raw-page citation metadata, the private QUL word table through `tools.dataset.read_words`, R186–R187, and the accepted Baqarah conventions. All raw pages report volume 1; each printed page is its page ID plus 15. Every retained locator endpoint agrees with that metadata. All 32 entries present in `HEAD` remain object-for-object unchanged.

Two proposed entries were removed:

- `durra-sad-restrained-gaze` was removed from `data/037.json`. The 37:48 / 38:52 comparison on printed p. 1103 (Shamela page 1088) is only a passing illustration of the rhyme principle inside the answer to the formal 38:12–14 / 50:12–14 question.
- `durra-sad-moses-aaron-order` and its otherwise-empty `data/020.json` were removed. The 20:70 / 26:48 name-order comparison on printed p. 1104 (Shamela page 1089) is likewise only a passing illustration, not another question or a member of the denying-nations comparison.

The 40 retained entries are OK for membership, range coverage, explicitly supported diffs and evidence, locator, and lowest-surah placement. The last column prints every stored range directly from the private word table.

| Entry | Result | Decoded member ranges |
| --- | --- | --- |
| `durra-rum-earlier-nations` | OK | `30:9` اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم كانوا اشد منهم قوة<br>`35:44` اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم وكانوا اشد منهم قوة<br>`40:21` اولم يسيروا في الارض فينظروا كيف كان عاقبة الذين كانوا من قبلهم كانوا هم اشد منهم قوة<br>`40:82` افلم يسيروا في الارض فينظروا كيف كان عاقبة الذين من قبلهم كانوا اكثر منهم واشد قوة |
| `durra-rum-signs-endings` | OK | `30:21` ان في ذالك لايات لقوم يتفكرون<br>`30:22` ان في ذالك لايات للعالمين<br>`30:23` ان في ذالك لايات لقوم يسمعون<br>`30:24` ان في ذالك لايات لقوم يعقلون |
| `durra-rum-seeing-knowing-provision` | OK | `30:37` اولم يروا ان الله يبسط الرزق لمن يشاء ويقدر ان في ذالك لايات لقوم يومنون<br>`39:52` اولم يعلموا ان الله يبسط الرزق لمن يشاء ويقدر ان في ذالك لايات لقوم يومنون |
| `durra-rum-ships-therein` | OK | `30:46` ولتجري الفلك بامره ولتبتغوا من فضله ولعلكم تشكرون<br>`45:12` لتجري الفلك فيه بامره ولتبتغوا من فضله ولعلكم تشكرون |
| `durra-luqman-appointed-term` | OK | `31:29` وسخر الشمس والقمر كل يجري الى اجل مسمى<br>`35:13` وسخر الشمس والقمر كل يجري لاجل مسمى<br>`39:5` وسخر الشمس والقمر كل يجري لاجل مسمى |
| `durra-sajdah-day-measure` | OK | `22:47` وان يوما عند ربك كالف سنة مما تعدون<br>`32:5` في يوم كان مقداره الف سنة مما تعدون<br>`70:4` في يوم كان مقداره خمسين الف سنة |
| `durra-sajdah-fire-relative` | OK | `32:20` ذوقوا عذاب النار الذي كنتم به تكذبون<br>`34:42` ذوقوا عذاب النار التي كنتم بها تكذبون |
| `durra-sajdah-doubt-taku-takun` | OK | `11:17` فلا تك في مرية منه<br>`11:109` فلا تك في مرية مما يعبد هاولاء<br>`32:23` فلا تكن في مرية من لقايه |
| `durra-saba-heavens-earth-order` | OK | `10:61` مثقال ذرة في الارض ولا في السماء<br>`34:3` مثقال ذرة في السماوات ولا في الارض<br>`34:22` مثقال ذرة في السماوات ولا في الارض |
| `durra-saba-invoke-besides-him` | OK | `17:56` قل ادعوا الذين زعمتم من دونه<br>`34:22` قل ادعوا الذين زعمتم من دون الله |
| `durra-fatir-successors-earth` | OK | `6:165` وهو الذي جعلكم خلايف الارض<br>`35:39` هو الذي جعلكم خلايف في الارض |
| `durra-yasin-farthest-city` | OK | `28:20` وجاء رجل من اقصى المدينة يسعى<br>`36:20` وجاء من اقصى المدينة رجل يسعى |
| `durra-yasin-gods-besides-allah` | OK | `19:81` واتخذوا من دون الله الهة<br>`25:3` واتخذوا من دونه الهة<br>`36:74` واتخذوا من دون الله الهة |
| `durra-saffat-raised-recompensed` | OK | `37:16` ااذا متنا وكنا ترابا وعظاما اانا لمبعوثون<br>`37:53` ااذا متنا وكنا ترابا وعظاما اانا لمدينون |
| `durra-saffat-reward-good-doers` | OK | `37:80` انا كذالك نجزي المحسنين<br>`37:105` انا كذالك نجزي المحسنين<br>`37:110` كذالك نجزي المحسنين<br>`37:121` انا كذالك نجزي المحسنين<br>`37:131` انا كذالك نجزي المحسنين |
| `durra-saffat-watch-them` | OK | `37:174` فتول عنهم حتى حين<br>`37:175` وابصرهم فسوف يبصرون<br>`37:178` وتول عنهم حتى حين<br>`37:179` وابصر فسوف يبصرون |
| `durra-sad-astonished-speech` | OK | `38:4` وعجبوا ان جاءهم منذر منهم وقال الكافرون هاذا ساحر كذاب<br>`50:2` بل عجبوا ان جاءهم منذر منهم فقال الكافرون هاذا شيء عجيب |
| `durra-sad-denying-nations` | OK | `38:12` كذبت قبلهم قوم نوح وعاد وفرعون ذو الاوتاد<br>`38:13` وثمود وقوم لوط واصحاب الايكة اولايك الاحزاب<br>`38:14` ان كل الا كذب الرسل فحق عقاب<br>`50:12` كذبت قبلهم قوم نوح واصحاب الرس وثمود<br>`50:13` وعاد وفرعون واخوان لوط<br>`50:14` واصحاب الايكة وقوم تبع كل كذب الرسل فحق وعيد |
| `durra-zumar-revealed-to-upon` | OK | `4:105` انا انزلنا اليك الكتاب بالحق<br>`39:2` انا انزلنا اليك الكتاب بالحق<br>`39:41` انا انزلنا عليك الكتاب للناس بالحق |
| `durra-zumar-commanded-purpose` | OK | `39:11` امرت ان اعبد الله مخلصا له الدين<br>`39:12` وامرت لان اكون اول المسلمين |
| `durra-zumar-best-deeds-relative` | OK | `16:96` اجرهم باحسن ما كانوا يعملون<br>`16:97` اجرهم باحسن ما كانوا يعملون<br>`39:35` اجرهم باحسن الذي كانوا يعملون |
| `durra-zumar-evils-earned-done` | OK | `39:48` وبدا لهم سييات ما كسبوا وحاق بهم ما كانوا به يستهزيون<br>`45:33` وبدا لهم سييات ما عملوا وحاق بهم ما كانوا به يستهزيون |
| `durra-zumar-opened-gates` | OK | `39:71` حتى اذا جاءوها فتحت ابوابها وقال لهم خزنتها<br>`39:73` حتى اذا جاءوها وفتحت ابوابها وقال لهم خزنتها |
| `durra-mumin-hour-coming` | OK | `15:85` وان الساعة لاتية<br>`20:15` ان الساعة اتية<br>`40:59` ان الساعة لاتية |
| `durra-mumin-most-people-ungrateful` | OK | `10:60` ان الله لذو فضل على الناس ولاكن اكثرهم لا يشكرون<br>`40:61` ان الله لذو فضل على الناس ولاكن اكثر الناس لا يشكرون |
| `durra-mumin-most-people-endings` | OK | `40:57` ولاكن اكثر الناس لا يعلمون<br>`40:59` ولاكن اكثر الناس لا يومنون<br>`40:61` ولاكن اكثر الناس لا يشكرون |
| `durra-fussilat-arrival-emphasis` | OK | `39:71` حتى اذا جاءوها<br>`39:73` حتى اذا جاءوها<br>`41:20` حتى اذا ما جاءوها<br>`43:38` حتى اذا جاءنا |
| `durra-fussilat-refuge-hearing-knowing` | OK | `7:200` واما ينزغنك من الشيطان نزغ فاستعذ بالله انه سميع عليم<br>`41:36` واما ينزغنك من الشيطان نزغ فاستعذ بالله انه هو السميع العليم |
| `durra-fussilat-deferred-word` | OK | `41:45` ولولا كلمة سبقت من ربك لقضي بينهم<br>`42:14` ولولا كلمة سبقت من ربك الى اجل مسمى لقضي بينهم |
| `durra-fussilat-mercy-after-hardship` | OK | `11:10` ولين اذقناه نعماء بعد ضراء مسته<br>`41:50` ولين اذقناه رحمة منا من بعد ضراء مسته |
| `durra-fussilat-disbelief-conjunction` | OK | `41:52` قل ارايتم ان كان من عند الله ثم كفرتم به<br>`46:10` قل ارايتم ان كان من عند الله وكفرتم به |
| `durra-shura-resolute-affairs` | OK | `31:17` ان ذالك من عزم الامور<br>`42:43` ان ذالك لمن عزم الامور |
| `durra-shura-irrevocable-day` | OK | `30:43` من قبل ان ياتي يوم لا مرد له من الله يوميذ يصدعون<br>`42:47` من قبل ان ياتي يوم لا مرد له من الله ما لكم من ملجا يوميذ وما لكم من نكير |
| `durra-shura-divine-attributes` | OK | `42:50` انه عليم قدير<br>`42:51` انه علي حكيم |
| `durra-zukhruf-returning-to-lord` | OK | `26:50` انا الى ربنا منقلبون<br>`43:14` وانا الى ربنا لمنقلبون |
| `durra-zukhruf-conjecture-endings` | OK | `43:20` ما لهم بذالك من علم ان هم الا يخرصون<br>`45:24` وما لهم بذالك من علم ان هم الا يظنون |
| `durra-zukhruf-following-fathers` | OK | `43:22` انا وجدنا اباءنا على امة وانا على اثارهم مهتدون<br>`43:23` انا وجدنا اباءنا على امة وانا على اثارهم مقتدون |
| `durra-jathiyah-signs-endings` | OK | `45:3` لايات للمومنين<br>`45:4` ايات لقوم يوقنون<br>`45:5` ايات لقوم يعقلون |
| `durra-jathiyah-arrogant-hearer` | OK | `31:7` واذا تتلى عليه اياتنا ولى مستكبرا كان لم يسمعها كان في اذنيه وقرا فبشره بعذاب اليم<br>`45:8` يسمع ايات الله تتلى عليه ثم يصر مستكبرا كان لم يسمعها فبشره بعذاب اليم |
| `durra-jathiyah-israel-disagreement` | OK | `10:93` ولقد بوانا بني اسراييل مبوا صدق ورزقناهم من الطيبات فما اختلفوا حتى جاءهم العلم ان ربك يقضي بينهم يوم القيامة فيما كانوا فيه يختلفون<br>`45:16` ولقد اتينا بني اسراييل الكتاب والحكم والنبوة ورزقناهم من الطيبات وفضلناهم على العالمين<br>`45:17` واتيناهم بينات من الامر فما اختلفوا الا من بعد ما جاءهم العلم بغيا بينهم ان ربك يقضي بينهم يوم القيامة فيما كانوا فيه يختلفون |

No eligible مسألة was missed in the assigned range. The two questions in the first Fussilat discussion remain correctly excluded: the six-day comparison does not uniquely identify its other member, and the cumulative four-day follow-up has no second passage. The two questions each in Saffat discussion 3 and Sad discussion 2 remain correctly consolidated into their respective entries.

Final new-data count: 40 verified entries, 106 member records, comprising 23 pairs and 17 families. Ninety-four members carry book-sourced diffs and 12 carry none; every retained entry has at least one supported diff. The repository total is 72 verified entries and 195 member records, with no candidates. The changes occupy 22 new surah files plus the append-only addition in tracked `data/016.json`; no pre-existing entry changed.

The required validator passed with `Validated 72 entries against private word table`. The required pytest command passed with `28 passed in 3.56s`; a temporary non-repository symlink supplied the test suite's hard-coded sibling `Quran` path and was removed immediately afterward. `git diff --check` passes. No build, publication, commit, or push was performed.

---

## Durra: al-Ahqaf to the end — b7 — 2026-12-11

Reviewed every page of Shamela book 1340, page IDs **1175–1361 inclusive** (187 pages), covering الأحقاف إلى آخر الكتاب. Used the author’s discussions, not the editor’s footnotes, to determine membership and differing-word evidence. Changes are confined to new entries in this worktree; the report is at the requested external path.

## Counts

- **52 principal discussions, 59 questions (مسائل)** when the seven explicit follow-up questions are counted. The inventory below separates principal discussions from those follow-ups.
- **54 new verified entries**, **197 member records**, stored in 40 new `data/NNN.json` files under each group’s lowest member surah. New entries follow book-discussion order within each file; members are in numeric surah/ayah order.
- **32 entries / 72 members have book-sourced diffs**; 22 entries assert no differing-word highlight.
- **0 eligible questions already covered by an existing exact-place group**. The Jumuah backward reference is separately recorded below as already covered; it is not a new question in this range.
- **2 follow-up questions consolidated** into groups already representing the same places in this run.
- **3 skipped questions**, all single-place or theological explanations, listed individually below. No unresolved passage identifications.
- Arithmetic: **59 questions = 54 entries + 2 consolidated follow-ups + 3 skips**.
- All **32 pre-existing entries remain unchanged**, including every owner entry and every `durra-baqarah-*` entry. Final worktree total: **86 entries / 286 members**.

## Edition and locators

Every new source uses id `durra`, type `book`, and the same reference as the Baqarah pilot:

الخطيب الإسكافي، درة التنزيل وغرة التأويل، تحقيق محمد مصطفى آيدن، جامعة أم القرى ١٤١٨ هـ

This is the first edition. Checked `citation_volume` and `citation_firstpage` in all 187 local raw HTML pages: volume is **1** throughout, and printed pages **1190–1376** match the JSONL page numbers exactly. No alternative metadata date is used. Each locator contains both printed pagination and Shamela page IDs.

## Discussion inventory

Each principal discussion corresponds to one entry-table row, except الرحمن discussion 2 (also yields the two-gardens entry) and الواقعة discussion 1 (also yields the remember/thank entry). Closing unnumbered discussions in الكافرون and الناس are counted as principal discussions. Repeated interrogative wording within one question is not counted twice.

| Chapter | Principal discussions | Total questions | Entries | Skips |
| --- | ---: | ---: | ---: | ---: |
| الفتح | 3 | 3 | 3 | 0 |
| ق | 2 | 2 | 2 | 0 |
| الذاريات | 2 | 2 | 2 | 0 |
| الطور | 1 | 1 | 1 | 0 |
| النجم | 1 | 1 | 1 | 0 |
| القمر | 1 | 1 | 1 | 0 |
| الرحمن | 2 | 6 | 3 | 1 |
| الواقعة | 1 | 2 | 2 | 0 |
| الحديد | 3 | 3 | 3 | 0 |
| المجادلة | 1 | 1 | 1 | 0 |
| الحشر | 2 | 2 | 2 | 0 |
| الممتحنة | 1 | 1 | 1 | 0 |
| الصف | 1 | 1 | 1 | 0 |
| المنافقون | 1 | 1 | 1 | 0 |
| التغابن | 2 | 2 | 2 | 0 |
| الطلاق | 1 | 1 | 1 | 0 |
| الملك | 1 | 1 | 1 | 0 |
| القلم | 1 | 1 | 1 | 0 |
| الحاقة | 1 | 1 | 1 | 0 |
| المعارج | 1 | 3 | 1 | 2 |
| نوح | 1 | 1 | 1 | 0 |
| المدثر | 2 | 2 | 2 | 0 |
| القيامة | 2 | 2 | 2 | 0 |
| الإنسان | 1 | 1 | 1 | 0 |
| المرسلات | 1 | 1 | 1 | 0 |
| النبأ | 2 | 2 | 2 | 0 |
| النازعات | 1 | 1 | 1 | 0 |
| التكوير | 2 | 2 | 2 | 0 |
| المطففين | 2 | 2 | 2 | 0 |
| الانشقاق | 2 | 2 | 2 | 0 |
| البلد | 2 | 2 | 2 | 0 |
| ألم نشرح | 1 | 1 | 1 | 0 |
| العلق | 1 | 1 | 1 | 0 |
| التكاثر | 1 | 1 | 1 | 0 |
| الكافرون | 1 | 1 | 1 | 0 |
| الناس | 1 | 1 | 1 | 0 |
| **Total** | **52** | **59** | **54** | **3** |

### Seven explicit follow-up questions

| Shamela page | Question and disposition |
| --- | --- |
| 1225–1226 | Why warnings about hell count as blessings alongside paradise: consolidated into `durra-rahman-repeated-favors`. |
| 1226–1227 | Why mortality is a blessing: skipped, single-place explanation of 55:26. |
| 1227–1228 | What distinguishes the two pairs of gardens: `durra-rahman-two-gardens`. |
| 1228–1231 | Why a second pair is needed under the proposed interpretation: consolidated into `durra-rahman-two-gardens`. |
| 1233–1234 | Remembering versus thanking: `durra-waqiah-remember-thank`. |
| 1287–1289 | How the human can be created with the described dispositions: skipped, single-place interpretation. |
| 1289 | Wisdom of creating inclinations to bad conduct: skipped, theological explanation. |

## Every skip

| Page | Question | Reason |
| --- | --- | --- |
| vol. 1, pp. 1241–1242; Shamela 1340 page 1226–1227 | الرحمن discussion 2, mortality follow-up | Asks how the mortality statement in 55:26 is a blessing. It does not compare at least two Quran places. The refrain family itself is included. |
| vol. 1, pp. 1302–1304; Shamela 1340 page 1287–1289 | المعارج, first follow-up | Asks how the dispositions described in 70:19–21 can apply at creation/infancy. This explains one continuous description rather than comparing similar Quran places. |
| vol. 1, p. 1304; Shamela 1340 page 1289 | المعارج, second follow-up | Asks the wisdom of creating inclinations toward bad conduct. A theological question without a comparison of Quran places. |

## Backward references and sections without a new question

- Page 1175: الأحقاف refers backward to earlier treatment; محمد explicitly has none. Neither supplies a new question or group in this range.
- Page 1184: الحجرات explicitly has none.
- Page 1260: الجمعة refers to البقرة; its comparison of 2:94–95 with 62:6–7 is **already covered by `durra-baqarah-wishing-death`**. No duplicate is added and the existing entry is unchanged. This backward reference is outside the 59-question count.
- Page 1273: التحريم refers backward to الأنبياء, without restating a comparison. Left to the earlier-range work; no inferred group added here.
- Page 1292: الجن and المزمل explicitly have none.
- Pages 1320, 1326 and 1340: عبس, الانفطار and البروج refer to the discussions just before them; those are included in the النازعات, التكوير and الانشقاق entries.
- Page 1340: الطارق through the chapters before البلد have none. Page 1348: الشمس, الليل and الضحى have none.
- Page 1351: التين points to the البلد comparison included here. Page 1352: القدر through القارعة have none.
- Page 1354: العصر through the chapters before الكافرون have none. Page 1356: chapters after الكافرون and before الناس have none. Pages 1360–1361 close the book.

## Entry table

“Diff” means an explicitly evidenced differing-word highlight on at least one member. All member numbers below are Quran surah:ayah identifiers.

| Entry id | Locator | Members | Diff yes/no |
| --- | --- | --- | --- |
| `durra-fath-knowing-mighty` | vol. 1, pp. 1190-1194; Shamela 1340 page 1175-1179 | 48:4, 48:7 | yes |
| `durra-fath-who-controls` | vol. 1, pp. 1195-1196; Shamela 1340 page 1180-1181 | 5:17, 48:11 | yes |
| `durra-fath-aware-seeing` | vol. 1, pp. 1197-1198; Shamela 1340 page 1182-1183 | 48:11, 48:24 | yes |
| `durra-qaf-companion-said` | vol. 1, pp. 1199-1201; Shamela 1340 page 1184-1186 | 50:23, 50:27 | yes |
| `durra-qaf-sunset` | vol. 1, pp. 1202-1203; Shamela 1340 page 1187-1188 | 20:130, 50:39 | yes |
| `durra-dhariyat-gardens` | vol. 1, pp. 1204-1208; Shamela 1340 page 1189-1193 | 51:15, 51:16, 52:17, 52:18 | no |
| `durra-dhariyat-clear-warner` | vol. 1, pp. 1209-1210; Shamela 1340 page 1194-1195 | 51:50, 51:51 | no |
| `durra-tur-repeated-challenges` | vol. 1, pp. 1211-1221; Shamela 1340 page 1196-1206 | 52:40, 52:41, 52:42, 68:46, 68:47, 68:48 | yes |
| `durra-najm-following-conjecture` | vol. 1, pp. 1222-1224; Shamela 1340 page 1207-1209 | 53:23, 53:28 | yes |
| `durra-qamar-ad-warning` | vol. 1, pp. 1225-1228; Shamela 1340 page 1210-1213 | 54:18, 54:21 | no |
| `durra-rahman-balance` | vol. 1, pp. 1229-1236; Shamela 1340 page 1214-1221 | 55:7, 55:8, 55:9 | no |
| `durra-rahman-repeated-favors` | vol. 1, pp. 1237-1242; Shamela 1340 page 1222-1227 | 55:13, 55:16, 55:18, 55:21, 55:23, 55:25, 55:28, 55:30, 55:32, 55:34, 55:36, 55:38, 55:40, 55:42, 55:45, 55:47, 55:49, 55:51, 55:53, 55:55, 55:57, 55:59, 55:61, 55:63, 55:65, 55:67, 55:69, 55:71, 55:73, 55:75, 55:77 | no |
| `durra-rahman-two-gardens` | vol. 1, pp. 1242-1246; Shamela 1340 page 1227-1231 | 55:46, 55:62 | no |
| `durra-waqiah-ordered-signs` | vol. 1, pp. 1247-1248; Shamela 1340 page 1232-1233 | 56:58, 56:59, 56:63, 56:64, 56:68, 56:69, 56:71, 56:72 | no |
| `durra-waqiah-remember-thank` | vol. 1, pp. 1248-1249; Shamela 1340 page 1233-1234 | 56:62, 56:70 | yes |
| `durra-hadid-glorification` | vol. 1, pp. 1250-1252; Shamela 1340 page 1235-1237 | 57:1, 59:1, 59:24, 61:1, 62:1, 64:1 | yes |
| `durra-hadid-sovereignty` | vol. 1, pp. 1253-1254; Shamela 1340 page 1238-1239 | 57:2, 57:5 | yes |
| `durra-hadid-dry-stubble` | vol. 1, pp. 1255-1256; Shamela 1340 page 1240-1241 | 39:21, 57:20 | yes |
| `durra-mujadilah-punishment` | vol. 1, pp. 1257-1259; Shamela 1340 page 1242-1244 | 58:4, 58:5 | yes |
| `durra-hashr-opposition` | vol. 1, pp. 1260-1263; Shamela 1340 page 1245-1248 | 4:115, 8:13, 59:4 | yes |
| `durra-hashr-understanding-reason` | vol. 1, pp. 1264-1266; Shamela 1340 page 1249-1251 | 59:13, 59:14 | yes |
| `durra-mumtahanah-example` | vol. 1, pp. 1267-1268; Shamela 1340 page 1252-1253 | 60:4, 60:6 | no |
| `durra-saff-invented-lie` | vol. 1, pp. 1269-1274; Shamela 1340 page 1254-1259 | 6:21, 6:93, 6:144, 7:37, 10:17, 11:18, 29:68, 61:7 | yes |
| `durra-munafiqun-understanding-knowledge` | vol. 1, pp. 1275-1277; Shamela 1340 page 1260-1262 | 63:7, 63:8 | yes |
| `durra-taghabun-repeated-relative` | vol. 1, pp. 1278-1280; Shamela 1340 page 1263-1265 | 64:1, 64:4 | yes |
| `durra-taghabun-remission` | vol. 1, pp. 1281-1282; Shamela 1340 page 1266-1267 | 64:9, 65:11 | yes |
| `durra-talaq-rewards-of-piety` | vol. 1, pp. 1283-1287; Shamela 1340 page 1268-1272 | 65:2, 65:3, 65:4, 65:5 | yes |
| `durra-mulk-two-threats` | vol. 1, pp. 1288-1289; Shamela 1340 page 1273-1274 | 67:16, 67:17 | yes |
| `durra-qalam-tales-of-ancients` | vol. 1, pp. 1290-1293; Shamela 1340 page 1275-1278 | 68:15, 83:13 | no |
| `durra-haqqah-believing-remembering` | vol. 1, pp. 1294-1296; Shamela 1340 page 1279-1281 | 69:41, 69:42 | yes |
| `durra-maarij-testimonies` | vol. 1, pp. 1297-1302; Shamela 1340 page 1282-1287 | 23:5, 23:6, 23:7, 23:8, 23:9, 70:29, 70:30, 70:31, 70:32, 70:33, 70:34 | yes |
| `durra-nuh-increase` | vol. 1, pp. 1305-1306; Shamela 1340 page 1290-1291 | 71:24, 71:28 | yes |
| `durra-muddaththir-repeated-estimate` | vol. 1, pp. 1307-1309; Shamela 1340 page 1292-1294 | 74:18, 74:19, 74:20 | no |
| `durra-muddaththir-choosing-remembrance` | vol. 1, pp. 1310-1311; Shamela 1340 page 1295-1296 | 74:55, 76:29 | yes |
| `durra-qiyamah-moon-repetition` | vol. 1, pp. 1312-1313; Shamela 1340 page 1297-1298 | 75:8, 75:9 | no |
| `durra-qiyamah-repeated-warning` | vol. 1, pp. 1314-1314; Shamela 1340 page 1299-1299 | 75:34, 75:35 | no |
| `durra-insan-circulating` | vol. 1, pp. 1315-1318; Shamela 1340 page 1300-1303 | 76:15, 76:19 | yes |
| `durra-mursalat-repeated-woe` | vol. 1, pp. 1319-1327; Shamela 1340 page 1304-1312 | 77:15, 77:19, 77:24, 77:28, 77:34, 77:37, 77:40, 77:45, 77:47, 77:49 | no |
| `durra-naba-repeated-warning` | vol. 1, pp. 1328-1328; Shamela 1340 page 1313-1313 | 78:4, 78:5 | no |
| `durra-naba-recompense` | vol. 1, pp. 1329-1330; Shamela 1340 page 1314-1315 | 78:26, 78:36 | yes |
| `durra-naziat-overwhelming-cry` | vol. 1, pp. 1331-1334; Shamela 1340 page 1316-1319 | 79:34, 80:33 | yes |
| `durra-takwir-seas` | vol. 1, pp. 1335-1337; Shamela 1340 page 1320-1322 | 81:6, 82:3 | yes |
| `durra-takwir-soul-knows` | vol. 1, pp. 1338-1340; Shamela 1340 page 1323-1325 | 81:14, 82:5 | yes |
| `durra-mutaffifin-inscribed-book` | vol. 1, pp. 1341-1348; Shamela 1340 page 1326-1333 | 83:9, 83:10, 83:20, 83:21 | yes |
| `durra-mutaffifin-woe-comparison` | vol. 1, pp. 1349-1350; Shamela 1340 page 1334-1335 | 77:15, 77:19, 77:24, 77:28, 77:34, 77:37, 77:40, 77:45, 77:47, 77:49, 83:10 | no |
| `durra-inshiqaq-obedience` | vol. 1, pp. 1351-1352; Shamela 1340 page 1336-1337 | 84:2, 84:5 | no |
| `durra-inshiqaq-denial` | vol. 1, pp. 1353-1354; Shamela 1340 page 1338-1339 | 84:22, 85:19 | yes |
| `durra-balad-this-city` | vol. 1, pp. 1355-1357; Shamela 1340 page 1340-1342 | 90:1, 90:2 | no |
| `durra-balad-human-creation` | vol. 1, pp. 1358-1363; Shamela 1340 page 1343-1348 | 90:4, 95:4 | yes |
| `durra-sharh-ease` | vol. 1, pp. 1364-1365; Shamela 1340 page 1349-1350 | 94:5, 94:6 | no |
| `durra-alaq-created` | vol. 1, pp. 1366-1367; Shamela 1340 page 1351-1352 | 96:1, 96:2 | no |
| `durra-takathur-repeated-warning` | vol. 1, pp. 1368-1368; Shamela 1340 page 1353-1353 | 102:3, 102:4 | no |
| `durra-kafirun-worship` | vol. 1, pp. 1370-1371; Shamela 1340 page 1355-1356 | 109:2, 109:3, 109:4, 109:5 | no |
| `durra-nas-repeated-people` | vol. 1, pp. 1372-1376; Shamela 1340 page 1357-1361 | 114:1, 114:2, 114:3, 114:5, 114:6 | no |

## Judgement calls

- Principal comparisons determine membership. Citations used only for grammar, surrounding context or evidence are not automatically additional members. Thus 48:19, the other challenges enumerated in الطور, 54:16, and 58:16/20 are explanatory citations. The apostasy verbs on page 1245 illustrate assimilation grammatically and are not another principal question.
- The explicit additional parallel in 59:24 belongs to the الحديد glorification family. The additional lies comparisons in 6:144 and 11:18, discussed after the opening list on pages 1257–1258, belong to the الصف family.
- The unnamed surah in the الصف opening list is securely 10:17 from its wording. Minor scraped spellings, such as the second quoted الظالمين in نوح and the wording of the question about 56:62, are resolved against the author’s argument and QUL Hafs cells; the QUL wording is what the ranges address.
- Repetition discussions remain eligible when they compare two or more Quran places. They do not gain inferred lexical diffs. This includes the الرحمن and المرسلات refrain families, the repeated warnings, and the five الناس endings.
- A single repeated word can be the whole author-identified comparison: خلق in 96:1/2 and the five الناس endings. Those narrow ranges are deliberate.
- Multi-ayah parallels are one family per question: الذاريات 51:15–16 / 52:17–18; الطور’s two repeated challenges and explicitly named following clauses; الواقعة’s four paired questions; الطلاق’s three promises (the first continues into 65:3); and the المعارج shared sequence. The explicitly named added testimony clause receives a diff only at 70:33; singular/plural prayer wording is not highlighted by inference.
- For the المعارج group, ranges retain the shared sequence from guarding chastity through guarding prayers, including the intervening testimony clause. Earlier virtues and later rewards supply context. The two later theological questions are separate skips.
- The المطففين question about the inscribed book retains 83:9/20 and the author’s expressly contrasted continuations 83:10/21. The later comparison of 83:10 with the ten المرسلات refrains is a separate, partly overlapping group, as required.
- The Qalam comparison retains the identical 68:15/83:13 statement. Its recompense explanation does not single out a lexical difference within that statement.
- The تغابن relative-pronoun question compares three clauses occupying two ayahs; 64:4 combines adjacent clauses in one range. Added words get cells only where present. No cell is invented for absence.
- Stored ranges and diffs were derived by exact phrase matching over `tools.dataset.read_words` on the supplied Imlaei database, then read back and checked. No whitespace token counting or guessed cell numbers was used. The audit below shows every resolved range and diff.

## Validation and tests

1. `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` passed: **Validated 86 entries against private word table**.
2. The exact requested pytest command initially produced **27 passed, 1 failed**, solely because `tests/test_dataset.py` hardcodes the database as `ROOT.parent / Quran/assets-src/...`; this worktree has no sibling Quran directory. No data assertion failed.
3. Reran the same test command with `PYTEST_PLUGINS=b7_word_path`, a temporary local plugin assigning the real-data test module’s `WORDS` constant to `/home/ahmadjz/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db` at collection. Result: **28 passed in 5.31s**. All test bodies and assertions were unchanged; no tests were skipped. The plugin was removed afterward. This avoids changing tests or writing a symlink outside the assigned worktree.
4. Compared every pre-existing entry to its HEAD JSON value: all unchanged. Exact-member-set duplicate checking found no existing matches for the 54 new groups. All 40 new files satisfy lowest-member-surah storage.
5. No README, schema, tool or test edits. No book text, raw HTML or word table retained in the dataset repository. Temporary curation files were removed. No release build, publication, commit or push was performed; tests exercised only their own temporary artifacts.

## Cell audit

These short phrase readbacks come from the supplied QUL word cells. Brackets are 1-based inclusive app-cell ranges; an em dash means no diff.

| Entry id | Ayah | Ranges | Matched phrase | Diff cells | Diff words |
| --- | --- | --- | --- | --- | --- |
| `durra-fath-knowing-mighty` | 48:4 | `[[12, 19]]` | ولله جنود السماوات والارض وكان الله عليما حكيما | `[[18, 18]]` | عليما |
| `durra-fath-knowing-mighty` | 48:7 | `[[1, 8]]` | ولله جنود السماوات والارض وكان الله عزيزا حكيما | `[[7, 7]]` | عزيزا |
| `durra-fath-who-controls` | 5:17 | `[[11, 16]]` | قل فمن يملك من الله شييا | — | — |
| `durra-fath-who-controls` | 48:11 | `[[17, 23]]` | قل فمن يملك لكم من الله شييا | `[[20, 20]]` | لكم |
| `durra-fath-aware-seeing` | 48:11 | `[[32, 37]]` | بل كان الله بما تعملون خبيرا | `[[37, 37]]` | خبيرا |
| `durra-fath-aware-seeing` | 48:24 | `[[15, 19]]` | وكان الله بما تعملون بصيرا | `[[19, 19]]` | بصيرا |
| `durra-qaf-companion-said` | 50:23 | `[[1, 2]]` | وقال قرينه | `[[1, 1]]` | وقال |
| `durra-qaf-companion-said` | 50:27 | `[[1, 2]]` | قال قرينه | `[[1, 1]]` | قال |
| `durra-qaf-sunset` | 20:130 | `[[5, 12]]` | وسبح بحمد ربك قبل طلوع الشمس وقبل غروبها | `[[12, 12]]` | غروبها |
| `durra-qaf-sunset` | 50:39 | `[[5, 12]]` | وسبح بحمد ربك قبل طلوع الشمس وقبل الغروب | `[[12, 12]]` | الغروب |
| `durra-dhariyat-gardens` | 51:15 | `[[1, 5]]` | ان المتقين في جنات وعيون | — | — |
| `durra-dhariyat-gardens` | 51:16 | `[[1, 4]]` | اخذين ما اتاهم ربهم | — | — |
| `durra-dhariyat-gardens` | 52:17 | `[[1, 5]]` | ان المتقين في جنات ونعيم | — | — |
| `durra-dhariyat-gardens` | 52:18 | `[[1, 4]]` | فاكهين بما اتاهم ربهم | — | — |
| `durra-dhariyat-clear-warner` | 51:50 | `[[4, 8]]` | اني لكم منه نذير مبين | — | — |
| `durra-dhariyat-clear-warner` | 51:51 | `[[7, 11]]` | اني لكم منه نذير مبين | — | — |
| `durra-tur-repeated-challenges` | 52:40 | `[[1, 7]]` | ام تسالهم اجرا فهم من مغرم مثقلون | — | — |
| `durra-tur-repeated-challenges` | 52:41 | `[[1, 5]]` | ام عندهم الغيب فهم يكتبون | — | — |
| `durra-tur-repeated-challenges` | 52:42 | `[[1, 3]]` | ام يريدون كيدا | `[[1, 3]]` | ام يريدون كيدا |
| `durra-tur-repeated-challenges` | 68:46 | `[[1, 7]]` | ام تسالهم اجرا فهم من مغرم مثقلون | — | — |
| `durra-tur-repeated-challenges` | 68:47 | `[[1, 5]]` | ام عندهم الغيب فهم يكتبون | — | — |
| `durra-tur-repeated-challenges` | 68:48 | `[[1, 3]]` | فاصبر لحكم ربك | `[[1, 3]]` | فاصبر لحكم ربك |
| `durra-najm-following-conjecture` | 53:23 | `[[14, 20]]` | ان يتبعون الا الظن وما تهوى الانفس | `[[18, 20]]` | وما تهوى الانفس |
| `durra-najm-following-conjecture` | 53:28 | `[[6, 16]]` | ان يتبعون الا الظن وان الظن لا يغني من الحق شييا | `[[10, 16]]` | وان الظن لا يغني من الحق شييا |
| `durra-qamar-ad-warning` | 54:18 | `[[3, 6]]` | فكيف كان عذابي ونذر | — | — |
| `durra-qamar-ad-warning` | 54:21 | `[[1, 4]]` | فكيف كان عذابي ونذر | — | — |
| `durra-rahman-balance` | 55:7 | `[[3, 4]]` | ووضع الميزان | — | — |
| `durra-rahman-balance` | 55:8 | `[[1, 4]]` | الا تطغوا في الميزان | — | — |
| `durra-rahman-balance` | 55:9 | `[[4, 6]]` | ولا تخسروا الميزان | — | — |
| `durra-rahman-repeated-favors` | 55:13 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:16 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:18 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:21 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:23 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:25 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:28 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:30 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:32 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:34 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:36 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:38 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:40 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:42 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:45 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:47 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:49 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:51 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:53 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:55 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:57 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:59 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:61 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:63 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:65 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:67 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:69 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:71 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:73 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:75 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-repeated-favors` | 55:77 | `[[1, 4]]` | فباي الاء ربكما تكذبان | — | — |
| `durra-rahman-two-gardens` | 55:46 | `[[1, 5]]` | ولمن خاف مقام ربه جنتان | — | — |
| `durra-rahman-two-gardens` | 55:62 | `[[1, 3]]` | ومن دونهما جنتان | — | — |
| `durra-waqiah-ordered-signs` | 56:58 | `[[1, 3]]` | افرايتم ما تمنون | — | — |
| `durra-waqiah-ordered-signs` | 56:59 | `[[1, 5]]` | اانتم تخلقونه ام نحن الخالقون | — | — |
| `durra-waqiah-ordered-signs` | 56:63 | `[[1, 3]]` | افرايتم ما تحرثون | — | — |
| `durra-waqiah-ordered-signs` | 56:64 | `[[1, 5]]` | اانتم تزرعونه ام نحن الزارعون | — | — |
| `durra-waqiah-ordered-signs` | 56:68 | `[[1, 4]]` | افرايتم الماء الذي تشربون | — | — |
| `durra-waqiah-ordered-signs` | 56:69 | `[[1, 7]]` | اانتم انزلتموه من المزن ام نحن المنزلون | — | — |
| `durra-waqiah-ordered-signs` | 56:71 | `[[1, 4]]` | افرايتم النار التي تورون | — | — |
| `durra-waqiah-ordered-signs` | 56:72 | `[[1, 6]]` | اانتم انشاتم شجرتها ام نحن المنشيون | — | — |
| `durra-waqiah-remember-thank` | 56:62 | `[[5, 6]]` | فلولا تذكرون | `[[6, 6]]` | تذكرون |
| `durra-waqiah-remember-thank` | 56:70 | `[[5, 6]]` | فلولا تشكرون | `[[6, 6]]` | تشكرون |
| `durra-hadid-glorification` | 57:1 | `[[1, 6]]` | سبح لله ما في السماوات والارض | — | — |
| `durra-hadid-glorification` | 59:1 | `[[1, 8]]` | سبح لله ما في السماوات وما في الارض | `[[6, 6]]` | وما |
| `durra-hadid-glorification` | 59:24 | `[[9, 14]]` | يسبح له ما في السماوات والارض | — | — |
| `durra-hadid-glorification` | 61:1 | `[[1, 8]]` | سبح لله ما في السماوات وما في الارض | `[[6, 6]]` | وما |
| `durra-hadid-glorification` | 62:1 | `[[1, 8]]` | يسبح لله ما في السماوات وما في الارض | `[[6, 6]]` | وما |
| `durra-hadid-glorification` | 64:1 | `[[1, 8]]` | يسبح لله ما في السماوات وما في الارض | `[[6, 6]]` | وما |
| `durra-hadid-sovereignty` | 57:2 | `[[1, 6]]` | له ملك السماوات والارض يحيي ويميت | `[[5, 6]]` | يحيي ويميت |
| `durra-hadid-sovereignty` | 57:5 | `[[1, 8]]` | له ملك السماوات والارض والى الله ترجع الامور | `[[5, 8]]` | والى الله ترجع الامور |
| `durra-hadid-dry-stubble` | 39:21 | `[[19, 25]]` | ثم يهيج فتراه مصفرا ثم يجعله حطاما | `[[24, 24]]` | يجعله |
| `durra-hadid-dry-stubble` | 57:20 | `[[19, 25]]` | ثم يهيج فتراه مصفرا ثم يكون حطاما | `[[24, 24]]` | يكون |
| `durra-mujadilah-punishment` | 58:4 | `[[24, 26]]` | وللكافرين عذاب اليم | `[[26, 26]]` | اليم |
| `durra-mujadilah-punishment` | 58:5 | `[[16, 18]]` | وللكافرين عذاب مهين | `[[18, 18]]` | مهين |
| `durra-hashr-opposition` | 4:115 | `[[1, 3]]` | ومن يشاقق الرسول | `[[2, 2]]` | يشاقق |
| `durra-hashr-opposition` | 8:13 | `[[6, 9]]` | ومن يشاقق الله ورسوله | `[[7, 7]]` | يشاقق |
| `durra-hashr-opposition` | 59:4 | `[[6, 8]]` | ومن يشاق الله | `[[7, 7]]` | يشاق |
| `durra-hashr-understanding-reason` | 59:13 | `[[8, 12]]` | ذالك بانهم قوم لا يفقهون | `[[12, 12]]` | يفقهون |
| `durra-hashr-understanding-reason` | 59:14 | `[[19, 23]]` | ذالك بانهم قوم لا يعقلون | `[[23, 23]]` | يعقلون |
| `durra-mumtahanah-example` | 60:4 | `[[1, 9]]` | قد كانت لكم اسوة حسنة في ابراهيم والذين معه | — | — |
| `durra-mumtahanah-example` | 60:6 | `[[1, 6]]` | لقد كان لكم فيهم اسوة حسنة | — | — |
| `durra-saff-invented-lie` | 6:21 | `[[1, 7]]` | ومن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 6:93 | `[[1, 7]]` | ومن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 6:144 | `[[24, 30]]` | فمن اظلم ممن افترى على الله كذبا | `[[30, 30]]` | كذبا |
| `durra-saff-invented-lie` | 7:37 | `[[1, 7]]` | فمن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 10:17 | `[[1, 7]]` | فمن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 11:18 | `[[1, 7]]` | ومن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 29:68 | `[[1, 7]]` | ومن اظلم ممن افترى على الله كذبا | `[[7, 7]]` | كذبا |
| `durra-saff-invented-lie` | 61:7 | `[[1, 7]]` | ومن اظلم ممن افترى على الله الكذب | `[[7, 7]]` | الكذب |
| `durra-munafiqun-understanding-knowledge` | 63:7 | `[[17, 20]]` | ولاكن المنافقين لا يفقهون | `[[20, 20]]` | يفقهون |
| `durra-munafiqun-understanding-knowledge` | 63:8 | `[[14, 17]]` | ولاكن المنافقين لا يعلمون | `[[17, 17]]` | يعلمون |
| `durra-taghabun-repeated-relative` | 64:1 | `[[1, 8]]` | يسبح لله ما في السماوات وما في الارض | `[[6, 6]]` | وما |
| `durra-taghabun-repeated-relative` | 64:4 | `[[1, 10]]` | يعلم ما في السماوات والارض ويعلم ما تسرون وما تعلنون | `[[9, 9]]` | وما |
| `durra-taghabun-remission` | 64:9 | `[[8, 24]]` | ومن يومن بالله ويعمل صالحا يكفر عنه سيياته ويدخله جنات تجري من تحتها الانهار خالدين فيها ابدا | `[[13, 15]]` | يكفر عنه سيياته |
| `durra-taghabun-remission` | 65:11 | `[[16, 29]]` | ومن يومن بالله ويعمل صالحا يدخله جنات تجري من تحتها الانهار خالدين فيها ابدا | — | — |
| `durra-talaq-rewards-of-piety` | 65:2 | `[[25, 30]]` | ومن يتق الله يجعل له مخرجا | `[[28, 30]]` | يجعل له مخرجا |
| `durra-talaq-rewards-of-piety` | 65:3 | `[[1, 5]]` | ويرزقه من حيث لا يحتسب | `[[1, 5]]` | ويرزقه من حيث لا يحتسب |
| `durra-talaq-rewards-of-piety` | 65:4 | `[[21, 28]]` | ومن يتق الله يجعل له من امره يسرا | `[[24, 28]]` | يجعل له من امره يسرا |
| `durra-talaq-rewards-of-piety` | 65:5 | `[[6, 14]]` | ومن يتق الله يكفر عنه سيياته ويعظم له اجرا | `[[9, 14]]` | يكفر عنه سيياته ويعظم له اجرا |
| `durra-mulk-two-threats` | 67:16 | `[[1, 8]]` | اامنتم من في السماء ان يخسف بكم الارض | `[[6, 6]]` | يخسف |
| `durra-mulk-two-threats` | 67:17 | `[[1, 9]]` | ام امنتم من في السماء ان يرسل عليكم حاصبا | `[[9, 9]]` | حاصبا |
| `durra-qalam-tales-of-ancients` | 68:15 | `[[1, 7]]` | اذا تتلى عليه اياتنا قال اساطير الاولين | — | — |
| `durra-qalam-tales-of-ancients` | 83:13 | `[[1, 7]]` | اذا تتلى عليه اياتنا قال اساطير الاولين | — | — |
| `durra-haqqah-believing-remembering` | 69:41 | `[[5, 7]]` | قليلا ما تومنون | `[[7, 7]]` | تومنون |
| `durra-haqqah-believing-remembering` | 69:42 | `[[4, 6]]` | قليلا ما تذكرون | `[[6, 6]]` | تذكرون |
| `durra-maarij-testimonies` | 23:5 | `[[1, 4]]` | والذين هم لفروجهم حافظون | — | — |
| `durra-maarij-testimonies` | 23:6 | `[[1, 10]]` | الا على ازواجهم او ما ملكت ايمانهم فانهم غير ملومين | — | — |
| `durra-maarij-testimonies` | 23:7 | `[[1, 7]]` | فمن ابتغى وراء ذالك فاولايك هم العادون | — | — |
| `durra-maarij-testimonies` | 23:8 | `[[1, 5]]` | والذين هم لاماناتهم وعهدهم راعون | — | — |
| `durra-maarij-testimonies` | 23:9 | `[[1, 5]]` | والذين هم على صلواتهم يحافظون | — | — |
| `durra-maarij-testimonies` | 70:29 | `[[1, 4]]` | والذين هم لفروجهم حافظون | — | — |
| `durra-maarij-testimonies` | 70:30 | `[[1, 10]]` | الا على ازواجهم او ما ملكت ايمانهم فانهم غير ملومين | — | — |
| `durra-maarij-testimonies` | 70:31 | `[[1, 7]]` | فمن ابتغى وراء ذالك فاولايك هم العادون | — | — |
| `durra-maarij-testimonies` | 70:32 | `[[1, 5]]` | والذين هم لاماناتهم وعهدهم راعون | — | — |
| `durra-maarij-testimonies` | 70:33 | `[[1, 4]]` | والذين هم بشهاداتهم قايمون | `[[1, 4]]` | والذين هم بشهاداتهم قايمون |
| `durra-maarij-testimonies` | 70:34 | `[[1, 5]]` | والذين هم على صلاتهم يحافظون | — | — |
| `durra-nuh-increase` | 71:24 | `[[4, 8]]` | ولا تزد الظالمين الا ضلالا | `[[8, 8]]` | ضلالا |
| `durra-nuh-increase` | 71:28 | `[[11, 15]]` | ولا تزد الظالمين الا تبارا | `[[15, 15]]` | تبارا |
| `durra-muddaththir-repeated-estimate` | 74:18 | `[[1, 3]]` | انه فكر وقدر | — | — |
| `durra-muddaththir-repeated-estimate` | 74:19 | `[[1, 3]]` | فقتل كيف قدر | — | — |
| `durra-muddaththir-repeated-estimate` | 74:20 | `[[1, 4]]` | ثم قتل كيف قدر | — | — |
| `durra-muddaththir-choosing-remembrance` | 74:55 | `[[1, 3]]` | فمن شاء ذكره | `[[3, 3]]` | ذكره |
| `durra-muddaththir-choosing-remembrance` | 76:29 | `[[4, 9]]` | فمن شاء اتخذ الى ربه سبيلا | `[[6, 9]]` | اتخذ الى ربه سبيلا |
| `durra-qiyamah-moon-repetition` | 75:8 | `[[1, 2]]` | وخسف القمر | — | — |
| `durra-qiyamah-moon-repetition` | 75:9 | `[[1, 3]]` | وجمع الشمس والقمر | — | — |
| `durra-qiyamah-repeated-warning` | 75:34 | `[[1, 3]]` | اولى لك فاولى | — | — |
| `durra-qiyamah-repeated-warning` | 75:35 | `[[1, 4]]` | ثم اولى لك فاولى | — | — |
| `durra-insan-circulating` | 76:15 | `[[1, 2]]` | ويطاف عليهم | `[[1, 1]]` | ويطاف |
| `durra-insan-circulating` | 76:19 | `[[1, 2]]` | ويطوف عليهم | `[[1, 1]]` | ويطوف |
| `durra-mursalat-repeated-woe` | 77:15 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:19 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:24 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:28 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:34 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:37 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:40 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:45 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:47 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mursalat-repeated-woe` | 77:49 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-naba-repeated-warning` | 78:4 | `[[1, 2]]` | كلا سيعلمون | — | — |
| `durra-naba-repeated-warning` | 78:5 | `[[1, 3]]` | ثم كلا سيعلمون | — | — |
| `durra-naba-recompense` | 78:26 | `[[1, 2]]` | جزاء وفاقا | `[[2, 2]]` | وفاقا |
| `durra-naba-recompense` | 78:36 | `[[1, 5]]` | جزاء من ربك عطاء حسابا | `[[5, 5]]` | حسابا |
| `durra-naziat-overwhelming-cry` | 79:34 | `[[1, 4]]` | فاذا جاءت الطامة الكبرى | `[[3, 4]]` | الطامة الكبرى |
| `durra-naziat-overwhelming-cry` | 80:33 | `[[1, 3]]` | فاذا جاءت الصاخة | `[[3, 3]]` | الصاخة |
| `durra-takwir-seas` | 81:6 | `[[1, 3]]` | واذا البحار سجرت | `[[3, 3]]` | سجرت |
| `durra-takwir-seas` | 82:3 | `[[1, 3]]` | واذا البحار فجرت | `[[3, 3]]` | فجرت |
| `durra-takwir-soul-knows` | 81:14 | `[[1, 4]]` | علمت نفس ما احضرت | `[[4, 4]]` | احضرت |
| `durra-takwir-soul-knows` | 82:5 | `[[1, 5]]` | علمت نفس ما قدمت واخرت | `[[4, 5]]` | قدمت واخرت |
| `durra-mutaffifin-inscribed-book` | 83:9 | `[[1, 2]]` | كتاب مرقوم | — | — |
| `durra-mutaffifin-inscribed-book` | 83:10 | `[[1, 3]]` | ويل يوميذ للمكذبين | `[[1, 3]]` | ويل يوميذ للمكذبين |
| `durra-mutaffifin-inscribed-book` | 83:20 | `[[1, 2]]` | كتاب مرقوم | — | — |
| `durra-mutaffifin-inscribed-book` | 83:21 | `[[1, 2]]` | يشهده المقربون | `[[1, 2]]` | يشهده المقربون |
| `durra-mutaffifin-woe-comparison` | 77:15 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:19 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:24 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:28 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:34 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:37 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:40 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:45 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:47 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 77:49 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-mutaffifin-woe-comparison` | 83:10 | `[[1, 3]]` | ويل يوميذ للمكذبين | — | — |
| `durra-inshiqaq-obedience` | 84:2 | `[[1, 3]]` | واذنت لربها وحقت | — | — |
| `durra-inshiqaq-obedience` | 84:5 | `[[1, 3]]` | واذنت لربها وحقت | — | — |
| `durra-inshiqaq-denial` | 84:22 | `[[1, 4]]` | بل الذين كفروا يكذبون | `[[4, 4]]` | يكذبون |
| `durra-inshiqaq-denial` | 85:19 | `[[1, 5]]` | بل الذين كفروا في تكذيب | `[[4, 5]]` | في تكذيب |
| `durra-balad-this-city` | 90:1 | `[[3, 4]]` | بهاذا البلد | — | — |
| `durra-balad-this-city` | 90:2 | `[[3, 4]]` | بهاذا البلد | — | — |
| `durra-balad-human-creation` | 90:4 | `[[1, 5]]` | لقد خلقنا الانسان في كبد | `[[4, 5]]` | في كبد |
| `durra-balad-human-creation` | 95:4 | `[[1, 6]]` | لقد خلقنا الانسان في احسن تقويم | `[[4, 6]]` | في احسن تقويم |
| `durra-sharh-ease` | 94:5 | `[[1, 4]]` | فان مع العسر يسرا | — | — |
| `durra-sharh-ease` | 94:6 | `[[1, 4]]` | ان مع العسر يسرا | — | — |
| `durra-alaq-created` | 96:1 | `[[5, 5]]` | خلق | — | — |
| `durra-alaq-created` | 96:2 | `[[1, 1]]` | خلق | — | — |
| `durra-takathur-repeated-warning` | 102:3 | `[[1, 3]]` | كلا سوف تعلمون | — | — |
| `durra-takathur-repeated-warning` | 102:4 | `[[1, 4]]` | ثم كلا سوف تعلمون | — | — |
| `durra-kafirun-worship` | 109:2 | `[[1, 4]]` | لا اعبد ما تعبدون | — | — |
| `durra-kafirun-worship` | 109:3 | `[[1, 5]]` | ولا انتم عابدون ما اعبد | — | — |
| `durra-kafirun-worship` | 109:4 | `[[1, 5]]` | ولا انا عابد ما عبدتم | — | — |
| `durra-kafirun-worship` | 109:5 | `[[1, 5]]` | ولا انتم عابدون ما اعبد | — | — |
| `durra-nas-repeated-people` | 114:1 | `[[4, 4]]` | الناس | — | — |
| `durra-nas-repeated-people` | 114:2 | `[[2, 2]]` | الناس | — | — |
| `durra-nas-repeated-people` | 114:3 | `[[2, 2]]` | الناس | — | — |
| `durra-nas-repeated-people` | 114:5 | `[[5, 5]]` | الناس | — | — |
| `durra-nas-repeated-people` | 114:6 | `[[3, 3]]` | والناس | — | — |

## Independent check

Independently read Shamela page IDs 1175–1361, checked every explicit question and follow-up against the final entries, decoded every member range and diff with `tools.dataset.read_words`, and checked every locator's first and last printed page against the local Shamela metadata. The accepted Baqarah entries and R186–R187 were used as the inclusion and highlighting standard. All locators resolve to volume 1 and the stated printed pages, all final entries are stored under their lowest member surah, and `git diff --exit-code -- .` confirms no tracked pre-change file was modified. The 40 untracked dataset files contain additions only.

### Per-entry result

| Entry | Independent result |
| --- | --- |
| `durra-fath-knowing-mighty` | OK |
| `durra-fath-who-controls` | OK |
| `durra-fath-aware-seeing` | OK |
| `durra-qaf-companion-said` | OK |
| `durra-qaf-sunset` | OK |
| `durra-dhariyat-gardens` | OK |
| `durra-dhariyat-clear-warner` | OK |
| `durra-tur-repeated-challenges` | OK |
| `durra-najm-following-conjecture` | OK |
| `durra-qamar-ad-warning` | OK |
| `durra-rahman-balance` | OK |
| `durra-rahman-repeated-favors` | OK |
| `durra-rahman-two-gardens` | OK |
| `durra-waqiah-ordered-signs` | OK |
| `durra-waqiah-remember-thank` | OK |
| `durra-hadid-glorification` | CHANGED — removed 59:24. The author cites it on p. 1252 / page ID 1237 only as evidence for the explanation; it is not one of the surah openings posed for comparison. The removed range decoded as `يسبح له ما في السماوات والارض`. |
| `durra-hadid-sovereignty` | OK |
| `durra-hadid-dry-stubble` | OK |
| `durra-mujadilah-punishment` | OK |
| `durra-hashr-opposition` | OK |
| `durra-hashr-understanding-reason` | OK |
| `durra-mumtahanah-example` | OK |
| `durra-saff-invented-lie` | OK |
| `durra-munafiqun-understanding-knowledge` | OK |
| `durra-taghabun-repeated-relative` | OK |
| `durra-taghabun-remission` | OK |
| `durra-talaq-rewards-of-piety` | OK |
| `durra-mulk-two-threats` | OK |
| `durra-qalam-tales-of-ancients` | CHANGED — converted the pair to a family and added the continuations the question explicitly contrasts: 68:16 `[[1,3]]` = `سنسمه على الخرطوم`; 83:15 `[[1,6]]` = `كلا انهم عن ربهم يوميذ لمحجوبون`; 83:16 `[[1,4]]` = `ثم انهم لصالو الجحيم`. Each added range is also the diff, evidenced on pp. 1292–1293 / page IDs 1277–1278. The intervening 83:14 explains the cause and is not named as one of the contrasted punishments. |
| `durra-haqqah-believing-remembering` | OK |
| `durra-maarij-testimonies` | OK |
| `durra-nuh-increase` | OK |
| `durra-muddaththir-repeated-estimate` | OK |
| `durra-muddaththir-choosing-remembrance` | OK |
| `durra-qiyamah-moon-repetition` | OK |
| `durra-qiyamah-repeated-warning` | OK |
| `durra-insan-circulating` | OK |
| `durra-mursalat-repeated-woe` | OK |
| `durra-naba-repeated-warning` | OK |
| `durra-naba-recompense` | OK |
| `durra-naziat-overwhelming-cry` | OK |
| `durra-takwir-seas` | OK |
| `durra-takwir-soul-knows` | OK |
| `durra-mutaffifin-inscribed-book` | OK |
| `durra-mutaffifin-woe-comparison` | OK |
| `durra-inshiqaq-obedience` | OK |
| `durra-inshiqaq-denial` | OK |
| `durra-balad-this-city` | OK |
| `durra-balad-human-creation` | OK |
| `durra-sharh-ease` | OK |
| `durra-alaq-created` | OK |
| `durra-takathur-repeated-warning` | OK |
| `durra-kafirun-worship` | OK |
| `durra-nas-repeated-people` | OK |

### Missed discussions and final counts

- No eligible مسألة was missed. The independent scan found the same 52 principal discussions and seven explicit follow-up questions. The three excluded follow-ups are genuinely single-place/theological explanations, and the two consolidated follow-ups belong to their existing groups. The backward references and chapters declaring no new question do not produce another entry.
- Final additions: 54 verified entries and 199 member records in 40 new files. Thirty-three entries have diffs, across 75 member records.
- Final repository total: 86 verified entries and 288 member records; no candidates. All 32 pre-existing entries and their 89 members remain unchanged.
- `~/.local/bin/uv run -q --no-project --with jsonschema python tools/dataset.py validate --words ~/Documents/Quran/assets-src/qul-v4/words/imlaei-simple.db`: `Validated 86 entries against private word table`.
- `~/.local/bin/uv run -q --no-project --with pytest --with jsonschema python -m pytest -q tests/`: `28 passed in 5.53s`. Because the real-data test resolves `ROOT.parent/Quran/...`, the exact command was run with a temporary parent-level `Quran` symlink to the supplied private asset tree; the symlink was removed immediately afterward.
- No build, publication, commit, or push was performed.
