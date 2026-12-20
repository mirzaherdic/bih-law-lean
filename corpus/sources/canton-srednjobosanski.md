# Sources: Srednjobosanski kanton

Records of the sources of particular acts of Srednjobosanski kanton / Kanton Središnja Bosna (`canton-srednjobosanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## Srednjobosanski kanton: education laws (MH-193)

Roadmap phase 5, Srednjobosanski kanton, education. Recipe: `scripts/corpus/sbk_education.py`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o visokom obrazovanju | Službene novine Srednjobosanskog kantona 4/13 (item 105; Assembly, XXI session, 29. 1. 2013, Broj: 01-02-27/13; promulgated by the Ukaz of 30. 1. 2013, item 104) | **Ingested**, as published (no amending act to 13/26), the Bosnian edition; 163 articles; 791 norms |
| Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu) | 11/01, 17/04 | Not ingested: scans only (no text layer); filed as MH-765 |
| Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu) | 11/01, 17/04 and a 2012 amendment cited as '15/12', '5/12' or '15/02' | Not ingested: scans only, the 2012 amendment not found; filed as MH-766 |
| Zakon o predškolskom odgoju i obrazovanju, Zakon o obrazovanju odraslih osoba, Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava, Zakon o priznavanju inostranih obrazovnih isprava (8/26) | seen in the registers and on the Ministry's site, not read | Not ingested: outside "primary, secondary and higher education"; filed as MH-767 |

Files: the whole issue 4/13 on the Government's site, linked from 'Dokumenti' (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`):
`https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2013/Slubene%20novine%20SBK%20br.4%20-%202013.pdf` (951 158 bytes,
SHA-256 `cd51f8c379ce5b0461e074abc6aca83880448aa96e059991e61e09ebefa10e2d`, checked by the recipe). The page links the
issues of 2013 (only 1, 2, 4 and 5), 2014–2023 (one file per issue, some years also a separate 'OGLASI' file and a
chronological register), and a selection of 2024–2026 files under `/media/documents/`, `/images/NOVINE/` and `/files/`,
named loosely ('NOVINE 8-26.pdf', 'Binder1 sluzbene novine 13-26.pdf', 'SN - br. 12.pdf'); issues before 2013 are not
posted. A browser-like user agent works; large files (24 MB) need a long timeout.

How the current versions were found:

- The legal bases of the Ministry's bylaws: the Pravilnik o registru visokoškolskih ustanova i studijskih programa
  (Službene novine KSB 5/26, posted by the Ministry) cites 'Zakona o osnovnom školstvu (… 11/01; … 17/04)', 'Zakona o
  srednjem školstvu (… 11/01; … 17/04 i 5/12)' and 'Zakona o visokom obrazovanju (… 4/13)'.
- The yearly chronological registers posted on the site (2016, 2020, 2021, 2022, 2023, 2024 and 2025, with a text layer;
  the 2025 one is the file 'hronol dn.pdf') list no act amending or interpreting any of the three laws; they list
  amendments of the preschool law and of the adult education law.
- The text of every issue of 2013–2019 and 2026 posted (104 files, read with `pdf_text.py`; 2/17 parts II and III have no
  text layer) was searched for the three laws' titles in Bosnian and Croatian ('osnovnoj školi', 'osnovnom školstvu',
  'srednjoj školi', 'srednjem školstvu', 'visokom obrazovanju'): every citation of the higher education law gives '4/13'
  alone (2014–2026, the latest 5/26, 6/26, 7/26, 8/26). The Government's work programmes plan amending laws: for the
  primary school law (8/14, 10/15, 2/16, 2/17, 2/18, 5/19, 4/26), the secondary school law (2/18, 5/19) and the higher
  education law (2/17, 2/18, 5/19); none appears in the issues and registers read. The primary school law is cited
  as '11/01, 17/04' (once '10/01, 17/04', 10/15); the secondary school law as '11/01, 17/04, 15/12' in most acts, '11/01,
  17/04, 5/12' (4/17, 8/18) and '11/01, 17/04, 15/02' (10/17, 11/17).
- The Ministry of Education's site (`https://mozks-ksb.ba/dokumenti/osnovno-obrazovanje/`, `/srednje-obrazovanje/`,
  `/visoko-obrazovanje/`, `/pravni-dokumenti/`) posts the three laws and the 2004 amendments: the primary and secondary
  laws and their amendments as scans with no text layer (`wp-content/uploads/2019/11/Zakon-o-osnovnom-skolstvu.pdf`, 17
  pages; `…/Zakon-o-srednjoj-skoli.pdf`, 22 pages; `…/Zakon-o-izmjenama-i-dopunama-zakona-o-osnovnom-skolstvu.pdf` and
  `…/Zakon-o-izmjenama-i-dopunama-zakona-o-srednjem-skolstvu.pdf`, 6 pages each), the higher education law as a Word-made
  PDF of the Croatian text (`…/Zakon-o-visokom-obrazovanju.pdf`, 57 pages, 'Članak', 'Sabor Kantona'; not a gazette page,
  not used). The links on the Government's page to the Ministry's old site (`www.mozks-ksb.ba/Dokumenti/OpciDokumenti/…`)
  answer 404. No copy of the 2012 amendment of the secondary law was found. The runner has no OCR, and transcribing about
  55 scanned pages by hand did not fit this session (follow-ups MH-765, MH-766).
- The Assembly's site (`https://skupstina.sabor.sbk-ksb.gov.ba/`) shows news and session material, no register of laws.

Quirks:

- **No masthead.** The file of 4/13 is a Word-made PDF of one column (Times New Roman with ToUnicode maps) with no
  masthead, running header or page number: it starts with the Ukaz (item 104) and ends with the table of contents. The
  issue's date is not printed, so `meta.json` has no `published` record; the issue holds acts of the Government of 7. 2.
  2013, so it appeared on or after that day.
- **Language edition.** The file holds the Bosnian edition only ('Član', 'Skupština Srednjobosanskog kantona'), as the
  2014 files are named ('bosanski_jezik_sluzbene_novine_N_2014.pdf'); from 2017 most files hold the acts in Bosnian and
  Croatian one after another (also Serbian in some issues).
- **Two-line article title.** The title of čl. 62 is printed over two centred lines and is read as the start of the
  paragraph after it; the recipe splits it off (`headings`).
- **Hyphens.** The issue divides no word at a line end; its two line-end hyphens join compounds
  ('materijalno-' / 'tehničkih', 'ISSN-' / 'u'), kept. Sentences the issue prints on a line of their own inside a numbered
  paragraph (čl. 18, 117, 131, 132, 158) stay in that paragraph.
