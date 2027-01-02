# Sources: Zeničko-dobojski kanton: education bylaws

Part of `corpus/sources/canton-zenicko-dobojski.md`, which names the other parts and holds the records of the education laws already ingested.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus**, unless the entry says so, and may not be cited until ingested.

**Basis.** The gazette's yearly registers 2007 to 2025 and the text of the issues 2013 to 29/26 (address: `corpus/SOURCES.md`), searched for law titles and enacting clauses. zdk.ba, downloads: 'zakoni' (10 laws) holds only acts already in the corpus or outside this survey, 'pravilnici' five culture rulebooks. Issues before 2007 were not searched beyond the few held in text, so an older law that no later act cites would be missed.

| Subject | Act | Gazette | State |
|---|---|---|---|
| Inspection, general | Zakon o inspekcijama Zeničko-dobojskog kantona | 6/11 (p. 433), 15/21 (p. 1331), 18/24 (p. 1579), 10/25 (p. 1595) | in force; 'inspekcija za obrazovanje i nauku' works under it; ingested (MH-3211) |
| Inspection, education | no cantonal law found | – | a decision printed in 11/25 cites čl. 10 of a 'Zakon o inspekciji za obrazovanje' without a gazette; no register from 2007 names one |
| Textbooks | none | – | no title in the registers or issues |

Main bylaws in the latest state found (issue texts `slzdk-NN-YYYY-bs`, all with a text layer):

- **Standards** (in the corpus, MH-3204, below): primary and secondary schools 18/24 (pp. 1643, 1664), 22/24 (pp. 2096, 2097), secondary also 22/26.
- **Staff** (in the corpus, MH-3204, below): criteria for scoring candidates 8/25 (older 1/18, 10/22); workers' discipline 3/20; professional exam 7/24 (older 3/20); assessment and titles, primary and secondary 20/24; supervision, primary and secondary 20/24; directors, two rulebooks 10/21.
- **Pupils**: in the corpus (MH-3205, below), except the medresa: enrolment and matura 9/18, matura 11/20.
- **Preschool, adult and higher education**: in the corpus (MH-3206, below).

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

## Pedagogical standards and bylaws on school staff (MH-3204)

Ingested on 2027-01-01 by `scripts/corpus/zdk_school_standards.py` (pages and notes: `zdk_school_standards_acts.py`) from the gazette's own files, Bosnian edition. Eleven acts, all the issue named (norms: MH-3571, MH-3572):

| Act | Gazette | Articles |
|---|---|---|
| `pedagoski-standardi-za-osnovnu-skolu` | 18/24 (item 866; 26. 9. 2024), 22/24 (item 1044, and a correction, item 1046; 26. 11. 2024) | 54 |
| `pedagoski-standardi-za-srednju-skolu` | 18/24 (item 867; 26. 9. 2024), 22/24 (item 1045, and a correction; 26. 11. 2024), 22/26 (item 964; 26. 10. 2026) | 68 |
| `kriteriji-o-nacinu-bodovanja-kandidata-prilikom-zasnivanja-radnog-odnosa-u-skolama` | 8/25 (item 587; 18. 6. 2025; replaced 10/22) | 10 |
| `pravilnik-o-disciplinskoj-odgovornosti-radnika-u-osnovnim-i-srednjim-skolama-i-djackom-domu` | 3/20 (item 110; 21. 2. 2020) | 25 |
| `pravilnik-o-polaganju-strucnog-ispita-i-kontinuiranom-strucnom-usavrsavanju-nastavnika` | 7/24 (item 309; 11. 4. 2024; replaced 3/20) | 27 |
| `pravilnik-o-izboru-i-imenovanju-direktora-osnovne-skole` | 10/21 (item 295; 5. 7. 2021) | 18 |
| `pravilnik-o-izboru-imenovanju-i-razrjesenju-direktora-srednje-skole` | 10/21 (item 296; 5. 7. 2021) | 18 |
| `pravilnik-o-pedagosko-strucnom-nadzoru-u-osnovnoj-skoli` | 20/24 (item 939; 15. 10. 2024) | 11 |
| `pravilnik-o-pedagosko-strucnom-nadzoru-u-srednjoj-skoli` | 20/24 (item 940; 15. 10. 2024) | 11 |
| `pravilnik-o-pracenju-vrednovanju-napredovanju-i-sticanju-strucnih-zvanja-u-osnovnoj-skoli` | 20/24 (item 941; 15. 10. 2024) | 17 |
| `pravilnik-o-pracenju-vrednovanju-napredovanju-i-sticanju-strucnih-zvanja-u-srednjoj-skoli` | 20/24 (item 942; 15. 10. 2024) | 18 |

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`; list: `https://zdk.ba/preuzimanja/sluzbene-novine`):

