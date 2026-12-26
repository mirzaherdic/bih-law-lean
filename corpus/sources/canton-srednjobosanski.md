# Sources: Srednjobosanski kanton

Records of the sources of particular acts of Srednjobosanski kanton / Kanton Središnja Bosna (`canton-srednjobosanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-srednjobosanski--education.md`: education.

## SBK: education (also preschool, adult, recognition), health care, internal affairs, interior law, police pay, spatial planning and construction (MH-193, MH-195, MH-197, MH-199, MH-767, MH-773, MH-977)

### SBK: health care laws (MH-195)

Roadmap phase 5, Srednjobosanski kanton, health. **No act ingested: the canton's one health care law has no free
official text.** The issue was handed back to the owner to obtain the gazette pages. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti (Croatian edition: the same title, 'Kantona Središnja Bosna') | Službene novine Srednjobosanskog kantona 13/00, 13/02, 13/03, as the canton's own acts cite it in 2024–2026 (below) | **Not ingested**: the issues of 2000–2003 are on no free official site; waiting for the owner |
| Zakon o zdravstvenom osiguranju | 13/00, 13/02, 11/04, 5/05, 12/09, 10/12, 12/15, 11/21 (as the 12/25 amending law cites it), Zakon o izmjeni 12/25 (item 1221, p. 4842; Assembly, XXIII session, 12. 11. 2025, Broj: 01-02-1219/25; read) | Not ingested: health insurance, not health care (as MH-168, MH-177 and MH-186 left the cantonal insurance laws); its base text is in the same unavailable issues 13/00 and 13/02 |

How it was searched:

- The Government's gazette archive (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`; the old site's year categories
  `/bs/component/phocadownload/category/2-službene-novine.html`, read in the Wayback Machine, list 2013 to 2023 and
  nothing earlier): no issue before 2013 is posted, and the directory `/media/documents/sluzbene/2003/` answers 404.
- The Wayback Machine's list of every archived URL of `sbk-ksb.gov.ba` (77 062 lines, CDX API, 2026-12-20): no file whose
  name holds 'zdrav', 'bolnic', 'ljekarn' or 'apotek' is a law; the Ministry of Health and Social Policy's 'Propisi' page
  (`/bs/propisi-min-zdravstva.html`, snapshot of 15. 8. 2022) lists no document. The current site's page of the Ministry
  (`/index.php/ministarstva/main-92-ministarstvo-zdravstva-i-socijalne-politike`) links no law.
- The Assembly's site (`https://skupstina.sabor.sbk-ksb.gov.ba/index.php/hr/rad-sabora/zakoni/zakoni-2023` … `-2026`)
  lists the laws adopted in 2023–2026 only (PDFs under `/images/…`): the one health law among them is the Zakon o izmjeni
  Zakona o zdravstvenom osiguranju (2025). 'Temeljni akti → Propisi' holds the Assembly's own decisions.
- The chronological registers posted by the Government (2016: phocadownload `download=59`, read in the Wayback Machine;
  2023: `/media/documents/Hronoloki registar propisa objavljenih u Slubenim novinama SBK u 2023 godpdf.pdf`; 2024:
  `/media/documents/BHS_kronoloski registar 2024-PRINT.pdf`; 2025: `/media/documents/hronol dn.pdf`) searched for law
  titles with 'zdravst', 'zdravlj', 'bolnic', 'ljekarn', 'apotek', 'lijek', 'medicin', 'zavod': the only health law is
  the insurance law's amendment 12/25.
- The text of the latest issues posted (10/24, 11/24; 1, 2, 3, 4, 7, 9, 12, 13/25; 1 to 13/26; read with `pdf_text.py`)
  searched for 'zdravstvenoj zaštiti' and for cantonal laws on hospitals, health institutions, pharmacies or public
  health institutes: the cantonal law is cited as 'Zakona o zdravstvenoj zaštiti („Službene novine Srednjobosanskog
  kantona“, broj: 13/2000, 13/02 i 13/03)' by the Kolektivni ugovor … doktora medicine i stomatologije (10/24, item 1094,
  čl. 1, on čl. 33; again 13/26, item 1040, 'broj 13/00, 13/02 i 13/03') and as 'Zakona o zdravstvenoj zaštiti
  Srednjobosanskog kantona („Službene novine Srednjobosanskog kantona“, broj: 13/2000 i 13/2002 )' by the Government's
  programmes for equipping health institutions (12/25; 5/26, on čl. 46); every other citation is of the FBiH law
  (46/10, 75/13). No other cantonal law on health care or a health institution is cited.
- The cantonal Institute of Public Health (`https://www.zzjz-sbkksb.ba/`) posts no laws. Web searches found the full
  text only in a commercial database (paragraf.ba, which `corpus/SOURCES.md` excludes; not opened) and as a user upload
  on scribd.com (not official; not opened).

What the owner can do: obtain the pages of Službene novine Srednjobosanskog kantona 13/00, 13/02 and 13/03 (the
Government's Ured za zakonodavstvo, the Assembly's Stručna služba or the Ministry of Health and Social Policy in Travnik,
e.g. by a request under the Zakon o slobodi pristupa informacijama FBiH, or a library holding the gazette). Then this
issue ingests the law; the same issues hold the insurance law's base text.

### SBK: internal affairs laws (MH-197)

