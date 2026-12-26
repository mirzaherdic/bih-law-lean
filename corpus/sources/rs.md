# Sources: Republika Srpska

Records of the sources of particular acts of Republika Srpska (`rs`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/rs--criminal-law.md`: juvenile justice (the Criminal Code is below).
`corpus/sources/rs--finance.md`: taxes, banking, companies, procurement and concessions.
`corpus/sources/rs--health-and-pensions.md`: health insurance and pensions.
`corpus/sources/rs--property-and-planning.md`: property, inheritance, agricultural land, spatial planning.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| RS ZOUP čl. 37a (66/18) | Single administrative point (Vlada Republike Srpske) | Not found | **Not available**: Službeni glasnik RS needs a subscription (no free act lists), vladars.rs is unreachable and its archived Ministry of Administration and Local Self-Government files (Wayback CDX, `/Ministarstva/muls/`) hold none; web searches find only Serbia's 2023 decree of a similar name |
| RS ZOUP čl. 276v (66/18) | Manner of reporting administrative cases (ministry for administration) | Not found | **Not available**, as above |

## Law on obligations (MH-2320)

Read on 2026-12-26; built by `scripts/corpus/rs_brcko_obligations.py --only rs`. No text of the law published by a body of BiH was found.

| Text | Source | SHA-256 | Use |
|---|---|---|---|
| SFRJ law to 57/89 with SRJ 31/93, ekavian | Anti-Corruption Council of the Government of Serbia: `http://www.antikorupcija-savet.gov.rs/Storage/Global/Documents/zakoni_pdf/Zakon%20o%20obligacionim%20odnosima.pdf` | `6bb8b53ddf74b3c6e8cb865c7297ca8c8dc43c022276e2f5c33f45c44b1ee635` | **the base text**: RS 17/93 made the changes of SRJ 31/93 (compared article by article) |
| RS 74/04 (čl. 40 st. 3) | National Assembly, page of the adopted law: `https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-dopunama-zakona-o-obligacionim-odnosima` | page | applied |
| to RS 3/96, annotated by a lawyer | `https://advokat-prnjavorac.com/zakoni/Zakon-o-obligacionim-odnosima-FBiH-RS.pdf` | `a0b87996d8d12776702305dc83462a9a61df69542ee555325e4737946d7d5c3d` | compared only: its notes quote RS 17/93 and 3/96 |
| to RS 74/04, unofficial | `https://anwalt-bih.de/zakon-o-obligacionim-odnosima-republike-srpske/` | page | compared only, word by word |

- **Amending acts** (dates from the gazette's free act lists, `https://online.slglasnik.org/sr/propisi/<n>-<year>`): 17/93 (22. 9. 1993), 3/96 (27. 2. 1996), 39/03 (3. 6. 2003), 74/04 (18. 8. 2004). 37/01 (3. 8. 2001), which some lists add,
  is the Zakon o zaštiti od klevete. **Not found**: the text of 39/03 (evidently čl. 437 and 438) and the gazette pages of 17/93 and 3/96.
- **Search for later amendments** (2026-12-26): the act lists of every issue of 1992-2008, 2013-2015 and 2020-2022 were read by title with `gazette_toc.py`; where it finds no act on an early page, the page's text was searched for 'облигац'. No other
  amendment. Issues 30/99 and 38/00 have no list. For the other years (2009-2012, 2016-2019, from 2023) the check is the National Assembly's register of adopted laws (`https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=obligacionim`), which has 74/04 alone.
  `gazette_toc.py` reports many early issues as UNCHECKED although the page has the list (17/93 and 3/96 among them): search the cached pages.

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| RS Zakon o radu čl. 35 st. 8 | Правилник о обрасцима уговора о раду (Minister of Labour) | Službeni glasnik Republike Srpske 9/22 (repeals 77/18). The Ministry's list links `Pravilnik-Ugovor-o-radu-2022.pdf`; a letterhead PDF is also indexed at the Ministry's `Documents/` path (Cyrillic filename) | **Not ingested** (MH-257). vladars.net and vladars.rs do not answer from the runner, and the Wayback Machine has no capture of either PDF (CDX, 2026-12-14). The act is four articles plus three contract forms; the forms would not be ingested. A commercial consolidation was not used |
| RS Zakon o radu čl. 47 st. 2 | Правилник о регистрацији уговора о раду ван просторија послодавца и уговора о раду кућног помоћног особља | Službeni glasnik Republike Srpske 18/16 | **Ingested** from the Ministry's gazette page (Wayback Machine) |
| RS Zakon o radu čl. 67 st. 8 | Правилник о вођењу евиденција о присуству радника на раду | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); attendance form not on the posted pages |
| RS Zakon o radu čl. 103 st. 2 | Правилник о пословима на које не може бити распоређен млађи радник | Službeni glasnik Republike Srpske 86/16 | **Ingested** (Wayback); annex of hazards not on the posted page |
| RS Zakon o radu čl. 119 st. 6 | Pravilnik on the medical certificate of temporary inability to work (Minister of Health) | Health ministry, not the labour ministry's list | Left to a health-insurance sweep |
| RS Zakon o radu čl. 126 st. 5 | Правилник о садржају писменог обрачуна плате | Službeni glasnik Republike Srpske 18/22, amended 65/22 | **Ingested** (Wayback); 65/22 applied (1 edit); form not ingested |
| RS Zakon o radu čl. 212 st. 2 | Правилник о упису синдикалних организација и удружења послодаваца у Регистар | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 255 st. 2 | Правилник о регистрацији колективних уговора | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 260 st. 1 | Правилник о радној књижици | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |

## Education bylaws (MH-143)

The Ministry's PDFs are its own copies of the signed acts (a cover page, the act, its signature, then forms and the
explanatory statement), with a clean Cyrillic text layer; they are not gazette pages, and the gazette texts (login
needed) could not be compared. The Ministry's page still links some acts the gazette lists as replaced, so each act's
currency was checked in the act lists, not on the page.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Minister; Zakon o srednjem obrazovanju i vaspitanju čl. 78 st. 11) | 24/19 | Ministry's copy | **Ingested** (48) |
| rs | Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем (čl. 108 st. 5) | 24/19 | Ministry's copy | **Ingested** (25) |
| rs | Правилник о упису и начину полагања испита ванредних ученика (čl. 98 st. 5) | 98/19 | Ministry's copy | **Ingested** (15) |
| rs | Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца (čl. 46 st. 5) | 5/24 (the earlier rulebook 65/19, 12/21 is not repealed by name) | Ministry's copy | **Ingested** (20); form not ingested |
| rs | Правилник о поступку спровођења стручно-педагошког надзора у средњој школи (čl. 166 st. 4) | 6/21 | Ministry's copy | **Ingested** (13) |
| rs | Правилник о садржају и начину полагања матурског испита у гимназији (čl. 80 st. 12) | 34/25 | Ministry's copy | **Ingested** (37) |
| rs | Правилник о стандардима рада наставника и стручних сарадника у средњој школи (čl. 105 st. 6) | 75/23 | Ministry's copy | **Ingested** (13); Прилог 1 not ingested |
| rs | Правилник о упису ученика у први разред средњих школа (čl. 63 st. 12) | 31/19, amended 36/25 and 36/26 | Ministry's copy of 31/19 only; the two amending rulebooks were not found (Ministry's folders, web search) | **Not ingested** (it would be out of date) |
| rs | Правилник о полагању стручног испита у средњој школи (čl. 112) | 66/21 (it replaced 26/19), amended 89/26 | The Ministry posts only the 2019 rulebook (26/19), labelled as current | **Not ingested** (66/21 and 89/26 not found) |
| rs | Правилник о садржају и начину вођења Регистра средњих школа (čl. 23 st. 4) | 70/23 | Ministry's copy without number and date in its signature line (an unsigned version) | Not ingested |
| rs | Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама, … у музичким школама; Правилник о условима и поступку избора и разрјешења директора средње школе (8/24); Правилник о садржају и начину вођења документације … у средњој школи (58/24 amends it); Правилник о 40-часовној радној седмици у средњој школи (three amendments); Правилник о нормативима и стандардима за финансирање средњих школа (with a correction); Уредба о педагошким нормативима за средње образовање и васпитање; Правилник о стручним профилима и звањима наставника … у гимназији (mostly a table) | 34/25 and others | Ministry's page (most) | Left for the follow-up issue |
| rs | Bylaws of the Zakon o osnovnom vaspitanju i obrazovanju 81/22 (e.g. директора основне школе 70/23, школског одбора 72/23, наставни план и програм 74/23, 77/24, 112/25, стручни испит у основној школи 103/26) and of the Zakon o visokom obrazovanju 67/20 | 2023–2026 | The Ministry's folders hold mostly the bylaws of the repealed primary law 44/17 and of the old higher-education law; higher education moved to the Ministry for Scientific-Technological Development and Higher Education | Left for the follow-up issue |

