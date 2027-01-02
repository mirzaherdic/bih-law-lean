# Sources: Kanton 10 / Hercegbosanska županija: school, higher and adult education laws, recognition, education inspection and research; the minister's rules

Part of `corpus/sources/canton-10.md`, which names the other parts; moved here word for word.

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

### Kanton 10: no textbook law, the minister's rules (MH-3012)

Searched on 2026-12-29. Ingest issues: MH-3194 (standards, workload, class size, qualifications), MH-3195 (assessment, special needs,
matura, supervision, enrolment), MH-3196 (adult and higher education).

**Searched.** 346 issue files of Narodne novine Hercegbosanske županije 1996–2025 (`vladahbz.com`; the scans before about 2007 have
little or no text layer) and the Ministry's page "Propisi Ministarstva"
(`/ministarstvo-znanosti-prosvjete-kulture-i-sporta/propisi-ministarstva/`). Issues of 2026 need a subscription.

**No law on textbooks was found.** One was planned in 8/08, 8/14 and the programme of 2018; the bill was twice before the panel for vital
interests of the Constitutional Court of the Federation (5/15, 3/17). The school laws let schools use only textbooks approved by the
Ministry (primary čl. 32, secondary čl. 37), and yearly decisions list them. The draft law on secondary vocational education (2016) was not found adopted.

