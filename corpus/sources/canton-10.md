# Sources: Kanton 10 / Hercegbosanska županija

Records of the sources of particular acts of Kanton 10 / Hercegbosanska županija (`canton-10`): one section per ingest
or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to
fetch them: `corpus/SOURCES.md` ("Cantons (FBiH)").

## Kanton 10: education, health, internal affairs, spatial planning, employment (MH-229, MH-231, MH-233, MH-235, MH-828, MH-885, MH-898, MH-974, MH-1211)

### Kanton 10: education laws (MH-229)

Roadmap phase 5, Kanton 10, education. Recipe: `scripts/corpus/hbz_education.py` (readings of the 12/04 scan:
`scripts/corpus/hbz_readings/<slug>.json`; edit lists of 12/08: `scripts/corpus/amendments/canton-10-<slug>.json`).
Searched and read on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom školstvu | Narodne novine Hercegbosanske županije 12/04 of 31. 12. 2004 (from p. 326; Assembly, 30. 11. 2004, Broj: 01-02-146.5/04; in force on publication, čl. 100), Zakon o izmjenama i dopunama Zakona o osnovnom školstvu 12/08 of 16. 12. 2008 (item 325, from p. 444, Broj: 01-02-78.2/08; in force on publication); čl. 75 and 76 repealed by 1/17 čl. 41 (MH-882) | **Ingested**, 12/08 applied (31 edits) and the repeal; 100 articles, two of them without text, 406 norms |
| Zakon o srednjem školstvu | 12/04 (from p. 342; same session and number), Zakon o izmjenama i dopunama zakona o srednjem školstvu 12/08 (item 326, from p. 445, Broj: 01-02-78.3/08); čl. 46–49 repealed by 1/17 čl. 41 (MH-882) | **Ingested**, 12/08 applied (38 edits, then čl. 15 deleted and čl. 16–119 renumbered 15–118) and the repeal; 118 articles, four of them without text, 457 norms |
| Zakon o visokom obrazovanju | 9/09 of 20. 11. 2009 (item 211, from p. 331; Assembly session of 10. 11. 2009, Broj: 01-02-44.2/09 of 13. 11. 2009; in force on the eighth day after publication, čl. 169) | **Ingested**, as published (no amending act found); 169 articles, 827 norms |
| The same school laws as enacted by the High Representative | 7/04 of 25. 7. 2004 (items 90–93: Odluke Visokog predstavnika 292/04 and 293/04 with the laws) | Not ingested as acts: enacted 'na privremenom temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku'; the Assembly's 12/04 text replaced them. Used as the text layer the 12/04 scan was read against |
| Zakon o predškolskom odgoju i obrazovanju (8/09), Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava (11/06, 5/09), Zakon o prosvjetnoj inspekciji (9/14, amended 2026), Zakon o znanstveno istraživačkoj djelatnosti (5/99), Zakon o obrazovanju odraslih (1/17) | on the Ministry's page | Outside "primary, secondary and higher education" (the issue's scope); ingested in MH-827 (section below) |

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

### Kanton 10: preschool, adult education, recognition, education inspection and research laws (MH-827)

Recipe: `scripts/corpus/hbz_education_other.py` (notes: `hbz_education_other_notes.py`); edit lists
`scripts/corpus/amendments/canton-10-zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava.json` and
`…-zakon-o-prosvjetnoj-inspekciji.json`. Searched and read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji | Narodne novine Hercegbosanske županije 8/09 of 23. 10. 2009 (item 167, pp. 287–299; Broj: 01-02-36.2/09 of 14. 10. 2009) | **Ingested**, as published; 82 articles, 304 norms |
| Zakon o obrazovanju odraslih | 1/17 of 31. 1. 2017 (item 1, pp. 2–11; Broj: 01-02-60.2/16 of 5. 12. 2016) | **Ingested**, as published; 43 articles, 190 norms |
| Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava | 11/06 of 16. 10. 2006 (item 239, pp. 334–338; Broj: 01-02-39.4/06), Zakon o izmjenama i dopunama 5/09 of 29. 6. 2009 (item 86, pp. 154–155; Broj: 01-02-16.2/09) | **Ingested**, 5/09 applied (2 edits); 34 articles, 56 norms |
| Zakon o prosvjetnoj inspekciji | 9/14 of 27. 6. 2014 (item 203, pp. 671–681; Broj: 01-02-37.2/14), Zakon o izmjenama i dopunama 10/26 of 18. 8. 2026 (pp. 1056–1057; Broj: 01-02-40.2/26; in force 26. 8. 2026) | **Ingested**, 10/26 applied (16 edits); 38 articles, 204 norms |
| Zakon o znanstvenoistraživačkoj djelatnosti | 5/99 of 10. 5. 1999 (item 42, pp. 156–162; Broj: 01-02-22-3/99) | **Ingested**, as published; 48 articles, 132 norms |

