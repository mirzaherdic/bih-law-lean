# Sources: Zapadnohercegovački kanton

Records of the sources of particular acts of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (`canton-zapadnohercegovacki`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-zapadnohercegovacki--education.md`: education and textbooks.
`corpus/sources/canton-zapadnohercegovacki--health-and-planning.md`: health care, health institutions, spatial planning.
`corpus/sources/canton-zapadnohercegovacki--police.md`: internal affairs and police pay.
`corpus/sources/canton-zapadnohercegovacki--social-protection.md`: social protection, families with children, veterans.

## ŽZH: education, health (MH-211, MH-213)

One section for the canton's sweeps, as `corpus/SOURCES.md`, which held the index until MH-768, had room for one index row only (as for HNK, MH-206); each issue's record is a subsection. The internal affairs laws (MH-215) and the spatial planning and construction laws (MH-217) and the other education laws (MH-795) are subsections too; the heading keeps its name, as `corpus/SOURCES.md` has no room for a longer index row (its size limit, `scripts/telemetry/test_corpus_sources.py`).

### ŽZH: Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

It has. **Its text was not found** in this search of 2026-12-23; MH-1199 found it (last section of this file).

- **Citation:** 'Zakona o ustanovama („Narodne novine Županije Zapadnohercegovačke", broj: 7/98, 21/12 i 2/21)', in an act of the J.U. Zavod za odgoj i obrazovanje printed in Narodne novine
  HBŽ of 2022 (issue 3, PDF p. 61; `canton-10.md`, MH-1190). '7/98 i 21/12' stands in HBŽ 4/18 and 6/19. The Assembly adopted the second amendment on 12. 2. 2021; the Government's report for 2022
  (`skupstina-zzh.ba/Documents/2023/3871/`, p. 119) cites it as '22/21', against the date.
- **What the reports say of it** (not the law's text): the public attorney's office had asked for a change of čl. 54, the founder's liability, and after the amendment the decree on the JU Ceste (26/21) limits
  that liability to 2 000 KM. The Government's report for 2025 (`…/Documents/2026/7070/`, p. 70) says that further amendments were planned and not made. 2026 was not checked.
- **Where it may be read:** the gazette archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`). It redirects to `/Login.aspx`, whose text says that others than subscribers may enter as guests, with no user name or password, by
  the button 'Gost', and see all issues but those of the last 365 days. Not used: `corpus/SOURCES.md` excludes 'anything behind a login', and whether a guest's entry is one is the owner's decision. How far back the
  archive goes is not known.
- **Searched without finding it:** the media library of the Ministry of Education (`mozkszzh.gov.ba`, where the preschool law of 7/98 is; search 'ustanov'), pages of `vladazzh.gov.ba`, public documents of the Assembly, web
  searches. `uip-zzh.com` answered every request with 429, so its 'Legislativa' was not read; `zavod-zzoo.com` answered 403 and was left alone.

### ŽZH: civil service laws and budget users' pay law (MH-869)

Recipe: `scripts/corpus/zzh_civil_service.py` (three acts: `zakon-o-drzavnim-sluzbenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `zakon-o-placama-i-naknadama-korisnika-proracuna-zupanije-zapadnohercegovacke`). Searched on 2026-12-22. All three acts of
the issue were found on free official sites.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-drzavni-sluzbenici-zzh-2008.pdf` (Ministry of Finance; text layer) | `202350d43d14626992eb258b82284fd5297dca6e21d7b18171c1d7cf1ea51f0b` | civil servants law, the clean text of 2008, set to the gazette's words where it differs |
| `https://uip-zzh.com/files/zakoni/dodatni/16-08-x.pdf` (inspection administration; gazette pages 602–615 of 16/08, a scan with recognised text) | `3dc8e59cb3d9bfd60a75fb204235c9f817673e43846b8522cfb04bd208c3acf2` | the gazette text of 16/08, compared word by word (`--compare`) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-002.pdf` (Ministry of Justice and Administration; scan: 16/08 and 8/13) | `e9f6b89fe865ea67945484327d94938d9bba9b065e0b543227766ba66ae080bb` | second gazette copy of 16/08; 8/13 whole, with p. 219 |
| `https://uip-zzh.com/files/zakoni/dodatni/7-09.pdf` | `69f4d6e44e0f1e2bbd7bb03549e0d3a77644a4232dce590cf271cdc1b2fb47cf` | amending law 7/09 |
| `https://uip-zzh.com/files/zakoni/56/8-12-01.pdf` | `25713d11a4852df913f0b3aaa5a142a6d0602c21e94f4b8178e04feea29f64b9` | amending law 8/12 |
| `https://uip-zzh.com/files/zakoni/76/8-13.pdf` | `f36167418ae8214553ac7f7171ba0a184a4daed6ae039987a94f54a7fe3832ee` | not used: lacks p. 219 (čl. 7 to 12 of 8/13) |
| `https://uip-zzh.com/files/zakoni/23/6-21b.pdf` | `ef6fd79fb5301d24d946b9d1572a12acb879d11efdedb2e260384b45c4ff8858` | employees law, official consolidated text (6/21 pp. 657–667, text layer) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon066_6_21.pdf` (scan) | `e16005bc1bde65ed4f9c3726a191ff4b60a2027ac5d94754b085ecf6227abc6f` | the decision and masthead of 6/21, p. 656 |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-003.pdf` (scan) | `7580f9ac0c77b358cf63a57eb8d6bf8f291e3d46fcb3386fe94e3bb47cc89487` | the employees law 16/08 and its amending laws, read beside the consolidated text |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf` | `ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1` | budget users' pay law (14/26 pp. 831–846, text layer) |

**Amendment check.** The inspection administration's list (`https://uip-zzh.com/zakoni-detaljno?id=6`) gives the civil servants law with 16/08, 7/09,
8/12 and 8/13 and the employees law with 6/21; the pay law of 10. 6. 2026 cites the same issues (čl. 57 st. (1) f) and h)). A page
of mzrss-zzh.com prints '17/09' for 7/09, a slip. The Assembly's posts after 10. 6. 2026 show no amending law (MH-797, above). The
gazette's own lists need a login and were not read.

