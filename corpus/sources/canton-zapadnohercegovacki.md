# Sources: Zapadnohercegovački kanton

Records of the sources of particular acts of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (`canton-zapadnohercegovacki`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

## ŽZH: education, health (MH-211, MH-213)

One section for the canton's sweeps, as `corpus/SOURCES.md`, which held the index until MH-768, had room for one index row only (as for HNK, MH-206); each issue's record is a subsection. The internal affairs laws (MH-215) and the spatial planning and construction laws (MH-217) and the other education laws (MH-795) are subsections too; the heading keeps its name, as `corpus/SOURCES.md` has no room for a longer index row (its size limit, `scripts/telemetry/test_corpus_sources.py`).

### ŽZH: education laws (MH-211)

Roadmap phase 5, Zapadnohercegovački kanton, education. Recipe: `scripts/corpus/zzh_education.py` (reader
`scripts/corpus/zzh_reader.py`, glyph table `scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json`). Searched
on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj školi | Narodne novine Županije Zapadnohercegovačke 20/17 of 16. 11. 2017 (item 459, pp. 726–746; Assembly, 15. 11. 2017, Broj: 01-02-1-XXVII-1158/17), Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 367, Broj: 01-02-1-XV-679/24) | **Ingested**, 11/24 applied by amend.py; 110 articles, 688 norms |
| Zakon o odgoju i obrazovanju u srednjoj školi | 20/17 (item 460, pp. 746–768), Zakon o izmjenama i dopunama 11/24 (item 368, Broj: 01-02-1-XV-680/24) | **Ingested**, 11/24 applied; 118 articles, 743 norms |
| Zakon o visokom obrazovanju | 10/09 of 6. 7. 2009 (item 309, pp. 906–931; Assembly, 6. 7. 2009) | **Ingested**, as published (no amending act found); 166 articles, 796 norms |
| Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj | 2/25 of 23. 1. 2025 | Ingested by MH-794 (its own section below) |
| Zakon o predškolskom odgoju i naobrazbi, Zakon o obrazovanju odraslih, Zakon o priznavanju inozemnih obrazovnih kvalifikacija, Zakon o prosvjetnoj inspekciji, Zakon o udžbenicima (with its 2024 amendment) | on the Ministry's media library | Outside "primary, secondary and higher education"; MH-795: the first four ingested; MH-865: the textbook law (own sections below) |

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

### ŽZH: preschool, adult education, recognition and education inspection laws (MH-795)

The laws MH-211 left out. Recipe: `scripts/corpus/zzh_education_other.py` (reader `scripts/corpus/zzh_reader.py`, glyph
table `scripts/corpus/outline_glyphs/zzh-narodne-novine-other-education.json`, transcription
`scripts/corpus/transcribed/canton-zapadnohercegovacki-zakon-o-predskolskom-odgoju-i-naobrazbi-7-98.txt`). Searched on
2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i naobrazbi | Narodne novine Županije Zapadnohercegovačke 7/98 of 16. 6. 1998 (item 59, pp. 309–316; adopted 26. 5. 1998, Broj: 01-X-112/98; in force 24. 6. 1998) | **Ingested**, as published; 53 articles, 188 norms |
| Zakon o prosvjetnoj inspekciji | 7/14 of 21. 3. 2014 (item 78, pp. 542–550; Broj: 01-02-1-XL-270/14; in force 29. 3. 2014; ends the law 6/99, čl. 41) | **Ingested**, as published; 42 articles, 205 norms |
| Zakon o obrazovanju odraslih | 17/15 of 16. 7. 2015 (item 222, pp. 370–377; Broj: 01-02-1-IX-762/15; in force 24. 7. 2015) | **Ingested**, as published; 41 articles, 206 norms |
| Zakon o priznavanju inozemnih obrazovnih kvalifikacija | 17/18 of 28. 9. 2018 (item 339, pp. 1013–1016; Broj: 01-02-XXXV-995/18; in force 6. 10. 2018; repeals the nostrification law 6/99, 6/07, 15/11, čl. 21) | **Ingested**, as published; 22 articles, 81 norms |
| Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj | 3/09; Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 366, p. 454 ff., Broj: 01-02-1-XV-678/24) | Not found by MH-795; **ingested** by MH-865 (own section below) |

