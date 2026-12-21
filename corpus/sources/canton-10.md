# Sources: Kanton 10 / Hercegbosanska županija

Records of the sources of particular acts of Kanton 10 / Hercegbosanska županija (`canton-10`): one section per ingest
or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to
fetch them: `corpus/SOURCES.md` ("Cantons (FBiH)").

## Kanton 10: education laws (MH-229)

Roadmap phase 5, Kanton 10, education. Recipe: `scripts/corpus/hbz_education.py` (readings of the 12/04 scan:
`scripts/corpus/hbz_readings/<slug>.json`; edit lists of 12/08: `scripts/corpus/amendments/canton-10-<slug>.json`).
Searched and read on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom školstvu | Narodne novine Hercegbosanske županije 12/04 of 31. 12. 2004 (from p. 326; Assembly, 30. 11. 2004, Broj: 01-02-146.5/04; in force on publication, čl. 100), Zakon o izmjenama i dopunama Zakona o osnovnom školstvu 12/08 of 16. 12. 2008 (item 325, from p. 444, Broj: 01-02-78.2/08; in force on publication) | **Ingested**, 12/08 applied (31 edits); 100 articles, 411 norms |
| Zakon o srednjem školstvu | 12/04 (from p. 342; same session and number), Zakon o izmjenama i dopunama zakona o srednjem školstvu 12/08 (item 326, from p. 445, Broj: 01-02-78.3/08) | **Ingested**, 12/08 applied (38 edits, then čl. 15 deleted and čl. 16–119 renumbered 15–118); 118 articles, 466 norms |
| Zakon o visokom obrazovanju | 9/09 of 20. 11. 2009 (item 211, from p. 331; Assembly session of 10. 11. 2009, Broj: 01-02-44.2/09 of 13. 11. 2009; in force on the eighth day after publication, čl. 169) | **Ingested**, as published (no amending act found); 169 articles, 827 norms |
| The same school laws as enacted by the High Representative | 7/04 of 25. 7. 2004 (items 90–93: Odluke Visokog predstavnika 292/04 and 293/04 with the laws) | Not ingested as acts: enacted 'na privremenom temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku'; the Assembly's 12/04 text replaced them. Used as the text layer the 12/04 scan was read against |
| Zakon o predškolskom odgoju i obrazovanju (8/09), Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava (11/06, 5/09), Zakon o prosvjetnoj inspekciji (9/14, amended 2026), Zakon o znanstveno istraživačkoj djelatnosti (5/99), Zakon o obrazovanju odraslih (1/17) | on the Ministry's page | Outside "primary, secondary and higher education" (the issue's scope); not ingested here |

**Where the texts are.** The Government of Hercegbosanska županija (`https://www.vladahbz.com`, WordPress) keeps the
gazette archive at `/narodne-novine/`: one PDF per issue, 1996–2020 under `/sadrzaj/dokumenti/narodne-novine/YYYY/`
(`NN_12_2004.pdf`, `NN_12_2008.pdf`, `NN_09_2009.pdf`; some years `BROJ_N.pdf`), 2021–2025 under
`/sadrzaj/slike/objave/YYYY/MM/` (`narodne-novine-N.pdf`, `…-oglasni-dio.pdf`); the 2026 issues are for subscribers
only ('Ovaj sadržaj dostupan je samo za pretplatnike Narodnih novina za 2026. godinu'). Most issues from 2007 on have a
text layer; 12/04 is images only. The **Ministry of Science, Education, Culture and Sport** (Ministarstvo znanosti,
prosvjete, kulture i športa) lists its laws on `/ministarstvo-znanosti-prosvjete-kulture-i-sporta/propisi-ministarstva/`
and links them under `/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/`:
`Zakon%20o%20osnovnom%20%C5%A1kolstvu.pdf` and `Zakon%20o%20srednjem%20%C5%A1kolstvu.pdf` (each: the 12/04 pages as
CCITT scans with an invisible Acrobat OCR layer, then the 12/08 pages with a text layer; made 11. 2. 2021) and
`Zakon%20o%20visokom%20obrazovanju.pdf` (the 9/09 pages, made with ABBYY PDF Transformer, no page image).