**Not ingested, met on the way** (named by the pay law, čl. 57; the first, the officials' rights and
the inspections law were looked for in MH-948, below): Zakon o organizaciji tijela uprave (9/06, 6/20; ingested), Zakon o pravima
izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika (8/07, 18/11, 5/17, 26/22), Zakon o pravobraniteljstvu (13/07, 17/11,
21/17, 20/19; ingested in MH-994), Zakon o županijskom Zavodu za pravnu pomoć (5/08, 4/09, 20/13, 10/17, 26/24; ingested in MH-994), Zakon o inspekcijama (4/09, 12/25; ingested, MH-992), Zakon o
zaštiti i spašavanju (23/20; not found in MH-994, below); and the budget execution law, whose amendment (14/26 p. 831) sets the base of the salary. The officials' rights
law and the budget execution law are ingested since (MH-993, below).

## ŽZH: law on the organisation of administration bodies (MH-948)

Recipe: `scripts/corpus/zzh_administration.py` (`zakon-o-organizaciji-tijela-uprave-u-zupaniji-zapadnohercegovackoj`). Searched on 2026-12-22 for the four laws the pay law 14/26 refers to:
all four are on free official sites. The first is ingested; the other three are filed, with the files below.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/files/zakoni/dodatni/9-06.pdf` | `663fde4cbdee231566e90f1daa7c0a996ae1bae4698c45efad8fd368e865f0a4` | 9/06, retyped (inspection administration): the base text |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-001.pdf` | `9173be0f4116b2d998a0f2fad2ca4591a43789bb31707e7d6c73c84565a7e8b8` | 9/06 and 6/20, scan with recognised text (Ministry of Justice and Administration): words and the paragraphs' indents |
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-organizacija-tijela-uprave-zzh-2006.pdf` | `546a1855925b0adb379163d5634e00904f2fc28848f040cdd7558fecc7463426` | 9/06, scan with recognised text (Ministry of Finance): third witness of the words |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260513_1456_zakon-o-organizaciji-6-20.pdf` | `64b4c6004fdc28fb0807f965506104a29ebb6e6471a175633824a9e5e91f5a41` | 6/20, gazette pages 218–220 with a text layer: the amending law |

**Amendment check.** The inspection administration's list (`https://uip-zzh.com/zakoni-detaljno?id=6`) and the Ministry of Justice and
Administration's (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) give the law with 9/06 and 6/20, as 14/26 čl. 57 st. (1) b) does. The gazette's
own lists need a login and were not read. The page images of the scans were not rendered (their JBIG2 masks use symbol
dictionaries, which `jbig2.py` does not read): the words rest on three text layers.

**Found, not ingested then** (all ingested since, below: the inspections law, MH-992; rights and budget execution, MH-993; gazette numbers as in both lists and in 14/26 čl. 57; none of the texts was read for norms):

| Act | File | SHA-256 |
|---|---|---|
| Zakon o inspekcijama Županije Zapadnohercegovačke (4/09), 26 pages, text layer | `https://uip-zzh.com/files/zakoni/23/4-09a.pdf` | `b98899bdb1f05730a6355b66086e9462075baa17c723f2d77153c1f7b2c82934` |
| its amending law 12/25, 10 pages, text layer | `https://uip-zzh.com/files/zakoni/2025/12-25.pdf` | `90bd9cfeff495571ca00bf1e62c9a341782f5a105e1b6a3ab1ec59a0f649a63d` |
| both issues, 36 pages | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-inspekcija-4-09-12-25.pdf` | `5de12b121529f338b24ce8ecd016996548fa63d2d9114a211d10eb81dff95ee8` |
| Zakon o pravima izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika (8/07, 18/11, 5/17, 26/22), 9 pages, recognised scan | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-007-1.pdf` | `c57bcc25e4dc0c839bfc33903f448cd001fe75a32e0bd26b556243a6f13460d7` |
| Zakon o izvršavanju proračuna ŽZH za 2026. godinu (28/25), 12 pages | `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1045_zakon-o-izvrsenju-proracuna-26-28-25.pdf` | `ad98fb82e58d61f5f3769e63666b9331b25cdb462e5b408c242974bbafaeac0f` |
| its amending law 14/26, 2 pages | `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1046_zakon-o-izvrsenju-proracuna-26-14-26.pdf` | `2e8187f86be0cdac30030c98db4701fb6810979062d79104dac6fcf6d0158293` |

