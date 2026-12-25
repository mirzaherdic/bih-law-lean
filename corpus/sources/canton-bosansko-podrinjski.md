# Sources: Bosansko-podrinjski kanton Goražde

Records of the sources of particular acts of Bosansko-podrinjski kanton Goražde (`canton-bosansko-podrinjski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

## BPK Goražde: education, health, internal affairs, spatial planning (MH-184, MH-186, MH-188, MH-190, MH-758, MH-759)

### BPK Goražde: health care laws (MH-186)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, health. **No act ingested: the canton has no health care law.**
The issue was closed as Canceled. Searched on 2026-12-20.

Health care in the canton is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10, 75/13 and the others,
which the Ministry lists as the laws it applies). The canton's public health institutions were founded or taken over
by decisions, not laws: the Odluka o osnivanju Javne zdravstvene ustanove Kantonalne bolnice Goražde (listed in the
1997 register) and the Odluka o preuzimanju prava i obaveza osnivača i usklađivanju organizacije i poslovanja Javne
zdravstvene ustanove Kantonalna bolnica Goražde (12/13, amended 3/22 and 12/22 as the Ministry lists them), the decision
of the same title on the JU Dom zdravlja „Prača” (11/12), and the Odluka o osnivanju Javne ustanove Zavod za javno
zdravstvo Bosansko-podrinjskog kantona Goražde (amended by a later decision); the institutions' statutes are published in
the gazette with the Assembly's or the Government's consent. None of these is a law, so none was ingested.

| Act | Gazette | Status |
|---|---|---|
| Zakon o Kantonalnom zavodu zdravstvenog osiguranja (Bosansko-podrinjskog kantona) Goražde | 8/97 (the 1997 register: 'ZAKON o Kantonalnom zavodu za osiguranje'), Zakon o izmjenama i dopunama 8/99 (the 1999 file's table of contents, items 248–249, p. 213), Zakon o izmjenama i dopunama 5/16 (item 274, p. 903; Assembly, 13th session, 25. 4. 2016; the issue prints it once, in Cyrillic; only its heading and promulgation were read) | Not ingested: health insurance, not health care (as MH-168 and MH-177 left the TK and ZDK insurance institutes' laws); filed as a follow-up and **ingested in MH-758** (section below). 8/97 and 8/99 are not in the archive; the Ministry posts the law with both amendments as a 12-page scan without a text layer (`https://ms.bpkg.gov.ba/media/uploads_ms/2014/03/21.-Zakon-o-ZZO-BPK-Sl.novine-BPK-Gorazde-8-97-8-99-i-5-16.pdf`, 'HP Scan') |

How it was searched:

- The Assembly's list of laws (`https://bpkg.gov.ba/skupstina/3145/zakoni/`, about 100 laws and amending laws with their
  gazette numbers, PDFs under `/media/images/…`): no law on health care or a health institution.
- The Ministry for social policy, health, displaced persons and refugees, 'Zakoni i propisi'
  (`https://ms.bpkg.gov.ba/ministarstvo/773/zakoni-i-propisi`): the cantonal laws it lists are the social protection laws,
  the Zakon o osnivanju JU „Dom za stara i iznemogla lica” (social care) and the insurance institute's law above; the
  rest are FBiH laws and rulebooks, the lists of essential medicines and the statutes and founding decisions of the
  health institutions.