**How the school laws were read.** 12/04's OCR layer drops most č, ć, đ and misreads letters, so the text is taken from
7/04 (the High Representative's versions, a real text layer) and every place where the 12/04 page differs was read on
the scan: `scripts/corpus/hbz_education.py` aligns the 7/04 text with the 12/04 OCR layer (č/ć/đ folded), the
differences were cropped from the scan (`g4.py`, about 4.2 pixels per point) and read; 109 readings for the primary and
104 for the secondary law are edits in `scripts/corpus/hbz_readings/<slug>.json` (each with its scan page), and the 135
and 173 differences left are OCR misreadings (dropped list dashes and words 'i', misread letters, specks read as
punctuation) pinned in the same files, so the recipe stops if the reading or the source changes. Paragraph breaks were
compared with the indentation of the scan's lines; the joins and splits are readings of their own ('page structure'). The Assembly's 12/04 text differs from 7/04 in
substance in places: e.g. primary čl. 2 drops 'tjelesni', čl. 24 drops the sentence 'Svi nastavnici će u nastavnom
procesu poštivati razlike …', čl. 88 adds 'Razredno vijeće čine učitelji razrednog odjela.', čl. 95 fines 'do 500,00 -
2000,00 KM'; secondary čl. 45 (12/04 numbering) repeats the last paragraph of čl. 44, čl. 93 drops 'Učenik koji je
isključen iz škole može nastaviti školovanje u drugoj srednjoj školi.'. Not verified: the diacritics of words 12/04 shares
with 7/04 are 7/04's (the OCR cannot tell č from ć from c; misprints of a diacritic in 12/04 would be missed).

**12/08.** Both amending laws are in `NN_12_2008.pdf` (text layer). They amend by phrases ('umjesto riječi … dodaju se
riječi …', 'mijenja se i glasi') and cite some paragraphs off by one (primary čl. 41 'stavak 3.' for the paragraph
'Ministarstvo može …', st. 4): each edit carries a note where it reads the amending article.

**9/09.** The higher education law's file has a text layer and no image, so its words are the published file's,
including conversion slips ('ka1endarom', 'tješenje' for 'rješenje', 'Gedan)'); the layer lacks the heading 'Članak 8.'
(restored, the numbers running 7, 9) and breaks lines at column ends (joined by rule; listed in the recipe).

**Amendment check.** All issues 2009–2025 in the archive were downloaded and searched (2026-12-21): 166 have a text
layer, in which no 'Zakon o izmjenama …' of these laws appears, and every later act that cites them names 'broj 12/04. i
12/08.' (more than 70 citations, the last in 2025) and '9/09'; three issues are scans with no text (2010/3, 2010/8 and
a copy filed under 2022/12 of 2/06) and were not read; the 2026 issues need a subscription. The ministry's law list
(2021, still on the page with 2026 entries) names 12/04 and 12/08 and 9/09 only.

## Kanton 10: health care laws (MH-231)