## ŽZH: laws on the attorney's office and the legal aid institute (MH-994)

Recipe: `scripts/corpus/zzh_attorney_legal_aid.py` (`zakon-o-pravobraniteljstvu-u-zupaniji-zapadnohercegovackoj`,
`zakon-o-zupanijskom-zavodu-za-pravnu-pomoc`). Searched on 2026-12-23.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-008.pdf` | `eb611e6a8e6ea623aae2e041177102d41cbf6dd48bf0ab76f434b599b9780ab4` | attorney's office: 13/07, 17/11, 21/17, 20/19, 13 gazette pages, scan with recognised text (Ministry of Justice and Administration) |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-009-1.pdf` | `2f424314887cf820a8f3d5ca3663960ff4353867a5ffd6783ffc7a1e2d246b24` | legal aid institute: 5/08, 4/09, 20/13, 10/17, 26/24, 11 gazette pages with a text layer (same Ministry) |

**Amendment check.** The Ministry's list (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) and 14/26 čl. 57 st. (1) d) and e) give the same issues for both
laws, and the mastheads in the files confirm them. The Assembly's agendas and press releases from December 2024 to December 2026
(skupstina-zzh.ba, ids 6985–8091; 7019, 7023 and 7077 gave no answer) name no later amending law of either. The gazette's own
lists need a login and were not read.

**Not found: Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća (23/20).** (Searched again in MH-1041, below.) No official free copy was found on
2026-12-23: it is not on the Ministry of Justice and Administration's list, nor on the inspection administration's lists
(`https://uip-zzh.com/zakoni-detaljno?id=1` to `8`), nor in the Assembly's public session lists (they begin on 20. 5. 2024), nor by three web searches.
The site of the canton's civil protection administration (`civilnazastita-zzh.gov.ba`), the likely place, answers automated requests with 403
and was not read. The Assembly's protection and rescue programme 2022–2028 cites the law as 23/20, as does 14/26 čl. 57 st. (1) i).

## ŽZH: constitution, appointments law and two rulebooks (MH-1066)

Recipe: `scripts/corpus/attorney_appointments.py`. Searched on 2026-12-23. All four are on the site of the canton's Ministry of Justice and
Administration (lists `https://www.mpiuzzh.gov.ba/Zakoni.aspx` and the page of rulebooks).

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-006.pdf` | `c221c7f2625dfd49aa743c2de54b955fc06cbce36501944640bad770f5620c5c` | appointments law: 21/12 (item 404, pp. 502–506) and 17/20 (item 274, p. 435), recognised scan |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/14022023-pravilnik013_18_12.pdf` | `70ad2129c6e74b5f957d52ec6bd7fae0895e2ede2f105b6a54c96af711742500` | rulebook on incompatible work: 18/12 (item 370, p. 432), recognised scan |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/pravilnik-prav-pomoc14-08-1-25.pdf` | `2b2a81be1a260823310cc20d7a7f5a55c54af2f44d0eed701df2d980a85bac52` | rulebook on legal aid: 14/08 (item 530, pp. 526–527) and 1/25 (item 31, pp. 20–21), recognised scan |
| `https://www.mpiuzzh.gov.ba/detaljno.aspx?id=11624` | text from the first chapter title to the last signature: `9076d26e76af7303577ea48b089ed0e3464540941914f169336628a25473e202` | constitution of 1996 and, after it, Amendments I to LII |
| `https://www.skupstina-zzh.ba/Default.aspx?id=6` | – | the same on the Assembly's page ('Neslužbeni tekst Ustava s usvojenim Amandmanima'); word for word the same, spacing apart |
| the English text of the Office of the High Representative | `11ecb90c…` | not a source; the order in which the amendments apply was compared with it |

**What is not official or not found.** No consolidated text of any of the four was found, official or not. The constitution was read on two official
pages, not in the gazette: no page of 1/96, 2/99, 14/00, 17/00, 1/03, 10/04 or 17/11 with it was found free. The pages of the scans were
rendered and read. The rulebook 14/08 prints no čl. 3.

**Amendment check.** The Ministry's lists give the issues above and no others; neither page of the constitution has an amendment after LII, and 17/20
(2020) cites it as '1/96, 2/99, 14/00, 17/00, 1/03, 10/04 i 17/11'. The gazette's own lists need a login and were not read.

