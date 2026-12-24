# Sources: Srednjobosanski kanton

Records of the sources of particular acts of Srednjobosanski kanton / Kanton Središnja Bosna (`canton-srednjobosanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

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

### SBK: education laws (MH-193)

Roadmap phase 5, Srednjobosanski kanton, education. Recipe: `scripts/corpus/sbk_education.py`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o visokom obrazovanju | Službene novine Srednjobosanskog kantona 4/13 (item 105; Assembly, XXI session, 29. 1. 2013, Broj: 01-02-27/13; promulgated by the Ukaz of 30. 1. 2013, item 104) | **Ingested**, as published (no amending act to 13/26), the Bosnian edition; 163 articles; 791 norms |
| Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu) | 11/01, 17/04 | Ingested in part in MH-765 from the scans (below, 'SBK: primary school law') |
| Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu) | 11/01, 17/04 and a 2012 amendment cited as '15/12', '5/12' or '15/02' | Ingested in MH-766 from the scans without the 2012 amendment (below, 'SBK: secondary school law') |
| Zakon o predškolskom odgoju i obrazovanju, Zakon o obrazovanju odraslih osoba, Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava, Zakon o priznavanju inostranih obrazovnih isprava (8/26) | seen in the registers and on the Ministry's site, not read | Outside "primary, secondary and higher education"; ingested in MH-767 (section below), the nostrification law repealed |

Files: the whole issue 4/13 on the Government's site, linked from 'Dokumenti' (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`):
`https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2013/Slubene%20novine%20SBK%20br.4%20-%202013.pdf` (951 158 bytes,
SHA-256 `cd51f8c379ce5b0461e074abc6aca83880448aa96e059991e61e09ebefa10e2d`, checked by the recipe). The page links the
issues of 2013 (only 1, 2, 4 and 5), 2014–2023 (one file per issue, some years also a separate 'OGLASI' file and a
chronological register), and a selection of 2024–2026 files under `/media/documents/`, `/images/NOVINE/` and `/files/`,
named loosely ('NOVINE 8-26.pdf', 'Binder1 sluzbene novine 13-26.pdf', 'SN - br. 12.pdf'); issues before 2013 are not
posted. A browser-like user agent works; large files (24 MB) need a long timeout.

How the current versions were found:

- The legal bases of the Ministry's bylaws: the Pravilnik o registru visokoškolskih ustanova i studijskih programa
  (Službene novine KSB 5/26, posted by the Ministry) cites 'Zakona o osnovnom školstvu (… 11/01; … 17/04)', 'Zakona o
  srednjem školstvu (… 11/01; … 17/04 i 5/12)' and 'Zakona o visokom obrazovanju (… 4/13)'.
- The yearly chronological registers posted on the site (2016, 2020, 2021, 2022, 2023, 2024 and 2025, with a text layer;
  the 2025 one is the file 'hronol dn.pdf') list no act amending or interpreting any of the three laws; they list
  amendments of the preschool law and of the adult education law.
- The text of every issue of 2013–2019 and 2026 posted (104 files, read with `pdf_text.py`; 2/17 parts II and III have no
  text layer) was searched for the three laws' titles in Bosnian and Croatian ('osnovnoj školi', 'osnovnom školstvu',
  'srednjoj školi', 'srednjem školstvu', 'visokom obrazovanju'): every citation of the higher education law gives '4/13'
  alone (2014–2026, the latest 5/26, 6/26, 7/26, 8/26). The Government's work programmes plan amending laws: for the
  primary school law (8/14, 10/15, 2/16, 2/17, 2/18, 5/19, 4/26), the secondary school law (2/18, 5/19) and the higher
  education law (2/17, 2/18, 5/19); none appears in the issues and registers read. The primary school law is cited
  as '11/01, 17/04' (once '10/01, 17/04', 10/15); the secondary school law as '11/01, 17/04, 15/12' in most acts, '11/01,
  17/04, 5/12' (4/17, 8/18) and '11/01, 17/04, 15/02' (10/17, 11/17).