Roadmap phase 5, Srednjobosanski kanton, internal affairs. Recipe: `scripts/corpus/sbk_internal_affairs.py`; edit list
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna.json`. Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o policijskim službenicima Kantona Središnja Bosna / Srednjobosanskog kantona (Sabor/Skupština, Broj: 01-02-434/06, 16. 10. 2006) | Službene novine 12/06, 1/08 (Broj: 01-02-48/08, 22. 1. 2008), 12/09 (Broj 01-02-479/09, 1. 12. 2009), 9/18 (Zakon o dopunama, XXXI session 3. 7. 2018, item 417), 7/24 (Zakon o izmjenama i dopunama, XII session 4. 6. 2024, item 775) | **Ingested** (Croatian edition): the Ministry's text of 12/06 with 1/08 and 12/09, with 9/18 and 7/24 applied (78 edits); 875 norms |
| Zakon o unutarnjim poslovima Županije Središnja Bosna / Zakon o unutrašnjim poslovima Srednjobosanskog kantona (Sabor, 30. 12. 1996) | 3/97 (14. 3. 1997, pp. 117–134), amended 8/02 (12. 6. 2002, pp. 366–370), 10/02 (16. 8. 2002, pp. 484–488), 17/02 (23. 12. 2002, pp. 826–830), 2/03 (10. 3. 2003, pp. 58–61; Assembly, 19. 2. 2003), 4/05 (5. 5. 2005); cited in 2024–2026 with '4/04' or '4/05' and sometimes without 8/02 and 17/02 | **Ingested in MH-773** (below, 'SBK: interior law'); in MH-197 not: the Ministry posts it only as a scan of these gazette pages (39 pages, both editions side by side, an OCR text layer too poor to use: 'Z{JPANIJE SR'EDISNJA', '0' for 'o'); needs a transcription from renderings, filed as its own issue |
| Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona | 11/11, amended 5/14, 6/19, 8/26 | **Ingested in MH-977** (below, 'SBK: police pay law') |
| Zakon o nabavci, držanju i nošenju oružja i municije (and its amending law), Zakon o mirnom okupljanju 10/24, Zakon o javnim priredbama, Zakon o prekršajima protiv javnog reda i mira, Zakon o sprječavanju nasilja … na sportskim priredbama | various (the Ministry's 'Zakoni' page) | Not ingested: weapons, assembly, public events and public order, outside 'internal affairs and police officials' (as for the other cantons) |
| The Government's and the minister's bylaws (rulebooks on testing, training, health checks, records, internal transfer; decrees on allowances; on the Ministry's page) | various | Not ingested (bylaws) |

Files:

- Base: the Ministry of Internal Affairs' 'Zakoni' page (`https://www.mupsbk-ksb.gov.ba/zakoni/?prikaz=zakoni`, linked from the
  Government's page of the Ministry, `https://www.sbk-ksb.gov.ba/index.php/ministarstva/main-95-ministarstvo-unutra%C5%A1njih-poslova`,
  whose own link `https://www.mupsbk-ksb.gov.ba/index.php/zakoni/73-propisi` answers 404) links
  `https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/Zakon-o-policijskim-sluzbenicima-Srednjobosanskog-kantona.pdf` (45
  pages, Arial, text layer; SHA-256 0693eaae…1ff1ce): the Croatian text as adopted, with 1/08 and 12/09 worked in and closing notes
  naming the three issues ('PRVA IZMJENA … U članku 46. brisana točka h). Mijenjao se članak 135.'; 'DRUGA DOPUNA … Iza članka 130
  dodaje se 130 a)'). The same page links the interior law as `…/2026/11/Zakon-o-unutrasnjim-poslovima-SBK.pdf` (39 scanned pages,
  SHA-256 6ac11878…e686, the gazette pages listed above).
- Amending laws: whole issues from the Government's archive, three editions each (Bosnian, Croatian; 7/24 also Serbian Cyrillic):
  `https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2018/Slubene%20novine%20SBK%20br.9.pdf` (9/18, 13. 8. 2018; Croatian edition
  pp. 2550–2551) and `https://www.sbk-ksb.gov.ba/media/documents/SN%207-24.pdf` (7/24, 14. 6. 2024; Croatian pp. 2980–2988;
  `…/Slubene%20novine%20SBK%20br.%2007-2024.pdf` is only the issue's 'Oglasni dio'). The Assembly posts 7/24 as adopted in its three
  editions (`https://skupstina.sabor.sbk-ksb.gov.ba/images/zakoni%202024%20BA/5_b_zakon_izmj_dop_zakona_policijsk.pdf`, `…/zakoni-hr/5_h_…`,
  `…/Zakoni%202024%20S/zakon%20o%20policijskim%20sluzbenicima%20S.pdf`).

How the current version was found: the texts of the issues MH-195 read (2024–13/26) searched for the law's title with its
gazette numbers: the acts of 2025 and 2026 cite '12/06, 1/08, 12/09, 9/18 i 7/24' (1/25, 3/25, 13/26; 13/25 still '… i 9/18'),
7/24 cites '12/06, 1/08, 12/09 i 9/18', 9/18 cites '12/06, 1/08 i 12/09'. The registers of 2016, 2023, 2024 and 2025 and the
Assembly's law lists 2023–2026 show no other law on police officials. The interior law is cited by bylaws of 2024–2026 with its
amending acts of 1997–2005 only; the Assembly's work programme for 2025 (4/25) plans a 'Nacrt zakona o unutrašnjim poslovima
Srednjobosanskog kantona' by the end of 2025; the Assembly's lists of 2025 and 2026 show no such law adopted. The Wayback Machine's list of the Government
site's files (CDX, read for MH-195) holds no other copy of either law; the OHR posts the High Representative's decisions of
23. 5. 2002 (no text) and 6. 12. 2002 (the amending law, 32 articles) on the interior law.

Quirks of the Ministry's text (all in `meta.json` notes): sentences broken before a number at a line end (8 places, rejoined);
the titles of čl. 104 and 134 on the line of their text; 'Članak16.'; čl. 130a in the amending law's quotation marks; items č),
lj), nj), š) of čl. 107 st. (1) joined to the line before by the layout step; the old tables of čl. 101, 102 and 112 (replaced by
7/24) printed as runs of text. Five edits of 7/24 quote words the Ministry's text prints otherwise (čl. 64 st. (4), 70 st. (2), 72
st. (1), 101 st. (1), 112 st. (6)): either the Ministry's text or 7/24's quotation differs from 12/06; applied as the change named.