**Files read** (the Ministry's media library, `https://mozkszzh.gov.ba/wp-content/uploads/…`; SHA-256 checked in the recipe):

- `2023/10/Zakon-o-predskolskom-odgoju-i-naobrazbi.pdf`
  (`ee1162b83aeb3b98d3e69bb1b80e3cf85fbec28f1399e45554469689c2cef58a`): a scan, one JPEG per page, no text layer;
  transcribed by hand;
- `2023/10/Zakon-o-prosvjetnoj-inspekciji.pdf` (`d9d5c4b7053f85657486f9ab8a9465f7ac677080cd68c4c979ca410d090409a4`),
  `2025/07/Zakon-o-obrazovanju-odraslih.pdf` (`dbcca1eb8851ce55b0a67fc20b9003ad0fd747daa92fb3bfc7cf4fcd0823dabf`; the same
  bytes as `…-1.pdf`; 2025 is the year of the upload, not of the law) and
  `2023/10/Zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija.pdf`
  (`fdb0d34c59e854a3c87ef7806214c95b691f7b5af3ef27f59fca329aa16b97f6`): the traced copies MH-211 describes, read glyph by
  glyph. In 17/15 a few whole lines are kept as text beside the traced ones, and its last page is set in one column
  (`printed_lines(one_column=…)`);
- `2025/09/Zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija.pdf` (SHA-256 `9c645e94…`): a second copy of the same
  pages of 17/18; the glyphs of the two were aligned (about 15 000) and no letter differs. Not a new law.

Checked: every word not in the corpus's vocabulary, the doubtful ones read on renderings of the page; the misprints kept are
in the acts' `meta.json` notes. The reader's change left the five acts of MH-211 and MH-217 it also reads unchanged (rebuilt).

**The textbook law.** Its base 3/09 was in none of the places MH-795 searched (the Ministry's media library and page, the
inspection administration's 'Legislativa', a web search, vladazzh.com in the Wayback Machine); found by MH-865, below.

**Amendment check.** The Ministry's page and media library list no act amending the four laws. The Pravilnik o pedagoškim
standardima predškolskog odgoja (item 209, Government session of 27. 6. 2007) cites the preschool law as 7/98 alone. The
gazette's lists need a login and were not read, so later amendments are not excluded, above all for the 1998 law.

### ŽZH: health care laws (MH-213)

Roadmap phase 5, Zapadnohercegovački kanton, health. Recipe: `scripts/corpus/zzh_health.py`; edit list
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json` (36 edits). Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti | Narodne novine Županije Zapadnohercegovačke 3/13 of 8. 2. 2013 (item 27, pp. 38–73; Assembly, 8. 2. 2013, Broj: 01-02-1-XXIV-136/13); Zakoni o izmjenama i dopuni / dopunama 21/17 (item 481, Broj: 01-02-1-XXVIII-1218/17), 23/20 (item 372, Broj: 01-02-1-XVIII-868/20), 19/22 (item 469, Broj: 01-02-1-XXX-696/22) | **Ingested**, the three amending laws applied by amend.py; 209 articles (čl. 61a inserted, čl. 202 deleted), 994 norms. It ended the application of the earlier law 7/99 (čl. 207; not ingested) |
| Zakon o ljekarničkoj djelatnosti | 6/21 of 31. 3. 2021 (item 195, pp. 370–382; Assembly, 31. 3. 2021, Broj: 01-02-1-XXII-336/21) | **Ingested**, as published (no amending law); 69 articles, 328 norms |
| Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja Zavoda za javno zdravstvo ŽZH; the four laws of the same title on the Dom zdravlja Široki Brijeg, Ljubuški, Posušje and Grude | 35/23 of 20. 10. 2023 (adopted the same day, 11th session); the Zakoni o izmjeni of the Zavod's and the Dom zdravlja Grude's laws 2/25 of 23. 1. 2025 (items 51 and 52) | **Not ingested**: the gazette text of 35/23 was not found on a free official site (MH-796, "laws on single health institutions" below) |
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

### ŽZH: laws on single health institutions, search for the gazette text (MH-796)

Searched on 2026-12-22; **nothing ingested**: the five base laws are in Narodne novine ŽZH 35/23, of which no free official
site found posts the pages that hold them.

| Act | Gazette | Text found |
|---|---|---|
| Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja Zavoda za javno zdravstvo ŽZH | 35/23 of 20. 10. 2023 | No (draft and proposal only) |
| The laws of the same title on the Dom zdravlja Široki Brijeg, Ljubuški, Posušje and Grude | 35/23 of 20. 10. 2023 | No (drafts and proposals only) |
| Zakon o izmjeni of the Zavod's law | 2/25 of 23. 1. 2025, item 51, p. 122 (Broj: 01-02-1-XX-93/25) | **Yes**, complete: čl. 1 replaces čl. 5 st. (3), '„(3) Sjedište Zavoda je ulica Fra Gabre Grubišića 18 b, Grude“'; čl. 2, in force on the eighth day after publication |
| Zakon o izmjeni of the Dom zdravlja Grude's law | 2/25 of 23. 1. 2025, item 52, from p. 122 | Enacting clause and title only; the articles are on p. 123, not found |

**Where the numbers come from.** The Zavod's amending law cites its base law as '35/23'. That all five base laws are in 35/23
and both amending laws in 2/25 is read from the public list of the gazette's contents of a commercial publisher
(paragraf.ba, 'Arhiva – Narodne novine Županije Zapadnohercegovačke'), used for the numbers only, never for text.

**Gazette pages of the two issues that are posted** (read 2026-12-22):

- 2/25, pp. 121–122: `https://mupzzh.gov.ba/wp-content/uploads/Zakon-o-izmjeni-i-dopuni-Zakona-o-policijskim-sluzbenicima-2-25.pdf`
  (169 208 bytes, SHA-256 `87404a14306997438eced033dd68a39bfcdb1ef48b10f766ad3b055b7783f852`), the Ministry of Internal
  Affairs' file of the police law's amendment (MH-215), whose last page holds items 50 to 52;
- 2/25, pp. 124 ff.: `https://mzrss-zzh.com/propisi/sektor-zdravstva/pravilnici-zzh/nn-23-01-25.pdf` (the pharmacy rulebook's
  amendment); the Ministry of Justice's file of the Zakon o udrugama (`https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-025.pdf`)
  has other pages of the issue (from p. 113) and does not mention these laws;
- 35/23, from p. 1218: `https://www.civilnazastita-zzh.gov.ba/images/PDF/pravilnici/Pravilnik_o_unutarnjem_ustrojstvu.pdf`
  (488 114 bytes, SHA-256 `622fb3a1b7886720dff476d8c81bb18ad41844c1abea35a72572bbf8916a6f66`): the rulebook of the Civil
  Protection Administration (item 779) and the end of the decision before it, not the laws.

**Searched without finding 35/23's laws:** the gazette's archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`, login); the
Ministry of Health's 'Propisi' and site search; the Zavod za javno zdravstvo ('Opći akti': its statute, a scan with no text
layer, not read; 'Drugi akti', 'Propisi', site search); Dom zdravlja Široki Brijeg (`dz-sirokibrijeg.ba`, 'Dokumenti', 'O nama',
'Uprava'), Ljubuški (`dzljubuski.com`, 'Zakoni', 'Statut', 'Pravilnici', site search), Posušje (`dzposusje.com`) and Grude
(`dzgrude.com`; its statute and 2025 amendment are scans, not read), the last two through the WordPress file lists; the
insurance institute (`zzozzh.com`), the Ministry of Justice ('Zakoni', 'Ostali akti', 'Odluke'; its 'Kronološka kazala' end
with 2020), the inspection administration (`uip-zzh.com`), the Government's 'Zakon' and 'Dokumenti' pages, the
employment service, the sites of Ljubuški and Posušje (Široki Brijeg's refused the request, 403); the Wayback Machine's file lists
of the Ministry's, the Zavod's, the Assembly's and the health centres' (Ljubuški, Posušje, Grude) sites; web search.

**Not a substitute.** The Assembly posts the drafts (`Documents/2023/3857/Nacrt …`), the proposals (`Documents/2023/5880/Prijedlog
…`) and the proposals of the amending laws (`Documents/2025/6999/…`). A proposal is not the adopted text; none was ingested.
The Federal Audit Office's 2025 report on the Dom zdravlja Grude (`vrifbih.ba`) confirms that its law was adopted and that
the 2025 amendment changed the address. To ingest the laws, the pages of 35/23 before p. 1218 and p. 123 of 2/25 are needed.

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
| Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke | 14/26 (item 520) | **Ingested from the Government's bill**, first and last page from the gazette (MH-797, MH-867, below) |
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
session (`Documents/2023/5880/Zapisnik10.pdf`) have no Unicode map in their fonts (read on a rendering in MH-867, below). Searched for the gazette text:
the Ministry's page, the Wayback Machine for mupzzh.ba / mupzzh.gov.ba, the Assembly's and Government's sites, web search.

**Layout quirks** (both acts; `zzh_gazette.py`): two columns; the paragraph and list labels hang in the margin and the content
stream draws them after their first line, so they are put back by position; dashes drawn as two hyphens; article headings
bold from 2007 on (in 12/03 in the body font); tables printed in columns (police law čl. 101, 112) written as rows. The
gazette divides no word at a line end in these issues.

**Amendment check.** See the acts' `meta.json` notes: the citations in the latest amending acts and in the Assembly's acts of
2025–2026, the Assembly's yearly reports 2020–2023 and its session agendas of 2024 – December 2026. Not checked: the gazette's
own archive (login), issues after mid-December 2026.

### ŽZH: spatial planning and construction (MH-217)

Roadmap phase 5, Zapadnohercegovački kanton, spatial planning and construction. Recipe: `scripts/corpus/zzh_spatial.py`
(reader `scripts/corpus/zzh_reader.py`, glyph table `scripts/corpus/outline_glyphs/zzh-narodne-novine-7-24.json`); edit
lists `scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-gradjenju.json` (21 edits) and
`…-zakon-o-prostornom-uredjenju.json` (8 edits). Searched on 2026-12-21. **The canton has two laws** (as HNK, MH-208):

| Act | Gazette | Status |
|---|---|---|
| Zakon o građenju | Narodne novine Županije Zapadnohercegovačke 7/24 of 22. 3. 2024 (item 266, pp. 274–298; Assembly, 14th session, 22. 3. 2024, Broj: 01-02-2-XIV-343/24), Zakon o izmjenama i dopunama 23/25 of 21. 10. 2025 (item 662, Broj: 01-02-1-XXIII-1228/25) | **Ingested**, 23/25 applied by amend.py; 100 articles (čl. 93a inserted), 726 norms |
| Zakon o prostornom uređenju | 7/24 (item 267, pp. 298–318; Broj: 01-02-1-XIV-342/24), Zakon o izmjenama i dopunama 23/25 (item 663, Broj: 01-02-1-XXIII-1229/25) | **Ingested**, 23/25 applied; 91 articles (čl. 48a inserted), 595 norms. Čl. 89 ends the earlier Zakon o prostornom uređenju 4/99, 15/01, 10/03, 18/11 (not ingested) |

**Where the texts are.** The gazette's archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`) needs a subscriber's login.
A web search (2026-12-21) led to the canton's inspection administration; the site of the Ministry of Spatial Planning,
Construction and Environmental Protection was not searched. The canton's **inspection administration** (Uprava za inspekcijske poslove Županije Zapadnohercegovačke,
`https://uip-zzh.com`, page 'Legislativa' `/legistativa`, its sector pages `/zakoni-detaljno?id=N`) posts the laws its
inspectors apply: under id=3 (construction, spatial planning, mining, forestry, water) 'Zakon o građenju („Narodne novine
Županije Zapadnohercegovačke“, broj: 7/24 i 23/25)' and 'Zakon o prostornom uređenju (… 7/24 i 23/25)', each number a
link to a PDF.

