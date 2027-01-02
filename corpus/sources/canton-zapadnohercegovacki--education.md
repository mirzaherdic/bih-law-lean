# Sources: Zapadnohercegovački kanton: education and textbooks

Part of `corpus/sources/canton-zapadnohercegovacki.md`, which names the other parts; moved here word for word.

## ŽZH: education, health (MH-211, MH-213)

### ŽZH: education laws (MH-211)

Roadmap phase 5, Zapadnohercegovački kanton, education. Recipe: `scripts/corpus/zzh_education.py` (reader
`scripts/corpus/zzh_reader.py`, glyph table `scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json`). Searched
on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj školi | Narodne novine Županije Zapadnohercegovačke 20/17 of 16. 11. 2017 (item 459, pp. 726–746; Assembly, 15. 11. 2017, Broj: 01-02-1-XXVII-1158/17), Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 367, Broj: 01-02-1-XV-679/24) | **Ingested**, 11/24 applied by amend.py; 110 articles; 17/24 added by MH-3499 (own section below) |
| Zakon o odgoju i obrazovanju u srednjoj školi | 20/17 (item 460, pp. 746–768), Zakon o izmjenama i dopunama 11/24 (item 368, Broj: 01-02-1-XV-680/24) | **Ingested**, 11/24 applied; corrected by 13/24 in MH-3499 (own section below) |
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
standardima predškolskog odgoja (8/07, item 209, Assembly session of 27. 6. 2007; MH-3187) cites the preschool law as 7/98 alone. The
gazette's lists need a login and were not read, so later amendments are not excluded, above all for the 1998 law.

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

### ŽZH: research law found, implementing acts (MH-3012)

Searched on 2026-12-29. Ingest issues: MH-3186 (research), MH-3187 (standards, hiring), MH-3188 (assessment, supervision, boards,
qualifications, exams), MH-3189 (workload, registers, vocational, adult and higher education).

**Searched.** The yearly indexes 1996–2020 (`mpiuzzh.gov.ba/Kronoloska_kazala.aspx`; the index of 2020 has no text layer, those of 2003
and 2016/17 are partly garbled), the issue texts of 2017–2018 and 2020–2025 (guest archive of `skupstina-zzh.ba`, issues older than a year) and the Ministry's
pages (`mozkszzh.gov.ba`, slow). Issues of 2026 need a subscription.

**The canton has a law on research**: Zakon o znanstvenoistraživačkoj djelatnosti, Narodne novine ŽZH 7/98, p. 327 (index 1998, item 12;
adopted 26. 5. 1998). The issue is in the guest archive; its text layer garbles č, ž and others. No amendment was found; 22/15 (item 328)
cites it as 7/98, 26/22 names it without a number. Ingested by MH-3186, below. Its rulebooks: register of scientific organisations 22/15, p. 706; scientific fields 14/17, p. 535.

