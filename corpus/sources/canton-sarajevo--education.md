# Sources: Kanton Sarajevo: kindergartens, implementing acts on preschools, schools and higher education, co-financing of State institutions (the education laws themselves are in the main file).

Part of `corpus/sources/canton-sarajevo.md`, which names the other parts; moved here word for word.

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

## Kanton Sarajevo: preschool standards (MH-3180)

Read on 2027-01-01. Recipe: `scripts/corpus/ks_preschool_standards.py`; edit list `scripts/corpus/amendments/canton-sarajevo-odluka-o-pedagoskim-standardima-i-normativima-za-predskolski-odgoj-i-obrazovanje.json`. File URLs and SHA-256 are in `meta.json`.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Odluka o pedagoškim standardima i normativima za predškolski odgoj i obrazovanje (the Government) | 46/16 (17. 11. 2016), 12/21 (25. 3. 2021), 20/22 (19. 5. 2022), 35/24 (5. 9. 2024), 3/25 (23. 1. 2025) | **Ingested**, the four amendments applied; 25 articles |
| Pedagoški standardi za predškolski odgoj i obrazovanje i normative prostora, opreme, i didaktičkih sredstava … | 11/03 | Ended by 46/16 čl. 24; not searched, not ingested |
| Normativi za planiranje, projektovanje, izgradnju i namještaj ustanova za predškolsko vaspitanje i obrazovanje u SRBiH | Republički zavod za školsku izgradnju, 1978 | In use under čl. 9 st. (4) until new ones are made; not a gazette text, not searched |

- **Where.** The list of regulations of the Ministry for Upbringing and Education, `https://mo.ks.gov.ba/propisi-ministarstvo`. Each file is the gazette pages with the act.
- **Kinds of file.** 46/16 and 12/21: Type 3 fonts; the glyph table lacked eight of their drawings (bold 4, x twice, brackets, quotation mark, plus sign and slash), added from the sheet of `type3_text.py --sheet`. 20/22, 35/24 and
  3/25: a text layer, in 35/24 with ĉ, Ĉ, ţ, Ţ, Ċ for č, Č, ž, Ž, đ.
- **Layout.** Lists of 46/16 print labels as '(4)' three columns in and continue lines with '(1) ovog člana', so `split_articles` would take them for paragraphs; the recipe goes by the position of the label.
- **Amendment check.** Act lists of 2016 to 51/26 (`gazette_toc.py --gazette ks`; PREDŠKOLSK, PEDAGOŠK, STANDARD, NORMATIV): the four amendments and no repeal. No list for 28/16, 29/16, 20/17, 28/17, 40/17, 28/18,
  43/18, 8/19, 3/21; 12/21 cites the decision with 46/16 alone.

## Kanton Sarajevo: implementing acts on preschools and schools (MH-3008)