### SBK: interior law (MH-773)

Recipe: `scripts/corpus/sbk_interior_law.py`; transcriptions `scripts/corpus/transcribed/canton-srednjobosanski-zakon-o-unutarnjim-poslovima-3-97.txt`,
`…-zakon-o-izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-10-02.txt`, `…-2-03.txt`, `…-zakon-o-izmjenama-zakona-o-unutarnjim-poslovima-4-05.txt`;
edit list `scripts/corpus/amendments/canton-srednjobosanski-zakon-o-unutarnjim-poslovima.json` (88 edits); readings
`scripts/corpus/sbk_readings/zakon-o-unutarnjim-poslovima.json`. Read on 2026-12-22.

| Issue | Scan pages | What it holds |
|---|---|---|
| 3/97 (14. 3. 1997, item 38, pp. 117–134) | 1–18 | The law, 81 articles, and the Etički kodeks za profesionalne policajce |
| 8/02 (12. 6. 2002, item 139, pp. 366–370) | 19–23 | Law enacted by the High Representative (Decision 192/02, 23. 5. 2002), 22 articles; the left margin of p. 368 is cut off |
| 10/02 (16. 8. 2002, item 198, pp. 484–488) | 24–28 | The Assembly's adoption of the same 22 articles (Broj: 01-02-234/02) |
| 17/02 (23. 12. 2002, item 336, pp. 826–830) | 29–33 | Law enacted by the High Representative (Decision 85/02, 6. 12. 2002), 32 articles |
| 2/03 (10. 3. 2003, item 42, pp. 57–61) | 34–38 | The Assembly's adoption of the 32 articles, čl. 32 confirming 17/02 (Broj: 01-02-47/03) |
| 4/05 (5. 5. 2005, item 120, p. 365) | 39 | Zakon o izmjenama, 8 articles (Broj: 01-02-119/05) |

- **The file**: `https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/Zakon-o-unutrasnjim-poslovima-SBK.pdf` (SHA-256
  `6ac11878…e686`), one JPEG of about 1025 × 1407 pixels a page, legible whole. Croatian column left to 10/02, right from 17/02.
- **The OCR layer serves as a check**: with diacritics dropped and look-alike letters folded, it agrees with the transcription except in
  178 places, all misreadings of the layer (listed). It cannot see a wrong diacritic.
- **'4/04' is a wrong citation**: the last amending law is on p. 365 of Broj 4 of 5. 5. 2005.
- **OHR**: `https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-u-unutrasnjim-poslovima-srednjebosanskog-kantona/`
  has the Bosnian text of the Decision of 6. 12. 2002; it matches 17/02 article by article in other words, so it was read beside it and
  not compared by letters.

### SBK: police pay law (MH-977)

Recipe: `scripts/corpus/sbk_police_pay.py`; transcription
`scripts/corpus/transcribed/canton-srednjobosanski-zakon-o-placama-i-naknadama-policijskih-sluzbenika-11-11.txt` and the texts of the
amending laws `…-zakon-o-izmjenama-zakona-o-placama-i-naknadama-policijskih-sluzbenika-5-14.txt`, `…-6-19.txt`, `…-8-26.txt`; edit list
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-placama-i-naknadama-policijskih-sluzbenika-srednjobosanskog-kantona.json` (32 edits);
readings `scripts/corpus/sbk_readings/zakon-o-placama-i-naknadama-policijskih-sluzbenika-srednjobosanskog-kantona.json` (27). Read on 2026-12-23.

| Issue | Text used | What it holds |
|---|---|---|
| 11/11 (24. 10. 2011, item 472, pp. 1118–1126) | `https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/Zakon-o-placama-i-naknadama-policijskih-sluzbenika.pdf`, pages 3–11 (scan with an OCR layer; SHA-256 `be034f9b…841b`) | The law, 36 articles |
| 5/14 (9. 4. 2014, item 128, pp. 936–938) | `https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2014/bosanski_jezik_sluzbene_novine_5_2014.pdf`, PDF pages 43–44; also in the scan, pages 12–14 | čl. 16, 20, 23 replaced, čl. 21 deleted |
| 6/19 (16. 5. 2019, item 328, pp. 1777–1778) | `…/media/documents/sluzbene/2019/Slubene%20novine%20SBK%20br.6.pdf`, PDF pages 167–168 | čl. 4 c) added; čl. 6, 8, 23 replaced; čl. 16, 20, 24, 25 amended |
| 8/26 (27. 7. 2026, item 614, pp. 2490–2491) | `https://www.sbk-ksb.gov.ba/images/NOVINE/NOVINE%208-26.pdf`, PDF pages 122–123 | čl. 15, 17 supplemented; čl. 16, 20 replaced; čl. 24, 26, 27 amended |

