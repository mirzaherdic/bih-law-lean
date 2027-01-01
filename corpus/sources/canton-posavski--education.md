# Sources: Županija Posavska: education laws and bylaws to ingest

Part of `corpus/sources/canton-posavski.md`, which names the other parts and holds the records of the education laws ingested by MH-157 and MH-528.

## Županija Posavska: education inspection, recognition, textbooks, research (MH-3197)

Recipe: `scripts/corpus/zp_education_other.py` (edits in `scripts/corpus/amendments/canton-posavski-*.json`, notes in `zp_education_other_notes.py`). Whole issues from the Government's Proton Drive share of the gazette; file names and SHA-256 in each `meta.json`, `source_files`. Read 2027-01-01.

| Act | Base | Amendments applied | Status |
|---|---|---|---|
| Zakon o prosvjetnoj inspekciji | 5/01 (from p. 133; Word file; in force 14. 6. 2001) | none | **Ingested**, 39 articles |
| Zakon o priznavanju inozemnih obrazovnih kvalifikacija | 8/17 (from p. 697; in force 12. 10. 2017) | none | **Ingested**, 40 articles |
| Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Posavskoj | 1/10 (from p. 29; in force 26. 2. 2010) | 7/24 (pp. 348–349; in force 1. 6. 2024) | **Ingested**, 33 articles, 22 edits |
| Zakon o znanstvenoistraživačkoj djelatnosti | 17/25 (from p. 1045; in force 28. 12. 2025) | none | **Ingested**, 40 articles |
| Udžbenički standard (the Ministry) | 9/24 (from p. 472; in force 11. 7. 2024) | 7/25, 3/26 (p. 155), both on čl. 11 st. 1 | **Ingested**, 16 articles, 2 edits |
| Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava | 7/98, 2/08 | – | Not ingested: ended by 8/17 čl. 35 |

- **Amendment check**: the yearly registers in the share (1998–2010, 2015, 2018–2025) and the text of 18/25, 19/25 and 1/26 to 15/26 searched for the titles; for 2011–2014, 2016 and 2017 the search of every issue in MH-3011 is relied on. Nothing else found. Two decisions of 2026 (9/26, 10/26) cite the textbook law as '11/10, 7/24', a misprint of 1/10.
- **Not compared**: page images; the text rests on the PDFs' text layer and the Word file.
- **Rulebooks the research law orders** (čl. 20 st. 8, 31 st. 1, 39): not in the issues to 15/26 under its title; the term is two years from 28. 12. 2025.
- **Norms**: MH-3525.
- **Not read**: the general Zakon o inspekcijama 9/13 and the bylaws in the survey below.

## Županija Posavska: rulebooks on school staff (MH-3198)

Read on 2027-01-01 from the whole issues in the Government's Proton share (`corpus/SOURCES.md`); files and SHA-256 in `scripts/corpus/zp_school_staff_acts.py`, recipe `scripts/corpus/zp_school_staff.py`. Issues to 3/07 are Word files, later ones PDFs with a text layer.

| Act | Issues | Articles |
|---|---|---|
| Qualifications, primary schools | 18/22 (pročišćeni tekst), 10/23, 5/24, 12/24, 14/24, 16/24, 4/25, 9/25, 10/26 | 14 |
| Qualifications, secondary schools | 19/22 (pročišćeni tekst), 9/23, 11/24, 9/25, 10/26 | 21 |
| Assessment and promotion | 16/22, 4/24, 1/26 | 30 |
| Internship and professional exam | 2/05, 3/07, 2/10, 6/16, 7/17, 3/23 | 47 |
| Norm of direct work, secondary schools | 7/99, 2/06 | 21 |
| Pedagogical supervision | 5/99 | 16 |

