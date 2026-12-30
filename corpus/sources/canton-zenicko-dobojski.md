# Sources: Zeničko-dobojski kanton

Records of the sources of particular acts of Zeničko-dobojski kanton (`canton-zenicko-dobojski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-zenicko-dobojski--police-and-pay.md`: internal affairs, police and pay.
`corpus/sources/canton-zenicko-dobojski--education.md`: education bylaws found by survey, to ingest.
`corpus/sources/canton-zenicko-dobojski--health.md`: health insurance bylaws found by survey, to ingest.

## ZDK: education, health care, internal affairs, spatial planning and construction (MH-175, MH-177, MH-179, MH-181)

One section for the canton's sweeps, as `corpus/SOURCES.md`, which held the index until MH-768, had room for few index rows (its size is capped; as for HNK, MH-206, and ŽZH, MH-211; merged by MH-220); each issue's record is a subsection, unchanged.

### ZDK: education laws (MH-175)

Roadmap phase 5, Zeničko-dobojski kanton, education. Recipe: `scripts/corpus/zdk_education.py`; edit list
`scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-visokom-obrazovanju.json`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnoj školi | Službene novine ZDK 3/18 (item 30) | **Ingested**, as adopted (no amending act) |
| Zakon o srednjoj školi | 9/17 (item 268) | **Ingested**, as adopted (no amending act) |
| Zakon o visokom obrazovanju | 12/22 (item 316), 15/24 – autentično tumačenje (item 667), 5/25 (item 202), 12/26 (item 471), 19/26 (item 765) | **Ingested**, the three amending laws applied (53 edits) |
| Zakon o predškolskom odgoju i obrazovanju (7/10, 8/12), Zakon o obrazovanju odraslih (amended 13/18), Zakon o naučnoistraživačkoj djelatnosti (11/17), Zakon o Javnoj ustanovi Univerzitet u Zenici (6/05 … 6/16, 9/17) | seen in the registers, not read | Not ingested: outside "primary, secondary and higher education"; filed as a follow-up |

Files: the Bosnian edition of each whole issue, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`
(listing: `https://zdk.ba/preuzimanja/sluzbene-novine`, one link per issue and edition, 1996–2026, named
`slzdk-NN-YYYY-bs` / `-hr`, also `slzdk-hronoloski-registar-YYYY-bs`): 9/17 fileId 7435, 3/18 7453, 12/22 7651, 15/24 7755,
5/25 7787, 12/26 7856, 19/26 7872 (91 MB, many scanned pages). 13/26 is named `slzdk-13-2026-bs-1`. The server sends no
Content-Length; a plain HTTPS request with a browser-like user agent works.