| Issue | Date | fileId | SHA-256 |
|---|---|---|---|
| 3/20 | 2020-02-21 | 7547 | `e795745d9fc6f3c0fb82cd565c2486bf35eb4cc2295193dad2b1423b0c2d8f5e` |
| 10/21 | 2021-07-05 | 7607 | `6d945fcdb87aea78abdf80980eec77f70fb0d1d4266b948932736e7af91b98fc` |
| 7/24 | 2024-04-11 | 7739 | `41d527b8d0c2bfc7d7d752d95124b9912bf2569d559df61825f3727a7be6a00a` |
| 18/24 | 2024-09-26 | 7761 | `d9bb9912f9f4c2cf03b1658e094edbdaf25531f54f3b3ad52b7daae7f1caf082` |
| 20/24 | 2024-10-15 | 7765 | `e5d4ccdb496f1fc0b00808abdba46417ade554ab8154d013482ac545d692601c` |
| 22/24 | 2024-11-26 | 7769 | `c1114187acff4f4447ef89032d56984431708ddebcc250106c5e6c81a0822e59` |
| 8/25 | 2025-06-18 | 7795 | `e810150f2c77fd2b49c92f5c14746ad704832954a001fc86787bb3ab10349830` |
| 22/26 | 2026-10-26 | 7878 | `aaaa2ce972122389622bcfc431ba5b22df11b3bfbea50ee3512d7aa78a64a0d8` |

**Found beyond the survey.** 22/24 also prints, after the two amending standards, two corrections of printing errors ('Ispravka štamparske greške', p. 2100), one for each school level. They exchange the tables of čl. 42 and 43 of the primary standards and reletter items in čl. 37 (primary), 25, 40 and 46 (secondary). Both are applied.

**Amendment check (2027-01-01).** The text of the issues of 2018 to 30/26 and the yearly registers 2015 to 2025, searched for each act's name: no change, replacement or repeal other than those applied. Issue 30/26 (30. 12. 2026, fileId 7894) was added since the earlier sweeps; its contents list only a budget amendment and the nomination of a prime minister (most of its pages are scans of the budget).

**Checks.** The run stops unless the letters kept are, in order, the letters of the pages, tables included, and unless paragraph numbers and list letters run on, except where the act itself breaks them (listed per act as `odd`). Each text put in by an amendment must stand in the amending act. No page was looked at as an image (no renderer on the host): the odd letters are those of the text layer, and the corrections of 22/24 confirm the ones they name.