Read on 2026-12-29. Titles and numbers from the inventory `documentation/tier2/mh-2791.md` and the act lists; texts from the list of regulations of the Ministry for Upbringing and Education,
`https://mo.ks.gov.ba/propisi-ministarstvo?page=0` … `12`. Recipe: `scripts/corpus/ks_school_bylaws.py` (data: `ks_school_bylaws_data.py`; forms printed as images, transcribed:
`scripts/corpus/transcribed/canton-sarajevo-school-bylaws-forms.txt`; edit lists: `scripts/corpus/amendments/canton-sarajevo-<slug>.json`). File URLs and SHA-256 are in each `meta.json`.
The table shows the state of that day; the preschool standards (MH-3180) have been ingested since, section above.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Pravilnik o izricanju odgojno-disciplinskih mjera u osnovnim i srednjim školama | 33/24, 51/24, 15/25 | **Ingested**, amendments applied |
| Pravilnik o vođenju evidencije o neprihvatljivim oblicima ponašanja … | 33/24, 3/25 | **Ingested**, with the annexes of 3/25 |
| Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u osnovnim i srednjim školama | 8/25 | **Ingested** |
| Pravilnik za prijem radnika u radni odnos u osnovnim i srednjim školama … | 8/25, 37/25, 16/26 | **Ingested**, amendments applied |
| Pravilnik o uvjetima za upis učenika u prvi razred osnovne škole | 19/25 | **Ingested** |
| Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo (the Government) | 11/25, 37/25 | **Ingested**, amendment applied |
| Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava … | 10/25, 29/26 | **Ingested**, amendment applied |
| Pravilnik o inkluzivnom obrazovanju | 37/25, 14/26 | **Ingested**, amendment applied |
| Pedagoški standardi i normativi za odgoj i obrazovanje u osnovnoj i srednjoj školi | 3/25, 29/25 | Ingested in MH-3179, below |
| Odluka o pedagoškim standardima i normativima za predškolski odgoj i obrazovanje | 46/16, 12/21, 20/22, 35/24, 3/25 | Found, not ingested: MH-3180. 46/16 and 12/21 are set in Type 3 fonts (`scripts/corpus/type3_text.py`, glyph table `ks-sluzbene-novine-type3.json`) |
| Pravilnik o formi i sadržaju javnih isprava u obrazovanju odraslih | 12/26 | **Ingested** in MH-3181, last section |
| Pravilnik o stručnom nadzoru u predškolskim ustanovama | 42/26 (22. 10. 2026) | **Unavailable**: title only, see below |

- **Not found: 42/26.** The act list of the issue names it. Searched: all 13 pages of the Ministry's list and the site's own search; the title filter of `propisi.ks.gov.ba` (no result); two web
  searches. sluzbenilist.ba gives the issue's text to subscribers only.
- **Amendment check.** Act lists of 2024 to 51/26 (24. 12. 2026), `gazette_toc.py --gazette ks`: no repeal and no further amendment of any act in the table.
- **Kinds of file.** The Ministry's files are single gazette pages with a text layer in Unicode, in tightly justified columns: a gap of 0.12 of the font size separates words. The forms of 8/25,
  10/25 and 37/25 are images. The Ministry's page also lists the Government's consents to the admission rulebook; they hold no rules.
- **Education inspection.** 51/25 (25. 12. 2025) publishes 'Zakon o stavljanju van snage Zakona o prosvjetnoj inspekciji': the canton had such a law until then, contrary to MH-2791. Both texts were read in MH-3009 (last section).
- **Other acts of the Ministry seen in the act lists, not in the corpus**: profile and qualifications of teachers 9/25, 14/25, 48/25, 27/26; EMIS 35/25, 46/25; school boards 46/24, 3/25; register
  of schools 14/25; trips and excursions 34/24, 10/25, 45/25; measures of support 33/24; supervision 43/24; instruction on exclusion from secondary school 2/25;
  preschool documentation 22/16, 27/24, 38/24; food in schools 10/24.

## Kanton Sarajevo: acts on higher education (MH-3009)

Recipe: `scripts/corpus/ks_higher_education.py` (addresses and SHA-256 in FILES). Searched on 2026-12-29.