**Files read** (SHA-256 checked in the recipe; read 2026-12-21):

- `https://uip-zzh.com/files/zakoni/202410/7-24.pdf` (21 499 087 bytes, 25 pages, SHA-256
  `d3ce41cc6542da4763bc5d8135f46397c92c1b8e0b439b18bef16b463457adce`): pages 274–298 of 7/24 (masthead 'STRANICA 274 - BROJ 7
  … PETAK 22. OŽUJKA 2024.'): the end of the issue's table of contents, the Zakon o građenju (item 266) and, on page 298, the
  start of item 267;
- `https://uip-zzh.com/files/zakoni/202410/7-24a.pdf` (18 429 874 bytes, 21 pages,
  `b8814fd9274a80b6acd31e7e32a20f69f4a65614fd4d464836f0a62158588054`): pages 298–318 of 7/24, the Zakon o prostornom uređenju
  (item 267) to its signature;
- `https://uip-zzh.com/Datoteke/Legislativa/3_20251117_1332_izmjene-i-dopune-zakona-o-gradjenju.pdf` (177 263 bytes, 3 pages,
  `84935f32dfcad14263b5ddaf3ab2627f5b500c778d87a3f98b5665151ab69598`) and
  `…/3_20251117_1330_izmjene-i-dopune-zakona-o-prostornom-uredjenju-23-25.pdf` (177 974 bytes, 3 pages,
  `2a64fc5b8d6c2663e038937cad208209781461292b8b9bf2d1530f33daf1229b`): the same pages 1966 ff. of 23/25 ('STRANICA 1966 -
  BROJ 23 UTORAK 21. LISTOPADA 2025.'), items 662 and 663 and the start of item 664 (Zakon o izmjenama i dopunama Zakona o
  radu), a text layer with ToUnicode (pdf_text.py).

**The 7/24 files** are 'Microsoft: Print To PDF' copies (title 'Pregledaj.ashx', 4. 10. 2024) of scanned gazette pages traced
to filled paths, the same trace as the education laws of MH-211: no text layer, no font, every glyph one path. 201 of the 222
shapes of each file are in the MH-211 table; the others are the masthead's letters (left out) and 14 the body uses (bold 'Đ',
'²', '³', 'W', 'w', 'q', the item numbers' bold '2' and '7', the larger bold 'ZAKON' of item 267, and a stray mark inside
'osigu¬ravaju'), labelled from crops of the lines that hold them. Both quotation styles occur ('„…“' and '“…”'): the closing
'”' and the opening '„' are one shape, so the recipe reads a '„' after a character other than a space or '(' as '”'. Checked:
every word not in the corpus's vocabulary and every word pair the corpus joins or word it splits (ad hoc scripts; results read
on renderings of the page): kept as printed 'uvijeti', 'kulturno-povjesne', 'sadržavat i', 'arhitektonskourbanističkog',
'urbanističko - tehničkim', 'prostorno - informacijskog', 'iskorištenosti,definirani', 'za Županija', 'uvijete'; read over
(FIXES) the heading of the Zakon o prostornom uređenju čl. 24 dividing 'j' / 'edinicu' at a line end without a hyphen, the
stray mark, a citation of points wrapped to a new line (Zakon o građenju čl. 44 st. (1) item l)) and a dash item wrapped from
item o) (Zakon o prostornom uređenju čl. 7 st. (2)). Line-end hyphens join compounds only (six in the Zakon o građenju, three
in the Zakon o prostornom uređenju; listed in each act's notes).

**The 23/25 files.** Two columns of Times New Roman with ToUnicode; list labels drawn after their item's first line (put back
by `zzh_health.relabel`, 20 labels in the new čl. 47 of the Zakon o građenju); the running header of each page dropped. The
new čl. 93a prints '81.,82.,83.,84. i 85.ovog' (read on the page: no gaps).

**Amendment check.** 23/25 cites each base law as '7/24' alone. The Assembly's session invitations and press releases
('Poziv na sjednice', 'Priopćenja'; `Opsirnije.aspx?id=N`) from the 18th session (2. 12. 2024) to the invitation to the 3rd
session of the new term (16. 12. 2026) were read as text: the 23rd session (21. 10. 2025) adopted both amending laws in the
short procedure (its press release names the articles changed, as applied here); no session after it has a law on
construction or spatial planning on its agenda (the 25th session, 9. 4. 2026, adopted a decision on the commission for
expert opinions under the Zakon o prostornom uređenju and heard a draft Zakon o zaštiti prirode). The gazette's own lists
need a login and were not read.

### ŽZH: vocational education law (MH-794)

Recipe: `scripts/corpus/zzh_vocational.py` (page reader `scripts/corpus/zzh_gazette.py`). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj | Narodne novine Županije Zapadnohercegovačke 2/25 of 23. 1. 2025 (item 47; Assembly, 20th session, 23. 1. 2025, Broj: 01-02-1-XX-89/25) | **Ingested**, as published; 58 articles, 331 norms. In force 31. 1. 2025, applied from the school year 2025/2026; čl. 57 ends the earlier law 22/13 (not ingested) |

**File read** (SHA-256 checked in the recipe): `https://mozkszzh.gov.ba/wp-content/uploads/2025/05/Zakon-o-srednjem-strukovnoj-obrazovanju-i-obuci-u-ZZH.pdf`
(257 239 bytes, 14 pages, `9645c1e032ba65ffdce89880b9e52befe2764fee5ab4d8a3e60943eed619ca4c`): pages 100–113 of 2/25 ('STRANICA 100 -
BROJ 2 ČETVRTAK 23. SIJEČNJA 2025.'), a text layer: the end of the budget law, this law, the start of the Zakon o udrugama. The issue
indents a paragraph's number, so a '(2)' at the column's edge is a wrapped citation (`zzh_gazette.build` reads the opposite; the
recipe has its own assembly). The library also holds the draft of 2024 and the repealed law 22/13 (a traced scan), neither used.

**Amendment check.** No amending law in the Ministry's media library (searches 'strukov', 'zakon', 'izmjen', 'obuci') nor in the
Assembly's session invitations and press releases from January 2025 to the invitation to the session of 23. 12. 2026
(`Opsirnije.aspx?id=N`; ids 7001 and 8087 returned no text). The gazette's own lists need a login and were not read.

### ŽZH: textbook law (MH-865)

Recipe: `scripts/corpus/zzh_textbooks.py` (transcription
`scripts/corpus/transcribed/canton-zapadnohercegovacki-zakon-o-udzbenicima-3-09.txt`). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj | Narodne novine Županije Zapadnohercegovačke 3/09 of 3. 3. 2009 (item 57, pp. 78–82; adopted 27. 2. 2009, Broj: 01-XXII-118/09); Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 366, Broj: 01-02-1-XV-678/24; in force 5. 6. 2024) | **Ingested**, 3/09 with 11/24 applied; 33 articles, 139 norms |