| Act | Gazette | Notes |
|---|---|---|
| Pedagoški standard, osnovna and srednja škola | 15/08, items 531 and 532, pp. 530 and 544 | replaced by 1/09, **ingested** (MH-3187, below) |
| Jedinstveni kriteriji i postupak izbora uposlenika u školama | 15/08 | replaced by 6/09, 6/10 and 11/10; out of force since 2013 (MH-3187, below) |
| Pedagoški standardi predškolskog odgoja | 8/07, item 209 ("8/17" is the Ministry's misprint) | **ingested** (MH-3187, below) |
| Praćenje i ocjenjivanje učenika | 15/18, p. 947 | amendment posted by the Ministry in December 2026, scan |
| Stručno-pedagoški nadzor | 15/18, p. 959 | |
| Školski odbori | 12/18, p. 878; am. 13/18, p. 900 | |
| Registri osnovnih and srednjih škola; obvezni udžbenici | 12/18, pp. 879, 882; 885 | |
| Stručna sprema, osnovna škola | 15/14, p. 1202 | **ingested** (MH-3498, below); secondary school: 3/09, item 58 |
| Stručni ispit u školama | 4/23 | earlier 11/21, 28/21, 1/22; preschools: 4/08, am. 7/12, 11/12; both **ingested** (MH-3498, below) |
| Matura; predmetni i razredni ispiti | 17/13, items 265 and 264 | **ingested** (MH-3498, below) |
| Psihofizičko stanje djece prije upisa | 11/20, item 217, p. 332 | not ingested; MH-3655 |
| Daroviti učenici | 5/25, p. 303 | **ingested** (MH-3498, below) |
| Učenici s teškoćama u razvoju | 21/26, item 750 | **ingested** (MH-3498, below) |
| Tjedni poslovi u osnovnoj školi; tajnik | 4/20, items 130, 131 | |
| Tjedni poslovi u srednjoj školi; tajnik | 23/20, items 393, 394 | the first amended in August 2026, scan |
| Županijski stručni aktivi | 15/24, item 482, p. 610 | |
| Savjetodavna vijeća za strukovno obrazovanje | 25/25, item 751 | |
| Praktična nastava; obuka mentora; postupanje u slučajevima ugroze | 2026 | Ministry, August and September 2026, scans |
| Dokumentacija: osnovna, srednja, andragoška | 20/19; 21/19, am. 30/22; 28/19 | mostly forms; new editions 2025 and 2026 |
| Obrazovanje odraslih: standardi; upis, registar | 1/18, p. 37; 23/17, pp. 1186, 1188 | |
| Visoko obrazovanje: registar; matičari; diploma; akreditacija and costs | 15/12, p. 376; 10/14, p. 692; 14/09; 2/13 and 6/13 (MH-3189) | |

Not found: a rulebook on disciplinary measures. "Pedagoška mjerila" on the number of pupils and on teaching hours are named in the exam literature of
11/21 and 4/23, but no issue with them was found. Files of the Ministry: `mozkszzh.gov.ba/wp-content/uploads/<year>/<month>/`.

### ŽZH: pedagogical standards; criteria for hiring school staff (MH-3187)

Searched on 2026-12-30 to 2027-01-01. Recipe `scripts/corpus/zzh_school_standards.py` (acts and notes in `zzh_school_standards_acts.py`).
Source: whole issues from the gazette's archive (`skupstina-zzh.ba`, guest login, one issue at a time; the server often times out).

| Act | Version ingested | Earlier versions, not ingested |
|---|---|---|
| Pedagoški standard osnovnoškolskog sustava | 1/09 of 21. 1. 2009, item 2, pp. 2–16, 51 articles and the annex | 15/08 of 31. 10. 2008, item 531, pp. 530–543 |
| Pedagoški standard srednjoškolskog sustava | 1/09, item 3, pp. 17–31, 66 articles and the annex | 15/08, item 532, pp. 544–557 |
| Pravilnik o pedagoškim standardima predškolskog odgoja i naobrazbe | 8/07 of 29. 6. 2007, item 209, from p. 221, 18 articles | – |

SHA-256 of the issues: 6/13 `52cbadc4a4b21a85a358de95b1226fa4af6a30b0e6c5f21582efe0e61d9fa87e`, 1/09 `aa88542ca38dfe025f1669c5de26189f02fe72bfc30a744e01fabf912f2cb829`, 11/10
`474eb9808b9efb7bd610dc370236157b4e706cebd6b8b077888080e4d22b298e`, 8/07 in the act's `meta.json`, 15/08 (compared, not ingested)
`f8f454d4d3128d5445a66800da8acb24d11d7e4da8555e2db5a523a056134914`.

**The school standards were published twice.** The Government adopted them again on 14. 1. 2009, and 1/09 puts those of 15/08 out of force (čl. 50;
čl. 65). Word by word, the texts differ little (the differences are in the notes of the acts); 1/09 adds the annex with the coefficients
of feasibility, which 15/08 cites but does not print. Much of both entered into force in steps up to 1. 1. 2017.

**They still apply.** The laws of 20/17 order new standards within six months (čl. 103 st. 2; čl. 112 st. 2) and keep the earlier by-laws in
use until then, unless contrary to the law (st. 3). No new standard was found; 26/22 still cites both.

**The criteria for hiring school staff are out of force, so they were not ingested.** Pravilnik o jedinstvenim kriterijima, pravilima i postupku
izbora uposlenika u osnovnim i srednjim školama was published in 15/08 (item 591) and replaced by 6/09 (item 106), 6/10 (item 216) and 11/10 of
22. 12. 2010 (item 319, 14 articles, Broj 07-01-1150/10). The two laws amending the school laws in 6/13 of 4. 4. 2013 (items 83 and 84, čl. 2 of
each) put 11/10 out of force from 12. 4. 2013. No later rulebook was found; the laws of 20/17 regulate the competition themselves (čl. 77; čl. 86) and
name no criteria. The yearly index does not show the repeal: only the issue's text does.

**The preschool rulebook is of 8/07, not 8/17.** The Ministry's file `…-NN-ZZH-8-17.pdf` (SHA-256
`4dacce5d757bed796e061e9b80d9f8839f3d49470689f67f93f3c23556d25e5c`) holds the pages of 8/07. The issue 8/17 was read and has nothing on the subject.