## ŽZH: inspections law (MH-992)

Recipe: `scripts/corpus/zzh_inspections.py` (`zakon-o-inspekcijama-zupanije-zapadnohercegovacke`). Files as found in MH-948; SHA-256 unchanged on 2026-12-23.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/files/zakoni/23/4-09a.pdf` | `b98899bdb1f05730a6355b66086e9462075baa17c723f2d77153c1f7b2c82934` | 4/09, text layer (inspection administration): the base text |
| `https://uip-zzh.com/files/zakoni/2025/12-25.pdf` | `90bd9cfeff495571ca00bf1e62c9a341782f5a105e1b6a3ab1ec59a0f649a63d` | 12/25, gazette pages with a text layer: the amending law |
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-inspekcija-4-09-12-25.pdf` | `5de12b121529f338b24ce8ecd016996548fa63d2d9114a211d10eb81dff95ee8` | both issues, scan with recognised text (Ministry of Justice and Administration): second witness of the words of 4/09 |

**Amendment check.** Both offices' lists give the law with 4/09 and 12/25, as 14/26 čl. 57 st. (1) g) of 10. 6. 2026 does. The gazette's own
lists need a login and were not read. The page images were not rendered: the words of 4/09 rest on two text layers. The fine of 2.000,00 KM
in čl. 179 is illegible in the scan's recognised text and rests on the inspection administration's copy alone.

## ŽZH: local self-government law (MH-1360)

Recipe: `scripts/corpus/cantonal_local_self_government.py`. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)". Edit list:
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-lokalnoj-samoupravi-zupanije-zapadnohercegovacke.json` (12 edits).

| Act | Gazette (Narodne novine ŽZH) | Status |
|---|---|---|
| Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke (Assembly, 27. 2. 2009, Broj 01-XXII-117/09) | 3/09 (3. 3. 2009), item 56, pp. 70–78 | **Ingested**; 74 articles, 76 with the inserted čl. 17a and 26a |
| Zakon o izmjenama i dopunama (29. 12. 2011, Broj 01-02-1-XI-1084/11) | 18/11 (29. 12. 2011), item 368, p. 430 | **Applied** |
| Zakon o izmjenama i dopunama (10. 8. 2017, Broj 01-02-1-XXVI-855/17) | 11/17 (10. 8. 2017), item 279, pp. 374–375 | **Applied** |
| Zakon o lokalnoj samoupravi (the law before) | 2/99, 9/00, 5/03, 10/04 | Not ingested: ended by 3/09 čl. 73 |

Source: one file of the Ministry of Justice and Administration, https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-011.pdf (13 pages, scan with a recognised text
layer, SHA-256 e7e182db54fb5b6d841029ccf73c7b24d734f74343be04ccedb708107501235d). Every page of the three laws was rendered and read. Amendment check (2026-12-24): the
Ministry's list of laws names 3/09, 18/11 and 11/17 only; the issues after 11/17 were not searched.

## ŽZH: elected officials' rights and 2026 budget execution laws (MH-993)

Recipe: `scripts/corpus/zzh_officials_budget.py` (`zakon-o-pravima-izabranih-duznosnika-nositelja-izvrsnih-funkcija-i-savjetnika-u-zupaniji-zapadnohercegovackoj`, `zakon-o-izvrsavanju-proracuna-zupanije-zapadnohercegovacke-za-2026-godinu`). Read on 2026-12-23; neither act has an official consolidated text.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-007-1.pdf` | `c57bcc25e4dc0c839bfc33903f448cd001fe75a32e0bd26b556243a6f13460d7` | rights law: 8/07 pp. 214–217, 18/11 pp. 430–431, 5/17 p. 139, 26/22 pp. 1228–1229 (recognised scan, Ministry of Justice and Administration) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1045_zakon-o-izvrsenju-proracuna-26-28-25.pdf` | `ad98fb82e58d61f5f3769e63666b9331b25cdb462e5b408c242974bbafaeac0f` | budget execution law: 28/25 pp. 2182–2193 (text layer, inspection administration) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1046_zakon-o-izvrsenju-proracuna-26-14-26.pdf` | `2e8187f86be0cdac30030c98db4701fb6810979062d79104dac6fcf6d0158293` | its amending law: 14/26 pp. 830–831 (text layer) |

**Amendment check.** The Ministry of Justice and Administration's list (`https://www.mpiuzzh.gov.ba/Zakoni.aspx`) gives the rights law with
8/07, 18/11, 5/17 and 26/22, the issues 14/26 čl. 57 st. (1) c) cites; the inspection administration's list
(`https://uip-zzh.com/zakoni-detaljno?id=6`) gives the budget execution law with 28/25 and 14/26 only. The gazette's own lists need a
login and were not read.

