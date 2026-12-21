# Sources: Zapadnohercegovački kanton

Records of the sources of particular acts of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (`canton-zapadnohercegovacki`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## ŽZH: education, health (MH-211, MH-213)

One section for the canton's sweeps, as `corpus/SOURCES.md` has room for one index row only (as for HNK, MH-206); each issue's record is a subsection. The internal affairs laws (MH-215) are a subsection too; the heading keeps its name, as `corpus/SOURCES.md` has no room for a longer index row.

### ŽZH: education laws (MH-211)

Roadmap phase 5, Zapadnohercegovački kanton, education. Recipe: `scripts/corpus/zzh_education.py` (reader
`scripts/corpus/zzh_reader.py`, glyph table `scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json`). Searched
on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj školi | Narodne novine Županije Zapadnohercegovačke 20/17 of 16. 11. 2017 (item 459, pp. 726–746; Assembly, 15. 11. 2017, Broj: 01-02-1-XXVII-1158/17), Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 367, Broj: 01-02-1-XV-679/24) | **Ingested**, 11/24 applied by amend.py; 110 articles, 688 norms |
| Zakon o odgoju i obrazovanju u srednjoj školi | 20/17 (item 460, pp. 746–768), Zakon o izmjenama i dopunama 11/24 (item 368, Broj: 01-02-1-XV-680/24) | **Ingested**, 11/24 applied; 118 articles, 743 norms |
| Zakon o visokom obrazovanju | 10/09 of 6. 7. 2009 (item 309, pp. 906–931; Assembly, 6. 7. 2009) | **Ingested**, as published (no amending act found); 166 articles, 796 norms |
| Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj | 2025 issue of 23. 1. 2025 (Broj: 01-02-1-XX-89/25; applies from the school year 2025/2026; repeals the Zakon o srednjem strukovnom obrazovanju i obuci 22/13) | Not ingested: a special law on vocational secondary education beside the general secondary school law; filed as MH-794 |
| Zakon o predškolskom odgoju i naobrazbi, Zakon o obrazovanju odraslih, Zakon o priznavanju inozemnih obrazovnih kvalifikacija, Zakon o prosvjetnoj inspekciji, Zakon o udžbenicima (with its 2024 amendment) | on the Ministry's media library | Outside "primary, secondary and higher education"; filed as MH-795 |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke) is published by the Assembly
(`skupstina-zzh.ba`); its archive (`/NarodneNovineApp/nn.aspx`) redirects to a login page (`/Login.aspx`, subscribers
only; 2026-12-20). The Government's site (`vladazzh.gov.ba`, ASP.NET) links the ministries; its 'Propisi i zakoni' are the
Government's own law and rules of procedure. The **Ministry of Education, Science, Culture and Sport** (Ministarstvo
obrazovanja, znanosti, kulture i športa, `https://mozkszzh.gov.ba`, WordPress) posts the sector's laws in its media
library: `https://mozkszzh.gov.ba/wp-json/wp/v2/media?search=zakon&per_page=100` lists 19 files (2023–2025), each under
`/wp-content/uploads/YYYY/MM/`. The Zavod za odgoj i obrazovanje (`zavod-zzoo.com`) has no WordPress API.

**Files read** (SHA-256 checked in the recipe):

- `2023/11/Zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf` (17 914 518 bytes, 21 pages, SHA-256
  `6bcad0f5635de5224f09ff214e86e60f3ac444fb367b754e806be0289ac4d1fe`): pages 726–746 of 20/17;
- `2023/11/Zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli.pdf` (19 338 862 bytes, 23 pages,
  `8d95f82736e3095b4301defcbb0c2090507854f657ce7da9489f97cdffd1b434`): pages 746–768 of 20/17 (the law from item 460 to its
  signature on p. 768, then other acts of the issue);
- `2023/11/Zakon-o-visokom-obrazovanju.pdf` (21 460 995 bytes, 26 pages,
  `2ebea7daf55e62c30fb20abe28e51dbe6d2bde95c5f4c0a31d1057e7bddb2640`): pages 906–931 of 10/09;
- `2024/08/Zakon-o-izmjenama-i-dopunama-Zakona-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf` (236 169 bytes,
  `80cc9e40cd59ac9b4715db3786a7fd22bb512982f654eb05291743e29fd1d32c`) and `…-u-srednjoj-skoli.pdf` (228 310 bytes,
  `869c59ee6a3a8f807f3a971923694c2c427c279bb0a6b54bd1e8afc343f9d350`): pages 455 ff. of 11/24 ('UTORAK 28. SVIBNJA 2024.
  STRANICA 455 - BROJ 11'), a text layer with ToUnicode (pdf_text.py), each file holding both amending laws (items 367
  and 368) and the end of item 366.

