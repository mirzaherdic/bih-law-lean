# Sources: Republika Srpska: health insurance and pensions

Part of `corpus/sources/rs.md`, which names the other parts; moved here word for word.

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

## Social card, voluntary pension funds, Pension Reserve Fund, social protection rulebooks (MH-3041)

Built by `scripts/corpus/rs_social_security.py`; read on 2026-12-29. Dates and amendments: the act lists of the gazette 2006–2026 (`gazette_toc.py`); issues without a conclusive list are in each `meta.json`.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Закон о социјалној карти | 62/25 (18. 7. 2025) | Institute for Social Protection of RS (zszrs.org, `/dokumenti/социјална-заштита/`): gazette page, text layer | **Ingested** (27) |
| Правилник о техничким условима за успостављање и вођење Социјалне карте | 115/26 (4. 12. 2026) | act list only; not on the Institute's page nor in a web search; the Ministry's pages on vladars.rs time out | Not found; MH-3268 looks once more |
| Закон о добровољним пензијским фондовима и пензијским плановима | 13/09, 107/19, 100/25 (18. 11. 2025) | Insurance Agency of RS (azors.rs.ba, `wp-content/uploads/2022/06/`, `2025/11/broj100.pdf`): its own copies of 13/09 and 107/19, a scan of 100/25 | **Ingested** (107), 60 edits |
| Закон о Пензијском резервном фонду | 73/08, 50/10, 102/12, 20/18, 111/21 (act lists) | see below | Not ingested; MH-3268 |
| Правилник о хранитељству | 27/14 | Institute, text layer | **Ingested** (25 and Прилог 1) |
| Правилник о самосталном обављању послова социјалне заштите | 90/17 | Institute, text layer without word spaces | **Ingested** (10) |

- **Pension Reserve Fund**: the page "Регулатива" of the fund's company, pref.rs.ba, says that unofficial consolidated texts are attached. The page was read; the site then answered 429 (Retry-After 3600), so the attachments
  were not reached and nothing of the law was read. narodnaskupstinars.net refused connections, vladars.rs and vladars.net timed out, web.archive.org answered 429, the page for 111/21 on mup.vladars.rs timed out.
- **Lists of professional diseases and bodily damage, 103/25**: searched once more (web search; the Ministry's pages time out). The act list confirms the two amending rulebooks of 25. 11. 2025. The adopted text is only on a paid site, which is not used: not found.
- **Rulebooks under the social protection law 37/12 on the Institute's page, not ingested** (scans without a text layer unless said otherwise; `wp-content/uploads/2024/04/<no.>-…`):
  conditions for founding institutions 90/17 (133 articles, no. 16) with 89/22 and 70/23 (outlines instead of text, 17 and 18) and 65/26 (text layer; it replaces čl. 11): MH-3269;
  ability of persons and functional state 116/12, 111/13, 9/17 (6–8), home care 2/14 (10), day care 2/14 (11), needs of children with disabilities 117/12, 16/18 (12, 13), participation in costs 88/13 (14), bodily damage 14/20 (24): MH-3270;
  records 113/16 (15), register of institutions 5/14 (19), professional exam 14/17 (20), price of services 12/13 (22), supervision 15/15 (23), instructions 88/17, 43/17, 59/12 (25–27): MH-3271.
  The yearly decisions on prices and co-financing (1/25, 116/25) are not rules to check.
- **In the act lists, not on the Institute's page**: traineeship in social protection, 66/15; the need for care by a parent-carer, 70/18, 14/20.
- **Bylaws of the Insurance Agency on voluntary pension funds** (2009–2026) are on azors.rs.ba; not ingested: MH-3272.

## Law on social protection (MH-2526)

`corpus/rs/zakon-o-socijalnoj-zastiti`, 37/12 with four amending acts and a decree with force of law, built by `scripts/corpus/rs_social_protection.py` (`rs_education.build`). Read on 2026-12-27.

| Act | Adopted text (narodnaskupstinars.net) | Gazette page (Institute for Social Protection of RS, zszrs.org, `wp-content/uploads/`) |
|---|---|---|
| 37/12 | `usvojeni_zakoni/Zakon_o_socijalnoj zastiti_0.zip` | `2024/04/1.-ZAKON-…-37-2012.pdf`: text layer spaced into syllables ("spaced") |
| 90/16 | not found: the law page has no attachment | `2.-ZAKON-…-90-2016.pdf`: scan, transcribed |
| 94/19 | `usvojeni_zakoni/Zak izm dop Zak soc zastiti_la.zip` | `3.-ZAKON-…-94-2019.pdf`: scan, read by eye against the adopted text |
| 42/20 (decree) | none | `4.-UREDBA-…-42-2020.pdf`: scan, transcribed |
| 36/22 | `usvojeni_zakoni/Zakon. o izmjenama i dopuni Zakon o socijalnoj zastiti_la.zip` | `5.-ZAKON-…-36-2022.pdf`: text layer |
| 59/26 | `javna_rasprava/Zak o dop Zak o soc zastiti.zip` | `2026/07/Zakon-o-dopunama-…-broj-5926.pdf`: text layer |

- **The Institute's page** (`/dokumenti/социјална-заштита/`) also posts gazette pages of the bylaws of this law. The instruction on paying funds to local self-government units (59/12, čl. 135 st. 2) is there as a scan; not ingested.
- **Norms**: čl. 29, 35, 41, 45 and 132 to 135 for BIH-3597 (MH-2526), the rest in MH-3056 (`corpus/notes/rs--social-protection.md`). Not yet searched for candidates beyond BIH-3597. Items đ) and ž) of čl. 133 stand on the paragraph.

