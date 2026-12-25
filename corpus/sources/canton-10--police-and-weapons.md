# Sources: Kanton 10 / Hercegbosanska županija: internal affairs, police, weapons, public order

Part of `corpus/sources/canton-10.md`, which names the other parts; moved here word for word.

## Kanton 10: education, health, internal affairs, spatial planning, employment (MH-229, MH-231, MH-233, MH-235, MH-828, MH-885, MH-898, MH-974, MH-1211)

### Kanton 10: internal affairs laws (MH-233)

Roadmap phase 5, Kanton 10, internal affairs. Recipe: `scripts/corpus/hbz_internal_affairs.py`. Searched and read on
2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima Kantona 10 | Narodne novine Hercegbosanske županije 11/23 of 22. 12. 2023 (item 505, pp. 1179–1199; preamble: Assembly session of 22. 11. 2023; signature 'Broj: 01-02-40.2/23 Tomislavgrad, 26. rujna 2023. godine', as printed; in force on the eighth day after publication, čl. 89) | **Ingested**; 10/26 applied in MH-1686 (below); 89 articles, 494 norms |
| Zakon o policijskim službenicima Kantona 10 | 11/23 (item 506, pp. 1199–1237; 'Broj: 01-02-43.2/23 Tomislavgrad, 22. studenog 2023. godine'; in force on the eighth day after publication, čl. 136) | **Ingested**; 10/26 applied in MH-1686 (below); 137 articles, 921 norms |
| Zakon o unutarnjim poslovima Kantona 10 (3/02, 6/03, 11/03, 1/05, 7/18) and Zakon o policijskim službenicima Kantona 10 (4/07, 8/08, 7/18) | — | Repealed by 11/23 (čl. 88 and čl. 134); not ingested |
| Zakon o plaćama i naknadama policijskih službenika Kantona 10 (8/22, 1/24) and the civil service, labour, fire protection, explosives and public order laws on the Ministry's list | — | Outside "internal affairs and police officials" as the earlier canton sweeps read it (the police pay laws are follow-up issues there, e.g. MH-797, MH-822); not ingested in MH-233; the pay law and the civil servants law were ingested in MH-828 (below) |

**Where the text is.** The whole issue 11/23 in the Government's gazette archive (`https://www.vladahbz.com/narodne-novine/`,
filed under 2024/01: `https://www.vladahbz.com/sadrzaj/slike/objave/2024/01/Narodne-novine-11.pdf`, 164 pages, SHA-256
1886e964…; masthead 'GODIŠTE XXVIII BROJ 11 LIVNO, 22. PROSINCA 2023. godine'). The Ministry of Internal Affairs of
Kanton 10 (Ministarstvo unutarnjih poslova) has no law files of its own: its 'Propisi ministarstva' link opens the
organisational chart, and its 'Dokumenti' page (`/ministarstvo-unutarnjih-poslova/dokumenti/`) links two lists of the
laws it applies: `…/2024/02/Propisi-MUP-K10-2.docx`, whose head names both laws as '11/23' (a list further down still
names the earlier laws), and an older `…/ministarstvo-unutarnjih-poslova/popis_propisa_konacno.pdf`.

