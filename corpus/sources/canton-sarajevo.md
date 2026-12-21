# Sources: Kanton Sarajevo

Records of the sources of particular acts of Kanton Sarajevo (`canton-sarajevo`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it. (The spatial planning law, MH-226, was ingested before these records existed; its sources are in its `meta.json` and `scripts/corpus/ks_spatial.py`.)

## KS: education (MH-220)

One section for the canton's sweeps of roadmap phase 5, as `corpus/SOURCES.md` has room for few index rows (as for HNK, ŽZH and ZDK): later sweeps add a subsection and their issue to this heading and its index row.

### Kanton Sarajevo: education laws (MH-220)

Roadmap phase 5, Kanton Sarajevo, education. Recipe: `scripts/corpus/ks_education.py`; edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo | Službene novine Kantona Sarajevo 27/24 of 11. 7. 2024 (Assembly, 9. 7. 2024, Broj 01-02-32271/24) | **Ingested**, as published (no amending act); 141 articles, 1 097 norms |
| Zakon o visokom obrazovanju | 36/22 of 8. 9. 2022 (Assembly, 30. 8. 2022, Broj 01-02-33095/22), Zakon o izmjenama i dopuni 28/25 of 17. 7. 2025 (Broj 01-02-39639/25) | **Ingested**, 28/25 applied (4 edits: čl. 31 replaced, čl. 172a inserted, čl. 175 st. (5) and (11) replaced); 181 articles, 1 276 norms |
| Zakon o osnovnom odgoju i obrazovanju (23/17, 33/17, 30/19, 34/20, 33/21), Zakon o srednjem obrazovanju (23/17, 30/19, 33/21) | act lists | Repealed by 27/24 čl. 140 from the start of its application (school year 2024/2025); not ingested |
| Zakon o visokom obrazovanju (33/17, 35/20, 40/20, 39/21; authentic interpretation 26/19) | act lists | Repealed by 36/22 čl. 179; not ingested |
| Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (26/08, 21/09, 33/21, 31/22), Zakon o obrazovanju odraslih (40/15, 40/20), Zakon o udžbenicima u Kantonu Sarajevo (31/19, 34/20, 33/21), Zakon o naučnoistraživačkoj djelatnosti (26/16, on mon.ks.gov.ba), Zakon o studentskom organizovanju (2010) | gazette pages on mo.ks.gov.ba / mon.ks.gov.ba | Not ingested: outside "primary, secondary and higher education"; filed as MH-808 |

**Where the texts are.** The Assembly's register (`skupstina.ks.gov.ba/propisi`) lists only its own acts. The sector's
laws are posted by the two ministries as gazette pages with a text layer:

- the **Ministry for Upbringing and Education** (Ministarstvo za odgoj i obrazovanje, `https://mo.ks.gov.ba`; its
  `/propisi` and `/preuzimanja/propisi` answer 404): list 'Propisi ministarstvo', `/propisi-ministarstvo?page=0` … `12`
  (Drupal; each row a title, a gazette number and a link `/sites/mo.ks.gov.ba/files/<YYYY-MM>/<file>.pdf`): the school law
  27/24 (`2024-07/Zakon o osnovnom i srednjem obrazovanju.pdf`, 35 pages: the issue's pages from its masthead, 'Godina
  XXIX - Broj 27, Četvrtak, 11. 7. 2024. godine', SHA-256 `9c499ae6dc0cae9332738479ab3d0d67937deedde468af25f72c3b9795492e01`),
  the preschool, adult education and textbook laws with their amendments, the pedagogical standards, collective
  agreements and their authentic interpretations, rulebooks;
- the **Ministry for Science, Higher Education and Youth** (Ministarstvo za nauku, visoko obrazovanje i mlade,
  `https://mon.ks.gov.ba/propisi?page=0` … `3`): the higher education law 36/22 (`/sites/mon.ks.gov.ba/files/2024-01/Zakon o
  visokom obrazovanju 2022..pdf`, 40 pages from the masthead of 36/22, 'Godina XXVII - Broj 36, Četvrtak, 8. 9. 2022.
  godine', SHA-256 `e866dceac5c4912a66f89841660e375cf61cf8c6ddf49bc6d30e952bcf700678`), the state framework laws, the
  higher education rulebooks of 2023–2025 and the collective agreement; **not** the amending law 28/25.
- **28/25**: the gazette pages 1–2 of Službene novine Kantona Sarajevo 28/25 ('Godina XXX - Broj 28, Četvrtak, 17. 7. 2025.
  godine': the amending law and the start of the Zakon o izmjenama i dopunama Zakona o sudskim taksama), posted by the
  University of Sarajevo (`https://unsa.ba/sites/default/files/dodatak/2025-07/ZVO 28-25.pdf`, SHA-256
  `4a6bdcd1442c44b1543dfd77c3c868febc571611ab488467bfa70140a97023a2`), found by a web search for the title; a public
  institution the law governs, not the legislator, but the file is the gazette's own page. Its faculties also post 36/22
  (`af.unsa.ba`, `alu.unsa.ba`, `ff.unsa.ba`; not used). The Assembly posted the Government's proposal for the shortened
  procedure (`skupstina.ks.gov.ba/sites/default/files/2025-07/zakon-visoko-obrazovanje-skraceni-postupak.pdf`; not used).

**How the current versions were found.** The act lists of every issue of Službene novine Kantona Sarajevo 2017–2026
(`gazette_toc.py --gazette ks --from 2017 --to 2026`, matches 'OSNOVNOM ODGOJU', 'OSNOVNOJ I SREDNJOJ', 'SREDNJEM
OBRAZOVANJU', 'VISOKOM OBRAZOVANJU', 'OSNOVNOM I SREDNJEM', 'ODGOJU I OBRAZOVANJU'; 522 issues; 20, 28 and 40/17, 28 and
43/18, 8/19 and 3/21 list no act and their PDFs were not conclusive) show the old primary and secondary laws 23/17 with
their amending laws to 33/21, the new joint law 27/24 and nothing after it; the old higher education law 33/17 with its
amending laws, the new law 36/22 and its one amending law 28/25. The act lists of Službene novine Federacije BiH
2022–2026 (511 issues; 4 and 5/22 not conclusive) list no act naming either law.

Quirks:

- **Wrong code points (27/24).** The fonts of 27/24 draw č, Č, ž, Ž, đ as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' (1 917, 191, 691, 36 and 348
  times in the file; capital Đ once as itself), as some USK and ZDK issues do; corrected before lines are joined. 36/22
  and 28/25 have proper Unicode.
- **Running headers.** 'S L U Ž B E N E N O V I N E' and 'Broj N - Strana M KANTONA SARAJEVO <day>' over each page;
  `pdf_text.drop_running` drops them in the long files; in the two-page file of 28/25 the recipe drops them by pattern.
- **Word division.** The gazette divides words at line ends ('podra-' / 'zumijeva') and breaks compounds after their
  hyphen ('odgojno-' / 'obrazovnog'); decided as in `zdk_education.resolve_hyphens` (lists in the recipe).
- **Citations broken at a line end** ('u stavu (5) tač.' / 'a) i b) ovog člana'; 27/24 čl. 47, 83, 105, 135, 36/22 čl. 111,
  134): the second line looks like a list item or a paragraph; rejoined by the recipe.
- **Four-letter items (36/22 čl. 3)**: the definitions run 'a)' … 'z)', 'aa)' … 'zz)', 'aaa)' … 'zzz)', 'aaaa)' … 'cccc)';
  the reader's item pattern was widened to four letters so that each stays a line of its own, as printed.
- 27/24 has one law for primary and secondary schools; its čl. 141 separates entry into force (the eighth day after
  publication) from application (the start of the school year 2024/2025).
