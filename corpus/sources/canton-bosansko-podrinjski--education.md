# Sources: Bosansko-podrinjski kanton Goražde: education standards

Part of `corpus/sources/canton-bosansko-podrinjski.md`, which names the other parts and holds the records of the education laws (MH-184, MH-759).

## BPK Goražde: pedagogical standards for four levels of education (MH-3010)

Tier 2, Education. Recipe: `scripts/corpus/bpk_standards.py` (URLs, dates and SHA-256 of the issues read in `ISSUES`); edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-pedagoski-standardi-i-normativi-za-….json`. Searched on 2026-12-29.

| Act | Gazette (item) | Status |
|---|---|---|
| Pedagoški standardi i normativi za predškolski odgoj i obrazovanje | 9/10 (570), 12/14 (647), 4/18 (254), 1/22 (65) | **Ingested**, three amending acts applied (69 edits); 31 titled parts and a closing part |
| Pedagoški standardi i normativi za osnovni odgoj i obrazovanje | 10/23 (840), 7/24 (891), 7/25 (746), 10/25 (1100), 13/25 (correction; 1368), 9/26 (821), 10/26 (correction) | **Ingested**, all applied (11 edits); 75 articles. Prilog broj 1 not transcribed (below) |
| Pedagoški standardi i normativi za srednje obrazovanje i odgoj | 10/23 (839), 7/25 (747), 10/25 (1101), 4/26 (346), 14/26 (1339) | **Ingested**, all applied (8 edits); 36 entries |
| Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja | 13/26 (1238; Government) | **Ingested**, as published; 51 articles |
| The same decision, earlier | 12/14 (629) | Not ingested: ended by 13/26 čl. 50 |
| Earlier standards: preschool 12/01; primary 13/16, 4/20, 7/21, 8/21, 7/22, 9/22; secondary 11/17, 12/18, 4/20, 7/21, 8/21, 7/22, 8/22, 6/23 | cited in the closing articles | Not ingested: ended by the acts above |

The preschool, primary and secondary standards are the cantonal Ministry's (the minister signs), not the Government's as the
MH-759 record said; only the higher education decision is the Government's.

- **Completeness.** All 257 issues of the Government's archive from 2009 to 15/26 were read as text and searched for titles naming
  standards or normatives of the four levels. The amending acts themselves cite the chain before them, and the citations agree with
  the lists above (9/26, 14/26; for preschool 10/26). 4/16 and 7/16 are mostly scans; nothing cites either for these standards.
  The correction in 10/26 was not in the inventory's list.
- **Unavailable as text: Prilog broj 1** of the primary standards (10/23, gazette pp. 2176–2193, čl. 50 and 73): 18 pages of
  pictures. Readable by eye; to be transcribed in MH-3185.
- **Tables.** Most of the text is ruled tables. The recipe reads the ruling lines of the page (`read_pages`) and gives one row
  per line. The table of 14/26 is a picture and was transcribed from the page.
- **Scripts.** 7/24, 7/25, 10/25, 13/25 and 9/26 print these acts in Cyrillic only; their words stand in Cyrillic in the Latin base.
- **No article numbers.** The preschool standards have titled parts only; `čl. I` to `čl. XXXI` are our numbers. The secondary
  standards print no čl. 22 and 23 and have two blocks of text under a division title only (`čl. XI`, `čl. XIII`).
- How each unclear amending instruction was applied is in the acts' `meta.json` notes.

Norms: MH-3182 (primary), MH-3183 (secondary, higher), MH-3184 (preschool).
