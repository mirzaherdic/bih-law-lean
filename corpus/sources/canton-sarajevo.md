# Sources: Kanton Sarajevo

Records of the sources of particular acts of Kanton Sarajevo (`canton-sarajevo`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. (The spatial planning law, MH-226, was ingested before these records existed; its sources are in its `meta.json` and `scripts/corpus/ks_spatial.py`.)

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found, and none cited. Searched on 2026-12-23.

- The higher education law čl. 178 names the 'Zakon o ustanovama ("Službeni list RBiH", br.: 6/92, 8/93 i 13/94)', and so does the decision founding the JU Memorijalni centar
  (`https://ks105.ks.gov.ba/sites/default/files/2024-08/odluka_osnivanje_ju_memorijalni_centar.pdf`): the RBiH decree applies here. The act lists were not searched for a cantonal law.

## KS: education, health, interior (MH-220, MH-222, MH-224, MH-808, MH-822, MH-874, MH-881, MH-1028, MH-1053, MH-1211, MH-1288)

One section for the canton's sweeps of roadmap phase 5, as `corpus/SOURCES.md`, which held the index until MH-768, had room for few index rows (as for HNK, ŽZH and ZDK): later sweeps add a subsection and their issue to this heading and its index row.

### Kanton Sarajevo: education laws (MH-220)

Roadmap phase 5, Kanton Sarajevo, education. Recipe: `scripts/corpus/ks_education.py`; edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo | Službene novine Kantona Sarajevo 27/24 of 11. 7. 2024 (Assembly, 9. 7. 2024, Broj 01-02-32271/24) | **Ingested**, as published (no amending act); 141 articles, 1 097 norms |
| Zakon o visokom obrazovanju | 36/22 of 8. 9. 2022 (Assembly, 30. 8. 2022, Broj 01-02-33095/22), Zakon o izmjenama i dopuni 28/25 of 17. 7. 2025 (Broj 01-02-39639/25) | **Ingested**, 28/25 applied (4 edits: čl. 31 replaced, čl. 172a inserted, čl. 175 st. (5) and (11) replaced); 181 articles, 1 276 norms |
| Zakon o osnovnom odgoju i obrazovanju (23/17, 33/17, 30/19, 34/20, 33/21), Zakon o srednjem obrazovanju (23/17, 30/19, 33/21) | act lists | Repealed by 27/24 čl. 140 from the start of its application (school year 2024/2025); not ingested |
| Zakon o visokom obrazovanju (33/17, 35/20, 40/20, 39/21; authentic interpretation 26/19) | act lists | Repealed by 36/22 čl. 179; not ingested |
| Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (26/08, 21/09, 33/21, 31/22), Zakon o obrazovanju odraslih (40/15, 40/20), Zakon o udžbenicima u Kantonu Sarajevo (31/19, 34/20, 33/21), Zakon o naučnoistraživačkoj djelatnosti (26/16, on mon.ks.gov.ba), Zakon o studentskom organizovanju (2010) | gazette pages on mo.ks.gov.ba / mon.ks.gov.ba | Outside "primary, secondary and higher education", filed as MH-808: the preschool and adult education laws are ingested there, the other three in MH-874 (both below) |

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

### Kanton Sarajevo: preschool and adult education laws (MH-808)

Recipe: `scripts/corpus/ks_education_other.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-zakon-o-{predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo,obrazovanju-odraslih}.json`. Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo | 26/08 (24. 7. 2008), 21/09, 33/21, 31/22 | **Ingested**, amendments applied (32 edits; čl. 53a–53h inserted); 80 articles, 374 norms |
| Zakon o obrazovanju odraslih | 40/15 (15. 10. 2015), 40/20 | **Ingested**, 40/20 applied (46 edits); 69 articles, 440 norms |
| Zakon o udžbenicima u Kantonu Sarajevo (31/19, 34/20, 33/21), Zakon o naučnoistraživačkoj djelatnosti (26/16), Zakon o studentskom organizovanju na području Kantona Sarajevo (11/10) | gazette pages on mo.ks.gov.ba / mon.ks.gov.ba | Ingested in MH-874 (next subsection) |

- **Where.** The Ministry for Upbringing and Education's list `https://mo.ks.gov.ba/propisi-ministarstvo?page=12`; the file
  URLs and SHA-256 are in each `meta.json`.
- **Type 3 fonts.** The files are PDFCreator output whose fonts have no Unicode map (`pdf_text.py` gives '/' for every
  letter). `scripts/corpus/type3_text.py` identifies each glyph by its drawing through the table
  `scripts/corpus/outline_glyphs/ks-sluzbene-novine-type3.json`, which covers nine files, the three textbook ones included.
- **Letters apart (21/09).** The page prints spaces inside words ('s a ovim'); repaired by the recipe's `GAPPED` list.
- **31/22** draws every run with č, ć, đ, š or ž as outlines: transcribed (`scripts/corpus/transcribed/`), and the 417 words
  its text layer gives are found in the transcription in order. The other words rest on the reading of the renderings.
- **Amendment check.** Act lists of Službene novine KS 2008–50/26 (`gazette_toc.py --gazette ks`): no other act. Issues that
  could not be checked are named in each `meta.json`, among them 26–53/14 and 36–43/15.

### Kanton Sarajevo: textbook, scientific research and student organisation laws (MH-874)

Recipe: `scripts/corpus/ks_education_other.py --only SLUG` (as MH-808); edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-udzbenicima-u-kantonu-sarajevo.json`. Read on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o udžbenicima u Kantonu Sarajevo | 31/19 (1. 8. 2019), 34/20, 33/21 | **Ingested**, amendments applied (7 edits); 39 articles, 218 norms. Applies from the school year 2025/2026 (čl. 39 as amended) |
| Zakon o naučnoistraživačkoj djelatnosti | 26/16 (30. 6. 2016) | **Ingested**, as published; 39 articles, 344 norms |
| Zakon o studentskom organizovanju na području Kantona Sarajevo | 11/10 (7. 5. 2010) | **Ingested**, as published; 50 articles, 267 norms |

- **Where.** The textbook law in the list of the Ministry for Upbringing and Education (as MH-808), the other two on
  `https://mon.ks.gov.ba/propisi`; the file URLs and SHA-256 are in each `meta.json`.
- **Three kinds of file.** 31/19, 34/20 and 33/21: gazette pages in Type 3 fonts (`type3_text.py`, the MH-808 glyph table).
  26/16: a printout of the act's page on sluzbenilist.ba, not the gazette page (`pdf_text.py`). 11/10: eight pages of a
  fax-coded scan without a text layer (`/CCITTFaxDecode`, `/K 0`): `g4.py` now decodes group 3 one-dimensional data too;
  transcribed (`scripts/corpus/transcribed/`), misprints checked on enlarged renderings, no second copy to compare with.
- **Amendment check.** Act lists of Službene novine KS 2010–50/26 (`gazette_toc.py --gazette ks`; UDŽBENI, NAUČN, STUDENT):
  no other act; the issues that could not be checked are named in each `meta.json`, among them 26–53/14 and 36–43/15.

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

### Kanton Sarajevo: internal affairs laws (MH-224)

Roadmap phase 5, Kanton Sarajevo, internal affairs. Recipe: `scripts/corpus/ks_internal_affairs.py`; edit lists
`scripts/corpus/amendments/canton-sarajevo-<slug>.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Kantona Sarajevo (Assembly, 29. 12. 2015, Broj 01-02-33323/15) | Službene novine Kantona Sarajevo 1/16 of 7. 1. 2016; Zakon o izmjenama i dopunama 26/19 (27. 6. 2019), 31/19 (1. 8. 2019), 39/20 (1. 10. 2020), 18/26 (7. 5. 2026); Autentično tumačenje člana 47. 6/19 (7. 2. 2019) | **Ingested**, the four amending laws applied (105 edits; 18/26 čl. 8–18 from the Government's proposal, below); 100 articles, 491 norms |
| Zakon o policijskim službenicima Kantona Sarajevo (Assembly, 6. 9. 2018, Broj 01-02-31665/18) | 38/18 of 13. 9. 2018; Zakon o izmjenama i dopunama 26/19, 39/20, 18/26 | **Ingested**, the three amending laws applied (116 edits); 138 entries (čl. 130a empty, deleted by 39/20), 811 norms |
| Zakon o unutrašnjim poslovima Kantona Sarajevo (9/96, 13/99, 14/00; 22/00 – Prečišćeni tekst, 15/02 and 28/02 decisions of the High Representative, 18/02) | act lists | Repealed by 1/16 čl. 98; not ingested |
| Zakon o policijskim službenicima Kantona Sarajevo (25/06, 4/08) | act lists | Repealed by 38/18 čl. 133, except its pay provisions (čl. 84–96), kept until a law on the pay of police officers; no such law in the act lists 2018–50/26 (`--match 'PLA[ĆCT]AMA.*POLICIJSK'`); čl. 84–96 **ingested as an excerpt in MH-881** (below), the rest not |
| Zakon o nabavljanju, držanju i nošenju oružja i municije (18/26, replacing 1/18, 13/18, 30/19), Zakon o javnom redu i miru (18/07, 34/20), Zakon o izvršenju sanksija u Kantonu Sarajevo (27/07, 36/15) | Ministry's list | Not ingested: weapons, public order and sanctions, outside 'internal affairs and police officials' (as for the other cantons) |
| The Government's and the Ministry's bylaws under both laws (uredbe on ranks 18/21, badge and card 52/23 and 30/25, rulebooks on discipline 45/20 and 43/26, promotion 45/20, testing 38/26, …) | Ministry's list | Not ingested (bylaws) |

**Where the texts are.** The Ministry of Internal Affairs (`https://mup.ks.gov.ba/propisi_svi?page=0` … `14`, list
'Propisi MUP', Drupal; rows of a title or a gazette number linking `/sites/default/files/<YYYY-MM>/<file>.pdf`) posts the
gazette pages of both laws and their amending laws, one file per row, some files holding the pages of both acts'
amending laws: 1/16 `2023-05/zakon_o_unutr._poslovima.pdf`; 26/19 `2023-05/zakon_o_unutrasnjim_poslovima_ks_26-19.pdf`
and `2023-05/zakon_o_izmjena_i_dopunama_zakona_o_polic.sluzb__0.pdf`; 31/19 `2023-05/31-19_0.pdf`; 39/20
`2023-05/zakon_o_izmjenama_i_dopunama_zakona_o_unutrasnjim_poslovima_ks_39-20_0.pdf` and
`2023-05/zakon_o_izmjenama_i_dopunama_zakona_o_policijskim_sluzbenicima_ks_0.pdf`; 6/19
`2023-05/autenticno_tumacenje_clana_47._zakona_o_unutrasnjim_poslovima_kantona_sarajevo.pdf`; 38/18
`2023-05/zakon_o_policijskim_sluzbenicima.pdf` (the whole issue). SHA-256 of each copy read: in the recipe.