| Act | Gazette | Notes |
|---|---|---|
| Pedagoški standard osnovne škole | 9/02 | in `corpus/` (MH-3194) |
| Norma nastavnika, osnovna; srednja škola | 12/03, 7/06, am. 1/24; 7/06 | in `corpus/` (MH-3194) |
| Broj učenika u razrednom odjelu, osnovna and srednja | 7/06, repealed by 5/21 | 5/21 in `corpus/` (MH-3194) |
| Stručna sprema, osnovna | 1/12, 3/12, 1/14, 6/19, 2/20 | in `corpus/` (MH-3510) |
| Stručna sprema, srednja | 1/12, 1/14, 6/19, 5/20 | in `corpus/` (MH-3510); two Ministry files with different names have the same text |
| Radno vrijeme osnovnih škola | 9/22, 10/24 (not 3/25, MH-3511) | in `corpus/` (MH-3511) |
| Vrednovanje učenika | 6/11, am. 9/21 (the Ministry's page says 9/22) | also pedagogical measures |
| Učenici s poteškoćama u razvoju | 8/17, am. 3/22, 1/24, 3/24 | earlier 7/05 |
| Stručno-pedagoški nadzor; ocjenjivanje i napredovanje učitelja | 7/18; 4/18 | |
| Matura i završni ispit; popravni ispiti | 7/05, 5/11, 10/17, 12/17; 7/10 | |
| Upis: osnovna; elementi i kriteriji za srednje | 5/05; 7/22, 8/22, 6/23, 7/25 | the first a scan |
| Daroviti učenici; umjetničko školovanje; registri škola | 7/05; 5/05; 5/05 | the last two scans |
| Stručni ispiti; dopunsko obrazovanje | 4/01, 4/02, 5/05, 3/06, 2/09, preschool 5/10; 4/01, 5/10 | 2/09 and 5/10 ingested (MH-3196) |
| Dokumentacija, osnovna; srednja | 6/21, 7/21, 11/22, 1/24; 6/22, 11/22, 5/23 | mostly forms |
| Naputak o podršci; prevencija diskriminacije | 7/21; 7/24 | the first is in issue 7 of 2021 (21. 10. 2021), filed in the archive under 2022/05 |
| Obrazovanje odraslih (five rulebooks) | 3/22, 4/22 | ingested (MH-3196) |
| Akreditacija; diploma; naknada za nostrifikaciju | 2/13; 1/10; 5/09, 4/21 | ingested (MH-3196) |
| Naputak o zapošljavanju u školama | December 2026 | Ministry, scan, 4 pages; in `corpus/` (MH-3511) |

Not found: a rulebook on disciplinary measures. Hiring: the general decree already in `corpus/` (MH-974).

### Kanton 10: pedagogical standard, workload, class size (MH-3194)

Searched on 2027-01-01. In `corpus/` from the gazette's free archive (`vladahbz.com`, issues with a text layer), by
`scripts/corpus/hbz_school_standards.py`: 9/02, 12/03, 7/06 (items 173 and 174), 5/21 (items 209 and 210) and 1/24 (item 83).

**The later class-size rulebooks are in 5/21**, not 5/22 or 4/21: the title page says 'BROJ 5' and '26. srpanj 2021.'. The running headers
of that issue misprint 'Broj 4', and the site keeps the file under `objave/2022/05/`. Both repeal the rulebooks of 7/06 (items 175 and
176), which were not ingested.

**Amendments.** The text layers of 288 issue files from 2002 to 10/25 were searched for the names of the six acts. Only 1/24 amends one of
them, and no act repeals one. Not searched: 7/02, 15/03, 5/05, 2/06, 3/10 and 8/10 (scans), 7/09 (the file holds 8/09), 10/21 and 11/21
(not on the archive's page), image pages inside other issues (mostly budget issues; their contents lists were read) and 2026 (subscription).
Leads seen on the way: an agreement in 3/14 (item 103) and the collective agreements 9/17, 2/18, 7/20 and 9/24 lower the weekly norm by
years of service; the Assembly's conclusion in 5/16 sent draft standards for both levels 'u daljnju proceduru', and none was found adopted.

**Left for later issues**: qualifications of school staff (MH-3510); working-time criteria 9/22 and 10/24 and the instruction on hiring of
December 2026 (MH-3511). '3/25' in the table above looks wrong: that issue has one act of the Ministry, on a music school.

### Kanton 10: assessment, special needs, matura, supervision, advancement, enrolment, gifted pupils, support, discrimination (MH-3195)

Recipe: `scripts/corpus/hbz_school_rules.py` (acts in `_acts.py`, notes in `_notes.py`); edit lists `scripts/corpus/amendments/canton-10-<slug>.json`;
transcriptions in `scripts/corpus/transcribed/`. Searched and read on 2026-12-31 and 2027-01-01.

| Act | Narodne novine Hercegbosanske županije | Status |
|---|---|---|
| Pravilnik o načinima, postupcima i elementima vrednovanja učenika u osnovnoj i srednjoj školi | 6/11 of 14. 11. 2011 (pp. 260–265), 9/21 of 27. 12. 2021 (pp. 632–633): **not an official consolidated text**; 9/21 applied (7 edits) | **Ingested**, 18 articles |
| Pravilnik o odgoju i obrazovanju djece s poteškoćama u razvoju | 8/17 of 4. 9. 2017 (pp. 569–580), 3/22 of 28. 2. 2022, 1/24 of 23. 1. 2024, 3/24 of 8. 3. 2024: **not an official consolidated text**; the three amendments applied (8 edits), with Privitak 1 and 2 | **Ingested**, 25 articles |
| Pravilnik o polaganju mature i završnog ispita | 7/05 of 25. 8. 2005 (pp. 236–240), 5/11 of 6. 7. 2011, 10/17 of 13. 10. 2017, 12/17 of 28. 12. 2017: **not an official consolidated text**; the three amendments applied (8 edits; new čl. 29) | **Ingested**, 33 articles |
| Pravilnik o načinu i uvjetima polaganja popravnih ispita u srednjim školama | 7/10 of 5. 8. 2010 (pp. 339–340): as published | **Ingested**, 13 articles |
| Pravilnik o stručno-pedagoškom nadzoru | 7/18 of 22. 10. 2018 (pp. 481–484; the Zavod za odgoj i obrazovanje for two cantons): as published | **Ingested**, 22 articles |
| Pravilnik o ocjenjivanju i napredovanju odgojitelja i stručnih suradnika u predškolskim ustanovama te učitelja, nastavnika/profesora i stručnih suradnika u osnovnim i srednjim školama | 4/18 of 27. 4. 2018 (pp. 239–247): as published, without forms 1 to 6 | **Ingested**, 28 articles |
| Pravilnik o upisu djece u osnovnu školu | 5/05 of 25. 6. 2005 (pp. 156–158): a scan **transcribed by hand**; Prilozi 1 to 6 not printed on the pages posted | **Ingested**, 22 articles |
| Odluka o dobnoj granici upisa djece u osnovnu školu na području Hercegbosanske županije | 5/25 of 16. 4. 2025 (item 224, p. 718): as published | **Ingested**, 4 articles |
| Pravilnik o osnovnom umjetničkom školovanju | 5/05 of 25. 6. 2005 (pp. 153–156): a scan **transcribed by hand** | **Ingested**, 29 articles |
| Pravilnik o osnovnoškolskom odgoju i obrazovanju darovitih učenika | 7/05 of 25. 8. 2005 (pp. 234–236): as published | **Ingested**, 14 articles |
| Pravilnik o srednjoškolskom obrazovanju darovitih učenika | 7/05 of 25. 8. 2005 (pp. 240–243): as published | **Ingested**, 24 articles |
| Odluka o elementima i kriterijima za izbor kandidata za upis u srednje škole u Hercegbosanskoj županiji | 7/25 of 8. 8. 2025 (pp. 881–884; ends 7/22, 8/22, 6/23, 7/24): as published; the underlined (decisive) subjects are in `meta.json` | **Ingested**, 9 articles |
| Naputak o načinu i obliku provođenja odgojno-obrazovne podrške i stručnog tretmana | 7/21 of 21. 10. 2021 (pp. 486–494): as published | **Ingested**, 33 articles |
| Smjernice za prevenciju, prepoznavanje i zaštitu od diskriminacije u obrazovanju u osnovnim i srednjim školama Hercegbosanske županije | 7/24 of 13. 8. 2024 (pp. 737–744): as published, without the explanation and Prilozi 1 and 2 | **Ingested**, 21 articles |

**Where the texts are.** The Ministry's page (MH-229, above) posts the gazette pages of the acts up to 4/18, of 9/21 and of 3/22; the rest are in the whole issues of
the Government's archive. All have a text layer but the two acts of 5/05, which are scans.

**Amendment check.** The text of 216 issue files of 2005 to 10/25 was searched for each act's title: nothing beyond the amendments above. Four files have no text layer
(5/2005, 2/2006, 3/2010, 8/2010) and were not searched, nor were the announcement supplements and the issues of 2026 (subscription);
7/09, 10/21 and 11/21 are not in the archive (MH-3194).

**Not ingested.** The enrolment criteria of 7/22 (with 8/22), 6/23 and 7/24: ended by 7/25 čl. 8. The yearly decisions on the number of pupils to enrol: quotas for one
year. The rulebook on pupils with difficulties of 7/05: repealed by 6/15, and that by 8/17. The forms the rulebooks of 5/05 (enrolment), 4/18 and 7/21 name are not on
the gazette pages.

### Kanton 10: adult education, higher education and professional exams (MH-3196)

Recipe: `scripts/corpus/hbz_education_bylaws.py` (11 rulebooks, 224 articles; norms: MH-3526, MH-3527). Read on 2027-01-01 from the gazette pages on the Ministry's page
"Propisi Ministarstva" and compared with the whole issues in the Government's archive.

| Subject | In `corpus/` | Left out |
|---|---|---|
| Adult education: standards; records; duration; form of public documents | 3/22 (35, 27, 9, 20 articles) | the correction in 4/22 changes only the preamble of the rulebook on duration |
| Adult education: content and issue of public documents | 4/22 (17) | |
| Accreditation; diploma and diploma supplement | 2/13 (25); 1/10 (13) | |
| Fee for the recognition of foreign certificates | 5/09 with 4/21 applied (6) | no act on this fee stands in 4/22: the archive keeps issue 4/21 in its folder 2022/05 |
| Exam of preschool staff; supplementary pedagogical education | 5/10 (27; 7) | both repeal the rulebooks of 4/01; forms SI-1 to SI-5 |
| Exam of teachers in schools | 2/09 (38) | forms SI-1 to SI-5 (images); the superseded rulebooks below |

**Superseded, not ingested.** School exam: 4/01; the rulebook of 4/02 was put out of force by a decision in 5/03, which kept 4/01; then
5/05 (a scan), amended by 3/06; 2/09 čl. 37 repeals both. Adult education: 5/05, repealed by the law 1/17 čl. 41.

**Two rulebooks on the same documents.** 3/22 (name, content and form) and 4/22 (content and issue) both regulate the certificates of
adult education, and 4/22 does not repeal 3/22.

**Amendments.** 302 issues of 2001 to 2025 were searched by text. Without a text layer: 1, 2, 3, 10 to 13/2001, 7/2002, 15/2003, 5/2005,
3/2010, 8/2010; parts of 7/2014, 1/2018, 3/2020, 6/2020 and 9/2025. Not available: 7/2009 (the archive's file holds 8/2009), 10 and 11/2021
(not on the archive's page) and the issues of 2026 (subscription), so a change made there would not be seen.

### Kanton 10: qualifications of school staff (MH-3510)

Recipe: `scripts/corpus/hbz_school_standards.py` (transcriptions from the text layer, edit lists `scripts/corpus/amendments/canton-10-<slug>.json`). Read on
2027-01-02 from the whole issues in the Government's archive, all with a text layer.

| Act | Narodne novine Hercegbosanske županije | Status |
|---|---|---|
| Pravilnik o stručnoj i pedagoškoj spremi učitelja i stručnih suradnika u osnovnom školstvu | 1/12 of 7. 3. 2012 (item 2), 3/12 of 14. 6. 2012 (item 23), 1/14 of 13. 1. 2014 (item 26), 6/19 of 2. 9. 2019 (item 151), 2/20 of 15. 4. 2020 (item 34): **not an official consolidated text**; 11 edits | **Ingested**, 12 articles |
| Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju nastavnika u srednjem školstvu | 1/12 (item 3), 1/14 (item 25), 6/19 (item 150), 5/20 of 10. 8. 2020 (item 5): **not an official consolidated text**; 8 edits | **Ingested**, 19 articles |

**Only 1/12 holds rulebooks**; the other issues amend them. 1/12 repeals the rulebooks of 7/05 (primary; amended by 12/05 and 1/06) and 14/99 (secondary),
which were not ingested. The Ministry's page "Propisi Ministarstva" links 1/12 to 6/19 and does not name 2/20 or 5/20; its link for the primary '1/14' opens
the file of 6/19, so the gazette was used throughout.

**Amendment check.** The 140 files of the archive for 1/12 to 10/25 were searched by text for the titles and for '1/12': nothing beyond the issues above, and no
repeal. The numbers on the title pages run without a gap in every year but 2021, where 10/21 and 11/21 are not in the archive. Not searched: the announcement
supplements, image pages inside other issues (the contents lists have text), and 2026 (subscription).

### Kanton 10: working time and extended stay in primary schools, hiring in schools (MH-3511)

Recipe: `scripts/corpus/hbz_school_standards.py` (edit list `scripts/corpus/amendments/canton-10-kriteriji-za-radno-vrijeme-u-osnovnoj-skoli.json`). Read on 2027-01-02.

| Act | Source | Status |
|---|---|---|
| Kriteriji za radno vrijeme u osnovnoj školi | Narodne novine Hercegbosanske županije 9/22 of 8. 9. 2022 (item 370), 10/24 of 27. 12. 2024 (item 588), archive files with a text layer: **not an official consolidated text**; 3 edits | **Ingested**, 9 articles |
| Program rada produženog boravka u osnovnoj školi | 9/22 (pp. 855–860); the contents list does not name it, čl. 4 and 8 of the criteria rest on it | **Ingested**, 13 chapters |
| Naputak o obvezi provođenja postupaka zapošljavanja u osnovnim i srednjim školama | `vladahbz.com/sadrzaj/slike/objave/2026/12/NAPUTAK.pdf`, a scan; published on the Ministry's website only (its point V) | **Ingested**, transcribed by hand, 5 points and the explanation |
| Zaključak Skupštine 01-02-63/26 of 30. 11. 2026, which the instruction answers | `skupstinahbz.com/2026/12/02/zakljucak/`, a scan (`20261202104017-1.pdf`; `g4.py --place` draws it) | **Ingested**, transcribed by hand, 5 points; not compared with the gazette |

**No amendment in 3/25.** The 72 files the archive lists for 5/22 to 10/25, announcement supplements included, all have a text layer and were searched for 'radno
vrijeme' of primary schools and 'produženi boravak': only 9/22 and 10/24 regulate it (1/24 and 6/25 only pay for equipment or list an institution). The Ministry's page
links 10/24 alone. The '3/25' of MH-3012 is a mistake.

**The Assembly's site** (`skupstinahbz.com`, WordPress with an open API) posts conclusions, agendas and session papers as scans, without a subscription: a source for the
Assembly's acts of 2026. Its second session (30. 12. 2026) adopted a decision on the Conclusion. **Not found**: the adopted text; only the draft is posted, as the last
page of `2026/12/Odluka-o-davanju-suglasnosti.pdf` (consents for posts in four bodies, none a school; not ingested, as a draft).

**Not searched**: the gazette issues of 2026, which are for subscribers, and those of 2025 after 10/25, which the archive does not list.