**Reading a JBIG2 scan `jbig2.py` cannot decode** (symbol dictionaries): the pages were rendered with Chromium's own PDF viewer over the
DevTools protocol (new headless mode, `file.pdf#page=N&zoom=250&toolbar=0&navpanes=0`, a screenshot after about 5 s; a
virtual-time screenshot stays blank). Pages 1 to 6 and 8 of the rights law were read so; page 7 (5/17) did not open and rests on the text layer.

**Met on the way**: the canton's Zakon o proračunima (30/20, 41/23, 12/25, 8/26), which the budget execution law refers to in ten
places; ingested by MH-1038 (next section).

## ŽZH: budget law (MH-1038)

Recipe: `scripts/corpus/zzh_budgets.py` (`zakon-o-proracunima-u-zupaniji-zapadnohercegovackoj`), notes in `zzh_budgets_notes.py`. Read on 2026-12-23; the act has no official consolidated text. All four files are gazette pages with a text layer, posted by the inspection administration.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-30-20.pdf` | `27b10b76c9a77e35d6d8efe4f7117e1940cce00702b4046e662401f20072e480` | 30/20 pp. 808–823 (item 561) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-41-23.pdf` | `31c2ebfb2ee1dfc614299dc2688c8a48b8bcb683c5940082e5dafed14f5e8a54` | 41/23 pp. 1407–1414 (item 900) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1421_zakon-o-proracunima-12-25.pdf` | `f25fadcd4ada074f17b1f7e77591d43c589b42690baa85d57d8af13fc463fc5e` | 12/25 p. 694 (item 448) |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1422_zakon-o-proracunima-8-26.pdf` | `fc4c900205db43e0a0e09dafa3fea90ac7a42c1c31df35fee11286b187c7277a` | 8/26 pp. 562–563 (item 396) |

**Amendment check.** `https://uip-zzh.com/zakoni-detaljno?id=6` gives 30/20, 41/23, 12/25 and 8/26; the amending law of the 2026 budget
execution law (14/26, June 2026) cites the same four. The Ministry of Justice and Administration's list does not have the law; the
Ministry of Finance's site has only an undated archival text and the 2009 amendment of the earlier law. The Assembly's pages
(`skupstina-zzh.ba/Opsirnije.aspx?id=N`, ids 7060–7099 and 8080–8109) showed no later amendment; about nine of them did not open. The
gazette's own lists need a login and were not read.

## ŽZH: protection and rescue law 23/20, second search (MH-1041)

Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća (Narodne novine ŽZH 23/20 of 18. 9. 2020, item 371;
Assembly, 18th session, 18. 9. 2020, Broj: 01-02-1-XVIII-867/20). Searched on 2026-12-23. **Not ingested: no official copy of the whole law as
adopted was found on a site the runner may read.** Found instead:

| Source | SHA-256 | What it is |
|---|---|---|
| `https://www.skupstina-zzh.ba/Documents/2020/2615/Nacrt%20Zakona%20o%20zastiti%20spasavanja%20ljudi%20i%20mat.%20dobara%20od%20nesreca.pdf` | `6ca612d5dddbd7c8a21caceb9818cf76a07818035c78f91d9c09dce1179c5bcc` | the draft (nacrt) of February 2020, 191 articles, text layer |
| `https://www.skupstina-zzh.ba/Documents/2020/2663/Prijedlog%20Zakona%20o%20zastiti%20i%20spasavanju%20ljudi%20i%20mat.%20dobara%20od%20prorod.%20i%20drugih%20nesreca.pdf` | `fbeb5532cf7fc0530e26c1088284a3142df4f85fdd9ab74a6d22ce2a1087c2a1` | the Government's bill (prijedlog) put to the 18th session, 192 articles with its explanation, text layer |
| `https://www.skupstina-zzh.ba/Documents/2020/2678/Zapisnik18.pdf` | `01617a073f3a946bc08aa773070609948b43816f53bc32c277b6347353792a2e` | minutes of the 18th session (the same text on `Opsirnije.aspx?id=2684`) |
| `https://mzrss-zzh.com/propisi/sektor-zdravstva/zakoni-zzh/Zakon%20o%20zdravstvenoj%20za%C5%A1titi%20ZZH%2023-20.pdf` | `1b833d87c3a47d50cf106fd8c05b8d236bf6057c396d02878a7e876f229b293a` | p. 594 of 23/20: the law's last page, from within čl. 189 st. (3) to čl. 192, and the signature (known from MH-213) |
| `https://uip-zzh.com/files/zakoni/23/23-20a.pdf` | `5d83cdc6d0435b12fffe35f759ba5eba229e082ec20bb22825daf95bbfbe495d` | the same pp. 594–595 (inspection administration) |

**Why the bill is not used.** The minutes (item 3) and the press release (`Opsirnije.aspx?id=2665`) say the bill was adopted with two amendments, both
accepted by the Government. No. 1 changes čl. 185 (the fines of legal persons); its wording is not given. Of no. 2 they say only that the
members had it before them: neither its article nor its content. So any article before the last page may differ from the bill, and which one is
not known. (The bill used for 27/23 is another case: no amendment was voted on there, MH-867.) From the start of p. 594 to the end of čl. 192 the bill and the
gazette agree word for word. The bill may be read to know what the law is about, never cited or extracted as the law.