**Left out, all printed after the signatures** (each act's `meta.json` says so): the forms SI1 to SI5 of the exam rulebook (7/24), where SI1 holds the plan and programme of the training; the methodologies with scoring lists of the two supervision rulebooks (Obrazac 1 and 2) and of the two assessment rulebooks (20/24, PDF pages 49 to 101 and 108 to 154). The assessment rulebooks' articles give the total points for each grade; which work earns how many points stands only in these forms.

## Adult, higher and preschool education: 21 bylaws (MH-3206)

Ingested on 2027-01-02 from the gazette's own files, Bosnian edition. **Recipes**: `scripts/corpus/zdk_other_education_bylaws.py` (18 acts) and `scripts/corpus/zdk_ruled_education_bylaws.py` (the three with ruled tables: 4/13, 2/11, 4/18), with pages, SHA-256 and notes in the `_acts.py` file of each. Norms: MH-3718 to MH-3722.

| Act | Gazette | Articles |
|---|---|---|
| `odluka-o-standardima-i-normativima-za-obavljanje-djelatnosti-visokog-obrazovanja` | 4/13 (item 109; 12. 4. 2013) | 39 |
| `pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje` | 2/11 (item 62; 18. 2. 2011) | 10 |
| `pravilnik-o-akreditaciji-visokoskolskih-ustanova` | 4/12 (item 140; 4. 4. 2012), 13/13 (item 493; 27. 12. 2013) applied | 23 |
| `pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-drugog-ciklusa-studija` | 6/10 (item 251; 17. 6. 2010) | 12 |
| `pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-prvog-ciklusa-studija` | 13/11 (item 311; 21. 9. 2011) | 13 |
| `pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-treceg-ciklusa-studija` | 9/15 (item 358; 29. 10. 2015) | 12 |
| `pravilnik-o-minimalnim-uslovima-za-izbor-u-naucna-zvanja` | 4/18 (item 99; 28. 3. 2018) | 11 |
| `pravilnik-o-nacinu-vodjenja-pedagoske-i-ostale-evidencije-i-dokumentacije-u-predskolskoj-ustanovi` | 8/11 (item 182; 27. 6. 2011) | 8 |
| `pravilnik-o-polaganju-strucnog-ispita-i-strucnom-usavrsavanju-odgajatelja-i-strucnih-saradnika-u-predskolskom-odgoju` | 8/11 (item 181; 27. 6. 2011) | 32 |
| `pravilnik-o-postupku-odobravanja-izvodjenja-formalnih-programa-obrazovanja-odraslih` | 5/16 (item 190; 31. 5. 2016) | 16 |
| `pravilnik-o-postupku-utvrdjivanja-ispunjenosti-uvjeta-za-osnivanje-centra-za-obrazovanje-odraslih` | 5/16 (item 191; 31. 5. 2016) | 6 |
| `pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-predskolskih-ustanova` | 8/11 (item 184; 27. 6. 2011) | 14 |
| `pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-ustanova-za-obrazovanje-odraslih` | 5/16 (item 192; 31. 5. 2016) | 17 |
| `pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija-u-ustanovama-za-obrazovanje-odraslih` | 5/16 (item 194; 31. 5. 2016) | 26 |
| `pravilnik-o-sadrzaju-i-postupku-izdavanja-javne-isprave-u-obrazovanju-odraslih` | 5/16 (item 195; 31. 5. 2016), 2/20 (item 77; 5. 2. 2020) applied | 22 |
| `pravilnik-o-sadrzaju-javnih-isprava-koje-izdaju-visokoskolske-ustanove` | 10/11 (item 265; 8. 8. 2011) | 14 |
| `pravilnik-o-sadrzaju-obliku-nacinu-vodjenja-i-cuvanju-andragoske-dokumentacije` | 5/16 (item 193; 31. 5. 2016) | 26 |
| `pravilnik-o-sastavu-i-radu-komisije-maticara` | 3/12 (item 124; 19. 3. 2012) | 14 |
| `pravilnik-o-standardima-i-normativima-za-obrazovanje-odraslih` | 1/16 (item 32; 29. 1. 2016) | 34 |
| `pravilnik-o-strucnom-nadzoru-nad-radom-predskolskih-ustanova` | 8/11 (item 183; 27. 6. 2011) | 11 |
| `pravilnik-o-uvodjenju-novog-studijskog-programa` | 10/19 (item 200; 20. 6. 2019) | 8 |

Files (address as above):

| Issue | Date | fileId | SHA-256 |
|---|---|---|---|
| 6/10 | 2010-06-17 | 7211 | `20620917a753034a225910fbd46b3823955a552466fecd65aa2f324c5726c968` |
| 2/11 | 2011-02-18 | 7233 | `477c36992a22cac5b76c1bf790ebc30c27ef3d0f5d101d75ba69eef992bf840a` |
| 8/11 | 2011-06-27 | 7245 | `f59e892c5a06f59c73610489596540dd6deea8889419e7a4ebfa684f1b11be91` |
| 10/11 | 2011-08-08 | 7249 | `8b15031e5656c303cf6a497a4c7cc025191b05814baf04747002b3711cec2004` |
| 13/11 | 2011-09-21 | 7255 | `6bc4419a8c8da57e654f1174cc497a010b9835940857e08ac335fa106631144e` |
| 3/12 | 2012-03-19 | 7271 | `af6cb1a940beacf9810b3956ea3266a2954c4d64bf2211cb1a7522736d3cf2a3` |
| 4/12 | 2012-04-04 | 7273 | `d82c6636c7dfe6932957478d9d5710fa1ab997c762f1dda2403db73b7b7094ea` |
| 4/13 | 2013-04-12 | 7315 | `24fdd0a57c80bd9624da6d9bbb92183d9da4cd8c6dd5566dc28a49cf16f575f7` |
| 13/13 | 2013-12-27 | 7333 | `1340903e660b5511a7871d24df9bdb9203ff60fd1c3ce742793766aa6568b5b6` |
| 9/15 | 2015-10-29 | 7377 | `9d35305d6ba2f841f16c29b58330d521c8b14466bc2ed91f820e79de88ee7119` |
| 1/16 | 2016-01-29 | 7383 | `5cc6ba812284e33e5f7bc0f432106ca6bd095ef659bbcd1bf0740301eaa1c5f1` |
| 5/16 | 2016-05-31 | 7391 | `b84b4c2b78c907135b8d9224ab14fedefce229f6c8443a8b06fbbcef56aec7a5` |
| 4/18 | 2018-03-28 | 7455 | `a2b4adfd9a6005bac44fd7d48f1f15e4538e038d891fd35662313e35f1e4190e` |
| 10/19 | 2019-06-20 | 7507 | `d962d9904d799ef9a9ad90312bcccd266ff55d6d0f4c65ed4fc791c8fc36de1e` |
| 2/20 | 2020-02-05 | 7545 | `701c3a7213010a62283769524b8362567e0754f9022a2b1a9fce4c475b7c4acb` |

**Which still apply.** No successor or repeal was found to 30/26 for any of the 21. Except for adult education and 4/18, all were made under a law since replaced:

- **Adult education**: the law 5/14 with 13/18 is in force, and the rulebooks were made under it. 13/18 deleted čl. 33 st. (2), the basis of the documentation rulebook; the same power stands in čl. 34 st. (2) as amended.
- **Higher education**: law 12/22 čl. 158 st. (1) keeps the earlier implementing rules until those of čl. 150 are made. Čl. 150 covers the matičari, the registers of diplomas, the public documents and new programmes. It does **not** name accreditation (new rulebook: čl. 32 st. (5)) or the standards (čl. 151, within 12 months). Those two, 4/12 and 4/13, were ingested on the reading that čl. 158 keeps them too; 2/24 still cites 4/13. The extraction and the search have to judge this.
- **Scientific titles, 4/18**: rests on the research law 11/17, in force.
- **Preschool**: law 12/26 čl. 83 st. (3) keeps the existing rules until new ones are made (12 months, st. (2)). 6/26 still cites the standards 2/11.

**Missed by the survey and ingested**: preschool standards 2/11, higher education standards 4/13, the matičari rulebook 3/12 (replaced 13/10), and the registers of the first cycle 13/11 and second cycle 6/10.

**Not ingested.**

- Repealed: the employer verification rulebook of 5/16 (item 189), replaced by 18/19 (MH-3205).
- Change only forms, no article: 13/17 (items 479, 480), 14/17 (item 536), 15/17 (item 569), 3/18, 8/18 and 10/19 (item 202).
- Seen outside the issue's list and parked: 7/18 items 169 (scientific and artistic fields) and 170 (minimum conditions for research); 13/10 item 509 (criteria for financing preschool education).
- Preschool programmes: 8/11 item 185 and others, and the methodology for the annual programme, 5/11.
- No rulebook on fast training (adult education law čl. 42e) was found.

**Left out, all printed after the signatures**: the forms; the methodology with points for grading directors in the preschool supervision rulebook (8/11, from p. 611); Prilog 1 to 5 of the new programme rulebook.

**Amendment check (2027-01-02).** Yearly registers 2007 to 2025 (those of 2013 and 2014 have no text layer) and the text of the issues of 2010 to 30/26, searched for the acts' names. Only 13/13 (accreditation) and 2/20 (certificates in adult education) change articles; both are applied. 13/09, 9/10 and 6/19 yield little text, so a change printed there would be missed.

**Checks.** The runs stop unless every letter kept is, in order, a letter of the page, and unless paragraph numbers and list letters run on, except where the act breaks them (listed per act). No page was looked at as an image (no renderer on the host): the tables of 2/11 are aligned by the text layer's coordinates.
