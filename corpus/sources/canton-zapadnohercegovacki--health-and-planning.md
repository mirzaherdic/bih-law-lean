# Sources: Zapadnohercegovački kanton: health care, health institutions, spatial planning

Part of `corpus/sources/canton-zapadnohercegovacki.md`, which names the other parts; moved here word for word.

## ŽZH: education, health (MH-211, MH-213)

### ŽZH: health care laws (MH-213)

Roadmap phase 5, Zapadnohercegovački kanton, health. Recipe: `scripts/corpus/zzh_health.py`; edit list
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json` (36 edits). Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti | Narodne novine Županije Zapadnohercegovačke 3/13 of 8. 2. 2013 (item 27, pp. 38–73; Assembly, 8. 2. 2013, Broj: 01-02-1-XXIV-136/13); Zakoni o izmjenama i dopuni / dopunama 21/17 (item 481, Broj: 01-02-1-XXVIII-1218/17), 23/20 (item 372, Broj: 01-02-1-XVIII-868/20), 19/22 (item 469, Broj: 01-02-1-XXX-696/22) | **Ingested**, the three amending laws applied by amend.py; 209 articles (čl. 61a inserted, čl. 202 deleted), 994 norms. It ended the application of the earlier law 7/99 (čl. 207; not ingested) |
| Zakon o ljekarničkoj djelatnosti | 6/21 of 31. 3. 2021 (item 195, pp. 370–382; Assembly, 31. 3. 2021, Broj: 01-02-1-XXII-336/21) | **Ingested**, as published (no amending law); 69 articles, 328 norms |
| Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja Zavoda za javno zdravstvo ŽZH; the four laws of the same title on the Dom zdravlja Široki Brijeg, Ljubuški, Posušje and Grude | 35/23 of 20. 10. 2023 (adopted the same day, 11th session); the Zakoni o izmjeni of the Zavod's and the Dom zdravlja Grude's laws 2/25 of 23. 1. 2025 (items 51 and 52) | **Ingested** (MH-3395, last section) |
| Zakon o zdravstvenom osiguranju (posted by the canton's institute) | on the insurance institute's site (zzozzh.com, 'Zakoni': 'ZAKON-O-ZDRAVSTVENOM-OSIGURANJU-sa-izmjenama.pdf') | **No cantonal law** (MH-2792, file opened 2026-12-29): the file is the federal Zakon o zdravstvenom osiguranju, Službene novine FBiH 30/97, 7/02, 70/08, 48/11, which is in the corpus |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke) is published by the Assembly
(`skupstina-zzh.ba`); its archive ('E - Narodne novine', `/NarodneNovineApp/nn.aspx`) needs a subscriber's login. The
**Ministry of Health, Labour and Social Welfare** (Ministarstvo zdravstva, rada i socijalne skrbi ŽZH,
`https://mzrss-zzh.com`, Joomla) posts the sector's acts on its page 'Propisi' (`/index.php/propisi1`), grouped by sector
('Sektor zdravstva → Zakoni ŽZH', 'Pravilnici ŽZH', 'Mrtvozorstvo'; 'Sektor rada', 'Sektor socijalne skrbi'), each file
under `/propisi/sektor-zdravstva/zakoni-zzh/<file name>` (file names with spaces and diacritics, URL-encoded). Its health
laws: the Zakon o zdravstvenoj zaštiti 3/13 and its three amending laws, and the Zakon o ljekarničkoj djelatnosti 6/21;
its rulebooks are the canton's pharmacy rulebook and its amendments and the federal rulebook on examining the dead
(not ingested). The insurance institute (`zzozzh.com`, WordPress, page 'Zakoni') posts the same 3/13 issue, the
federal health laws and the federal Zakon o zdravstvenom osiguranju; the Zavod za javno zdravstvo (`zjz-zzh.ba`,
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

**Superseded**: the guest entry of the gazette's archive gives 35/23 and 2/25 whole (MH-3105); the laws are ingested (MH-3395, last section of this file).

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

## ŽZH: health institution laws and health insurance bylaws not yet in the corpus (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below are **not in the corpus**, except where the table says 'Ingested', and may not be cited until they are. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The gazette's archive gives every issue older than 365 days to a guest (`scripts/corpus/zzh_pay_base.py`, `archive(year, number)`), which MH-796 did not know. The institute's site is `https://zzozzh.com` ('Prava osiguranika'; paths below under `/wp-content/uploads/`), the Ministry's page 'Propisi' is at `https://mzrss-zzh.com`. No cantonal insurance law exists. Ingest: MH-3395 (laws), MH-3396 (bylaws).

| Subject | Act | Gazette (Narodne novine ŽZH) | State |
|---|---|---|---|
| **Laws on single health institutions** | Zavod za javno zdravstvo; Dom zdravlja Ljubuški, Široki Brijeg, Grude, Posušje | 35/23, items 767 (p. 1194), 768, 769 (p. 1202), 770, 771 (p. 1210); changes 2/25, items 51 and 52 (pp. 122–123) | **Ingested** (MH-3395) |
| Co-payment | Decision on who pays the premium (no amounts) | 1/17; earlier 1/06, 3/07, 3/09, 5/10 | **Ingested** (MH-3396, below); earlier ones readable |
| Medical devices | Decree | 3/19, changes 23/21, 33/23, 27/25; earlier 17/08, 20/09, 19/11 | **Ingested** (MH-3396); list of February 2026 site only (`testNewSite/wp-content/uploads/2026/02/Lista-pomagala-veljaca-2026.pdf`) |
| Sick pay | Decision U-V-12-48-9-II/20 of 31. 8. 2020, change of 14. 5. 2022 | none | **Ingested** (MH-3396) from the site (`2021/05/odluka-o-naknadi-place-2020.pdf`, `2025/03/`) |
| Travel costs, funeral costs | Decisions of 31. 1. 2023 | none | **Ingested** (MH-3396) from the site (`2023/02/`) |
| Pharmacies | Rulebook | 13/21, changes 38/23, 15/24, 2/25; earlier locations 3/19 | **Ingested** (MH-3396) |
| Free choice of doctor | Rulebook | 6/08; new rulebook 14/26 | 6/08 **ingested** (MH-3396); 14/26 unavailable |
| Examination of the dead | Instruction | 24/22 (33/22, 19/23 and 24/25 only appoint examiners) | **Ingested** (MH-3396) |
| Medicines | Lists | 9/16, 14/17, 23/17, 12/18, 13/21, 18/22 (item 455), 8/25 | Readable; lists, low priority |
| Other | Contributions 10/09, changes 11/14, 14/23; uninsured clergy 25/23; the institute's statute 12/11 (earlier 11/02, 17/07) | as named | Readable |

- **Site only**: assisted reproduction (2. 6. 2021), PET/CT (1. 4. 2026), biological medicines (11. 7. 2024), enteral food (11. 6. 2025), gluten-free food (9. 4. 2024), one-off aid (20. 12. 2023), Vancomycin (8. 2. 2022), Fragmin and Clexane, aids for the deaf.
- **Treatment outside the canton**: no act found.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## ŽZH: laws on the public health institute and the four health centres (MH-3395)

Recipe: `scripts/corpus/zzh_health_institutions.py`. Read on 2027-01-02. All five titles begin 'Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja'; each law has 30 articles.

| Law on | Gazette (Narodne novine ŽZH) | Status |
|---|---|---|
| Zavod za javno zdravstvo ŽZH | 35/23 of 20. 10. 2023 (item 767, pp. 1194–1198; Broj: 01-02-1-XI-1318/23); am. 2/25 of 23. 1. 2025 (item 51, p. 122; Broj: 01-02-1-XX-93/25) | **Ingested**, 2/25 applied |
| Dom zdravlja Ljubuški | 35/23 (item 768, pp. 1198–1202; 1319/23) | **Ingested**, as published |
| Dom zdravlja Široki Brijeg | 35/23 (item 769, pp. 1202–1206; 1320/23) | **Ingested**, as published |
| Dom zdravlja Grude | 35/23 (item 770, pp. 1206–1210; 1322/23); am. 2/25 (item 52, pp. 122–123; 94/25) | **Ingested**, 2/25 applied |
| Dom zdravlja Posušje | 35/23 (item 771, pp. 1210–1214; 1321/23) | **Ingested**, as published |

**Files**: whole issues 35/23 (827 519 bytes) and 2/25 (745 851 bytes) from the guest archive of `skupstina-zzh.ba`, text layer, SHA-256 in the recipe. In force 28. 10. 2023 and 31. 1. 2025.
Both amending laws change only the seat (čl. 5 st. (3)); the versions of 2023 are not kept apart. Misprints are kept and listed in each act's `meta.json`.

**Amendment check.** The contents of every issue from 35/23 to 27/25 (read from the issues themselves) list no other law on the five institutions; the consents to their statutes are in 11/24 (Grude, Ljubuški, Široki Brijeg, Zavod),
17/24 (Posušje) and 12/25 (amended statutes of Grude and the Zavod). Issues of the last 365 days need a subscription; the Assembly's session pages to 16. 12. 2026 were read in MH-213, which records only these laws and their 2025 changes.

**Not ingested**: the founding acts that čl. 27 ends: the decree on the Zavod (7/02, 6/09, 13/14) and the four decisions of 1994 of the Ministry of Health of the Croatian Republic of Herceg-Bosna. They no longer apply, and no act in the corpus needs them.

**Next**: norms MH-3614, then the search for contradictions MH-3615.

## ŽZH: health insurance bylaws (MH-3396)

Done on 2027-01-01 and 2027-01-02 with `scripts/corpus/zzh_health_bylaws.py` (notes of each act: `zzh_health_bylaws_notes.py`, copied into `meta.json`; the SHA-256 of every issue and file is there too).

| Act | Version in the corpus | Text from |
|---|---|---|
| Decision on paying the co-payment premium | 1/17 | gazette archive |
| Decree on orthopaedic and other devices | 3/19 with 23/21, 33/23, 27/25 | gazette archive |
| Decision on sick pay | U-V-12-48-9-II/20 with U-V-12-16-3/22 | institute's site, scans transcribed by hand |
| Decision on travel costs | U-V-12-23-4/23 | institute's site |
| Decision on funeral costs (same session, listed in the same row) | U-V-12-23-3/23 | institute's site |
| Rulebook on premises, equipment and staff of pharmacies | 13/21 with 38/23, 15/24, 2/25 | gazette archive |
| Rulebook on the free choice of doctor | 6/08 | gazette archive |
| Instruction on the examination of the dead | 24/22 | gazette archive |

- **Later changes.** Read: the first six pages (contents) of the 110 issues of 2017 to 2020 in the archive, and Paragraf's register of the gazette's contents from 19/20 to 25/26, titles and numbers only. Nothing later than the versions above, except the next point.
- **14/26 (10. 6. 2026), a new rulebook on the free choice of doctor: unavailable.** The register gives its title, the same as that of 6/08, and the Ministry's public call of 3. 11. 2026 (Broj: 08-1-37-220/26) applies its čl. 4 st. (1). The archive closes it to guests until June 2027; the sites of the Ministry, the institute and the health centres and a web search do not have it. The text of 6/08 is therefore not to be cited as the law after June 2026.
- **10/26 and 11/26**: a new rulebook on the register of verified pharmacies (13/21 čl. 53), closed to guests until 2027.
- **No gazette number** for the decisions on sick pay, travel and funeral costs: neither the acts nor the register name one. They say they are posted on the institute's notice board and site. The form Prilog 1 of the travel decision is not in the file.
- **Device list.** The institute's list of February 2026 (`Lista-pomagala-veljaca-2026.pdf`) differs from 27/25 in one amount: 1.11.10, revision knee prosthesis, 1.500 KM in the gazette and 5.000 KM in the institute's list. The corpus keeps the gazette's.
- **Not ingested**: the co-payment amounts (no act in force found that sets them; the decision in the corpus refers to another decision of the Government), the superseded versions, which no act in the corpus needs, and the other rows of the survey above.
- **Next**: MH-3628 extracts the norms of the eight acts; MH-3629, blocked by it, searches for contradictions.