**The base laws' files** are 'Microsoft: Print To PDF' copies of scanned gazette pages traced to filled paths: no text
layer, no font, every glyph one path. The trace repeats each glyph as one fixed path, so `outline_text.py`'s shape keys
identify it (234 shapes in the primary school law's file; the other two add 15 and 33, nearly all in other acts or in
italic and heading letters). Two columns of 9-point Times, running header 'STRANICA N - BROJ 20 … NARODNE NOVINE …
ŽUPANIJE ZAPADNOHERCEGOVAČKE'. Word spaces come from the gaps alone: justified lines are compressed or letter-spaced, so
the threshold follows each line's median gap (`zzh_reader.threshold`). Checked: every word not in the corpus's
vocabulary and every word pair the corpus joins or word it splits (ad hoc scripts, results read on renderings of the
page with `render_outlines.py --crop`); the reader's fixes ('IS SN' → 'ISSN', '(2 )Studijski') and the misprints kept
as printed are in the recipe and the acts' `meta.json` notes. The issues divide no word at a line end: every line-end
hyphen joins a compound, listed per act in the notes.

**Amendment check.** The 11/24 amending laws cite their base as '„Narodne novine Županije Zapadnohercegovačke“, broj:
20/17' alone, so no act amended the school laws between 2017 and 2024; the Ministry lists nothing later (2026-12-20).
For the higher education law the Ministry posts the 10/09 file alone; the later education laws it posts do not cite
it with amendments, and a web search found no amending act. The gazette's lists of acts were not available (login), so
neither check covers the gazette's registers; the 2025–2026 issues were not read.

### ŽZH: health care laws (MH-213)

Roadmap phase 5, Zapadnohercegovački kanton, health. Recipe: `scripts/corpus/zzh_health.py`; edit list
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json` (36 edits). Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti | Narodne novine Županije Zapadnohercegovačke 3/13 of 8. 2. 2013 (item 27, pp. 38–73; Assembly, 8. 2. 2013, Broj: 01-02-1-XXIV-136/13); Zakoni o izmjenama i dopuni / dopunama 21/17 (item 481, Broj: 01-02-1-XXVIII-1218/17), 23/20 (item 372, Broj: 01-02-1-XVIII-868/20), 19/22 (item 469, Broj: 01-02-1-XXX-696/22) | **Ingested**, the three amending laws applied by amend.py; 209 articles (čl. 61a inserted, čl. 202 deleted), 994 norms. It ended the application of the earlier law 7/99 (čl. 207; not ingested) |
| Zakon o ljekarničkoj djelatnosti | 6/21 of 31. 3. 2021 (item 195, pp. 370–382; Assembly, 31. 3. 2021, Broj: 01-02-1-XXII-336/21) | **Ingested**, as published (no amending law); 69 articles, 328 norms |
| Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja Zavoda za javno zdravstvo ŽZH; the four laws of the same title on the Dom zdravlja Široki Brijeg, Ljubuški, Posušje and Grude | adopted 20. 10. 2023 (11th session); the Zakoni o izmjeni of the Zavod's and the Dom zdravlja Grude's laws adopted 23. 1. 2025 (20th session); gazette numbers not read | Not ingested: laws on single health institutions whose gazette text was not found on a free official site (the Assembly posts only the proposals; the Ministry, the Zavod za javno zdravstvo and the insurance institute do not list them); filed as MH-796 |
| Zakon o zdravstvenom osiguranju (cantonal) | on the insurance institute's site (zzozzh.com, 'Zakoni': 'ZAKON-O-ZDRAVSTVENOM-OSIGURANJU-sa-izmjenama.pdf') | Not ingested: health insurance, not health care (as MH-168, MH-177 left the cantonal insurance laws) |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke) is published by the Assembly
(`skupstina-zzh.ba`); its archive ('E - Narodne novine', `/NarodneNovineApp/nn.aspx`) needs a subscriber's login. The
**Ministry of Health, Labour and Social Welfare** (Ministarstvo zdravstva, rada i socijalne skrbi ŽZH,
`https://mzrss-zzh.com`, Joomla) posts the sector's acts on its page 'Propisi' (`/index.php/propisi1`), grouped by sector
('Sektor zdravstva → Zakoni ŽZH', 'Pravilnici ŽZH', 'Mrtvozorstvo'; 'Sektor rada', 'Sektor socijalne skrbi'), each file
under `/propisi/sektor-zdravstva/zakoni-zzh/<file name>` (file names with spaces and diacritics, URL-encoded). Its health
laws: the Zakon o zdravstvenoj zaštiti 3/13 and its three amending laws, and the Zakon o ljekarničkoj djelatnosti 6/21;
its rulebooks are the canton's pharmacy rulebook and its amendments and the federal rulebook on examining the dead
(not ingested). The insurance institute (`zzozzh.com`, WordPress, page 'Zakoni') posts the same 3/13 issue, the
federal health laws and the cantonal Zakon o zdravstvenom osiguranju; the Zavod za javno zdravstvo (`zjz-zzh.ba`,
'Propisi') posts federal and older laws only.