## Law on the protection of mental health (MH-2783)

`corpus/rs/zakon-o-zastiti-mentalnog-zdravlja`, 67/20 (10. 7. 2020), built by `scripts/corpus/rs_mental_health.py`. Read on 2026-12-28.

- **Text**: the National Assembly's adopted Latin text, `https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/Zakon%20o%20zastiti%20mentalnog%20zdravlja...lat__la.zip`
  (SHA-256 `4f254b890fb6…`), a DOCX whose list numbers are Word numbering. Law page: `/la/akti/usvojeni-zakoni/zakon-o-zastiti-mentalnog-zdravlja`.
- **Not found**: a gazette page of 67/20 with this law (web search; the archived files of the Ministry of Health on vladars.net hold only the older law, `Zakon o zastiti lica sa mentalnim poremecajima.pdf`, 46/04, repealed, not
  ingested).
- **Act lists** 2020–2026: no amending act; not conclusive 2020/113, 2021/003, 2022/116, 2024/074, 2024/104.
- **Bylaws, not ingested**: rulebook on joint planning of release, 120/20; rulebook on the general risk assessment, 55/21; programmes of promotion, 13/21 and 49/25; decision on records, 32/23.

## Child protection and support for parents of four or more children (MH-3039)

Six folders of `corpus/rs/`, built by `scripts/corpus/rs_child_protection.py`: `zakon-o-djecjoj-zastiti`, `zakon-o-podrsci-nezaposlenom-roditelju-cetvoro-i-vise-djece-u-republici-srpskoj` and the rulebooks
70/18 (two), 74/18 and 14/20. Read on 2026-12-29. The act on support for the unemployed parent, listed by the inventory MH-2790 as a decree, is a law: 132/22.

- **Gazette pages**: the Institute for Social Protection of RS, `https://zszrs.org/dokumenti/дјечија-заштита/` (files under `/wp-content/uploads/2024/04/` and `/2026/07/`): 114/17, 122/18, 107/19, 119/21, 45/25, the
  Constitutional Court's decision 9/25 and the rulebooks have a text layer (74/18 is a scan, transcribed); 112/23 draws Cyrillic as outlines, transcribed. A second copy of 114/17: iskrabl.com. Issue 132/22: the RS Statistics
  Institute, `rzs.rs.ba/static/uploads/pravni_akti/o_zavodu/SluzbeniGlasnik_132_22.pdf` (refuses now and then; a retry works).
- **Adopted texts**: House of Peoples, vijecenarodars.net, one ZIP per session: 107/19, 119/21, 112/23, 132/22 and 1/26. Compared word by word; the gazette is followed where it differs.
- **Not found**: the gazette page of 1/26 (its adopted text is used; date 12. 1. 2026 from the contents list). Out of reach during the work: narodnaskupstinars.net, jfdz.org, vladars.rs, djeca.rs.ba (connection refused), web.archive.org (429).
- **Contents lists** 2017–2026 to 124/26: no act on these laws and rulebooks besides those applied; not conclusive 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104.
- **Not ingested**: the Government's yearly decisions on the base for rights and income limits (čl. 21: 127/22, 5/24 with the correction 11/24, 114/24, 115/25, 36/26, 56/26) and on the monthly amount for the parent of
  four or more children (7/23, 64/26); the Assembly's decision on the retroactive effect of 45/25 (45/25); the Fund's instruction on internal supervision, 54/18 (its basis, čl. 56, is deleted); the rulebook
  14/03, under the law of 15/96, which 114/17 repealed; the rulebook on the degree of bodily damage, 14/20 (a scan on the same page of the Institute; under the social protection law čl. 35в, so MH-3041); the law on
  temporary maintenance of children, 29/26 (text layer, same page). 29/26 and the Government's decisions: MH-3255, below.

## Laws on veterans, civilian war victims and victims of war torture (MH-3040)

`corpus/rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske`, `corpus/rs/zakon-o-zastiti-civilnih-zrtava-rata` and `corpus/rs/zakon-o-zastiti-zrtava-ratne-torture`, built by `scripts/corpus/rs_veterans.py`. Read on 2026-12-29.