**Files read** (SHA-256 checked in the recipe):

- 3/09: the Government's bill of the amending law, posted by the Assembly with the call to its 15th session
  (`https://www.skupstina-zzh.ba/Opsirnije.aspx?id=6948`, file under `Documents/2024/6948/`; 1 627 755 bytes, 23 pages,
  `c0770c6e0e676b452ce665098c208f3e882175d448be6f3829b678388185b319`; the Wayback Machine has it too): PDF pages 9–13 are the
  gazette pages 78–82, a scan without a text layer, transcribed by hand. The bill itself was not used for the text;
- page 78 again: the Ministry of Justice's file of the local self-government law,
  `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-011.pdf`
  (`e7e182db54fb5b6d841029ccf73c7b24d734f74343be04ccedb708107501235d`), whose last page of 3/09 is page 78 with an OCR layer:
  the recipe compares it with the transcription, letter for letter;
- 11/24: `https://mozkszzh.gov.ba/wp-content/uploads/2024/08/Zakon-o-izmjenama-i-dopunama-zakona-o-udzbenicima.pdf`
  (`8f4f3e7d62ebba5fdc7aa6d83944325c5616f0ea8dd7ae1418ab658a39d5cd67`), a text layer.

Pages 79–82 have no second copy to compare with: they were read once, by column, on enlarged renderings.

**Also useful.** A bill's annex often holds the gazette pages of the law it amends: look at the Assembly's session files
(`skupstina-zzh.ba/Documents/<year>/<id>/`) for other base texts. The Ministry of Justice posts the gazette's yearly
chronological indexes 1996–2020 (`https://www.mpiuzzh.gov.ba/Kronoloska_kazala.aspx`), open without a login: the one for
2009 (`Dokumenti/ZPP/15022023-kazalo2009-1.pdf`) gives this law at page 78 of 3/09, the next act at page 82.

**Amendment check.** 11/24 cites the law as 3/09 alone; a bill of 2019 to amend it (`Documents/2019/560/`) is not cited there.
The Ministry's media library lists no later act. The indexes of 2010–2020 were not read for it, and the gazette's own lists
after 2020 need a login.

### ŽZH: police salaries law (MH-797)

Recipe: `scripts/corpus/zzh_police_salaries.py` (act `zakon-o-placama-i-naknadama-policijskih-sluzbenika-zupanije-zapadnohercegovacke`). Searched on 2026-12-22.

**What the text is.** The Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke was adopted at the
Assembly's 26th session on 10. 6. 2026 and published the same day in Narodne novine ŽZH 14/26 (item 520, from p. 846). The gazette
text was found only for the law's first page (čl. 1, čl. 2 st. (1) to the middle of item i)). The corpus has the
**Government's bill**; the Assembly adopted it with three amendments of the HDZ BiH club, whose words are not posted.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/prijedlog-zakona-place-policijski-sluzbenici-2026.pdf` (Ministry of Finance; 11 pages, text layer) | `ccf55e5b5b60aa0f01e980c7a51246a264e467812bf1bbfa90d6969f3979b86e` | the text (bill of 20. 5. 2026) |
| `https://www.skupstina-zzh.ba/Documents/2026/7070/Prijedlog%20Zakona%20o%20placama%20i%20naknadama%20policijskih%20sluzbenika%20ZZH.pdf` (22-page scan) | `3a7052d035c6d26b7b9bc986317732fdb231a02b36dd3942507578d5c341fc3f` | the same bill as sent to the Assembly, pp. 3–13, read beside the text: no difference |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf` (canton's Uprava za inspekcijske poslove, 'Legislativa'; 14/26 pp. 831–846) | `ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1` | the gazette's date and item number, čl. 1–2 word for word; item 519, the companion law |
| `https://www.skupstina-zzh.ba/Opsirnije.aspx?id=7077` (press release of the 26th session, 12. 6. 2026) | | the vote and the amendments |

**Day of application: 1. 6. 2026, found in MH-867 (below).** What MH-797 knew: the bill's čl. 35 says 12. 12. 2026, or earlier 'sukladno pisanom sporazumu ugovornih
strana'. The companion law's bill (`…/2026/05/prijedlog-zakona-place-korisnici-proracuna-zzh-2026.pdf`, čl. 57) had the same exception
for schools; the law as published (item 519) has no such article, 60 articles for the bill's 61, and applies from 1. 6. 2026.

**27/23 (amendment of the police officials law): the gazette pages were not found again.** Its text stays the Government's bill
(MH-215, above). A commercial database's free contents list (paragraf.ba; a lead, not a text source) names the act in 27/2023 of
8. 8. 2023, the day of the Assembly's session.

**Searched without result** for the rest of 14/26 and for 27/23: the Ministry of Internal Affairs ('Zakoni i propisi' and the media
library), the Ministry of Finance (media library), the inspection administration's four legislation lists, the Assembly's pages (ids 7060 to
7130 and 8050 to 8125: no minutes of the 26th session, no amendments), the Wayback Machine for the gazette application (redirects only), web
search. The gazette's archive needs a login; none was tried. A budget execution bill of December 2026 (`Documents/2026/8089/`) says nothing on police pay.

**Amendment check.** No amending law in the Assembly's posts after 10. 6. 2026 (the last is the call to the 3rd session, 16. 12. 2026).

### ŽZH: police salaries law, the last gazette page; 27/23 searched again (MH-867)

Recipe: `scripts/corpus/zzh_police_salaries.py` (`adopt`). Searched on 2026-12-22.

**Found: p. 852 of 14/26, the law's last page.** It is the first page of the file in which the inspection administration posts the
law printed after it, the Zakon o arhivskoj djelatnosti (item 521): `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1031_zakon-o-arhivskoj-djelatnosti-14-26.pdf`
(10 pages, 852–861, text layer, SHA-256 `db6f2b8d8c3d904c18038a23f21b97025e804304cbf7ca5ccf7bb5a860df10f4`). It prints the last line of čl. 36, čl.
37 ('Ovaj Zakon stupa na snagu osmoga dana od dana objave …, a primjenjivati će se od 1. lipnja 2026.godine.') and the signature (Broj:
01-02-1-XXVI-670/26). So the law applies from 1. 6. 2026 and has 37 articles for the bill's 38; the bill's čl. 35 (application from 12. 12.
2026) is not in it. The administration posts single acts cut by page, so the pages before and after an act carry the end or start of its
neighbours: look at the neighbours when an act itself is not posted.

**Not found: pp. 847–851 of 14/26** (čl. 2 st. (1) item i) to čl. 36), all of them inside this law, so no neighbour's file has them; and **27/23**.

**27/23: what the minutes say.** `https://www.skupstina-zzh.ba/Documents/2023/5880/Zapisnik10.pdf` (extract from the minutes of the 10th session, 8. 8. 2023;
13 pages, Type 3 fonts without a Unicode map) was rendered and pp. 1–7 read. Item 3 (p. 7): the bill adopted with 20 votes for, none
against; no amendment put or voted on; the changes described as in the bill (appeals to the police board, 30 days, a term of four years);
the Office for Legislation's technical remarks 'su usvojene' and the members had the corrected version before them, not said whether the
posted scan is that version. The text in `corpus/` stays the bill's.

**Searched without result:**

- Assembly: the minutes list (`Default.aspx?id=4`; the latest is the 21st session, posted 23. 7. 2025: none of the 26th), the recordings list
  (`?id=5`; the latest is the 20th session; the one of the 10th session, `Opsirnije.aspx?id=3873`, not listened to), the reports list (`?id=35`; none for 2026),
  the press release of the 26th session again (three amendments, no words). The gazette application redirects to a login; none tried.
