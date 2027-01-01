# Sources: Bosansko-podrinjski kanton Goražde: education

Part of `corpus/sources/canton-bosansko-podrinjski.md`, which names the other parts and holds the records of the education laws (MH-184, MH-759).

## BPK Goražde: pedagogical standards for four levels of education (MH-3010)

Tier 2, Education. Recipe: `scripts/corpus/bpk_standards.py` (URLs, dates and SHA-256 of the issues read in `ISSUES`); edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-pedagoski-standardi-i-normativi-za-….json`. Searched on 2026-12-29.

| Act | Gazette (item) | Status |
|---|---|---|
| Pedagoški standardi i normativi za predškolski odgoj i obrazovanje | 9/10 (570), 12/14 (647), 4/18 (254), 1/22 (65) | **Ingested**, three amending acts applied (69 edits); 31 titled parts and a closing part |
| Pedagoški standardi i normativi za osnovni odgoj i obrazovanje | 10/23 (840), 7/24 (891), 7/25 (746), 10/25 (1100), 13/25 (correction; 1368), 9/26 (821), 10/26 (correction) | **Ingested**, all applied (11 edits); 75 articles and Prilog 1 (transcribed from pictures, MH-3185, below) |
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
- **Prilog broj 1** of the primary standards (10/23, gazette pp. 2176–2193, PDF pp. 156–173; čl. 50 and 73) is 18 pictures without
  a text layer. Transcribed in MH-3185 (next section).
- **Tables.** Most of the text is ruled tables. The recipe reads the ruling lines of the page (`read_pages`) and gives one row
  per line. The table of 14/26 is a picture and was transcribed from the page.
- **Scripts.** 7/24, 7/25, 10/25, 13/25 and 9/26 print these acts in Cyrillic only; their words stand in Cyrillic in the Latin base.
- **No article numbers.** The preschool standards have titled parts only; `čl. I` to `čl. XXXI` are our numbers. The secondary
  standards print no čl. 22 and 23 and have two blocks of text under a division title only (`čl. XI`, `čl. XIII`).
- How each unclear amending instruction was applied is in the acts' `meta.json` notes.

Norms: MH-3182 (primary), MH-3183 (secondary, higher), MH-3184 (preschool).

## BPK Goražde: Prilog broj 1 of the primary education standards (MH-3185)

Source: `https://bpkg.gov.ba/media/images/2011/07/Broj-10.pdf` (SHA-256 as in `ISSUES`), PDF pages 156–173, one picture of about
535 x 800 pixels each. Transcription: `scripts/corpus/transcribed/canton-bosansko-podrinjski-pedagoski-standardi-osnovni-10-23-prilog-1.txt`;
`bpk_standards.py` (`annex`) makes it the entry `Prilog 1`. The site answers 406 to a bare `Mozilla/5.0` user agent.

- **Content.** 21 tables in three parts: I. Razredna nastava (5), II. Predmetna nastava (13), III. Specijalna nastava (hearing,
  sight, developmental difficulties, with the speech therapy, music therapy and psychomotor cabinets and the day stay). Columns: number,
  aid, unit, minimum, optimum (part III: maximum).
- **Second check**, by program from the pictures: the ruled lines give the cells; on each page
  the number of rows and the filled and empty cells agree with the transcription (apart from merged cells). Equal pictures of a number
  or unit always have the same transcription (3,866 cells). The printed width of the text in the second column was compared with the width of
  the transcribed letters (1,042 cells of one line, 79 of several): every difference comes from a larger font, bold type, double spaces or the small square.
  This does not show two letters of the same width taken for each other (č and ć); rare words were read again.
- **Unreadable**: one mark in the unit column (Geografija, Štampani materijal, row 15). Misprints kept: the act's `meta.json` notes.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus** and may not be cited until ingested.

**Basis.** The text of the gazette's issues 2009 to 15/26 (address: `corpus/SOURCES.md`), searched for law titles and enacting clauses; for 1997 to 2004 only a few scanned issues a year are online, so laws of those years are known only from later citations. Pedagogical standards: ingested in MH-3010 (above).

| Subject | Act | Gazette | State |
|---|---|---|---|
| Recognition | Zakon o priznavanju inostranih (inozemnih) visokoškolskih obrazovnih kvalifikacija | 4/21, item 280, p. 721 (`novine-4-21.pdf`) | **Exists**, readable; no amendment found |
| Inspection, education | Zakon o inspekciji za obrazovanje | 17/99 | **Unavailable**: named as legal basis in 5/21 (inspector's identity card); the issue is neither among the gazette's PDFs nor in the site's scans for 1997 to 2004 |
| Inspection, general | Zakon o inspekcijama u Bosansko-podrinjskom kantonu Goražde | 13/15 (item 688, p. 2143), 5/22, 1/25 | in force |
| Research | none | – | no title in any issue from 2009 |
| Textbooks | none | – | no title in any issue from 2009 |
| Pupils' and students' cooperatives | planned only | – | in the Assembly's programmes of 2012 and 2021, never printed |

Main bylaws in the latest state found:

- **Staff**: assessment and titles 15/11, 4/15, 2/17, 10/23, 6/25; professional exam 10/16; workers' discipline in secondary schools 8/24; directors 2/17; supervision 2/17, 3/24; engaging teachers 2/14; code of ethics 10/16.
- **Pupils**: assessment, primary 10/16, secondary 5/21, 2/25; matura and final exam 5/21, 7/25; admission to secondary schools 6/25; part-time pupils 10/23, 10/25; discrimination 6/22; documentation, primary and secondary 8/24, 12/24, 7/25, 8/25, 11/25, 8/26.
- **Adult education**: 1/16 (four), 4/18, 1/20, 3/21, 5/26, 8/26. **Fifth degree**: 11/19, 3/21.
- **Higher education**: accreditation, licensing of institutions and of programmes, public documents, register, matičari 12/26 (accreditation before: 5/25); standards: MH-3010 (above).