## Preschool and adult education laws (MH-418)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o obrazovanju odraslih (111/21; repealed 59/09, 1/12) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-obrazovanju-odraslih-0` (`Zakon. o obrazovanju odraslih_la.zip`, DOCX; `--word-numbering`). Gazette page 11 of 111/21 (čl. 50 st. 2–55) in the RS Ministry of the Interior's PDF of the Zakon o dopunama Zakona o republičkoj upravi (mup.vladars.rs, Wayback 20240714110116); the Ministry of Education and Culture's copy of the law (vladars.rs `PAO/PublishingImages/Pages/Srednje_obrazovanje/Закон о образовању одраслих.pdf`, Wayback 20260113134836, 7 pages) has no text layer and no filled outlines `render_outlines.py` can draw | **Ingested** (MH-418); čl. 1 to čl. 50 st. 1 not checked against the gazette |
| rs | Zakon o predškolskom vaspitanju i obrazovanju (100/25, 59/26; 100/25 replaced the law 79/15, 63/20, 64/22) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-predskolskom-vaspitanju-i-obrazovanju-0` (`lat_zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip`; Cyrillic `/ci/…/zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip`), both legacy `.doc`, and 59/26 (`/akti/javna_rasprava/Zak o izmj i dop Zak o predskol vaspit.zip`, DOCX). Gazette page of 100/25 (issue pages, Cyrillic, text layer): Savez sindikata RS, `savezsindikatars.org/wp-content/uploads/2026/07/zakon-o-predskolskom-25.pdf` (the file moved from `/2025/11/`; the site's WordPress media list, `/wp-json/wp/v2/media?search=predskol`, finds it); its text layer runs the words of three lines together (`rs_education` `layer_fixes`). The Ministry's copies on vladars.rs (`PAO/PublishingImages/Pages/Predskolsko_Obrazovanje/`) are unreachable, not in the Wayback Machine for 2025–2026, and Save Page Now fails on them. No gazette page of 59/26 was found | **Ingested** (MH-423): `scripts/corpus/rs_education.py`, the .doc's 142 Word list numbers taken from the gazette page (the same numbers the .doc's own list tables give, read as a check in MH-423), 3 words and 2 commas corrected to the gazette; 59/26 checked against its adopted text only |

## Education bylaws, part 2 (MH-420)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама (čl. 80 st. 12) | 34/25 | Ministry's copy (page 'Средње образовање', Wayback) | **Ingested** (36: the copy numbers čl. 1–37 and has no 'Члан 21.'; čl. 26 cites čl. 21, LINT-00071) |
| rs | Правилник о садржају и начину полагања матурског испита у музичким школама (čl. 80 st. 12) | 34/25 | Ministry's copy | **Ingested** (34) |
| rs | Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних исправа у средњој школи (čl. 151 st. 5) | 71/19, amended 58/24 | Ministry's copies of both | **Ingested** (37), 58/24 applied (10 edits); forms not ingested |
| rs | Правилник о упису ученика у први разред средњих школа (čl. 63 st. 12) | 31/19, amended 36/25 and 36/26 (act lists) | Ministry's copy of 31/19 only; no copy of 36/25 or 36/26 in the Ministry's folders (CDX), on its pages, on rpz-rs.org or found by web search | **Not ingested** (it would be out of date) |
| rs | Правилник o полагању стручнoг испита у средњој школи (čl. 112) | 66/21 (it replaced 26/19), amended 89/26 (act lists) | The Ministry posts only 26/19 (labelled current); its exam page (capture of 1 October 2026) links schedules and decisions, not the rulebook; no copy found elsewhere | **Not ingested** (neither 66/21 nor 89/26 found) |
| rs | Правилник о условима и поступку избора и разрјешења директора средње школе | 8/24 (act lists) | Not linked on the Ministry's page; no copy in its folders or found by web search | **Not ingested** (not found) |
| rs | Правилник о садржају и начину вођења Регистра средњих школа (čl. 23 st. 4) | 70/23 (act lists) | Ministry's copy without number and date in its signature line (an unsigned version); no signed copy or gazette page found | **Not ingested** |
| rs | Правилник о условима и поступку избора и разрјешења директора основне школе; Правилник о раду и поступку избора и разрјешења чланова школског одбора (Zakon o osnovnom vaspitanju i obrazovanju 81/22) | 70/23; 72/23 (act lists) | The Ministry's page 'Основно образовање' (capture of 12 August 2025) links PDFs of both titles (which versions they hold could not be read); vladars.rs refuses connections and the Wayback Machine holds no copy of either PDF (CDX and its availability API) | **Not ingested** (not readable); the other primary bylaws it links are of the repealed law 44/17 or older |
| rs | Правилник о 40-часовној радној седмици у средњој школи (82/21; amended 74/22, 70/23, 80/25); Правилник о нормативима и стандардима за финансирање средњих школа (109/23; Исправка 5/24); Уредба о педагошким нормативима за средње образовање и васпитање | — | Ministry's page (copies of most) | Not in this issue's list; ingested by MH-427 (below) |

## Education bylaws, part 3 (MH-427)

The RS secondary-school bylaws the Ministry of Education and Culture posts with their amendments, which MH-420 left
(above); recipe `scripts/corpus/education_bylaws.py`. Searched on 2026-12-16: the Ministry's page 'Средње образовање'
(`mpk/PAO/Pages/Srednje_obrazovanje.aspx`, Wayback capture of 13 January 2026), which links all seven files; the Wayback
Machine's CDX for each file on vladars.rs and www.vladars.net (one capture each on vladars.rs, of 13 January 2026; the
base rulebook and 74/22 also on www.vladars.net, 2023); and the act lists of Službeni glasnik Republike Srpske 2010–2026
(`gazette_toc.py --gazette rs`, patterns '40-CASOVN', '40 CASOVN', 'FINANSIRANJE SREDNJIH', 'NORMATIV.*SREDNJ', 'PEDAGOSKIM
NORMATIVIMA' for 2015–2026 and 'PEDAGOSKIM NORMATIVIMA', 'PEDAGOSKIM STANDARDIMA', '40-CASOVN', 'FINANSIRANJ.*SREDNJIH' for
2010–2014; issues listing no act with no conclusive PDF unchecked: 2010/045, 048, 051, 130, 2012/050, 080, 108, 2014/039,
105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104). vladars.rs refuses connections from the
runner, so only archived copies could be read.

The two rulebooks are the Ministry's own copies of the acts (a cover page, cut off; the financing rulebook also its
explanatory statement, cut off), with a Cyrillic text layer; not gazette pages. The Uredba's file is a copy of the gazette
pages themselves, printed with 'Microsoft: Print To PDF', every glyph drawn as an outline in blocks of whole words (so
`outline_text.py`, which needs one glyph per block, does not read it) and no text layer; it was transcribed by hand from
renderings (`render_outlines.py`, `scripts/corpus/transcribed/`), not machine-checked.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о 40-часовној радној седмици у средњој школи (Minister; Zakon o srednjem obrazovanju i vaspitanju čl. 114 st. 4) | 82/21, amended 74/22, 70/23, 80/25 (act lists: 10. 9. 2021, 5. 8. 2022, 8. 8. 2023, 16. 9. 2025) | Ministry's copies of all four (page 'Средње образовање', Wayback); the copy of 70/23 is unsigned ('Број: МИНИСТАР Датум:', no number or date) | **Ingested** (26, čl. 13 deleted by 74/22), the three amendments applied (15 edits). Article headings written 'Члaн' with a Latin 'a' (three of them open a page, which `pdf_text.py` would drop as running headers): read with `latin_a_lines` and corrected; the other 1 056 mixed-script words kept as published and counted in the notes |
| rs | Правилник о нормативима и стандардима за финансирање средњих школа (Minister; čl. 158 st. 7) | 109/23 (19. 12. 2023), Исправка 5/24 (19. 1. 2024) | Ministry's copies of both; the rulebook's copy is unsigned (no number or date) but has '3.' in čl. 11 st. 1–3 where the Исправка says the published text has it, so it is the published text | **Ingested** (38), the Исправка applied (3 edits) |
| rs | Уредба о педагошким нормативима за средње образовање (Government; Zakon o srednjem obrazovanju i vaspitanju 74/08 čl. 14 st. 4) | 4/11 (21. 1. 2011); no amending act and no new decree in the act lists 2010–2026 | Gazette pages 1–2 posted by the Ministry (the file named '… за средње образовање и васпитање') | **Ingested** (16), transcribed by hand. Still applied: the 2018 law requires a new Уредба о педагошким нормативима за средње образовање и васпитање (čl. 16 st. 2, čl. 172 st. 1) and until then applies bylaws of the law 74/08 not contrary to it (čl. 175); none was adopted. The tables of norms (čl. 10, 11 st. 2) were left for a separate publication, not in the gazette |
| rs | Уредба о педагошким стандардима за средње образовање (Government) | 5/10, amended 76/11, 70/13, 120/14 (act lists) | Not looked for (named in čl. 3 st. 2 of the Uredba above) | Not ingested: outside this issue |

## Sports law (MH-433)

Not a domain sweep: the RS Zakon o sportu was read for candidate BIH-0151 (the RS bylaw 48/24 čl. 38 st. 2 refers to "закон
којим се уређује област спорта"). Searched on 2026-12-16: the National Assembly of RS's adopted laws (`combine=sportu`: this
law, 79/20, and 73/08, an amending law of the earlier law 4/02) and the act lists of Službeni glasnik Republike Srpske
2020–2026 (`gazette_toc.py --gazette rs --match SPORT --match SPORTIST`; unchecked issues 113/20, 3/21, 116/22, 74/24, 104/24).

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o sportu Republike Srpske (79/20; repealed the law 4/02, 66/03, 73/08, 102/08) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-sportu-republike-srpske` (`Pr zakona o sportu RS - lat_la.zip`, DOCX, Word list numbering; the Cyrillic `… - cir_ci.zip` is a legacy .doc). Gazette page of 79/20 (the issue's pages with the act, Cyrillic, text layer): High Judicial and Prosecutorial Council of BiH, `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/88052` ('Zakon o sportu RS-79-2020.pdf'), found by a web search | **Ingested** (MH-433), `scripts/corpus/rs_sport.py`; 44 corrections to the gazette; norms for the athletes' and health-care provisions only (`norms_partial`) |
| rs | Правилник о здравственој заштити спортиста (47/21, 24. 5. 2021; Minister of Health and Social Protection with the consent of the Minister of Family, Youth and Sport, under the law's čl. 121; repealed the rulebook 28/02) | The whole issue 47/21 (24 pages, Cyrillic, text layer; PDF created 24 May 2021) as posted by the Sportski savez Republike Srpske, the sports association of the Republic: `ssrepublikesrpske.org/files/broj_47_21.pdf`, found by a web search (MH-439, 2026-12-17). Not a government site: the Ministry of Family, Youth and Sport posts the rulebook's pages on vladars.net (`mpos/Documents/Правилник о здравственој заштити спортиста_237941966.pdf`, its first page headed '8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 47 24.5.2021. 889' as a web search indexes it, the header of page 8 of the association's file), but vladars.net refuses connections from the runner (also to a web-fetch agent) and the Wayback Machine has no capture of that file or of any other copy in the Ministry's folders (`mpos/`, `MZSZ/`, CDX read 2026-12-17). Also searched: the Ministry of Health's folders (`MZSZ/Documents`, `MZSZ/dokumenti/Documents`, Wayback), the JZU Zavod za medicinu rada i sporta Republike Srpske (`medicinaradaisporta.net`, pages 'Regulativa' and 'Dokumenti': they link only to a commercial database), the gazette's own notice of the issue (`slglasnik.org`, act list only; issue PDFs need a login). Amendments: act lists 2021–2026 (`gazette_toc.py --gazette rs --match SPORTIST`): none | **Ingested** (MH-439), `scripts/corpus/rs_sport_bylaws.py` (SHA-256 of the issue's PDF checked); 16 articles, 54 norms |

## RS Criminal Code, chapters for BIH-0318 (MH-584)

Not a domain sweep: the RS Krivični zakonik was read for candidate BIH-0318 (which offences of violence against a child fall
outside the groups of the RS Zakon o srednjem obrazovanju i vaspitanju čl. 102 st. 4). Only six chapters are ingested
(meta.json `excerpt`; `rs_education.build` option `chapters`). Searched on 2026-12-18: the National Assembly's adopted laws
(`combine=Krivičnog zakonika`, `combine=Krivični zakonik`, `combine=prestanku važenja`), the act lists of Službeni glasnik
Republike Srpske 2017–2026 (`gazette_toc.py --gazette rs --match KRIVICN --match "USTAVNOG SUDA"`; unchecked issues 55/18,
110/18, 113/20, 3/21, 116/22, 74/24, 104/24), and the Constitutional Court of RS's search form (`Odluke.aspx`, keyword
'Кривичног законика'; an ASP.NET postback: its hidden fields are posted back with `TBKeyword`). The court's PDFs
(`/database/pdf/U-NN_YY.pdf`) exist for older decisions (U-69/17) but answer 404 for the 2023–2025 ones; their decision
pages (`Odluke.aspx?…&odluka=N&odldet=M`) print the full text. The gazette's PDF editions (`online.slglasnik.org/sr/propisi/<n>-<year>/pdf/sr`)
need a login.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Krivični zakonik Republike Srpske (64/17, 104/18 U-69/17, 15/21, 89/21, 73/23, 105/24 U-73/23, 19/25, 31/25, 85/25 U-77/24, 92/25, 25/26, 78/26) | National Assembly, `/la/akti/usvojeni-zakoni/krivicni-zakonik-republike-srpske` (`Krivicni zakonik Republike Srpske_la.zip`, a legacy .doc; Word list numbers lost); amending laws on their law pages (15/21, 73/23 Latin DOCX; 31/25 Cyrillic though named `_la`; 89/21, 19/25, 25/26 under `usvojeni_zakoni/la/`, 78/26 under `javna_rasprava/`). 92/25 is the Zakon o prestanku važenja zakona (`usvojeni_zakoni/la/zakon_o_prestanku_vazenja_zakona.zip`), which repeals 19/25 among other laws. Base text compared with the **Prosecutor's Office of BiH's Cyrillic copy** (`tuzilastvobih.gov.ba/files/docs/Krivicni_zakonik_Republike_Srpske_64_17_s.pdf`; needs a browser User-Agent and `Accept` header, else 406), a typed copy, not gazette pages: the same word for word with case and punctuation. Constitutional Court: U-69/17 (`/database/pdf/U-69_17.pdf`; čl. 2, 56), U-73/23 (`Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1680&odldet=5023`; čl. 190 st. 6 in part), U-77/24 (`…odluka=1762&odldet=5269`; čl. 46a st. 3) | **Ingested in part** (MH-584), `scripts/corpus/rs_criminal_code.py`: GLAVA XI, XII, XIV, XV, XVI, XXV (63 articles), with 15/21, 73/23, 31/25 and U-73/23 applied (28 edits); the other amending acts touch only chapters left out. Norms for čl. 123 st. 1 tač. 7, 131, 132, 187, 190 (`norms_partial`) |

## Non-contentious procedure law (MH-440)

The RS Zakon o vanparničnom postupku, parent law of the Ministry of Justice's Pravilnik on the register of wills (6/26, čl.
207 st. 3; found in MH-434) and, through it, of the Notary Chamber's fee decision 35/26. Recipe:
`scripts/corpus/rs_noncontentious.py` (rs_education.build). Searched on 2026-12-17: the National Assembly of RS's adopted laws
(`combine=vanparničnom`: five law pages, the law, three amending laws and the 74/05 amendment of the 1989 law); the Ministry of
Justice of RS's folder `mpr/Documents/` in the Wayback Machine (the CDX list MH-399 made); the High Judicial and Prosecutorial
Council's portal (downloads 18127 and 17285, typed copies posted by courts); act lists of Službeni glasnik Republike Srpske
2009–2026 (`gazette_toc.py --gazette rs --from 2009 --to 2026 --match VANPARNI`; 2 179 issues, the 19 inconclusive ones named in the act's notes).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o vanparničnom postupku (National Assembly) | 36/09, 91/16, 16/23, 27/24 | Assembly ZIPs: 36/09 `Zakon_o_vanparnicnom_postupku_0.zip` (legacy .doc, paragraph and section numbers kept as Word list numbering), 91/16 `Zakon o izmj i dop Zakona o van postupku_la.zip` (.doc; 'lj'/'nj' typed with a Cyrillic 'ј'), 16/23 `Zak o izmj Zakona o vanparnicnom postupku_la.zip` (DOCX), 27/24 `lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip` (.doc; zero-width non-joiners in 'd‌jeteta'). No gazette page found; the base text was compared with the Ministry of Justice of RS's Cyrillic PDF of the law as adopted (`vladars.net/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/zakon o vanparnicnom postupku.pdf`, Wayback Machine capture of 23 May 2012, the same file through February 2024): the same token for token once its paragraph and section numbers were put back. The courts' typed copies on the judicial portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/18127`: 36/09; `…/17285`: with 91/16) are edited (not the text) but agree with the 91/16 edits as applied. The Assembly's pages date 16/23 and 27/24 three to seven days after the act lists (20. 2. 2023, 26. 3. 2024); the act lists' dates are taken | **Ingested** (270 articles, 74 edits; 704 norms, coverage complete) |
| rs | Constitutional Court decisions on the law | — | Act lists name decisions by number only; a web search and the citations in 91/16, 16/23, 27/24 and the rulebook 6/26 name none | None found (not conclusive) |

## Rulebook on election to academic titles (MH-484)

The RS Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања, the rulebook the
minister adopts under the Zakon o visokom obrazovanju čl. 87 st. 1 and from whose entry into force čl. 138 st. 3 applies the
law's minimum conditions for election (čl. 81–85). Recipe: `scripts/corpus/education_bylaws.py` (the act `pravilnik-o-uslovima-za-izbor-…`).
Searched on 2026-12-17: act lists of Službeni glasnik Republike Srpske 2020–2026 (`gazette_toc.py --gazette rs --from 2020
--to 2026`, patterns 'IZBOR U NAUCNO', 'SARADNICKA ZVANJA', 'IZBOR U ZVANJ', 'KATEGORIZACIJ.*CASOPIS', 'VISOKOM
OBRAZOVANJU'; 850 issues, not conclusive: 2020/113, 2021/003, 2022/116, 2024/074, 104); web searches for each title (Latin and
Cyrillic) and gazette number; the Wayback Machine's CDX for the Ministry's folder (`…/Ministarstva/mnrvoid/`: 14 captures,
none of the rulebooks; the Archive answered 'Temporarily Offline' to part of the requests). vladars.rs was not tried again
(it refuses the runner, MH-420).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (first rulebook; Minister for Scientific-Technological Development, Higher Education and Information Society) | 2/22 (17. 1. 2022) | Only a copy in the style of a commercial consolidation ('("Сл. гласник РС", бр. 2/2022)', no enacting sentence or signature) on the site of the University of Bijeljina (ubn.rs.ba), not an official source; its čl. 9 there reads 'ступа на снагу осмог дана од дана објављивања' | **Not ingested** (no official copy); repealed by 69/23 čl. 40 |
| rs | Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (Minister; Zakon o visokom obrazovanju čl. 87 st. 1) | 69/23 (2. 8. 2023) | Gazette pages of issue 69/23 (acts 1702–1707, text layer) posted by the Faculty of Orthodox Theology of the University of East Sarajevo (`bogoslovski.ues.rs.ba/wp-content/uploads/2024/02/Sluzbeni-glasnik-RS-69-23-…pdf`) | **Ingested** (41), 53/24 applied (4 edits) |
| rs | Правилник о измјенама и допунама Правилника о условима за избор … (Minister for Scientific-Technological Development and Higher Education) | 53/24 (18. 6. 2024) | The Ministry's signed copy (number and date) posted by the University of East Sarajevo (`ues.rs.ba/wp-content/uploads/2025/09/13.1.-Pravilnik-o-izmjenama-izbor-u-zvanja.pdf`); no gazette page found | Applied to 69/23 |
| rs | The same acts in English and a consolidated text of 69/23 with 53/24 | — | University of East Sarajevo (translations, 2026) and ubn.rs.ba (consolidation in the style of a commercial database) | Not used as text; the ingested text was compared with the ubn.rs.ba consolidation word for word only to look for reading errors (it agrees except where that copy drops the hyphen of a compound broken at a line end) |

## Texts for education candidates BIH-0317, BIH-0318, BIH-0320 (MH-580)

Recipe: `scripts/corpus/rs_education_witnesses.py`. Searched on 2026-12-18.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o zapošljavanju stranih državljana i lica bez državljanstva | 24/09, 117/11, 56/22 | National Assembly adopted texts of 24/09 and 56/22 (legacy .doc in ZIPs); 117/11 has no Assembly page and was read from the copy of its gazette page in FAOLEX (faolex.fao.org/docs/pdf/bih205511.pdf, UN FAO, free), the only copy found, which 56/22 confirms | **Ingested** (MH-580), 18 articles, 76 norms |
| Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и средњим стручним школама | 29/12, 80/14, 83/15 | gazette pages linked from the Ministry of Education and Culture's page 'Средње образовање' (vladars.rs, through the Wayback Machine; the CDX of `…/Ministarstva/mpk/` from both hosts) | **Ingested** (MH-580): articles and Prilog 2–14; Prilog 1 not ingested |
| Krivični zakonik Republike Srpske | 64/17 … 78/26 | Assembly adopted texts (64/17 and amendments, 92/25 not found); BiH Prosecutor's Office copies (tuzilastvobih.gov.ba) | **Not ingested** here: about 410 articles with ten amending laws and Constitutional Court decisions, too big for this issue; filed as MH-584, which ingested GLAVA XI, XII, XIV, XV, XVI and XXV (see "RS Criminal Code, chapters for BIH-0318 (MH-584)"; 92/25 is the Zakon o prestanku važenja zakona) |

Notes for later sessions:

- vladars.rs and vladars.net do not answer from the runner. The Internet Archive was offline for part of the session (HTTP 503); retrying after a few minutes worked.
- The 29/12 gazette pages draw the annexes in TrueType subsets whose /ToUnicode tables give glyph names ('/g617') instead of letters. The fonts' /Differences name the glyphs by Times New Roman glyph id: g570–g633 = А–я, g556–g569 = U+0401–U+040E, g634–g648 = U+0451–U+045F. `rs_education_witnesses.glyph_names_fixed` rebuilds the tables, checked on words such as ЗАНИМАЊЕ, ГЕОЛОГИЈА, ЖЕЉЕЗНИЧКОГ. Other RS gazette pages of 2010–2013 may need the same reader.
- The profiles rulebook that Zakon o srednjem obrazovanju i vaspitanju 41/18 čl. 104 st. 12 calls for, for technical and vocational schools, was not found: not on the Ministry's page (capture of 7 August 2025) and not in the act lists 2017–2026. The rulebook on profiles 'наставника, стручних сарадника и васпитача' (77/09, 86/10, 25/14, 76/15) and those for the gymnasium (34/15, 83/15; 120/20) are other acts.
- The Assembly's list of adopted laws has no page for some laws: 117/11 of this act, and 92/25 of the Criminal Code. Check the gazette act lists (`gazette_toc.py`) before trusting the list.

## Citizenship law (MH-1761)

`scripts/corpus/rs_citizenship.py` (`--offline` uses `raw/`). Full URLs and checks in the act's `meta.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o državljanstvu Republike Srpske | 59/14 | **Ingested** (46 articles, 159 norms) from the National Assembly's adopted text, compared with the gazette pages (MH-1767) |
| Pravilnik o načinu pribavljanja dokaza u postupku za sticanje državljanstva RS prirođenjem i olakšanim prirođenjem | 86/14 | **Ingested** (13 articles and the form, 43 norms) from the gazette pages 3–5 (MH-1767) |
| Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva RS | 86/14 | **Ingested** (10 articles, 13 norms) from the gazette page 5 (MH-1767) |

- **Gazette page of 59/14** (MH-1767): the ministry's `muls/Documents/Zakon o državljanstvu Republike Srpske.pdf`, text layer, by the Wayback Machine. The adopted text agrees with it but for commas and
  small word forms (`meta.json`). čl. 13 st. 1 reads the same: emigrants must meet čl. 11 whole. The UNHCR's English translation (Refworld), which names only its points b and f there, is wrong.
- **Rulebooks 86/14** (MH-1767): `scripts/corpus/rs_citizenship_bylaws.py`. The ministry's files under `muls/PAO/PublishingImages/Pages/Splash/`, by the Wayback Machine, are 'Microsoft: Print To PDF' copies with
  the Cyrillic drawn as outlines: transcribed by hand, then every glyph checked against the outlines. The file whose name shortens 'држављ' has pages 3–5 whole; the one with the full name lacks page 5.
  Refworld's two entries hold a cover page only. No later amendment in the act lists 2014–2026.
- **Finding the ministry's files**: it keeps gazette pages in `/Ministarstva/muls/Documents/` and, since 2023, in the `Splash/` folder above (Cyrillic names, several dozen acts on administration, registers and
  citizenship). A CDX search by a Cyrillic word of the name finds nothing, as the names are percent-encoded: list the prefix `…/Ministarstva/muls` and decode it.
- **Same folder, not needed so far**: the state guarantee rulebook 7/14 (a scan) and the dual citizenship treaties with Croatia, Sweden and Yugoslavia.
- **Do not use**: `muls/media/Aktuelnosti/Documents/zakon o drzavljanstvu RS 1.pdf` on vladars.net is the repealed law of 1999 (35/99).

## Criminal procedure and execution of sanctions (MH-92)

- **Zakon o krivičnom postupku RS**, 53/12, 91/17, 66/18, 15/21. **Ingested** from the National Assembly's files of the adopted laws
  (`narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/`; full URLs in `meta.json`), 53/12 in Cyrillic, the amending
  laws in Latin. The Word file of 53/12 has no paragraph numbers in its text; they come from the Prosecutor's Office of BiH's copy of the gazette
  pages (`tuzilastvobih.gov.ba/files/docs/Zakon_o_krivicnom_postupku_RS_53_12.pdf`). The same office has 15/21 with a text layer and 91/17, 66/18 as scans.
- **Zakon o izvršenju krivičnih i prekršajnih sankcija RS**, 63/18, 55/23, 29/26. **Ingested** from the Assembly's files. OHR's English
  translation of 63/18 (`ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/RS_63-18.pdf`) served to check the numbering. The copy at
  advokat-prnjavorac.com is a web page, not the law.
- **Amendments**: no others in the act lists 2012–2026 (inconclusive issues in `meta.json`). 98/13 and 44/16 amend the earlier law on execution of sanctions.
- Recipe: `scripts/corpus/criminal_procedure_laws.py`. The bylaws under both laws were not looked for.

## Misdemeanour law (MH-98)

`corpus/rs/zakon-o-prekrsajima-republike-srpske`, built by `scripts/corpus/rs_misdemeanours.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o prekršajima Republike Srpske | 63/14 (18. 7. 2014) | Assembly's adopted text; gazette page, Ministry of Finance (`mf/Documents/Закон о прекршајима СГ 63-13.pdf`, Wayback Machine) |
| izmjene i dopune | 110/16 (22. 12. 2016), 100/17 (3. 11. 2017) | the same two kinds of source |
| izmjene i dopune | 90/23 (9. 10. 2023) | adopted text only; no gazette page found |

- **Constitutional Court of RS**: U-14/14 (36/15) and U-12/20 (19/21), `ustavnisud.org/OdlukeTxt.aspx?id=2261` and `3996` (the site needs
  the session cookie of its home page; one request at a time). Both provisions have since been deleted or replaced.
- **Amendment check**: act lists 2014–2026 (`gazette_toc.py --match PREKRSAJ`), to 124/26: no other amending law. 90/23 čl. 1 lists the earlier
  ones; of the later issues only 74/24 and 104/24 were not conclusive.
- **Bylaws seen in the act lists, not ingested** (MH-99): 72/14 (document on the rights of the accused and detained), 21/19 (misdemeanour
  records of the Register).

## Administrative disputes (MH-2316)

`corpus/rs/zakon-o-upravnim-sporovima`, built by `scripts/corpus/rs_administrative_disputes.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o upravnim sporovima | 109/05 (8. 12. 2005) | Assembly's adopted text (`zakon_o_upravnim_sporovima_0.zip`); Government's Cyrillic copy `www.vladars.net/pdf/zakon_o_upravnim_sporovima.pdf` (Wayback Machine, 15. 11. 2007) |
| izmjene i dopune | 63/11 (21. 6. 2011) | printed on the Assembly's law page itself, no file; most letters 'e' are the Cyrillic 'е' |

- The Government's copy is the text as promulgated, not a gazette page. A Latin one is beside it (`…_lat.pdf`), not used.
- **Amendment check**: act lists 2005 to 124/26 (`gazette_toc.py --match 'UPRAVNIM SPOROVIMA' --match 'UPRAVNOM SPORU'`): no other amending law; 32 issues list no act and were not conclusive (`meta.json`).

## RS Criminal Code, the whole act (MH-2314)

Replaces the excerpt of MH-584 (above: sources of the text, the amending laws and the RS Constitutional Court's decisions). Act lists of
Službeni glasnik Republike Srpske for 2025 and 2026 read again on 2026-12-26, to issue 124/2026: nothing after 78/26. They do not show
every act on the code: the Constitutional Court of BiH's overview of its rulings on RS acts
(`ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_….pdf`) and `ohr.int` are to be read for any RS law.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Krivični zakonik Republike Srpske: the amendments MH-584 did not have | The High Representative's decision 12/23 of 27 April 2023 (čl. 321a): `ohr.int/odluka-kojom-se-donosi-zakon-o-dopuni-krivicnog-zakonika-republike-srpske/` (the fetcher's user agent works, a browser's gets 406; no parallel requests). Constitutional Court of BiH: U-21/23 (`ustavnisud.ba/uploads/odluke/_bs/U-21-23-1401076.pdf`, Službeni glasnik BiH 9/24: čl. 280a repealed), U-7/25 (36/25: the law 19/25 on čl. 278a set aside), U-20/26 (communiqué of the 176th plenary session: čl. 359b not in conformity) | **Ingested whole**, `scripts/corpus/rs_criminal_code.py`: 435 articles, 173 edits; 1,605 norms, written by hand in `scripts/corpus/rs_criminal_code_norms/`. Open: the decision U-20/26 and a publication of čl. 321a in the RS gazette |

## Courts and the Constitutional Court (MH-2318)

Built by `scripts/corpus/courts_rs_brcko.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o sudovima Republike Srpske | 37/12 (27. 4. 2012), 44/15, 100/17 | the National Assembly's adopted texts (`narodnaskupstinars.net`, zip files; addresses in `meta.json`) |
| Zakon o Ustavnom sudu Republike Srpske | 104/11 (21. 10. 2011) | the same |
| correction of that law | 92/12 | OHR's English translation (`ohr.int`, `RS_92-12.pdf`) only |

- **Not found**: gazette pages of any of these, so the adopted texts are not compared with them.
- **Amendment check**: act lists 2011–2026 (`gazette_toc.py`), to 124/26: no other amending act. The lists of 14 issues could not be read (50, 80, 108/12; 39, 105/14; 75, 99/16;
  55, 110/18; 113/20; 3/21; 116/22; 74, 104/24).
- **Constitutional Court of RS**: U-6/13 (14/14) and U-101/14 (39/16), `ustavnisud.org/database/pdf/U-6_13.pdf`, `U-101_14.pdf`; 44/15 and 100/17 have since replaced or deleted what they struck.