**Where the law seems to be.** A web search lists `http://www.civilnazastita-zzh.gov.ba/images/PDF/zakoni/Zakon_o_zastiti_i_spasavanju_ljudi_i_materijalnih_dobara.pdf`
on the site of the canton's civil protection administration, which answers automated requests with 403 (MH-994). It was not requested, there or through an archive or cache;
that it is the 23/20 text is not confirmed. A person can open it in a browser.

**Searched without result:** the Assembly's posts (`Opsirnije.aspx?id=2400` to `2790`; the amendments are not posted; the session's sound recording,
`Documents/2020/2664/18. sjednica Skupstine.mp3`, was not listened to); the Government's documents page; the Federal civil protection administration (its pages of laws, bylaws, documents and
municipal services, and its media library); the civil protection and document pages of Široki Brijeg and Ljubuški, the civil protection pages of Posušje and Grude, and the media
libraries of the last three; the inspection administration's lists (ids 1 to 8); the media libraries of the ministries of internal affairs, finance and economy and of the health
insurance institute; four web searches. The gazette's archive needs a login; none was tried.

## ŽZH: accessibility regulation, not found (MH-1211)

Searched on 2026-12-23. The Zakon o građenju 7/24 čl. 9 st. 4 requires a cantonal regulation on access for persons with reduced mobility; čl. 96 st. 2
gives a year for it (to 30. 3. 2025). **No such act was found, so none is ingested.** This does not prove that there is none.

- The Ministry's page (`https://www.mpugzo-zzh.com/hr/propisi/prostorno-uredjenje-i-gradjenje`) lists the laws 7/24 and 23/25 and rulebooks
  up to 5/26, no regulation on accessibility.
- Web searches for the regulation by subject and by the law's wording: nothing.
- Not read: the gazette's archive (`skupstina-zzh.ba/NarodneNovineApp/nn.aspx`, login) and the inspection administration's site (`uip-zzh.com`, error 522 that day).

## ŽZH: December 2026 amendment of the 2026 budget execution law, not found yet (MH-1243)

Searched on 2026-12-24, the day after the adoption. **No gazette text was found, so nothing is applied**: the act stays at 28/25 with 14/26.

What is known: on 23. 12. 2026 the Assembly adopted, at its 3rd session and by urgent procedure, the 'Prijedlog zakona o izmjeni Zakona o izvršavanju
Proračuna ŽZH za 2026. godinu' (press release, `https://www.skupstina-zzh.ba/Opsirnije.aspx?id=8092`; it says nothing on the content or on amendments).
The Government's bill (`https://www.skupstina-zzh.ba/Documents/2026/8089/Prijedlog%20Zakona%20o%20izvrsavanju%20Proracuna%20Zupanije%20Zapadnohercegovacke%20za%202026.%20godi...pdf`,
SHA-256 `eae4a180e920d0bb3e11fd69d9e9b4198f0ce2bd75a40af3f2e58b5c8a1bf711`, unchanged; p. 3 as read in MH-946) deletes čl. 50. It is a lead, not the law.

- Inspection administration (`https://uip-zzh.com/zakoni-detaljno?id=6` and the home page): 503, server maintenance, at every try. So the police pay law's
  pp. 847–851 of 14/26 and 27/23 (MH-946) were not looked for there again either.
- Ministry of Finance (`mfzzh.gov.ba`): register of regulations, budget documents, newest media files and a search for 'izvršavanju': the budget
  execution laws of 2009, 2013 and 2023 only; the newest media file is of 19. 11. 2026.
- Assembly: the home page, the budget page (`Default.aspx?id=9`, newest 2024), the call for the session (`Opsirnije.aspx?id=8091`) and the posts
  8093 to 8100, 8105 and 8110 (empty): the bill only. The gazette's archive needs a login; none was tried.
- Government (`vladazzh.gov.ba`, 'Dokumenti'): budgets to 2022. Ministry of Justice and Administration (`mpiuzzh.gov.ba/Zakoni.aspx`): not listed.
- paragraf.ba's free contents page (a lead): the newest issue it lists is 25/2026 of 4. 12. 2026, before the adoption.
- Wayback Machine: offline (503). Two web searches: press reports of the session and the bill, no gazette text.

## ŽZH: office work rulebook (MH-1355)

Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Minister of Justice and Administration, ZOTU čl. 131
st. 4), Narodne novine ŽZH 1/21 of 15. 1. 2021, item 20, pp. 9–30, forms after them. Recipe: `scripts/corpus/office_work_rulebooks.py`.