- **18/26.** The list's two rows of September 2026 (`2026-09/Zakon i izmjenama i dopunama zakona o unutrašnjim poslovima
  Kantona Sarajevo.pdf`, `2026-09/Zakon o izmjenama i dopunama Zakona o policijskim službenicima Kantona Sarajevo.pdf`)
  answer 404 (as does every file of that month, also under `/sites/mup.ks.gov.ba/files/`), though files of other months
  answer. The Wayback Machine holds the second (`web.archive.org/web/20261028153427id_/…`, 5 pages: the end of the weapons
  law, the police officials law's amending law complete, and the interior law's amending law from its title to the
  middle of čl. 8 tačka b)); not the first. sluzbenilist.ba's PDF of issue 18/26 needs a subscription ('PdfDownload'
  answers with the login page).
- **The rest of the interior law's 18/26** (čl. 8 to 18) is read in the Government's proposal (Prijedlog Zakona o
  izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona Sarajevo, with its statement of reasons; the Assembly's page
  'Prijedlog Zakona o izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona Sarajevo',
  `https://skupstina.ks.gov.ba/sites/default/files/2026-04/zakon-unutrasnji-poslovi.pdf`, SHA-256 in the recipe). The
  Assembly set the draft on 6. 3. 2026 (29th working session) and adopted the law on 5. 5. 2026 (30th). In the 673 words
  both give, the gazette differs from the proposal once: 'koja djeluje' for 'koje djeluju' (čl. 3, the new čl. 18 st.
  (2)), so the Assembly's text may differ in wording elsewhere too. The minutes of the 30th session were not on the
  Assembly's site (its archive of minutes reaches 2025). The edits taken from the proposal carry `"source": "prijedlog"`,
  and their norms say so.