**Files read** (SHA-256 checked in the recipe; read 2026-12-20):

- `Zakon o zdravstvenoj zaštiti ZZH 3-13.pdf` (590 659 bytes, SHA-256
  `c251f6fdf2884397404e2755480ba5a3425f1a5ac033c6661916aa5add6442e1`): the whole issue 3/13 (masthead 'GODIŠTE XVIII,
  BROJ 3. ŠIROKI BRIJEG 8. VELJAČE 2013.'), the law on pp. 38–73;
- `Zakon o zdravstvenoj zaštiti ZZH 21-17.pdf` (188 226 bytes, `5ff7f2a28658937e0b219659e2eb9b10d17814c8ca672c7f1a549f386dbb6d4d`):
  pp. 1049–1050 of 21/17 (24. 11. 2017; the end of item 480, item 481, items 482–483);
- `Zakon o zdravstvenoj zaštiti ZZH 23-20.pdf` (188 478 bytes, `1b833d87c3a47d50cf106fd8c05b8d236bf6057c396d02878a7e876f229b293a`):
  pp. 594–595 of 23/20 (18. 9. 2020; the end of item 371, item 372, the start of item 373 drawn inside it);
- `Zakon o zdravstvenoj zaštiti ZZH 19-22.pdf` (278 846 bytes, `568ed6725c51f00df0071b2a39ec14e56df04500141467a5a8a2e87123d32932`):
  pp. 1020 ff. of 19/22 (8. 7. 2022; items 468–470);
- `Zakon o ljekarničkoj djelatnosti.pdf` (17 110 881 bytes, `73ed2fffd28313e9e1be53a96e9ee78c0bd71d77d9e0108d635f02bc9b3182fe`):
  the whole issue 6/21 (316 pages, masthead 'GODIŠTE XXVI, BROJ 6. ŠIROKI BRIJEG 31. OŽUJKA 2021.'), the law on pp.
  370–382.

**The issues' text layer.** Two columns of 10-point text with ToUnicode, running header 'STRANICA N - BROJ N …' /
'NARODNE NOVINE' / 'Ž U P A N I J E Z A P A D N O H E R C E G O V A Č K E'. Each list item's label ('a)', 'b)', …) is drawn
after the item's first line on the same baseline, so `pdf_text` reads it as a line of its own after that line; the recipe
puts it back in front (449 labels in 3/13, 322 in 6/21). The item number above each act's enacting clause is a bare number
in the margin that `pdf_text` drops as a page number, so the recipe cuts each act from its title. Paragraph and point
numbers cited at the start of a line ('iz stavka' / '(1) ovoga članka', 'točka a) i' / 'c) ovoga Zakona', 'iz članka' /
'77. stavak (3)') are rejoined to the line before. The issues divide no word at a line end; every line-end hyphen joins a
compound (14 in 3/13, 3 in 6/21, 1 in 21/17). Words printed without a space ('kojuna', 'točkac)', 'članka59.' in 6/21)
have no space glyph and no gap in the text layer and are kept as printed; the only gaps between 0.1 and 0.2 em are the
letter-spaced first lines of the enacting clauses.