- Ministry of Internal Affairs: the page 'Zakoni i propisi' (the police law's issues to 2/25 without 27/23; no pay law) and the media library
  (search 'zakon'; other searches got no answer from the server).
- Ministry of Finance (`mfzzh.gov.ba`; the former `ministarstvo-financija-zzh.gov.ba` redirects): the media library has the drafts and
  the bills of both pay laws, no gazette text.
- Inspection administration: the sector lists (`/zakoni-detaljno?id=1` to `10`; 1, 3, 5 and 6 have content): no file of 27/23, none of the pay law.
  Of 14/26 also the budget execution amendments (pp. 830–831); the decrees of 16/26 and 17/26 posted there rest on the companion law
  and leave police officers out or say nothing on this law's articles.
- Wayback Machine (CDX lists): `uip-zzh.com`, `mupzzh.gov.ba`; of `skupstina-zzh.ba` and `ministarstvo-financija-zzh.gov.ba` only the first
  2 000 captures since August 2023; `vladazzh.gov.ba` gave no answer (503). No gazette page.
- Web search (six searches): press reports only. Two of 18. 6. 2026 (hercegovina.info, vrisak.info) retell the law as in the bill (coefficients, 35% and 45%, severance of
  5 and 10 salaries); leads, not a source, and they name no change. A union's or school's copy was not found.
- paragraf.ba's free contents list (a lead) names the acts of 27/2023: apart from this law only decisions, conclusions and appointments of the Assembly,
  local councils and a judgment (U-17/22), none found posted with its gazette pages.

### ŽZH: Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

It has, and **its text was not found**. Searched on 2026-12-23.

- **Citation:** 'Zakona o ustanovama („Narodne novine Županije Zapadnohercegovačke", broj: 7/98, 21/12 i 2/21)', in an act of the J.U. Zavod za odgoj i obrazovanje printed in Narodne novine
  HBŽ of 2022 (issue 3, PDF p. 61; `canton-10.md`, MH-1190). '7/98 i 21/12' stands in HBŽ 4/18 and 6/19. The Assembly adopted the second amendment on 12. 2. 2021; the Government's report for 2022
  (`skupstina-zzh.ba/Documents/2023/3871/`, p. 119) cites it as '22/21', against the date.
- **What the reports say of it** (not the law's text): the public attorney's office had asked for a change of čl. 54, the founder's liability, and after the amendment the decree on the JU Ceste (26/21) limits
  that liability to 2 000 KM. The Government's report for 2025 (`…/Documents/2026/7070/`, p. 70) says that further amendments were planned and not made. 2026 was not checked.
- **Where it may be read:** the gazette archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`). It redirects to `/Login.aspx`, whose text says that others than subscribers may enter as guests, with no user name or password, by
  the button 'Gost', and see all issues but those of the last 365 days. Not used: `corpus/SOURCES.md` excludes 'anything behind a login', and whether a guest's entry is one is the owner's decision. How far back the
  archive goes is not known.
- **Searched without finding it:** the media library of the Ministry of Education (`mozkszzh.gov.ba`, where the preschool law of 7/98 is; search 'ustanov'), pages of `vladazzh.gov.ba`, public documents of the Assembly, web
  searches. `uip-zzh.com` answered every request with 429, so its 'Legislativa' was not read; `zavod-zzoo.com` answered 403 and was left alone.

### ŽZH: police salaries law and 27/23, third search (MH-946)

Searched on 2026-12-24. **Not found: pp. 847–851 of 14/26, the words of the three amendments, and 27/23.** The texts in `corpus/` stay as they were, and
so does the bar on certifying BIH-0909, 0910 and 0911. Read or listed:

- Assembly: the minutes list (`Default.aspx?id=4`; the latest is still the 21st session: none of the 26th), the recordings list (`?id=5`; the latest is the 20th
  session), the reports list (`?id=35`; the latest is for 2025, posted 28. 3. 2026), the posts with ids 7060–7140 and 8050–8180. The papers of the 3rd session of the new term
  (`Documents/2026/8089/`) have the minutes of its 1st and 2nd sessions (`Zapisnik1.pdf`, `Zapisnik2.pdf`), which do not mention the 26th session's minutes or
  the police laws; the press release of 23. 12. 2026 (`Opsirnije.aspx?id=8092`) says only those two sets of minutes were adopted. So the
  26th session's minutes may never be posted: it was the last regular session of the old term.
- Press release of the 26th session (`Opsirnije.aspx?id=7077`) again: it calls the four amendments of the same club to the companion law (item 519) 'tehničke prirode'; of the
  three to the police pay law it says only that the Government accepted them and the Assembly adopted them unanimously.
- Ministry of Internal Affairs: 'Zakoni i propisi' (the police law's issues to 2/25 without 27/23; no pay law); the media library through its
  WordPress API, the 400 newest files and the searches 'policij', 'zakon', 'narodne', 'novine', 'sluzben', 'place', '14-26', '27-23' (this time all answered). `IMG_20260611_0004.pdf`,
  scanned the day after the session, is a procurement decision.
- Ministry of Finance: the 100 newest files and the same searches: the drafts and bills only.
- Inspection administration: **every list page answered 503 (server maintenance)**, so 'Legislativa' could not be compared with MH-867's reading; files
  open by their direct address. This is the one place to look at again.
- Government (`vladazzh.gov.ba/Zakon.aspx`): the law on the Government only.
- Wayback Machine (CDX, captures since June 2026): the Assembly, the Ministry of Internal Affairs and the Government, no gazette page; `uip-zzh.com` gave no answer (503).
- Web search (three searches): press reports only (jabuka.tv and radioljubuski.ba of 10. 6. 2026 name no amendment). paragraf.ba's free contents list names both acts; no text.

The gazette's archive needs a login; none was tried. **What is left**: a copy requested from the Assembly's expert service (it edits the gazette) or bought by
subscription, the owner's decision; or the inspection administration's list when it is back. A further search of the same places is
not worth an issue of its own: maintenance rounds take it up (`corpus/MAINTENANCE.md`).

**Met on the way**: on 23. 12. 2026 the Assembly adopted an amendment of the 2026 budget execution law; its bill (`Documents/2026/8089/`) deletes
čl. 50, on borrowing. Not in `corpus/`: MH-1243, which also looks at the inspection administration's list again.

### ŽZH: civil service laws and budget users' pay law (MH-869)

Recipe: `scripts/corpus/zzh_civil_service.py` (three acts: `zakon-o-drzavnim-sluzbenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `zakon-o-placama-i-naknadama-korisnika-proracuna-zupanije-zapadnohercegovacke`). Searched on 2026-12-22. All three acts of
the issue were found on free official sites.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-drzavni-sluzbenici-zzh-2008.pdf` (Ministry of Finance; text layer) | `202350d43d14626992eb258b82284fd5297dca6e21d7b18171c1d7cf1ea51f0b` | civil servants law, the clean text of 2008, set to the gazette's words where it differs |
| `https://uip-zzh.com/files/zakoni/dodatni/16-08-x.pdf` (inspection administration; gazette pages 602–615 of 16/08, a scan with recognised text) | `3dc8e59cb3d9bfd60a75fb204235c9f817673e43846b8522cfb04bd208c3acf2` | the gazette text of 16/08, compared word by word (`--compare`) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-002.pdf` (Ministry of Justice and Administration; scan: 16/08 and 8/13) | `e9f6b89fe865ea67945484327d94938d9bba9b065e0b543227766ba66ae080bb` | second gazette copy of 16/08; 8/13 whole, with p. 219 |
| `https://uip-zzh.com/files/zakoni/dodatni/7-09.pdf` | `69f4d6e44e0f1e2bbd7bb03549e0d3a77644a4232dce590cf271cdc1b2fb47cf` | amending law 7/09 |
| `https://uip-zzh.com/files/zakoni/56/8-12-01.pdf` | `25713d11a4852df913f0b3aaa5a142a6d0602c21e94f4b8178e04feea29f64b9` | amending law 8/12 |
| `https://uip-zzh.com/files/zakoni/76/8-13.pdf` | `f36167418ae8214553ac7f7171ba0a184a4daed6ae039987a94f54a7fe3832ee` | not used: lacks p. 219 (čl. 7 to 12 of 8/13) |
| `https://uip-zzh.com/files/zakoni/23/6-21b.pdf` | `ef6fd79fb5301d24d946b9d1572a12acb879d11efdedb2e260384b45c4ff8858` | employees law, official consolidated text (6/21 pp. 657–667, text layer) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon066_6_21.pdf` (scan) | `e16005bc1bde65ed4f9c3726a191ff4b60a2027ac5d94754b085ecf6227abc6f` | the decision and masthead of 6/21, p. 656 |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-003.pdf` (scan) | `7580f9ac0c77b358cf63a57eb8d6bf8f291e3d46fcb3386fe94e3bb47cc89487` | the employees law 16/08 and its amending laws, read beside the consolidated text |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf` | `ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1` | budget users' pay law (14/26 pp. 831–846, text layer) |

**Amendment check.** The inspection administration's list (`https://uip-zzh.com/zakoni-detaljno?id=6`) gives the civil servants law with 16/08, 7/09,
8/12 and 8/13 and the employees law with 6/21; the pay law of 10. 6. 2026 cites the same issues (čl. 57 st. (1) f) and h)). A page
of mzrss-zzh.com prints '17/09' for 7/09, a slip. The Assembly's posts after 10. 6. 2026 show no amending law (MH-797, above). The
gazette's own lists need a login and were not read.