- **Second search for the gazette pages of the interior law's 18/26 (MH-819, 2026-12-22): not found.** The edits stay
  as taken from the proposal. Looked at:
  - the Ministry: the interior law's file and the police law's still answer 404 under `/sites/default/files/2026-09/` and
    `/sites/mup.ks.gov.ba/files/2026-09/`; so do three spellings of the title (also with `_0`) in the folders 2026-05 and
    2026-09 to 2026-12. In a reading of `propisi_svi?page=0` … `15` no row linked an 18/26 file of the interior law (the
    pages repeat rows, so one can be missed); the police law's row still links its 18/26 file;
  - the Wayback Machine: of the Ministry's files of 2026-05 on with 'zakon' or 'novine' in the name, it holds from
    2026-09 only the police law's file (read in MH-224) and the weapons law's; its copies of the first page of
    'Propisi MUP' of 11. 9., 8. 10. and 27. 11. 2026 link no 18/26 file of the interior law; nothing for the law on
    `propisi.ks.gov.ba` or `mpu.ks.gov.ba`;
  - the Assembly: the page of the proposal (adopted at the 30th working session, 27 for, none against) attaches only the
    proposal; the page of minutes and transcripts ends with the 29th session (6. 3. 2026), so whether amendments were
    adopted cannot be read there; `node/1085971` is an entry of the work programme;
  - the Government: `node/127725` reports the adoption on 5. 5. 2026, with no text attached;
  - `esv.ks.gov.ba` has a page with the amending law's title; the host did not answer (time-out), and the web search's
    extract shows an entry of a 2025 work programme (deadline December 2025), without a gazette number;
  - web searches for words of čl. 9 to 18 and for the issue: only Paragraf's paid consolidation and the pages above.
  To look again: the Ministry's file, once its folder 2026-09 answers, and the minutes of the 30th session.