**Searched for amendments**: the text of every issue of 2009 to 2025 in the archive (searched for the names of the acts, spaces left out) and the
yearly indexes to 2020. Nothing changes or repeals the three standards. Issues of 2026 need a subscription. The ordinances on
"jedinstveni kriteriji" of 17/13, 16/18 and 8/24 are on trainees in the civil service, not on schools.

**Lead.** 7/10 of 10. 8. 2010, item 233, p. 227: Odluka o standardima i normativima za područje visokog obrazovanja u Županiji
Zapadnohercegovačkoj (Government). Not read through; higher education is for MH-3189.

**Not available.** "Pedagoška mjerila o broju učenika u razrednom odjelu" and "o normi neposrednog rada": topics 34 and 36 of the exam
programme (11/21, 4/23), beside topic 29 "Pedagoški standardi školskog sustava". No index and no issue read has acts of these names; the number of pupils is
regulated by the standards themselves (primary čl. 7 to 11, secondary čl. 4 and 5), the teaching hours by the workload rulebooks (MH-3189).

### ŽZH: research law and its two rulebooks (MH-3186)

Recipe: `scripts/corpus/zzh_research.py` (transcription
`scripts/corpus/transcribed/canton-zapadnohercegovacki-zakon-o-znanstvenoistrazivackoj-djelatnosti-7-98.txt`). Searched on 2027-01-01.

| Act | Gazette | Status |
|---|---|---|
| Zakon o znanstvenoistraživačkoj djelatnosti | Narodne novine Županije Zapadnohercegovačke 7/98 of 16. 6. 1998 (item 62, pp. 327–332; adopted 26. 5. 1998, Broj: 01-X-110/98) | **Ingested**, as published; 48 articles |
| Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra znanstvenih organizacija | 22/15 of 11. 9. 2015 (item 328, pp. 706–709; Broj: 07-01-84-4/15) | **Ingested**, as published; 21 articles and the form of the Register |
| Pravilnik o klasifikaciji znanstvenih područja, polja i grana | 14/17 of 30. 8. 2017 (item 363, pp. 535–540; Broj: 07-01-542-2/17) | **Ingested**, as published; 4 articles. Made under the higher education law (čl. 155 g)), not the research law |

**Files read**: the whole issues from the guest archive of `skupstina-zzh.ba` (`zzh_pay_base.archive`; SHA-256 in the recipe). 7/98 is a scan
(JPEG background with fax masks, drawn with `g4.py --place`; PDF pages 27–32): transcribed, then compared with its OCR layer letter for
letter, diacritics folded. 22/15 and 14/17 have a text layer; the form on p. 709 is an image in strips, transcribed.

**Amendment check.** The yearly indexes to 2019 (that of 2016 partly garbled; that of 2020 without text) and the issues of 2017, 2018 and 2020
to 27/25, searched for the words of the titles: no later act on any of the three. Issues of the last 365 days need a subscription. The rulebooks that
čl. 34 and 36 of the law require (records of scientists and of experts) were not found in the same search.

### ŽZH: rulebooks on assessment, supervision and school boards (MH-3188)

