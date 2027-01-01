# Sources: Srednjobosanski kanton: education

Part of `corpus/sources/canton-srednjobosanski.md`, which names the other parts; moved here word for word.

## SBK: education (also preschool, adult, recognition), health care, internal affairs, interior law, police pay, spatial planning and construction (MH-193, MH-195, MH-197, MH-199, MH-767, MH-773, MH-977)

### SBK: education laws (MH-193)

Roadmap phase 5, Srednjobosanski kanton, education. Recipe: `scripts/corpus/sbk_education.py`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o visokom obrazovanju | Službene novine Srednjobosanskog kantona 4/13 (item 105; Assembly, XXI session, 29. 1. 2013, Broj: 01-02-27/13; promulgated by the Ukaz of 30. 1. 2013, item 104) | **Ingested**, as published (no amending act to 13/26), the Bosnian edition; 163 articles; 791 norms |
| Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu) | 11/01, 17/04 | Ingested in part in MH-765 from the scans (below, 'SBK: primary school law') |
| Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu) | 11/01, 17/04 and 15/12 (a few acts cite '5/12' or '15/02', slips) | Ingested in MH-766 from the scans, 15/12 applied in MH-1737 (below, 'SBK: secondary school law') |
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
  answer 404. No copy of the 2012 amendment of the secondary law was found there (it was in MH-1731). The runner has no OCR, and transcribing about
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
`scripts/corpus/amendments/canton-srednjobosanski-zakon-o-srednjoj-skoli.json` (28 edits). Searched on 2026-12-22; 15/12 applied on 2026-12-25 (MH-1737).