| Act | Gazette | Source and status |
|---|---|---|
| Normativi i standardi za obavljanje djelatnosti visokog obrazovanja | 41/26 (15. 10. 2026), pp. 12–23 | **Ingested.** unsa.ba, `2026-10/Normativi i standardi - 15. 10. 2026..pdf`: glyphs drawn as outlines, no text layer; read with the table `outline_glyphs/ks-sluzbene-novine-41-26.json`, tables by hand |
| Pravilnik o stjecanju i korištenju akademskih titula … | 46/23, 3/24, 26/24, 41/24 | **Ingested without 26/24.** 46/23 and 41/24 on unsa.ba (46/23 with a text layer for the articles), 3/24 on mon.ks.gov.ba (scan). The lists of titles are left out |
| Pravilnik o postupku osnivanja … Registar akreditovanih visokoškolskih ustanova … | 46/23 | **Ingested.** unsa.ba, text layer; the form is an image, transcribed |
| Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa | 48/23, 21/25 | **Ingested as published in 48/23**; 21/25 not found. Text layer in the copy of the International University of Sarajevo (sdo.ius.edu.ba); the Ministry's copy is an image |
| Zakon o privremenom preuzimanju sufinansiranja institucija kulture i obrazovanja čiji je osnivač BiH | 17/24 (3. 5. 2024) | **Ingested.** mks.ks.gov.ba, scan, transcribed; checked against the bill on skupstina.ks.gov.ba (`2024-08/zakon_preuzimanje_institucija_kulture_hitni_postupak.pdf`) |
| Zakon o prosvjetnoj inspekciji | 9/00 (27. 4. 2000), pp. 11–12 | **Not ingested: repealed** by the Zakon o stavljanju van snage Zakona o prosvjetnoj inspekciji, 51/25 (25. 12. 2025; Broj 01-02-57282/25), in force on the eighth day from publication, 2. 1. 2026. Both texts were read: 9/00 on mon.ks.gov.ba (`2022-07/Zakon o prosvjetnoj inspekciji.pdf`; the Ministry's list still carries it), a scan, 10 articles; 51/25 on mo.ks.gov.ba (`2026-01/Zakon o stavljanju van snage Zakona o prosvjetnoj inspekciji SNKS 51 25.pdf`) |

**Unavailable: two amending rulebooks.** No agent need look for them again without a new source.

- *Pravilnik o dopuni Pravilnika o stjecanju i korištenju akademskih titula …*, 26/24 of 4. 7. 2024. It added čl. 10 st. (3); 41/24 shows this ('iza stava (3) dodaje se stav (4)').
- *Pravilnik o izmjeni i dopunama Pravilnika o akreditaciji …*, 21/25 of 29. 5. 2025. Its content is unknown.
- Searched: the Ministry's list of regulations (`mon.ks.gov.ba/propisi?page=0` … `3`: only 46/23, 3/24, 41/24 and 48/23); the University's list (`unsa.ba/o-univerzitetu/propisi/propisi-kantona-sarajevo`), its pages on both rulebooks
  and on accreditation (`/o-univerzitetu/kvalitet-na-unsa/evaluacija-i-akreditacija`); a University talk on accreditation of March 2026, which cites 48/23 alone; the document lists of the Faculty of Agriculture and Food Sciences and the Faculty of Philosophy;
  `propisi.ks.gov.ba` (search by title: no hit); web searches with title and number. `sluzbenilist.ba` and `sllist.ba` give the titles and ask for a login for the text.

**The list of titles (Spisak)**, the annex of the titles rulebook: 46/23 (about 50 pages, mostly images), changed by 3/24, replaced by 41/24 (55 pages, scan) and by 43/25 (30. 10. 2025), corrected in 5/26 (5. 2. 2026). Tables of titles by study programme, not ingested.

**Act lists read** (`gazette_toc.py --gazette ks`, 2004 to 51/26, titles on education, universities, students, science, textbooks, inspection). The page lists no act for: 2005/012; 2006/015; 2007/009; 2008/018; 2009/014, 015, 017; 2010/031; 2013/014; 2014/026 to 053 (for some of them it gives a few acts, not a list that is surely complete);
2015/005, 027, 036 to 043, 045, 046, 049; 2016/028, 029; 2017/020, 028, 040; 2018/028, 043; 2019/008; 2021/003. The other issues were read. The education laws of 2004 to 2016 in them are in the corpus (preschool 26/08, student organisation 11/10, adult education 40/15, research 26/16)
or repealed (primary, secondary and higher education laws of 2004 to 2015); no other law in force was found; for the issues named, and the second half of 2014 above all, that is not conclusive. Laws before 2004 are not in any list.

**Found, not ingested** (filed as MH-3176; what became of each: next section):

| Act | Gazette | Where |
|---|---|---|
| Pravilnik o sadržaju i izgledu, načinu vođenja matičnih knjiga i evidencije o izdatim diplomama | 46/23 | unsa.ba `2024-01/Pravilnik maticne knjige i evidencije.pdf`, text layer, 21 pages |
| Pravilnik o sadržaju javnih isprava koje izdaju visokoškolske ustanove | 46/23, 3/24 | unsa.ba `2024-01/Pravilnik o sadrzaju javnih isprava.pdf`, text layer, 41 pages with forms; 3/24 on mon.ks.gov.ba (`2024-02/Pravilnik o dopunama Pravilnika o sadrzaju javnih isprava 2024_0.pdf`), scan |
| Pravilnik o priznavanju inostranih visokoškolskih kvalifikacija | 51/17, 20/20 | mon.ks.gov.ba `2022-10/Pravilnik o priznavanju IVK - MONKS.pdf` (scan, 6 pages) and `2022-10/Izmjene pravilnika o IVK.pdf` (text layer) |
| Pravilnik o registru studentskih organizacija | 47/14 | mon.ks.gov.ba `2022-12/Pravilnik o registru student.org_.KS_.pdf`, Latin YU font |
| Pravilnik o internim procedurama sufinansiranja institucija iz oblasti kulture i obrazovanja čiji je osnivač BiH | 2026, not a gazette copy | mon.ks.gov.ba `2026-03/`, scan; carries out the law 17/24 |
| Pravilnik o jedinstvenom informacionom sistemu visokoškolske ustanove | 23/19 | act list only |

Left out as acts of one institution or on one year's money: the University's own-revenue rulebook (7/16, 37/17), decisions on costs and fees, enrolment, the student centre. Collective agreements in higher education (10/24, 27/26) belong to labour.

## Kanton Sarajevo: pedagogical standards for primary and secondary schools (MH-3179)

Recipe: `scripts/corpus/ks_school_standards.py` (addresses and SHA-256 in TEXTS). Searched on 2027-01-01.

| Act | Gazette | Source and status |
|---|---|---|
| Odluka o pedagoškim standardima i normativima za odgoj i obrazovanje u osnovnoj i srednjoj školi | 3/25 (23. 1. 2025) | **Ingested.** mo.ks.gov.ba, `2025-01/Pedagoški standardi i normativi … SNKS 3 25.pdf`: 103 gazette pages with a text layer, tables with ruling lines |
| Odluka o izmjeni i dopuni … | 29/25 (24. 7. 2025) | **Applied** (rows 1.9. and 1.9.a. of `Prilog I.1`). mo.ks.gov.ba, `2025-08/Odluka o izmjeni i dopuni … SN kS 29 25.pdf`: most glyphs drawn as outlines, transcribed |
| The two decisions of 2024, for primary and for secondary schools | 10/24, 21/24, 35/24 | Not ingested: repealed by čl. 3 from 1. 9. 2025 |

`gazette_toc.py --gazette ks --from 2025 --to 2026` (titles with pedago…, standard, normativ): every issue of 2025 (52) and 2026 (51) read; only 3/25 and 29/25 concern the act.

## Kanton Sarajevo: adult education rulebooks (MH-3181)

Recipe: `scripts/corpus/ks_adult_education_bylaws.py` (addresses and SHA-256 in ACTS). Read on 2027-01-01.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Pravilnik o formi i sadržaju javnih isprava u obrazovanju odraslih | 12/26 (26. 3. 2026) | **Ingested**: 32 articles, 14 forms |
| Pravilnik o sadržaju i načinu vođenja i čuvanja andragoške dokumentacije i evidencije | 12/26 (26. 3. 2026) | **Ingested**: 52 articles, 20 forms |
| The two rulebooks of the same names | 3/22 | Repealed by the two above (čl. 31, 51); not ingested |
| Odluka o standardima i normativima za realizaciju programa obrazovanja odraslih | 32/16, 27/21 | Found on the Ministry's list (`2024-06/odluka_o_standardima_…_32_16.pdf`, `…_snks_27_21.pdf`), not ingested: MH-3492 |

- **Where.** The Ministry's list, `https://mo.ks.gov.ba/propisi-ministarstva`; files under `2026-03/`. The gazette pages have no text layer: letters drawn as outlines (glyph table
  `outline_glyphs/ks-sluzbene-novine-12-26.json`, 170 shapes), forms as images (`transcribed/canton-sarajevo-adult-education-forms.txt`).