- **Source**: the Ministry's list of rulebooks (`https://www.mpiuzzh.gov.ba/Pravilnici.aspx`),
  `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/14022023-pravilnik020_1_21.pdf` (51 pages), SHA-256
  `f0605776d93eb91373fbab8038ff74f1e38878396a913eaa69422d10c4d3ad38`.
- **Reading**: the letters are filled outlines without a text layer, and `scripts/corpus/outline_text.py` cannot read this file's page structure. The
  outlines were matched with 236 labelled shapes; the result is `scripts/corpus/transcribed/canton-zapadnohercegovacki-pravilnik-o-sadrzaju-i-nacinu-obavljanja-uredskog-poslovanja-1-21.txt`.
- **Amendments**: none on the Ministry's list on 24. 12. 2026. The gazette's archive needs a login; uip-zzh.com answered 503.
- **Replaced acts**: Uredba o uredskom poslovanju (11/09, 1/20) and the Naputak (14/09, 6/14), čl. 108; not looked for.
- **Forms** (obrasci 1–16, gazette pp. 31–59, PDF pp. 23–51): read on renderings (MH-1739), `scripts/corpus/transcribed/…-1-21-obrasci.txt`.
  **Norms**: 491 of the articles (MH-1373), 101 of the forms (MH-1739; `corpus/notes/canton-zapadnohercegovacki.md`).

## ŽZH: law on institutions (MH-1199)

Recipe: `scripts/corpus/zzh_institutions.py`. Found on 2026-12-24 by a web search for the title with the gazette's name.

| Act | Gazette | Source |
|---|---|---|
| Zakon o ustanovama | Narodne novine ŽZH 7/98 (item 58, pp. 302–309), 21/12 (item 406, p. 508), 2/21 (item 27, pp. 79–80) | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-015-1.pdf` (11 pages, SHA-256 `e7451fb643aade83e55abd528821c8f4a8e5fdff914beb2852ca2c5d8310ff1c`), linked from `https://www.mpiuzzh.gov.ba/Zakoni.aspx` |

- **The Ministry of Justice's list of laws** gives each law's gazette numbers and one PDF with the base law and its amendments. The record of MH-1190 does not name it. Look there first for any ŽZH law.
- **The file is recognised text** (ABBYY FineReader 11) with no picture of the page: misread words cannot be checked in it. `meta.json` lists the corrections.
- P. 309 of 7/98 also starts the preschool law, p. 79 of 2/21 ends the weapons law's amendment.
- `uip-zzh.com` was not asked again and the gazette's archive (guest entry) was not used: not needed.

## ŽZH: administrative fees law (MH-1395)

Recipe: `scripts/corpus/administrative_fees.py --act zzh`.

| Act | Gazette | Source |
|---|---|---|
| Zakon o upravnim pristojbama s Tarifom upravnih pristojbi | Narodne novine ŽZH 8/14 (item 85, pp. 606–620), 25/19 (item 442, pp. 758–760), 29/21 (item 525, pp. 1581–1583), 23/25 (item 665, pp. 1972–1973) | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-upr.prist.-8-14_25-19_29-21_23-25.pdf` (SHA-256 `1b4f241c727167a4938a2baeb829dacd4e89b58c792e30533306b3cb381e5b2c`), linked from `https://www.mpiuzzh.gov.ba/Zakoni.aspx` |

- A scan of the gazette pages with recognised text; the pages with articles were read against the picture, and the misread words corrected.
- **Not ingested**: the tariff (Tarifni broj 1 to 52). 29/21 changes only the tariff.
- **Amendment check** (24. 12. 2026): the Ministry's list names these four gazettes. The gazette's own lists need a login and were not read; `uip-zzh.com` answered 503.
- Repealed by čl. 23, not looked for: the law of 3/98, 16/99, 13/08 and its tariff.

## ŽZH: police pay base 2024 and 2025, not found (MH-1853)

**No text or amount was reached; nothing ingested.** From 1. 6. 2026 the base is in the budget execution law for 2026 (MH-993). Searched on 2026-12-25.

- **2025**: the Government's report on its 72nd session, 20. 5. 2025 (`http://www.vladazzh.com/detaljno.aspx?id=12670`): a new 'Odluka o utvrđivanju osnovice za izračun bruto plaće' for officials, civil servants, employees, school staff
  'i ostalih uposlenika korisnika Proračuna', 7% more, applied from 1. 5. 2025. It gives no amount. The decision is probably the one in Narodne novine ŽZH 11/25. The report on the 64th session, 13. 3. 2025 (`id=12614`), tells of an amendment of the earlier
  decision for secondary schools.
- **Before it**: a decision published in 6/10 and amended in 10/14, 11/14 and 15/15, by a list of acts in an archived page of uip-zzh.com (`zakoni?id=6`). Its text was not found, so whether another amendment followed is not known.
- **Tried without a text**: uip-zzh.com (503), mfzzh.gov.ba, vladazzh.gov.ba, mupzzh.ba. The gazette's own site needs a login. The amount before May 2025 cannot be calculated back from the 7%, since the amount after it is not known either.
- **To obtain**: Narodne novine ŽZH 11/25 and 15/15. Follow-up: MH-1862.

