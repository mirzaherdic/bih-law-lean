# Sources: Kanton Sarajevo

Records of the sources of particular acts of Kanton Sarajevo (`canton-sarajevo`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it. (The spatial planning law, MH-226, was ingested before these records existed; its sources are in its `meta.json` and `scripts/corpus/ks_spatial.py`.)

## KS: education, health (MH-220, MH-222)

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

### Kanton Sarajevo: health care laws (MH-222)

Roadmap phase 5, Kanton Sarajevo, health. **No act ingested: the canton has no law on health care or health
institutions in force.** Health care there is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10, 75/13 and
the others the cantonal Ministry of Health lists) and by decisions of the Assembly, the Government, the Ministry and the
insurance institute (Zavod zdravstvenog osiguranja Kantona Sarajevo). The one cantonal health bill, the Zakon o uvjetima
koje treba ispunjavati Kantonalna bolnica, was never adopted (below). The issue was closed as Canceled. Searched on
2026-12-21.

How it was searched:

- The **act lists of Službene novine Kantona Sarajevo**, 1996 to 50/26 (17. 12. 2026), on sluzbenilist.ba
  (`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match '^ZAKON'`): 1 308 issues read, 535
  laws listed (524 of them issued by the Assembly). None is a law on health care, health institutions, hospitals,
  pharmacies, public health, infectious diseases, medicines, patients or health insurance. A filter on the titles for
  'zdrav', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'klini', 'ovisn', 'institut',
  'zavod', 'sanitar', 'higijen', 'epidem', 'osiguranj', 'biomedic', 'krv', 'transplant', 'psih', 'drog', 'duhan',
  'pušenj' and 'alkohol' matches none of the 535. A second pass over all acts with 'zdravstven… zaštit…' in the title
  (350 entries) shows how the sector is governed: the Assembly's decisions founding or taking over the founder's rights of the
  public health institutions (e.g. the Zavod za zdravstvenu zaštitu žena i materinstva, 14/00; the Zavod za zdravstvenu
  zaštitu zaposlenika MUP-a, 27/06 and 7/12), consents to their statutes, programmes and financial plans, and the
  decisions on co-payments (11/00 and its amendments); no law. No decree with force of law ('sa zakonskom snagom') is
  listed. Unchecked (no act listed and no free PDF edition): 2014 issues 26–53, 2015 issues 5, 27, 36–43, 45, 46, 49,
  and one to three issues in 2000, 2001, 2003, 2005–2010, 2013, 2016–2019 and 2021 (64 in all; the tool's last line
  names them). A law of those issues still in force would be cited by the acts below, and none is.
- The **Assembly's bill** Zakon o uvjetima koje treba ispunjavati Kantonalna bolnica (under čl. 100 st. (1) of the FBiH
  Zakon o zdravstvenoj zaštiti, which leaves the conditions of a cantonal hospital to a cantonal law): the Assembly set
  the draft on 17. 5. 2022 (52nd working session, as the bill's explanatory statement says); the Government set the
  proposal on 1. 12. 2022 (Broj: 02-04-48024-2/22, `https://ks105.ks.gov.ba/sites/default/files/2024-08/zakon_kantonalna_bolnica.pdf`)
  and again on 7. 11. 2024 (Broj: 02-04-49744-2/24, revoking the first;
  `https://skupstina.ks.gov.ba/sites/default/files/2024-11/komplet-prijedlog-zakona-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica.pdf`).
  The Assembly's health commission reported on it on 23. 1. 2023 (`…/2024-08/izvjestaj_komisija_zdravstvo_10.pdf`) and its
  legislative commission on 13. 6. 2025 (`https://skupstina.ks.gov.ba/sites/default/files/2025-06/izvjestaj-zpk_0.pdf`).
  At the 23rd working session of 16. 6. 2025 'Ministar zdravstva, Enis Hasanović je povukao ovu tačku s dnevnog reda iz
  tehničkih razloga' (minutes, `https://skupstina.ks.gov.ba/sites/default/files/2025-12/zapisnik-sa-23-radne-sjednice-sks-16.06.2025.pdf`);
  the act lists to 50/26 show no such law (the concessions and mining laws of the same agenda are in 24/25 and 25/25).
  The bill's legal basis and explanatory statement cite only the Constitution of the canton and FBiH acts: had a
  cantonal health law existed, it would be named there. The Assembly's site search ('Kantonalna bolnica', 'bolnica')
  finds only these two proposal pages, reports and questions.
- The **Ministry of Health** (Ministarstvo zdravstva Kantona Sarajevo, `https://mz.ks.gov.ba`, page 'Propisi
  ministarstva', `/propisi/propisi-ministarstva?page=0` to `?page=12`; the SOURCES.md row's `/propisi` answers 404):
  every law it lists is an FBiH or state law (Zakon o zdravstvenoj zaštiti 46/10, 75/13; Zakon o pravima, obavezama i
  odgovornostima pacijenata; Zakon o apotekarskoj djelatnosti 40/10; Zakon o liječništvu; Zakon o sestrinstvu i
  primaljstvu; Zakon o krvi i krvnim sastojcima; Zakon o transplantaciji organa i tkiva …) except general cantonal laws
  (Zakon o državnoj službi u KS 31/16, Zakon o Vladi KS 36/14, Zakon o organizaciji i djelokrugu organa uprave KS, Zakon o
  arhivskoj djelatnosti 50/16, Zakon o plaćama i naknadama članova organa upravljanja … 10/16, Zakon o primjeni Zakona o
  državnoj službi 8/11). The rest are the Ministry's rulebooks, the Assembly's decisions on the institutions, statutes,
  lists of medicines and collective agreements.
- The **Strategija razvoja zdravstva Kantona Sarajevo 2025–2030** (the Ministry's file
  `/sites/mz.ks.gov.ba/files/2026-01/Strategija%20KS%20final_2025.pdf`): its chapter '3. Zakonski okvir' and the list
  of acts at its end name only FBiH laws (Zakon o zdravstvenoj zaštiti, Zakon o zdravstvenom osiguranju, Zakon o
  evidencijama u oblasti zdravstva, Zakon o liječništvu, Zakon o pravima, obavezama i odgovornostima pacijenata, Zakon o
  sestrinstvu i primaljstvu, Zakon o sistemu poboljšanja kvalitete, sigurnosti i o akreditaciji u zdravstvu, Zakon o
  zdravstvenoj zaštiti stanovništva od zaraznih bolesti).
- The **Ministry of Justice and Administration**'s list of the canton's laws (`https://mpu.ks.gov.ba/propisi`, 33 rows):
  no health law. Web searches for the canton's health laws found only the bill above and the Assembly's decisions on
  the institutions.

Not searchable: the 64 issues whose act lists are empty on sluzbenilist.ba (above); the texts of the gazette need a
subscription and were not read.