**Not ingested, met on the way** (named by the pay law, čl. 57; the first, the officials' rights and
the inspections law were looked for in MH-948, below): Zakon o organizaciji tijela uprave (9/06, 6/20; ingested), Zakon o pravima
izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika (8/07, 18/11, 5/17, 26/22), Zakon o pravobraniteljstvu (13/07, 17/11,
21/17, 20/19; ingested in MH-994), Zakon o županijskom Zavodu za pravnu pomoć (5/08, 4/09, 20/13, 10/17, 26/24; ingested in MH-994), Zakon o inspekcijama (4/09, 12/25; ingested, MH-992), Zakon o
zaštiti i spašavanju (23/20; not found in MH-994, below); and the budget execution law, whose amendment (14/26 p. 831) sets the base of the salary. The officials' rights
law and the budget execution law are ingested since (MH-993, below).

## ŽZH: law on the organisation of administration bodies (MH-948)

Recipe: `scripts/corpus/zzh_administration.py` (`zakon-o-organizaciji-tijela-uprave-u-zupaniji-zapadnohercegovackoj`). Searched on 2026-12-22 for the four laws the pay law 14/26 refers to:
all four are on free official sites. The first is ingested; the other three are filed, with the files below.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/files/zakoni/dodatni/9-06.pdf` | `663fde4cbdee231566e90f1daa7c0a996ae1bae4698c45efad8fd368e865f0a4` | 9/06, retyped (inspection administration): the base text |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-001.pdf` | `9173be0f4116b2d998a0f2fad2ca4591a43789bb31707e7d6c73c84565a7e8b8` | 9/06 and 6/20, scan with recognised text (Ministry of Justice and Administration): words and the paragraphs' indents |
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-organizacija-tijela-uprave-zzh-2006.pdf` | `546a1855925b0adb379163d5634e00904f2fc28848f040cdd7558fecc7463426` | 9/06, scan with recognised text (Ministry of Finance): third witness of the words |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260513_1456_zakon-o-organizaciji-6-20.pdf` | `64b4c6004fdc28fb0807f965506104a29ebb6e6471a175633824a9e5e91f5a41` | 6/20, gazette pages 218–220 with a text layer: the amending law |

**Amendment check.** The inspection administration's list (`https://uip-zzh.com/zakoni-detaljno?id=6`) and the Ministry of Justice and
Administration's (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) give the law with 9/06 and 6/20, as 14/26 čl. 57 st. (1) b) does. The gazette's
own lists need a login and were not read. The page images of the scans were not rendered (their JBIG2 masks use symbol
dictionaries, which `jbig2.py` does not read): the words rest on three text layers.

**Found, not ingested then** (all ingested since, below: the inspections law, MH-992; rights and budget execution, MH-993; gazette numbers as in both lists and in 14/26 čl. 57; none of the texts was read for norms):

| Act | File | SHA-256 |
|---|---|---|
| Zakon o inspekcijama Županije Zapadnohercegovačke (4/09), 26 pages, text layer | `https://uip-zzh.com/files/zakoni/23/4-09a.pdf` | `b98899bdb1f05730a6355b66086e9462075baa17c723f2d77153c1f7b2c82934` |
| its amending law 12/25, 10 pages, text layer | `https://uip-zzh.com/files/zakoni/2025/12-25.pdf` | `90bd9cfeff495571ca00bf1e62c9a341782f5a105e1b6a3ab1ec59a0f649a63d` |
| both issues, 36 pages | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-inspekcija-4-09-12-25.pdf` | `5de12b121529f338b24ce8ecd016996548fa63d2d9114a211d10eb81dff95ee8` |
| Zakon o pravima izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika (8/07, 18/11, 5/17, 26/22), 9 pages, recognised scan | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-007-1.pdf` | `c57bcc25e4dc0c839bfc33903f448cd001fe75a32e0bd26b556243a6f13460d7` |
| Zakon o izvršavanju proračuna ŽZH za 2026. godinu (28/25), 12 pages | `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1045_zakon-o-izvrsenju-proracuna-26-28-25.pdf` | `ad98fb82e58d61f5f3769e63666b9331b25cdb462e5b408c242974bbafaeac0f` |
| its amending law 14/26, 2 pages | `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1046_zakon-o-izvrsenju-proracuna-26-14-26.pdf` | `2e8187f86be0cdac30030c98db4701fb6810979062d79104dac6fcf6d0158293` |

## ŽZH: laws on the attorney's office and the legal aid institute (MH-994)

Recipe: `scripts/corpus/zzh_attorney_legal_aid.py` (`zakon-o-pravobraniteljstvu-u-zupaniji-zapadnohercegovackoj`,
`zakon-o-zupanijskom-zavodu-za-pravnu-pomoc`). Searched on 2026-12-23.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-008.pdf` | `eb611e6a8e6ea623aae2e041177102d41cbf6dd48bf0ab76f434b599b9780ab4` | attorney's office: 13/07, 17/11, 21/17, 20/19, 13 gazette pages, scan with recognised text (Ministry of Justice and Administration) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-009-1.pdf` | `2f424314887cf820a8f3d5ca3663960ff4353867a5ffd6783ffc7a1e2d246b24` | legal aid institute: 5/08, 4/09, 20/13, 10/17, 26/24, 11 gazette pages with a text layer (same Ministry) |

**Amendment check.** The Ministry's list (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) and 14/26 čl. 57 st. (1) d) and e) give the same issues for both
laws, and the mastheads in the files confirm them. The Assembly's agendas and press releases from December 2024 to December 2026
(skupstina-zzh.ba, ids 6985–8091; 7019, 7023 and 7077 gave no answer) name no later amending law of either. The gazette's own
lists need a login and were not read.