- **The Ministry's file does not show 6/19 and 8/26**: they were found through the citations of the law in the later issues.
- **Amendment check**: 12/26 and 13/26 cite '11/11, 5/14, 6/19 i 8/26'; 14/26 (18. 12. 2026, the newest issue) has no act on the law.
- **Seen, not ingested**: the Government's decrees on the allowances (1/19, 9/19, 5/22, 6/25, 10/25, 12/26, 13/26), the canton's
  collective agreement (7/25) and the laws on the execution of the budget, which set the base and the point of čl. 8 (1/26, 9/26).

### SBK: spatial planning and construction (MH-199)

Roadmap phase 5, Srednjobosanski kanton, spatial planning and construction. Recipe: `scripts/corpus/sbk_spatial.py`
(reads the issues as `usk_education.py` does); edit lists
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-prostornom-uredjenju.json` (2 edits) and
`…-zakon-o-gradjenju.json` (12 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju | Službene novine Srednjobosanskog kantona 11/14 (item 408; Assembly, XXXVI session, 16. 7. 2014, Broj: 01-02-328/14; Ukaz of 17. 7. 2014, item 407), Zakon o izmjeni i dopuni 1/25 (item 8; Assembly, XVII session, 18. 12. 2024, Broj: 01-02-1505/24: čl. 60 st. (4) added, čl. 116 replaced) | **Ingested**, the amending law applied; 120 articles; 645 norms. Čl. 118 repeals the Zakon o prostornom uređenju 11/05 |
| Zakon o građenju (Croatian edition: Zakon o gradnji) | 10/14 (Assembly, XXXVI session, 16. 7. 2014, Broj: 01-02-330/14), Zakon o dopunama 1/25 (item 6; Broj: 01-02-1503/24: solar panels on the roof of an existing building, čl. 31, 50, 51, 54, 81) | **Ingested**, the amending law applied; 84 articles; 584 norms. Čl. 83 repeals the Zakon o građenju 11/05 |

The canton has two laws, one on spatial planning and one on construction, both adopted at the same session; there is no
single law on spatial planning and construction as in the other cantons.

Files: the whole issues on the Government's site, linked from 'Dokumenti' (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`):
10/14 `/media/documents/sluzbene/2014/bosanski_jezik_sluzbene_novine_10_2014.pdf` (1 241 049 bytes, SHA-256
`111311ccbe4d51be67c3948f03ac953d7d1f7c99b624f83ba1a54a13d45fa176`), 11/14 `…/bosanski_jezik_sluzbene_novine_11_2014.pdf`
(2 467 923 bytes, `b6198d2299945a5b65d66311d1b69afb00c96821e321ee15383393a4b7e75b44`), 1/25 `/media/documents/novine%202025-1.pdf`
(6 850 950 bytes, `26c2fc860781d50acf8167c91b2883587d6d879f4fcfde9a0a17ea4e704318c1`; the amending laws are on pages 192–194,
the Bosnian edition); the SHA-256 values are checked by the recipe.

How the current versions were found:

- The yearly chronological registers posted on the site (2016, 2020, 2021, 2022, 2023, 2024 and 2025) searched for
  'prostorn', 'građenj', 'gradnj', 'građevin': the only laws are the two amending laws in 1/25 (2025 register, issue 1,
  pages 432 and 433); the Government's Uredba o građevinama i zahvatima u prostoru značajnim za Srednjobosanski kanton
  (11/21, 12/25) is a bylaw under the spatial planning law.
- The text of all 225 issue files linked from the page (2013: 1, 2, 4, 5; 2014–2023; the files posted for 2024–2026, the
  latest 13/26), read with `pdf_text.py`, searched for the titles of amending laws in Bosnian and Croatian ('Zakon o
  izmjen…/dopun… Zakona o prostornom uređenju / o građenju / o gradnji') and for every citation of the two laws: 1/25 is
  the only amending act; acts cite the spatial planning law as '11/14' (2015–2024) and '11/14 i 1/25' (2025: the Uredba
  in 12/25 and others), the construction law as '10/14' ('Zakon o gradnji … 10/14' in the Croatian edition). No
  authentic interpretation, correction or judgment. The 2017 files 2/17 parts II and III have no text layer and were
  not read. Decisions of the Constitutional Court of the FBiH published only in Službene novine FBiH were not searched.

Quirks:

- **The file of 10/14 is no gazette page.** It is a Word-made PDF (made 6. 4. 2018, title 'ZAKON O ORUŽJU I MUNICIJI')
  with no masthead, no Ukaz and no item numbers; it holds three laws adopted on 16. 7. 2014: the Zakon o nabavci,
  držanju i nošenju oružja i municije (01-02-326/14), a text of the Zakon o prostornom uređenju (01-02-328/14) and the
  Zakon o građenju (01-02-330/14). Its text of the spatial planning law differs from 11/14 in many sentences (a language
  edit); 11/14 prints the law with its Ukaz and item number, and 1/25 cites '11/14', so 11/14 is read. The construction
  law is printed only in the 10/14 file, which is read; its issue date is not given (`published` left out).
- **11/14** is a Word-made PDF (same day) with the issue's masthead ('Broj 11', 'septembra 2014.', no day:
  `published` left out). It prints 'Član10.' with no space (read as 'Član 10.'), two question marks before '(3)' at the
  top of page 12 (čl. 38; left out, so st. (3) is its own paragraph), and the title of čl. 108 over two lines (split off).
  Items 'lj)' and 'nj)' of čl. 2 start their own lines on the page (x = 93.6, like the other items), which the layout step
  joined to the line before: read as lines.