**How the current versions were found.** The act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26
(`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match 'UNUTRA[SŠ]NJIM POSLOVIMA' --match
'UNUTARNJIM POSLOVIMA' --match 'POLICIJSKIM SLU'`; 1 308 issues; unchecked, no act listed and no conclusive PDF: 6/00,
25/01, 9 and 21/03, 12/05, 15/06, 9/07, 18/08, 14, 15 and 17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46, 49/15,
28 and 29/16, 20, 28 and 40/17, 28 and 43/18, 8/19, 3/21) show the interior law 9/96 with its amending acts to 2002, the
new law 1/16, the interpretation 6/19 and the amending laws 26/19, 31/19, 39/20 and 18/26; the police officials law 25/06,
4/08, the new law 38/18 and its amending laws 26/19, 39/20 and 18/26; nothing after 18/26 (7. 5. 2026). The Ministry's
list posts the same acts; a web search found Paragraf's (paid) consolidations citing the same gazette numbers. The
Assembly's site also has a 2024 draft of a new Zakon o unutrašnjim poslovima (`2024-08/nacrt_mup.pdf`), never adopted.

Quirks:

- **Old YU font (1/16, 6/19, 38/18, 26/19, 31/19).** 'CC-TimesRoman', a Latin face (`yu_fonts.py`: latin-yu): '~' č,
  '`' ž, '{' š, '}' ć, '|' đ, '^' Č, '@' Ž, '[' Š, ']' Ć, '\' Đ; nj, lj, dž in two letters. Justified columns need word gaps
  from 0.08 em; one sentence of 38/18 (čl. 89 st. (2)) has none at all and is written with its spaces.