Roadmap phase 5, Kanton 10, health care. Recipe: `scripts/corpus/hbz_health.py`; edit list
`scripts/corpus/amendments/canton-10-zakon-o-zdravstvenoj-zastiti.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti | Narodne novine Hercegbosanske županije 11/05 (item 232), 10/22 (item 379, Zakon o izmjenama i dopuni) | **Ingested**, the amending law applied (5 edits) |
| Zakon o zdravstvenom osiguranju | 12/05 | Not ingested: health insurance, not health care (as MH-168, MH-177, MH-213 left the cantonal insurance laws) |
| The federal health laws the Ministry lists (Zakon o zdravstvenoj zaštiti 46/10, 75/13; Zakon o pravima, obavezama i odgovornostima pacijenata; Zakon o ljekarničkoj djelatnosti; …) | Službene novine FBiH | Not cantonal |
| The Ministry's bylaws (Pravilnik o ljekarnama 11/17, 2/19; Pravilnik o početku, završetku i rasporedu radnog vremena u ljekarnama 8/17; the coroners' decisions; …) | Narodne novine HBŽ | Not ingested: bylaws, outside "laws" |

Files: the whole issues from the Government's gazette archive (https://www.vladahbz.com/narodne-novine/, one link per
issue; 1996–2025 free, 2026 for subscribers only): 11/05
`https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2005/NN_11_2005.pdf` (SHA-256 9242d509…), 10/22
`https://www.vladahbz.com/sadrzaj/slike/objave/2022/10/Narodne-novine-broj-10.pdf` (SHA-256 ddda9d94…). The issues to 2020
are under `/sadrzaj/dokumenti/narodne-novine/YYYY/` with varying names (`NN_11_2005.pdf`, `BROJ_3_2013.pdf`, `NARODNE_NOVINE_BR_1-2016.pdf`,
`narodne novine 10.pdf`, `Narodne novine broj 1.pdf`, `Narodne novine br 1.pdf`); from 2021 under
`/sadrzaj/slike/objave/YYYY/MM/` (the upload month), with a separate 'oglasni dio' (notices) file per issue. The
archive page's HTML lists each year under a heading 'Narodne novine HBŽ – YYYY. godina'. The cantonal Ministry of Labour,
Health, Social Welfare and Displaced Persons posts its laws under 'Propisi ministarstva → Sektor zdravstva'
(https://www.vladahbz.com/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/propisi-ministarstva/): the cantonal
health law as 'Zakon o zdravstvenoj zastiti HBz.pdf' (pp. 342–365 of 11/05: the archive's pages 18–41, the same text layer line for line) and 10/22 as
`/sadrzaj/slike/objave/2026/11/Narodne-novine-broj-10-22.pdf` (three pages of the issue).

Text: the issues 2005–2025 are PDFs made from Word (Acrobat PDFMaker 7.0 in 11/05) with a text layer whose spaces are space
glyphs; many issues of 2013–2025 add scanned pages (statutes and decisions of institutions), and 5/05, 2/06 and 3/10 are
scans throughout. 11/05 sets two columns (x = 56.7 and 315.4), a paragraph's first line indented by 17 pt, a list item
by 14 pt and its further lines by 31 pt, and divides words at line ends (450 in the law; 9 line-end hyphens are a
compound's); its sub-titles ('DOM ZDRAVLJA', '2. Ljekarna') are set at the column's edge like body lines. 10/22 sets
its columns at x = 56.7 and 314.6 with paragraph indents of 8.5 pt. (The canton's row in `corpus/SOURCES.md`, 'scanned … sample 1/2025', is MH-52's sample: 1/25 is mostly scanned pages, but most issues of 2005–2025 have a text layer.)

How the current version was found: the act lists (tables of contents) and texts of every free issue from 12/05 to 10/25
were read in their text layers and searched for the law's title and 'izmjen…/dopun…/ispravk… Zakona o zdravstvenoj
zaštiti': the only amending law is 10/22; later acts cite the law as '11/05 i 10/22' (to 10/25). Every issue prints its
table of contents in the text layer except 3/10 (not read); 2/06 is read in the archive's register for 2006. The issues
of 2026 (subscription) were not read; the Ministry's register lists '11/05, 10/22' (2026-12-21). The titles of all laws
in the issues name no other cantonal law on health care, health institutions, pharmacies or infectious diseases.

## Kanton 10: internal affairs laws (MH-233)

Roadmap phase 5, Kanton 10, internal affairs. Recipe: `scripts/corpus/hbz_internal_affairs.py`. Searched and read on
2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima Kantona 10 | Narodne novine Hercegbosanske županije 11/23 of 22. 12. 2023 (item 505, pp. 1179–1199; preamble: Assembly session of 22. 11. 2023; signature 'Broj: 01-02-40.2/23 Tomislavgrad, 26. rujna 2023. godine', as printed; in force on the eighth day after publication, čl. 89) | **Ingested**, as published; 89 articles, 494 norms |
| Zakon o policijskim službenicima Kantona 10 | 11/23 (item 506, pp. 1199–1237; 'Broj: 01-02-43.2/23 Tomislavgrad, 22. studenog 2023. godine'; in force on the eighth day after publication, čl. 136) | **Ingested**, as published; 136 articles, 913 norms |
| Zakon o unutarnjim poslovima Kantona 10 (3/02, 6/03, 11/03, 1/05, 7/18) and Zakon o policijskim službenicima Kantona 10 (4/07, 8/08, 7/18) | — | Repealed by 11/23 (čl. 88 and čl. 134); not ingested |
| Zakon o plaćama i naknadama policijskih službenika Kantona 10 (8/22, 1/24) and the civil service, labour, fire protection, explosives and public order laws on the Ministry's list | — | Outside "internal affairs and police officials" as the earlier canton sweeps read it (the police pay laws are follow-up issues there, e.g. MH-797, MH-822); not ingested |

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
The issues of 2026 need a subscription and were not read.