- The files divide no word at a line end; the line-end hyphens join compounds ('prostorno-funkcionalnu',
  'prostorno-planskim', 'zoning-plana', 'tehničko-tehnološku'), kept.
- The construction law prints a blank citation '(član __stav __ ovoga zakona)' (čl. 78 st. (1) tač. e)) and the item
  '(c)' (čl. 73 st. (1)); kept as printed. Other slips and cross-references read in the extraction:
  `corpus/notes/canton-srednjobosanski.md`.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found; **not settled**. Searched on 2026-12-23.

- The canton's laws name no gazette: the higher education law čl. 33 and the preschool law say 'zakon o ustanovama', the culture law čl. 40 'propisi o ustanovama'.
- The registers on the Government's page (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`) of 2016, 2020, 2022, 2023 and 2024 list no such law or amendment; the file of 2021 gave no text. The registers of the
  1990s, when such a law would have been made, are not there.

## ZDK, SBK, HNK: the acts applying the FBiH civil service law (MH-935)

Lead of MH-863. Srednjobosanski kanton's law was not found on 2026-12-22 (MH-935); **found and ingested on 2026-12-23 (MH-985)**.

| Act | Gazette | Status |
|---|---|---|
| Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine | Službene novine SBK 7/11 (item 186, p. 746; 1. 7. 2011; Assembly, 1. 7. 2011, Broj: 01-02-314/11) | **Ingested** (MH-985), as published (Bosnian edition); 3 articles, 3 norms |
| Nacrt zakona o državnoj službi u Kantonu Središnja Bosna | a draft (the Ministry's news, archived 4. 7. 2022; a 28-page scan on `sufbih.ba`, `/wp-content/uploads/2024/02/SBK-Nacrt_Zakona_o_drzavnoj_sluzbi.pdf`) | Not read: a draft. The text of 225 issue files (2013 to 13/26) shows it only in the work programmes (8/14 to 4/26, the last a bill planned for the first quarter of 2026), never adopted: look for it in each maintenance round |

- **Where it was (MH-985).** The Civil Service Agency's page 'Propisi' (`www.adsfbih.gov.ba/Content/Read/propisi`) lists regulations through a
  script: `POST /Content/GetRegulations` with `Page=1&StartDate=null&EndDate=null&Cantons=6` answers with one document, this law
  (`/Content/DownloadAttachment?id=451e4833-a9c5-4619-85e8-e87aaaffb90e`): a two-page scan without a text layer, the issue's first page (Ukaz, item 185)
  and p. 746. Recipe: `scripts/corpus/canton_civil_service_adoption.py sbk`.
- **What it settles.** It names 29/03 … 8/06 and 77/06 (the judgment U-16/06), not 4/12, and is silent on later amendments (`corpus/notes/canton-srednjobosanski.md`).
- **Also cited in** the Ministry of Justice's page and acts of 2/14, 8/18, 9/19 and 2/26; most acts cite the federal law as '29/03 … 8/06', 2/14 adds 4/12.
- **Not checked:** the issues 8/11 to the end of 2012 (the Government's gazette list starts in 2013) for an amending act. The Wayback Machine's lists of
  the municipal sites read before the law was found (Travnik, Vitez, Kiseljak, Kreševo, Dobretići; Fojnica in part) show no file of it; several other hosts did not answer.
- **Still to request** from the Government's gazette office (Ured za zakonodavstvo), the Assembly in Travnik or a library: 11/01 pp. 466 and 482 (MH-851). 15/12 (MH-854) was found in MH-1731.

## Srednjobosanski kanton: local self-government law (MH-1360)

Zakon o lokalnoj samoupravi, Službene novine SBK 1/98. **Gap** (2026-12-24): the gazette is online from 2013 only, and no official site with the text was found; a commercial database that lists it was not used. In the 105 issue texts
read, 5/16 cites the law of 1998 as in force; no amendment or repeal was found. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

## SBK: organisation of the administration (MH-1365)

Recipe: `scripts/corpus/sbk_administration.py`; edit list `scripts/corpus/amendments/canton-srednjobosanski-zakon-o-organizovanju-i-djelokrugu-kantonalnih-ministarstava-i-drugih-tijela-kantonalne-uprave-srednjobosanskog-kantona.json` (3 edits). Searched on 2026-12-24.

| Act | Gazette | Status |
|---|---|---|
| Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave (Croatian edition: Zakon o ustrojstvu i djelokrugu …) | 15/12 (7. 12. 2012, item 473, pp. 1430–1439; Broj: 01-02-533/12, 2. 11. 2012), Zakon o izmjeni i dopuni 11/19 (31. 10. 2019, item 695, pp. 2931–2932; Broj: 01-02-779/19) | **Ingested** (Bosnian edition, 11/19 applied): 34 articles, 234 norms (MH-1371) |
| Correction of the text ('ispravka teksta') | 17/12 | **Not found, not applied**; what it corrects is unknown |
| Zakon o kantonalnim ministarstvima i drugim tijelima kantonalne uprave | 8/03 (consolidated), 14/03 | Not looked for: repealed by 15/12 čl. 33 |
| Zakon o kantonalnoj upravi | 5/98, 10/01, 15/01 | **Not ingested, a lead**: 15/12 does not repeal it, and acts of the canton still cite it (road programmes, health rulebooks). No official text online (MH-2058, below) |

- **15/12**: since MH-1737 the whole issue (MH-1731, below), the Bosnian column. Before that the Government's extract with the Ukaz and the law, a text-layer PDF, in the Wayback Machine (capture 20191015160754 of
  `sbk-ksb.gov.ba/images/Propisi_Min.Obnove/Zakon_o_organizovanju_i_djelokrugu_…_SBK_SN_15_2012.pdf`, SHA-256 `3c130644…8681`; 404 on the
  site today). MH-854 had seen it. It prints no issue number or date and
  differs from the issue in a few words of čl. 8, 9, 14, 16 and 25, in no rule (`meta.json`).
- **11/19**: the whole issue, `/media/documents/sluzbene/2019/Sluzbene%20novine%20SBK%20br.11.pdf` (`964c9bb3…53cd`), Bosnian text on the first
  two pages; the masthead stands inside čl. 2 and is left out.
- **17/12**: the Government's gazette list starts in 2013; the archived URLs of its site read for MH-195 and MH-854 name no such file; one web
  search found none. To request from the Government's gazette office. (15/12 whole: MH-1731, below.)
- **Amendment check**: the text of the 225 issue files of 2013 to 13/26 (MH-199) and of 14/26, searched for the title in both editions: 11/19 only.
  Later acts cite '15/12, 17/12 i 11/19'. Amending laws planned in the work programmes to 4/26 were not adopted: look in each maintenance round.

## SBK: communal services law (MH-1453)

| Act | Gazette | Status |
|---|---|---|
| Zakon o komunalnim djelatnostima | Službene novine SBK 13/13 (item 455; Assembly, XXIX session, 22. 10. 2013; Broj: 01-02-437/13 of 31. 10. 2013) | **Ingested** (Bosnian edition, as published): 61 articles; recipe `scripts/corpus/sbk_communal.py`; norms not extracted yet |

- **Source**: the Ministry's extract with the Ukaz and the law, text-layer PDF, 19 pages, in the Wayback Machine (capture 20191015170851 of
  `sbk-ksb.gov.ba/images/Propisi_Min.Obnove/Zakon_o_komunalnim_djelatnostima_SBK_SN_13_2013.pdf`, SHA-256 `2850d4ce…f743`; the original answers no
  more). It prints no issue number or date: '13/13' is in the file name. The Government posts only 1, 2, 4 and 5 of 2013. The same archived folder holds the
  laws on common parts of buildings 5/14, temporary use of public areas 14/16 and lease of flats 12/13 (not read).