**Not found: Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća (23/20).** (Searched again in MH-1041, below.) No official free copy was found on
2026-12-23: it is not on the Ministry of Justice and Administration's list, nor on the inspection administration's lists
(`https://uip-zzh.com/zakoni-detaljno?id=1` to `8`), nor in the Assembly's public session lists (they begin on 20. 5. 2024), nor by three web searches.
The site of the canton's civil protection administration (`civilnazastita-zzh.gov.ba`), the likely place, answers automated requests with 403
and was not read. The Assembly's protection and rescue programme 2022–2028 cites the law as 23/20, as does 14/26 čl. 57 st. (1) i).

## ŽZH: constitution, appointments law and two rulebooks (MH-1066)

Recipe: `scripts/corpus/attorney_appointments.py`. Searched on 2026-12-23. All four are on the site of the canton's Ministry of Justice and
Administration (lists `https://www.mpiuzzh.gov.ba/Zakoni.aspx` and the page of rulebooks).

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-006.pdf` | `c221c7f2625dfd49aa743c2de54b955fc06cbce36501944640bad770f5620c5c` | appointments law: 21/12 (item 404, pp. 502–506) and 17/20 (item 274, p. 435), recognised scan |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/14022023-pravilnik013_18_12.pdf` | `70ad2129c6e74b5f957d52ec6bd7fae0895e2ede2f105b6a54c96af711742500` | rulebook on incompatible work: 18/12 (item 370, p. 432), recognised scan |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/pravilnik-prav-pomoc14-08-1-25.pdf` | `2b2a81be1a260823310cc20d7a7f5a55c54af2f44d0eed701df2d980a85bac52` | rulebook on legal aid: 14/08 (item 530, pp. 526–527) and 1/25 (item 31, pp. 20–21), recognised scan |
| `https://www.mpiuzzh.gov.ba/detaljno.aspx?id=11624` | text from the first chapter title to the last signature: `9076d26e76af7303577ea48b089ed0e3464540941914f169336628a25473e202` | constitution of 1996 and, after it, Amendments I to LII |
| `https://www.skupstina-zzh.ba/Default.aspx?id=6` | – | the same on the Assembly's page ('Neslužbeni tekst Ustava s usvojenim Amandmanima'); word for word the same, spacing apart |
| the English text of the Office of the High Representative | `11ecb90c…` | not a source; the order in which the amendments apply was compared with it |

**What is not official or not found.** No consolidated text of any of the four was found, official or not. The constitution was read on two official
pages, not in the gazette: no page of 1/96, 2/99, 14/00, 17/00, 1/03, 10/04 or 17/11 with it was found free. The pages of the scans were
rendered and read. The rulebook 14/08 prints no čl. 3.

**Amendment check.** The Ministry's lists give the issues above and no others; neither page of the constitution has an amendment after LII, and 17/20
(2020) cites it as '1/96, 2/99, 14/00, 17/00, 1/03, 10/04 i 17/11'. The gazette's own lists need a login and were not read.

## ŽZH: inspections law (MH-992)

Recipe: `scripts/corpus/zzh_inspections.py` (`zakon-o-inspekcijama-zupanije-zapadnohercegovacke`). Files as found in MH-948; SHA-256 unchanged on 2026-12-23.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/files/zakoni/23/4-09a.pdf` | `b98899bdb1f05730a6355b66086e9462075baa17c723f2d77153c1f7b2c82934` | 4/09, text layer (inspection administration): the base text |
| `https://uip-zzh.com/files/zakoni/2025/12-25.pdf` | `90bd9cfeff495571ca00bf1e62c9a341782f5a105e1b6a3ab1ec59a0f649a63d` | 12/25, gazette pages with a text layer: the amending law |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-inspekcija-4-09-12-25.pdf` | `5de12b121529f338b24ce8ecd016996548fa63d2d9114a211d10eb81dff95ee8` | both issues, scan with recognised text (Ministry of Justice and Administration): second witness of the words of 4/09 |

**Amendment check.** Both offices' lists give the law with 4/09 and 12/25, as 14/26 čl. 57 st. (1) g) of 10. 6. 2026 does. The gazette's own
lists need a login and were not read. The page images were not rendered: the words of 4/09 rest on two text layers. The fine of 2.000,00 KM
in čl. 179 is illegible in the scan's recognised text and rests on the inspection administration's copy alone.

## ŽZH: elected officials' rights and 2026 budget execution laws (MH-993)

Recipe: `scripts/corpus/zzh_officials_budget.py` (`zakon-o-pravima-izabranih-duznosnika-nositelja-izvrsnih-funkcija-i-savjetnika-u-zupaniji-zapadnohercegovackoj`, `zakon-o-izvrsavanju-proracuna-zupanije-zapadnohercegovacke-za-2026-godinu`). Read on 2026-12-23; neither act has an official consolidated text.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-007-1.pdf` | `c57bcc25e4dc0c839bfc33903f448cd001fe75a32e0bd26b556243a6f13460d7` | rights law: 8/07 pp. 214–217, 18/11 pp. 430–431, 5/17 p. 139, 26/22 pp. 1228–1229 (recognised scan, Ministry of Justice and Administration) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1045_zakon-o-izvrsenju-proracuna-26-28-25.pdf` | `ad98fb82e58d61f5f3769e63666b9331b25cdb462e5b408c242974bbafaeac0f` | budget execution law: 28/25 pp. 2182–2193 (text layer, inspection administration) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1046_zakon-o-izvrsenju-proracuna-26-14-26.pdf` | `2e8187f86be0cdac30030c98db4701fb6810979062d79104dac6fcf6d0158293` | its amending law: 14/26 pp. 830–831 (text layer) |

**Amendment check.** The Ministry of Justice and Administration's list (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) gives the rights law with
8/07, 18/11, 5/17 and 26/22, the issues 14/26 čl. 57 st. (1) c) cites; the inspection administration's list
(`https://uip-zzh.com/zakoni-detaljno?id=6`) gives the budget execution law with 28/25 and 14/26 only. The gazette's own lists need a
login and were not read.

**Reading a JBIG2 scan `jbig2.py` cannot decode** (symbol dictionaries): the pages were rendered with Chromium's own PDF viewer over the
DevTools protocol (new headless mode, `file.pdf#page=N&zoom=250&toolbar=0&navpanes=0`, a screenshot after about 5 s; a
virtual-time screenshot stays blank). Pages 1 to 6 and 8 of the rights law were read so; page 7 (5/17) did not open and rests on the text layer.

**Met on the way**: the canton's Zakon o proračunima (30/20, 41/23, 12/25, 8/26), which the budget execution law refers to in ten
places; ingested by MH-1038 (next section).

## ŽZH: budget law (MH-1038)

Recipe: `scripts/corpus/zzh_budgets.py` (`zakon-o-proracunima-u-zupaniji-zapadnohercegovackoj`), notes in `zzh_budgets_notes.py`. Read on 2026-12-23; the act has no official consolidated text. All four files are gazette pages with a text layer, posted by the inspection administration.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-30-20.pdf` | `27b10b76c9a77e35d6d8efe4f7117e1940cce00702b4046e662401f20072e480` | 30/20 pp. 808–823 (item 561) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-41-23.pdf` | `31c2ebfb2ee1dfc614299dc2688c8a48b8bcb683c5940082e5dafed14f5e8a54` | 41/23 pp. 1407–1414 (item 900) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-12-25.pdf` | `f25fadcd4ada074f17b1f7e77591d43c589b42690baa85d57d8af13fc463fc5e` | 12/25 p. 694 (item 448) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1422_zakon-o-proracunima-8-26.pdf` | `fc4c900205db43e0a0e09dafa3fea90ac7a42c1c31df35fee11286b187c7277a` | 8/26 pp. 562–563 (item 396) |

