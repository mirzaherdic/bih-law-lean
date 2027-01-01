# Sources: Republika Srpska: taxes, banking, companies, procurement and concessions

Part of `corpus/sources/rs.md`, which names the other parts; moved here word for word.

## Tax laws (MH-73)

| Legal order | Act | Source | Status |
|---|---|---|---|
| RS | Zakon o poreskom postupku Republike Srpske (78/20, 37/22) | National Assembly adopted texts (DOCX), checked against the gazette pages the Ministry for European Integration posted (vladars.net `mper/PAO/Documents`, Wayback Machine) | **Ingested** (MH-289, `scripts/corpus/rs_tax.py`); no later amending law found |
| RS | Zakon o porezu na dobit (94/15, 1/17, 58/19, 48/24, 114/25) | National Assembly adopted texts; gazette pages of 94/15, 1/17, 58/19 posted by the Ministry of Finance (vladars.net `mf/Documents`, `mf/PAO/PublishingImages`, Wayback) | **Ingested** (MH-289); 48/24 and 114/25 checked against the adopted texts only (gazette copies are scans) |
| RS | Zakon o porezu na dohodak (60/15, ispravka 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25) | National Assembly adopted texts (ten acts listed; 114/25 twice, the same .doc); Ministry of Finance gazette pages with a text layer for 60/15 (up to čl. 73), 5/16, 66/18, 105/19, 123/20, 49/21 (Wayback, `mf/Documents` and `mf/PAO/PublishingImages`); the only snapshot of the 119/21 PDF is cut off at 1 MB with no text, and the Tax Administration's copies of the later acts are scans | **Ingested** (MH-292, `scripts/corpus/rs_tax.py`); 60/15 corrected to its gazette page in 77 places; 119/21 … 114/25 checked against the adopted texts only |

The **RS tax laws** (MH-289) have no consolidated text on an official site. The National Assembly's list of adopted laws (`https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=porezu na dobit`, `…combine=poreskom postupku`, `…combine=porez`) gives each law and amending act with its gazette number and a ZIP holding the adopted DOCX (Latin; the 1/17 profit tax file holds the Cyrillic and the Latin text). The **Tax Administration of RS** (poreskaupravars.org) answers 403 on `/dokumenti/zakoni/`; its WordPress media API (`/wp-json/wp/v2/media?search=zakon&per_page=100`, also `search=dobit`, `dohodak`, `postupk`) lists gazette copies of 78/20, 37/22, the income tax correction 5/16 and several amending acts, but all are scans without a text layer (JBIG2), which the runner cannot read (no OCR, no rasterizer); its file 'broj 1-26 Zakon o izmjenama i dopunama' holds pages of 1/26 with the amending laws on business registration and on inspections, not a tax procedure amendment. Text-layer gazette pages were found in the Wayback Machine: the **Ministry for European Integration** (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/`: 78/20, 37/22 and the earlier tax procedure law 102/11 … 44/16) and the **Ministry of Finance** (`…/mf/Documents/`: profit tax 94/15, 1/17, income tax 60/15 (its PDF stops after čl. 73), 66/18; `…/mf/PAO/PublishingImages/Pages/default/`: profit tax 58/19, income tax 5/16, 105/19, 123/20, 49/21, 119/21 (only snapshot truncated at 1 MB, no text layer)); list them with the CDX API (`/cdx/search/cdx?url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/&matchType=prefix`; file names are percent-encoded Cyrillic) and fetch with `/web/<timestamp>id_/<url>`. The CDX API is slow for whole-domain queries (504) and was briefly offline on 2026-12-14; query one ministry folder at a time. In February 2026 the Ministry of Finance put a pre-draft of a new Zakon o poreskom postupku to public consultation.