**How the text was read.** 11/23 is an InDesign file (Times New Roman as Identity-H CID fonts with ToUnicode maps; no page
image on the laws' pages). The glyph ids are the font's standard ones (glyph id + 29 is the ASCII code of every Latin
letter and digit, checked on the maps of the laws' pages), so the text layer is what the page prints. The laws' text
was typeset from an OCR-like source, and the page prints its slips: 'Bili' for 'BiH' (glyphs B, i, l, i), 'I Icrcegovini'
and 'i lercegovinc' for 'Hercegovini/-e', 'ureduju', 'Upravc', 'stavka (I)' for '(1)', first paragraphs numbered '(l)',
'1)' or '(1 )', paragraphs numbered '(.2)', '(3 ' and '(5 )', 'Hercegbosanske upanije' with no glyph for 'Ž' (čl. 89).
They are kept as printed. Lines are joined as in the other cantonal recipes; the page divides words at line ends without
regard to syllables ('certifikac-iju'), and each hyphen is decided by the words printed inside lines of the laws' pages
and of the other acts in `corpus/` (as the Kanton 10 health recipe, MH-231), the act's own spelling first ('radnopravni'),
six read in their sentences (listed in the recipe). The police officials law prints its article titles in bold without
parentheses; they are taken by the bold face. Tables (police law čl. 101 st. (2), čl. 114 st. (3)) come out of the text
layer as one run of cells and are kept so.

**Amendment check.** The act lists (tables of contents, all in the text layer) of every free issue after 11/23 were read:
1/24 to 10/24 and 1/25 to 10/25 (the archive's last free issue, 26. 11. 2025). None holds an act amending either law;
later acts cite both as '11/23' (the last in 8/25; one decision of 4/25 cites the police law as '4/07, 8/08, 7/18 i 11/23').
The issues of 2026 need a subscription; 10/26 amends both (MH-1686, below).

## Kanton 10: weapons and public order laws (MH-1649)

Recipe: `scripts/corpus/cantonal_weapons_order_2.py` (`ho`). The public order law is no longer 'outside', as the internal affairs record above says.

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom redu i miru | 6/23 (item 217), 7/23 (ispravak, item 301) | **Ingested**, the correction applied; ended 4/07 |
| Zakon o oružju i streljivu Hercegbosanske županije | 7/26 of 11. 5. 2026 (pp. 656–695; Assembly session of 27. 4. 2026, Broj: 01-02-11.2/26; in force 19. 5. 2026) | **Ingested** in MH-1677 (below), as published; 93 articles, 881 norms (MH-1684) |
| Zakon o oružju i streljivu | 6/13, 8/13, 7/18, 6/21 | Not ingested: replaced by the law of 2026 |
| Zakon o javnom redu i miru (4/07) | 4/07 (item 64, 15. 6. 2007) | **Ingested** in MH-2059 (46 articles), though ended: 6/23 čl. 47 keeps it for earlier misdemeanours. `scripts/corpus/human_rights_treaties.py`; the file is on vladahbz.com (`sadrzaj/dokumenti/narodne-novine/2007/NN_04_2007.pdf`), which answered on 2026-12-25 |

- vladahbz.com, mupk10.gov.ba and skupstinahbz.com answer with a challenge page; all files come from the Wayback Machine. The Ministry's files of 6/23 (page images) and 7/23 are under `mupk10.gov.ba/public/zakonski_propisi/`.
- The new weapons law: the gazette's issues of 2026 need a subscription. Archived are the draft (`mupk10.gov.ba/public/javna-rasprava-oruzje-25/`, capture 20251211054240) and the proposal sent to the Assembly, in three parts
  (`skupstinahbz.com/wp-content/uploads/2026/04/`: `Prijedlog-Zakona-o-oruzju-i-streljivu-HBZ.pdf`, `Prijedlog-zakona-o-oruzju-II.d-dio.pdf`, `Prijedlog-Zakona-o-oruzju-III.-dio.pdf`). Drafts do not enter `corpus/`.
- Amendment check (2026-12-25) of the public order law: the free issues of 2017 to 10/25, a web search and the Assembly's archived papers of 2026.

The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1649-weapons-public-order.md`.

## Kanton 10: weapons law (MH-1677)

Zakon o oružju i streljivu Hercegbosanske županije, 7/26. Recipe: `scripts/corpus/hbz_weapons.py`. Found and read on 2026-12-25.

- **A source for every Kanton 10 law.** The Cantonal Court in Livno posts the canton's laws with their gazette pages, 83 laws from 1996 to 12/26, without a subscription: list
  `https://vstv.pravosudje.ba/vstvfo/H/10/kategorije-vijesti/117919/117920/118542`, as JSON `https://portalfo1.pravosudje.ba/vstvfo-api/news-categories//news?insId=10&categoryId=118542&rowStart=1&rowEnd=50&lang=H`
  (then 51 to 100), files `…/vstvfo-api/vijest/download/<id>`. Some have a text layer, others are scans.
- **Where the text is.** Article 161340 of that list, file `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/164066` (40 pages, SHA-256 0e417ab0…), with a text layer. It also has the earlier law and its amendments (6/13, 8/13, 7/18, 6/21).
- **Amendment check.** The court's list, with laws up to 12/26, names no later act on it. The newest capture of the Ministry's folder (14. 7. 2026) still holds the earlier law alone.
- Leads: `documentation/leads/mh-1677-kanton-10-weapons.md`.

**Met on the way** in the same list: 13/00 amending the local self-government law (id 160770, a scan; first page looked at), so the gap of MH-1379 (`canton-10.md`) was closed in MH-1685. Two laws of 10/26
that amend the laws on internal affairs and on police officials: applied in MH-1686 (below).

## Kanton 10: internal affairs laws, amendments of 10/26 (MH-1686)

Recipe: `scripts/corpus/hbz_internal_affairs.py` with `hbz_internal_affairs_amendments.py`; transcription in `scripts/corpus/transcribed/`, edit lists
`scripts/corpus/amendments/canton-10-<slug>.json`. Read on 2026-12-25.

| Amending law | Gazette | File | Edits |
|---|---|---|---|
| Zakon o izmjenama i dopunama Zakona o policijskim službenicima Kantona 10 | 10/26 of 18. 8. 2026, pp. 1051–1053, Broj: 01-02-27.2/26; in force 26. 8. 2026 | `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/166605`, SHA-256 4946602a… | 22: čl. 64, 65, 76, 86, 89, 92, 96, 98, 107, 116, 119, new čl. 119a |
| Zakon o izmjeni Zakona o unutarnjim poslovima Kantona 10 | 10/26, Broj: 01-02-28.2/26; in force 26. 8. 2026 | `…/download/166690`, SHA-256 0ffc7c8d… | 1: čl. 37 item h) |

- **How the text was read.** Both files are page images without a text layer (662 × 936 pixels a page), transcribed by hand. Slips are kept; how unclear clauses were read
  (čl. 76, 89, 107, 119) is in `meta.json` notes.
- **The base.** vladahbz.com now answers with a challenge page; the issue 11/23 came from the Wayback Machine, the same file as in MH-233 (SHA-256).
- **The court's list against `corpus/`** (2026-12-25). The 22 Kanton 10 acts then in `corpus/` were compared with it: of the 20 laws only these two lacked an amendment the list names. The two decrees
  (accessibility; admission to public-sector employment) are not on it, since it has laws only. It is the amendment check for 2026, whose issues need a subscription.

## Kanton 10: base for police salaries, 2024 to 2026 (MH-1842)

Recipe: `scripts/corpus/hbz_budget_execution.py`. On 2026-12-25 `vladahbz.com` answered with a bot check, which was not worked around, and the Internet Archive was offline (503). The issues were read from the copies earlier issues
had downloaded from the Government's free archive (to 10/25).

| Act | Gazette | Status |
|---|---|---|
| Budget execution law for 2024 (380 KM, point 1,00) | 2/24 (27. 2. 2024, item 88) | **Ingested** |
| Its amendments | 8/24, 1/25 | **Applied**; the base is not touched |
| Budget execution law for 2025 | 1/25 | **Read**, not ingested: čl. 21 names no amount and refers to the police pay law čl. 8 |
| Agreement with the police union on the base for 2025 | only its amendment, 3/25 (item 89) | **Not found**: the agreement itself is not in the free issues |
| Amendments of the police pay law | 9/25 | **Read**: no change to the base |
| Agreements of the school unions, 460 KM | 10/25 | Read; not the police |
| Anything of 2026 | the issues of 2026 need a subscription | **Not found**; follow-up: MH-1853, then MH-1862 |

## Kanton 10: police pay base 2025 and 2026, second search (MH-1862)

**No official text was reached; nothing ingested.** Searched on 2026-12-25.

- **Which issues**: a web search shows the contents list of a commercial database (not opened) with a 'Sporazum o utvrđivanju osnovice za obračun plaće za 2026. godinu' in Narodne novine HBŽ **2/26** of 22. 1. 2026 and one for 2026 beside a
  conclusion of the Government in **10/25** of 26. 11. 2025 (the agreements of the school unions, read in MH-1842). By press reports the base of 460 KM covers civil servants, employees and police officers for the whole of 2026; 490 KM
  applies from 1. 8. to 31. 12. 2026. The reports conflict on the police: one says that the union of the ministry's employees asked for 520 KM and did not sign, another that it accepted 490 KM and signed. The first reports are of about 10. 8. 2026, so the agreement on 490 KM
  is in an issue of August 2026 or later: **not known which**.
- **vladahbz.com**: a bot check again ('One moment, please...'), not worked around.
- **Internet Archive**, list of the site's PDF files captured since January 2025 (585): no issue of 2025 or 2026. A new folder, `sadrzaj/dokumenti/narodne-novine/<year>/`, was captured in October 2026 with issues of 1996 to 2020 only. The archive answers now and then.
- **To obtain**: 3/25 (item 89) and the issue with the agreement for 2025, 2/26, and the one with the agreement on 490 KM (August 2026 or later).

## Kanton 10: laws on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. Files: the gazette pages that the Cantonal Court in Livno posts in its list of cantonal laws, `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/133139` (mirno okupljanje) and `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/133137` (javne priredbe), with a text layer; the forms in the annexes are pictures, transcribed in `scripts/corpus/transcribed/`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o mirnom okupljanju | 5/24 (9. 7. 2024, pp. 349–357) | **Ingested**, as published |
| Zakon o javnim priredbama | 5/24 (pp. 358–364) | **Ingested**, as published |
| Zakon o javnom okupljanju | 8/14 | Not ingested: ended by Zakon o mirnom okupljanju čl. 33 |

Amendment check (2026-12-25): the court's list, which has laws up to 12/26, names no later act. The gazette's issues are not free online and were not searched. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 144 (assembly) and 110 (events), MH-2031; conventions: `corpus/conventions/misdemeanours.md`.
