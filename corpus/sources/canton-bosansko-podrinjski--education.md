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

## BPK Goražde: rulebooks on adult education, the fifth degree and higher education (MH-3208)

Tier 2, Education. Recipe: `scripts/corpus/bpk_education_bylaws.py` with `bpk_education_bylaws_acts.py` (URLs, dates and SHA-256 of the
issues in `ISSUES`; items, pages and notes per act); edit lists `scripts/corpus/amendments/canton-bosansko-podrinjski-pravilnik-o-….json`.
All are the cantonal Ministry's. Searched on 2027-01-01.

| Act | Gazette (item) | Ended by it |
|---|---|---|
| Employers for practical work, check and register | 1/16 (101) | – |
| Training of adults for urgent needs of the labour market | 1/16 (102) | – |
| Approval of programmes of adult education | 1/20 (81) | 1/16, 4/18 |
| Register of organisers of adult education | 1/20 (82) | 1/16, 4/18 |
| Standards for programmes of adult education | 1/20 (84) | 4/18, before it 1/16 |
| Andragogic documentation and records | 4/24 (528) | 11/23 (961), before it 1/20 (86), 1/16 |
| Public documents in adult education | 3/21 (272), 4/24 (527) | 1/16 |
| Primary education of adults | 5/26 (542), 8/26 (779) | none named |
| Fifth degree | 11/19 (478), 3/21 (274) | none named |
| Accreditation of higher education institutions and programmes | 12/26 (1208) | 5/25, before it 4/20, 1/24 |
| Registers of students and of diplomas | 12/26 (1209) | 9/22 |
| Public documents of higher education institutions | 12/26 (1210) | 9/22 |
| Register of higher education institutions | 12/26 (1211) | 11/24 |
| Commission of matičari | 12/26 (1212) | none named |
| Licensing of institutions; of study programmes | 12/26 (1213; 1214) | none named |

- **Two acts missing from the MH-3011 list**: 4/24 replaced the documentation rulebook (1/20 is not in force) and amended the one on public
  documents. The rulebooks of 1/20, 11/23 and earlier that the table names as ended are not ingested.
- **Completeness.** Issues of 2015 to 16/26 on bpkg.gov.ba: 51 read whole, 103 by their contents pages (4/16 and 7/16 are mostly scans and
  could not be searched). No act ending the two rulebooks of 1/16 was found.
- **Not ingested.** The forms, pictures without a text layer: 1/20 (PDF pages 89–94), 3/21 (130–138), 4/24 (260–307), 12/26 (231–251,
  256–269, 274–280, 294); the forms of the fifth degree rulebook are not printed in 11/19. Curricula: project management (1/20, 83),
  andragogic training (11/19, 480 and 481), primary education of adults (introduced by 5/26, 541; text only on the Pedagoški zavod's site).
- **Check.** All letters and digits of each act as published agree with the page lines before any joining; each act was read whole.

Norms: MH-3577 (organisers, programmes, primary education), MH-3578 (records, public documents, fifth degree), MH-3579 (higher education).

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus** and may not be cited until ingested, except those ingested since (MH-3207, next section).

**Basis.** The text of the gazette's issues 2009 to 15/26 (address: `corpus/SOURCES.md`), searched for law titles and enacting clauses; for 1997 to 2004 only a few scanned issues a year are online, so laws of those years are known only from later citations. Pedagogical standards: ingested in MH-3010 (above).

| Subject | Act | Gazette | State |
|---|---|---|---|
| Recognition | Zakon o priznavanju inostranih (inozemnih) visokoškolskih obrazovnih kvalifikacija | 4/21, item 280, p. 721 (`novine-4-21.pdf`) | **Ingested** (MH-3207) |
| Inspection, education | Zakon o inspekciji za obrazovanje | 17/99 | **Unavailable**: named as legal basis in 5/21 (inspector's identity card); the issue is neither among the gazette's PDFs nor in the site's scans for 1997 to 2004 |
| Inspection, general | Zakon o inspekcijama u Bosansko-podrinjskom kantonu Goražde | 13/15 (item 688, p. 2143), 5/22, 5/23 (1/25 is a judgment that quotes the law) | in force; ingested (MH-3211) |
| Research | none | – | no title in any issue from 2009 |
| Textbooks | none | – | no title in any issue from 2009 |
| Pupils' and students' cooperatives | planned only | – | in the Assembly's programmes of 2012 and 2021, never printed |

Main bylaws in the latest state found:

- **Staff**: ingested in MH-3207 (next section): assessment and titles, professional exam, workers' discipline, supervision. Not: engaging teachers 2/14; code of ethics 10/16.
- **Pupils**: ingested in MH-3207: assessment, matura and final exam, admission, part-time pupils, school records. Not: discrimination 6/22.
- **Adult education, fifth degree, higher education**: ingested in MH-3208 (above); higher education standards in MH-3010.

## Recognition law and rulebooks on school staff, pupils and records (MH-3207)

Read on 2027-01-01 from the whole issues on the Government's page. Recipe: `scripts/corpus/bpk_school_rulebooks.py` (addresses, dates and
SHA-256 in `bpk_school_rulebooks_acts.py`, notes in `bpk_school_rulebooks_notes.py`); edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json`. 13 acts, 459 articles. Norms: MH-3573 to MH-3576.

| Subject | In `corpus/` (articles) | Applied |
|---|---|---|
| Recognition of foreign higher education qualifications (law) | 4/21 (25) | – |
| Assessment and titles of staff | 2/17 (25) | 10/23, 6/25 |
| General supervision; pedagogical supervision | 2/17 (10; 11) | –; 3/24 |
| Professional exam | 10/16 (18) | – |
| Workers' discipline, secondary schools | 8/24 (29) | – |
| Assessment of pupils: primary; secondary | 10/16 (45); 5/21 (49) | –; 2/25 |
| Matura and final exam | 5/21 (59) | correction 12/21, 7/25 |
| Admission to secondary schools | 6/25 (21) | – |
| Part-time pupils | 10/23 (46) | 10/25 |
| School records: primary; secondary | 8/24 (63; 58) | 12/24, 8/25, 8/26; 12/24, 4/25, 7/25, 11/25 |

- **Replaced, not ingested.** Assessment and titles 15/11, 4/15: repealed by 2/17 čl. 24. The rulebook on choosing directors of primary
  schools and the criteria for it, 2/17 (items 104, 105): the law 8/23 (item 587) čl. 10 ended both when it began to apply (school year
  2023/24); the director is now appointed under čl. 90 of the primary education law. No rulebook after them was found.
- **Missed by the survey (MH-3011)**: 4/25 (item 402) also amends the rulebook on secondary school records; 12/21
  (p. 2712, among the corrections, no item number) corrects the matura rulebook.
- **Amendments.** The text of the 151 issues of 2016 to 16/26 on the page was searched in both scripts for acts and corrections that
  name these acts; nothing else amends them. 4/16 and 7/16 are scans and were not read; the act's issue and every later one were.
- **Seen, not ingested.** The minister's decision on the fee for the professional exam, 10/17 (item 817): 180 KM, 90 KM for a repeat.
- **Forms** (PZ, OŠ, OMŠ, SŠ) stand after the signatures as pictures without a text layer and are not ingested.
- **Scripts.** 5/21, 4/25, 7/25 and 10/25 print these acts in Cyrillic, 2/25 in Latin: an amendment's words keep the script of its act.
- **Numbers the gazette misprints** (an article or paragraph number left out, a paragraph that begins inside a word, a new st. (3)
  numbered '(7)') are in the acts' `meta.json` notes.
