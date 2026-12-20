# Sources: Zeničko-dobojski kanton

Records of the sources of particular acts of Zeničko-dobojski kanton (`canton-zenicko-dobojski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## Zeničko-dobojski kanton: education laws (MH-175)

Roadmap phase 5, Zeničko-dobojski kanton, education. Recipe: `scripts/corpus/zdk_education.py`; edit list
`scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-visokom-obrazovanju.json`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnoj školi | Službene novine ZDK 3/18 (item 30) | **Ingested**, as adopted (no amending act) |
| Zakon o srednjoj školi | 9/17 (item 268) | **Ingested**, as adopted (no amending act) |
| Zakon o visokom obrazovanju | 12/22 (item 316), 15/24 – autentično tumačenje (item 667), 5/25 (item 202), 12/26 (item 471), 19/26 (item 765) | **Ingested**, the three amending laws applied (53 edits) |
| Zakon o predškolskom odgoju i obrazovanju (7/10, 8/12), Zakon o obrazovanju odraslih (amended 13/18), Zakon o naučnoistraživačkoj djelatnosti (11/17), Zakon o Javnoj ustanovi Univerzitet u Zenici (6/05 … 6/16, 9/17) | seen in the registers, not read | Not ingested: outside "primary, secondary and higher education"; filed as a follow-up |

Files: the Bosnian edition of each whole issue, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`
(listing: `https://zdk.ba/preuzimanja/sluzbene-novine`, one link per issue and edition, 1996–2026, named
`slzdk-NN-YYYY-bs` / `-hr`, also `slzdk-hronoloski-registar-YYYY-bs`): 9/17 fileId 7435, 3/18 7453, 12/22 7651, 15/24 7755,
5/25 7787, 12/26 7856, 19/26 7872 (91 MB, many scanned pages). 13/26 is named `slzdk-13-2026-bs-1`. The server sends no
Content-Length; a plain HTTPS request with a browser-like user agent works.

How the current versions were found: the yearly chronological registers ('Hronološki registar', a PDF per year on the
same listing) for 2007–2025 were read as text (those of 2004, 2005, 2013 and 2014 have no text layer; 2006 is not posted)
and searched for every act whose title names primary, secondary or higher education, also with the words run together
(the registers print titles in narrow columns, 'ZAKON O SREDNJOJ' / 'ŠKOLI 9 1303'); the text of every issue of 2026
(1/26–29/26) was searched for the laws' titles, and the text of every issue of 2017–2025 (195 issues) for amending laws,
authentic interpretations and judgments naming them (found: only the acts applied here, amendments of the replaced laws,
and work-programme items in 4/19, 10/19, 4/20 and 4/25). The registers 2017–2025 list the new primary law (3/18, which repeals
'5/04, 20/07, 9/11 i 4/14'), the secondary law (9/17) and the higher education law (12/22, which repeals '6/09, 9/13,
13/13, 4/15, 5/18, 04/19, 19/20 i 15/21'), the interpretation 15/24 and the amending law 5/25; 12/26 and 19/26 are in the
2026 issues. The bylaws of 2026 cite the primary law as 'broj: 3/18', the secondary as 'broj: 9/17' and the higher
education law as '12/22, 15/24 - Autentično tumačenje, 5/25, 12/26 i 19/26' (15/26, 20/26, 22/26).

Quirks:

- **Paragraph numbers as pictures (12/22).** The issue prints the paragraph numbers of the higher education law, '(1)' to
  '(9)', as small images (a Word picture bullet: 96 distinct 31 × 26 pixel images with soft masks, drawn 415 times), and a
  space in ArialMT after each; the text layer has no number. `zdk_education.PictureReader` replaces each image by a marker
  where the page draws it; the markers are numbered in each article in order; every distinct image got one number, and a
  sheet of the images grouped by number showed each prints it (`zdk_education.PICTURES`, by SHA-256 of pixels and mask).
  Some paragraphs carry no picture (čl. 57 ¶3, čl. 138): kept as paragraphs of their own. The amending laws print their
  numbers as text.
- **Word division.** The gazette divides words at line ends ('kompe-' / 'tencija') and also breaks compounds after their
  hyphen ('Zeničko-' / 'dobojskog'). The recipe keeps a line-end hyphen where the act prints the compound with its hyphen
  inside a line, drops it where it prints the joined word, and decides the rest from lists read on the page.
- **Wrong code points (3/18).** Some fonts draw č, Č, ž, Ž, đ as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' (as the USK issues before 2023).
- **Line by line text layer (9/17).** Every printed line is a line of its own in the text layer; paragraphs are rejoined by
  the USK rules, with lists lettered 'ab)', 'a.' and lines starting with a number continuing a citation handled in the
  recipe. 9/17 also draws each page's number once more on a line of its own low on the page (dropped).
- The registers and the 2026 bylaws also show other education laws of the canton (preschool 7/10 with 8/12; adult
  education with an amending law 13/18; Zakon o naučnoistraživačkoj djelatnosti 11/17; the University of Zenica law,
  amended 9/17): not ingested here.