- **Amendment check.** Act lists of 2026 to 51/26 (`gazette_toc.py --gazette ks`; ODRASLIH, ANDRAGO): no amendment or repeal.

## Kanton Sarajevo: student records, public documents, student organisations, co-financing procedure (MH-3176)

Recipe: `scripts/corpus/ks_higher_education.py` (keys `records`, `documents`, `students`, `procedures`; addresses and SHA-256 in FILES). Read on 2027-01-01.

| Act | Published | Source and status |
|---|---|---|
| Pravilnik o sadržaju i izgledu, načinu vođenja matičnih knjiga i evidencije o izdatim diplomama | 46/23 (2. 11. 2023) | **Ingested** from unsa.ba, text layer; the forms (images) are left out |
| Pravilnik o sadržaju javnih isprava | 46/23, 3/24 | **Ingested**, amendment applied. 46/23 on unsa.ba, text layer, forms (37 pages of images) left out; 3/24 on mon.ks.gov.ba, a scan of a printout of the gazette's web page |
| Pravilnik o registru studentskih organizacija na području Kantona Sarajevo | 47/14 (27. 11. 2014) | **Ingested** from mon.ks.gov.ba: Latin YU font, word gaps from 0.08 em; the three forms are images stored upside down, transcribed |
| Pravilnik o internim procedurama sufinansiranja institucija … čiji je osnivač BiH | Broj 27-11-1010/26 of 12. 3. 2026 | **Ingested** from mon.ks.gov.ba (`2026-03/`), a signed scan of 2 pages. **Not published in the gazette**: its čl. 10 asks for publication on the Ministry's website only, and no act list of 2026 names it |
| Pravilnik o priznavanju inostranih visokoškolskih kvalifikacija | 51/17, 20/20 | **Not ingested: repealed** by čl. 179 st. (1) c) of the Zakon o visokom obrazovanju (36/22), from 16. 9. 2022. Both texts were read (scan of 51/17, pp. 295–300; 20/20, pp. 13–14, changes two time limits from 7 to 15 days). The Ministry's list still carries them |
| Pravilnik o jedinstvenom informacionom sistemu visokoškolske ustanove | 23/19 | **Unavailable, and repealed** by čl. 179 st. (1) b) of the same law. Searched: the Ministry's list (`mon.ks.gov.ba/propisi?page=0` … `4`), one web search with title and number. No need to look again |

- **Recognition since 2022.** Čl. 82 st. (6) of the law leaves the procedure to a rulebook of each institution. Those of the University of Sarajevo (Senate, 27. 10. 2022) and the International University of Sarajevo
  (10. 10. 2022) came up in a web search (ff.unsa.ba, ius.edu.ba; not read); acts of one institution, left out. Čl. 12 of the rulebook on public documents and čl. 47 of the rulebook on records still set the content of the
  decision on recognition and of its register.
- **Amendment check.** Act lists of 2014 to 51/26, `gazette_toc.py --gazette ks` (DIPLOM, MATIČN … KNJIG, JAVNIH ISPRAVA, STUDENTSK, INOSTRANIH, INTERNIM PROCEDUR, SUFINANSIRANJ): of the four acts ingested only 3/24 amends one; no repeal. The issues whose
  page lists no act are those named in the section of MH-3009 (for 47/14 above all the rest of 2014 and thirteen issues of 2015 are not conclusive).