- **Wrong code points (39/20).** č, Č, ž, Ž, đ drawn as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'; corrected.
- **Layout.** Running headers sit low on the 2016 pages and are dropped by pattern; 38/18 draws its masthead inside čl. 5;
  1/16's chapter title 'POGLAVLJE IX - …' (five lines) and items labelled 'š)', 'ž)' were read onto the line before;
  citations broken at a line end ('iz st.' / '(1) i (2) ovog člana') were read as paragraphs; all put right by the recipe
  and listed in `meta.json`.
- **Signatures run on.** In 26/19, 31/19 and 39/20 the interior law's signature ('Broj 01-02-24857/19' …) is printed on
  the line of the entry-into-force sentence; the recipe cuts there.

### Kanton Sarajevo: police pay law (not adopted) and civil service law (MH-822)

Searched on 2026-12-22. Recipe: `scripts/corpus/ks_civil_service.py`; edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika Kantona Sarajevo | none | **Not in any act list 1996–50/26: not adopted; nothing ingested.** |
| Zakon o državnoj službi u Kantonu Sarajevo (Assembly, 27. 7. 2016, Broj 01-02-24457/16) | 31/16 of 4. 8. 2016; Zakon o izmjenama i dopunama 45/19 (14. 11. 2019), 6/25 (13. 2. 2025) | **Ingested**, both amending laws applied (34 edits); 83 articles, 440 norms |
| Zakon o primjeni Zakona o državnoj službi u Federaciji BiH u Kantonu Sarajevo (8/11 of 31. 3. 2011) | act lists | Repealed by 31/16 čl. 79; not ingested |
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (5/19, 40/22, 6/25; earlier 33/11, 5/13, 9/15) | mf.ks.gov.ba, mup.ks.gov.ba, mpu.ks.gov.ba | **Ingested in MH-881** (below). Its čl. 1 covers elected and appointed officials, civil servants and employees; the text of 5/19 does not mention the police |