- The text of every issue in the Government's gazette archive (below), searched for law headings ('ZAKON', 'Z A K O N',
  'З А К О Н', 'ЗАКОН' with the next four lines; 253 headings) and for citations of cantonal laws ('Zakon(a) o …
  („Službene novine Bosansko-podrinjskog kantona Goražde" …') naming 'zdravstv', 'bolnic', 'apotek', 'lijek', 'ljekar',
  'zarazn', 'pacijent', 'medicin', 'zavod', 'osigura' (and the Cyrillic forms in the headings). The only hits are the
  insurance institute's law and its amending laws; the decisions above turn up as 'Odluka o …' only.

Not searchable: the issues of 1997–2004, of which the archive holds only a few pages a year (below); the scanned pages
of 2016 nos. 4 and 7 (a strategy and other annexes as images); the 2005 issues whose body text is set in fonts without a
Unicode map (2005 no. 5: titles readable, the text not). A law of those years still in force would be cited by later
acts, and none on health care is.

The archive as a whole (read 2026-12-20; the general row for the canton in `corpus/SOURCES.md` is kept as MH-52 wrote
it): `https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/` lists one PDF per issue ('Broj N') under a
heading per year from 2005 to 2026 (15/26 of 15. 12. 2026), 327 issues under `/media/images/2011/07/novine-N-YY….pdf`,
`/dokumenti/sluzbene_novine/YYYY/…` and other paths (file names do not follow one pattern; 2007 no. 14 is three files,
`novine14-07-PRVI DIO.pdf`, `-DRUGI DIO-TAB.pdf`, `-TRECI DIO.pdf`), and one PDF for each year 1997–2004
(`sl-nov-bpk-YYYY.pdf`, `sl.nov-bpk-2003.pdf`) that holds only 8 to 41 scanned pages with an OCR text layer (the 1997
file is that year's chronological register). Every file downloads without a login. Each issue prints every act in
Bosnian, Croatian and Serbian (Cyrillic) one after another. The issues of 2005–2026 have a text layer; for 2013 no. 4,
2014 nos. 5 and 15, 2015 no. 3, 2019 no. 3, 2021 no. 12 and 2022 no. 1 `pdf_text.py` stops in its footnote step
(StopIteration) and `--raw` reads them.

### BPK Goražde: education laws (MH-184)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, education. Recipe: `scripts/corpus/bpk_education.py`; edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-osnovnom-odgoju-i-obrazovanju.json` (15 edits) and
`…-zakon-o-srednjem-obrazovanju-i-odgoju.json` (55 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Закон о основном одгоју и образовању (Zakon o osnovnom odgoju i obrazovanju) | Službene novine BPK Goražde 5/16 (item 270, Serbian and Bosnian editions; Assembly, 25. 4. 2016, Број: 01-02-317/16), 6/16 (correction of the Bosnian edition only), 9/20 (item 562, Serbian), 8/23 (item 587, Serbian), 6/25 (item 494, Croatian) | **Ingested**, the Serbian edition, the three amending laws applied; 115 articles (čl. 26a, 68a inserted); 655 norms |
| Закон о средњем образовању и одгоју (Zakon o srednjem obrazovanju i odgoju) | 10/11 (item 431, Serbian only; Assembly, 1. 7. 2011, Број: 01-02-522/11), 5/16 (item 272, Serbian and Bosnian), 9/20 (item 564, Serbian), 4/24 (item 424, Serbian), 6/25 (item 496, Croatian) | **Ingested**, the four amending laws applied; 187 articles (čl. 41a, 108a, 117a, 129a inserted; čl. 70–75 deleted by 5/16); 927 norms |
| Закон о високом образовању (Zakon o visokom obrazovanju) | 3/26 (item 167, Serbian only; Assembly, Број: 01-02-98/26) | **Ingested**, as published; 161 articles; 1 047 norms |
| Zakon o visokom obrazovanju (2/10, Croatian; 12/14; 10/17, Serbian) | read in the issues | Not ingested: repealed by 3/26 čl. 159 |
| Zakon o predškolskom odgoju i obrazovanju (15/09, 7/14), Zakon o obrazovanju odraslih (5/15), the Government's pedagogical standards for preschool, primary, secondary and higher education | the Ministry's list 'Zakoni i propisi'; cited in the issues | Not ingested: outside "primary, secondary and higher education" (the standards are bylaws); the two laws were ingested in MH-759 (below) |

Files: the whole issues on bpkg.gov.ba, linked from the list 'Službene novine BPK Goražde'
(`https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/`, one link per issue, 2005–2026; the links read
`…/ocms/../media/images/<year>/<month>/<file>.pdf`, which resolves to `…/media/images/…`): 10/11
`www.bpkg.gov.ba/media/images/2011/07/novine-10-11-1.pdf`, 5/16 `…/2011/07/sluzbene-novine-5-16.pdf`, 9/20
`…/2011/07/novine-9-20-1.pdf`, 8/23 `…/2011/07/Broj-8.pdf`, 4/24 `bpkg.gov.ba/media/images/2011/07/Broj-4.pdf`, 6/25
`…/2025/06/Broj-6.pdf`, 3/26 `…/2011/07/novine-3-26-2-1.pdf` (many files sit under the folder '2011/07' whatever their
year). The recipe checks each file's SHA-256 (`bpk_education.ISSUES`). The list's years follow its headings; file names
are not reliable (2012 'Broj 3' links `novine-03-11.pdf`), so the masthead of each issue read was checked.

The cantonal Ministry for Education, Youth, Science, Culture and Sport (`mo.bpkg.gov.ba/preuzmanja/1496/zakoni-i-propisi`)
posts Word-made copies, not gazette pages: the primary law 5/16 in Latin with a gazette line added, the secondary law
10/11 in Latin ('Osnovni tekst', and a 20-page copy headed '… br. 10/11'), the amendment 5/16 of the secondary law in
its Serbian edition, a draft ('PRIJEDLOG', April 2024) of the amending law 4/24, the higher education law 2/10 and 12/14
(gazette issues) and a draft of 2009. They were not used. The Assembly's list of laws (`bpkg.gov.ba/skupstina/3145/zakoni/`)
holds only the adult education law among the education laws.

How the current versions were found: every issue of 2009–2026 on the list (257 files, 1/09 to 15/26) was read as text
(`pdf_text.py`; eight issues whose layout step failed were read in raw mode: 4/13, 5/14, 15/14, 3/15, 3/19, 12/21, 1/22,
and 4/16) and searched in Latin and Cyrillic for every law, correction, authentic interpretation and judgment whose title
names primary, secondary or higher education, and for the laws' citations. Found: the acts in the table, the earlier
primary law's amending acts (6/09 and later, repealed with that law by 5/16 čl. 112), work programmes of the Government
(2014–2026) that plan amendments and new laws, and no authentic interpretation or judgment on the laws in force. Each
amending act cites the ones before it, and the latest citations close the chains: the primary law '5/16, 6/16, 9/20 i
8/23' (6/25) and '05/16, 06/16, 09/20, 08/23, 06/25' (2025–2026 bylaws); the secondary law '10/11, 05/16, 09/20, 04/24,
06/25' (3/26); the higher education law '3/26' (12/26). 4/16 (132 pages) and 7/16 (440 pages) are mostly scans with no
text layer and could not be searched; the citations show that neither holds an amending act of these laws. Not checked:
issues after 15/26.

Quirks:

- **Language editions.** The gazette prints each act in one or more of the canton's official languages and says which in
  its table of contents ('(српски језик)', '(босански језик)'); whole issues are not editions of their own. 10/11, 9/20,
  8/23, 4/24 and 3/26 print these laws in Serbian only, in Cyrillic; 5/16 prints the primary law and the amendment of the
  secondary law in Serbian (pp. 813, 896) and then in Bosnian (pp. 856, 899); 2/10 printed the earlier higher education
  law in Croatian; 6/25 prints its laws in Croatian only. The Serbian edition is read, so that each act is in one script
  except the articles 6/25 adds. The 6/16 correction of čl. 113 of the primary law concerns the text 'objavljenom na
  latiničnom pismu'; the Serbian edition already reads '2016/2017'.
- **Latin look-alike letters.** Some issues type Latin a, o, e, j, c, p, x, y, m, A, O, E, J, C, P, X, Y, K, M, H, T, B
  inside Cyrillic words; 9/20 sets most of its Cyrillic text so ('Зaкoн', 'Члaн', 'З A К O Н', 'mинистaр'). The recipe
  reads them as Cyrillic inside a word that holds Cyrillic letters, and as the words 'а', 'о', 'је' and list labels between
  Cyrillic words (`bpk_education.look_alikes`); words of Latin letters only ('online', 'firewall', Roman numerals) stay.
- **Word division.** The gazette divides words at line ends ('об-' / 'разовања') and also breaks compounds after their
  hyphen ('одгојно-' / 'образовни', 'Босанско-' / 'подрињског'). A hyphen is kept where the issue prints the compound with
  its hyphen inside a line, dropped where it prints the joined word, and otherwise decided by the act's lists, read on the
  page (`ACTS` 'compounds', 'divided'). A few words are broken at a line end with no hyphen ('сту' / 'дената', 'ЕЦ' / 'ТС'),
  joined (`ACTS` 'spaces').
- **Masthead and running lines.** The first page of an issue prints its masthead ('Година XIX– Број 5', 'Г О Р А Ж Д Е',
  the subscription line 'Аконтација за II квартал …') inside the text of the first act (5/16: inside čl. 1 st. (1) of the
  primary law, between 'об-' and 'разовања'); the page line ('Број 5 – страна 821') and the date line ('28. април/травањ
  2016.') head every page. All are dropped and never joined to the line before.
- **Printing slips kept** are listed in each act's `meta.json` notes (e.g. the primary law's Serbian edition numbers a
  paragraph '(5)' inside the word 'домаће' in čl. 11; the secondary law prints the label 'и)' inside 'полицијска' in čl. 57).

### BPK Goražde: preschool and adult education laws (MH-759)

Follow-up of MH-184. Recipe: `scripts/corpus/bpk_education.py`; edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-predskolskom-odgoju-i-obrazovanju.json` (9 edits) and
`…-zakon-o-obrazovanju-odraslih.json` (24 edits). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde | 15/09 (item 1329, Bosnian; Assembly, 24. 12. 2009, Broj: 01-02-1160/09), 7/14 (item 316, Croatian) | **Ingested**, the amending law applied; 79 articles; 369 norms |
| Закон о образовању одраслих Босанско-подрињског кантона Горажде (Zakon o obrazovanju odraslih) | 5/15 (item 264, Serbian; Assembly, 12. 5. 2015), 12/19 (item 502, Serbian), 7/26 (item 628, Bosnian) | **Ingested**, the two amending laws applied; 79 articles; 369 norms |
| Zakon o predškolskom odgoju i obrazovanju 8/99 | the 1999 file's table of contents | Not ingested: repealed by 15/09 čl. 79 |
| The Government's Pedagoški standardi i normativi: preschool (9/10, 12/14, 4/18, 1/22, as 10/26 cites them), primary (10/23, 7/24, 7/25, 10/25, 13/25 and its correction, amended again in 9/26), secondary (10/23, 7/25, 10/25, 4/26, amended again in 14/26) | cited in the issues | Not ingested (bylaws). Those for higher education were not looked up |

Files (whole issues from the list 'Službene novine BPK Goražde'; SHA-256 in `bpk_education.ISSUES`): 15/09
`www.bpkg.gov.ba/dokumenti/sluzbene_novine/2009/novine-15-09.pdf`, 7/14 `…/media/images/2011/07/novine-07-14.pdf`, 5/15
`…/2011/07/novine-5-151.pdf`, 12/19 `…/2011/07/novine-12-19.pdf`, 7/26 `bpkg.gov.ba/media/images/2026/06/novine-7-26.pdf`.
The list answers 406 to a bare `Mozilla/5.0` user agent; `fetch_act.USER_AGENT` works. Its last issue on 2026-12-22 is
15/26. The Ministry's and the Assembly's copies of the laws were not used.

How the current versions were found: the text of every issue in the archive (2005 to 15/26, downloaded for MH-186, and the
yearly files 1997–2004) was transliterated to Latin and searched for the titles of laws, amending laws, corrections,
interpretations and judgments on preschool and adult education and for the laws' citations. The filed gazette list of the
adult education law ('5/15') was short of 12/19 and 7/26. Later acts close the chains: preschool '15/09, 07/14' (10/26), adult
education '05/15, 12/19, 07/26' (8/26). 2/21 prints a judgment on the Srednjobosanski kanton's adult education law (5/17), not
on this canton's. 4/16 and 7/16 are mostly scans and could not be searched.

Quirks:

- 15/09 prints article titles without brackets, numbers paragraphs only in some articles ('1.') and divides words at line
  ends almost anywhere ('obr-azovanje'): `split_plain` and `rejoin_plain` read it. The masthead of 15/09 stands inside
  čl. 1 ('ut-' / 'vrđuju').
- 5/15 sets a few words apart with no hyphen at a line end ('дјелат ности', 'подр учју', 'одговорн ости'), joined; its
  čl. 73 ends with the line 'ЕУ / ИПА.', which the splitter took for a title, rejoined.
- 12/19 prints its new texts mostly without a closing quotation mark, and its čl. 13 announces a replacement of čl. 37 but
  words a substitution (applied as such).

### BPK Goražde: internal affairs laws (MH-188)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, internal affairs. Recipe: `scripts/corpus/bpk_internal_affairs.py` (the
layout functions of `zdk_education.py` and `usk_education.py`); edit list
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde.json`.
Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde (Assembly, 5th regular session, 24. 6. 2015) | 6/15 (item 327, Bosnian, pp. 1019–1046) | **Ingested**; no amending act; 413 norms |
| Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Assembly, 7th regular session, 31. 10. 2019) | 13/19 (item 607, Bosnian, pp. 1785–1841), Ispravka štamparske greške 7/20 (Bosnian, Secretary of the Assembly, 15. 6. 2020), Ispravka štamparske greške 2/21 (Cyrillic, 26. 2. 2021), Zakon o izmjenama i dopunama 11/21 (item 869, Cyrillic, 21st regular session, 15. 11. 2021) | **Ingested**, 7/20 and 11/21 applied (85 edits); 900 norms |
| Zakon o unutrašnjim poslovima BPK 9/10 and the law of 2002 (2/02, 8/02, 10/02, 3/03) | various | Not ingested: repealed by 6/15 čl. 85 (9/10) and by 9/10 |
| Zakon o policijskim službenicima Kantona 12/06, 13/07, 8/08, 17/08, 7/09, 10/18 | various | Not ingested: repealed by 13/19 čl. 146 (the Ministry's page still links 12/06 … 7/09 as the law) |
| Zakon o nabavljanju, držanju i nošenju oružja i municije (10/17, 13/19, 16/23; a draft of a new law, June 2026), Zakon o javnom okupljanju (5/03, 11/15) | various | Not ingested: weapons and public assembly, outside 'internal affairs and police officials' (as for Unsko-sanski, Posavski, Tuzlanski and Zeničko-dobojski) |
| The Government's and the minister's bylaws under both laws (the Government's plan of bylaws, 2/20; Uredba o dodjeljivanju i oduzimanju činova 4/23, amended 15/23; Pravilnik o disciplinskom postupku 12/20; Poslovnik o radu Policijskog odbora, corrected 7/20) | various | Not ingested (bylaws) |

Files: the issues as the Government's archive links them (`https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/`):
`https://www.bpkg.gov.ba/media/images/2011/07/novine-06-151.pdf` (6/15), `…/novine-13-19.pdf` (13/19), `…/novine-07-20.pdf`
(7/20, the correction on page 222 of the file), `…/novine-02-21-1.pdf` (2/21, page 302) and `…/novine-11-21.pdf` (11/21). The
Assembly's list of laws (`https://bpkg.gov.ba/skupstina/3145/zakoni/`) links the interior law as
`/media/images/2011/05/Zakon-o-unutrašnjim-poslovima-BPK-Službene-novine-06-15.pdf` and no police officials law; the Ministry
of Internal Affairs' 'Zakoni i propisi' (`https://mup.bpkg.gov.ba/ministarstvo/819/zakoni-i-propisi`) links 6/15
(`/media/images/2011/07/novine-06-151.pdf`) and, as the police officials law, only the issues of the repealed law of 2006
(12/06, 13/07, 8/08, 7/09).

How the current versions were found: the text of every issue in the archive (downloaded for MH-186; the issues of 2005–2026 to
15/26) searched for every citation of the two laws with their gazette numbers (Latin and Cyrillic) and for law headings and
corrections ('ISPRAVK', 'ИСПРАВК'). The interior law is cited as '6/15' alone in every later act (the last in Cyrillic in
3/26); the police officials law as '13/19, 7/20, 2/21 i 11/21' from 2022 (the last in 4/26). The chronological law headings of
2019–2026 show no other act on either law; 7/20 and 2/21 are corrections printed under 'ISPRAVKE' with no item number, found by
the citations and then read in the issue.

Quirks:
- The issues of 2015–2021 print each act once, in one language: 6/15, 13/19 and 7/20 in Bosnian, 2/21 and 11/21 in Cyrillic
  (2/21 sets Latin look-alike letters inside Cyrillic words, 'Зaкoну'). The words 11/21 inserts or substitutes are kept in
  Cyrillic as printed; item labels are written in the list's Latin letters (`meta.json` notes).
- Two columns per page; the running header ('Broj 13 – strana 1786' and the date) is printed on one or two lines, and the
  first page's masthead block (issue number, date, 'GORAŽDE', the subscription price) is read after the first column's text:
  both dropped by the recipe.
- The gazette divides words at a line end irregularly ('Up-rave', 'kant-ona', 'policijsk-im'): 638 hyphens dropped in the
  interior law and 1 295 in the police law (most because the act prints the joined word inside a line, the others read and
  listed), compounds kept ('Bosansko-podrinjskog', 'Bonn-Petersburgu'). One hyphen is printed inside a line (the title of
  POGLAVLJE IX, 'UP-RAVE'); 'EU-' / 'ROPOL' (13/19 čl. 36) is joined after the word check.
- Items labelled with a letter with a diacritic or a digraph ('ž)', 'š)', 'nj)': 6/15 čl. 8, 22, 49) and the rows of the
  table of fines (13/19 čl. 124 st. (2)) are joined to the line before by the layout step and are put back on lines of their
  own; three line breaks inside citations are rejoined (13/19 čl. 59, 75, 112).
- 6/15 prints the heading of čl. 81 as '81.' (no 'Član'); 13/19 prints the titles of čl. 40 and 42 without a closing
  parenthesis, and cuts čl. 46 st. (1) tač. d) and čl. 57 st. (1) tač. b) off mid-word (what 2/21 and 7/20 correct).
### BPK Goražde: spatial planning and construction (MH-190)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, spatial planning and construction. Recipe:
`scripts/corpus/bpk_spatial.py` (reads the issues with `zdk_education.py`); edit list
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-prostornom-uredjenju-i-gradjenju.json` (12 edits). Searched
on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde | Prečišćeni tekst 7/13 (items 521 and 521a; established by the Assembly's Ustavna i zakonodavno-pravna komisija on 28. 5. 2013 from 15/09 and 4/13), Zakon o izmjenama i dopunama 16/13 (item 1035: new čl. 118a, čl. 180 st. (3)), Zakon o izmjenama i dopunama 6/15 (item 325: čl. 115 st. (7), 156, 157, 188), Zakon o izmjeni 7/17 (item 432, Cyrillic only: čl. 188 st. (1)), Zakon o izmjeni 8/22 (item 716, Cyrillic only: čl. 188 st. (1)), Zakon o izmjeni i dopuni 11/24 (item 1298: čl. 109 st. (5), čl. 188 st. (1)), Zakon o izmjenama 7/26 (item 630: čl. 109 replaced, čl. 188 st. (1)) | **Ingested**, the six amending laws applied; 198 articles. One law for both fields; the law 15/09 (čl. 193) repealed the Zakon o prostornom uređenju 8/04 and the Zakon o građenju |
| Zakon o prostornom uređenju i građenju (15/09), Zakon o izmjenama i dopunama (4/13) | 15/09 item 1331 (Assembly, 31st session, 24. 12. 2009; published 29. 12. 2009), 4/13 item 259 | Not ingested separately: both are in the consolidated text 7/13, which is the base |
| Judgment of the Constitutional Court of the FBiH U-55/23 (13. 12. 2024) | 1/25, item 1 | Read: čl. 149 and 151 do not violate the City of Goražde's right to local self-government; no text changed |

Files: the whole issues from the Government's archive (`https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/`):
7/13 `media/images/2011/07/novine-07-13.pdf` (SHA-256 `aa07f836be0a63b4689deec2eb01d85d39ef5e6e883151d75813ff9ac1b9508e`),
16/13 `novine-16-13.pdf` (`7a6455ad00da32b32bb7d06e87543ea78696816edb30c3ee53b9b1d2c68c6828`), 6/15 `novine-06-151.pdf`
(`6bf1e418dc1d07fdeb76863211d0de685eae22c2f2dcc76d2f12e04ed5ec2324`), 7/17 `novine-7-17.pdf`
(`01c5065852e2126b8f831e15e865702c105d7df94c13b0945ecfb3517b36c493`), 8/22 `media/images/2022/10/novine-08-22.pdf`
(`e6a670ee0c59223e58ca54b06c6c3b6f887a1c8314c4d2fa7bd2e46708b0cac6`), 11/24 `media/images/2024/12/Broj-11-2.pdf`
(`d6386c81ed2770b0a25be40b259ec77d633180644b6f35725211331f1d69512a`), 7/26 `media/images/2026/06/novine-7-26.pdf`
(`a66666cc5a2e6128edd65b8466a8ade07c1cab8cf5e51f09322514e17f6e48a6`). The Assembly's list of laws
(`https://bpkg.gov.ba/skupstina/3145/zakoni/`) posts the consolidated text as its own file
(`media/images/2011/05/Zakon-o-prostornom-uređenju-i-građenju-BPK-Goražde-Prečišćeni-tekst-Sl-novine-BPK-7_13.pdf`, 75 pages)
and the amending laws 16/13, 6/15, 7/17 and 8/22 as page extracts of the issues; it does not list 11/24 or 7/26.

How the current version was found: the text of every issue in the archive from 2009 to 15/26 (257 files) searched for
'prostorn… uređenj…' with 'zakon' nearby, for the titles of amending laws ('Zakon o izmjen…/dopun… … prostornom uređenju')
in Latin and Cyrillic, and for the edits of čl. 188; the issues' tables of contents list each amending law. Each amending
law cites those before it (7/26 čl. 1: '7/13 - prečišćeni tekst, 16/13 i 6/15, 7/17, 8/22 i 11/24'). Also found: the
Assembly's decisions on amendments to the drafts (5/13, 1/14, 7/15), the drafts in the work programmes (Cyrillic 6/12, 4/14,
5/17), and the judgment above. No other amending law or authentic interpretation. Not read: the issues after 15/26.

Quirks: the Assembly's copy of the consolidated text is not the gazette text: its enacting clause leaves the session's
date blank and its wording differs in some hundred places (a language edit: 'okoliš'/'okolina', 'nasljeđe'/'naslijeđe',
'Sl. novine'/'Službene novine', word order); it prints the chapter title 'VII. GRADILIŠTE' over čl. 125, which the gazette
leaves out. The gazette 7/13 divides about 500 words at line ends that it prints nowhere else inside a line, sometimes
repeating the hyphen at the start of the next line ('do-' / '-kumenta'); the recipe decides those from the Assembly's
copy, which breaks its lines elsewhere (joined word inside a line: a division; hyphenated: a compound), and lists the
rest (read on the page). The running header can share a line with a column's first line ('… čiji Broj 7 – strana 1194',
čl. 188): cut off. The consolidated text ends with its čl. 194 and no signature: the act is cut at the next item number
(522). The issues 7/17 and 8/22 print the Assembly's acts in Cyrillic only; 6/15 and 11/24 run over the issue's first page,
whose masthead lines are dropped.

### BPK Goražde: health insurance institute (MH-758)

Follow-up of MH-186. Recipe: `scripts/corpus/bpk_health.py`; edit list
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-kantonalnom-zavodu-zdravstvenog-osiguranja.json` (33 edits);
transcriptions of 8/97 and 8/99 in `scripts/corpus/transcribed/`. Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o Kantonalnom zavodu zdravstvenog osiguranja (8/97: 'za zdravstveno osiguranje') | 8/97 (1. 9. 1997, item 203, pp. 350–353; Assembly, 25. 8. 1997), Zakon o izmjenama i dopunama 8/99 (10. 6. 1999, item 249, p. 213; Assembly, 9. 6. 1999), Zakon o izmjenama i dopunama 5/16 (28. 4. 2016, item 274, p. 903; Assembly, 25. 4. 2016) | **Ingested**, the two amending laws applied; 26 articles, 94 norms |
| Statut Zavoda zdravstvenog osiguranja Bosansko-podrinjskog kantona Goražde | 6/16 (item 369; Assembly's consent 6. 6. 2016) | Not ingested (a bylaw); read for the law's current form: it has the board of nine for two years (čl. 18) and names the seat and activity code as 5/16 wrote them (čl. 10) |

Files:
- the Ministry's scan, `https://ms.bpkg.gov.ba/media/uploads_ms/2014/03/21.-Zakon-o-ZZO-BPK-Sl.novine-BPK-Gorazde-8-97-8-99-i-5-16.pdf`
  (12 JPEG pages, 200 dpi, no text layer; SHA-256 in the recipe): pp. 1–4 the gazette pages 350–353 of 8/97; pp. 5–8 a
  typescript of 8/99 with the Assembly's number 01-02-145/99, marked '8/99' by hand, **not the gazette page**; p. 9 the
  Assembly's conclusion, pp. 10–12 its signed Latin original of 5/16 and the promulgation;
- 5/16 whole, from the Government's archive (`media/images/2011/07/sluzbene-novine-5-16.pdf`, as MH-184), text layer; its
  Cyrillic text and the Latin original agree but for commas and single words ('sljedeće' / 'slijedeće').
- The 1999 file of the archive (`sl-nov-bpk-1999.pdf`) has the first page and the table of contents of 8/99: its date and
  the items and page of the amending law (p. 213; MH-186 had read 215 from the OCR text).

Not found: the gazette page of 8/99 and any other copy of 8/97 or 8/99 (the Assembly's list of laws does not have the law;
the Ministry's list has only this scan). If the page of 8/99 turns up, compare the transcription with it, čl. 1, 5 and 10
first (their typing slips are listed in `meta.json`).

How the current version was found: the text of the archive's issues (downloaded for MH-186; the archive's page lists no
newer issue on 2026-12-22) searched for the law's title in Latin and Cyrillic: later acts cite '8/97 i 8/99' to 2015 and
'8/97, 8/99 i 5/16' from 6/16 on, and no other act amends or repeals it.

Quirks: the site answers a request with the bare agent 'Mozilla/5.0' with 406; the project's agent
(`fetch_act.USER_AGENT`) is served. 8/97 types 'o' for the digit 0 and 'dj' for 'đ'. The scan's punched holes and pencil
marks touch the text only in čl. 6 ('o[…] ugovorima').

## BPK Goražde: civil service law (MH-934)

Found by the web search of MH-863, which named 3/18 only. Recipe: `scripts/corpus/bpk_civil_service.py` (with the issue-reading functions of
`bpk_education.py`); edit list `scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-drzavnoj-sluzbi-u-bosansko-podrinjskom-kantonu-gorazde.json`
(31 edits). Whole issues from the Government's archive (`bpkg.gov.ba`), text layer; SHA-256 in the recipes.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Закон о државној служби у Босанско-подрињском кантону Горажде (Assembly, 31. 1. 2018, Broj 01-02-64/18) | 3/18 (6. 2. 2018, item 114; promulgation item 113) | `media/images/2011/07/novine-3-18.pdf`, pp. 1–31; Serbian edition only | **Ingested** (MH-934) |
| Zakon o izmjenama i dopuni (Assembly, 28. 5. 2020, Broj 01-02-323/20) | 6/20 (3. 6. 2020, item 407) | `media/images/2020/06/novine-6-20.pdf`, pp. 34–35 of the file; Serbian | **Applied** |
| Zakon o izmjenama i dopunama (Assembly, 17. 5. 2024, Broj 01-02-294/24; applied from 1. 1. 2025) | 5/24 (21. 5. 2024, item 534) | `media/images/2024/05/novine-05-24.pdf`, pp. 1–3; Bosnian, Latin | **Applied** |
| Presuda Ustavnog suda FBiH U-14/20 (1. 7. 2021) | 7/21 (12. 7. 2021) | `media/images/2011/07/novine-7-21.pdf`, pp. 1 ff. | **Read**: the disputed provisions are constitutional |
| The Assembly's Latin copy of the text adopted on 31. 1. 2018 | — | `media/images/2011/05/ZAKON-O-DRŽAVNOJ-SLUŽBI-31.-REDOVNA-SJEDNICA.pdf` | Witness for divided words; compared word by word |
| Zakon o preuzimanju Zakona o državnoj službi u FBiH (12/11, 13/12) | 12/11, 13/12 | — | Not ingested: repealed by 3/18 čl. 79 |

Amendment check (2026-12-22): the text of every issue of Službene novine BPK Goražde in the Government's archive from
1/17 to 15/26 (133 issues, all with a text layer) was searched, transliterated to Latin, for every amending law,
correction, authentic interpretation, consolidated text or judgment on the law and for the gazette numbers later acts
cite it with. Found: 6/20 and 5/24, applied here, and the judgment U-14/20 (7/21). Later acts cite it as '3/18' to
9/20, '3/18 i 6/20' from 10/20 on and '3/18, 6/20 i 5/24' from 6/24 to 13/26; one citation '15/24' (12/26) is a
misprint (the archive's 2024 volume ends with 12/24). The work programmes for 2019, 2021 and 2025 (9/19, 2/21, 1/25)
plan amending laws; none was published after 5/24. Not checked: issues after 15/26. Quirk: 6/20 mixes Latin look-alike
letters into its Cyrillic; a plain search for 'ДРЖАВНОЈ' misses its text (the table of contents has it).

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found, and none cited. Searched on 2026-12-23.

- The higher education law čl. 15 names the 'Закон о установама („Службени лист РБиХ“ број: 06/92, 08/93 и 13/94)': the RBiH decree applies here.
- The Assembly's page of laws (`https://bpkg.gov.ba/skupstina/3145/zakoni/`, about 60 laws and bills) names no law on institutions; it is not a complete register, and the gazette's issues were not searched.

## BPK Goražde: pay law of the authorities (MH-986)

The special law the civil service law refers to (MH-934). Recipe: `scripts/corpus/canton_pay.py` (with the issue-reading functions of
`bpk_education.py`); edit list `scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-placama-i-naknadama-u-organima-vlasti-bosansko-podrinjskog-kantona-gorazde.json`
(7 edits). Whole issues from the Government's archive (`bpkg.gov.ba`), text layer, Latin; SHA-256 in the act's `meta.json`.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti BPK Goražde (Assembly, 28. 12. 2021, Broj 01-02-932/21) | 12/21 (31. 12. 2021, item 960; promulgation item 959), pp. 2293–2309 | `media/images/2011/07/novine-12-21_compressed.pdf` | **Ingested** (MH-986) |
| Zakon o izmjenama i dopunama (18. 10. 2023, Broj 01-02-693/23) | 13/23 (28. 10. 2023, item 1067) | `media/images/2023/11/Broj-13.pdf` | **Applied** (čl. 9, 13, 25, 27, 49) |
| Zakon o izmjenama i dopunama (17. 5. 2024, Broj 01-02-295/24; applied from 1. 1. 2025) | 5/24 (21. 5. 2024, item 536) | `media/images/2024/05/novine-05-24.pdf` | **Applied** (čl. 11, 20) |
| Zakon o naknadama plaća poslanika i plaćama funkcionera (9/07 … 5/20) and the pay decrees 11/07 … 5/19 | 9/07 … 5/20 | the archive | Not ingested: their pay provisions ended by čl. 51 |
| Odluka o uvjetima i načinu ostvarivanja prava (2/22, 1/24, 6/24 …) | various | the archive | Not ingested (bylaw) |

Amendment check (2026-12-23): the archive's list of issues is unchanged since 2026-12-22 (to 15/26). The text of the 72 files from 12/21 to
15/26, transliterated, was searched for amending laws, corrections, consolidated texts, interpretations, repeals and judgments: 13/23 and
5/24 only. Not checked: issues after 15/26.

## BPK Goražde: decree on architectural barriers (MH-1216)

Recipe: `scripts/corpus/accessibility_cantons.py`. Searched and read on 2026-12-23.

| Act | Gazette | Status |
|---|---|---|
| Uredba o urbanističko-tehničkim uslovima, prostornim standardima i normativima za otklanjanje i sprečavanje stvaranja arhitektonsko-urbanističkih barijera … (Government, 1. 8. 2001, Broj 03-23-1638/2001) | 14/01 of 1. 9. 2001, items 142 (decree) and 143 (its annex), from p. 150 | **Ingested**, 3 articles and the annex, 138 norms; not treated as in application |
| Zakon o prostornom uređenju 17/00 (basis: čl. 86 st. 2); Zakon o prostornom uređenju and Zakon o građenju 8/04 | 17/00; 8/04, items 394–397 | Not found: the archive has front and contents pages only |

**Where the text is.** The Ministry of Urbanism lists it under 'Zakoni i propisi' (`mu.bpkg.gov.ba/preuzmanja/71/zakoni-i-propisi`):
`mu.bpkg.gov.ba/media/uploads_mu/2012/01/UREDBA-O-URB-TEHN-USLOVIMA-INVALIDITET.pdf` (made from Word in July 2025, 21 pages, text layer, drawings as images).
The gazette was found in the archive's volume for 2001 (`bpkg.gov.ba/ocms/../media/images/2011/07/sl-nov-bpk-2001.pdf`, scan with OCR): p. 27 is the front page of 14/01, p. 28
its contents page. The volumes for 1997 to 2004 hold only such pages, not whole issues.

**Whether it applies.** No, as read here; an inference, as no act says so:

- Its basis, the law 17/00, is gone; the laws 8/04 were repealed by 15/09 čl. 193.
- The law in force (15/09, consolidated in 7/13) says in čl. 86 st. (2) that the conditions for access 'definisani su' by the federal decree 10/04, and in čl. 192 st. (2)
  that federal bylaws so taken over apply as cantonal ones also when replaced. The federal decree 48/09 čl. 67 replaced 10/04.
- Čl. 192 st. (1) keeps the 'postojeći provedbeni propisi' until new ones are made, but beside the federal ones already taken over ('pored već preuzetih').
- The Government says so: programmes of work for 2016 (2/16) and 2017 (5/17), 'Federalnom uredbom definisani su prostorni standardi'; a planning
  decision of 2022 (4/22, čl. 13) applies 48/09 and 99/14, though under a title close to this decree's.
- Against: the Ministry still lists the decree, and čl. 86 st. (1) names buildings, not streets and stops, which the decree also covers.

**Amendment check.** The text layers of all 331 files in the archive (1997 to 15/26) were searched for 'barijer' and the Cyrillic form, also divided at a line end. No act amends, repeals or
applies the decree. Not covered: the 1997–2004 volumes hold only some pages, with poor OCR, and the text
layer of 2, 3, 5, 6, 7 and 13/05 and 10/06 is unreadable (no usable character codes). An act in any of these could be missed.

## Bosansko-podrinjski kanton: local self-government law (MH-1360, MH-1379)
Zakon o lokalnoj samoupravi, Službene novine BPK 8/97 (pp. 336–341), amended by 17/00. **Gap** (2026-12-24, MH-1379): no official text online. The yearly files on bpkg.gov.ba (`/media/images/2011/07/sl-nov-bpk-1997.pdf`, `sl-nov-bpk-2000.pdf`) were read page by page:

- 1997 (8 pages) is only the year's chronological register; its p. 2 lists '27. ZAKON o lokalnoj samoupravi', issue 8, p. 336 (the next law begins on p. 342). No page of 8/97 itself is in it.
- 2000 (28 pages) holds the front and contents pages of issues 1/00 to 14/00 (the last is 'Broj 14 - strana 211' of August 2000); nothing of 17/00.
- `novine-10-10-97-2003.pdf` in the archive's list is a part of issue 10/10 (Cyrillic, text layer), not a volume of 1997 to 2003.
- `/media/images/2014/02/zakon-o-lokalnoj-samoupravi.pdf` is the notice of a public debate of February 2014 with the draft of a new law, which was not adopted: not a source for the law in force.

A search of the site and the web found no other copy. Needed: pp. 336–341 of 8/97 and the amending law in 17/00, from the Assembly or the gazette's publisher. The text of the issues 1997 to 2026 (495 files, MH-1360) shows no other amendment, repeal or new law: programmes
of 2008 to 2017 plan a new law or a repeal, and an act of 2012 still cites '8/97 i 17/00'. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

## BPK Goražde: weapons and public order laws (MH-1647)

Recipe: `scripts/corpus/cantonal_weapons_order.py` (sources and readers: `cantonal_weapons_order_ks_bpk.py`, with the SHA-256 of each file). Files: the canton's gazette archive on bpkg.gov.ba, whole issues with a text layer.

| Act | Gazette | Status |
|---|---|---|
| Zakon o nabavljanju, držanju i nošenju oružja i municije | 10/17 (18. 10. 2017, item 769, Cyrillic), 13/19 (item 609), 11/21 (item 871, Cyrillic), 16/23 (item 1312, Croatian) | **Ingested**, the three amending laws applied; 645 norms (MH-1671); ended 9/13, 8/15, 8/16. A draft of a new law (June 2026) is not published to 15/26 |
| Zakon o prekršajima protiv javnog reda i mira | 11/14 (1. 8. 2014, item 471, Cyrillic) | **Ingested**; ended the Zakon o javnom redu i miru 10/00, 8/08, 9/08 (ispravka), so those are not the law in force |

This section replaces what the 'Not ingested' row of the internal affairs record above says of weapons.

Amendment check (2026-12-25): the text of the issues to 15/26. The work programmes of 2020 to 2023 plan an amendment of 11/14: not found published. Not searched: 4/16, 7/16 (mostly scans). The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1647-weapons-public-order-ks-bpk.md`. Norms: the weapons law (MH-1671); the public order law is MH-1672.