## ŽZH: Zakon o radu (MH-1884)

Recipe: `scripts/corpus/zzh_labour.py` (both files with their SHA-256; edits in `scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-radu.json`). Searched on 2026-12-25. Both texts are openly posted; the gazette's archive was not used.

- **11/17** (10. 8. 2017): the labour ministry's gazette pages with a text layer (`mzrss-zzh.com`, page `/index.php/propisi1`, 'sektor rada').
- **23/25** (21. 10. 2025): the Ministry of Justice's file with both gazettes (`mpiuzzh.gov.ba/Zakoni.aspx`, `zakon-o-radu-11-17_23-25.pdf`), a scan with recognised text; the amending law is on pp. 25–27.
- **Amendments between**: none; 23/25 names the law with 11/17 only. **After 23/25**: the two ministries' lists name no later one; the gazette's issues of 2026 were not read.
- **Other places**: `uip-zzh.com` posts 23/25 on its own but answered 503. The Assembly's bill of the amending law (`Documents/2025/7029/`) is a scan without text.
- **Print**: a stray closing quotation mark at the end of čl. 165 st. 5; the title of part VI lacks 'POGLAVLJE'; čl. 168 ends with a comma.

## ŽZH: 2026 amendment of the interior ministry's collective agreement, not readable (MH-2669)

Searched on 2026-12-28 for a change or extension of the Kolektivni ugovor za djelatnike u MUP-u ŽZH (20/24).

- **It exists**: a 'Sporazum o izmjenama i dopunama Kolektivnog ugovora', signed on 25. 5. 2026 and published in Narodne novine ŽZH **16/26**, reported by hercegovina.info (25. 5. and 23. 7. 2026). By that report it extends the agreement to
  11. 9. 2028 and changes čl. 32, the supplements for special conditions, clothing money and pay for a vacant post; daily rest (čl. 13) is not named. It is to apply once the canton's pay laws do.
- **Text**: not read. The Assembly's gazette archive opens issues to guests only after 365 days. No other copy turned up in two web searches. Press reports are no source for the corpus.
- **Searched again on 2027-01-02 (MH-1885)**: the gazette date is 16. 7. 2026 (contents list of a commercial database, paragraf.ba, which gives titles only); the ministries of the interior and of finance post no copy (media lists
  since May 2026), and one more web search found none. Two press reports (hercegovina.info, vrisak.info) add what bears on findings: the changes apply once the police pay law does, and the agreement's provisions on the same
  matters then cease. Press only: a lead, never a source.
- **Pp. 847 to 851 of 14/26 (the police pay law)**: still missing. The justice ministry's files of 14/26 (`mpiuzzh.gov.ba/Dokumenti/ZPP/`, `zakon-plac-nakn-14-26.pdf`, `zakon-arh-dj.-14-26.pdf`) hold items 519 and 521, so only
  the first and the last page of the law (item 520), as the inspection authority's files do.
- **Searched a third time on 2027-01-02 (MH-1900)**, two more web searches: no copy of the agreement's text. The report of 23. 7. 2026 (hercegovina.info) adds that it took effect on its signature, gives the pay law's range (20 to 50%) for a vacant post, keeps
  the supplements mutually exclusive and ends the agreement's provisions on the same matters once the cantonal pay laws of the ministry's staff apply. Scribd has a copy of 17/26 behind a browser check; not read.
- **For the findings on this agreement** (BIH-2521 to 2532, 2564 to 2573): the end 'about 10. 12. 2026' holds only without this extension, and those on supplements and vacant posts meet changed articles.

## ŽZH: decrees under the pay law of budget users (MH-1900)

Recipe: `scripts/corpus/zzh_pay_decrees.py` (SHA-256 in it). Found on 2027-01-02 in the list of the canton's inspection administration (`https://uip-zzh.com/zakoni-detaljno?id=6`), which posts single acts of 16/26 and 17/26 as gazette pages with a text layer:

- **Ingested**: Uredba o naknadama koje nemaju karakter plaće (16/26 pp. 1029–1031, `6_20261109_1123_naknade-16-26.pdf`) and the decree on standby (17/26 pp. 1055–1056, `6_20261111_1229_pripravnost-17-26.pdf`). Norms are not extracted.
- **Seen there, not ingested**: the inspectors' supplement (16/26, `6_20261112_0918_dodatak-16-26.pdf`), official travel (16/26, `6_20261109_1129_sluzbena-putovanja-16-26.pdf`), commissions (17/26, `6_20261109_1127_povjerenstva-17-26.pdf`), one-off aid and awards (17/26).
- The Ministry of Justice (`https://www.mpiuzzh.gov.ba/Uredbe.aspx`) posts scans of 16/26 (`uredba1_16_26.pdf`, `uredba2_16-26.pdf`, no text layer); the agreement's amendment is not in its list.