- The Ministry of Education's site (`https://mozks-ksb.ba/dokumenti/osnovno-obrazovanje/`, `/srednje-obrazovanje/`,
  `/visoko-obrazovanje/`, `/pravni-dokumenti/`) posts the three laws and the 2004 amendments: the primary and secondary
  laws and their amendments as scans with no text layer (`wp-content/uploads/2019/11/Zakon-o-osnovnom-skolstvu.pdf`, 17
  pages; `…/Zakon-o-srednjoj-skoli.pdf`, 22 pages; `…/Zakon-o-izmjenama-i-dopunama-zakona-o-osnovnom-skolstvu.pdf` and
  `…/Zakon-o-izmjenama-i-dopunama-zakona-o-srednjem-skolstvu.pdf`, 6 pages each), the higher education law as a Word-made
  PDF of the Croatian text (`…/Zakon-o-visokom-obrazovanju.pdf`, 57 pages, 'Članak', 'Sabor Kantona'; not a gazette page,
  not used). The links on the Government's page to the Ministry's old site (`www.mozks-ksb.ba/Dokumenti/OpciDokumenti/…`)
  answer 404. No copy of the 2012 amendment of the secondary law was found. The runner has no OCR, and transcribing about
  55 scanned pages by hand did not fit this session (follow-ups MH-765, MH-766).
- The Assembly's site (`https://skupstina.sabor.sbk-ksb.gov.ba/`) shows news and session material, no register of laws.

Quirks:

- **No masthead.** The file of 4/13 is a Word-made PDF of one column (Times New Roman with ToUnicode maps) with no
  masthead, running header or page number: it starts with the Ukaz (item 104) and ends with the table of contents. The
  issue's date is not printed, so `meta.json` has no `published` record; the issue holds acts of the Government of 7. 2.
  2013, so it appeared on or after that day.
- **Language edition.** The file holds the Bosnian edition only ('Član', 'Skupština Srednjobosanskog kantona'), as the
  2014 files are named ('bosanski_jezik_sluzbene_novine_N_2014.pdf'); from 2017 most files hold the acts in Bosnian and
  Croatian one after another (also Serbian in some issues).
- **Two-line article title.** The title of čl. 62 is printed over two centred lines and is read as the start of the
  paragraph after it; the recipe splits it off (`headings`).
- **Hyphens.** The issue divides no word at a line end; its two line-end hyphens join compounds
  ('materijalno-' / 'tehničkih', 'ISSN-' / 'u'), kept. Sentences the issue prints on a line of their own inside a numbered
  paragraph (čl. 18, 117, 131, 132, 158) stay in that paragraph.

#### SBK: primary school law (MH-765)