- **Amendment check**: the yearly registers in the share (1998–2010, 2015, 2018–2025) and the text of every issue from 1/22 to 15/26 searched for the titles; for 2011–2014, 2016 and 2017 the search of every issue in MH-3011 is relied on. Found beyond the issue's list: 14/24 (p. 924), a correction of 12/24.
- **In force before publication**: 16/22, 4/24, 1/26, 3/07, 6/16, 7/17, 3/23 and, for the qualifications, 10/23, 5/24, 12/24, 16/24, 4/25, both of 9/25 and both of 10/26 give the day of adoption as the day of entry into force.
- **Stale references**: 4/24 deletes čl. 8 and 9 of the assessment rulebook and renumbers the rest, but leaves the references inside the text at the old numbers (the `meta.json` note gives the table). The linter finds one of them (LINT-00631); the others point at articles that exist, so only reading shows them.
- **Left out**: the scoring lists of the assessment rulebook (Prilog 1 to 6 of 4/24; Prilog 1 and 2 of 1/26), about 40 pages: MH-3558. The blank forms SI-1 to SI-7 and SI-1a of the exam rulebook.
- **Seen and not ingested**: the older rulebooks on assessment and on primary school qualifications in 5/99, both replaced by later ones.
- **Not compared**: page images. **Not looked into**: whether Zavod za školstvo, which 5/99 charges with the supervision, still exists.
- **Norms**: MH-3557.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus** and may not be cited until ingested, except the four education laws and the textbook standard, ingested by MH-3197, and the rulebooks on school staff, ingested by MH-3198 (sections above).

**Basis.** The text of every issue of Narodne novine Županije Posavske from 1996 to 14/26 in the Government's Proton share (414 texts; how to fetch them: `corpus/SOURCES.md`), searched for law titles and for the enacting clauses of education bylaws. All acts below have a text layer or are Word files.

| Subject | Act | Gazette (file) | State |
|---|---|---|---|
| Inspection | Zakon o prosvjetnoj inspekciji | 5/01, p. 133 (`2000-2009/2001/Broj 5-01.DOC`) | **Exists**; still the legal basis of bylaws of 2018 and 2022; no amendment or repeal found |
| Inspection, general | Zakon o inspekcijama Županije Posavske | 9/13, p. 581 (`Narodne Novine NN Broj 9-13.pdf`) | in force as far as found; does not name 5/01 among the acts it ends |
| Recognition | Zakon o priznavanju inozemnih obrazovnih kvalifikacija | 8/17 (`2017/Narodne novine ŽP broj 8_.pdf`) | **Exists**; čl. 35 repeals 7/98, 2/08; no amendment found |
| Textbooks | Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole | 1/10, p. 29 (`Godina 15 NN ŽP 1-10.pdf`), 7/24, p. 348 | **Exists**; later decisions misprint 1/10 as '11/10' |
| Research | Zakon o znanstvenoistraživačkoj djelatnosti | 17/25 (`2025/Narodne novine ŽP br. 17.pdf`) | **Exists** |
| Student and pupil standard | none | – | no title in any issue |

Main bylaws in the latest state found:

- **Staff**: qualifications of secondary teachers 19/22 – pročišćeni tekst, 9/23, 11/24, 9/25, 10/26; of primary teachers 18/22 – pročišćeni tekst, 10/23, 5/24, 12/24, 16/24, 4/25, 9/25, 10/26; assessment and promotion 16/22, 4/24, 1/26; internship and professional exam 2/05, 3/07, 2/10, 6/16, 7/17, 3/23. **In the corpus** (MH-3198).
- **Pupils**: monitoring and assessment 5/99, 4/20, 7/26; modular programmes 18/23; matura and final exam 2/25, 2/26; enrolment in primary school 18/22; gifted pupils 1/26 (secondary), 5/99 (primary); pupils with difficulties 4/98, 8/17; protection from violence 1/25; from discrimination 8/25; extended stay 11/23; art schooling 7/23.
- **Textbooks**: Udžbenički standard 9/24, 7/25, 3/26.
- **Schools**: pedagogical documentation, primary and secondary 5/22, amended 7/23 (primary), 6/23, 5/25, 2/26 (secondary); space and equipment, primary 1/06, secondary 9/08; norm of direct work 7/99, 2/06; pedagogical supervision 5/99 (the last two in the corpus, MH-3198).
- **Preschool**: documentation 4/15, 6/15; register 12/21. **Adult education**: 6/21 (three), 7/21 (two), 11/21, 12/21. **Inspection**: inspector's identity card 19/22; register form 7/01, 4/18, 3/22.
- Not found: preschool pedagogical standards, a rulebook on the competition for school posts, a rulebook on workers' discipline. The search was for enacting clauses, so an act printed without one could be missed.
