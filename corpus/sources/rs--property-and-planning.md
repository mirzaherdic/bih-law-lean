# Sources: Republika Srpska: property, inheritance, agricultural land, spatial planning

Part of `corpus/sources/rs.md`, which names the other parts; moved here word for word.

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