- **Amendment check**: the text of the issues posted from 2013 to 14/26 (extracted in MH-199 and MH-1365) names no amending or repealing law. The Assembly's lists
  of laws of 2023 to 2026 show none either.
- **Not ingested, leads**: the municipal decisions on water supply (čl. 14, 32, 59), which set the conditions of a connection; the cantonal Zakon o vodama (11/09
  with later amendments, one of 2025).

## Srednjobosanski kanton: weapons and public order laws (MH-1649)

Recipe: `scripts/corpus/cantonal_weapons_order_2.py` (`sw`, `so`). Replaces what the 'Not ingested' row of the internal affairs record above says of these two laws.

| Act | Gazette | Status |
|---|---|---|
| Zakon o nabavci, držanju i nošenju oružja i municije | 12/14 (item 426, 01-02-326/14), 9/15 (item 351), 10/22 (28. 10. 2022, item 792) | **Ingested**, both amending laws applied; ended 11/02, 8/05 |
| Zakon o prekršajima protiv javnog reda i mira | 3/10 (Broj 01-02-77/2010 of 9. 2. 2010; the number as a paper on the courts' site cites it) | **Ingested** as published; ended 7/00, 8/05 |

- Files: 12/14 and 9/15 are whole issues (Bosnian edition) on the Government's site (`sbk-ksb.gov.ba/media/documents/sluzbene/`). 10/22 and the law of 2010 (`images/zakoni/jrm.pdf`) come from the Wayback Machine, since the
  Ministry's site (mupsbk-ksb.gov.ba) answers with a challenge page.
- The file of 10/14 on the Government's site holds another text of the weapons law, without an item number. The amending laws cite 12/14, so 10/14 was not used.
- Amendment check (2026-12-25): the registers of 2016 and 2020 to 2025 and 104 issue files (2013 to 2019, and 2026 to 13/26). Not searched: 2010 to 2012, not online.

The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1649-weapons-public-order.md`. **No norms yet.**

## SBK: law on fire protection and firefighting (MH-1726, MH-1731); the issue 15/12

Recipe: `scripts/corpus/sbk_fire_protection.py`; norms: `sbk_fire_protection_norms.py` and `.txt`. Searched 2026-12-25.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona | 15/12 (7. 12. 2012, items 470 and 471, pp. 1362–1429) | the whole issue, `https://kucz.sbk-ksb.gov.ba/wp-content/uploads/2024/05/ZAKON-KSB-O-ZOP-i-VATROGASTVU.pdf`, Wayback Machine capture 20260110142920 (120 pages, text layer; SHA-256 `f6b5e22b…4286f7`) | **Ingested** (MH-1731), Bosnian edition |
| The same law, text sent to the vote | none | https://kucz.ks.gov.ba/sites/kucz.ks.gov.ba/files/2025-03/zakon_o_zastiti_od_pozara_i_vatrogastvu_srednjobosanskog_kantona.pdf (session number and date blank) | Used in MH-1726, replaced |
| Čl. 1, 112, 114 as quoted in judgment U-54/23 of 4. 4. 2024 | 6/24 (29. 5. 2024, item 771, pp. 2771–2775, Bosnian) | https://www.sbk-ksb.gov.ba/media/documents/Binder_6.pdf | Agrees with 15/12 in rules and numbers, not in every word |

- **The file is the whole issue 15/12**, not only the law, although its name says so. It also holds the Zakon o izmjeni Zakona o srednjoj školi (items 468
  and 469, pp. 1361–1362, Broj: 01-02-529/12; čl. 1 rewrites čl. 64), which MH-766 and MH-854 looked for, and the Zakon o organizovanju i djelokrugu (item
  473), ingested in MH-1365 from an extract. Both were read from it in MH-1737 (`scripts/corpus/sbk_issue_15_12.py`).
- **How it was found**: the archived list of `kucz.sbk-ksb.gov.ba` (CDX, `matchType=domain`) and the page 'Propisi u oblasti zaštite od požara i vatrogastva' link it. The
  live site still answered 503; the Wayback Machine works in spells, so repeat a failed request.
- **Layout**: Bosnian in the left column, Croatian in the right; first-line indent of 22.7 pt; no word is divided at a line end.
- **17/12**: not found. The canton's gazette folder of 2012 answers 404, one more web search gave nothing, the archived list of the kucz site has no other issue of
  2012; that of `sbk-ksb.gov.ba` could not be read again (timeout, then offline). A copy at `fts.ba` (`Zakon-o-zaštiti-od-požara-SBK.pdf`) answers with a script page; not needed.
- No amending law: the texts of the 225 issues of 2013 to 13/26 were searched for the title. The acts that cite the law cite 15/12 alone.
- The public debate of November 2017 on the Government's site was on the federal law's amendment, not on this law.

## Srednjobosanski kanton: laws on the execution of the budget, 2024 to 2026 (MH-1842)

Recipe: `scripts/corpus/sbk_budget_execution.py`. Files: whole issues on `https://www.sbk-ksb.gov.ba/` (each `source_urls` entry). The site answered on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Budget execution law for 2024 (385 KM) | 1/24 (16. 1. 2024) | **Ingested** |
| Amendments: 410 KM from 1. 7. 2024 | 8/24 (item 867; the file is named `Binder1-sl Novine - B-H-S.pdf`, its masthead reads 'Broj 8') | **Applied** |
| Budget execution law for 2025 (425 KM) | 1/25 (6. 1. 2025) | **Ingested** |
| Amendments; the second: 460 KM from 1. 7. 2025 | 7/25 (item 784), 9/25 (item 910) | **Applied** |
| Budget execution law for 2026 (480 KM) | 1/26 (5. 1. 2026) | **Ingested** |
| Correction of čl. 21 st. 7; amendments: 500 KM from 1. 7. 2026 | 2/26, 9/26 (item 723) | **Applied** |

- **Amendment check**: later acts cite the laws as '1/24 i 8/24', '1/25, 7/25 i 9/25' and '1/26, 2/26-ispravka i 9/26'.
- No agreement with the police union on the base was found; police pay law čl. 8 st. 1 has this law set the base.

## Srednjobosanski kanton: laws on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. File: `https://www.sbk-ksb.gov.ba/media/documents/novine%2010.pdf` (whole issue 10/24, text layer, Bosnian edition used).

| Act | Gazette | Status |
|---|---|---|
| Zakon o mirnom okupljanju | 10/24 (5. 9. 2024, item 1012) | **Ingested**, as published |
| Zakon o javnim priredbama | 10/24 (item 1014) | **Ingested**, as published |
| Zakon o javnim skupovima | 15/2000, 4/05 | Not ingested: its provisions on the right to and manner of public gathering ended by the two laws of 10/24 (čl. 33 and čl. 24); whether anything else of it is left was not checked |

This section replaces what the 'Not ingested' row of the internal affairs record above says of assembly and public events. Amendment check (2026-12-25): the registers of 2024 and 2025 and the text of 11/24, 12/24, 1/25 to 4/25, 7/25, 9/25 to 13/25 and 1/26 to 15/26; nothing amends them. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 135 (assembly) and 100 (events), MH-2031; conventions: `corpus/conventions/misdemeanours.md`.

## SBK: appeals against the cantonal administration; the law on cantonal administration (MH-2058)

Recipe: `scripts/corpus/sbk_appeals_commission.py`. Searched on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Odluka o osnivanju Komisije za drugostepeno upravno rješavanje (Government) | 7/26 (9. 6. 2026, item 583, pp. 2338–2339) | **Ingested**, Bosnian edition, as published |
| The decision of 2003 on the same commission | 11/03, 7/06, 9/06, 12/08, 4/20, 11/22 | Ended by 7/26 čl. 10; only 4/20 and 11/22 are online. Not ingested |
| Zakon o kantonalnoj upravi (Croatian edition: Zakon o županijskoj upravi) | 5/98, 10/01, 15/01 | **Not ingested: no official text online** |
| Zakon o Vladi Srednjobosanskog kantona | 5/03 (consolidated), 14/03 | **Not ingested: no official text found.** The decision rests on its čl. 17 st. 1 tač. g) and čl. 30 |