**The police pay law.** The Zakon o policijskim službenicima 38/18 čl. 92 and 95 st. (2) refer to it and čl. 133 st. (2) keeps
čl. 84–96 of the law 25/06, 4/08 until it is adopted, except čl. 94 st. (1) tač. a) and i). The act lists of every issue of Službene novine Kantona Sarajevo
1996–50/26 (`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match 'PLA[CT]' --match 'DRZAVN' --match 'POLICIJSK' --match
'NAMJESTENI'`) show no such law. The lists of the Ministries of Internal Affairs, Finance and Justice (all pages) do not have it
either. A web search shows only a preliminary draft of the Ministry of Internal Affairs
(`mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2023-05/prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, now 404, not read).
So, by čl. 133 st. (2), čl. 84–96 of 25/06 with 4/08 (without čl. 94 st. (1) tač. a) and i)) still govern the officers' pay; that text was not on the three lists; MH-881 found it in the Wayback Machine and ingested it (below).
Issues whose act list is empty and whose PDF was not conclusive, so unchecked: 6/00, 25/01, 9 and 21/03, 12/05, 15/06, 9/07,
18/08, 14, 15 and 17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46, 49/15, 28 and 29/16, 20, 28 and 40/17, 28 and 43/18,
8/19, 3/21. A pay law published in one of those after 13. 9. 2018 (43/18, 8/19, 3/21) is unlikely: the Ministry's list
would post it and no later act list shows an amendment of one.

**The civil service law.** `https://mpu.ks.gov.ba/propisi` posts the gazette pages of 31/16, 45/19 and 6/25 in one PDF
(`/sites/mpu.ks.gov.ba/files/2025-02/Zakon o državnoj službi u Kantonu Sarajevo_0.pdf`, SHA-256 in the recipe). Other official
copies agree word for word: 31/16 (`ms.ks.gov.ba/sites/ms.ks.gov.ba/files/2024-12/31-16.pdf`), 45/19 (same folder,
`zakon_o_drzavnoj_sluzbi_45-19.pdf`), 6/25 (`mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/6_25-Zakon-o-drzavnoj-sluzbi.pdf`; the
Assembly's text `skupstina.ks.gov.ba/sites/default/files/2025-02/zakon-o-drzavnoj-sluzbi.doc`). The Constitutional Court of BiH
rejected as inadmissible a request to review čl. 9 st. (2), 20–23, 27 and 75 (U 20/22, 22. 9. 2022, ustavnisud.ba). The act lists
name the judgments of the Constitutional Court of the FBiH only as 'PRESUDU', so one on this law cannot be excluded from the
titles; a web search found none.

### Kanton Sarajevo: pay laws (MH-881)

Searched on 2026-12-22. Recipe: `scripts/corpus/ks_pay.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-<slug>.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (Assembly, 23. 1. 2019, Broj 01-02-1655/19) | 5/19 of 31. 1. 2019; Zakon o izmjeni 40/22 (6. 10. 2022), Zakon o izmjenama i dopunama 6/25 (13. 2. 2025) | **Ingested**, both amending laws applied (11 edits); 50 articles, 177 norms |
| Zakon o policijskim službenicima Kantona Sarajevo (Assembly, 31. 8. 2006, Broj 01-02-25645/06), čl. 84–96 | 25/06 of 31. 8. 2006; Zakon o izmjenama i dopunama 4/08 (30. 1. 2008 in the act list) | **Ingested as an excerpt**: the pay provisions 38/18 čl. 133 st. (2) keeps, without čl. 94 st. (1) tač. a) and i) (3 edits); 13 articles, 49 norms |
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (33/11, 5/13, 9/15) | act lists | Repealed by 5/19 čl. 49; not ingested |
| The Government's bylaws under both laws (rank coefficients, compensations, base) | - | Not searched, not ingested (bylaws) |

**The pay law.** `https://mf.ks.gov.ba/sites/mf.ks.gov.ba/files/2023-11/` holds the gazette pages of 5/19 (`5-19.pdf`, old YU
font; the Ministry of Internal Affairs' copy has the same text) and 40/22 (`40-22_0.pdf`, a scan: transcribed in
`scripts/corpus/transcribed/` and read against the Ministry of Internal Affairs' print of the act from sluzbenilist.ba, which
has 'organzacija' for the page's 'organizacija'). 6/25 is the Ministry of Internal Affairs' file of 2025-02 with a text layer;
its page with the tables was read against the Ministry of Finance's scan. SHA-256 of each file: in the recipe.

**The old police law.** The Ministry of Internal Affairs' page 'Zakon o policijskim službenicima Kantona Sarajevo' of 2017
(Wayback Machine, 27. 3. 2017) linked two files under `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/`: `Zakon o policijskim
sluzb. K Sa 4-08 i 25-06.pdf` (25/06) and `408.pdf` (4/08). The Ministry's addresses no longer answer with the files; the
Wayback Machine has both (snapshots of 19. 2. 2018). They are Word copies of the gazette text, not images of its pages, which
were not found: read the gazette before relying on the exact wording in a finding.

**No pay law for the police.** The Assembly's work programme for 2014 (Wayback Machine, page
'Zakon o plaćama i naknadama policijskih službenika Kantona Sarajevo' of `skupstina.ks.gov.ba`) lists the bill as 'Nije bio na
dnevnom redu'. The Wayback Machine also holds the Ministry's preliminary draft
(`prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, 16. 6. 2015), which was not read.

**Amendments.** Taken from the act lists 1996–50/26 as MH-822 read them the same day (patterns `PLA[CT]`, `POLICIJSK`; unchecked
issues above); not run again in MH-881, as sluzbenilist.ba answered too slowly.

### Kanton Sarajevo: the decree on police pay (MH-1028)

Searched on 2026-12-23. **Not found, not ingested**: the Uredba o plaćama i naknadama plaća policijskih službenika Ministarstva unutrašnjih
poslova Kantona Sarajevo (10/09 of 30. 3. 2009; before it 23/07, 35/07, 39/08), the bylaw of 25/06 čl. 85 st. 4 and 95. Only its title was read.

| Tried | Result |
|---|---|
| The Ministry of Internal Affairs' list `mup.ks.gov.ba/propisi_svi?page=0` … `14` | No entry with 10/09 and none of this title; 'Uredba o dodatku na placu 18.09.pdf' (18/09) is another decree, on the special supplement of the director of the inspection authority. Six guessed file names in `/sites/default/files/2023-05/`: 404 |
| The same list in the Wayback Machine (`/preuzimanja/legislativa`, pages 0–5 of 2015–2018; `/preuzimanje/legislativa`, pages 0 and 2 of 2011) | Not listed. Pages 1 (2011) and 3 (2013) did not load |
| Wayback Machine file lists (CDX) of mup, vlada, mf, propisi and skupstina.ks.gov.ba, PDF files of ks.gov.ba, sindikat-ks.org, and the Ministry's site to 2011, mupks.ba | No file of this name. mupks.ba has almost no documents, and its page 'Zakoni' (2007, 2008) names no pay decree |
| sllist.ba (the gazette's former site) in the Wayback Machine | The canton's issues of 2009 are behind a login (401) and 10/09 is not among them; the texts on sluzbenilist.ba need a subscription |
| Web searches by title, number and court decisions | No text and no decision quoting it |

A file saved under a name that says nothing of its content could have been missed; the file lists were searched by name.

**What was read about it** (none of it the decree, so nothing of it is a basis for a finding):

- The Ministry's preliminary draft of a police pay law (`prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, Wayback Machine, 16. 6. 2015,
  čl. 35 tač. b) would have ended 'odredbe Uredbe o platama i naknadama plata policijskih službenika … broj: 10/09', so the Ministry still counted it in force then.
- The Ministry's comparison table with the bill of 2012 (`mup.ks.gov.ba/sites/default/files/2023-05/Uporedne%2520tabele.pdf`; the bill was not
  adopted) gives coefficients 'po važećim propisima': policajac 1,68, stariji policajac 1,75, narednik 1,82, stariji narednik 1,89, mlađi inspektor
  2,22, inspektor 2,34, viši inspektor 2,58, samostalni inspektor 2,96, glavni inspektor 3,37, generalni policijski inspektor 4,22. The table does not
  name the regulation; its net salaries give a base of about 463 KM.

