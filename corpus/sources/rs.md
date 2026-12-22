# Sources: Republika Srpska

Records of the sources of particular acts of Republika Srpska (`rs`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| RS ZOUP čl. 37a (66/18) | Single administrative point (Vlada Republike Srpske) | Not found | **Not available**: Službeni glasnik RS needs a subscription (no free act lists), vladars.rs is unreachable and its archived Ministry of Administration and Local Self-Government files (Wayback CDX, `/Ministarstva/muls/`) hold none; web searches find only Serbia's 2023 decree of a similar name |
| RS ZOUP čl. 276v (66/18) | Manner of reporting administrative cases (ministry for administration) | Not found | **Not available**, as above |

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

## Health insurance laws (MH-123)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o obaveznom zdravstvenom osiguranju (93/22, 132/22, 67/26) | National Assembly adopted texts (Latin; ZIP): `/la/akti/usvojeni-zakoni/zakon-o-obaveznom-zdravstvenom-osiguranju` (93/22, DOCX, 118 articles), `zakon-o-izmjenama-i-dopunama-zakona-o-obaveznom-zdravstvenom-osiguranju` (132/22, DOCX, 19 articles) and `…-0` (67/26, .doc, 42 articles). Gazette PDFs on the Health Insurance Fund's list: 93/22 (`/wp-content/uploads/2025/12/Zakon-o-obaveznom-zdravst_siguranju-22.pdf`) and 132/22 (`2022-132_dopune-ZOO.pdf`: three pages of the issue that **do** hold the amending law, between other acts) in a font with Cyrillic on shifted code points (`shifted_cyrillic.py`, which this file extended by Ћ), 67/26 (whole issue, clean Cyrillic). The two decisions of the Assembly published with 132/22 (retroactive effect of čl. 114a; early entry into force) are on the Assembly's list 'Odluke'. Act lists 2022–2026 show no other amending act | **Ingested** (MH-341), consolidated by hand with `scripts/corpus/rs_health_insurance.py` (159 edits, every inserted text checked against adopted text and gazette page) |
| rs | Zakon o zdravstvenoj zaštiti (57/22, 62/25, 59/26) | National Assembly adopted texts (ZIP; `combine=zdravstvenoj zaštiti`): `/la/akti/usvojeni-zakoni/zakon-o-zdravstvenoj-zastiti-0` (57/22, Latin DOCX, 229 articles), `zakon-o-izmjenama-i-dopunama-zakona-o-zdravstvenoj-zastiti-0` (62/25, Latin .doc, 75 articles) and `zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenoj-zastiti` (59/26, Cyrillic DOCX stored under `…/akti/javna_rasprava/`, 4 articles; the list's other two entries are the repealed law 106/09 and 44/15). Gazette PDFs on the Health Insurance Fund's list, clean Cyrillic text layer: 57/22 (`/wp-content/uploads/2026/03/2022-057_Zakon-o-ZdrZastiti.pdf`), `/2025/12/Izmjene_i_dopune_Zakona_o_zdravstvenoj_zastiti_65-25_compressed.pdf` (named '65-25' but pages 29–37 of **62/25**, 18.7.2025, by its running headers) and `/2026/12/Zakon-o-izmjeni-i-dopunama-Zakona-o-zdravstvenoj-zastiti.pdf` (59/26). The adopted DOCX of 57/22 drops 16 item numbers and differs from the gazette in 20 words, 6 punctuation marks and 23 capitalisations (corrected); act lists 2022–2026 show no other amending act (issues 2022/116, 2024/074, 104 unchecked) | **Ingested** (MH-342), 62/25 and 59/26 applied (215 edits) |

## Health insurance bylaws (MH-124)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о поступку остваривања права на здравствену заштиту у Републици Српској (Minister; čl. 28 st. 3) | 53/25, 105/26 | Fund's gazette pages (text layer) | **Ingested** (26), 105/26 applied (8 edits) |
| rs | Правилник о висини и начину плаћања партиципације (Minister; čl. 49 st. 5) | 112/25, 85/26 | Fund's gazette pages | **Ingested** (17), 85/26 applied (3 edits) |
| rs | Правилник о поступку утврђивања привремене спријечености за рад (Fund's Management Board; čl. 76 st. 5) | 82/26 (it repealed 15/26) | Fund's gazette pages | **Ingested** (25) |
| rs | Правилник о поступку обављања контроле извршавања закључених уговора и поступку заштите права осигураних лица (Minister; čl. 47 st. 4) | 58/24 | Fund's gazette pages | **Ingested** (15) |
| rs | Правилник о условима и поступку за обезбјеђивање медицинских средстава (Fund's Management Board; čl. 44 st. 12) | 14/25, 20/25 (correction of a form), 28/26 | Fund's gazette pages | **Ingested** (58), 28/26 applied (6 edits); the list and price list of devices not ingested |
| rs | Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације (Fund's Management Board; čl. 43 st. 7) | 69/24, 53/26 | Fund's gazette pages | **Ingested** (20), 53/26 applied (7 edits); Прилог 1–2 in the 53/26 version and as first published in 69/24 (MH-467) |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 (act lists 2024–2026: no amendment) | Fund's PDF `2025/12/2023-106_Pravilnik.pdf`: 17 scanned pages, no text layer | **Ingested in MH-425** (transcribed by hand; see MH-416 below) |
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs: 48/23 and 72/23 have a text layer whose Cyrillic is not decoded (neither `pdf_text.py` nor `font_cmap.py` reads it); 11/24, 52/25, 102/25 read | Not ingested; see MH-395 below |
| rs | Упутство о садржају медицинске и финансијске документације за поврат исплаћене накнаде плате и новчане накнаде; Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања; Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 15/26, 82/26; 48/24; 44/23, 98/26 | Fund's gazette pages | MH-395 below: the instruction and 48/24 ingested; 44/23 not readable |
| rs | Правилник о основима за закључивање уговора са даваоцима здравствених услуга у 2026. (97/25, 6/26, 34/26) и 2027. години (99/26); Одлука о специјалистичко-консултативној здравственој заштити … (96/25); the Fund's internal information-security rulebook and policy | — | Fund's page | Not ingested: yearly contracting rules and internal acts, not rules on the insured's rights |

## Health insurance bylaws, part 2 (MH-395)

The RS act lists give the dates: 44/23 (16. 5. 2023), 48/23 (1. 6. 2023), 51/23 (9. 6. 2023, a rulebook of the same title as
106/23), 72/23 (15. 8. 2023), 106/23 (8. 12. 2023), 113/23 and 36/24 (the refund instruction 15/26 repealed),
11/24 (2. 2. 2024), 48/24 (6. 6. 2024), 52/25 (20. 6. 2025), 102/25 (20. 11. 2025), 15/26 (23. 2. 2026), 82/26 (2. 9. 2026),
98/26 (20. 10. 2026).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Упутство о садржају медицинске и финансијске документације за поврат исплаћене накнаде плате и новчане накнаде (director of the Fund; čl. 87 st. 6) | 15/26, 82/26 | Fund's gazette pages (text layer) | **Ingested** (16 points, stored as `čl. 1`–`čl. 16`); 82/26 replaces annexes only |
| rs | Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања (Minister; čl. 45 st. 5) | 48/24 (it repealed 18/11, 83/11, 76/12, 14/14) | Fund's gazette pages (text layer) | **Ingested** (42); annexes 1–20 not ingested |
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs of 48/23 and 72/23 were printed with 'Microsoft: Print To PDF': the Cyrillic letters are drawn as vector outlines and are not text at all (only Latin letters, digits and punctuation are text, with a /ToUnicode map), so neither `pdf_text.py`, `font_cmap.py` nor `shifted_cyrillic.py` can read them. The Fund's old folder has captures of the same file names (2024-05, of about the same size, not downloaded; 2024-11, cut at 1 MiB) and `Pravilnik-o-postupku-utvrdj-svojstva-osig-lica_vodj-podataka-u-mat_evidenciji-i-EZK.pdf` (capture 2023-05-05), which is the Fund's **draft** (ПРИЈЕДЛОГ, March 2023), not the published text. The Ministry's archived folders hold no copy | **Ingested in MH-416** (48/23 and 72/23 transcribed by hand from renderings, below) |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 | Fund's PDF (17 scanned pages, no text layer; the old folder's capture of 2024-05 is of about the same size, that of 2024-11 is cut at 1 MiB); no other copy found | **Ingested in MH-425** (MH-416 found it a traced scan that renders cleanly; transcribed by hand, below) |
| rs | Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 44/23, 98/26 | Fund's PDF of 44/23 (`2025/12/2023-044_Pravilnik-lijekovi_liste.pdf`) is a 'Print To PDF' file like 48/23 (Cyrillic drawn as outlines); the old folder's `Pravilnik-o-postupku-stavljanja-promjeni-statusa-ili-brisanju-lijekova.pdf` is the March 2023 draft; 98/26 reads cleanly | **Ingested in MH-416** (44/23 transcribed by hand from renderings, below) |

## Health insurance bylaws, part 3 (MH-416)

The three RS rulebooks part 2 (MH-395) could not read. Searched again on 2026-12-16: the Fund's page 'Propisi → Pravilnici'
(WordPress API) holds the same files; the Wayback Machine's captures of the Fund's old folder `files/dokumenti/` hold only the
March 2023 drafts (ПРИЈЕДЛОГ) of 44/23 and 48/23, with a text layer, and the Fund's 2017 rulebook on treatment outside RS
(58/17); the National Assembly and the Government do not publish the Fund's or the Ministry's rulebooks. No readable official
copy exists, so the acts were transcribed by hand:

- **44/23, 48/23, 72/23** ('Microsoft: Print To PDF'): the Cyrillic letters are vector outlines, but digits, Latin letters
  and punctuation are text in embedded TrueType fonts. `scripts/corpus/render_outlines.py --text` (MH-416) draws both, so a
  page renders complete; the transcriptions are in `scripts/corpus/transcribed/`, and `scripts/corpus/check_transcription.py`
  checks on every build that their digits, Latin letters and punctuation are, in order, the PDF's text layer (a line-end
  hyphen may be dropped). The Cyrillic letters were proofread against the drafts (word differences checked again on the
  rendering: one slip found and fixed in 44/23). Since MH-455 they are machine-checked too: the Fund's copies are set in
  the font of 71/23 and 49/23 (MH-414, MH-447), so `scripts/corpus/outline_text.py` reads them glyph by glyph with a glyph
  table per file (`scripts/corpus/outline_glyphs/`: the 49/23 table plus the shapes it lacks, labelled from drawings; 48/23
  is printed scaled on a Letter page, so 39 of its letters round to a size one unit off), and every build compares that
  reading with the transcription word by word from the enacting sentence to the 'Број:' line
  (`check_transcription.cross_check`). The comparison found no letter read differently (3 125, 4 791 and 301 words);
  the only differences are artefacts of the reader, listed with their reasons in each act's notes (a hyphen at a line
  end in '11/06-505-63-3/23' and in '“e-beba”', where the page cannot tell a hyphenated word from a hyphen the word has
  and the transcription keeps 'e-beba'; the letter-spaced title 'П РАВИЛНИК', which the reader closes up since MH-461).
- **106/23**: not a bitmap scan but a scan traced to filled vector paths, with a white page background as the first fill;
  `render_outlines.py` now skips white fills and renders it cleanly. No text at all, but MH-455 found that its paths
  repeat letter by letter (26 435 fills on the act's pages, 280 distinct shapes, none shared with the font of 49/23).
  Since MH-461 it is machine-checked: `outline_text.py` reads it with a glyph table of its own
  (`scripts/corpus/outline_glyphs/rs-pravilnik-o-lijecenju-izvan-rs-106-23.json`, 195 shapes labelled from drawings;
  digits and punctuation are outlines too, and '(' / ')' and '“' / '”' share a shape, told apart by where the path
  starts), taking word spaces from the gaps alone on a page with no text layer, and every build compares that reading
  with the transcription word by word from the enacting sentence to 'Број: 11/06-505-186/23'. All 3 651 words agree,
  letters, digits, punctuation and case, except two line breaks after 'и/' ('и/ или' read for 'и/или', čl. 8 st. 1 and
  čl. 10 st. 2), listed as artefacts of the reader: the transcription is unchanged.
  Transcribed in MH-425 from column crops (the gazette pages sit scaled on Letter pages with mirrored margins: columns
  at x 52–266 and 279–493 on odd gazette pages, 65–279 and 292–506 on even ones; rendered at scale 3.5), every column
  proofread a second time at scale 5 and the two printing slips kept ('из ст 1. и 2.', 'Иноообразац') confirmed at
  scale 10–12. No copy to compare with: the Fund's 2017 file on the Wayback Machine (`files/dokumenti/2017_058_izvan_RS_.pdf`)
  is the amending rulebook 58/17, which shares no sentence with 106/23, no copy of 51/23 (the rulebook it repealed) was
  found, and the Fund's WordPress media hold only the proposal form of Прилог 2 and the lists of contracted institutions.
  The act lists 2023–2026 (`gazette_toc.py --gazette rs --match "LIJECENJA IZVAN|ODOBRAVANJA LIJECENJA|ZDRAVSTVENE ZASTITE
  U INOSTRANSTVU"`) list only 51/23 and 106/23: no amending act.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs; 48/23 (pp. 20–26) and 72/23 (p. 23) transcribed, 11/24, 52/25, 102/25 text layer | **Ingested** (38 articles; 72/23 and 52/25 applied, 3 edits; 11/24 and 102/25 replace forms only); forms not ingested |
| rs | Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 44/23, 98/26 | Fund's PDFs; 44/23 (pp. 39–42) transcribed, 98/26 text layer | **Ingested** (22 articles; 98/26 replaces čl. 4); form Прилог 1 not ingested |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 | Fund's PDF (traced scan, pp. 15–31); the rulebook pp. 15–19 transcribed (MH-425) | **Ingested** (29 articles); Прилог 1 (list of services, pp. 19–29) and the forms Прилог 2–3 (pp. 30–31) not ingested |

## Health insurance bylaws, repealed rulebook on medical rehabilitation (MH-447)

The RS Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације 49/23, which 69/24 repealed and still
applies to requests on proposals issued before 69/24 (its čl. 16 and 17; BIH-0156). Searched on 2026-12-17: the Fund's
page 'Propisi → Pravilnici' (WordPress API, page 25979) and media library (`/wp-json/wp/v2/media?search=…`) hold only 69/24,
53/26, the forms and an information leaflet ('Pravo-na-rehabilitaciju_2023.pdf', not the act). The Wayback Machine's CDX
listing of the Fund's old site (`www.zdravstvo-srpske.org/files/*`) holds the March 2023 draft
(`files/dokumenti/Pravilnik-o-uslov-i-postup-za-obezbjedj-med-rehabilitacije.pdf`, ПРИЈЕДЛОГ, text layer), the gazette pages
of 69/24 (`images/Pravilnik_o_uslovima_i_postupku_za_obezbjeđivanje_medicinske_rehabilitacije.pdf`), the rulebooks of 2018
and 2020–2021 it replaced (`files/regulativa/osig/2018_017_pravilnik_rehabilitacija.pdf`, `files/dokumenti/2020-106-pravilnik_rehab.pdf`,
`2021-9_rehab.pdf`), and **issue 49/23 itself, `files/dokumenti/2023-049_Pravilnik-med-reh.pdf`** (capture of 13 May 2024, the
whole issue, 15 pages; the live URL answers 404). The Fund printed it with 'Microsoft: Print To PDF' like 44/23 and 48/23
(MH-416): Cyrillic letters are vector outlines. Being set in the font of 71/23, it is read glyph by glyph by
`scripts/corpus/outline_text.py` with a table taken from 71/23's (MH-414) plus 11 shapes, not transcribed by hand
(`health_insurance_bylaws.py`). Other 2023 issues on the same path (`2023-043_Pravilnik-bolovanje.pdf`,
`2023-049_Pravilnik-med-sredstva_.pdf`, `2023-050_…`) may be read the same way. The act lists of Službeni glasnik Republike
Srpske 2023–2024 list no act amending 49/23.

The annexes of 49/23 (MH-467, 2026-12-17): the same file holds them **complete**, Прилог 1 (the List) from under the
signature on the PDF's page 5 to page 15 (gazette pp. 8–18) and Прилог 2 (the proposal form) on page 15, before the next act;
MH-447 read only the act (it stops at y = 350 on page 5). Their Cyrillic is outlines like the act's (the glyph table had all
but 3 bold shapes of the group titles, added in MH-473); the ICD codes, Latin names and digits are text. They are read glyph
by glyph by `scripts/corpus/rs_rehabilitation_annexes_49_23.py` (cells from the stroked table rules; MH-473), entries
`Prilog 1` and `Prilog 2`, and compared word by word with the draft annexes below. No other official copy
with a text layer was found: the Fund's current site posts only 69/24 and 53/26 with their annexes; the old site's CDX listing
holds the draft annexes of March 2023 (`files/dokumenti/Prilog1-Lista-bolesti-stanja-i-posljedica-povreda-za-koje-se-obezb-med-rehabilitacija.pdf`,
`files/dokumenti/Prilog2-Prijedlog-za-obezbjedjivanje-med-rehabilitacije.pdf`, captures of 5 May 2023, posted with the draft
rulebook, so a draft, not the adopted text) and a separate proposal form (`files/dokumenti/Prijedlog-za-obezbjedjivanje_med-rehabilitacije.pdf`,
capture of 21 February 2024, a Fund form, not a gazette page); the gazette's own issue PDFs need a login.
The annexes of 69/24 as first published and as replaced by 53/26 (its čl. 1 and 2) are on the gazette pages the Fund posts for
69/24 (pp. 9–17) and 53/26 (pp. 24–36), both with a text layer; `scripts/corpus/rs_rehabilitation_annexes.py` reads them
(entries `Prilog 1`, `Prilog 2`, `Prilog 1 (69/24)`, `Prilog 2 (69/24)`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације | 49/23 (repealed by 69/24 from 14. 8. 2024) | Fund's old site, Wayback capture of `files/dokumenti/2023-049_Pravilnik-med-reh.pdf`; read by `outline_text.py` (PDF pp. 1–5) and `rs_rehabilitation_annexes_49_23.py` (PDF pp. 5–15) | **Ingested** (21 articles; MH-447); Прилог 1 (list, 60 rows) and Прилог 2 (proposal form) from the same file (MH-473) |

## Property and inheritance laws (MH-135)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o stvarnim pravima (124/08, Ispravka 3/09, 58/09, 95/11, 60/15, 18/16 – U-27/14, 107/19, 1/21 – U-5/20, 119/21 – U-105/20, 21/26) | National Assembly ZIPs for 124/08 (.doc), 95/11 (.doc holding two texts: of 13 September 2011, number left blank, then of 2 June 2011, 01-887/11), 107/19 (DOCX) and 21/26 (.doc); the pages of 58/09 and 60/15 link no file but **print the law's text on the page** (HTML, `fetch_act.lines_of`). **Gazette pages** (MH-404): the Republička uprava za geodetske i imovinsko-pravne poslove (rgurs.org, 'Zakonska regulativa' > 'Zakoni') posted 'Закон о стварним правима са измјенама и допунама' (`/uploads/laws/60_1. …pdf`), one PDF with a text layer holding the gazette pages of 124/08, the Ispravka 3/09, 58/09, 95/11, 60/15 and 107/19, all the Cyrillic edition (124/08, 3/09 and 58/09 in the Cyrillic YU font 'CirTimes New Roman', read as Latin by `yu_font.decode` for the comparison with the Assembly's Latin text and as Cyrillic by `yu_font.cyrillic_paragraphs` for the act's Cyrillic text, MH-412); rgurs.org does not answer from the runner, so it is read from the Wayback Machine (captures 2023–2025, one digest). Its older site had 124/08 and 95/11 alone in a RAR (`/dokumenti/zakoni/Zakon o stvarnim pravima.rar`, the same text). The Wayback CDX search of rgurs.org lists both (the CDX API was offline for part of 2026-12-16); look there first for other RS property and cadastre acts (it also holds older gazette issues, `/text/Sluzbeni_glasnik_RS_broj…pdf`). Before MH-404 the base was compared only with the Ministry of Justice's Cyrillic copy of the adopted text (vladars.net, `/mpr/Documents/`, Wayback; FAOLEX has the same PDF). The 95/11 page prints the text of 13 September 2011 (Broj: 01-1342/11). Decisions of the Constitutional Court of RS read as PDFs (`ustavnisud.org/database/pdf/U-27_14.pdf`, `U-5_20.pdf`, `U-105_20.pdf`; the site's search answered 'Održavanje sajta'). No gazette page of 21/26 found; its Cyrillic adopted text is `usvojeni_zakoni/ci/Zakon o izmj Zakona o stvarnim pravima.zip` (MH-412) | **Ingested**, consolidated by hand (`rs_property.py`, 295 corrections to the gazette's wording, 76 edits; MH-389, MH-404), in Cyrillic (MH-412) |
| rs | Zakon o nasljeđivanju (1/09, Ispravka 55/09, 91/16, 28/19 odluka Ustavnog suda, 82/19) | National Assembly ZIPs for 1/09 (legacy .doc), 91/16 (legacy .doc; law page `zakon-o-izmjenama-i-dopunama-zakona-o-nasljedjivanju`, whose title spells 'naslјeđivanju' with a Cyrillic 'ј', so `combine=nasljeđivanju` misses it: try such spellings when the list's search finds nothing) and 82/19 (DOCX). No gazette page found; the base text was compared with the Ministry of Justice of RS's Cyrillic PDF of the law as adopted (`vladars.net/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/закон о насљеђивању.pdf`, Wayback Machine, capture of 23 May 2012): the same token for token. Constitutional Court decision U-24/18 (28/19) on čl. 30 st. 2: `ustavnisud.org/database/pdf/U-24_18.pdf`. The Ispravka 55/09 is in the act lists only (the current list prints it under the Statistics Institute; the old site's list of the issue, Wayback capture of 13 October 2010 of `www.slglasnik.org/slgl/documents/2009/055/?lang=s`, prints 'Исправка Закона о насљеђивању' last, after the BiH Competition Council, with the correction of the Zakon o krivičnom postupku); its text was not found on a free official site. Searched in MH-390: the Assembly's list, the Ministry of Justice's 207 Wayback captures of `mpr/Documents/`, web searches. Searched in MH-399 (2026-12-16): the Wayback captures of the Ministry's other folders (`mpr/PAO/`, `mpr/Ispiti/`, `mpr/media/`, 2,545 URLs in all: only the law as adopted and two news pages on the 2019 amendment); the old gazette site in the Wayback Machine, where each issue's PDF was `static/uploads/documents/secure/<year>/<language>/broj_NNN.pdf` (host `81.94.2.51`) and every captured one, 2009 included, answers 401 (login), the act HTML under `restricted/html/` has no 2009 capture, and `free/` holds two acts of 2004; Wayback URL searches for 'nasljeđ'/'насљеђ'/'ispravk' on esrpska.com (the Government's citizen portal; not reachable from the runner live), ustavnisud.org (only the 2012 correction of the law on the Court) and vrhovnisud-rs.org (none); the High Judicial and Prosecutorial Council's portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<n>`, downloads 17262–17292 and 18118–18136: RS laws posted by courts, such as the Zakon o notarima and the Zakon o vanparničnom postupku, not this law); web searches in Cyrillic and Latin for the correction and for čl. 12 st. 3 ('očev dio', 'majčin dio'): only commercial or law-office copies (paragraf.ba, advokat-prnjavorac.com, advokati-blagojevic.com, legalist.ba, harmonius.org), not sources of this corpus. The Wayback Machine refused URL searches over all of vladars.net, pravosudje.ba and narodnaskupstinars.net (504/503) | **Ingested** (MH-390, `scripts/corpus/rs_inheritance.py`; 91/16 and 82/19 applied, 19 edits); **55/09 not applied**: searched in MH-399 and not found; it needs the gazette's paid edition or a library copy of issue 55/09 |
| rs | Zakon o premjeru i katastru Republike Srpske (6/12, 110/16, 22/18 Constitutional Court U-6/17, 62/18, 95/19 Constitutional Court U-74/18, 90/23) | National Assembly ZIPs for 6/12 (`zakon_o_katastru_0.zip`, legacy .doc), 110/16, 62/18 and 90/23; gazette pages of all four in one PDF from the Republic Administration for Geodetic and Property Affairs (rgurs.org, 'Propisi → Zakoni', `/sr-lat/zakon/1/zakoni`, file `48_1. Закон о премјеру и катастру Републике Српске са измјенама и допунама.pdf`; the server omits its intermediate certificate, which `rs_cadastre.py` fetches from the certificate's AIA address). The 6/12 pages' text layer spaces words into syllables, compared letter by letter (`rs_education` option `spaced`). Constitutional Court decisions as PDFs on ustavnisud.org (`/database/pdf/U-6_17.pdf`, `U-74_18.pdf`). 90/23 čl. 47 asked the Legislative Committee for a consolidated text; none is in the act lists (2011–2026, 1,925 issues). Bylaws for MH-136 in the act lists: Pravilnik o načinu osnivanja i održavanja katastra nepokretnosti Republike Srpske (11/14, amended 25/14, 31/15), Pravilnik o načinu osnivanja i održavanja katastra vodova (11/14, amended 14/21, 33/26), Pravilnik o katastarskom klasiranju i bonitiranju zemljišta (Government consent 67/14) | **Ingested**, consolidated by hand with `scripts/corpus/rs_cadastre.py` (90 corrections, 211 edits) |
| rs | Zakon o zemljišnim knjigama Republike Srpske (74/02, the High Representative's decision 59/02 imposing it; 67/03, 46/04, 109/05, 119/08), which čl. 189 and 198 of the Zakon o premjeru i katastru RS keep in force for the use and maintenance of the land register until the cadastre of real property is established in a cadastral municipality | rgurs.org, 'Propisi → Zakoni' (`/sr-lat/zakon/1/zakoni`), `85_1. Закон о земљишним књигама Републике Српске са измјенама и допунама.pdf`: the gazette pages of 74/02 with the decision, 67/03, 46/04, 109/05 and 119/08 with their ukazi. The pages are the **Cyrillic** edition set in the YU Cyrillic font ('CirTimes New Roman', glyph widths of Cyrillic letters), whose text layer carries the letters on ASCII keys like the Latin YU font: decoded to Cyrillic by `yu_font.cyrillic_paragraphs` (only text in that font; Roman numerals are set in Times New Roman). The certificate chain lacks the intermediate (fetched as in `rs_cadastre.py`). No adopted text on the National Assembly's site (its list starts in December 2003; MH-135 found 119/08's page with no file) | **Ingested** (`rs_land_register.py`, MH-402): 67/03 with 46/04, 109/05, 119/08 applied (20 edits); 74/02 compared word by word as a check |
| rs | Older registration laws that čl. 189 and 198 of the Zakon o premjeru i katastru RS keep in force for the use and maintenance of the older registers until the cadastre of real property is established in a cadastral municipality: Zakon o zemljišnim knjigama Republike Srpske (74/02, the High Representative's decision 59/02 imposing it, 67/03, 46/04, 109/05, 119/08), Zakon o premjeru i katastru nepokretnosti (34/06, 110/08, 15/10), Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10) | rgurs.org posts each 'sa izmjenama i dopunama' as gazette pages in the old YU font (`85_1. Закон о земљишним књигама …pdf`: 74/02 with the decision, 67/03 and the later amending laws; `84_1. Закон о премјеру и катастру непокретности …pdf`; `83_1. Закон о одржавању премјера и катастра земљишта …pdf`); 19/96 is older than the National Assembly's list | **Not ingested**: they still apply in part (MH-391 read čl. 187, 189–192 and 198); filed as MH-402 (land register law) and MH-403 (the two cadastre laws). MH-402 ingested the Zakon o zemljišnim knjigama Republike Srpske (row above). MH-403 ingested the Zakon o premjeru i katastru nepokretnosti (next row); MH-409 ingested the Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10; corpus row 'Закон о одржавању премера и катастра земљишта'): rgurs.org's `83_1. …pdf` holds 19/96 as a fax scan with no text layer (pages 1–3, 13 CCITT G4 strips each), which `scripts/corpus/g4.py` (standard library) renders to PNG for a hand transcription (`scripts/corpus/transcribed/rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista-19-96.txt`, not machine-checked; the recipe checks the PDF's SHA-256 so that a changed file is read again), and 15/10 with a YU-font text layer (page 4); the National Assembly's page prints 15/10 (HTML). No other copy of 19/96 was looked for |
| rs | Zakon o premjeru i katastru nepokretnosti (34/06, 110/08, 15/10), one of the older laws of the row above | National Assembly: 34/06 as a ZIP (`Zakon_o_premjeru_i_katastaru_nepokretnosti_0.zip`, legacy .doc without its Word list numbers), 110/08 and 15/10 printed on their law pages (HTML, `zakon-o-izmjenama-i-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti-1`, `zakon-o-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti`); the list also has the earlier law of the same title (55/03, 46/04, 67/05), which 34/06 čl. 51 repealed. Gazette pages of all three in rgurs.org's `84_1. Закон о премјеру и катастру непокретности са измјенама и допунама.pdf` (34/06 pp. 14–22, 110/08 pp. 23–24, 15/10 pp. 20–21): text layer in the old YU Cyrillic fonts ('CirTimes'), Cyrillic on ASCII code points, read as Cyrillic by `yu_font.py` `cyrillic_paragraphs` (`rs_education` gazette page option `"decode": "yu_cyrillic"`, MH-413; MH-403 read it as Latin); no Cyrillic adopted text of 34/06 was found on the Assembly's site (`…_ci.zip`, `…_ci.doc`: 404). Act lists 2006–2011 read for MH-403 (`gazette_toc.py --match "PREMJERU I KATASTRU"`, 2011–2026 for MH-391) | **Ingested** (MH-403, `scripts/corpus/rs_cadastre.py`; 61 corrections to the gazette's wording, 26 edits; recorded in Cyrillic since MH-413); still applies in part (6/12 čl. 185, 187, 189, 198; the act's notes) |

## Property and inheritance bylaws (MH-136)

- **RS**: the Republic Administration for Geodetic and Property Affairs (RUGIPP) posts the gazette pages of its rulebooks
  under 'Propisi → Pravilnici' (`https://www.rgurs.org/sr-lat/zakon/2/pravilnici`; 'Uredbe' is `/zakon/3/…`, 'Odluke i
  uputstva' `/zakon/4/…`), each 'са измјенама и допунама' file holding the amending rulebooks after the base text; the server
  omits its intermediate certificate (fetched from the certificate's AIA address, as in `rs_cadastre.py`). The pages of 2012
  space words into syllables in their text layer (`pdf_text.py` `syllable_spaces`). The Zakon o nasljeđivanju RS calls for no
  bylaw. Ingested five (table). Not ingested (filed as MH-419): Правилник о поступању у земљишно-књижним стварима са
  измјенама и допунама (under the Zakon o zemljišnim knjigama RS), Правилник о начину оснивања и одржавања катастра водова са
  измјенама и допунама (the file holds 11/14 and a later rulebook with its amendment), Правилник о катастарском класирању и
  бонитирању земљишта, the rulebooks on the books of deposited contracts (књига уложених уговора), the Notary Chamber of RS's
  Одлука о висини накнаде за вођење Уписника тестамената (68/23, 35/26, act lists), and the Government's
  uredbe under Zakon o stvarnim pravima čl. 348 st. 10 and čl. 348a st. 3 (not on rgurs.org; vladars.net does not answer from
  the runner). The technical rulebooks of the cadastre law (geodetic works, licences, examinations, digital plans and archive,
  GIS, data issue, building outlines, survey reports; ZPK čl. 179) are left to a cadastre sweep, if one is planned.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и јединица локалне самоуправе (20/12) | rgurs.org `138_1. Правилник о поступку јавног конкурса.pdf` (gazette pages, syllable-spaced text layer) | **Ingested** (27 articles) |
| rs | Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (11/14, 25/14, 31/15) | rgurs.org `136_1. … са измјенама и допунама.pdf` (gazette pages of all three) | **Ingested**, 25/14 and 31/15 applied (14 edits); forms not ingested |
| rs | Правилник о финансирању комисија за излагање на јавни увид података о непокретностима и утврђивање права на непокретностима (25/14) | rgurs.org `135_1. …pdf` | **Ingested** (5 articles) |
| rs | Правилник о садржају и начину вођења Регистра цијена непокретности (2/18) | rgurs.org `149_1. …pdf` | **Ingested** (30 articles); Прилог 1–2 not ingested |
| rs | Правилник о начину оснивања и одржавања система масовне процјене вриједности непокретности и садржају и начину вођења Регистра процијењених вриједности непокретности (92/24, 81/26) | rgurs.org `208_1. … СА ИЗМЈЕНАМА И ДОПУНАМА.pdf` | **Ingested**, 81/26 applied (7 edits); Прилог 1–5 not ingested |

## Property and inheritance bylaws, part 2 (MH-419)

- **RS**: rgurs.org 'Propisi → Pravilnici' (MH-136): ingested the land register procedure rulebook (`150_1. …pdf`, 105/03 with
  23/07, YU Cyrillic font `CirTimes`), the rulebook on the cadastre of utility lines (`139_1. …pdf`: 11/14 with its amending
  rulebooks 14/21 and 33/26, one rulebook in force, not two) and the rulebook on cadastral classification and grading
  (`142_1. …pdf`, 74/14). **Not ingested**: the rulebooks on the books of deposited contracts, `146_1. …pdf` (the base text is three
  scanned pages without a text layer; only the amending rulebook 6/02 has text) and `147_1. …pdf` (60/05:
  only its first page, čl. 1–7, has a text layer; p. 18 with čl. 8–13 and the forms are scans; the amending rulebook 29/18 has
  text); filed as a
  follow-up. The Notary Chamber of RS (`notarrs.com`, WordPress; its media API answers only with a browser User-Agent) posts
  the Одлука о висини накнаде за вођење Уписника тестамената 68/23 (gazette pages with a text layer, decision 1805/2023)
  and 35/26 (`wp-content/uploads/2026/05/ODLUKA-UT-2026-22052026125730.pdf`, a scan without a text layer; decision 1036/2026,
  which repeals 1805/2023 and is made under the Minister of Justice's Pravilnik o vođenju upisnika o sačinjenim, pohranjenim,
  opozvanim i proglašenim testamentima, 6/26, also a scan on the same site); the act lists show 11/17, 68/23 and 35/26 under
  that title. Not ingested: the decision in force is a scan (and the Pravilnik 6/26 implements the notaries law, not the
  inheritance law); filed as a follow-up with the 146/147 rulebooks. The Government's uredbe under the Zakon o stvarnim pravima
  čl. 348 st. 10 and čl. 348a st. 3: not on rgurs.org's 'Uredbe' list; vladars.net and vladars.rs time out from the runner and
  the Wayback Machine's CDX answered 503/504 for the queries tried. Not found.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Правилник о поступању у земљишнокњижним стварима (105/03, 23/07) | rgurs.org `150_1. …pdf` | **Ingested** (44 articles; 2 edits) |
| rs | Правилник о начину оснивања и одржавања катастра водова (11/14, 14/21, 33/26) | rgurs.org `139_1. …pdf` | **Ingested** (49 articles; 21 edits); Прилог 1–11 not ingested |
| rs | Правилник о катастарском класирању и бонитирању земљишта (74/14) | rgurs.org `142_1. …pdf` | **Ingested** (59 articles) |
| rs | Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова (45/01, 6/02); Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда … (60/05, 29/18) | rgurs.org `146_1.`, `147_1. …pdf` | Not ingested here (base texts scanned); **ingested in MH-430** (part 3, below) |
| rs | Одлука Нотарске коморе о висини накнаде за вођење Уписника тестамената (35/26; 68/23 repealed) | notarrs.com | Not ingested here (35/26 is a scan); **ingested in MH-430** (part 3, below) |
| rs | uredbe under Zakon o stvarnim pravima čl. 348 st. 10, čl. 348a st. 3 | — | **Not found** |

## Property and inheritance bylaws, part 3 (MH-430)

The three RS acts part 2 (MH-419, above) found only as scans, same recipe (`scripts/corpus/property_bylaws.py`, act option
`read_scanned`: the PDF pages with a text layer are read from it, act `text_pages`, and the scanned pages from a hand
transcription in `scripts/corpus/transcribed/`, in the format of MH-416). Read on 2026-12-16. The scans were rendered with
pdf.js (the JPEG of `147_1.`, the 35 bilevel image strips a page of `146_1.`, the CCITT fax image of the notarrs.com file),
each column zoomed, transcribed and proofread a second time against the renderings; none had an uncertain reading. Nothing
transcribed is machine-checked (no text layer to compare with). Amendment checks: MH-419's scan of the act lists of
Službeni glasnik Republike Srpske 2002–2026 and a new scan of 1996–2002 (`gazette_toc.py --gazette rs --from 1996 --to
2002 --match "ULOZENIH UGOVORA" --match "UPISNIKA TESTAMENATA"`; 349 issues, 100 of them list no act and their PDFs were not
conclusive, named in the act's notes), which gives the base rulebook of `146_1.` as 45/01 (18. 9. 2001, also on the scan's
running header) and an earlier Упутство о вођењу књиге уложених уговора о откупу стамбених зграда и станова (29/97, not
read; the rulebook neither names nor repeals it).

- **Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда, пословних просторија и гаража**
  (60/05, 29/18): PDF p. 1 (gazette p. 17, čl. 1–7) from its text layer (YU Cyrillic font, `yu_cyrillic`), p. 2 (gazette p.
  18, čl. 8–13) transcribed; the forms (Прилог 1–5) not ingested. 29/18 (p. 6, text layer) applied.
- **Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова** (45/01, 6/02): the base rulebook
  (gazette p. 942) transcribed; the forms (pp. 943–944) not ingested; 6/02 (p. 4, text layer) applied.
- **Одлука о висини накнаде за вођење Уписника тестамената** of the Notary Chamber of RS (35/26): transcribed. Its legal
  basis was checked first, as the issue asked: the Chamber's Statute (83/23) čl. 23 and 50 and the Minister of Justice's
  Правилник о вођењу уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима (6/26) čl. 15 st. 2. That
  Pravilnik (a two-page gazette scan on notarrs.com, `wp-content/uploads/2026/01/PRAVILNIK-TESTAMENTI-29012026092928.pdf`;
  its enacting sentence read) is made under the Zakon o vanparničnom postupku čl. 207 st. 3 and the Zakon o republičkoj
  upravi čl. 76 st. 2, not under the notaries law as part 2 noted; the register of wills serves the probate procedure, so the
  decision is taken as an inheritance bylaw. The Pravilnik 6/26 itself (it repeals the rulebook 61/15) and the Zakon o
  vanparničnom postupku are not in corpus/; the Pravilnik is filed as MH-434.
- **Правилник о вођењу Уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима** of the Minister of Justice
  (6/26; MH-434, read 2026-12-17): the Notary Chamber's two-page scan (`PRAVILNIK-TESTAMENTI-29012026092928.pdf`, gazette
  pp. 6–7, no text layer; the server answers only a browser User-Agent) transcribed by hand from pdf.js renderings (each
  column in five overlapping parts zoomed four times, proofread a second time against renderings cut differently; no
  uncertain reading), read by `read_scanned` with no `text_pages`. The rulebook starts in the lower left column of p. 6
  after two Government decisions (not read). Amendments: the act lists of 2026 (`gazette_toc.py --gazette rs --from 2026
  --to 2026 --match TESTAMEN`, issues 1–120, all listing acts) list the rulebook (6/26) and the fee decision (35/26) only.
  Note for later scans: `--match TESTAMENT` misses 'тестамената' (TESTAMEN-ATA) and `--match TESTAMENAT` misses
  'тестаментима'; `TESTAMEN` finds both. The repealed rulebook 61/15 (Правилник о вођењу Уписника о сачињеним, похрањеним
  и проглашеним нотарским тестаментима) is not ingested: no longer in force. **The Zakon o vanparničnom postupku of RS**
  (36/09, 91/16, 16/23, 27/24), the law the rulebook is made under (čl. 207 st. 3), is not in corpus/ and no planned issue
  covers it (MH-85, the civil procedure sweep's ingest, names the civil procedure and enforcement laws only); MH-399's search saw it posted by courts on the
  judicial portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<n>`, in the ranges 17262–17292 and 18118–18136). Filed as MH-440.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда, пословних просторија и гаража (60/05, 29/18) | rgurs.org `147_1. …pdf` (p. 17 text layer, p. 18 scan) | **Ingested** (13 articles and čl. 1a; p. 18 transcribed; 4 edits) |
| rs | Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова (45/01, 6/02) | rgurs.org `146_1. …pdf` (45/01 scan, 6/02 text layer) | **Ingested** (11 articles and čl. 10a, 10b; transcribed; 3 edits) |
| rs | Одлука о висини накнаде за вођење Уписника тестамената (35/26) | notarrs.com `ODLUKA-UT-2026-22052026125730.pdf` (scan) | **Ingested** (6 articles; transcribed) |
| rs | Правилник о вођењу Уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима (6/26) | notarrs.com `PRAVILNIK-TESTAMENTI-29012026092928.pdf` (scan) | **Ingested in MH-434** (17 articles; transcribed) |

## Pension and disability insurance laws (MH-129)

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o penzijskom i invalidskom osiguranju (134/11, 82/13, 96/13 Constitutional Court U-38/12, 103/15, 111/21, 15/22, 132/22, 43/23 Constitutional Court U-95/21, 105/24 Constitutional Court U-76/23) | National Assembly adopted texts: `/la/akti/usvojeni-zakoni/zakon-o-penzijskom-i-invalidskom-osiguranju` (134/11, `Zakon_o_PIO_6.zip`, legacy `.doc`, Latin, paragraph and item numbers kept as Word list numbering), `zakon-o-izmjenama-i-dopunama-…` (82/13, text in the page body), Cyrillic `/ci/…/zakon-o-izmjenama-i-dopunama-…-0` (103/15, `.doc`; the Latin page answers 'Stranica nije pronađena'), `zakon-o-izmjeni-…-0` (15/22, DOCX), `zakon-o-dopuni-…` (132/22, DOCX). The Assembly's page of 111/21 (`zakon-o-izmjeni-…`, both scripts) attaches the Zakon o izmjenama i dopunama Zakona o Penzijskom rezervnom fondu RS instead. The Pension and Disability Insurance Fund's uploads of 2025-08 in the Wayback Machine (CDX `url=fondpiors.org/&matchType=prefix&filter=mimetype:application/pdf`; fondpiors.org itself does not answer): a Cyrillic Word copy of 134/11 printed to PDF (`268_zakon-o-pio.pdf`, ends with the Assembly's signature block, **not a gazette page**), the gazette pages of 103/15 (text layer), 111/21 (`zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju.pdf`, text layer) and 15/22 (`zakon-o-izmjeni-zakona-o-pio.pdf`, a scan, transcribed); `broj-96.-novi.pdf` is an unrelated one-page scan. Gazette pages of 134/11, 82/13 and 132/22 (MH-405): the Ministry of Labour and Veterans' and Disabled Persons' Protection's folder in the Wayback Machine (CDX `url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/&matchType=prefix&filter=mimetype:application/pdf`, answered in seconds where the domain-wide query timed out; the Latin `sr-SP-Latn/…/mpb/` prefix lists nothing, `vladars.rs/…/mpb/` holds no pension law text) holds `PAO/Documents/Zakon-PIO.pdf` (134/11, issue pages 1–17, text layer with a space at every hyphenation point) and `Zakon-PIO-Izmjene1.pdf` (82/13, issue pages 1–2), and `Zakon-PIO-Izmjene2`–`4` (pages of 103/15, 15/22, 111/21); 132/22 is on issue page 20, one of the three pages the Health Insurance Fund of RS posts for its own law (zdravstvo-srpske.org `2025/12/2022-132_dopune-ZOO.pdf`, shifted Cyrillic code points). The Fund's older uploads (`fondpiors.org/uploads/`, `/wp/wp-content/uploads/`, `/docs/`) hold no other gazette page of this law: `uploads/zakon_o_pio.pdf` (2011-12-16) and `docs/zakon_pio.pdf` (2009) are the 2005 consolidated text of the earlier law (32/00 … 67/05), `Pages-from-116.pdf` is part of a budget law and `Broj-96.-NOVI.pdf` a page of 96/21 (statistics). The gazette page of 134/11 differs from the adopted text (and from the Fund's Word copy, which follows it) in some 100 places of wording and punctuation, corrected to the gazette. Constitutional Court decisions on ustavnisud.org (search below) | **Ingested** (MH-393), consolidated by hand with `scripts/corpus/rs_pension.py` (60 edits); base text and every amending law checked against a gazette page (MH-405); the gazette pages of the three decisions not read |

## Pension and disability insurance bylaws (MH-130)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем (Minister; čl. 34 st. 8) | 57/13, 45/14 | Ministry's folder: `PAO/Documents/Pravilnik-Radna-mjesta-uvecani-staz.pdf` and `…-Izmjena1.pdf` (gazette pages, text layer) | **Ingested** (16 + čl. 12a), 45/14 applied (1 edit); Прилог 1 (methodology) not ingested |
| rs | Правилник о Листи професионалних болести (Minister; čl. 53 st. 2) | 84/18 (it repealed 116/12); amended 103/25 | Ministry's folder: `PAO/Documents/Pravilnik o listi profesionalnih bolesti.pdf` (snapshot 2022-03-08, gazette pages 84/18, text layer); the older `Pravilnik-Lista-prof-bolesti.pdf` is 116/12. 103/25: not in the Ministry's or the Fund's captures (MH-130), not on the Fund's live page of regulations (MH-414); the Ministry's folder `mpb/Documents/` holds the **draft** for consultation, `Нацрт Правилника о измјени Правилника о Листи професионалних болести листа.docx` (October 2025, Wayback capture 2025-11-23): it replaces Прилог 1 and inserts 'најкасније' after 'иновира се' in čl. 6 st. 2. Web searches found only a commercial copy (paragraf.ba) | **Ingested** (8); the list (Прилог 1) not ingested; **103/25 not applied**: adopted text not found (a draft is not the text; MH-414) |
| rs | Правилник о Листи тјелесних оштећења (Minister; čl. 32 st. 5) | 84/18 (it repealed 116/12); amended 103/25 | Ministry's folder: `PAO/Documents/Pravilnik o listi tjelesnih ostecenja.pdf` (gazette pages 84/18); `Pravilnik-Lista-tjelesnih-ostecenja.pdf` is 116/12. 103/25: as for the list of professional diseases; the draft `Нацрт Правилника о измјени Правилника o Листи тјелесних оштећења.doc` (October 2025, capture 2025-11-23) replaces Прилог 1 and inserts 'најкасније' in čl. 4 st. 2 | **Ingested** (6); the list not ingested; **103/25 not applied**: adopted text not found (MH-414) |
| rs | Уредба о медицинском вјештачењу у пензијском и инвалидском осигурању (Government; čl. 124 st. 2) | 71/23 (10. 8. 2023; it repealed 2/13, its čl. 45) | **The Pension Fund's live copy, complete**: `http://www.fondpiors.org/wp-content/uploads/2025/08/uredba.pdf` (10 380 214 bytes, SHA-256 7f6f832f…cd214; listed on the Fund's page of regulations, `?page_id=91`; only over http, and the host answered intermittently on 2026-12-16). Like the earlier copies (the Ministry's `Uredba o medicinskom vjestacenju u PiO osiguranju.pdf`, snapshot 2024-04-24; the Fund's `wp/wp-content/uploads/2023/08/Uredba.pdf`; all held by the Wayback Machine cut at 1 MiB or 5 MiB, the 2025 upload too, capture of 2026-01-19), a 'Print to PDF' file of the gazette pages 1–15 of issue 71 whose Cyrillic is drawn as vector outlines, one filled path per glyph. Read by `scripts/corpus/outline_text.py` (MH-414): glyph shapes keyed by their path operators and size, labelled once (`scripts/corpus/outline_glyphs/rs-uredba-o-medicinskom-vjestacenju-71-23.json`), letter case from height. 2/13: Ministry's folder `PAO/Documents/Uredba-Medicinska-vjestacenja-PIO.pdf` (read in MH-130, 46 articles) | **Ingested** (MH-414): 71/23, 46 articles; Прилог 1 (forms) and Прилог 2 (list of medical documentation) not ingested; act lists 2023–2026 show no amending act. 2/13 not ingested (repealed) |
| rs | Pravilnik of the Minister of Finance (čl. 158 st. 3, čl. 181 st. 2) | — | čl. 157–159 were deleted (MH-393) | Not applicable |
| rs | Одлука о одређивању износа најниже пензије, Одлука о (ванредном) усклађивању пензија и општег бода (Government; čl. 84a, 85) | yearly (e.g. 4/25, 64/26) | — | Not ingested: yearly amounts, not rules |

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

## Agricultural land law (MH-471)

The RS Zakon o poljoprivrednom zemljištu, which the candidate BIH-0229 needs for the notion of agricultural land (gap found
in MH-466). Recipe: `scripts/corpus/rs_agricultural_land.py` (rs_education.build, option "cyrillic"). Searched on
2026-12-17: the National Assembly of RS's adopted laws (`combine=poljoprivrednom zemlji`, Latin and Cyrillic lists: the law,
six amending laws, and 49/04, which amended the earlier law 14/04); the Ministry of Agriculture, Forestry and Water
Management's folder `mps/Documents/` in the Wayback Machine (CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/`); rgurs.org
in the Wayback Machine (CDX); act lists of Službeni glasnik Republike Srpske 2006–2026 (`gazette_toc.py --gazette rs --from
2006 --to 2026 --match "POLJOPRIVREDNOM ZEMLJI" --match "POLJOPRIVREDNO ZEMLJI"`) and of Službeni glasnik BiH 2020 (for
U-8/19; it lists no decision of the Constitutional Court); ustavnisud.ba; web searches.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o poljoprivrednom zemljištu (National Assembly) | 93/06, 86/07, 14/10, 5/12, 58/19, 119/21, 106/22 | Assembly: 93/06 `Zakon_o_poljoprivrednom_zemljistu_2.zip` (legacy .doc, Latin; `_0.zip` is the Cyrillic .doc), 86/07 text printed on its law page, 14/10 `izmjene_i_dopune_Zakona_o_poljoprivrednom_zemljistu_0.zip` (.doc), 58/19 `Zakona izmj dop Zak poljoprivrednom zemljistu_ci.zip` (Cyrillic .doc; **the Latin `_la.zip` holds an empty file**), 119/21 and 106/22 `lat … _la.zip` (DOCX). **5/12: the Assembly's page (`…-zakona-o-poljoprivrednom-zemljistu-1`) attaches the 2006 law** (Latin `_1.zip` and Cyrillic `_0.zip` alike), so it has no adopted text. **Gazette pages of all seven laws**: rgurs.org `uploads/laws/81_1. Закон о пољопривредном земљишту са измјенама и допунама.pdf` (Wayback capture 2023-03-14; rgurs.org does not answer), 35 pages: 93/06, 86/07 and 14/10 in the Cyrillic YU font 'CirTimes New Roman' (`yu_font.cyrillic_paragraphs`; superscripts marked by `pdf_text.py`, read with the page option `superscripts`), 5/12 with a space at every hyphenation point (`syllable_spaces`), 58/19, 119/21, 106/22 plain; the Assembly's older site had the same law in `/dokumenti/zakoni/Zakon o poljoprivrednom zemljistu.rar` (2016 capture, not used). The Ministry of Agriculture's `mps/Documents/закон о пољопривредном земљишту 93 06.pdf`, `… 86 07.pdf`, `… 14 10.pdf` are Cyrillic printouts of the adopted texts, not gazette pages | **Ingested**, consolidated by hand (78 corrections to the gazette's wording, 173 edits; MH-471), in Cyrillic |
| rs | Constitutional Court of RS decisions on the law | — | Act lists name decisions by number only; the citations in the amending laws name none | None found (not conclusive) |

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

## Spatial planning and legalisation laws (MH-490)

The RS Zakon o uređenju prostora i građenju and the Zakon o legalizaciji bespravno izgrađenih objekata, on which the RS Zakon o
poljoprivrednom zemljištu makes the change of purpose of agricultural land depend (gap found in MH-483). Recipe:
`scripts/corpus/rs_spatial_planning.py` (rs_education.build, option "cyrillic"). Searched on 2026-12-17: the National
Assembly of RS's adopted laws (`combine=uređenju prostora`, `combine=legalizacij`, `combine=bespravno`, Latin and Cyrillic
law pages); the Ministry for Spatial Planning, Civil Engineering and Ecology's folder `mgr/Documents/` in the Wayback Machine
(CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mgr/`; a wider CDX search of vladars.net failed, the Internet Archive
being offline that afternoon); act lists of Službeni glasnik Republike Srpske 2013–2026 (`gazette_toc.py --gazette rs --from
2013 --to 2026 --match "UREDJENJU PROSTORA" --match "UREDENJU PROSTORA" --match LEGALIZACIJ --match BESPRAVNO`); every
decision of the Constitutional Court of RS listed in 2/15 and 104/18 (ustavnisud.org `/database/pdf/U-NN_YY.pdf`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o uređenju prostora i građenju (National Assembly) | 40/13, 106/15, 3/16 (ispravka), 84/19 | Assembly: 40/13 `Zakon_o_uredjenju_prostora_i_gradjenju.zip` (legacy .doc, Latin; the section numbers are Word list numbering, not in the text), its Cyrillic page `Zakon_o_uredjenju _prostora_i_gradjenju.zip`; 106/15 `zakon o uredjenju prostora i gradjenju_la.zip` and `Zakon_o_uredjenju_prostora_i_gradjenju_ci.zip` (DOCX); 84/19 `Zak o izmj i dop Zak o uredjenju prostora i gradjenju_la.zip` (DOCX) and `…_ci.zip` (legacy .doc). **Gazette text of 40/13**: the Ministry's `mgr/Documents/Закон о уређењу простора и грађењу_005673978.pdf` (Wayback capture 2015-05-28), 45 pages in the gazette's typesetting with 'с.р.' but without running headers or page numbers; spaces at every hyphenation point (`syllable_spaces`); Latin look-alike letters inside 21 Cyrillic words (page option `lookalikes`). The Ministry's PDFs of 106/15 (`…_599100601.pdf`, 2018) and 84/19 (`…_300077961.pdf`, 2020) are Cyrillic copies of the adopted texts, **not gazette pages**; no gazette page of 106/15 or 84/19 was found. 3/16: the Ministry's PDF of the correction (`Исправка …_334317133.pdf`, 2019). `mgr/PAO/Documents/Zakon_o_uredjenju_prostora_i_gradjenju.pdf` is the Government's draft of 2007 (another law), not used | **Ingested**, consolidated by hand (102 corrections, 121 edits; MH-490), in Cyrillic; chapter V (legalisation) deleted by 84/19 |
| rs | Constitutional Court of RS, U-82/13 (22 December 2014; čl. 161, 162, 163 st. 1–3 and 5, 164 unconstitutional) and U-3/16 (31 October 2018; čl. 160а) | 2/15, 104/18 | ustavnisud.org `U-82_13.pdf`, `U-3_16.pdf` (text layer); the other decisions listed in 2/15 (U-46/13, 57/13, 60/13, 66/13, 67/13) and 104/18 (U-47/17, 62/17, 69/17, 101/17, 104/17) concern other acts | Applied (the articles were later deleted by 106/15 and 84/19) |
| rs | Zakon o legalizaciji bespravno izgrađenih objekata (National Assembly) | 62/18, 93/22 | Assembly: 62/18 `Zakon o legal bespravno izgradjenih objekata_la.zip` (legacy .doc, Latin) and `Zak legal izgradjenih objekata_ci.zip`; 93/22 `lat Zakon o izmj i dop Zakona o legalizaciji bespravno izgradjenih objekata_la.zip` (DOCX) and `Zakona o izmj i dop … , hp_ci.zip` (legacy .doc). The Ministry's `mgr/Documents/Закон о легализацији бесправно изграђених објеката_046787303.pdf` (Wayback capture 2022-10-06) is a Cyrillic copy of 62/18 as adopted (no 'с.р.'), used as `base_copy`. **No gazette page of 62/18 or 93/22 was found** | **Ingested** (0 corrections, 7 edits; MH-490), in Cyrillic |
| rs | Uredba o uslovima, načinu obračuna i plaćanju naknade za legalizaciju objekata (Government) | 97/13, 23/16 | Act lists; the Ministry's `mgr/Documents/uredba o uslovima, nacinu obracuna i placanju naknade za legalizaciju.pdf` (Wayback, 2019) | Not ingested: a bylaw of the 2013 law's chapter V, which 84/19 deleted |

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