**Amendment check.** `https://uip-zzh.com/zakoni-detaljno?id=6` gives 30/20, 41/23, 12/25 and 8/26; the amending law of the 2026 budget
execution law (14/26, June 2026) cites the same four. The Ministry of Justice and Administration's list does not have the law; the
Ministry of Finance's site has only an undated archival text and the 2009 amendment of the earlier law. The Assembly's pages
(`skupstina-zzh.ba/Opsirnije.aspx?id=N`, ids 7060–7099 and 8080–8109) showed no later amendment; about nine of them did not open. The
gazette's own lists need a login and were not read.

## ŽZH: protection and rescue law 23/20, second search (MH-1041)

Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća (Narodne novine ŽZH 23/20 of 18. 9. 2020, item 371;
Assembly, 18th session, 18. 9. 2020, Broj: 01-02-1-XVIII-867/20). Searched on 2026-12-23. **Not ingested: no official copy of the whole law as
adopted was found on a site the runner may read.** Found instead:

| Source | SHA-256 | What it is |
|---|---|---|
| `https://www.skupstina-zzh.ba/Documents/2020/2615/Nacrt%20Zakona%20o%20zastiti%20spasavanja%20ljudi%20i%20mat.%20dobara%20od%20nesreca.pdf` | `6ca612d5dddbd7c8a21caceb9818cf76a07818035c78f91d9c09dce1179c5bcc` | the draft (nacrt) of February 2020, 191 articles, text layer |
| `https://www.skupstina-zzh.ba/Documents/2020/2663/Prijedlog%20Zakona%20o%20zastiti%20i%20spasavanju%20ljudi%20i%20mat.%20dobara%20od%20prorod.%20i%20drugih%20nesreca.pdf` | `fbeb5532cf7fc0530e26c1088284a3142df4f85fdd9ab74a6d22ce2a1087c2a1` | the Government's bill (prijedlog) put to the 18th session, 192 articles with its explanation, text layer |
| `https://www.skupstina-zzh.ba/Documents/2020/2678/Zapisnik18.pdf` | `01617a073f3a946bc08aa773070609948b43816f53bc32c277b6347353792a2e` | minutes of the 18th session (the same text on `Opsirnije.aspx?id=2684`) |
| `https://mzrss-zzh.com/propisi/sektor-zdravstva/zakoni-zzh/Zakon%20o%20zdravstvenoj%20za%C5%A1titi%20ZZH%2023-20.pdf` | `1b833d87c3a47d50cf106fd8c05b8d236bf6057c396d02878a7e876f229b293a` | p. 594 of 23/20: the law's last page, from within čl. 189 st. (3) to čl. 192, and the signature (known from MH-213) |
| `https://uip-zzh.com/files/zakoni/23/23-20a.pdf` | `5d83cdc6d0435b12fffe35f759ba5eba229e082ec20bb22825daf95bbfbe495d` | the same pp. 594–595 (inspection administration) |

**Why the bill is not used.** The minutes (item 3) and the press release (`Opsirnije.aspx?id=2665`) say the bill was adopted with two amendments, both
accepted by the Government. No. 1 changes čl. 185 (the fines of legal persons); its wording is not given. Of no. 2 they say only that the
members had it before them: neither its article nor its content. So any article before the last page may differ from the bill, and which one is
not known. (The bill used for 27/23 is another case: no amendment was voted on there, MH-867.) From the start of p. 594 to the end of čl. 192 the bill and the
gazette agree word for word. The bill may be read to know what the law is about, never cited or extracted as the law.

**Where the law seems to be.** A web search lists `http://www.civilnazastita-zzh.gov.ba/images/PDF/zakoni/Zakon_o_zastiti_i_spasavanju_ljudi_i_materijalnih_dobara.pdf`
on the site of the canton's civil protection administration, which answers automated requests with 403 (MH-994). It was not requested, there or through an archive or cache;
that it is the 23/20 text is not confirmed. A person can open it in a browser.

**Searched without result:** the Assembly's posts (`Opsirnije.aspx?id=2400` to `2790`; the amendments are not posted; the session's sound recording,
`Documents/2020/2664/18. sjednica Skupstine.mp3`, was not listened to); the Government's documents page; the Federal civil protection administration (its pages of laws, bylaws, documents and
municipal services, and its media library); the civil protection and document pages of Široki Brijeg and Ljubuški, the civil protection pages of Posušje and Grude, and the media
libraries of the last three; the inspection administration's lists (ids 1 to 8); the media libraries of the ministries of internal affairs, finance and economy and of the health
insurance institute; four web searches. The gazette's archive needs a login; none was tried.

## ŽZH: accessibility regulation, not found (MH-1211)

Searched on 2026-12-23. The Zakon o građenju 7/24 čl. 9 st. 4 requires a cantonal regulation on access for persons with reduced mobility; čl. 96 st. 2
gives a year for it (to 30. 3. 2025). **No such act was found, so none is ingested.** This does not prove that there is none.

- The Ministry's page (`https://www.mpugzo-zzh.com/hr/propisi/prostorno-uredjenje-i-gradjenje`) lists the laws 7/24 and 23/25 and rulebooks
  up to 5/26, no regulation on accessibility.
- Web searches for the regulation by subject and by the law's wording: nothing.
- Not read: the gazette's archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`, login) and the inspection administration's site (`uip-zzh.com`, error 522 that day).

## ŽZH: December 2026 amendment of the 2026 budget execution law, not found yet (MH-1243)

Searched on 2026-12-24, the day after the adoption. **No gazette text was found, so nothing is applied**: the act stays at 28/25 with 14/26.

What is known: on 23. 12. 2026 the Assembly adopted, at its 3rd session and by urgent procedure, the 'Prijedlog zakona o izmjeni Zakona o izvršavanju
Proračuna ŽZH za 2026. godinu' (press release, `https://www.skupstina-zzh.ba/Opsirnije.aspx?id=8092`; it says nothing on the content or on amendments).
The Government's bill (`https://www.skupstina-zzh.ba/Documents/2026/8089/Prijedlog%20Zakona%20o%20izvrsavanju%20Proracuna%20Zupanije%20Zapadnohercegovacke%20za%202026.%20godi...pdf`,
SHA-256 `eae4a180e920d0bb3e11fd69d9e9b4198f0ce2bd75a40af3f2e58b5c8a1bf711`, unchanged; p. 3 as read in MH-946) deletes čl. 50. It is a lead, not the law.

- Inspection administration (`https://uip-zzh.com/zakoni-detaljno?id=6` and the home page): 503, server maintenance, at every try. So the police pay law's
  pp. 847–851 of 14/26 and 27/23 (MH-946) were not looked for there again either.
- Ministry of Finance (`mfzzh.gov.ba`): register of regulations, budget documents, newest media files and a search for 'izvršavanju': the budget
  execution laws of 2009, 2013 and 2023 only; the newest media file is of 19. 11. 2026.
- Assembly: the home page, the budget page (`Default.aspx?id=9`, newest 2024), the call for the session (`Opsirnije.aspx?id=8091`) and the posts
  8093 to 8100, 8105 and 8110 (empty): the bill only. The gazette's archive needs a login; none was tried.
- Government (`vladazzh.gov.ba`, 'Dokumenti'): budgets to 2022. Ministry of Justice and Administration (`mpiuzzh.gov.ba/Zakoni.aspx`): not listed.
- paragraf.ba's free contents page (a lead): the newest issue it lists is 25/2026 of 4. 12. 2026, before the adoption.
- Wayback Machine: offline (503). Two web searches: press reports of the session and the bill, no gazette text.