**Amendment check.** Each amending law of the Zakon o zdravstvenoj zaštiti cites those before it ('3/13 i 21/17' in 23/20,
'3/13, 21/17 i 23/20' in 19/22). The Assembly's site was read for later ones: its pages 'Poziv na sjednice' (61 session
invitations, 20. 11. 2018 to 16. 12. 2026), 'Priopćenja' (58), 'Zapisnici sa sjednica' (47) and 'Izvješća o radu Skupštine'
(the work reports for 2020, 2021, 2022, 2023 and 2025; none for 2024), listed through the pages' 'load more' postback and
read as text (`Opsirnije.aspx?id=N`). They show the 2020 and 2022 amending laws adopted (sessions 18 and 30), the
pharmacy law adopted on 31. 3. 2021 (session 22; withdrawn from the agenda of session 18 in September 2020, and a motion to withdraw it again rejected), and, in the work report for 2025, a 'Zakon o
izmjenama i dopunama Zakona o zdravstvenoj zaštiti' and a 'Zakon o izmjenama i dopunama Zakona o ljekarničkoj djelatnosti'
among the Ministry's planned laws, both 'Nije razmatrano' (not considered). No later amending law of either act. The
gazette's own lists need a login and were not read; decisions of the Constitutional Court of the Federation published only
in Službene novine FBiH were not searched. The same pages show the five health institution laws of 2023 and their 2025
amendments (table above).

### ŽZH: internal affairs laws (MH-215)

Roadmap phase 5, Zapadnohercegovački kanton, internal affairs. Recipe: `scripts/corpus/zzh_internal_affairs.py` (page reader
`scripts/corpus/zzh_gazette.py`, notes `scripts/corpus/zzh_internal_affairs_notes.py`); edit lists
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-unutarnjim-poslovima.json` and
`…-zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke.json`; transcriptions
`scripts/corpus/transcribed/canton-zapadnohercegovacki-ispravka-zakona-o-unutarnjim-poslovima-1-04.txt` and
`…-prijedlog-zakona-o-izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-27-23.txt`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima | Narodne novine ŽZH 12/03 (item 190), 1/04 (Ispravka, item 12), 16/08, 14/16, 15/21 | **Ingested**: 12/03 as published (gazette pages with a text layer, the Ministry's 2015 copy from the Wayback Machine) with 1/04 and the three amending laws applied (114 edits; 16/08 deleted 56 articles and renumbered the rest); 45 articles, 193 norms |
| Zakon o policijskim službenicima Županije Zapadnohercegovačke | 8/07 (item 205), 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25 | **Ingested**: 8/07 as published with the nine amending laws applied (40 edits); 27/23 from the Government's bill as adopted (the gazette text not found); 144 articles, 823 norms |
| Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke | adopted at the Assembly's 26th session, June 2026 (gazette number not found) | **Not ingested** (a pay law; only its bill, a scan, was found). Applies from 12. 12. 2026 and repeals the police officials law's provisions on pay 'ako su drugačije uređene ovim Zakonom' (its čl. 36 a); recorded in the police law's `meta.json` notes |
| Zakon o oružju i streljivu (5/17, 16/18, 9/19, 2/21), Zakon o javnom redu i miru (4/09), Zakon o javnim priredbama (17/24), Zakon o mirnom okupljanju (17/24), Zakon o sprječavanju nereda na sportskim natjecanjima, Zakon o sigurnosti prometa na cestama (with 17/15, 10/17) | on the Ministry's page | Not ingested: weapons, public order, events, assembly, sports events and road traffic, outside 'internal affairs and police officials' (as for the other cantons) |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke, Croatian only) is published by the
Assembly; its online archive (`https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx`) redirects to a login page
(`Login.aspx?ReturnUrl=…`), so no issue was read there. The **Ministry of Internal Affairs** (`https://mupzzh.gov.ba`; `mupzzh.ba`
and `www.mupzzh.ba` redirect there; WordPress) has a page 'Zakoni i propisi' (`/zakoni-i-propisi/`) linking the laws it applies as
PDFs under `/wp-content/uploads/` ('Preuzmi PDF'): the gazette pages of each act and amending act, most with a text layer
(Times New Roman with ToUnicode), the 2003–2004 ones as scans (Canon iR-ADV 4225, 2022, a JPEG background with CCITT masks,
read with `scripts/corpus/g4.py --place`). The Ministry's former site (`mupzzh.ba`, 2015, `wp-content/uploads/2015/05/…`) is in
the Wayback Machine (`web.archive.org/cdx/search/cdx?url=mupzzh.ba/*`). The **Assembly** (`skupstina-zzh.ba`, ASP.NET) posts the
calls to its sessions with the bills as scans (`Opsirnije.aspx?id=N`, files under `/Documents/<year>/<id>/`), press releases of
its sessions, minutes (a PDF whose fonts carry no Unicode map: unread) and yearly reports on its work listing the laws adopted
('Izvješća o radu Skupštine', 2020–2023; `Default.aspx?id=35`). The Government's site (`vladazzh.gov.ba`) posts only its own
Zakon o Vladi.