**Collective agreements regulate the same matters.** The act lists 2022–50/26 (`--match 'SINDIKAT.*POLICIJ'`) name agreements between the Government and the
Sindikat policije: 6/22 with 20/22, then 4/24 (1. 2. 2024), then 13/26 (2. 4. 2026). The lists of 2009–2021 were not read again for such agreements.

| Agreement | Where | Read |
|---|---|---|
| 4/24, ended by 13/26 čl. 82 | `mup.ks.gov.ba/sites/default/files/2024-02/kolektivni%20ugovor%20%20Vlada%20i%20sindikat%20policije.pdf`, gazette pages with a text layer | čl. 3, 22–49, 76–81 read; not ingested |
| 13/26, applied 1. 1. 2026 to 31. 12. 2027 (čl. 81) | Its last page only (čl. 76–82), in `mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/13_26-Pravilnik-o-internim-kontrolama.pdf` | čl. 76–82; the rest was found in MH-1053 (next section) |

Agreement 4/24 čl. 29 has the federal law's coefficients (2,70 to 6,95) and čl. 26 st. 3–4 a floor of 70% of the average net salary. 13/26 was found, ingested
and compared with the laws in MH-1053 (next section). What it means for the findings: `documentation/leads/mh-983-ks-police-pay-fbih.md`, 'MH-1028'.

### Kanton Sarajevo: collective agreement for the police (MH-1053)

Searched on 2026-12-23. Recipe: `scripts/corpus/ks_police_agreement.py` (SHA-256 of both files checked).