How the current versions were found: the yearly chronological registers ('Hronološki registar', a PDF per year on the
same listing) for 2007–2025 were read as text (those of 2004, 2005, 2013 and 2014 have no text layer; 2006 is not posted)
and searched for every act whose title names primary, secondary or higher education, also with the words run together
(the registers print titles in narrow columns, 'ZAKON O SREDNJOJ' / 'ŠKOLI 9 1303'); the text of every issue of 2026
(1/26–29/26) was searched for the laws' titles, and the text of every issue of 2017–2025 (195 issues) for amending laws,
authentic interpretations and judgments naming them (found: only the acts applied here, amendments of the replaced laws,
and work-programme items in 4/19, 10/19, 4/20 and 4/25). The registers 2017–2025 list the new primary law (3/18, which repeals
'5/04, 20/07, 9/11 i 4/14'), the secondary law (9/17) and the higher education law (12/22, which repeals '6/09, 9/13,
13/13, 4/15, 5/18, 04/19, 19/20 i 15/21'), the interpretation 15/24 and the amending law 5/25; 12/26 and 19/26 are in the
2026 issues. The bylaws of 2026 cite the primary law as 'broj: 3/18', the secondary as 'broj: 9/17' and the higher
education law as '12/22, 15/24 - Autentično tumačenje, 5/25, 12/26 i 19/26' (15/26, 20/26, 22/26).

Quirks:

- **Paragraph numbers as pictures (12/22).** The issue prints the paragraph numbers of the higher education law, '(1)' to
  '(9)', as small images (a Word picture bullet: 96 distinct 31 × 26 pixel images with soft masks, drawn 415 times), and a
  space in ArialMT after each; the text layer has no number. `zdk_education.PictureReader` replaces each image by a marker
  where the page draws it; the markers are numbered in each article in order; every distinct image got one number, and a
  sheet of the images grouped by number showed each prints it (`zdk_education.PICTURES`, by SHA-256 of pixels and mask).
  Some paragraphs carry no picture (čl. 57 ¶3, čl. 138): kept as paragraphs of their own. The amending laws print their
  numbers as text.
- **Word division.** The gazette divides words at line ends ('kompe-' / 'tencija') and also breaks compounds after their
  hyphen ('Zeničko-' / 'dobojskog'). The recipe keeps a line-end hyphen where the act prints the compound with its hyphen
  inside a line, drops it where it prints the joined word, and decides the rest from lists read on the page.
- **Wrong code points (3/18).** Some fonts draw č, Č, ž, Ž, đ as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' (as the USK issues before 2023).
- **Line by line text layer (9/17).** Every printed line is a line of its own in the text layer; paragraphs are rejoined by
  the USK rules, with lists lettered 'ab)', 'a.' and lines starting with a number continuing a citation handled in the
  recipe. 9/17 also draws each page's number once more on a line of its own low on the page (dropped).
- The registers and the 2026 bylaws also show other education laws of the canton (preschool 7/10 with 8/12; adult
  education with an amending law 13/18; Zakon o naučnoistraživačkoj djelatnosti 11/17; the University of Zenica law,
  amended 9/17): not ingested here.

### ZDK: health care laws (MH-177)

Roadmap phase 5, Zeničko-dobojski kanton, health. Recipe: `scripts/corpus/zdk_health.py` (reads the issues with
`usk_education.py`'s functions); edit list
`scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-osnivanju-javne-ustanove-institut-za-zdravlje-i-sigurnost-hrane-zenica.json`
(15 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o uvjetima koje treba ispunjavati kantonalna bolnica | Službene novine ZDK 7/20 (item 162, pp. 478–; Assembly, 10. 4. 2020, Broj: 01-02-5376/20; 'u vezi' čl. 100 of the FBiH Zakon o zdravstvenoj zaštiti) | **Ingested**; no amending law; 54 articles, 124 norms |
| Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica | 5/15 (item 196, p. 489; Assembly, 16. 7. 2015, Broj: 01-02-14476/15), 10/18 (item 205, p. 913; Zakon o izmjenama i dopunama, 28. 6. 2018, Broj: 01-02-10664/18) | **Ingested**, 10/18 applied (čl. 2 st. (3), čl. 8, čl. 9 st. (3) and (4), čl. 13); 46 articles, 229 norms. The Institute is the cantonal institute of public health (successor of the Zavod za javno zdravstvo ZDK, čl. 3) and the cantonal veterinary and plant health institute |
| Zakon o uvjetima koje treba ispunjavati kantonalna bolnica | 4/17 (item 118, p. 385) | Not ingested: repealed by 7/20 čl. 53 |
| Zakon o Javnoj ustanovi Kantonalna bolnica; Zakon o Javnoj ustanovi Kantonalni zavod za javno zdravstvo | 11/97, 2/98 (both) | Not ingested: repealed by the Zakoni o prestanku važenja 11/12 (items 262, 263; read); the Assembly then took over the founder's rights by decisions (11/12, items 264 and following), and the institute's decision was repealed by 5/15 čl. 45 |
| Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje | 11/97, 2/98, 11/98 (as later acts cite it) | Not ingested: health insurance, not health care (as MH-168 left the TK insurance institute's law); filed as a follow-up. 1997–1998 issues are scans, not read |

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`, the gazette archive at
https://zdk.ba/preuzimanja/sluzbene-novine, which lists every file with its id): 7/20 Bosnian edition fileId 7555
('slzdk-07-2020-bs'), 5/15 fileId 7369 ('slzdk-05-2015-bs'), 10/18 fileId 7469 ('slzdk-10-2018-bs'); each issue is also
posted in the Croatian edition ('…-hr', the next lower id). The PDFs have a text layer whose fonts map č, Č, ž, Ž and đ to
'ĉ', 'Ĉ', 'ţ', 'Ţ' and 'Ď' or 'Ċ' (corrected by the recipe). 5/15 and 10/18 divide words at a line end ('zako-' / 'nom');
7/20 does not: the recipe drops the hyphen of each division and keeps that of each compound, read from the issue itself
or listed in the recipe (`zdk_health.dehyphenate`).

How the current versions were found: the archive's yearly chronological registers ('slzdk-hronoloski-registar-YYYY',
1997–2025, no register for 2006) searched for law titles (also printed 'Z A K O N') with 'zdravstv', 'zdravlj', 'bolnic',
'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'klini', 'ovisn', 'institut', 'zavod', 'preuzim',
'osniva'; the registers of 1997–2005, 2013 and 2014 are scans without a text layer (JBIG2 images, no OCR on the runner),
so for 2013 and 2014 the text of every issue (1/13–15/13, 1/14–9/14) was searched instead. The text of every issue of
2012–2026 in the archive (Bosnian edition, to 29/26; all with a text layer) was searched for law titles in the tables of
contents and for citations of cantonal laws ('Zakon o … („Službene novine Zeničko-dobojskog kantona" …') with the same
words: the only cantonal health laws cited are the two ingested, the two repealed in 2012 and the insurance institute's
law. Not searchable: the issues of 2006 except 10/06 and the registers of 1997–2005 (scans); a law of those years still
in force would be cited by later acts, and none is. Health care in the canton is otherwise governed by the FBiH laws
(the hospital law is adopted under čl. 100 of the Zakon o zdravstvenoj zaštiti 46/10, 75/13) and by Assembly and
Government decisions (founder's rights of the health institutions, lists of medicines), not laws.

The site as a whole (read 2026-12-20; the general row for the canton in `corpus/SOURCES.md` is kept as MH-52 wrote it):
the archive page lists every file of Službene novine ZDK with its id and name, the Bosnian and the Croatian edition of
each issue from 1996 to 29/26, and the chronological register of each year 1997–2025 (none for 2006). The issues of
2012–2026 read here have a text layer; the issues of 2006 (but 10/06) and the registers of 1997–2005, 2013 and 2014 are
scans (JBIG2 images) that `pdf_text.py` cannot read; the issues of 2007–2011 were not opened (their registers have a
text layer and were read). The Ministry of Health's download page (`/downloads/category/59-zdravstvo`, sub-category
'Pravilnici') holds bylaws only (the Ministry's rulebook on its health council and federal rulebooks); the 'Propisi'
list (`/preuzimanja/propisi/category/2-zakoni-i-drugi-propisi`) holds no health law.

### ZDK: spatial planning and construction (MH-181)

Roadmap phase 5, Zeničko-dobojski kanton, spatial planning and construction. Recipe: `scripts/corpus/zdk_spatial.py`
(reads the issues with `zdk_education.py`); edit list
`scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-prostornom-uredjenju-i-gradjenju.json` (1 edit). Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju i građenju | Službene novine ZDK 17/23 (item 592; Assembly, 14th session, 7. 11. 2023), 12/26 (item 474, Zakon o dopuni: čl. 9 st. (2) new tač. h), solar power plants on agricultural land) | **Ingested**, the amending law applied; 194 articles, 1 497 norms. One law for both fields; čl. 193 repeals the law of 1/14 and 4/16 |
| Zakon o prostornom uređenju i građenju | 1/14, 4/16 (register 2016, item 8: 'ZAKON o izmjenama i dopuni …') | Not ingested: repealed by 17/23 čl. 193; its bylaws apply until replaced where they do not contradict 17/23 (čl. 191 st. (2)) |
| Zakon o prostornom uređenju (2/04, 2/08), Zakon o građenju (1/05, 2/08, 15/09, 13/11) | registers 2008, 2009, 2011 | Not ingested: repealed by the law of 1/14 (its čl. 190, read in issue 1/14, fileId 7341) |
| Odluka o legalizaciji bespravno izgrađenih građevina i bespravnih zahvata (18/19, amended 1/22) | registers 2019, 2022 | Not ingested: an Assembly decision, not a law; 17/23 čl. 190 st. (2) keeps it for legalisation requests filed by 15. 10. 2022. An earlier Odluka o legalizaciji (register 2007) |

Files: the Bosnian edition of each whole issue on zdk.ba (as for MH-175): 17/23 fileId 7715 (`slzdk-17-2023-bs`, 1.9 MB,
SHA-256 `697bef3d331e1a6f19f2385ad9f58eef6c1ca8a078501b60bae89ed7fa08bc7f`), 12/26 fileId 7856 (`slzdk-12-2026-bs`,
SHA-256 `eccc05e563486678abd6718f572f12739154233badf9cc51c62035f9f095f85f`).

How the current version was found: the yearly chronological registers on zdk.ba (1997–2025; those of 1997–2005, 2013 and
2014 have no text layer, 2006 is not posted) searched for law titles with 'prostorn', 'građen', 'gradnj', 'građevin',
'urbanis', 'legaliz' and 'izgrađen' (and the forms with the wrong code points 'Ċ', 'ĉ'): the 2023 register lists the law
(Assembly item 11, 17/23 page 1201), the registers 2024 and 2025 no act amending it. The text of every issue of 2023–2026
(1/23 to 29/26, 100 issues) searched for 'prostornom uređenju i građenju': 17/23, the amending law 12/26, and acts made
under the law or citing it as 'broj: 17/23' (12/24 item 514, 26/24, 24/25, 12/26 item 475, 26/26); also the Government's
work programme 3/23 (the law as a planned item) and an emergency plan in 18/25 that still cites the old law '1/14 i 4/16'.
No other amending law, authentic interpretation or judgment. Not read: the issues after 29/26.

Quirks: some paragraph numbers ('(1)' to '(11)'; čl. 94, 112, 142, 172 and others) are set in a Symbol font whose text
layer gives Private Use Area code points (U+F028 '(', U+F029 ')', U+F030–U+F039 digits): translated before the lines are
joined. The penal provisions (čl. 168–186) print no article titles, so their first paragraph '(1) …' is not read as a
heading. The gazette divides two words at a line end ('dokume-nata', 'posto-jećih', each also printed joined) and breaks
twenty compounds after their hyphen (kept; fifteen listed in the recipe, read on the page, five also printed inside a
line). The citation 'član 73. stavovi' / '(1) i (3)).' in čl. 168 st. (1) is broken before the paragraph number and rejoined.

## ZDK: preschool, adult education and research laws (MH-744)

Roadmap phase 5, Zeničko-dobojski kanton, education (follow-up of MH-175). Recipe: `scripts/corpus/zdk_education.py`
(the MH-175 recipe, extended); edit lists `scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-obrazovanju-odraslih.json`
(37 edits) and `…-zakon-o-naucnoistrazivackoj-djelatnosti.json` (2 edits). Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju | Službene novine ZDK 12/26 (item 473; Assembly, 51st session, 20. 5. 2026, Broj: 01-02-10262/26; in force 6. 6. 2026) | **Ingested**, as adopted (no amending act to 29/26); 87 articles, 404 norms. A new law: its čl. 86 repeals the law of 7/10 and 8/12 |
| Zakon o predškolskom odgoju i obrazovanju | 7/10 (register 2010, item 7), 8/12 (Zakon o izmjenama i dopuni, register 2012, item 9) | Not ingested: repealed by 12/26 čl. 86 (the issue named in the MH-744 issue text) |
| Zakon o obrazovanju odraslih | 5/14 (item 376; Assembly, 60th session, 13. 8. 2014; in force 8. 11. 2014, applies from 1. 4. 2015), 13/18 (item 346, Zakon o izmjenama i dopunama; in force 5. 10. 2018) | **Ingested**, the amending law applied; 60 articles (čl. 20a, 42a–42e inserted), 261 norms |
| Zakon o naučnoistraživačkoj djelatnosti | 11/17 (item 336; Assembly, 47th session, 20. 9. 2017; in force 7. 10. 2017), 16/22 (item 458, Zakon o izmjenama; in force 3. 9. 2022) | **Ingested**, the amending law applied; 45 articles, 248 norms. Čl. 44 repeals the law of 03/99 |
| Zakon o Javnoj ustanovi Univerzitet u Zenici (6/05 … 6/16, 9/17) | registers | Not ingested: the University's founding law, outside this issue (as MH-175 noted) |

Files: the Bosnian edition of each whole issue on zdk.ba (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`,
listing `https://zdk.ba/preuzimanja/sluzbene-novine`): 5/14 fileId 7349 (SHA-256 `c2bd922e68c4afec47904a24f46b89b8606bc0aeb293d80727929a66df473b29`),
13/18 7475 (`758894b77e95796eea4f2f2e9b5384f8a707486b9e161bac0910ffa333edac2a`), 11/17 7439
(`ec70fa5f0bdde57e72ccbcce50e1f5a2d2f3613f261b2bb510a081145c4c14d7`), 16/22 7659
(`edf6ea42f258eb739b6081c47e11f036739e6f1c70da06352282edc049cac72a`), 12/26 7856 (the MH-181 file,
`eccc05e563486678abd6718f572f12739154233badf9cc51c62035f9f095f85f`).

How the current versions were found: the yearly chronological registers 2007–2025 (text layers except 2013 and 2014)
searched for law titles with 'predškol', 'odrasl', 'naučnoistraž' and 'istraživačk', the words also run together across
line breaks: 2010 lists the preschool law 7/10, 2012 its amending law 8/12, 2017 the research law 11/17, 2018 the adult
education amending law 13/18, 2022 the research amending law 16/22. The base adult education law is in no register with a
text layer: the text of every issue of 2013 and 2014 was searched and found it in 5/14 (the work programmes 2/13 and 2/14
list it as planned). The text of every issue of 2026 (1/26–29/26) holds the new preschool law 12/26 (the work programme
5/26 lists it; 6/26 still cites '7/10 i 8/12'), and the decisions 19/26 and 22/26 cite the research law as '11/17 i
16/22'. The text of every issue of 2015–2025 (223 issues) was searched for amending laws and citations: the adult
education law is cited '5/14' and, after 2018, '5/14 i 13/18'; the research law '11/17 i 16/22' (and the repealed
'03/99'); the work programme 14/17 lists the adult education amending law. Not read: the issues after 29/26.

Quirks:

- **No 'Član 1.' (5/14).** The two lines between 'DIO I. OPĆE ODREDBE' and '(Predmet Zakona)' are blank in the issue
  (spaces only in the text layer, no image there); the recipe supplies 'Član 1.' (`insert`). The signature begins with
  'ZAMJENIK' on the line above 'Broj:' (`signature_above`).
- **Wrong code points (5/14, 11/17, 13/18).** č, Č, ž, Ž, đ drawn as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'; corrected, also in the
  amending law's text that each edit's inserted words are checked against.
- **Word divisions inside a line (11/17).** About fifty hyphens of the source file stand inside printed lines
  ('dje-latnosti', 'tehnološ-kog', 'naučnoistraži-vačke'): joined word by word (`inline_divided`, read on the page); the
  compounds the act prints with a hyphen ('naučno-istraživački' beside 'naučnoistraživački', 'istraživačko-razvojni')
  are kept. 5/14 and 13/18 divide words at line ends (decided word by word; 13/18's divisions joined before the edits'
  check, `divides`).
- **Items joined by the layout step (12/26).** Čl. 3 item 'ab)' is printed with no space after its label and item
  'ae)' begins page 1282: both had been joined to the item before and are split again (`breaks`).
- Čl. 16 of the research law ends its list at item m) with a semicolon (as printed, read on the page).

## ZDK: University of Zenica law (MH-745)

Roadmap phase 5, Zeničko-dobojski kanton, higher education (follow-up of MH-175). Recipe: `scripts/corpus/zdk_education.py`;
edit list `scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-javnoj-ustanovi-univerzitet-u-zenici.json` (12 edits). Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o Javnoj ustanovi Univerzitet u Zenici – Prečišćeni tekst | Službene novine ZDK 1/18 (item 4, p. 121; Legislative Commission, 16. 1. 2018, Broj: 01-02-494-1/18; of 6/05, 11/06, 6/09, 10/11, 16/11, 15/12, 13/13, 6/16, 9/17, 13/17) | **Ingested**, the base text |
| its amending laws | 10/18 (item 206), 13/21 (item 372), 12/26 (item 472) | **Applied**; 45 articles (čl. 18 deleted), 227 norms |
| the original law and its ten amending laws 6/05 … 13/17 | registers; 6/05 and 11/06 are scans | Not ingested: consolidated by 1/18 |

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`): 1/18 fileId 7449 (SHA-256
`6ad92a26e4c3c257ef186d64683becd81b00f0a79d2cf829287225964ba0566f`), 10/18 7469
(`17693328b80c1309aecc1491baf49d7b2d8abf575502ff2c7a69fdfe655d2666`), 13/21 7613
(`820b734dcd2d8698bd6741f05ced1f5d21ccc834bcea52c79bee86c87788ea05`), 12/26 7856 (the MH-181 file,
`eccc05e563486678abd6718f572f12739154233badf9cc51c62035f9f095f85f`).

How the current version was found: the yearly chronological registers 2007–2025 (text layers except 2013 and 2014) searched
for law titles with 'Univerzitet': they list 6/09, 10/11, 16/11, 15/12, 6/16, 9/17, 13/17, the consolidated text 1/18, 10/18
and 13/21, and none in 2022–2025. The text of every issue of 2017–2026 on the site (225 issues, to 29/26) searched for the
law's title found one more, 12/26, and the citations: '1/18 i 10/18' in 2019 and 2020 (18/19 to 23/20), '1/18 - Prečišćeni
tekst, 10/18, 13/21 i 12/26' in 17/26 and 21/26. Not read: the issues after 29/26.

Originals read in MH-842 to date čl. 21b, 21e and 28 (not ingested): 6/05 fileId 7036 (SHA-256
`a0dccbe83b514f4c3d0598a3c17d1c248fdc02262c06b9679de117cf4bdf61ca`; item 112, pp. 271–274, a scan read by eye; masthead
27. 05. 2005.) and 6/09 fileId 7171 (`bb6d60986a702f8fd31334419e22bcea04e72191be4efd0fc9e71e7630c55393`; item 80, pp. 575–580,
text layer; masthead 27.04.2009.). 10/11 (7249), 16/11 (7261), 15/12 (7295) and 6/16 (7393): the amending laws change only
čl. 6 and 12. 11/06 (a scan, 7074) was not read. 13/13 (item 432, read in
MH-903) changes čl. 19 st. 2, 21d st. 4 and 21g st. 4.

Quirks:

- **List bullets as pictures (1/18).** Every list item starts with an image (2 × 2 pixels, a 76 × 102 soft mask showing a
  round dot; 162 on the act's pages, as many as items read) and no character in the text layer. Read with
  `zdk_education.PictureReader` and written '•' (`bullets`); 12/26 prints the same bullets as a Symbol glyph (U+F0B7).
- **'Član 17.a' (1/18, 12/26).** The suffix letter follows the full stop; read as 'Član 17a.' (`letter_after_dot`).
- **Wrong code points (1/18, 10/18)**, as in the canton's other issues before 2019; corrected.
- **Line-end hyphen (10/18).** 'naučno-' / 'istraživačke' is read as one word, the law's form elsewhere; the text layer
  cannot show which was meant.

## ZDK: health insurance institute's founding law (MH-746)

Roadmap phase 5, Zeničko-dobojski kanton, health insurance (follow-up of MH-177). Recipe:
`scripts/corpus/zdk_health_insurance.py`; edit list
`scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-osnivanju-javne-ustanove-kantonalni-zavod-za-zdravstveno-osiguranje.json`
(21 edits). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje | Službene novine ZDK 11/97 (item 74, pp. 908–910; Assembly, 30. 7. 1997, Broj: 01-317/97), 2/98 (item 12, pp. 32–33; 18. 2. 1998, Broj 01-20/98), 11/98 (item 237, p. 379; 30. 6. 1998, Broj: 01-170/98) | **Ingested**, both amending laws applied; 27 articles, 81 norms |

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`): 11/97 fileId 6866
('slzdk-11-1997-bs-hr'), 2/98 fileId 6874 ('slzdk-02-1998-bs-hr'), 11/98 fileId 6883 ('slzdk-11-1998-bs-hr'); one file
holds both languages in those years. No other official copy was found: the institute's site (zzozedo.ba) only cites the
law, and its media library holds no document.

Reading the scans: each page is one /JBIG2Decode image (about 1216 x 1616 pixels, 147 dpi) coded as an immediate lossless
generic region (template 0, arithmetic coding), so nothing in it was substituted by symbol matching.
`scripts/corpus/jbig2.py` decodes it with the standard library (checked with the test sequence of ITU-T T.88 Annex H.2).
The Bosnian texts were transcribed from the renderings (`scripts/corpus/transcribed/`) and compared with the Croatian
texts of the same issues; the recipe refuses a file whose SHA-256 is not that of the file transcribed. The file of the
1998 register (fileId 6893) is cut short on the site (451 080 bytes of 467 514) and pypdf cannot open it, but its image
streams are whole and decode.

Amendment check: the lists of the Assembly's laws in the registers of 1998–2005 (scans, rendered) hold 2/98 and 11/98 and
nothing later on this law; the text of the registers of 2007–2012 and 2015–2025 and of the issues of 2007–2026 that have
a text layer (to 29/26) holds no law amending or repealing it. Not read: the issues of 2006 (scans, no register for
that year) and ten issues of 2007 (1–5, 7–10 and 14/07, scans; the 2007 register was read). Later acts cite the law as '11/97, 2/98 i 11/98'
(2008, 2016, 2019, 2022, 2024 and six times in 2026), so nothing of those years amended it. The Ministry of Justice's
registers of regulations (`https://zdk.ba/images/attachments/registar_propisa_1996__-_2015.pdf`,
`…/registar_propisa_1996-2017.pdf`; a list by subject with gazette numbers) print '11/07, 2/98 i 11/09' and '11/97, 2/98 i
11/09': misprints, as neither the registers nor the text of those issues has such a law.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found, and none cited. Searched on 2026-12-23.

- The higher education law čl. 155 names the 'Zakon o ustanovama („Službeni list RBiH“, broj: 6/92, 8/93 i 13/94)', and so did the bill of the law founding the Institute for health and food safety (2015): the RBiH decree applies
  here. The gazette's issues were not searched for a cantonal law.

## ZDK, SBK, HNK: the acts applying the FBiH civil service law (MH-935)

Lead of MH-863. Recipe: `scripts/corpus/canton_civil_service_adoption.py`. Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine | Službene novine ZDK 3/12 (item 92, p. 261; 19. 3. 2012; Assembly, 28. 2. 2012, Broj: 01-02-4692/12) | **Ingested**, as published (Bosnian edition); 4 articles, 7 norms |
| The earlier law of the same title | 9/10 (item 336, p. 731; 24. 9. 2010; Broj: 01-02-25030/10) | Read, not ingested: repealed by 3/12 čl. 3. It named 29/03 to 8/06 and left later amendments to the Assembly (čl. 1 st. (2)) |

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`): 3/12 fileId 7271 (SHA-256
`af6cb1a940beacf9810b3956ea3266a2954c4d64bf2211cb1a7522736d3cf2a3`; Croatian edition 7272), 9/10 fileId 7217
(`884329b47a768603fcf55d96e0e1b6a767f0569ee0707a9782df6dbb2167b9b8`). Amendment check: the act's `meta.json` notes. The register of
2012 does not give the law's title in one piece in its text layer; the issue itself was read.

## Zeničko-dobojski kanton: local self-government law (MH-1360, MH-1379)
| Act | Gazette | Status |
|---|---|---|
| Zakon o lokalnoj samoupravi | Službene novine ZDK 13/98 (28. 8. 1998, item 257, pp. 415–420; Broj: 01-207/98), Zakon o izmjenama i dopunama 8/00 (15. 5. 2000, item 63, p. 343; the contents page says 342), Zakon o izmjenama i dopunama 2/05 (18. 3. 2005, item 30, p. 38) | **Ingested** (MH-1379), both amending laws applied; 60 numbered articles, three of them deleted (čl. 21, 52, 53) |

Recipe: `scripts/corpus/cantonal_local_self_government.py --act zdk`; edit list `scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-lokalnoj-samoupravi.json`; transcriptions `scripts/corpus/transcribed/canton-zenicko-dobojski-zakon-o-lokalnoj-samoupravi-13-98.txt`, `-8-00.txt`, `-2-05.txt`.

Files (`https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`): 13/98 fileId 6885 (pages 10–15 of the file, counted from 0; Croatian text 15–20), 8/00 fileId 6927 (page 32, both languages), 2/05 fileId 7028 (Bosnian edition, page 1) and
7029 (Croatian). Each page is one JBIG2 image without a text layer, rendered by `scripts/corpus/jbig2.py`; all the pages of the law are readable.

Amendment check (2026-12-24): the lists of the Assembly's laws in the registers of 1999 to 2005 (scans: fileId 6919, 6937, 6951, 6966, 6993, 7024, 7052) hold 8/00 and 2/05 and nothing else on this law. The text of the issues of 2006 to 2026 was searched in
MH-1360: no repeal or new law; 4/16 still cites 'kantonalni Zakon iz 1998'. Not checked: the register of 1998 (its file is cut short) and the issues of 2006 (scans, no register for that year). All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)". **Norms**: extracted in MH-1388 (`corpus/notes/canton-zenicko-dobojski.md`).

## Zeničko-dobojski kanton: weapons and public order laws (MH-1625)

Recipe: `scripts/corpus/cantonal_weapons_order.py`. Files: `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>` (Bosnian edition, text layer).

| Act | Gazette (fileId) | Status |
|---|---|---|
| Zakon o nabavljanju, držanju i nošenju oružja i municije | 9/13 – prečišćeni tekst (7325; 15. 8. 2013), 1/14 (7341), 13/18 (7475; 27. 9. 2018) | **Ingested**, both amending laws applied |
| Zakon o javnom redu i miru | 12/16 – prečišćeni tekst (7405; 5. 12. 2016), 6/17 (7429), 10/21 (7607; 5. 7. 2021) | **Ingested**, both amending laws applied |

This section replaces what the 'Not ingested' row of the internal affairs record above says of weapons and public order.

Amendment check (2026-12-24): the issues to 29/26. A new weapons law stands in the programmes of 2021 to 2024: not found published. The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1625-weapons-public-order.md`. Norms: the weapons law (MH-1644); none yet for the public order law.

## Zeničko-dobojski kanton: laws on public gatherings (MH-1977)

Recipe: `scripts/corpus/cantonal_gatherings.py` (the readers of `cantonal_weapons_order.py`). File: `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=7717` (Bosnian edition, text layer).

| Act | Gazette | Status |
|---|---|---|
| Zakon o mirnom okupljanju | 18/23 (12. 12. 2023, item 628) | **Ingested**, as published |
| Zakon o javnim priredbama | 18/23 (item 629) | **Ingested**, as published |
| Zakon o javnom okupljanju | 10/16 (9. 9. 2016, item 438) | Not ingested: ended by 18/23 item 628, čl. 33. Its čl. 46 ended the application of the republic law (`several.md`) |

How found: the registers of 2007 to 2012 and 2015 to 2025 (those of 2004, 2005, 2013 and 2014 have no text layer). Amendment check (2026-12-25): the registers of 2023 to 2025 and the text of the issues of 2023 to 29/26; nothing amends them. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 132 (assembly) and 89 (events), MH-1998; conventions: `corpus/conventions/misdemeanours.md`.

## Zeničko-dobojski kanton: law on archival material (MH-2111)

`zakon-o-arhivskoj-gradji`, 4/06 of 7. 4. 2006, item 118, pp. 302–308. File: `https://fmks.gov.ba/kultura/legislativa/kantoni/zdk/1.pdf`, a fax copy with a white streak through the
left column (SHA-256 `d1add7a079f4c28f1838c0bcd8693959ce45f93f78c03cfc7ec329418be427ec`), transcribed by hand and checked, where the streak hides letters or
digits, against the gazette's own scan of the issue on zdk.ba (fileId 7060, PDF pages 4 to 10).

Amendments: the issues 2012 to 29/26 and the yearly registers 2007–2025 name none (the registers of 2013 and 2014 have no text; the issues' text was read);
8/22 and 5/25 still cite '4/06'. **Not checked:** the rest of 2006 after 4/06 except 10/06 (scans, no register).

The archive had not been founded by 2022 (strategy in 8/22); until it is, čl. 55 leaves the FBiH law 45/02 in application.

## Zeničko-dobojski kanton: Constitution (MH-2312)

Recipe: `scripts/corpus/zdk_bpk_constitutions.py zdk` (URLs, readings and notes in `zdk_bpk_constitutions_notes.py`). Edits: `scripts/corpus/amendments/`; the amendments
as read on the gazette's page images: `scripts/corpus/transcribed/canton-zenicko-dobojski-amandmani-na-ustav-1-96-10-04.txt`.

| Text | Gazette | Read where |
|---|---|---|
| Constitution of 20. 9. 1995 | Službene novine Federacije BiH 7/96 | the Assembly's site only (`zdk.ba/skupstina-zdk-osnovni-akti/ustav-kantona/98-…`); the issue is behind the publisher's subscription |
| Amendments I–V | 1/96 (16. 12. 1996) | gazette, fileId 6855 |
| Amendment VI | 10/00 (9. 6. 2000) | gazette, fileId 6929 |
| Amendments VII–LII | 8/04 (14. 7. 2004; in force 29. 6. 2004) | gazette, fileId 7008 |
| Amendments LIII–LXI | 10/04 (12. 8. 2004; in force 20. 8. 2004) | gazette, fileId 7012 |
| Corrigendum to Amendment XXX | 10/04 | the Assembly's site only (`…/114-ispravka`) |

Amendment check (2026-12-26): the issue of 15. 12. 2026 cites the same issues; the registers of 2007–2012 and 2015–2025 list no other. **Not checked:** 2005, 2006, 2013, 2014.
A draft Amendment LXII (2017) is on the site; no register lists its adoption. The site refuses some requests: retry one at a time.

## Zeničko-dobojski kanton: labour law (MH-2326)

Recipe: `scripts/corpus/zdk_ks_labour.py zdk` (URLs and SHA-256 in it). Files: `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>` (Bosnian edition, text layer).

| Act | Gazette (fileId) | Status |
|---|---|---|
| Zakon o radu Zeničko-dobojskog kantona | 1/17 (7412; 1. 2. 2017, item 2), 24/25 (7830; 31. 12. 2025, item 1242) | **Ingested**, 24/25 applied |
| Zakon o mirovnom i arbitražnom vijeću | 7/24 (7739; 11. 4. 2024, item 267) | Only its čl. 21 used: it ends čl. 8 to 10 of the labour law. Not ingested, outside the issue |
| Zakon o radu u Zeničko-dobojskom kantonu | 11/02, 11/05, 9/10 | Not read: ended by 1/17 čl. 15 |

Amendment check (2026-12-26): the registers of 2017 to 2025 and the text of the issues 1/26 to 29/26 name nothing further.

## Zeničko-dobojski kanton: law on declaring officials' property (MH-2924)

Recipe: `scripts/corpus/zdk_zp_officials_property.py zdk`. File: the Bosnian issue, text layer, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=7856`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija | 12/26 (29. 5. 2026, item 470, pp. 1269–1276; SHA-256 `eccc05e563486678…`) | **Ingested**, as published |
| Decree on the Register (čl. 6 st. (5), 25) | due by 4. 9. 2026 | In no issue to 29/26: **check later issues** |

Norms: MH-2979 (done). Amendment check (2026-12-29): the text of 13/26 to 29/26 (fileId 7860 to 7892, even numbers; 29/26 is the last posted). Not ingested: the rulebook on the internal organisation of the Office for the fight against corruption (18/26), a rule of one body.

## Zeničko-dobojski kanton: social protection and veterans' supplementary rights (MH-3048)

Recipe: `scripts/corpus/zdk_social_protection_veterans.py` (SHA-256 in it). Files: the Bosnian issues, text layer, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`.

| Act | Gazette (fileId) | Status |
|---|---|---|
| Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom | 4/25 – prečišćeni tekst (7785; item 166, 24. 3. 2025) | **Ingested**, the Legislative Commission's consolidated text; it numbers the articles anew |
| The same: 13/07 (7105), 13/11 (7255), 3/15 (7365), 2/16 (7385), 16/22 (7659), 8/24 (7741; 6. 5. 2024, item 312) | | Read and compared with 4/25 word by word (the act's notes); not ingested |
| Authentic interpretations 14/12 (7293; old čl. 120, 121), 3/17 (7419; 2/16 čl. 1 st. (3), now čl. 102 st. (3)) | | Read; in the act's notes |
| Zakon o dopunskim pravima branilaca i članova njihovih porodica | 15/24 (7755; item 655, 8. 8. 2024) | **Ingested**, as published; applies from 1. 1. 2025 |
| The earlier veterans' law | 1/14 | Repealed by 15/24 čl. 64; not ingested |
| Eleven Government decrees and a decision under the veterans' law | 1/25 (20. 1. 2025) | Not ingested: MH-3285 |
| Uputstvo on paying and refunding the maternity benefit; Uputstvo on health insurance of uninsured persons | 7/25 (27. 5. 2025); 9/26 (14. 4. 2026) | Not ingested: MH-3285 |

The amendment of 2024, which the inventory could not confirm, is 8/24. Amendment check (2026-12-29): the registers of 2007 to 2012 and 2015 to 2025 (2013 and 2014 have no text layer; 4/25 itself lists what it covers), and the text of the issues of 2025 and 2026 to 29/26, the last posted. The Assembly's programme for 2026 (5/26) plans an amending law on social protection for the fourth quarter: **check later issues**.