- **7/26**: the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/NOVINE%207-26.pdf` (SHA-256 `357ae9cd…e15350`), 249 pages with a text layer; Croatian edition on p. 2188.
- **Zakon o kantonalnoj upravi, where it was looked for**: the Government's gazette list (nothing before 2013), the Assembly's pages 'Propisi' and 'Zakoni' (laws of 2023 to 2026 only), five web searches. The Wayback Machine was offline that day,
  so its list of the Government's site was not searched again for this title.
- **Whether it is in force**: no repeal was found in the issues posted from 2013 to 15/26, and acts of the canton cite it as valid, as '5/98, 10/01 i 15/01' (čl. 30 and 53, as the basis of ministers' and Government acts; last in 15/26 of 24. 12. 2026). Issues before 2013 were not read.
- **A lead only**: a law office's site (advokat-prnjavorac.com) shows a text of the law. It is not an official source, so nothing was taken from it and no conclusion rests on it. It gives a rule on appeals only for administrations within a ministry (čl. 24)
  and for inspectors (čl. 89), none for a ministry's own decisions. To check against 5/98 when the gazette office supplies it.
- **Constitution of the canton** (`https://skupstina.sabor.sbk-ksb.gov.ba/media/attachments/2024/07/10/ustav-sbk-hr.pdf`, SHA-256 `b985751c…01cc6`, Croatian): searched for 'žalb', 'priziv' and 'drugostup'; no hit. Ingested in MH-2074 from the Bosnian edition (last section), where čl. 59 and 60 speak of appeals to the cantonal court only.
- **To request from the Government's gazette office**: 5/98, 10/01, 15/01, 5/03, 14/03.

