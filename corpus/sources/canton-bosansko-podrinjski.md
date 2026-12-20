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