| Act | Gazette | Status |
|---|---|---|
| Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (signed 25. 3. 2026) | 13/26 of 2. 4. 2026, pp. 27–38 | **Ingested**; 83 articles (čl. 1–82 with 37a), 276 norms |
| The agreement it replaced, 4/24, and 6/22 with 20/22 | act lists | Ended (13/26 čl. 82); not ingested |
| Uredba o plaćama i naknadama plaća policijskih službenika, 10/09 | act list | Searched again by title and number on the web and in the union's and the Ministry's lists: **not found** |

**The copy.** The union, a party to the agreement, posts the gazette's own pages with their text layer:
`https://sindikatpolicijeks.co.ba/v3/wp-content/uploads/2026/05/Kolektivni-ugovor-policija-2026.pdf`, linked from its page
`https://sindikatpolicijeks.co.ba/?p=2796`. It is not an official site. Page 38 (čl. 76–82) is also on the site of the canton's Ministry for labour,
in the file of another act of the issue (`mrsri.ks.gov.ba`, MH-1028): compared word for word, no difference. Pages 27–37 have no second copy.

**Amendments.** The act lists of 2026 to 50/26 (`gazette_toc.py --gazette ks --match POLICIJ`) name the agreement and the Government's decision consenting
to it, both in 13/26, and nothing later.

**A police pay law** is still only planned: the Assembly's site has a draft (nacrt) in its programme for June 2025 (`skupstina.ks.gov.ba/node/1084739`), and the act
lists to 50/26 name no such law, so 38/18 čl. 133 st. 2 still keeps 25/06 čl. 84–96.

### Kanton Sarajevo: decree on architectural barriers (MH-1211)

Recipe: `scripts/corpus/accessibility_cantons.py`; transcription `scripts/corpus/transcribed/canton-sarajevo-uredba-barijere-5-00.txt`. Searched and
read on 2026-12-23. The Zakon o prostornom uređenju 24/17 keeps the decree in application (čl. 67 st. (2), 180).

| Act | Gazette | Status |
|---|---|---|
| Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih barijera … | Službene novine Kantona Sarajevo 5/00 of 11. 4. 2000 (pp. 217–233; Broj: 02-05-284/2000; in force on publication) | **Ingested**, as published; 3 articles and the annex, 138 norms |

**Where the text is.** A scan of the gazette pages without a text layer, the same file at the cantonal Ministry
(`mkipgo.ks.gov.ba/…/2022-05/uredba_o_urbanis_teh_uvjetima_05-00.pdf`) and the inspection authority
(`kuip.ks.gov.ba/…/2024-06/uredba_o_urbanis_teh_uvjetima_05-00.pdf`). Transcribed by hand; second witness: the decree of Bosansko-podrinjski
kanton Goražde of 1. 8. 2001 (Broj 03-23-1638/2001; `https://mu.bpkg.gov.ba/media/uploads_mu/2012/01/UREDBA-O-URB-TEHN-USLOVIMA-INVALIDITET.pdf`),
which repeats it almost word for word (108 word differences, each looked up on the scan). The Goražde decree was ingested in MH-1216.

**Amendment check.** The act lists of Službene novine KS 1999–2026 (`gazette_toc.py`) name no amending or repealing act; the issues whose lists
could not be read are named in `meta.json`.

### Kanton Sarajevo: rulebook on the Register of research institutes (MH-1288)

Lead of MH-998. Recipe: `scripts/corpus/ks_research_register.py`. Read on 2026-12-24.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o postupku upisa i brisanja naučnoistraživačkog instituta kao ustanove iz Registra … (research law čl. 19 st. 8) | 22/22 of 2. 6. 2022, pp. 55–56 (Broj 27-02-35-19721/22) | **Ingested**, as published; 6 articles and the form, 31 norms |

- **Where.** Gazette pages in the list of the Ministry for Science, Higher Education and Youth (`https://mon.ks.gov.ba/propisi`); file URL and
  SHA-256 in `meta.json`. The fonts map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ (put back by the recipe).
- **The form** is a greyscale image on page 56 without text: transcribed. It has a row more than čl. 4 st. (2) has columns.
- **Amendment check.** Act lists 2022 to 50/26 (`gazette_toc.py --gazette ks`; NAUČNOIST, REGISTRA NAUČ), every issue read: no other act.