**Where the texts are.** The Ministry's page and folder are those of MH-229 (above): `Zakon%20o%20pred%C5%A1kolskom%20odgoju%20i%20obrazovanju.pdf`,
`Zakon%20o%20obrazovanju%20odraslih.pdf`, `Zakon%20o%20nostrifikaciji%20i%20ekvivalenciji%20obrazovnih%20isprava.pdf` (11/06 and
5/09), `Zakon%20o%20prosvjetnoj%20inspekciji.pdf` (9/14) and `Zakon%20o%20znanstveno%20istra%C5%BEiva%C4%8Dkoj%20djelatnosti.pdf`:
gazette pages with a text layer. 10/26 is
`/sadrzaj/slike/objave/2026/08/Zakon-o-izmjenama-i-dopunama-Zakona-o-prosvjetnoj-inspekciji.pdf`, page images only,
transcribed by hand (`scripts/corpus/transcribed/`). Slips of the printed texts are kept and listed in each `meta.json`.

**Amendment check.** All 346 files of the gazette archive for 1996–2025 were searched in their text for acts that amend,
correct or repeal the five laws; only 5/09 was found (10/26 comes from the Ministry). Seventeen issues have no text layer:
of 1/99, 13–15/99, 1–3/2001, 10–13/2001, 7/2002, 15/2003, 5/2005, 2/2006, 3/2010 and 8/2010 all but 1/99 (older than the
five laws) had the first page of their contents read as an image, and none lists such an act; where the list runs on to a
second page, that page was not read. The archive's `7/09` file holds issue 8/09, so 7/09 was not seen; the 2026 issues need
a subscription. Later acts cite the preschool law wrongly as '6/09' (6/15, 8/17, 3/22, 1/24, 3/24) and '9/09' (4/18).

**Effect on the school laws.** 1/17 čl. 41 repeals čl. 75 and 76 of the Zakon o osnovnom školstvu and čl. 46–49 of the Zakon
o srednjem školstvu from 8. 2. 2017. Applied in MH-882 by `scripts/corpus/hbz_education.py` (a `repeal` edit in each act's edit list,
the words checked against `corpus/canton-10/zakon-o-obrazovanju-odraslih`), as printed; the numbers for the secondary law do not
fit its renumbering by 12/08 (`corpus/notes/canton-10.md`).

### Kanton 10: health care laws (MH-231)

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

### Kanton 10: internal affairs laws (MH-233)

Roadmap phase 5, Kanton 10, internal affairs. Recipe: `scripts/corpus/hbz_internal_affairs.py`. Searched and read on
2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima Kantona 10 | Narodne novine Hercegbosanske županije 11/23 of 22. 12. 2023 (item 505, pp. 1179–1199; preamble: Assembly session of 22. 11. 2023; signature 'Broj: 01-02-40.2/23 Tomislavgrad, 26. rujna 2023. godine', as printed; in force on the eighth day after publication, čl. 89) | **Ingested**, as published; 89 articles, 494 norms |
| Zakon o policijskim službenicima Kantona 10 | 11/23 (item 506, pp. 1199–1237; 'Broj: 01-02-43.2/23 Tomislavgrad, 22. studenog 2023. godine'; in force on the eighth day after publication, čl. 136) | **Ingested**, as published; 136 articles, 913 norms |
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
The issues of 2026 need a subscription and were not read.

### Kanton 10: spatial planning and construction laws (MH-235)

