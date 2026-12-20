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

## Bosansko-podrinjski kanton Goražde: spatial planning and construction (MH-190)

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