## Tax bylaws (MH-74)

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| RS | Правилник о амортизацији сталних средстава у пореске сврхе, 96/17 (Zakon o porezu na dobit čl. 12a st. 8) | Ministry of Finance gazette page, Wayback (`mf/PAO/PublishingImages/Pages/default/`) | **Ingested** |
| RS | Правилник о трансферним цијенама и методама за њихово утврђивање, 47/16 (Zakon o porezu na dobit čl. 35) | same | **Ingested**; a form drawn inside čl. 11 dropped |
| RS | Правилник о условима и начину опорезивања порезом по одбитку, 115/17 (Zakon o porezu na dobit čl. 52 st. 4) | Ministry of Finance gazette page, Wayback (`mf/Documents/`) | **Ingested** |
| RS | Правилник о условима, начину и поступку остваривања права на опорезивање дохотка из страних извора, 98/15 (Zakon o porezu na dohodak čl. 46 st. 7) | Ministry of Finance gazette page, Wayback | **Ingested** |
| RS | Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак (68/18, 6/20, 17/22; the Ministry's file of 68/18 is named 'о остваравању права на ослобађање од пореске основице'); Правилник о форми и садржају образаца и пореских пријава пореза на добит (11/17, 77/19); Правилник о садржају и начину вођења књига и евиденција … самосталне дјелатности (98/15) | Ministry of Finance gazette pages, Wayback (`mf/PAO/PublishingImages/Pages/default/`; CDX read 2026-12-15, after the CDX was 'temporarily offline' twice) | **Ingested** (MH-298); 6/20 and 17/22 applied by `amend.py`; 77/19 replaces a form only |
| RS | Правилник о примјени норматива расхода за утврђивање кала, растура, квара и лома (45/16; Zakon o porezu na dobit čl. 11 st. 6); Правилник о начину утврђивања тржишне вриједности трансакција између повезаних лица (98/15; Zakon o porezu na dohodak čl. 57 st. 3); Правилник о врсти и висини трошкова неопходних за остваривање прихода по основу ауторских права … (98/15, 17/22; čl. 30 st. 3; the Ministry's files are named 'остваривање прихода по основу ауторских права' and 'о трошковима за приходе по основу ауторских права и индустријске својине, измјене'); Правилник о облику и садржају пореских пријава и пореске картице (26/16, 77/18, 43/20; čl. 63; repealed by 17/24, re-ingested in MH-317, row below); Правилник о систему пореског књиговодства у Републици Српској (109/16; Zakon o budžetskom sistemu čl. 59 st. 2 and the 2011 Zakon o poreskom postupku) | Ministry of Finance gazette pages, Wayback (`mf/PAO/PublishingImages/Pages/default/`; 109/16 in `mf/Documents/`; CDX read 2026-12-15) | **Ingested** (MH-300). 17/22 cites 98/15 and deletes čl. 2 st. 2 (`amend.py`); 77/18 and 43/20 cite 26/16 and replace forms only (they amend it, not replace it); the table of norms of 45/16 and all forms are not ingested. Nothing else in the folder belongs to the profit or income tax laws: its other rulebooks (by title) belong to other laws: games of chance, contributions, property tax and the fiscal real-estate register, tax advisers, the budget and budget reporting, forests, water infrastructure, and the 2011 tax procedure law (filing of returns 81/16, 21/19), which 78/20 repealed |
| RS | Rulebooks of the Zakon o poreskom postupku (78/20): enforced collection, indirect methods of assessment, filing of returns and registration | Tax Administration of RS media API (2020–2021 uploads) | **Not ingestible**: scans without a text layer (14 files checked) |
| RS | Правилник о облику и садржају пореских пријава и пореске картице, 17/24 (new rulebook; repeals 26/16 with 77/18, 43/20, 92/21, 18/22, 19/22, 23/23), 45/24, 3/25 (Zakon o porezu na dohodak čl. 63) | Tax Administration of RS: its notice of 23 February 2024 (`/pravilnik-o-obliku-i-sadrzaju-poreskih-prijava-i-poreske-kartice/`) links the scan of 17/24 (`wp-content/uploads/2024/02/Scan23022024.pdf`, gazette pp. 8–29), and its pages 'Прописи о порезу на доходак – подзаконски акти' link that scan and 3/25 (`2025/01/Scan22012025-1.pdf`, pp. 9–10); both are JBIG2 scans without a text layer, rendered with pdf.js in headless Chromium and transcribed. 45/24: not found on the Tax Administration's site (media API by title, '45-24' and uploads of May–July 2024; its pages of bylaws and forms, whose table of forms in force cites only 17/24 and 3/25) nor in the Ministry of Finance's archived folders (Wayback CDX of `vladars.net` and `vladars.rs` `…/mf/`, captures to November 2025, which hold only the Ministry's draft of 3/25, December 2024) | **Ingested** (MH-317): 17/24, 4 articles; 3/25 replaces form 1011 only; **45/24 not read** |

## Company laws (MH-79)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o privrednim društvima (127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25) | National Assembly adopted texts (ZIP per law); 100/11 is not found by the list's filter; no consolidated text on an official site | **Not ingested**: needs hand consolidation of seven amending acts; filed as MH-303 |
| rs | Zakon o registraciji poslovnih subjekata u Republici Srpskoj (67/13, 15/16, 84/19, 1/26) | National Assembly adopted texts (ZIP per law): 67/13 is a legacy `.doc` whose Word list numbering ('(1)', '(2)', 'a)') is lost; 15/16 and 84/19 DOCX, 1/26 `.doc`. Gazette pages of 67/13 and 15/16: APIF (apif.net, which runs the registration one-stop shop) posted both under `/files/RPS/` (`Zakon_O_RPS.pdf`, `Zakon i izmjenama i dopunama zakona o RPS.pdf`), read from the Wayback Machine; the 67/13 PDF's text layer puts the Cyrillic letters on shifted code points, decoded by `scripts/corpus/shifted_cyrillic.py`. No gazette page of 84/19 or 1/26 found (APIF's later files hold forms and price lists only). The earlier law (42/05, with 118/09, 102/12) was replaced by 67/13 (čl. 90) | **Ingested** (MH-302): 67/13 checked word by word against its gazette page (paragraph and point numbers taken from it), the three amending laws applied |

## Public procurement laws (MH-110)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o koncesijama (59/13, 16/18, 70/20, 111/21) | National Assembly adopted texts (`/la/akti/usvojeni-zakoni?combine=koncesij`: ZIPs, legacy .doc for 59/13, DOCX for the amending laws). Gazette pages of 59/13 (issue pages 5–10) and 16/18: the RS Ministry of Finance on vladars.rs (`/sr-SP-Cyrl/Vlada/Ministarstva/mf/Documents/Закон о концесијама РС, СГ 59-13.pdf`, `…/mf/PAO/PublishingImages/Pages/default/Закон о концесијама СГ РС 16_18.pdf`); vladars.rs timed out from the runner (2026-12-15), so both were read from the Wayback Machine. Gazette pages of 70/20 (issue 70 of 16.7.2020, pages 3–5, text layer) and 111/21 (issue 111 of 9.12.2021, page 13, a JBIG2 scan without text layer): the RS Ministry of Energy and Mining on vladars.net (`/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/ZakonIzmjeneDopuneZakonKoncesijama7020.pdf`, `…/Izmene Zakon o koncesijama 11121.pdf`), read from the Wayback Machine (captures of 25 January 2022 and 14 March 2023); 111/21 was rendered (pdf.js in a headless browser, as no JBIG2 decoder is installed on the runner) and transcribed by hand (MH-310). The Komisija za koncesije Republike Srpske (koncesije-rs.org, 'Zakoni i pravilnici') posts retyped Cyrillic copies of 59/13 and the three amending laws (and of the repealed law of 2002 and its amendments); not gazette pages, used only to compare 70/20 and 111/21 before their gazette pages were found (its 111/21 PDF uses a font that puts 'п' for 'о') | **Ingested** (MH-306): 59/13 with 16/18, 70/20 and 111/21 applied (61 edits); all three amending laws checked against their gazette pages (MH-310) |

## Concession bylaws (MH-307)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Pravilnik o sadržaju i načinu vođenja registra ugovora o koncesijama (Komisija za koncesije RS, with the Government's consent; čl. 35 st. 5, 59 st. 1 tač. d); dated 8. 7. 2014, repeals Pravilnik o Registru koncesija 108/06) | Službeni glasnik RS: issue not printed on the copy found | koncesije-rs.org ('Zakoni i pravilnici', `/wp-content/uploads/2019/06/Pravilnik-o-sadr.-nac.-vodj-ug-Cir.pdf`): the Commission's retyped PDF, drawn with a font that puts 'п' for both 'о' and 'п' (and 'о' for 'њ'), so the text layer cannot be decoded without guessing; annexes in a separate DOCX | **Ingested in MH-308** (65/14; see "Concession bylaws (MH-308)") |
| rs | Pravilnik o postupku ustupanja ugovora o koncesiji i promjeni vlasničke strukture koncesionara (Komisija za koncesije RS; čl. 42, 59 st. 1 tač. g)) and its Pravilnik o izmjenama i dopunama (dated 20. 6. 2017) | Službeni glasnik RS 65/14 (named by the amending rulebook); the amendment's issue not printed | koncesije-rs.org: the 2014 rulebook as a Word .doc (clean Cyrillic), the 2017 amendment as a PDF with the same 'п'/'о' font | **Ingested in MH-308** (65/14, 61/17) |
| rs | Uputstvo za procjenu postojanja javnog interesa kod samoinicijativne ponude (čl. 25 st. 8); 'Pravila o postupku javnog nadmetanja' and an 'Odluka' on the register of concession contracts (titles of PDFs posted in 2025 and 2022) | not known | koncesije-rs.org PDFs, not opened | The Uputstvo **ingested in MH-308** (103/05); the 2025 and 2022 PDFs see MH-308 |

## Concession bylaws (MH-308)

Roadmap phase 4, public procurement sweep, stage 1b, part 3 (the rest of MH-307). Recipe:
`scripts/corpus/rs_concession_bylaws.py`. Gazette numbers of the RS Commission's acts are those its 'Pravni okvir' page
gives (Bosnian version, `koncesije-rs.org/bs/zakoni/`, read 2026-12-15: register rulebook 65/14; assignment rulebook 65/14
and 61/17; Uputstvo 103/05); the Cyrillic page only links the files. The Commission's PDFs were written by Word with
Calibri and Cambria embedded as CID fonts whose /ToUnicode tables are wrong ('п' for both 'о' and 'п', 'о' for 'њ'); the
embedded TrueType fonts keep their own `cmap` table, which maps those glyphs correctly, and `scripts/corpus/font_cmap.py`
reads the text through it (no letter guessed; `--diff` lists the corrections). The same fault in another PDF is fixed the
same way, as long as the fonts are embedded with their cmap.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о садржају и начину вођења регистра уговора о концесијама (Commission; čl. 35 st. 5, 59 st. 1 tač. d) | Službeni glasnik Republike Srpske 65/14 | Commission's PDF `2019/06/Pravilnik-o-sadr.-nac.-vodj-ug-Cir.pdf` (retyped; `font_cmap.py`); annexes in `Prilozi-Cir.docx` | **Ingested** (15); annexes not ingested |
| rs | Правилник о поступку уступања уговора о концесији и промјени власничке структуре концесионара (Commission; čl. 42, 59 st. 1 tač. g) | 65/14, 61/17 | Commission's Word file `2019/06/Pravilnik-o-postupku-ustupanja-ug-Cir.doc` (retyped, clean) and the 61/17 PDF `2019/06/Pravilnik-za-SAJT-KOMISIJE-cir.pdf` (`font_cmap.py`); a vladars.rs file of 61/17 (Ministry of Energy and Mining, `…/mper/PAO/Documents/Izmjene Pravilnik o postupku ustupanja … broj 6117.pdf`) is indexed by search engines but neither answers from the runner nor is in the Wayback Machine | **Ingested** (20), 61/17 applied (9 edits) |
| rs | Упутство за процјену постојања јавног интереса код самоиницијативне понуде (Commission, 2005, under the law 25/02; čl. 68 st. 4 of the 2013 law keeps it until a new one) | 103/05 | Commission's PDF `2019/06/UPzaProcjenuPSamoIn-Cir.pdf` (text layer, fonts correct) | **Ingested** (27); the explanatory statement and two undated articles '9 а', '9. б' printed after it not ingested |
| rs | Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије (Minister of Industry, Energy and Mining; čl. 30n, 31) | 79/18 | Gazette page posted by the Ministry (vladars.net `…/mper/PAO/Documents/Pravilnik o koncesionim naknadama i garancijama  broj 7918.pdf`, Wayback Machine 25. 1. 2022) | **Ingested** (15) |
| rs | Other ministries' fee rulebooks under čl. 30n and 31 (subsections 1.2–1.6: trade and tourism; transport; agriculture, forestry and water management; communal services, waste and protected areas; sport) | 102/19 (trade, tourism, hospitality), 101/14 (agricultural land and public water property); the others not known | No free official text found | Not ingested: see "Concession fee rulebooks of the other ministries (MH-309)" |
| rs | 'Pravila o postupku javnog nadmetanja' (2025) and 'Odluka' on the register of concession contracts (`2022/03/01-494-Odluka-Registar-Ugovora-o-koncesiji-1.pdf`, a scan without text layer) | not known | Commission's site | Not ingested: the Odluka is a scan (no OCR), the 2025 rules were not found on the 'Zakoni i pravilnici' page; internal acts of the Commission rather than bylaws the law delegates |

Found on the way: the Ministry of Energy and Mining's document folder on vladars.net (Wayback Machine, January 2022 and
March 2023 captures) also holds the gazette pages of the RS Zakon o koncesijama 70/20 (`ZakonIzmjeneDopuneZakonKoncesijama7020.pdf`)
(text layer) and 111/21 (`Izmene Zakon o koncesijama 11121.pdf`, a one-page scan without text layer), for which MH-306 found none. MH-310 compared both word by word with the Assembly's adopted texts and follows the
gazette where they differ (8 places in 70/20, 2 in 111/21; see the act's `meta.json`).

## Concession fee rulebooks of the other ministries (MH-309)

Roadmap phase 4, public procurement sweep, stage 1b, part 4 (the rest of MH-308). The RS Zakon o koncesijama čl. 30n and 31
(`corpus/rs/zakon-o-koncesijama`) oblige the ministry competent for each area of Glava V odjeljak 1 to adopt a rulebook on the
concession fee and guarantees: 1.1 electricity, energy sources, mining and geology (79/18, ingested in MH-308); 1.2 trade,
tourism and hospitality; 1.3 transport and communications; 1.4 agriculture, forestry and water management; 1.5 communal
services, waste management and protected areas; 1.6 sport (added by 111/21). Spas (health) are no subsection of their own.
The Komisija za koncesije RS's report for 2024 (`koncesije-rs.org/wp-content/uploads/2025/08/Izvjestaj-2024.pdf`, read
2026-12-15) says 'Појединачним правилницима дефинисане су концесионе накнаде и гаранције у области' all six areas, but names
only two besides 79/18. **None of the five was ingested: no free official text was found.** Searched on 2026-12-15:

- **Ministry folders on vladars.net / vladars.rs** (Wayback Machine CDX, one ministry at a time, every capture of the
  ministry's path filtered for 'koncesi'/'концес' in Latin and percent-encoded Cyrillic, and every PDF capture listed):
  Ministry of Agriculture, Forestry and Water Management (`mps`, 423 PDF captures on vladars.net, 31 on vladars.rs), Transport
  and Communications (`msv`, 25 and 125), Trade and Tourism (`MTT`, 27 and 42), Spatial Planning, Construction and Ecology
  (`mgr`, 265 and 213), Family, Youth and Sport (`mpos`, 58 and 9), Health and Social Welfare (`mzsz`). None holds a
  concession fee rulebook. `mps` holds public calls for agricultural-land concessions (2016, 2017, 2023 scans without a text
  layer; a 2022 one truncated in the archive) and a report form; MTT's 'Подзаконски акти у области туризма' page was
  captured only in 2017, before its rulebook. Many CDX queries failed with 504 or 'Temporarily Offline' and were repeated
  one at a time; the `vladars.rs` listing for `mper` never answered.
- **Komisija za koncesije RS** (koncesije-rs.org, reachable): its 'Pravni okvir' page lists only the Commission's own acts;
  its public calls (189 pages found by its site search for the rulebooks' wording) cite 79/18, the **Правилник о
  критеријумима за одређивање висине концесионе накнаде и висине банкарске гаранције за коришћење пољопривредног земљишта
  и јавног водног добра** ('Службени гласник Републике Српске', број 101/14; also in the 2024 report, which speaks of the
  'важећим Правилником') and the **Правилник о концесионим накнадама и гаранцијама у области трговине, туризма и угоститељства**
  (број 102/19; the call for tourism infrastructure in Teslić). No call cites a rulebook for transport, communal services
  or sport. The Commission posts no copy of either text.
- **Poreska uprava RS** (poreskaupravars.org, reachable; it collects the fees): its page 'Прописи о накнадама –
  подзаконски акти' lists only the repealed Правилник о начину утврђивања концесионе накнаде за кориштење минералних
  сировина 05/03 and its addition 59/05.
- **Službeni glasnik Republike Srpske**: issue PDFs (`online.slglasnik.org/sr/propisi/<nn-yyyy>/pdf/…`) redirect to the
  login; only the advertisement part ('oglasi') is free.
- Web searches (2026-12-15) found the two titles only on private databases and in news items, and no gazette page of
  101/14 or 102/19 on any official site.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о критеријумима за одређивање висине концесионе накнаде и висине банкарске гаранције за коришћење пољопривредног земљишта и јавног водног добра (Ministry of Agriculture, Forestry and Water Management; subsection 1.4) | 101/14 (the Commission's calls and 2024 report); adopted before 16/18 added čl. 30ž–30k | none free | Not ingested: no free official text |
| rs | Правилник о концесионим накнадама и гаранцијама у области трговине, туризма и угоститељства (Ministry of Trade and Tourism; subsection 1.2) | 102/19 (the Commission's Teslić call) | none free | Not ingested: no free official text |
| rs | Rulebooks for transport and communications (1.3), communal services, waste and protected areas (1.5) and sport (1.6) | not known | none found | Not ingested: neither text nor gazette number found |
| rs | Amendments of 79/18 (MH-308's rulebook) | — | The Ministry of Energy and Mining's folder on vladars.net (captures to 27. 11. 2025) holds none; the Commission's 2024 report cites it as the 'последњим Правилником' and its calls cite 79/18 alone | No amendment found; one cannot be excluded |

## Banking and AML laws (MH-117)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o bankama Republike Srpske (4/17, 19/18, 54/19, 63/24, 45/25) | National Assembly adopted texts (ZIP per law; `/la/akti/usvojeni-zakoni?combine=bankama`): the law (.doc; page says 3/17), `zakon-o-izmjeni-zakona-o-bankama-republike-srpske` (54/19), `zako-o-dopuni-zakona-o-bankama-republike-srpske` (63/24), `zakon-o-izmjenama-i-dopunama-zakona-o-bankama-republike-srpske-0` (45/25). **Gazette pages** posted by the Ministry of Finance, read through the Wayback Machine (CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/` and of `vladars.rs/…/mf/`, matchType=prefix, file names in Cyrillic): `mf/Documents/Закон о банкама Републике Српске СГ РС 4-17.pdf` (4/17, text layer; it goes on into the agency law's amendment and stops in its čl. 1), `…_исправка СГ РС 19_18.pdf` (19/18, a scan with an OCR text layer), `mf/PAO/PublishingImages/Pages/default/Закон о измјени и допуни Закона о банкама СГ 54_19.pdf` (54/19), and on vladars.rs `…/Закон о допуни Закона о банкама Републике Српске, СГ РС 63-24.pdf` (63/24) and `…/Закон о измјенама и допунама Закона о банкама Републике Српске СЛГЛ 4525.pdf` (45/25; the snapshot holds the issue's pages with other laws too). The Banking Agency of RS (abrs.ba) posts no text of this law that the runner could find (its 'Закони' page loads its list by script; the uploads in the Wayback CDX hold its bylaws); its decisions of late 2025 cite the 2024 act as '65/24' (it is 63/24) | **Ingested** (MH-318): base compared word by word with the gazette page (35 corrections), 102 edits; recipe `scripts/corpus/rs_banking.py` |
| rs | Zakon o Agenciji za bankarstvo Republike Srpske (59/13, 4/17) | National Assembly adopted texts (.doc in ZIP): `zakon-o-agenciji-za-bankarstvo-republike-srpske` (59/13), `zakon-o-izmjenama-i-dopunama-o-agenciji-za-bankarstvo-republike-srpske` (page says 3/17; the act list and gazette say 4/17; the .doc holds the law twice). **Gazette page** of 59/13 posted by the Ministry of Finance (`mf/Documents/Закон о Агенцији за банкарство Републике Српске СГ РС 59_13.pdf`, Wayback; its font puts Cyrillic letters on shifted code points, decoded by `shifted_cyrillic.py`); of 4/17 only the start, in the bank law's PDF. The Banking Agency posts `abrs.ba/wp-content/uploads/2023/10/Zakon_o_ABRS.pdf`: the adopted text of 59/13 followed by the 4/17 amending law, not a consolidation | **Ingested** (MH-318): 7 corrections, 16 edits; 4/17 checked against its gazette page only up to čl. 1 point d) |

## Banking and AML bylaws (MH-118)

- **RS**: the Агенција за банкарство Републике Српске posts its decisions on abrs.ba (WordPress; the category pages load their lists
  by script, but `/wp-json/wp/v2/posts?categories=<id>` returns each topic's post with links to the PDFs under `/wp-content/uploads/`:
  category 61 'Систем управљања и управљање ризицима', 67 'Издавање дозволе за рад банке …', 64 'Остали прописи', 60 'Капитал и
  адекватност капитала'). Text layers in Cyrillic, some pages or amending acts scanned. Not the gazette page.

| Legal order | Act | Gazette | Status |
|---|---|---|---|
| rs | Одлука о управљању ризиком од прања новца и финансирања терористичких активности | 22/24 | **Ingested** (47) |
| rs | Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској | 96/25, 18/26 | **Ingested** (43); 18/26 applied (3 edits); the PDF's last page (36) is a scan, transcribed; replaced 4/18 … 35/23 |
| rs | Одлука о пословању банака са лицима у посебном односу са банком | 109/24, 115/24 | **Ingested** (5); 115/24 (a one-page scan, transcribed) applied; replaced 15/18, 99/20 |
| rs | Одлука о систему управљања у банци | 62/21, 26/22, 35/23, 106/25 | **Ingested** (87, MH-321); 26/22 and 35/23 (scans, transcribed) and 106/25 applied (26 edits); Прилог 1–3 not ingested, so 106/25 čl. 15 not applied |
| rs | Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака | 50/26 | **Ingested** (35, MH-321); applied from 1. 7. 2026, replacing 48/19 … 106/25; tables, diagram and formula written a row or formula per line; ПРИЛОГ 1 not ingested |
| rs | Одлука о начину провођења надзора банака и предузимању мјера надзора | 96/25 | **Ingested** (23, MH-321); replaced 116/17, 103/21, 43/25 |
| rs | Одлука о израчунавању капитала банака | 6/24, 70/26 | **Ingested** (149 + Prilog 1–2, MH-323): the Agency's 95-page PDF (text layer, category 60 of abrs.ba); its 22 tables and the formulas, partly in a math font the text layer scatters, each read on a pdf.js rendering and written a row or formula per line (`scripts/corpus/rs_capital.py`); 70/26 (a 2-page scan, transcribed) applied (16 edits), applies from 31. 12. 2026; Прилог 3–4 not ingested; replaced 74/17 … 26/22 |
| rs | Одлука о великим изложеностима | 106/25, 103/26 | **Ingested** (25, MH-323; category 61); 103/26 (УО-304/26, a 4-page scan, transcribed; found on the Agency's page and in the gazette's table of contents) applied (8 edits: čl. 3a–3c added), its čl. 1 st. 1 and čl. 2 apply from 31. 12. 2026; replaced 89/17, 117/17 |

Part 4 (MH-323, 2026-12-15): the RS capital decision 6/24 and large exposures decision 106/25, same recipe, from abrs.ba (`/wp-json/wp/v2/posts?categories=60` and `=61`, posts 'О израчунавању капитала банака и извјештавању' and 'О великим изложеностима'). Tables of contents re-read with `gazette_toc.py --gazette rs --from 2023 --to 2026 --match "izracunavanju kapitala" --match "velikim izlozenost" --match "AGENCIJA ZA BANKARSTVO"` (issues 2024/074 and 2024/104 not conclusive): the capital decision is amended only by 70/26 (УО-289/26), and the large exposures decision by 103/26 (УО-304/26 of 2 November 2026), which MH-323 did not name; both amending decisions are scans, transcribed from renderings (`TRANSCRIBED_70_26`, `TRANSCRIBED_103_26`) and both apply partly or wholly from 31. 12. 2026. Tooling: `replace_lines` takes `exact` (a caption "Табела 1" is not "Табела 10"); `annexes` reads headings "ПРИЛОГ 1. …"; `fetch_act.titles_above` no longer takes a table row (cells joined by " | ") ending the article above as part of the next article's title; the tables and formulas of the capital decision are in `scripts/corpus/rs_capital.py`, each replacement checked word by word against the text-layer lines it replaces. The 16 acts of parts 1–3 rebuild unchanged.

## Decision on bank licences: amendment 125/26 not available (MH-3137)

The act in `corpus/` (96/25, 18/26) is stale from Službeni glasnik Republike Srpske **125/26** (29. 12. 2026), whose act list names the
Одлука о измјенама Одлуке о условима и поступку издавања дозвола, одобрења и сагласности банкама …, број УО-324/26. Which articles it
changes and when it enters into force are not known. Searched on 2027-01-01:

- **abrs.ba**: all 273 public posts of `/wp-json/wp/v2/posts`, every category, read for 'УО-324' and for links to files on licences or
  from November and December 2026. The decision's own post (3241, last changed 2026-03-11) links only УО-215 and УО-254; the archive of bank
  acts (8801, changed 2026-12-28) has only the versions of 2018 to 2023; the post on drafts ('Прописи у припреми', 3305) is empty. The list of media files needs a login.
- **Gazette**: `online.slglasnik.org/sr/propisi/125-2026` shows the title only; the PDF needs a login. The next and last issue, 126/26 (30. 12. 2026), lists no act on banks.
- **Web archive**: no copy of a file on licences under `abrs.ba/wp-content/uploads/2026/`. **Web search**: nothing on УО-324/26.

Look first at post 3241: the Agency adds amendments there (18/26, published 3 March 2026, was linked by 11 March).

## Decrees on state aid (MH-2207)

Decrees of the Government of Republika Srpska under the state Zakon o sistemu državne pomoći u BiH (10/12, 39/20). Recipe: `scripts/corpus/rs_state_aid.py`
(sources, corrections and notes in `rs_state_aid_notes.py`). Read on 2026-12-26.

| Decree | Gazette | Source | Status |
|---|---|---|---|
| Уредба о намјени, критеријумима и условима за додјелу државне помоћи | 111/20 | State Aid Council, `szdp.gov.ba/data/dokumenti/pdf/Uredba o namjeni i kriterijima u RS.pdf` (Wayback, 9. 7. 2022): gazette pages, Cyrillic, text layer | **Ingested**, 140 articles; repeals the decree of the same title in 105/13 (čl. 139) |
| Уредба о додјели државне помоћи … јавних услуга од општег економског интереса | 111/20 | the same, `Uredba o dodjeli DP.pdf` | **Ingested**, 19 articles; repeals nothing |
| Уредба о условима и поступку … de minimis помоћ | 111/20 | the same, `Uredba o de minimis DP.pdf` | **Ingested**, 17 articles and 3 forms; repeals nothing |
| Уредба о начину и поступку пријављивања државне помоћи | 105/13 | the same, `Uredba o nacinu i postupku prijavljivanja DP u RS - SRP.pdf` (Cyrillic); Bosnian `… u RS - Bos.pdf`, Croatian `… DP u RS - HRV.pdf` | **Ingested** from the Cyrillic edition, 11 articles and the form |
| Uredba o metodologiji izrade Godišnjeg izvještaja i Popisa dodijeljene državne pomoći | 54/14 | the same, `Uredba o metodologiji izrade izvjestaja B.pdf` (**Bosnian edition**); Croatian `… izvjestaja H.pdf` | **Ingested** from the Bosnian edition, 9 articles; repeals 45/12 (čl. 8); its form is not in the copies |
| Уредба о начину вођења и методологији пописа програма државне помоћи | 45/12 | not on the Council's site, in the Ministry's archived files or by web search | **Not ingested**: no text found; repealed by 54/14 |
| Уредба о намјени, критеријумима и условима … (the earlier one) | 105/13 | its beginning is on page 3 of the notification decree's copy | **Not ingested**: only the beginning found; repealed by 111/20 |

- The gazette prints one edition per language ('Језик српског народа', 'Jezik bošnjačkog naroda', Croatian); the Council posted several, and its Serbian page (`Content/Read/1056?title=Uredbe&lang=sr`) links the Cyrillic ones.
  Its Cyrillic 54/14 (`Izv.iz Sl.gl.RS 54-2014 Ur.o metodol.....pdf`) is an error page in the archive.
- **Ministry of Finance** (`vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mf/PAO/PublishingImages/Pages/default/`, Wayback, 7. 11. 2025): its copies of the three decrees of 111/20 have the same words as the Council's.
  Its page also links 54/14 and 105/13 (`…/mf/PPP/Pages/…, СГ 54_14.pdf`, `…, СГ 105_13.pdf`): 404 in the archive on every host name of the Government.
- The Ministry's folder also has the RS Закон о контроли помоћи привредним субјектима, 106/09 (`…/mf/Documents/`), found on the way and not opened: whether it is in force is not known.

## Law on free zones (MH-2256)

`corpus/rs/zakon-o-slobodnim-zonama-republike-srpske`, 15/21 (23. 2. 2021), built by `scripts/corpus/entity_free_zones.py`. Read on 2026-12-26.

- **Text used**: the gazette pages (Cyrillic, text layer) of the Ministry of Economy and Entrepreneurship, `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpp/pravniokvir/Documents/Zakon o slobodnim zonama Republike Srpske.pdf`, Wayback Machine
  (the live site times out). Compared word by word with the National Assembly's adopted text (`narodnaskupstinars.net`, filter `combine=slobodnim zonama`, ZIP `Zakon o slobodnim zonama RS_ci.zip`): word forms and order in seven places (`meta.json`).
- **Amendment check**: The act lists of Službeni glasnik Republike Srpske 1992–2026 on online.slglasnik.org (gazette_toc.py --gazette rs, same titles, 2026-12-26, MH-2256) show no act amending 15/21. Issues whose list was not conclusive, from 2021 on: 2021: 3; 2022: 116; 2024: 74, 104. Later hits: the rulebooks of čl. 32 (54/21, 87/21; in corpus/, MH-2257) and the Government's consents to the zones Trebinje (115/21), Gradiška (90/24) and Brod (111/25). The Assembly's list has no other law with this title.
- **Not ingested**: the earlier Zakon o slobodnim zonama 65/03 (repealed by čl. 33). The minister's rulebooks 54/21 and 87/21: next section.

## Rulebooks on free zones (MH-2257)

`corpus/rs/pravilnik-o-kriterijumima-za-ocjenu-ekonomske-opravdanosti-osnivanja-slobodne-zone` (54/21, 15. 6. 2021) and
`corpus/rs/pravilnik-o-sadrzaju-izvjestaja-o-poslovanju-slobodne-zone` (87/21, 1. 10. 2021), built by `scripts/corpus/rs_free_zone_rulebooks.py`. Read on 2026-12-26.

- **Text used**: the gazette pages (Cyrillic, text layer) posted by the Ministry of Economy and Entrepreneurship on `vladars.net` (times out; Wayback Machine, snapshots of 13. 4. 2024), under `sr-SP-Cyrl/Vlada/Ministarstva/mpp/pravniokvir/`:
  54/21 p. 23 in `Documents/Правилник о критеријумима за оцјену економске оправданости оснивања слободне зоне.pdf`; 87/21 pp. 30 and 31, with the form, in another folder, `PublishingImages/Pages/default/Правилник о садржају извјештаја о пословању слободне зоне.pdf`.
  The archive answers 503 or 'Temporarily Offline' at times: repeat the request. No second copy was looked for.
- **Amendment check**: the act lists of Službeni glasnik Republike Srpske 2021–2026 (gazette_toc.py --gazette rs, 'slobodn… zon' and 'ekonomske opravdanosti' in the title) confirm both numbers and show no act amending or replacing them. Not conclusive: 2021: 3; 2022: 116; 2024: 74, 104.

## Company law (MH-303)

`corpus/rs/zakon-o-privrednim-drustvima`, 127/08 (31. 12. 2008) with seven amending laws, built by `scripts/corpus/company.py --only rs-companies` (`rs_education.build`). Read on 2026-12-15 and 2026-12-26. It replaces the row "Not ingested" of "Company laws (MH-79)" above, which stays as that sweep recorded it.

| Law | Adopted text (narodnaskupstinars.net) | Gazette page |
|---|---|---|
| 127/08 | `Zakon_o_privrednim_drustvima_0.zip` (Latin, legacy .doc; its numbers are typed, none lost) | `ZakonPrivrednaDruštva12708.pdf`, YU Cyrillic font |
| 58/09 | on the law's page, no file | `IzmeneZakonPrivrednaDruštva5809.pdf`, YU Cyrillic font |
| 100/11 | `zakon_o_izmjenama_i_dopunama_zakona_oprivrednim_drustvima.zip` (Cyrillic) | `…10011.pdf`, text layer spaced into syllables |
| 67/13 | `Zakon_o_izmj_i_dop_Zakona_o_privrednim_drustvima_1.zip` (the number '(2)' of čl. 243a is Word list numbering) | `…6713.pdf` |
| 100/17 | `Zakon o izmjenama i dopuni Zakona o privrednim drustvima_ci.zip` (Cyrillic) | not found |
| 82/19 | `Zak o izmj Zak o privrednim drustvima_la.zip` | `Izmjene zakona o privrednim društvima 82 19.pdf` |
| 17/23 | `Zakon o izmj i dop Zakona o privrednim drustvima_la.zip` | `Zakon o izmjenama zakona o privrednim društvima 17 23 .pdf`; a few Latin letters typed in Cyrillic words |
| 45/25 | `zakon_o_izmj_i_dop_zakona_o_privrednim_drustvima_ci.zip` (Cyrillic) | not found |

- **100/11**: the list's filter does not find it. The Latin page of the law links the file of 67/13; its Cyrillic page (`/ci/`) links the right one.
- **Gazette pages**: `vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/` (times out; Wayback Machine, snapshots of January 2026).
- **Differences**: the adopted texts differ from the gazette in single words, commas and quotation marks (lists `CORRECTIONS_127_08`, `MARKS_127_08`, `GAZETTE_WORDING_…` of the recipe); the text follows the gazette.
- **Amendment check**: 45/25 čl. 1 lists every earlier amending law applied here (and no Constitutional Court decision). The act lists of all 116 issues of 2025 and 124 issues of 2026 (to 26 December 2026) name no other law amending it (`gazette_toc.py`). They print Constitutional Court decisions without the act's name, so a decision after 45/25 would not show.

## Law on contributions (MH-2323)

`corpus/rs/zakon-o-doprinosima`, 114/17 with eight amending laws, built by `scripts/corpus/rs_contributions.py` (`rs_education.build`). Read on 2026-12-26.

| Law | Adopted text (narodnaskupstinars.net, `?combine=doprinosima`) | Gazette page |
|---|---|---|
| 114/17 | `Zakon o doprinosima_la.zip` (the numbers of čl. 2 st. 1 are lost) | not found; the Ministry of Finance's `Закон о доприносима СГ 114_17.pdf` (`mf/Documents/`, Wayback) is a Cyrillic copy of the adopted text |
| 112/19, 49/21, 119/21 | one ZIP each (112/19 in Cyrillic) | Ministry of Finance, `mf/PAO/PublishingImages/Pages/default/`, Wayback, text layer; the 119/21 snapshot of 9 August 2024 is whole, the one of 2022 is cut off at 1 MB |
| 56/22, 112/23, 110/24, 114/25 | one ZIP each | Tax Administration (poreskaupravars.org, `wp-content/uploads/`): `2022/06/Zakon-o-izmjenama-…-dohodak-.pdf`, `2023/12/doprinosi.pdf`, `2024/12/Scan25122024-1.pdf`, `2025/12/Doprinosi.pdf`; scans, read with `jbig2.py` |
| 132/22 | `lat Zak o dopunama Zakona o doprinosima_la.zip` | not found |

- **132/22** was missing from the list in the Tier 1 register; the Assembly's list and the citations in 112/23, 110/24 and 114/25 name it.
- **Scans**: the Tax Administration's PDFs code the page as a JBIG2 region of unknown length, which `jbig2.py` reads since this issue. They also print the income tax amendments of the same issues.
- **Amendment check**: the act lists of the 124 issues of 2026 (to 26 December 2026) name no law amending this one; 114/25 čl. 1 cites every earlier amending law applied.