Roadmap phase 5, Kanton 10, spatial planning and construction. Recipe: `scripts/corpus/hbz_spatial.py`. Searched and
read on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju | Narodne novine Hercegbosanske županije 12/14 of 25. 7. 2014 (item 284, pp. 850–879; Assembly session of 3. 7. 2014; 'Broj: 01-02-51.2/14 Tomislavgrad, 07. 07. 2014. godine'; in force on the eighth day after publication, čl. 116) | **Ingested**, as published; 116 articles, 745 norms |
| Zakon o građenju | 3/16 of 9. 5. 2016 (item 79, pp. 183–197; Assembly session of 29. 2. 2016; 'Broj: 01-02-59.2/15 Tomislavgrad, 02. ožujak 2016. godine'; in force on the eighth day after publication, čl. 101) | **Ingested**, as published; 101 articles, 664 norms |
| Zakon o prostornom uređenju 14/98, Zakon o građenju 14/98 | — | Repealed by 12/14 čl. 115 and 3/16 čl. 100; not ingested |
| Zakon o uvjetima i postupku legaliziranja bespravno izgrađenih građevina i građevina privremenog karaktera (and its amending law, the Ministry's file of 2026/07), Zakon o komunalnim djelatnostima (13/17), Zakon o korištenju, upravljanju i održavanju zajedničkih dijelova i uređaja zgrada (9/17), Zakon o najmu stana, Zakon o zaštiti od buke (10/26), the Ministry's bylaws (Pravilnik o tehničkom pregledu građevine, Pravilnik o jednostavnim građevinama … 2/25, Uredba of 2026 on the buildings for which the Ministry issues the location permit, …) and the Prostorni plan Hercegbosanske županije (8/23) | on the Ministry's page | Outside "the law on spatial planning and construction" as the earlier canton sweeps read it (legalisation, communal and housing laws and the bylaws were left there too); not ingested |

**Where the texts are.** The whole issues in the Government's gazette archive (`https://www.vladahbz.com/narodne-novine/`):
12/14 `https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2014/BROJ_12_2014.pdf` (57 pages, SHA-256 2cec3b82…; the
law on the file's pages 2–31) and 3/16 `https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2016/NARODNE%20NOVINE%203_2016.pdf`
(47 pages, SHA-256 3119845d…; the law on the file's pages 2–16). The cantonal Ministry of Construction, Reconstruction, Spatial
Planning and Environmental Protection (Ministarstvo graditeljstva, obnove, prostornog uređenja i zaštite okoliša) lists
its laws under 'Propisi ministarstva'
(`https://www.vladahbz.com/ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/propisi-ministarstva/`,
by field: 'Oblast građenja', 'Oblast prostornog uređenja', …): 'Zakon o građenju' links
`/sadrzaj/dokumenti/ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/2016/Zakon%20o%20%20gra%C4%91enju%20Hercegbosanske%20%C5%BEupanije%203-16.pdf`
(38 pages made from the Assembly's text, closing 'Zakon je objavljen u "Narodnim novinama Hercegbosanske županije" broj 3/16
od 9. svibnja 2016.godine.'; not the gazette page, not used) and 'Zakon o prostornom uređenju' links
`…/zakon_o_prostornom_uredenju_hbz.pdf` (the issue 12/14 from its p. 850, the first pages cut off).

**How the texts were read.** 12/14 is a Word file printed to PDF (Acrobat Distiller 9.0; Times New Roman, a real text
layer, two columns per A4 page, words divided at line ends). 3/16 is an InDesign CS6 file whose pages after the first are
spreads: two A4 pages side by side on one 1190.55-pt page, four columns, the text frames drawn in no reading order (the
title block of p. 183 before the end of the table of contents on p. 182); `hbz_spatial.spread_pages` gives each glyph to
the half it is drawn in and takes each half's lines column by column. Lines are joined as in the other Kanton 10 recipes
(`usk_education.joined_lines`, `rejoin`), each line-end hyphen decided by `zdk_health.dehyphenate` from the words printed
inside lines of the issue and of the other acts in `corpus/` (six read in their sentences and listed in the recipe), the
citations broken before a number that would read as a list item rejoined by a listed start (9 and 13), the act cut from
its title to the signature block and checked word for word. 12/14 sets its lettered section titles ('a) Razvojni planovi
prostornog uređenja', …) and 3/16 its numbered sub-titles ('1. Investitor', '1.1. Mehanička otpornost i stabilnost', …) in
bold between articles; both are each article's `section`, listed in the recipe. Paragraphs printed with a wrong or
repeated number, or inside the line before, are entries of their own (meta.json notes). 3/16's text was typeset from an
OCR-like source: its slips ('si.' for 'sl.', 'daje' for 'da je', 'l.Temeljni', units 'm' with a space where m² is meant)
are kept as printed.

**Amendment check.** All issues of the archive 2014–2025 were read in their text layers (the copies downloaded in MH-231,
the two used here downloaded again and identical): no act amending, correcting or interpreting either law appears in a
table of contents or text; later acts cite them as '12/14' (to 8/24) and '3/16' (to 8/25). The Assembly's work
programme in 5/18 lists a 'Prijedlog izmjene i dopune Zakona o građenju HBŽ' and a conclusion of the Assembly in 8/24
asks the Ministry to start amending the Zakon o prostornom uređenju; neither led to a published act by 10/25. The issues
of 2026 need a subscription and were not read; the Ministry's list (with 2026 entries) links the two laws alone.

### Kanton 10: police pay law and civil servants law (MH-828)

Recipe: `scripts/corpus/hbz_employment.py` (notes: `scripts/corpus/hbz_employment_notes.py`; edit lists:
`scripts/corpus/amendments/canton-10-<slug>.json`). Source: the Government's archive https://www.vladahbz.com/narodne-novine/
(free to 10/25; issues of 2026 for subscribers). Searched and read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika Kantona 10 | Narodne novine Hercegbosanske županije 8/22 of 14. 7. 2022 (item 304, pp. 758–764; in force 22. 7. 2022), 1/24 of 23. 1. 2024 (item 2, pp. 7–10; in force 31. 1. 2024) | **Ingested**, 1/24 applied (29 edits); 35 articles, 130 norms |
| Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji | 1/14 of 13. 1. 2014 (item 4, pp. 4–32; in force 21. 1. 2014), 5/16 (item 141, pp. 390–391), 1/22 (item 5, p. 189), 10/22 (item 378, p. 879) | **Ingested**, the three laws applied (20 edits); 119 articles, 567 norms |
| Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije | 8/22 (item 305), 1/24 (item 1) | Not ingested here (**ingested in MH-885**, below); its čl. 64 st. (1) a) was read (it ends the application of čl. 53, 54 and čl. 58 st. 2 and 3 of the civil servants law from 1. 8. 2022) |

- The Ministry's list cites '20/22' for the civil servants law: there is no such issue (2022 has 13); the act is 10/22.
- Amendment check: the text layers of all 124 free issue files from 1/14 to 10/25 were downloaded and searched for the acts' titles
  and for the numbers later acts cite. Only the four amending laws above were found; the last citations are in 8/25
  ('8/22 i 1/24'; '1/14, 5/16, 1/22 i 10/22'). Decisions of the Constitutional Court of the Federation were not searched.
- `corpus/SOURCES.md` calls the canton's issues scanned (sample 1/2025): the free issues 1/14–10/25 read here have a text layer.
- The text layers print '(l)' for '(1)' often; words divided at line ends are joined by the recipe, which lists the hyphens it
  read and compares every letter with the page.

### Kanton 10: budget users' pay law (MH-885)

Recipe: `scripts/corpus/hbz_employment.py` (notes and edit list as MH-828). Source: the Government's archive, as above. Searched
and read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije | Narodne novine Hercegbosanske županije 8/22 of 14. 7. 2022 (item 305, pp. 764–776; in force 22. 7. 2022, applied from 1. 8. 2022), Ispravak 9/22 of 8. 9. 2022 (item 376, p. 875), Zakon o izmjenama i dopunama 1/24 of 23. 1. 2024 (item 1, pp. 5–7; in force 31. 1. 2024) | **Ingested**, 9/22 and 1/24 applied (19 edits); 65 articles, 288 norms |

- **The correction.** 9/22 (`/sadrzaj/slike/objave/2022/10/narodne-novine-broj-9.pdf`, SHA-256 0309dc11…) closes with an unsigned
  'ISPRAVAK': the coefficient of čl. 23 grade VI is 1,85, not 2,60. The table of contents names no act, so a search of the
  contents misses it; it was found because acts from 2023 on cite the law as '8/22, Isp 9/22 i 1/24'. Many acts leave it out.
- **Amendment check.** All 66 files of 9/22 to 10/25 in the archive were searched in their text layers
  for the law's title: only the correction and 1/24 change it, and the last acts (10/25) still cite those three numbers. An
  agreement in 3/25 speaks of amendments to come. Pages printed as scans inside the issues were not read; the issues of 2026
  need a subscription. The site's posts and the Ministry of Finance's list of laws (2026-12-22) name no later law; the Ministry
  posts the law as `/sadrzaj/slike/objave/2023/01/ZAKON-O-PLACAMA-I-NAKNADAMA.pdf` (not used).
- **Tables.** The six pay grade tables are drawn cell by cell in reading order; the recipe writes a row per grade.

### Kanton 10: labour law (MH-898)

Recipe: `scripts/corpus/hbz_employment.py` (notes: `scripts/corpus/hbz_employment_notes.py`). Source: the Government's archive, as
above. Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o radu | Narodne novine Hercegbosanske županije 10/22 of 13. 9. 2022 (item 380, pp. 881–913; Assembly session of 29. 7. 2022, 'Broj: 01-02-33.2/22'; in force 21. 9. 2022) | **Ingested**, as published; 179 articles, 607 norms |
| Zakon o radu 13/98, 7/05 | — | Ended by 10/22 čl. 178; only proceedings begun before 21. 9. 2022 are finished under it (čl. 169). Not ingested |

- File: `/sadrzaj/slike/objave/2022/10/Narodne-novine-broj-10.pdf` (SHA-256 ddda9d94…; also the source of two amending laws, MH-231 and
  MH-828). The text layer carries the whole law; its lists are printed 'a.' and '1.', which the recipe reads with the act's option `dotted`.
- **Amendment check.** The text layers of all 73 files (issues and notices) from 10/22 to 10/25 were searched, in copies downloaded
  earlier the same day. Issues that are mostly scans (12/22, 2/23, 2/24, 1/25, 9/25) still have their contents pages in the text layer;
  those of every issue were read for laws and corrections, and none concerns this law. The scanned pages themselves (budgets, plans,
  statutes) were not read. Acts cite the law as '10/22', the last in 9/25.
- The issues of 2026 need a subscription and were not read. The Ministry of Labour's list of regulations (page as MH-231; entries to August
  2026, read on 2026-12-22) names the law as '10/22' alone and posts it as `/sadrzaj/slike/objave/2023/01/Zakon-o-radu.pdf` (not used).
  It also lists the decree on admission to employment in the public sector that čl. 20 st. (5) asks for, 4/23
  (`/sadrzaj/slike/objave/2023/05/Uredba-o-prijemu-u-radni-odnos-u-javnom-sektoru-HBZ.pdf`; ingested in MH-974, below). The site refuses most repeated connections.

### Kanton 10: Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

It has. Recipe: `scripts/corpus/cantonal_institutions.py`. Source: the Government's archive, as above. Searched on 2026-12-23.

| Act | Gazette | Status |
|---|---|---|
| Zakon o ustanovama | Narodne novine Hercegbosanske županije 10/98 of 3. 7. 1998 (item 133, from p. 433) | **Ingested**, as published; 74 articles, 196 norms |

- File: `/sadrzaj/dokumenti/narodne-novine/1998/broj%2010-98.pdf` (SHA-256 745036b89577d7d36ca434b644cb403cbf61cae3507d7ab923166a74547aef45), a text layer set anew from the print.
- **Amendment check.** 300 files of the archive, 1996–2025, were searched in their text layers: no amending act, and '10/98' alone in acts from 1999 to July 2025 (8/25). What the search
  does not cover (2000, 2021, seventeen files without a text layer, 2026) is listed in the act's `meta.json`.
- The archive's 2022 issue 3 (`/sadrzaj/slike/objave/2022/05/Narodne-novine-broj-3.compressed-1.pdf`, PDF p. 61) also gives the citation of the ŽZH law.

### Kanton 10: decree on admission to public-sector employment (MH-974)

Recipe: `scripts/corpus/hbz_employment.py` (notes: `scripts/corpus/hbz_employment_notes.py`). Source: the Government's archive, as
above. Read on 2026-12-23.

| Act | Gazette | Status |
|---|---|---|
| Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji | Narodne novine Hercegbosanske županije 4/23 of 19. 4. 2023 (item 119, pp. 304–308; Government session of 29. 3. 2023, 'Broj: 01-02-103-1/23'; in force 20. 4. 2023) | **Ingested**, as published; 22 articles, 95 norms |
| Its application form ('Prijavni obrazac') | 5/23 of 30. 5. 2023 (item 216, p. 463, a page image) | Read, not ingested (a form; its fields are listed in `meta.json`) |

- File: `/sadrzaj/slike/objave/2023/05/narodne-novine-4.pdf` (SHA-256 341b75d7…). The Ministry of Labour's copy
  (`/sadrzaj/slike/objave/2023/05/Uredba-o-prijemu-u-radni-odnos-u-javnom-sektoru-HBZ.pdf`) is the same pages followed by the form;
  its articles have the same letters and digits. The Ministry also posts the form alone (`…/2023/05/OBRAZAC-PRIJAVE.pdf`, not opened).
- **Amendment check.** The 52 files of the archive from the notices of 4/23 to 10/25 were downloaded and their text layers searched for the decree's
  title, for decrees of the Government and for corrections; the contents pages of all 27 issues are in the text layer. Only the form
  in 5/23 concerns the decree. Scanned pages were not read; the issues of 2026 need a subscription. The Ministry's list of regulations
  names the decree as '4/23' alone (2026-12-23).
- The site served all these files, one connection at 20 requests a minute, without refusing any.

### Kanton 10: decree on accessibility (MH-1211)

Recipe: `scripts/corpus/accessibility_cantons.py`. Searched and read on 2026-12-23. The Zakon o građenju 3/16 čl. 10 st. 6 requires the decree.

| Act | Gazette | Status |
|---|---|---|
| Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih mogućnosti … | Narodne novine Hercegbosanske županije 2/17 of 28. 2. 2017 (item 49, from p. 63; Government session of 23. 12. 2016, Broj: 01-02-406-1/16, Livno; in force 8. 3. 2017) | **Ingested**, as published; 68 articles and the annex, 506 norms |

**Where the text is.** The Ministry of Construction's page 'Propisi ministarstva' (`https://www.vladahbz.com/ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/propisi-ministarstva/`)
links it as `uredba-1.pdf` (text layer, 51 pages); the gazette issue is in the Government's free archive (`…/narodne-novine/2017/narodne%20novine%202.pdf`).
`--compare` compares the two: the differences are misreadings of the issue's OCR-like layer, except the session's date (23., not 26. prosinca;
the gazette's is taken) and a stretch of čl. 44 st. (1) that the gazette's layer lacks. Drawings are not transcribed.

**Amendment check.** The text layers of the free issues 3/17 to 10/25 (123 files) name no later act on the decree. 2026 needs a subscription.

## Kanton 10: local self-government law (MH-1360, MH-1379, MH-1685)

Recipe: `scripts/corpus/cantonal_local_self_government.py --act hbz`; edit list `scripts/corpus/amendments/canton-10-zakon-o-lokalnoj-samoupravi.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o lokalnoj samoupravi | Narodne novine Hercegbosanske županije 4/98 of 27. 3. 1998 (items 49 and 50, pp. 89–95), 13/00 of 31. 10. 2000 (pp. 242–243), 10/05 of 20. 11. 2005 (item 200, p. 307) | **Ingested** (MH-1685), 13/00 and 10/05 applied (16 edits); 52 articles |

- **Where the texts are.** The Cantonal Court in Livno posts the gazette pages of all three on its page 'Zakon o lokalnoj samoupravi' (`https://vstv.pravosudje.ba/vstvfo/H/10/article/162224`; found in MH-1677), files
  `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<id>`: `160771` (4/98, CCITT scan with a faulty recognised text layer), `160770` (13/00, page images in JPEG strips, no text layer), `160769` (10/05, text layer).
  MH-1379 had recorded 13/00 as a gap: the Government's archive has only the register of 2000, which lists it (proclamation p. 241, law p. 242). The gap is closed.
- **How they were read.** All three are transcribed (`scripts/corpus/transcribed/canton-10-zakon-o-lokalnoj-samoupravi-*.txt`). For 4/98 the Ministry of Justice's retyped copy (`/sadrzaj/slike/objave/2023/07/Zakon-o-lokalnoj-samoupravi.pdf`,
  SHA-256 664e10a4…; it holds 4/98 and 10/05, not 13/00) was compared word by word with a machine reading of the scan and with the page images: it silently corrects misprints of the gazette, which the corpus keeps.
- vladahbz.com answers with a challenge page (2026-12-25); the Ministry's copy was read from the Wayback Machine (capture 20240804093040).
- **13/00's date.** Its page headers say 31. 10. 2000, but it prints the proclamation signed on 2. 11. 2000: the day of publication is not certain.
- **Amendment check** (2026-12-25): 300 text layers of the free archive, 1996–2025, name no other amendment or repeal; 16 or 17 issues have none (among them 13 to 15/99 and 1 to 3/01), 2026 needs a subscription.

All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

## Kanton 10: weapons and public order laws (MH-1649)

Recipe: `scripts/corpus/cantonal_weapons_order_2.py` (`ho`). The public order law is no longer 'outside', as the internal affairs record above says.

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom redu i miru | 6/23 (item 217), 7/23 (ispravak, item 301) | **Ingested**, the correction applied; ended 4/07 |
| Zakon o oružju i streljivu Hercegbosanske županije | 7/26 of 11. 5. 2026 (pp. 656–695; Assembly session of 27. 4. 2026, Broj: 01-02-11.2/26; in force 19. 5. 2026) | **Ingested** in MH-1677 (below), as published; 93 articles, no norms yet (MH-1684) |
| Zakon o oružju i streljivu | 6/13, 8/13, 7/18, 6/21 | Not ingested: replaced by the law of 2026 |

- vladahbz.com, mupk10.gov.ba and skupstinahbz.com answer with a challenge page; all files come from the Wayback Machine. The Ministry's files of 6/23 (page images) and 7/23 are under `mupk10.gov.ba/public/zakonski_propisi/`.
- The new weapons law: the gazette's issues of 2026 need a subscription. Archived are the draft (`mupk10.gov.ba/public/javna-rasprava-oruzje-25/`, capture 20251211054240) and the proposal sent to the Assembly, in three parts
  (`skupstinahbz.com/wp-content/uploads/2026/04/`: `Prijedlog-Zakona-o-oruzju-i-streljivu-HBZ.pdf`, `Prijedlog-zakona-o-oruzju-II.d-dio.pdf`, `Prijedlog-Zakona-o-oruzju-III.-dio.pdf`). Drafts do not enter `corpus/`.
- Amendment check (2026-12-25) of the public order law: the free issues of 2017 to 10/25, a web search and the Assembly's archived papers of 2026.

The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1649-weapons-public-order.md`. **No norms yet.**

## Kanton 10: weapons law (MH-1677)

Zakon o oružju i streljivu Hercegbosanske županije, 7/26. Recipe: `scripts/corpus/hbz_weapons.py`. Found and read on 2026-12-25.

- **A source for every Kanton 10 law.** The Cantonal Court in Livno posts the canton's laws with their gazette pages, 83 laws from 1996 to 12/26, without a subscription: list
  `https://vstv.pravosudje.ba/vstvfo/H/10/kategorije-vijesti/117919/117920/118542`, as JSON `https://portalfo1.pravosudje.ba/vstvfo-api/news-categories//news?insId=10&categoryId=118542&rowStart=1&rowEnd=50&lang=H`
  (then 51 to 100), files `…/vstvfo-api/vijest/download/<id>`. Some have a text layer, others are scans.
- **Where the text is.** Article 161340 of that list, file `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/164066` (40 pages, SHA-256 0e417ab0…), with a text layer. It also has the earlier law and its amendments (6/13, 8/13, 7/18, 6/21).
- **Amendment check.** The court's list, with laws up to 12/26, names no later act on it. The newest capture of the Ministry's folder (14. 7. 2026) still holds the earlier law alone.
- Leads: `documentation/leads/mh-1677-kanton-10-weapons.md`.

**Met on the way** in the same list: 13/00 amending the local self-government law (id 160770, a scan; first page looked at), so the gap of MH-1379 above was closed in MH-1685. Two laws of 10/26,
without a text layer and not read, that amend the laws on internal affairs (id 166690) and on police officials (id 166605): MH-1686.
