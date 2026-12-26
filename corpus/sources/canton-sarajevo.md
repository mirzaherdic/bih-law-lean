# Sources: Kanton Sarajevo

Records of the sources of particular acts of Kanton Sarajevo (`canton-sarajevo`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. (The spatial planning law, MH-226, was ingested before these records existed; its sources are in its `meta.json` and `scripts/corpus/ks_spatial.py`.)

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-sarajevo--police-and-pay.md`: internal affairs, police, civil service and pay.
`corpus/sources/canton-sarajevo--constitution-and-government.md`: the Constitution, the Government and the administration.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found, and none cited. Searched on 2026-12-23.

- The higher education law čl. 178 names the 'Zakon o ustanovama ("Službeni list RBiH", br.: 6/92, 8/93 i 13/94)', and so does the decision founding the JU Memorijalni centar
  (`https://ks105.ks.gov.ba/sites/default/files/2024-08/odluka_osnivanje_ju_memorijalni_centar.pdf`): the RBiH decree applies here. The act lists were not searched for a cantonal law.

## KS: education, health, interior (MH-220, MH-222, MH-224, MH-808, MH-822, MH-874, MH-881, MH-1028, MH-1053, MH-1211, MH-1288, MH-1515)

One section for the canton's sweeps of roadmap phase 5, as `corpus/SOURCES.md`, which held the index until MH-768, had room for few index rows (as for HNK, ŽZH and ZDK): later sweeps add a subsection and their issue to this heading and its index row.

### Kanton Sarajevo: education laws (MH-220)

Roadmap phase 5, Kanton Sarajevo, education. Recipe: `scripts/corpus/ks_education.py`; edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo | Službene novine Kantona Sarajevo 27/24 of 11. 7. 2024 (Assembly, 9. 7. 2024, Broj 01-02-32271/24) | **Ingested**, as published (no amending act); 141 articles, 1 097 norms |
| Zakon o visokom obrazovanju | 36/22 of 8. 9. 2022 (Assembly, 30. 8. 2022, Broj 01-02-33095/22), Zakon o izmjenama i dopuni 28/25 of 17. 7. 2025 (Broj 01-02-39639/25) | **Ingested**, 28/25 applied (4 edits: čl. 31 replaced, čl. 172a inserted, čl. 175 st. (5) and (11) replaced); 181 articles, 1 276 norms |
| Zakon o osnovnom odgoju i obrazovanju (23/17, 33/17, 30/19, 34/20, 33/21), Zakon o srednjem obrazovanju (23/17, 30/19, 33/21) | act lists | Repealed by 27/24 čl. 140 from the start of its application (school year 2024/2025); not ingested |
| Zakon o visokom obrazovanju (33/17, 35/20, 40/20, 39/21; authentic interpretation 26/19) | act lists | Repealed by 36/22 čl. 179; not ingested |
| Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (26/08, 21/09, 33/21, 31/22), Zakon o obrazovanju odraslih (40/15, 40/20), Zakon o udžbenicima u Kantonu Sarajevo (31/19, 34/20, 33/21), Zakon o naučnoistraživačkoj djelatnosti (26/16, on mon.ks.gov.ba), Zakon o studentskom organizovanju (2010) | gazette pages on mo.ks.gov.ba / mon.ks.gov.ba | Outside "primary, secondary and higher education", filed as MH-808: the preschool and adult education laws are ingested there, the other three in MH-874 (both below) |

**Where the texts are.** The Assembly's register (`skupstina.ks.gov.ba/propisi`) lists only its own acts. The sector's
laws are posted by the two ministries as gazette pages with a text layer:

- the **Ministry for Upbringing and Education** (Ministarstvo za odgoj i obrazovanje, `https://mo.ks.gov.ba`; its
  `/propisi` and `/preuzimanja/propisi` answer 404): list 'Propisi ministarstvo', `/propisi-ministarstvo?page=0` … `12`
  (Drupal; each row a title, a gazette number and a link `/sites/mo.ks.gov.ba/files/<YYYY-MM>/<file>.pdf`): the school law
  27/24 (`2024-07/Zakon o osnovnom i srednjem obrazovanju.pdf`, 35 pages: the issue's pages from its masthead, 'Godina
  XXIX - Broj 27, Četvrtak, 11. 7. 2024. godine', SHA-256 `9c499ae6dc0cae9332738479ab3d0d67937deedde468af25f72c3b9795492e01`),
  the preschool, adult education and textbook laws with their amendments, the pedagogical standards, collective
  agreements and their authentic interpretations, rulebooks;
- the **Ministry for Science, Higher Education and Youth** (Ministarstvo za nauku, visoko obrazovanje i mlade,
  `https://mon.ks.gov.ba/propisi?page=0` … `3`): the higher education law 36/22 (`/sites/mon.ks.gov.ba/files/2024-01/Zakon o
  visokom obrazovanju 2022..pdf`, 40 pages from the masthead of 36/22, 'Godina XXVII - Broj 36, Četvrtak, 8. 9. 2022.
  godine', SHA-256 `e866dceac5c4912a66f89841660e375cf61cf8c6ddf49bc6d30e952bcf700678`), the state framework laws, the
  higher education rulebooks of 2023–2025 and the collective agreement; **not** the amending law 28/25.
- **28/25**: the gazette pages 1–2 of Službene novine Kantona Sarajevo 28/25 ('Godina XXX - Broj 28, Četvrtak, 17. 7. 2025.
  godine': the amending law and the start of the Zakon o izmjenama i dopunama Zakona o sudskim taksama), posted by the
  University of Sarajevo (`https://unsa.ba/sites/default/files/dodatak/2025-07/ZVO 28-25.pdf`, SHA-256
  `4a6bdcd1442c44b1543dfd77c3c868febc571611ab488467bfa70140a97023a2`), found by a web search for the title; a public
  institution the law governs, not the legislator, but the file is the gazette's own page. Its faculties also post 36/22
  (`af.unsa.ba`, `alu.unsa.ba`, `ff.unsa.ba`; not used). The Assembly posted the Government's proposal for the shortened
  procedure (`skupstina.ks.gov.ba/sites/default/files/2025-07/zakon-visoko-obrazovanje-skraceni-postupak.pdf`; not used).

**How the current versions were found.** The act lists of every issue of Službene novine Kantona Sarajevo 2017–2026
(`gazette_toc.py --gazette ks --from 2017 --to 2026`, matches 'OSNOVNOM ODGOJU', 'OSNOVNOJ I SREDNJOJ', 'SREDNJEM
OBRAZOVANJU', 'VISOKOM OBRAZOVANJU', 'OSNOVNOM I SREDNJEM', 'ODGOJU I OBRAZOVANJU'; 522 issues; 20, 28 and 40/17, 28 and
43/18, 8/19 and 3/21 list no act and their PDFs were not conclusive) show the old primary and secondary laws 23/17 with
their amending laws to 33/21, the new joint law 27/24 and nothing after it; the old higher education law 33/17 with its
amending laws, the new law 36/22 and its one amending law 28/25. The act lists of Službene novine Federacije BiH
2022–2026 (511 issues; 4 and 5/22 not conclusive) list no act naming either law.

Quirks:

- **Wrong code points (27/24).** The fonts of 27/24 draw č, Č, ž, Ž, đ as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' (1 917, 191, 691, 36 and 348
  times in the file; capital Đ once as itself), as some USK and ZDK issues do; corrected before lines are joined. 36/22
  and 28/25 have proper Unicode.
- **Running headers.** 'S L U Ž B E N E N O V I N E' and 'Broj N - Strana M KANTONA SARAJEVO <day>' over each page;
  `pdf_text.drop_running` drops them in the long files; in the two-page file of 28/25 the recipe drops them by pattern.
- **Word division.** The gazette divides words at line ends ('podra-' / 'zumijeva') and breaks compounds after their
  hyphen ('odgojno-' / 'obrazovnog'); decided as in `zdk_education.resolve_hyphens` (lists in the recipe).
- **Citations broken at a line end** ('u stavu (5) tač.' / 'a) i b) ovog člana'; 27/24 čl. 47, 83, 105, 135, 36/22 čl. 111,
  134): the second line looks like a list item or a paragraph; rejoined by the recipe.
- **Four-letter items (36/22 čl. 3)**: the definitions run 'a)' … 'z)', 'aa)' … 'zz)', 'aaa)' … 'zzz)', 'aaaa)' … 'cccc)';
  the reader's item pattern was widened to four letters so that each stays a line of its own, as printed.
- 27/24 has one law for primary and secondary schools; its čl. 141 separates entry into force (the eighth day after
  publication) from application (the start of the school year 2024/2025).

### Kanton Sarajevo: preschool and adult education laws (MH-808)

Recipe: `scripts/corpus/ks_education_other.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-zakon-o-{predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo,obrazovanju-odraslih}.json`. Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo | 26/08 (24. 7. 2008), 21/09, 33/21, 31/22 | **Ingested**, amendments applied (32 edits; čl. 53a–53h inserted); 80 articles, 374 norms |
| Zakon o obrazovanju odraslih | 40/15 (15. 10. 2015), 40/20 | **Ingested**, 40/20 applied (46 edits); 69 articles, 440 norms |
| Zakon o udžbenicima u Kantonu Sarajevo (31/19, 34/20, 33/21), Zakon o naučnoistraživačkoj djelatnosti (26/16), Zakon o studentskom organizovanju na području Kantona Sarajevo (11/10) | gazette pages on mo.ks.gov.ba / mon.ks.gov.ba | Ingested in MH-874 (next subsection) |

- **Where.** The Ministry for Upbringing and Education's list `https://mo.ks.gov.ba/propisi-ministarstvo?page=12`; the file
  URLs and SHA-256 are in each `meta.json`.
- **Type 3 fonts.** The files are PDFCreator output whose fonts have no Unicode map (`pdf_text.py` gives '/' for every
  letter). `scripts/corpus/type3_text.py` identifies each glyph by its drawing through the table
  `scripts/corpus/outline_glyphs/ks-sluzbene-novine-type3.json`, which covers nine files, the three textbook ones included.
- **Letters apart (21/09).** The page prints spaces inside words ('s a ovim'); repaired by the recipe's `GAPPED` list.
- **31/22** draws every run with č, ć, đ, š or ž as outlines: transcribed (`scripts/corpus/transcribed/`), and the 417 words
  its text layer gives are found in the transcription in order. The other words rest on the reading of the renderings.
- **Amendment check.** Act lists of Službene novine KS 2008–50/26 (`gazette_toc.py --gazette ks`): no other act. Issues that
  could not be checked are named in each `meta.json`, among them 26–53/14 and 36–43/15.

### Kanton Sarajevo: textbook, scientific research and student organisation laws (MH-874)

Recipe: `scripts/corpus/ks_education_other.py --only SLUG` (as MH-808); edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-udzbenicima-u-kantonu-sarajevo.json`. Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o udžbenicima u Kantonu Sarajevo | 31/19 (1. 8. 2019), 34/20, 33/21 | **Ingested**, amendments applied (7 edits); 39 articles, 218 norms. Applies from the school year 2025/2026 (čl. 39 as amended) |
| Zakon o naučnoistraživačkoj djelatnosti | 26/16 (30. 6. 2016) | **Ingested**, as published; 39 articles, 344 norms |
| Zakon o studentskom organizovanju na području Kantona Sarajevo | 11/10 (7. 5. 2010) | **Ingested**, as published; 50 articles, 267 norms |

- **Where.** The textbook law in the list of the Ministry for Upbringing and Education (as MH-808), the other two on
  `https://mon.ks.gov.ba/propisi`; the file URLs and SHA-256 are in each `meta.json`.
- **Three kinds of file.** 31/19, 34/20 and 33/21: gazette pages in Type 3 fonts (`type3_text.py`, the MH-808 glyph table).
  26/16: a printout of the act's page on sluzbenilist.ba, not the gazette page (`pdf_text.py`). 11/10: eight pages of a
  fax-coded scan without a text layer (`/CCITTFaxDecode`, `/K 0`): `g4.py` now decodes group 3 one-dimensional data too;
  transcribed (`scripts/corpus/transcribed/`), misprints checked on enlarged renderings, no second copy to compare with.
- **Amendment check.** Act lists of Službene novine KS 2010–50/26 (`gazette_toc.py --gazette ks`; UDŽBENI, NAUČN, STUDENT):
  no other act; the issues that could not be checked are named in each `meta.json`, among them 26–53/14 and 36–43/15.

### Kanton Sarajevo: health care laws (MH-222)

Roadmap phase 5, Kanton Sarajevo, health. **No act ingested: the canton has no law on health care or health
institutions in force.** Health care there is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10, 75/13 and
the others the cantonal Ministry of Health lists) and by decisions of the Assembly, the Government, the Ministry and the
insurance institute (Zavod zdravstvenog osiguranja Kantona Sarajevo). The one cantonal health bill, the Zakon o uvjetima
koje treba ispunjavati Kantonalna bolnica, was never adopted (below). The issue was closed as Canceled. Searched on
2026-12-21.

How it was searched:

- The **act lists of Službene novine Kantona Sarajevo**, 1996 to 50/26 (17. 12. 2026), on sluzbenilist.ba
  (`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match '^ZAKON'`): 1 308 issues read, 535
  laws listed (524 of them issued by the Assembly). None is a law on health care, health institutions, hospitals,
  pharmacies, public health, infectious diseases, medicines, patients or health insurance. A filter on the titles for
  'zdrav', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'klini', 'ovisn', 'institut',
  'zavod', 'sanitar', 'higijen', 'epidem', 'osiguranj', 'biomedic', 'krv', 'transplant', 'psih', 'drog', 'duhan',
  'pušenj' and 'alkohol' matches none of the 535. A second pass over all acts with 'zdravstven… zaštit…' in the title
  (350 entries) shows how the sector is governed: the Assembly's decisions founding or taking over the founder's rights of the
  public health institutions (e.g. the Zavod za zdravstvenu zaštitu žena i materinstva, 14/00; the Zavod za zdravstvenu
  zaštitu zaposlenika MUP-a, 27/06 and 7/12), consents to their statutes, programmes and financial plans, and the
  decisions on co-payments (11/00 and its amendments); no law. No decree with force of law ('sa zakonskom snagom') is
  listed. Unchecked (no act listed and no free PDF edition): 2014 issues 26–53, 2015 issues 5, 27, 36–43, 45, 46, 49,
  and one to three issues in 2000, 2001, 2003, 2005–2010, 2013, 2016–2019 and 2021 (64 in all; the tool's last line
  names them). A law of those issues still in force would be cited by the acts below, and none is.
- The **Assembly's bill** Zakon o uvjetima koje treba ispunjavati Kantonalna bolnica (under čl. 100 st. (1) of the FBiH
  Zakon o zdravstvenoj zaštiti, which leaves the conditions of a cantonal hospital to a cantonal law): the Assembly set
  the draft on 17. 5. 2022 (52nd working session, as the bill's explanatory statement says); the Government set the
  proposal on 1. 12. 2022 (Broj: 02-04-48024-2/22, `https://ks105.ks.gov.ba/sites/default/files/2024-08/zakon_kantonalna_bolnica.pdf`)
  and again on 7. 11. 2024 (Broj: 02-04-49744-2/24, revoking the first;
  `https://skupstina.ks.gov.ba/sites/default/files/2024-11/komplet-prijedlog-zakona-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica.pdf`).
  The Assembly's health commission reported on it on 23. 1. 2023 (`…/2024-08/izvjestaj_komisija_zdravstvo_10.pdf`) and its
  legislative commission on 13. 6. 2025 (`https://skupstina.ks.gov.ba/sites/default/files/2025-06/izvjestaj-zpk_0.pdf`).
  At the 23rd working session of 16. 6. 2025 'Ministar zdravstva, Enis Hasanović je povukao ovu tačku s dnevnog reda iz
  tehničkih razloga' (minutes, `https://skupstina.ks.gov.ba/sites/default/files/2025-12/zapisnik-sa-23-radne-sjednice-sks-16.06.2025.pdf`);
  the act lists to 50/26 show no such law (the concessions and mining laws of the same agenda are in 24/25 and 25/25).
  The bill's legal basis and explanatory statement cite only the Constitution of the canton and FBiH acts: had a
  cantonal health law existed, it would be named there. The Assembly's site search ('Kantonalna bolnica', 'bolnica')
  finds only these two proposal pages, reports and questions.
- The **Ministry of Health** (Ministarstvo zdravstva Kantona Sarajevo, `https://mz.ks.gov.ba`, page 'Propisi
  ministarstva', `/propisi/propisi-ministarstva?page=0` to `?page=12`; the SOURCES.md row's `/propisi` answers 404):
  every law it lists is an FBiH or state law (Zakon o zdravstvenoj zaštiti 46/10, 75/13; Zakon o pravima, obavezama i
  odgovornostima pacijenata; Zakon o apotekarskoj djelatnosti 40/10; Zakon o liječništvu; Zakon o sestrinstvu i
  primaljstvu; Zakon o krvi i krvnim sastojcima; Zakon o transplantaciji organa i tkiva …) except general cantonal laws
  (Zakon o državnoj službi u KS 31/16, Zakon o Vladi KS 36/14, Zakon o organizaciji i djelokrugu organa uprave KS, Zakon o
  arhivskoj djelatnosti 50/16, Zakon o plaćama i naknadama članova organa upravljanja … 10/16, Zakon o primjeni Zakona o
  državnoj službi 8/11). The rest are the Ministry's rulebooks, the Assembly's decisions on the institutions, statutes,
  lists of medicines and collective agreements.
- The **Strategija razvoja zdravstva Kantona Sarajevo 2025–2030** (the Ministry's file
  `/sites/mz.ks.gov.ba/files/2026-01/Strategija%20KS%20final_2025.pdf`): its chapter '3. Zakonski okvir' and the list
  of acts at its end name only FBiH laws (Zakon o zdravstvenoj zaštiti, Zakon o zdravstvenom osiguranju, Zakon o
  evidencijama u oblasti zdravstva, Zakon o liječništvu, Zakon o pravima, obavezama i odgovornostima pacijenata, Zakon o
  sestrinstvu i primaljstvu, Zakon o sistemu poboljšanja kvalitete, sigurnosti i o akreditaciji u zdravstvu, Zakon o
  zdravstvenoj zaštiti stanovništva od zaraznih bolesti).
- The **Ministry of Justice and Administration**'s list of the canton's laws (`https://mpu.ks.gov.ba/propisi`, 33 rows):
  no health law. Web searches for the canton's health laws found only the bill above and the Assembly's decisions on
  the institutions.

Not searchable: the 64 issues whose act lists are empty on sluzbenilist.ba (above); the texts of the gazette need a
subscription and were not read.

### Kanton Sarajevo: decree on architectural barriers (MH-1211)

Recipe: `scripts/corpus/accessibility_cantons.py`; transcription `scripts/corpus/transcribed/canton-sarajevo-uredba-barijere-5-00.txt`. Searched and
read on 2026-12-23. The Zakon o prostornom uređenju 24/17 keeps the decree in application (čl. 67 st. (2), 180).

| Act | Gazette | Status |
|---|---|---|
| Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih barijera … | Službene novine Kantona Sarajevo 5/00 of 11. 4. 2000 (pp. 217–233; Broj: 02-05-284/2000; in force on publication) | **Ingested**, as published; 3 articles and the annex, 138 norms |

**Where the text is.** A scan of the gazette pages without a text layer, the same file at the cantonal Ministry
(`mkipgo.ks.gov.ba/…/2022-05/uredba_o_urbanis_teh_uvjetima_05-00.pdf`) and the inspection authority
(`kuip.ks.gov.ba/…/2024-06/uredba_o_urbanis_teh_uvjetima_05-00.pdf`). Transcribed by hand; second witness: the decree of Bosansko-podrinjski
kanton Goražde of 1. 8. 2001 (Broj 03-23-1638/2001; `https://mu.bpkg.gov.ba/media/uploads_mu/2012/01/UREDBA-O-URB-TEHN-USLOVIMA-INVALIDITET.pdf`),
which repeats it almost word for word (108 word differences, each looked up on the scan). The Goražde decree was ingested in MH-1216.

**Amendment check.** The act lists of Službene novine KS 1999–2026 (`gazette_toc.py`) name no amending or repealing act; the issues whose lists
could not be read are named in `meta.json`.

### Kanton Sarajevo: rulebook on the Register of research institutes (MH-1288)

Lead of MH-998. Recipe: `scripts/corpus/ks_research_register.py`. Read on 2026-12-24.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o postupku upisa i brisanja naučnoistraživačkog instituta kao ustanove iz Registra … (research law čl. 19 st. 8) | 22/22 of 2. 6. 2022, pp. 55–56 (Broj 27-02-35-19721/22) | **Ingested**, as published; 6 articles and the form, 31 norms |

- **Where.** Gazette pages in the list of the Ministry for Science, Higher Education and Youth (`https://mon.ks.gov.ba/propisi`); file URL and
  SHA-256 in `meta.json`. The fonts map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ (put back by the recipe).
- **The form** is a greyscale image on page 56 without text: transcribed. It has a row more than čl. 4 st. (2) has columns.
- **Amendment check.** Act lists 2022 to 50/26 (`gazette_toc.py --gazette ks`; NAUČNOIST, REGISTRA NAUČ), every issue read: no other act.

### Kanton Sarajevo: Government criteria on financing the compulsory preschool year (MH-1515)

**Not found, nothing ingested.** Wanted: the criteria of the Government under čl. 17 st. 3 ('Uvjeti i načini finansiranja obaveznog predškolskog
odgoja i obrazovanja') and čl. 67 st. 1 tač. b ('kriterije o finansiranju predškolskih ustanova', due within six months) of the preschool law
26/08, on which BIH-1206 depends. Searched on 2026-12-24. That none was found does not show that none was adopted.

- **Act lists** of Službene novine KS 2008 to 50/26 (`gazette_toc.py --gazette ks`; KRITERIJ, PREDŠKOLSK, OBAVEZN… PROGRAM / PRED…, PRED POLAZAK,
  PARTICIPACIJ, SUFINANSIRANJ, SUBVENCION, VRTIĆ, OBDANI, DJECA SARAJEVA; for 2008–2013 also OBRAZOV, ODGOJ, STANDARD, ŠKOL, FINANSIRANJ): no act with such
  a title. Unchecked issues (no act listed, PDF not conclusive): 18/08, 14, 15 and 17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46 and 49/15, 28 and
  29/16, 20, 28 and 40/17, 28 and 43/18, 8/19, 3/21. The programme started in the school year 2010/2011, so 31/10 is the gap that matters most.
- **Ministry for Upbringing and Education**: all 13 pages of `https://mo.ks.gov.ba/propisi-ministarstvo?page=0` … `12`: none.
- **Government** (`vlada.ks.gov.ba`): `/propisi` answers 404; its site search gave no result that could be read. Web searches (four) found only the law's own
  words. The Wayback Machine was offline for part of the session: `mo` and `skupstina` were listed by file name, `vlada`, `mon` and `kurikulum` were not.

Acts on neighbouring matters, read there and not in the corpus then (the first two ingested in MH-1520, last section of this file); none is the criteria, and none shuts parents' money
out of the compulsory programme in private institutions:

| Act | Gazette | What it says on the point |
|---|---|---|
| Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama … u školskoj 2026/27. godini (the Minister, 13. 4. 2026, Broj 11-04-34-6650-3/26) | 16/26, pp. 68–69 | Based on čl. 3 and 7 of the law, not čl. 17. For the 'Cjeloviti razvojni program', six months to school age: 235 KM a month for the full day, 120 KM for the half day (more for families of three or more children), on condition that the parents meet their own financial obligations to the kindergarten. Does not mention the compulsory programme. An earlier one: 24/23 |
| Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo (the Government, 28. 2. 2020) | 9/20, pp. 3–4; 16/21, 22/22, 46/22, 46/23 (amendments, read in MH-1520) | Based on the social protection law. Subsidy of the price for listed groups of children, up to 100 %; does not mention the compulsory programme |
| Odluka o pedagoškim standardima i normativima za predškolski odgoj i obrazovanje (the Government, 10. 11. 2016) | 46/16; 12/21, 20/22, 35/24, 3/25 | Based on čl. 67; the standards of tač. a. A word search for 'finansir' and 'particip' in 46/16 finds nothing; not read whole |

How the programme is paid for in practice (statements, not law):

- the Ministry's guidelines of 2017 (`https://kurikulum.ks.gov.ba/sites/default/files/2021-04/smjernice.pdf`, pp. 8–10): 150 hours a year, 'a finansira se u cjelosti iz budžeta
  Kantona Sarajevo', in the kindergartens of the public institution 'Djeca Sarajeva' and in primary schools;
- a statement of the Ministry reported by Radio Sarajevo on 20. 3. 2013 (`https://radiosarajevo.ba/metromahala/teme/predskolsko-obrazovanje-je-obavezno/106635`): parents choose
  between 'Djeca Sarajeva' ('besplatno pohađanje Obaveznog programa') and the registered private kindergartens ('troškove boravka djece snose roditelji');
- the public call of 'Djeca Sarajeva' for 2026/2027 (31. 7. 2026, Broj 02-01-822/26): a child who attends the 'cjeloviti razvojni program' of any preschool institution need not be
  enrolled in the compulsory programme;
- the Ministry's instructions on the yearly work programme (file 'Uputstvo - predškolski odgoj i obrazovanje 20.08.2025.'): the compulsory programme 'vodi se samo u JU "Djeca Sarajeva"'.

The last two raise a doubt of fact: a private kindergarten may today run no separate compulsory programme, the child meeting the duty there in the ordinary one. File
hashes (SHA-256): 16/26 `3eb5220ed5c6b6fd00fad2507f9e855a9f61b185fb7408f2aef28cfbedde97bc`, 9/20 `d08f6f26d65d141904b52ef32095702f44db0f443d6f2dc91fe480dff8fbefdc`, 46/16
`57e06db5cb17bff399b4736f074aca62c7be29d1b0343a425995b205f2273cc4`. 9/20 and 46/16 are set in the Type 3 fonts of MH-808; the glyph table lacks one and seven of their drawings.

## Kanton Sarajevo: local self-government law (MH-1360)

Recipe: `scripts/corpus/cantonal_local_self_government.py`. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o lokalnoj samoupravi, prečišćeni tekst (Zakonodavno-pravna komisija, 24. 10. 2000, Broj 01-05-315/00) | 22/00 (24. 10. 2000) | **Ingested**, official consolidated text; 57 articles |
| Zakon o lokalnoj samoupravi and its amending law | 19/97 (21. 10. 1997), 14/00 (10. 7. 2000) | In 22/00; not read by themselves |
| Autentično tumačenje člana 27. stav 2. | 22/97 (12. 12. 1997) | **Gap**: known from the act list only |
| Bills of a new law | 2013, 2017 | Not adopted |

Source: Općina Centar Sarajevo's copy, https://www.centar.ba/upload/modules/documents/2023/b657e1d509a6da8e5172cf95d010e7e4.pdf (12 pages, text layer, SHA-256
351ffa1cb58192315f03e659249ac32f5253786a6ad33dbe6824bbbac2cb9c7a). It does not print the number 22/00, which the two bills and the association of municipalities cite.
Amendment check (2026-12-24): the act lists 1997 to 2026 (`gazette_toc.py --gazette ks`) name no other act on the law; issues with an empty list are named in the act's `meta.json`. The Constitutional Court of the
FBiH found (U-14/09, U-21/09) that the canton had not adapted its law to 49/06. **Norms**: extracted in MH-1378 (`corpus/notes/canton-sarajevo.md`).

## Kanton Sarajevo: paying for places in kindergartens (MH-1520)

Gap found in MH-1515. Recipe: `scripts/corpus/ks_kindergartens.py`; edit list `scripts/corpus/amendments/canton-sarajevo-uredba-o-subvencioniranju-boravka-djece-….json`. Read on 2026-12-24.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo | 9/20 (12. 3. 2020), 16/21 (22. 4. 2021), 22/22 (2. 6. 2022), 46/22 (17. 11. 2022), 46/23 (2. 11. 2023) | **Ingested**, the four amending decrees applied (4 edits); 17 articles, 40 norms |
| Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama … u školskoj 2026/27. godini | 16/26 (23. 4. 2026), pp. 68–69 | **Ingested**, as published; one entry, 48 norms |
| Uredba o subvencioniranju troškova boravka djece … | 23/02 | Repealed by 9/20 čl. 16; not ingested (`U23-02.pdf` on the list below) |
| Program sufinansiranja … u školskoj 2023./2024. godini; Odluka o sufinansiranju boravka djece … sa liste čekanja JU "Djeca Sarajeva" za školsku 2021./2022. godinu | 24/23; 32/21 | Earlier school years; act lists only |
| Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (basis of the decree) | 38/14 – prečišćeni tekst, 38/16, 44/17, 28/18, 52/21, 40/22, 13/25 | **Ingested** in MH-1529, last section |

- **Where.** 9/20 and 16/26: `https://mo.ks.gov.ba/propisi-ministarstvo?page=12` and `?page=2`. All five decrees stand in one row of the list of the Ministry for Labour, Social Policy,
  Displaced Persons and Refugees, `https://mrsri.ks.gov.ba/propisi?page=2` (`16_21.pdf`, `22-22.pdf`, `46_22.pdf`; 46/23 is named `uredba.pdf`). That list has 11 pages (`?page=0` … `10`). File
  URLs and SHA-256 are in each `meta.json`. The same Ministry posted the draft of 16/21 (`/node/1947`; not used).
- **Kinds of file.** 9/20, 16/21, 22/22: Type 3 fonts; the MH-808 glyph table lacked five of their drawings (y, w; bold s, f, m), all outside the decree, added from the sheet. The
  Ministry for Labour's own copy of 9/20 gives only parts of its text and was not used. 46/22: a scan of page 1 of the issue (JPEG background, CCITT masks), transcribed from renderings of `g4.py --place`,
  which now reads a filter given as a list of one. 46/23: a text layer with ĉ, Ĉ, ţ, Ţ, Ċ for č, Č, ž, Ž, đ. 16/26: proper Unicode.
- **Amendment check.** Act lists of 2020 to 50/26 (`gazette_toc.py --gazette ks`; SUBVENCION, SUFINANSIRANJ, PREDŠKOLSK; only 3/21 could not be checked): no other act.

## Kanton Sarajevo: social protection law (MH-1529)

Gap found in MH-1520. Recipe: `scripts/corpus/ks_social_protection.py` (notes in `ks_social_protection_notes.py`); edit list `scripts/corpus/amendments/canton-sarajevo-zakon-o-socijalnoj-zastiti-….json`. Read on 2026-12-24.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, prečišćeni tekst | 38/14 (25. 9. 2014) | **Ingested**, base text; takes in 16/02, 8/03, 2/06, 21/06, 17/10, 26/12, 15/13, 18/14, 25/14 (not read by themselves) |
| Amending laws | 38/16 (22. 9. 2016), 44/17 (9. 11. 2017), 28/18 (5. 7. 2018), 52/21 (30. 12. 2021), 40/22 (6. 10. 2022), 13/25 (3. 4. 2025) | **Ingested**, applied (213 edits) |
| The Minister's yearly instructions with the amounts (čl. 13 st. 3) | to 20/26 | Not ingested; on the same list, page 7 |
| Federal laws it rests on: Zakon o osnovama socijalne zaštite … (36/99 with amendments); Zakon o materijalnoj podršci porodicama s djecom (52/22) | Službene novine FBiH | **Ingested** in MH-1536 (36/99) and MH-1537 (52/22) |

- **Where.** All seven files on `https://mrsri.ks.gov.ba/propisi` (page 0); URLs and SHA-256 in `meta.json`.
- **Kinds of file.** 38/14, 44/17, 28/18: YU fonts. 38/16: the same with every code mirrored (0x120 − b). 52/21, 40/22: Type 3 fonts (two bold drawings added to the MH-808 table). 13/25: Unicode.
- **Amendment check.** Act lists 2014 to 50/26; the issues whose list shows no act are named in `meta.json` (28/18 falls in one of them and is known from the Ministry's list and from 13/25).

## Kanton Sarajevo: weapons and public order laws (MH-1647)

Recipe: `scripts/corpus/cantonal_weapons_order.py` (sources and readers: `cantonal_weapons_order_ks_bpk.py`, with the SHA-256 of each file). Files: the Ministry of Interior's list (`https://mup.ks.gov.ba/propisi_svi?page=2`).

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o nabavljanju, držanju i nošenju oružja i municije | 18/26 (7. 5. 2026) | **Ingested**; ended 1/18, 13/18 (ispravka), 30/19. The Ministry's link answers with a web page; read from the Wayback Machine's copy (20261028142047): gazette pages |
| Zakon o prekršajima protiv javnog reda i mira | 18/07 (24. 5. 2007), 7/08 (28. 2. 2008), 34/20 (31. 8. 2020) | **Ingested**, both amending laws applied; ended the Zakon o javnom redu i miru 9/99, 16/02. 34/20 is a gazette page; 18/07 and 7/08 are the Ministry's typed copies, **not gazette pages** |
| Draft of a new public order law | 2023 (Ministry's site) | Not found published |

This section replaces what the 'Not ingested' row of the internal affairs record (`canton-sarajevo--police-and-pay.md`) says of weapons and public order; its 'Zakon o javnom redu i miru (18/07, 34/20)' misses 7/08.

Amendment check (2026-12-25): the act lists 1996 to 50/26 (`gazette_toc.py --gazette ks`); 41/25 and 44/26 print municipal decisions only. Issues with an empty list and no readable PDF: 6/00, 25/01, 9/03, 21/03, 12/05, 15/06, 9/07,
18/08, 14/09, 15/09, 17/09, 31/10, 14/13, 26/14 to 53/14, 5/15, 27/15, 36/15 to 43/15, 45/15, 46/15, 49/15, 28/16, 29/16, 20/17, 28/17, 40/17, 28/18, 43/18, 8/19, 3/21. The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1647-weapons-public-order-ks-bpk.md`. **No norms yet.**

## Kanton Sarajevo: police pay base 2024 to 2026, not found (MH-1853)

**No official text was reached; nothing ingested.** The collective agreement 13/26 leaves the base to an agreement of the Government and the union (čl. 24, 28). Searched on 2026-12-25.

- **2024**: pages of the cantonal bodies (`mf.ks.gov.ba/node/4529`, `mup.ks.gov.ba/node/311458` and `317436`, vlada.ks.gov.ba) say that the police base rose from 330 to 385 KM. 90% of the federal base of 2024 (425 KM) is 382,50 KM. The agreement
  itself was not found, so its period and its exact words are not known and no finding was recorded.
- **2025**: Službene novine KS 17/25 has the agreements for schools (400 KM); it has nothing on the police.
- **2026**: press reports only (420 KM offered, 465 KM asked by the union).
- **Tried without a text**: the union's site sindikatpolicijeks.co.ba (only an older base of 295 KM); paragraf.ba shows a bot check, not worked around.
- **To obtain**: the agreement on the base of police salaries of 2024 and those after it, from Službene novine KS or the ministry. Follow-up: MH-1862.

## Kanton Sarajevo: law on the ministries and other administrative bodies (MH-2042)

Recipe: `scripts/corpus/ks_administration.py`. File: the Ministry of Justice and Administration's list (`https://mpu.ks.gov.ba/propisi`, first page), gazette pages with a text layer.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo | 40/22 (6. 10. 2022) | **Ingested**, as published. Ended the law of the same title 36/21 |
| Zakon o organizaciji i djelokrugu organa uprave i upravnih organizacija | 7/08 to 14/21 | Followed by 36/21. The Ministry of Interior's list still shows it: not the law in force |
| Zakon o Vladi Kantona Sarajevo | 36/14 (novi prečišćeni tekst), 37/14 | Read for a rule on appeals, none found; **not ingested** (MH-2054) |
| Ustav Kantona Sarajevo | 1/96 to 31/17 | Searched for 'žalb', 'drugostepen' and the Government's powers, no rule on appeals against ministries; **not ingested** (MH-2054) |

Search for cantonal rules on second-instance bodies (2026-12-25): the act lists 1996 to 50/26 (`gazette_toc.py --gazette ks`; titles with 'drugostepen', 'drugog stepena', 'žalb', 'organima uprave', 'djelokrug', 'ministarstvima'). Only municipal boards, disciplinary
commissions and the Assembly's board for complaints from the public ('Odbor za žalbe javnosti') came up. Every issue of 2022 to 2026 was readable; the unreadable older ones are listed under MH-1647 above.

Linter: no entry ('(član 11a.) Ustava Kantona Sarajevo' in čl. 5 is the Constitution's article; rule added in `scripts/lint/refs.py`).

## Kanton Sarajevo: labour law (MH-2326)

Recipe: `scripts/corpus/zdk_ks_labour.py ks`. Zakon o radu u Kantonu Sarajevo, 19/00 (14. 9. 2000), **ingested** as published.

- **Text**: `https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/19_00.pdf`, a retyped copy in the labour ministry's list (`mrsri.ks.gov.ba/propisi`). The gazette page needs a subscription and was not read.
- **In force?** `gazette_toc.py --gazette ks` 2000 to 2026 (2026-12-26): no amendment, repeal or new labour law; the issues with an empty list are named in `meta.json`. The ministry still lists it. The doubt that comes from the end of the FBiH law 43/99 is in the notes on the act.
