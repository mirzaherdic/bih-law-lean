# Sources: Zeničko-dobojski kanton: education laws and bylaws to ingest

Part of `corpus/sources/canton-zenicko-dobojski.md`, which names the other parts and holds the records of the education laws already ingested.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus**, unless the entry says so, and may not be cited until ingested.

**Basis.** The gazette's yearly registers 2007 to 2025 and the text of the issues 2013 to 29/26 (address: `corpus/SOURCES.md`), searched for law titles and enacting clauses. zdk.ba, downloads: 'zakoni' (10 laws) holds only acts already in the corpus or outside this survey, 'pravilnici' five culture rulebooks. Issues before 2007 were not searched beyond the few held in text, so an older law that no later act cites would be missed.

| Subject | Act | Gazette | State |
|---|---|---|---|
| Inspection, general | Zakon o inspekcijama Zeničko-dobojskog kantona | 6/11 (p. 433), 15/21 (p. 1331), 18/24 (p. 1579), 10/25 (p. 1595) | in force; 'inspekcija za obrazovanje i nauku' works under it |
| Inspection, education | no cantonal law found | – | a decision printed in 11/25 cites čl. 10 of a 'Zakon o inspekciji za obrazovanje' without a gazette; no register from 2007 names one |
| Textbooks | none | – | no title in the registers or issues |

Main bylaws in the latest state found (issue texts `slzdk-NN-YYYY-bs`, all with a text layer):

- **Standards**: primary and secondary schools 18/24 (pp. 1643, 1664), 22/24 (pp. 2096, 2097), secondary also 22/26.
- **Staff**: criteria for scoring candidates 8/25 (older 1/18, 10/22); workers' discipline 3/20; professional exam 7/24 (older 3/20); assessment and titles, primary and secondary 20/24; supervision, primary and secondary 20/24; directors, two rulebooks 10/21.
- **Pupils**: in the corpus (MH-3205, below), except the medresa: enrolment and matura 9/18, matura 11/20.
- **Preschool**: 8/11. **Adult education**: 5/16 (six), 1/16 (standards), 2/20. **Higher education**: accreditation 4/12, 13/13; new programmes 10/19; titles 4/18; documents 10/11; third-cycle registers 9/15. These rest on earlier laws than those in force (12/26 for preschool, 12/22 for higher education).

## Pupils and recognition of foreign certificates: 19 rulebooks (MH-3205)

Ingested on 2027-01-01. **Recipe**: `scripts/corpus/zdk_pupil_bylaws.py` (acts, issues with SHA-256 and notes in `zdk_pupil_bylaws_acts.py`), from the whole issues on zdk.ba (Bosnian edition, text layer). Basis, entry into force and misprints kept: each act's `meta.json`. Norms: MH-3566 to MH-3570.

| Subject | In corpus | Left out |
|---|---|---|
| Discipline | 14/26, primary (item 620) and secondary (item 621) | forms ODM-1, ODM-2 |
| Enrolment | primary 3/19 (item 72, issued by the Pedagoški zavod); secondary 7/26 (item 331) | form OPSD 1; medresa 9/18 |
| Matura | gymnasium 11/26 (item 464); modular 9/20 (item 207) | medresa 9/18 and 11/20 (11/20 repeals the matura rulebook of 9/18) |
| Assessment, modular | 6/17 (item 188) | – |
| Inclusion | 10/18, primary (item 249) and secondary (item 250) | forms PIS, IOP, OUP1, OUP2 |
| Documentation | primary 11/18 (item 290); secondary 5/19 (item 105) with 15/19 (item 336) and 15/20 (item 376) applied | the forms, several hundred pages |
| Excursions and activities | 16/26, primary (item 691) and secondary (item 692) | – |
| Practical work | holiday practice 3/19 (item 57); practical teaching outside the school 3/19 (item 58); verification of employers for adult learners 18/19 (item 390) | forms OBFP1 to 5, 1 to 3, model contracts |
| Recognition | primary 5/21 (item 59), secondary 5/21 (item 60), higher education 7/19 (item 153) | forms OŠN/E, SŠN/E |

**Superseded.** The practical work rulebook of 5/16 that the survey named is repealed by 18/19, which is ingested instead. It was made under the adult education law (5/14, 13/18), so it is not to be ingested again with the adult education bylaws.

**Higher education recognition, 7/19.** Made under čl. 156 of the law 6/09. Law 12/22 čl. 43 st. (2) and čl. 150 tač. d) ask the minister for a new rulebook within 12 months; čl. 158 st. (1) keeps the earlier implementing rules until then. None was found to 29/26, so 7/19 is still applied.

**Amendments.** The text of every issue from 2014 to 29/26 was searched for the titles: only 15/19 and 15/20 amend one of these acts. 15/20 čl. 2 st. (3) also changes words in a diploma form, which is not in the text.

**Seen and not ingested**: school in hospital 10/19 (item 201); pupil of the generation 8/21 (two rulebooks); experimental schools 7/23.