## SBK: decree on working bodies and their fees (MH-2073)

Recipe: `scripts/corpus/sbk_working_bodies.py`. Searched on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela … | 4/26 (18. 3. 2026, item 305, pp. 1537–1540) | **Ingested**, Bosnian edition, as published |
| The decision of 2005 it replaces | 3/05, 12/05; ended by 4/26 item 366 (p. 1606) | Not ingested, not looked for |
| Zakon o platama i naknadama u organima vlasti (its basis, čl. 38) | 12/25 (26. 11. 2025) | **Ingested** in MH-2078, next section |

- **4/26**: the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/NOVINEE%204-26.pdf` (SHA-256 `b02b475a…d6eb23`), 436 pages with a text layer; the decree is on 0-based pages 286 to 289.
- **Amendment check**: the text of all eleven issues 5/26 to 15/26 was searched for the title and for '4/26'; they cite the decree, none amends it. The file of 14/26 is named only `images/NOVINE/Binder1.pdf`.

## SBK: law on pay and fees in the bodies of government (MH-2078)

Recipe: `scripts/corpus/sbk_pay.py`. Searched on 2026-12-25.

- **12/25** (26. 11. 2025, item 1225): the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/novine%2012%20slz.pdf` (SHA-256 `b2a1c5c9…ca499e4`), Bosnian edition on 0-based pages 2 to 10. As published.
- **Amendment check**: the texts of 13/25 and 1/26 to 15/26 (12/26 is at `/files/SN%20-%20br.%2012.pdf`) were searched for the title in the three languages, for '12/25' and for corrections. Acts cite the law; none amends, corrects or ends it. 2/26 has two and 7/26 one page with almost no text layer; they were not read.
- **Not ingested**: the earlier law it ends (2/12, 3/12, 5/14, 7/14, 12/15, 15/17, 2/19, 5/24); three acts of 2/26 made under it or beside it (item 27, decision on the flat payment; item 29, Uredba o naknadama koje nemaju karakter plate i dodatku na platu, basis čl. 39; the decree on official travel costs).

## Srednjobosanski kanton: Constitution (MH-2074)

Recipe: `scripts/corpus/sbk_constitution.py`. Read on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Ustav Srednjobosanskog kantona | 1/97, 5/97, 6/97, 2/98, 7/98 (correction), 8/98, 10/2000, 8/03, 2/04, 14/04 | **Ingested**, Bosnian edition, the Assembly's text with Amendments I to LXIX built in |

- **Bosnian edition**: `https://skupstina.sabor.sbk-ksb.gov.ba/media/attachments/2024/07/10/ustav-sbk-bs1.pdf` (71 pages, SHA-256 `125cffff…a17b30`), linked from the Assembly's page `/index.php/bs/osnovni-akti/ustav`. Its text layer has the right letters.
- **Croatian edition**: `…/ustav-sbk-hr.pdf` (72 pages, SHA-256 `b985751c…01cc6`), from `/index.php/hr/temeljni-akti/ustav`; its font gives Ţ, ţ, ĉ, Ĉ, Ċ, ċ for Ž, ž, č, Č, Đ, đ. Used only to compare čl. 34 and 97: the same.
- **Both files** are dated November 2014 and hold the text of 1996, the amendments, the correction and the consolidated text. Neither says who made the consolidation. No Serbian edition is linked.
- **The site is slow**: some requests got no answer for a minute and worked when repeated.
- **Later amendments**: none. Acts in 8/26, 14/26 and 15/26 cite the Constitution up to 14/04.
- **Not seen**: the gazette pages (issues before 2013 are not on the Government's site), so the dates of issues 1/97 and 8/03 are not known.