| Act | Gazette | Status |
|---|---|---|
| Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu) | 11/01 (24. 8. 2001, item 150, pp. 483–504; Assembly 23. 8. 2001, Broj: 01-38-456/01), Zakon o izmjenama i dopunama 17/04 (30. 12. 2004, item 346, pp. 1219–1224; Broj: 01-02-635/04) | **Ingested** (Bosnian edition, 17/04 and 15/12 applied): 132 articles, 458 norms |
| Zakon o izmjeni Zakona o srednjoj školi | 15/12 (7. 12. 2012, item 469, pp. 1361–1362) | Found in MH-1731 (the whole issue: `canton-srednjobosanski.md`, "law on fire protection"), **applied** in MH-1737 (`scripts/corpus/sbk_issue_15_12.py`); rewrites čl. 64. Its čl. 1 st. (2), the Ministry's power to regulate assessment, stays outside the act (`meta.json`) |
| Odluka Visokog predstavnika (7. 7. 2004) enacting the Zakon o izmjenama i dopunama | 11/04 | Read on ohr.int (`/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-srednjoj-skoli/`; the page ending `-2` is Zapadnohercegovački kanton's), not ingested: 17/04 čl. 21 confirms it; used to check the 17/04 transcription |

- **Files:** `Zakon-o-srednjoj-skoli.pdf` (SHA-256 `9afd87da…b37b2`, 22 pages, all of pp. 483–504) and
  `Zakon-o-izmjenama-i-dopunama-zakona-o-srednjem-skolstvu.pdf` (`07609d5d…6951`, 6 pages), one 1654 × 2338 JPEG a page, both editions side
  by side (11/01: Bosnian right; 17/04: Bosnian left). Whole pages read well; the faint lines at the foot were read enlarged.
- **The 2012 amendment, how it was looked for before it was found (MH-1731).** Its number is '15/12' in the Ministry's rulebooks under čl. 64, 99 and 120 (its 'Srednje obrazovanje' page) and in
  most acts; '5/12' and '15/02' are slips. The rulebook on assessment is adopted 'Na temelju stavka 2. članka 64.', a power čl. 64 st. 2 of
  11/01 does not hold, so the amendment touched čl. 64. A law office's page (`advokat-prnjavorac.com`, unofficial, a lead only)
  names it 'Zakon o izmjeni Zakona o srednjoj školi' with two articles and differs from 11/01 with 17/04 only in čl. 64. Looked for
  without result: the Ministry's media list (`/wp-json/wp/v2/media?search=srednj`, `skolst`, `zakon`, `izmjen`), its old site and the
  Government's site in the Wayback Machine (CDX lists; no 2012 issue), web searches.
- **Looked for again on 2026-12-22 (MH-854), without result** (found later, in MH-1731).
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
  - **To request** from the Government's gazette office (Ured za zakonodavstvo), the Assembly in Travnik, the Ministry or a library: only 11/01 pp. 466
    and 482 (MH-851). 15/12 with the Ukaz was found in MH-1731.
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

### SBK: rulebook on assessing secondary school pupils (MH-2137)

Recipe: `scripts/corpus/sbk_pupil_assessment.py`. Read on 2026-12-26.

| Source | Address | What it is |
|---|---|---|
| 4/13, item 145 | `https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2013/Slubene%20novine%20SBK%20br.4%20-%202013.pdf` | The gazette issue (SHA-256 `cd51f8c3…efa10e2d`); Bosnian text, PDF pages 77–90. **The text in `corpus/`** |
| The Ministry's copy | `mozks-ksb.ba/wp-content/uploads/2019/11/Pravilnik-o-vrednovanju-i-ocjenjivanju-u%C4%8Denika-u-srednjoj-%C5%A1koli.pdf` | Croatian text (SHA-256 `3cfa307d…4e823b`). Compared with the Bosnian one by paragraphs and numbers of each article: the same rules |

- Adopted by the Ministry on 31. 12. 2012 (Broj: 02-02-1909/12), in force on the eighth day after publication (čl. 36). The posted file has no
  masthead, so **the day of publication is unknown**; the issue holds acts of 8. 2. 2013.
- **Amendments**: none found in the texts of the posted issues of 2013 to 15/26. Not posted, so not read: 3/13 and 6/13 to the end of 2013.
  The Ministry's page and the collective agreement in 8/26 cite the rulebook as '4/13' alone.
- **The primary school counterpart** (the rulebook on assessing primary school pupils, 5/10 with 7/16 and 7/20) is not in `corpus/`. One Bosnian
  text cites '17/16' for 7/16.

### SBK: rulebook on assessing primary school pupils (MH-2144)

Recipe: `scripts/corpus/sbk_primary_pupil_assessment.py` (addresses and full checksums there). Read on 2026-12-26.

| Source | Where | What it is |
|---|---|---|
| 5/10 | the Ministry's page 'Osnovno obrazovanje', `mozks-ksb.ba/wp-content/uploads/2019/11/Pravilnik-o-pra%C4%87enju-napredovanja-…-u-osnovnoj-%C5%A1koli.pdf` | Word-made PDF, Croatian text (SHA-256 `f99b1dd8…7ab72a3d`). **The base text in `corpus/`; not a gazette page** |
| 7/16, item 399 (27. 6. 2016) | the issue on the Government's site, PDF page 77 (Croatian text) | New čl. 14 st. (3). The Ministry's copy ('Pravilnik-o-dopunama-…', `0fe44c8c…4b6d7975`) has the same text |
| 7/20, item 569 (3. 7. 2020) | the issue on the Government's site, PDF page 133 (Croatian text) | New čl. 7 st. (2) and (3) |

- **Not found**: a gazette page of 5/10 (the site starts in 2013), so the day of publication and a Bosnian text of the base are unknown.
- **Amendments**: only these two in the posted issues of 2013 to 15/26. The Croatian text of the collective agreement for secondary education in 8/26 cites '5/10, 7/16 i 7/20'.
- '17/16' in the Bosnian text of 7/20 is a slip for 7/16: 2016 had 14 issues.

### SBK: amending rulebooks 7/16 and 7/20 on assessing primary school pupils (MH-2148)

Recipe: `scripts/corpus/sbk_primary_assessment_amendments.py`; the files, pages and checksums are those of MH-2144 (above), read again on 2026-12-26.

| Act | Croatian text (in `corpus/`) | Bosnian text (compared: the same rules) |
|---|---|---|
| 7/16, item 399 | PDF page 77 | PDF page 254 |
| 7/20, item 569 | PDF page 133 | PDF page 58 |

- Publication days are those of the mastheads and running headers: 27. 6. 2016 and 3. 7. 2020. The signatures give the days of adoption: 3. 6. 2016 and 4. 5. 2020.

### SBK: laws not found, implementing acts found (MH-3012)

Searched on 2026-12-29. "Text layer" means the file was opened and its opening and article numbers seen; no file was compared with a
second copy. Ingest issues: MH-3190 (standards, textbooks, hiring), MH-3191 (school rulebooks), MH-3192 (higher and adult education).
The higher and adult education acts are ingested: `canton-srednjobosanski--higher-education.md`.

**Searched.** 158 issue files of Službene novine SBK (2013–2019, 2026), the registers of 2016 and 2020–2025, the Assembly's work
programmes 2014–2026 and the pages of the Ministry (`mozks-ksb.ba/dokumenti/`). Not covered: issues before 2013 are not posted, and
of 2013 only 1, 2, 4 and 5.

| Law | Result |
|---|---|
| Research | None found. The higher education law 4/13 čl. 6 st. 2 promises a special law within a year |
| Education inspection | None found. The primary law čl. 68 and the secondary law čl. 96 refer to a "special law"; the programmes plan only a general inspection law (drafts 8/14, 10/15, 2/17, 2/18, 5/19, 2/21, 4/25, 4/26) |
| Textbooks | None found. The proposal was postponed at the Assembly's session of 30. 11. 2011; 8/14 planned it again. The rulebook on the textbook standard 6/24 governs instead |
| Primary school law čl. 6–12 and 92–99 | Not searched again; the record of MH-851 stands |

The first six acts of the table are settled in MH-3190 (`canton-srednjobosanski--school-standards.md`): 9/18 is repealed, 11/20 (item 679) replaced it.

The rows from 'Stručno-pedagoški nadzor' to 'Izleti …' and 'Predškolski odgoj' are settled in MH-3191 (`canton-srednjobosanski--school-rulebooks.md`), with amendments this table lacks.

**Implementing acts.** Files under `https://mozks-ksb.ba/wp-content/uploads/` unless another address is given.

| Act | Gazette | File | State |
|---|---|---|---|
| Udžbenički standard | 6/24; am. 4/26, item 378 | `sbk-ksb.gov.ba/media/documents/Binder%206.pdf`; `…/NOVINEE%204-26.pdf` | text layer |
| Pedagoška mjerila, predškolski odgoj | 17/04, 8/06 | `2024/06/Pravilnik.pdf` | scan |
| Pedagoška mjerila, osnovne škole | 8/05 | `2019/11/Pravilnik-o-pedagoškim-mjerilima-za-osnovne-škole.pdf` | text layer |
| Pedagoška mjerila, srednje škole | 15/02 | `2019/11/Pravilnik-o-pedagoskim-mjerilima-za-srednje-skole.pdf` | scan |
| Kriteriji i procedure prijema radnika, smanjenja norme, tehnološkog viška | 9/18 | `sbk-ksb.gov.ba/media/documents/sluzbene/2018/Slubene%20novine%20SBK%20br.9.pdf` | text layer; earlier 4/13, item 146 |
| Kriteriji i procedure za zbrinjavanje nastavnika | not established | `2021/09/Kriteriji-i-procedure-za-zbrinjavanje-nastavnika-….pdf` | scan; may replace 9/18 |
| Stručno-pedagoški nadzor | 6/15 | `2019/11/Pravilnik-o-strucno-pedagoskom-nadzoru-….pdf` | text layer |
| Školski odbori | 8/15 (earlier 5/05) | `2019/11/Pravilnik-o-izboru-imenovanju-i-radu-skolskih-odbora-….pdf` | text layer |
| Djeca s teškoćama u razvoju | 13/06 | `2019/11/Pravilnik-o-odgoju-i-obrazovanju-djece-s-teskocama-….pdf` | text layer |
| Stručni ispit | 3/14; am. 2020, 2/22 | `2025/12/3_14-….pdf`, `2025/12/2_22-….pdf` | text layer |
| Predmetni i razredni ispiti | 10/03 | `2019/11/Pravilnik-o-polaganju-predmetnih-i-razrednih-ispita-u-osnovnoj-skoli.pdf` | text layer |
| Izleti; vlastiti prihodi; registar srednjih škola; eksperimentalni programi | 13/14; 13/15; 3/05; 4/03 | `2019/11/` | text layer |
| Dokumentacija, osnovna and srednja | 9/14; am. in 2020, 2021, 10/25 and 7/20 | `2019/11/`, `2024/03/` | text layer; mostly forms |
| Predškolski odgoj: posebni uvjeti, dokumentacija, program predškole | not established | `2019/10/`, `2024/03/` | text layer |
| Standardi i normativi visokog obrazovanja | 11/13 | `2019/11/Standardi-i-normativi-….pdf` | text layer |
| Akreditacija visokoškolskih ustanova | 5/25 (earlier 6/14, 14/14, 2/20); costs 8/25 | `2025/10/H.-Pravilnik-o-postupku-akreditacije-….pdf`, `2025/09/Odluka-o-visini-troskova-….pdf` | text layer |
| Registar visokoškolskih ustanova | 5/26 (replaces 8/06) | `2026/05/Pravilnik-o-registru-….pdf` | text layer |
| Matičari; diploma; znanstvena područja; akademske titule | 9/13; 5/25; 5/25; 8/25 | `2019/11/`, `2025/08/`, `2025/09/` | text layer |
| Obrazovanje odraslih: standardi; organizator | not established; 2/25 | `2020/01/`, `2025/03/Pravilnik.pdf` | text layer |

Not found: a rulebook on disciplinary measures against pupils or workers of schools. Enrolment is decided by yearly decisions. General
decree on admission to the public sector: 7/19, amended 1/25.