Recipe: `scripts/corpus/sbk_primary_school.py`; transcriptions `scripts/corpus/transcribed/canton-srednjobosanski-zakon-o-osnovnoj-skoli-11-01.txt`
and `…-zakon-o-izmjenama-i-dopunama-zakona-o-osnovnoj-skoli-17-04.txt`; edit list
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-osnovnoj-skoli.json` (19 edits). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu) | 11/01 (24. 8. 2001, item 148, pp. 465–483; Assembly 23. 8. 2001, Broj: 01-38-455/01), Zakon o izmjenama i dopunama 17/04 (30. 12. 2004, item 344, pp. 1213–1218; Broj: 01-02-633/04) | **Ingested in part** (Bosnian edition, 17/04 applied): 89 articles, 362 norms. **čl. 6–12 and 92–99 are missing: the only copy found lacks the gazette's pages 466 and 482** |
| Odluka Visokog predstavnika 290/04 (7. 7. 2004) enacting the Zakon o izmjenama i dopunama | 11/04 | Read on ohr.int, not ingested: 17/04 čl. 18 confirms it in the same 18 articles, in slightly other words; used to check the 17/04 transcription |

- **The files are gazette pages**, one 1654 × 2338 JPEG a page, both editions side by side (11/01: Croatian left, Bosnian
  right; 17/04: Bosnian left). `Zakon-o-osnovnom-skolstvu.pdf` (SHA-256 `49dbadd3…451e`) has the pages 465, 467–481 and
  483: **466 and 482 were not scanned**. `Zakon-o-izmjenama-i-dopunama-zakona-o-osnovnom-skolstvu.pdf` (`46bc4143…ffc40`) is
  complete.
- **Looked for the two pages, without result:** the Ministry's `/hr/` path (same file); its media list
  (`/wp-json/wp/v2/media?search=osnovn`, `skolstv`, `zakon`); the old site's file in the Wayback Machine (only redirects and
  a 404 archived); the state Ministry of Civil Affairs' list of education laws (`mcp.gov.ba`, 'Nadležne institucije sektora za
  obrazovanje', read in the Wayback Machine: its 'Zakon o osnovnom školstvu SBK.pdf' is the 17/04 file, its 'Zakon o srednjoj školi
  SBK.pdf' the Ministry's secondary law file); the scan of the secondary school law (starts on p. 483); the canton's primary teachers'
  union (`nssooiosbk.com.ba/dokumenti`: file gone, its archived first megabyte is byte for byte the Ministry's file); the
  schools' pages (OŠ Busovača, OŠ Kiseljak: links to the Ministry's file); web searches. The full text is only in a commercial
  database, which `corpus/SOURCES.md` excludes (not opened). The pages have to come from the Assembly, the
  Government's gazette office or a library.
- **Looked for again on 2026-12-22 (MH-851), without result; handed back to the owner.** The Ministry's file is unchanged (same
  SHA-256, `last-modified` 19. 7. 2023); its list 'Pravni dokumenti' and its media list (searched for `osnovn`, `skolstv`, `školi`,
  `zakon`, `2001`, `466`, `482`, `sluzbene`) add only a second copy of the 17/04 file (`/2025/12/…-Sl.novine-KSB-br-17_2004.pdf`, same
  SHA-256). The Assembly's 'Zakoni' pages start in 2023; the Government's gazette list starts in 2013 (`/media/documents/sluzbene/2001/`:
  404). The union's file is still 404, its media list has no other copy of a law. The Wayback Machine's URLs of the Ministry's,
  Assembly's and union's sites with 'osnovn', 'skolstv', 'zakon', '11-01' or '2001' (the Ministry's list was cut at 400 entries) showed no other copy.
  Four new web searches gave only the commercial database (not opened; what the search summaries repeat of it is not used). **To
  request:** Službene novine Srednjobosanskog kantona 11/01 of 24. 8. 2001, pages 466 and 482 (item 148), from the Government's gazette
  office (Ured za zakonodavstvo) or the Assembly in Travnik, or a library holding the gazette; the whole issue would be better.
- **The adult education provisions no longer apply.** Zakon o obrazovanju odraslih osoba (5/17, 14. 4. 2017, item 185, read in
  the whole issue `/media/documents/sluzbene/2017/Sluzbene_novine_SBK_5_2017.pdf`, Croatian edition) čl. 48: from its entry into force
  (22. 4. 2017) 'prestaju se primjenjivati odredbe Zakona o osnovnom školstvu … i Zakona o srednjem školstvu (…) koje se
  odnose na obrazovanje odraslih osoba', naming no article. It matters for MH-766 and MH-767 too: MH-193 did not find it.
- **Lead for MH-766:** a web search lists a 'Zakon o srednjem školstvu (s unesenim izmjenama)' of this canton on `asubih.ba`
  (`/wp-content/uploads/2018/12/Zakon-o-srednjem-školstvu-Srednjobosanskog-kantona.pdf`), a students' union site, not
  official: a reading aid for the scan and for the 2012 amendment. Not opened here.
- **Rendering:** `scripts/corpus/jpeg_gray.py` decodes the pages; columns cropped at full size read well. The scan fades one or two
  lines near the foot of many pages (`meta.json` notes list them). A second reader compared every 11/01 page with the
  transcription and found no difference.

#### SBK: secondary school law (MH-766)

Recipe: `scripts/corpus/sbk_secondary_school.py`; transcriptions `scripts/corpus/transcribed/canton-srednjobosanski-zakon-o-srednjoj-skoli-11-01.txt`
and `…-zakon-o-izmjenama-i-dopunama-zakona-o-srednjoj-skoli-17-04.txt`; edit list
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-srednjoj-skoli.json` (27 edits). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu) | 11/01 (24. 8. 2001, item 150, pp. 483–504; Assembly 23. 8. 2001, Broj: 01-38-456/01), Zakon o izmjenama i dopunama 17/04 (30. 12. 2004, item 346, pp. 1219–1224; Broj: 01-02-635/04) | **Ingested** (Bosnian edition, 17/04 applied): 132 articles, 457 norms |
| Zakon o izmjeni Zakona o srednjoj školi | 15/12 | **Not found on any official site, not applied**; most probably rewrote čl. 64 |
| Odluka Visokog predstavnika (7. 7. 2004) enacting the Zakon o izmjenama i dopunama | 11/04 | Read on ohr.int (`/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-srednjoj-skoli/`; the page ending `-2` is Zapadnohercegovački kanton's), not ingested: 17/04 čl. 21 confirms it; used to check the 17/04 transcription |

- **Files:** `Zakon-o-srednjoj-skoli.pdf` (SHA-256 `9afd87da…b37b2`, 22 pages, all of pp. 483–504) and
  `Zakon-o-izmjenama-i-dopunama-zakona-o-srednjem-skolstvu.pdf` (`07609d5d…6951`, 6 pages), one 1654 × 2338 JPEG a page, both editions side
  by side (11/01: Bosnian right; 17/04: Bosnian left). Whole pages read well; the faint lines at the foot were read enlarged.
- **The 2012 amendment.** Its number is '15/12' in the Ministry's rulebooks under čl. 64, 99 and 120 (its 'Srednje obrazovanje' page) and in
  most acts; '5/12' and '15/02' are slips. The rulebook on assessment is adopted 'Na temelju stavka 2. članka 64.', a power čl. 64 st. 2 of
  11/01 does not hold, so the amendment touched čl. 64. A law office's page (`advokat-prnjavorac.com`, unofficial, a lead only)
  names it 'Zakon o izmjeni Zakona o srednjoj školi' with two articles and differs from 11/01 with 17/04 only in čl. 64. Looked for
  without result: the Ministry's media list (`/wp-json/wp/v2/media?search=srednj`, `skolst`, `zakon`, `izmjen`), its old site and the
  Government's site in the Wayback Machine (CDX lists; no 2012 issue), web searches. The Assembly, the Government's gazette office or a
  library has to give the issue.
- **Looked for again on 2026-12-22 (MH-854), without result; handed back to the owner.**
  - *Ministry:* the media list (searched for `srednj`, `skolst`, `zakon`, `izmjen`, `ocjenj`, `vrednov`, `novine`, `2012`, `15/12`, `15-12`) and the
    pages 'Srednje obrazovanje' and 'Pravni dokumenti' have no file of it. In 2019 the Ministry's old list (Wayback Machine,
    `www.mozks-ksb.ba/Dokumenti/Index/113`) named one file 'Zakon o izmjenama i dopunama Zakona o srednjem školstvu (… broj: 17/04 i 15/12)',
    `/uploads/dokumenti/4a3be6d0-1ae6-4217-ae8c-4d445df295a2.pdf`: 404 today and archived only as redirects and a 404, so whether it held
    15/12 is unknown; the file posted now under that name has the six pages of 17/04 only. The archived Bosnian site (`bs.mozks-ksb.ba`,
    'Obrazovanje', 2018) lists only the adult education law.
  - *Government:* its gazette list starts in 2013 (`/media/documents/sluzbene/2012/`: 404). The Wayback Machine has one other act of the same issue,
    `sbk-ksb.gov.ba/images/Propisi_Min.Obnove/Zakon_o_organizovanju_i_djelokrugu_…_SBK_-_SBK_SN_15_2012.pdf` (capture 20191015160754, SHA-256
    `3c130644…8681`; today 404): the Zakon o organizovanju i djelokrugu kantonalnih ministarstava, item 473, Assembly's XVIII session of
    30. 10. 2012, Broj: 01-02-533/12 of 2. 11. 2012. It is an extract with that act and its Ukaz only, but, if its file name is right, it dates
    the issue 15/12 to 2. 11. 2012 or later. Whether the amending law was adopted at the same session is not known.
  - *Assembly:* the archived URLs with 'zakon' or '2012' show laws from 2023 on.
  - *Schools:* MSTŠ Travnik (`msts-travnik.net/wp-content/uploads/2018/11/`) and SMŠ 'Zijah Dizdarević' Fojnica (`smsfojnica.com`, 'Zakoni i
    pravilnici') post the same two files, retyped Bosnian texts with a text layer: 11/01 (`c0744a2d…b259`; čl. 64 as of 2001) and 17/04
    (`3983f529…d314`; Fojnica labels it '7/14', a slip: its footnote says 17/04). Useful to check the transcriptions, not gazette copies. MSŠ
    Gornji Vakuf's site shows no law; no working site of the other schools was found by guessing addresses.
  - *Not completed:* the Wayback Machine was partly offline; its list of the Ministry's URLs was cut at 400 entries, and that of the Government's
    URLs with 'zakon' did not answer. Seven web searches gave only the commercial database (not opened) and the law office's page.
  - **To request:** Službene novine Srednjobosanskog kantona 15/12 (November 2012 or later), the Zakon o izmjeni Zakona o srednjoj školi with its
    Ukaz, from the Government's gazette office (Ured za zakonodavstvo), the Assembly in Travnik, the Ministry, or a library; one request can
    also ask for 11/01 pp. 466 and 482 (MH-851).
- **Unofficial texts seen, not used as text:** the law office's (Bosnian), compared word by word with the 11/01 transcription as a
  check of the reading; `asubih.ba` (Croatian, 'sa unesenim izmjenama': 11/01 with 17/04 only).
- A draft Zakon o strukovnom obrazovanju i obuci (7. 11. 2025, public debate) is on the Ministry's site (`/2026/04/Nacrt-zakona-o-strukovnom-…docx`):
  watch it, it would change the vocational part of the canton's secondary education.

### SBK: preschool, adult education and recognition laws (MH-767)

Roadmap phase 5, follow-up of MH-193. Recipe: `scripts/corpus/sbk_education_acts.py`; edit lists
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-predskolskom-odgoju-i-obrazovanju.json` (5 edits) and
`…-zakon-o-obrazovanju-odraslih-osoba.json` (16 edits). Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju | 10/17 (8. 8. 2017, item 523; Broj: 01-02-427/17), Zakon o izmjenama i dopunama 11/21 (23. 11. 2021, item 588; Broj: 01-02-1034/21) | **Ingested**, the amending law applied; 81 articles; 363 norms. Repealed the law of 11/01 (čl. 79) |
| Zakon o obrazovanju odraslih osoba | 5/17 (14. 4. 2017, item 185; Broj: 01-02-169/17), Zakon o izmjenama i dopunama 10/21 (12. 10. 2021, item 543; Broj: 01-02-819/21) | **Ingested**, the amending law applied; 50 articles; 276 norms |
| Zakon o priznavanju inostranih obrazovnih isprava | 8/26 (27. 7. 2026, item 616; Broj: 01-02-743/26) | **Ingested**, as published; 43 articles; 177 norms |
| Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava | 10/02 | Not ingested: repealed by 8/26 čl. 38 from 4. 8. 2026; the Ministry posts a scan with no text layer |

Files: the whole issues on the Government's site, their paths and SHA-256 values in the recipe (`ISSUES`): 5/17 and 10/17
under `/media/documents/sluzbene/2017/`, 10/21 and 11/21 under `/media/documents/sluzbene/2021/`, 8/26 as
`/images/NOVINE/NOVINE%208-26.pdf`. Pages of the Bosnian text: 5/17 105–114, 10/17 139–149, 10/21 64, 11/21 296–297, 8/26
123–130; the Croatian edition is in the same files (5/17 1–10, 10/17 283–293, 10/21 2, 8/26 235–243). The Ministry (`https://mozks-ksb.ba/dokumenti/predskolski-odgoj/`,
`/obrazovanje-odraslih/`) posts the Croatian texts of 5/17 and 10/17 and of 11/21 (DOCX), and the Bosnian pages of 8/26; not used.