**Files of the interior law** (SHA-256 checked in the recipe):

- `http://mupzzh.ba/wp-content/uploads/2015/05/Zakon-o-unutarnjim-poslovima1.pdf`, read as
  `https://web.archive.org/web/2020id_/http://mupzzh.ba:80/wp-content/uploads/2015/05/Zakon-o-unutarnjim-poslovima1.pdf` (64 797
  bytes, SHA-256 `6e018ad03860177cae0d7b2101bc7d6e1493b9482bc13d30636de7debf6956b7`): pages 252–264 of 12/03 of 31. 12. 2003 with a
  text layer whose fonts carry č, ć, đ on Windows-1250 code points read as WinAnsi and draw ž and Ž with one code (0x95);
  see the act's `meta.json` notes.
- `https://mupzzh.gov.ba/wp-content/uploads/Zakon-o-unutarnjim-poslovima.pdf` (SHA-256 `1e929bea…be3ad0ec`): the same 13 pages
  as a scan; used to read the case of ž/Ž, the paragraph breaks of čl. 29 and the printed slips.
- `…/Izmjena-Zakona-o-unutarnjim-poslovima-01-04.pdf` (SHA-256 `33885267…5cc8`): 1/04 of 9. 2. 2004, p. 7, a scan: the
  Assembly secretary's 'Ispravka Zakona o unutarnjim poslovima' (item 12), transcribed.
- `…/Izmjena-Zakona-o-unutarnjim-poslovima-16-08.pdf` (16/08 of 10. 11. 2008), `…-14-16.pdf` (14/16 of 14. 7. 2016),
  `…-15-21.pdf` (15/21 of 30. 6. 2021): gazette pages with a text layer (the file names say 'Izmjena'; the acts are 'Zakon o
  izmjenama i dopunama').

**Files of the police officials law:** `…/Zakon-o-policijskim-sluzbenicima-8-07.pdf` (8/07 of 29. 6. 2007, from p. 188),
`…/Izmjene-Zakona-o-policijskim-sluzbenicima-16-07.pdf`, `-13-08.pdf`, `-17-08.pdf`, `-12-15.pdf`, `-4-18-1.pdf`, `-21-21.pdf`,
`-29-21.pdf` and `…/Zakon-o-izmjeni-i-dopuni-Zakona-o-policijskim-sluzbenicima-2-25.pdf`, all gazette pages with a text layer
(SHA-256 in the recipe). The page also lists `Izmjene-Zakona-o-policijskim-sluzbenicima` files for no other issue: **27/23
is not posted**. Its text: the bill in the materials of the Assembly's 10th session (call `Opsirnije.aspx?id=3871`, file
`Documents/2023/3871/Prijedlog Zakona o izmjenama i dopunama Zakona o policijskim sluzbenicima ZZH.pdf`, 16 scanned pages:
covering letter of 19. 7. 2023, the Government's conclusion, the bill on pp. 3–4, then the explanation); the press release of
the session (`Opsirnije.aspx?id=3872`, 8. 8. 2023) reports it adopted unanimously after a short debate; the minutes of that
session (`Documents/2023/5880/Zapisnik10.pdf`) could not be read (no Unicode map in its fonts). Searched for the gazette text:
the Ministry's page, the Wayback Machine for mupzzh.ba / mupzzh.gov.ba, the Assembly's and Government's sites, web search.

**Layout quirks** (both acts; `zzh_gazette.py`): two columns; the paragraph and list labels hang in the margin and the content
stream draws them after their first line, so they are put back by position; dashes drawn as two hyphens; article headings
bold from 2007 on (in 12/03 in the body font); tables printed in columns (police law čl. 101, 112) written as rows. The
gazette divides no word at a line end in these issues.

**Amendment check.** See the acts' `meta.json` notes: the citations in the latest amending acts and in the Assembly's acts of
2025–2026, the Assembly's yearly reports 2020–2023 and its session agendas of 2024 – December 2026. Not checked: the gazette's
own archive (login), issues after mid-December 2026.
