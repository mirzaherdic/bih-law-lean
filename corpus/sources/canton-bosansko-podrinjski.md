# Sources: Bosansko-podrinjski kanton Goražde

Records of the sources of particular acts of Bosansko-podrinjski kanton Goražde (`canton-bosansko-podrinjski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## Bosansko-podrinjski kanton Goražde: health care laws (MH-186)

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
| Zakon o Kantonalnom zavodu zdravstvenog osiguranja (Bosansko-podrinjskog kantona) Goražde | 8/97 (the 1997 register: 'ZAKON o Kantonalnom zavodu za osiguranje'), Zakon o izmjenama i dopunama 8/99 (the 1999 file's table of contents, items 248–249, p. 215), Zakon o izmjenama i dopunama 5/16 (item 274, p. 903; Assembly, 13th session, 25. 4. 2016; the issue prints it once, in Cyrillic; only its heading and promulgation were read) | Not ingested: health insurance, not health care (as MH-168 and MH-177 left the TK and ZDK insurance institutes' laws); filed as a follow-up. 8/97 and 8/99 are not in the archive; the Ministry posts the law with both amendments as a 12-page scan without a text layer (`https://ms.bpkg.gov.ba/media/uploads_ms/2014/03/21.-Zakon-o-ZZO-BPK-Sl.novine-BPK-Gorazde-8-97-8-99-i-5-16.pdf`, 'HP Scan') |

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

## Bosansko-podrinjski kanton Goražde: education laws (MH-184)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, education. Recipe: `scripts/corpus/bpk_education.py`; edit lists
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-osnovnom-odgoju-i-obrazovanju.json` (15 edits) and
`…-zakon-o-srednjem-obrazovanju-i-odgoju.json` (55 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Закон о основном одгоју и образовању (Zakon o osnovnom odgoju i obrazovanju) | Službene novine BPK Goražde 5/16 (item 270, Serbian and Bosnian editions; Assembly, 25. 4. 2016, Број: 01-02-317/16), 6/16 (correction of the Bosnian edition only), 9/20 (item 562, Serbian), 8/23 (item 587, Serbian), 6/25 (item 494, Croatian) | **Ingested**, the Serbian edition, the three amending laws applied; 115 articles (čl. 26a, 68a inserted); 655 norms |
| Закон о средњем образовању и одгоју (Zakon o srednjem obrazovanju i odgoju) | 10/11 (item 431, Serbian only; Assembly, 1. 7. 2011, Број: 01-02-522/11), 5/16 (item 272, Serbian and Bosnian), 9/20 (item 564, Serbian), 4/24 (item 424, Serbian), 6/25 (item 496, Croatian) | **Ingested**, the four amending laws applied; 187 articles (čl. 41a, 108a, 117a, 129a inserted; čl. 70–75 deleted by 5/16); 927 norms |
| Закон о високом образовању (Zakon o visokom obrazovanju) | 3/26 (item 167, Serbian only; Assembly, Број: 01-02-98/26) | **Ingested**, as published; 161 articles; 1 047 norms |
| Zakon o visokom obrazovanju (2/10, Croatian; 12/14; 10/17, Serbian) | read in the issues | Not ingested: repealed by 3/26 čl. 159 |
| Zakon o predškolskom odgoju i obrazovanju (15/09, 7/14), Zakon o obrazovanju odraslih (5/15), the Government's pedagogical standards for preschool, primary, secondary and higher education | the Ministry's list 'Zakoni i propisi'; cited in the issues | Not ingested: outside "primary, secondary and higher education" (the standards are bylaws); filed as a follow-up (MH-759) |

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