How the current versions were found: the chronological registers (2016, 2020–2025) and the text of the 225 issue files
read for MH-199 (2013 to 13/26) and 14/26 (18. 12. 2026, `/images/NOVINE/Binder1.pdf`, new on the page), searched for the titles and for amending laws: 10/21 and 11/21 are the only ones. Later
acts cite '10/17 i 11/21' (2022–2026, the latest 14/26; sometimes '10/17' alone, 7/26) and '5/17 i 10/21' (2/25). The Assembly's law list for 2026 shows no further law on
them. 3/21 prints the Constitutional Court of the Federation's opinion U-41/19 (19. 1. 2021) on čl. 8 of the adult education
law: its constitutionality not in question, its wording open to criticism; 10/21 rewrote it.

Quirks: the title block of 5/17 is drawn inside čl. 2 on the first Bosnian page (dropped); '(4)Rješenje' (10/17 čl. 70) has
no space; the title of čl. 26 of 10/17 closes with two parentheses; 8/26 prints 'Član 2' without a full stop and '(Član 13.)'
in parentheses. No word is divided at a line end; the line-end hyphens join compounds.

### SBK: rulebook on assessing and advancing teachers (MH-1222)

Recipe: `scripts/corpus/sbk_teacher_assessment.py` (notes in `sbk_teacher_assessment_notes.json`); edit list
`scripts/corpus/amendments/canton-srednjobosanski-pravilnik-o-ocjenjivanju-napredovanju-i-stjecanju-statusa-ucitelja-nastavnika-profesora-i-strucnih-saradnika-u-osnovnim-i-srednjim-skolama-u-srednjobosanskom-kantonu.json`
(12 edits). Read on 2026-12-23.