Recipe: `scripts/corpus/zzh_school_rulebooks.py`. Read on 2027-01-01.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi | 15/18 of 21. 8. 2018 (item 321, pp. 947–959); am. 24/26 of 23. 11. 2026 (item 849, pp. 2164–2166; in force 1. 12. 2026) | **Ingested**, 24/26 applied; 57 articles |
| Pravilnik o stručno-pedagoškom nadzoru | 15/18 (item 322, pp. 959–962) | **Ingested**, as published; 22 articles |
| Pravilnik o utvrđivanju uvjeta za izbor i imenovanje članova školskih odbora | 12/18 of 18. 6. 2018 (item 239, p. 878); am. 13/18 of 3. 7. 2018 (item 262, p. 900) | **Ingested**, 13/18 applied; 4 articles |
| Staff qualifications, exams, gifted pupils, pupils with difficulties | – | MH-3498, below |

**Files** (SHA-256 in the recipe): issues 12/18, 13/18 and 15/18 from the guest archive, text layer. 24/26 is the Ministry's
`https://mozkszzh.gov.ba/wp-content/uploads/2026/12/Pravilnik-Anamarija.pdf` (the file's own title is 'nn 24 26.pdf'): not a scan but gazette
pages traced to filled paths by 'Microsoft: Print To PDF'. The glyph tables of the 2017–2024 files read all of it but one digit of the enacting
clause; `render_outlines.py --text` draws the pages. The Ministry also posts 15/18
(`2023/10/Pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-osnovnoj-i-srednjoj-skoli-NN-ZZH-15-18.pdf`), with the same text layer.

**Amendment check.** Assessment: 24/26 cites the base as 15/18 alone. School boards: the Ministry's public notice of July 2026
(`2026/07/natjecaj-sk.-odbori-srpanj-2026.pdf`, scan) cites '12/18 i 13/18'. Supervision: no amending act in the yearly indexes of 2018 and 2019 nor
in the lists of contents of the issues of 2023 to 2025 (all but 1/23), read in MH-3188; for 2020 to 2022 this rests on the sweep of MH-3012, which lists none.
Issues of 2026 need a subscription.

**Found on the way: two acts of 2024 missing from the school laws** (MH-3499). Both are applied since; section "correction 13/24 and amendment 17/24" below.

### ŽZH: rulebooks on school workload, registers, textbooks, adult, higher and vocational education (MH-3189)

Recipe: `scripts/corpus/zzh_education_bylaws.py` (titles, notes and SHA-256 in `zzh_education_bylaws_notes.py`). Read on 2027-01-01. Issues up to 27/25 are in the Assembly's guest archive, with a text layer. The Ministry's
PDFs of 4/20 (both rulebooks) and 25/25 repeat the gazette pages and were not used.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o tjednim poslovima učitelja i stručnih suradnika te načinu utvrđivanja broja izvršitelja na tim poslovima u osnovnoj školi | 4/20 (179-184 (item 130)) | **Ingested** |
| Pravilnik o djelokrugu rada tajnika te administrativno-tehničkim i pomoćnim poslovima koji se obavljaju u osnovnoj školi | 4/20 (185-186 (item 131)) | **Ingested** |
| Pravilnik o tjednim poslovima nastavnika, stručnih suradnika, strukovnih učitelja i suradnika u nastavi te načinu utvrđivanja broja izvršitelja na tim poslovima u srednjoj školi | 23/20, 12/26 (615-621 (item 393); 771-773 (item 471)) | **Ingested** |
| Pravilnik o djelokrugu rada tajnika te administrativno-tehničkim i pomoćnim poslovima koji se obavljaju u srednjoj školi | 23/20 (621-623 (item 394)) | **Ingested** |
| Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra osnovnih škola | 12/18 (879-881 (item 240)) | **Ingested**; The form of the register (p. 881) is not reproduced. |
| Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra srednjih škola | 12/18 (882-884 (item 241)) | **Ingested**; The form of the register (p. 884) is not reproduced. |
| Pravilnik o obveznim udžbenicima i pripadajućim dopunskim nastavnim sredstvima | 12/18 (885-886 (item 242)) | **Ingested** |
| Pravilnik o standardima i normativima, odnosno uvjetima za izvođenje programa obrazovanja odraslih | 1/18 (37-40 (item 26)) | **Ingested** |
| Pravilnik o uvjetima upisa u programe obrazovanja odraslih, načinu izvođenja programa obrazovanja odraslih i načinu završavanja obrazovanja odraslih | 23/17 (1186-1187 (item 547)) | **Ingested** |
| Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja, upisu, te brisanju iz registra institucija/ustanova za obrazovanje odraslih | 23/17 (1188-1194 (item 548)) | **Ingested**; The forms (pp. 1190-1194) are not reproduced. |
| Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra visokoškolskih ustanova | 15/12 (376-379 (item 291)) | **Ingested**; The form of the register (p. 379) is not reproduced. |
| Pravilnik o postupku akreditacije visokoškolskih ustanova i studijskih programa | 2/13 (32-36 (item 26)) | **Ingested** |
| Pravilnik o naknadi troškova postupka osnivanja visokoškolskih ustanova | 6/13 (202-203 (item 91)) | **Ingested** |
| Pravilnik o sastavu i radu povjerenstva matičara | 10/14 (692-693 (item 150)) | **Ingested** |
| Pravilnik o formi i sadržaju diplome i dodatka diplomi | 14/09 (1160-1166 (item 411)) | **Ingested**; Forms 1 to 4 (pp. 1163-1166), which čl. 11 makes part of the act, are not reproduced. |
| Pravilnik o djelokrugu rada, načinu formiranja i opisu poslova županijskih stručnih aktiva | 15/24 (610-612 (item 482)) | **Ingested** |
| Pravilnik o djelokrugu rada i poslovima općinskog/gradskog savjetodavnog vijeća za srednje strukovno obrazovanje i obuku | 25/25 (2091-2094 (item 751)) | **Ingested**; The application form (p. 2094) is not reproduced. |
| Pravilnik o provedbi praktične nastave | 12/26 (749-770 (item 470)) | **Ingested**; The model contracts and forms (pp. 756-770) are not reproduced. |
| Pravilnik o programu obuke mentora | 15/26 (946-949 (item 570)) | **Ingested**; The form of the certificate (p. 949) is not reproduced. |

- **Issues of 2026** (12/26, 15/26) need a subscription. The Ministry posts the pages (`mozkszzh.gov.ba/wp-content/uploads/2026/08/`, `/2026/09/`) with letters drawn as outlines; `render_outlines.py --scale 2` draws them cleanly and they
  were transcribed by eye (`scripts/corpus/transcribed/`). Item numbers and one line lost in the drawing come from the files' small text layer.
- **The accreditation and cost rulebooks of 2013** are in 2/13, item 26, and 6/13, item 91.
- **Left out** as the issue asks: the school-records rulebooks (20/19, 21/19, 30/22, 28/19 and the editions of 2025 and 2026), which are mostly forms.
- **Amendment check** (titles of rulebooks, and repeal clauses in the full texts of 2017 to 2025): the yearly indexes 2009 to 2015 (that of 2012 is partly garbled), the contents of every issue from 1/16 to 27/25, and the Ministry's media list
  to December 2026. Only 12/26 amends one of these acts. Not seen: the issues of 2026, but for the pages the Ministry posts.
- Fees for the adult-education procedures (1/18 čl. 20 st. (9), (11)) are to be set by a special act; no such act is in these lists.
- The amendments 13/24 (a correction) and 17/24 of the school laws, cited by the acts of 2026, are applied since MH-3499.

### ŽZH: rulebooks on exams, staff qualifications, gifted pupils and pupils with difficulties (MH-3498)

Recipe: `scripts/corpus/zzh_school_exams.py` (titles, notes and SHA-256 in `zzh_school_exams_notes.py`). Read on 2027-01-02.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o polaganju predmetnih i razrednih ispita u osnovnoj školi | 17/13 of 16. 10. 2013, 506-508 (item 264) | **Ingested**, 23 articles |
| Pravilnik o polaganju mature i završnog ispita | 17/13 of 16. 10. 2013, 508-510 (item 265) | **Ingested**, 24 articles |
| Pravilnik o polaganju stručnog ispita učitelja i stručnih suradnika u osnovnoj školi te nastavnika, stručnih suradnika i suradnika u nastavi u srednjoj školi | 4/23 of 1. 2. 2023, 95-122 (item 72) | **Ingested**, 40 articles |
| Pravilnik o polaganju stručnog ispita i pripravničkom stažu odgojitelja i stručnih suradnika u predškolskim ustanovama | 4/08 of 19. 3. 2008, 80 (item 99); 7/12 of 6. 4. 2012, 115-116; 11/12 of 27. 6. 2012, 234 (item 189) | **Ingested**, 29 articles |
| Pravilnik o načinu obrazovanja, praćenja i poticanja darovitih učenika u Županiji Zapadnohercegovačkoj | 5/25 of 5. 3. 2025, 303-306 (item 293) | **Ingested**, 24 articles |
| Pravilnik o osnovnoškolskom i srednjoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju | 21/26 of 13. 10. 2026, 2030-2044 (item 750) | **Ingested**, 23 articles |
| Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju učitelja i stručnih suradnika u osnovnoj školi | 15/14 of 1. 8. 2014, 1202-1209 (item 222) | **Ingested**, 14 articles |
| Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju nastavnika i stručnih suradnika u srednjoj školi | 3/09 of 3. 3. 2009, 94-141 (item 58) | **Ingested**, 62 articles |

**Files.** All issues but 21/26 come from the Assembly's guest archive, with a text layer; the letters of every ingested text were compared with it and agree.
21/26 needs a subscription: the Ministry posts its pages (`https://mozkszzh.gov.ba/wp-content/uploads/2026/10/`, path in the recipe) traced to outlines, in
three copies of the same act. The Ministry's 48-page file on qualifications in secondary schools names no issue; it holds pp. 94-141 of 3/09.

**Amendment check.** No later act in the yearly indexes of 2008 to 2019 (MH-3012), nor in the full text of the issues 1/13 to 23/13 and 1/16 to 27/25. The
Ministry's file list to December 2026 shows none. Issues of 2026 need a subscription.

**Named in the indexes or found on the way, not ingested** (MH-3655):
- Pravilnik o postupku utvrđivanja psihofizičkog stanja djece prije upisa u osnovnu školu, 11/20 (item 217, p. 332); 21/26 čl. 4 relies on this procedure.
- Pravilnik o uvjetima i načinu polaganja popravnih ispita u osnovnim školama, 6/09 (yearly index, item 10).
- Pravilnik o završavanju osnovnog školovanja odraslih polaganjem ispita, 18/09, p. 1268; Poslovnik o radu ispitnog povjerenstva (preschool staff), index of 2008.
- Pravilnik o polaganju predmetnih i razrednih ispita u osnovnoj školi, 18/09, p. 1270: same subject as 17/13, which repeals only 6/98.

### ŽZH: correction 13/24 and amendment 17/24 of the school laws (MH-3499)

Recipe: `scripts/corpus/zzh_education.py`. Read on 2027-01-02. Whole issues from the Assembly's guest archive (`zzh_pay_base.archive`), text layer.

| Act | Gazette | Status |
|---|---|---|
| Ispravka Zakona o izmjenama i dopunama Zakona o odgoju i obrazovanju u srednjoj školi | 13/24 of 25. 6. 2024 (item 457, PDF page 32; Broj: 01-02-5-840/24; the Assembly's secretary, under čl. 144 of its rules of procedure) | **Applied**: 11/24 čl. 15 adds čl. 88a, čl. 88 stands |
| Zakon o dopuni Zakona o odgoju i obrazovanju u osnovnoj školi | 17/24 of 31. 7. 2024 (item 526, PDF page 16; Broj: 01-02-1-XVI-995/24; in force 8. 8. 2024) | **Applied** to čl. 23 st. (1) |

SHA-256: 13/24 `c687dfe5f9f3922077310927371bd3ae9f282809acd8579e5a91e4e2cc98539e`, 17/24 `f52c68017894482d692191342f755834ed7e02db2ab624565b80b3d3bf8b78c3`.

**Amendment check.** 17/24 cites its base as 20/17 and 11/24. The rulebook amendment 24/26 of 23. 11. 2026 cites these two acts beside 11/24 (MH-3188) and no later
one. The contents of the issues after 17/24 were not searched again here. Issues of 2026 need a subscription and were not searched for the two laws. The Ministry's posted files of 11/24 do not mention the correction.