| Act | Source read |
|---|---|
| 134/11, 40/12 | gazette pages, `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/DJEL/Documents/broj 134-11.pdf`, `broj 040-12.pdf` (Wayback; the live site did not answer). Text layer spaced into syllables |
| 9/12 (correction) | **not found**: `broj 009-12.pdf` there is page 1 of the issue only, without the correction. Also searched: the web, and the copies of the law on udas.rs.ba, advokatvukajlovic.ba, and the municipalities' sites (Sokolac, Srbac). The effect on čl. 102 st. 3 is deduced from the advokatvukajlovic.ba copy, which lists 9/12 |
| 18/15, 13/24 | decisions U-3/14 and U-19/23, `ustavnisud.org/database/pdf/U-3_14.pdf`, `U-19_23.pdf` |
| 31/25, 49/26, 67/26 | adopted texts in the ZIPs of the RS Council of Peoples (`vijecenarodars.net/images/…`): sessions of 26 March 2025, 20 May 2026 (Cyrillic) and 9 July 2026 (Latin). Gazette pages **not found** (Ministry's folder in the Wayback Machine, names 'broj 31-25.pdf' and variants) |
| 24/10 | gazette pages, `…/mpb/DJEL/Documents/broj 024-10.pdf` (Wayback): official consolidated text |
| 90/18 | gazette pages, `…/mpb/PAO/Documents/broj 90 -18.pdf` (Wayback) |

- **Hosts**: vijecenarodars.net, ustavnisud.org and web.archive.org refuse connections now and then; space the requests. narodnaskupstinars.net refused all day.
- **Act lists**: several parallel scans of online.slglasnik.org make it refuse connections; run one.
- **Bylaws**: the Ministry's page 'Ресор борачко-инвалидске заштите и заштите цивилних жртава рата' links the gazette pages of the decree on the veterans' supplement and the rulebooks (52/13, 53/14, 6/19, 26/19, 77/20, 17/06, 62/06, 72/06, 45/07, 100/12, 116/12, 32/14, 103/16, 46/12, 66/12, 1/17, 81/12, 48/24, 86/21, 118/20). Not ingested, not read.
- **Lead**: BiH Constitutional Court U-6/20 (Službeni glasnik BiH 25/21) on čl. 128 st. 4 of the veterans law; the paragraph still stands beside the new st. 4 of 31/25.

## Temporary maintenance of children; Government decisions on child benefit amounts (MH-3255)

`corpus/rs/zakon-o-privremenom-izdrzavanju-djece-republike-srpske`, built by `scripts/corpus/rs_child_protection.py`. Read on 2027-01-02.

- **29/26**: gazette pages 11 and 12, text layer, posted by the Institute for Social Protection (URL in `meta.json`). A second copy with the same words: the Public Fund for Child Protection,
  `jfdz.org/upload/media/file/O3Surzw9c7qfEot3B1AgBTuZMMoI6H.pdf`. Contents lists of 2026 to 126/26: no amending act.
- **jfdz.org answers over plain http** (`http://www.jfdz.org/sr`); its pages need the whole address, slug included. It posts the laws and rulebooks, not the Government's decisions.
- **Not found: the text of the Government's decisions.** Base for rights and income limits: 127/22, 5/24 (corrected by 11/24), 114/24, 115/25 with 36/26 and 56/26, and the one for 2027, 126/26 (30. 12. 2026). Monthly
  amount for the parent of four or more children: 7/23, 64/26. Searched: the gazette (contents lists free, an issue's PDF asks for a login); jfdz.org (rights, regulations, news titles); zszrs.org; rzs.rs.ba
  (`SluzbeniGlasnik_<n>_<year>.pdf`, which holds 132/22: 404 for these issues); by file name, the Wayback Machine's lists of vladars.rs and vladars.net (the two Ministries; PDFs with these issue numbers), archive.jfdz.org and
  dobojski.info; the web by title. vladars.rs and vladars.net time out.
- **115/25, first 20 pages only**: `https://www.dobojski.info/images/dobojNEWS/drustvo/00001-Servisna/2026/01/14/Broj-115.pdf` (a news site's copy, text layer) ends in item 2728, before the decision. It holds the
  decision on the lowest pay for 2026 (item 2725).
- **Second-hand, not to be cited as the decisions' text**: jfdz.org page 42: the decision of 23. 4. 2026 (36/26) sets the base for the income limits at 105,83 % of the lowest pay of 2025, 952,47 KM, from 7. 5. to 31. 12.
  2026. The RS audit office's report RV027-26 (gsr-rs.org), for 2025 (114/24): 406 KM for the maternity allowance, 651 KM for the child allowance and the parent-caregiver. The press: 750 KM (7/23), 800 KM from 1. 8. 2026
  (64/26) for the parent of four or more children.