| Issue | File on the Government's site | Bosnian text (PDF pages) |
|---|---|---|
| 7/21 (29. 7. 2021, item 441) | `/media/documents/7-21%20sbk%20slubene%20novine%20sbk.pdf` | 320–326 (the forms after it) |
| 4/22 (10. 5. 2022, item 429) | `/media/documents/sluzbene/2022/Slubene%20novine%20SBK%20br.%2004-2022.pdf` | 238–239 |
| 6/23 (22. 5. 2023, item 566) | `/media/documents/sluzbene/2023/Slubene%20novine%20SBK%20br.%2006-2023.pdf` | 147 |
| 2/25 (31. 1. 2025, item 226) | `/media/documents/novine%202-25.pdf` | 404 |

- **'3/25' is a wrong citation** (collective agreement for secondary education, 8/26): 3/25 has no act on the rulebook, the 2025 register
  lists it in issue 2. The issue 2/25 cites itself '7/21, 4/22 i 6/23'.
- **The repealed rulebook 9/13**: the issue is not posted (the 2013 list has 1, 2, 4 and 5; guessed addresses: 404), but the Ministry's
  copy is in the Wayback Machine (capture 20180413172002 of
  `http://www.mozks-ksb.ba/Dokumenti/OpciDokumenti/Pravilnik%20o%20ocjenjivanju%20i%20napredovanju%20odgojitelja%20i%20strucnih%20suradnika.pdf`,
  33 pages with a text layer, SHA-256 `3716bbcf…75359a23`; a Croatian text, 31 articles and forms O1 to O6, not a gazette page). It is the
  Pravilnik o ocjenjivanju i napredovanju odgojitelja i stručnih suradnika u predškolskim ustanovama te učitelja, nastavnika/profesora i
  stručnih suradnika u osnovnim i srednjim školama, adopted by the **minister** on 12. 4. 2013 (Broj: 03-38-485/13). Not ingested: repealed.
- The Ministry posts Croatian copies of 7/21 and 6/23 (DOCX) and of 4/22 (`mozks-ksb.ba/wp-content/uploads/2025/12/`); not used.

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
- **Still to request** from the Government's gazette office (Ured za zakonodavstvo), the Assembly in Travnik or a library: 11/01 pp. 466 and 482 (MH-851)
  and 15/12 (MH-854).
