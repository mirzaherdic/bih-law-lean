# Sources: Federation of BiH: labour, safety at work, civil service and pay

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| FBiH Zakon o radu čl. 20a st. 3 | Uredba o postupku prijema u radni odnos u javnom sektoru u FBiH (Government of FBiH) | Službene novine FBiH 13/19, 9/21, 53/21 | **Ingested** from the Federal Administration for Inspection Affairs' consolidation (fuzip.gov.ba PDF, text layer). Gazette pages need a subscription; the Ministry of Labour's copies (fmrsp.gov.ba) are scanned PDFs with no text layer (OCR out of scope) |
| FBiH Zakon o radu čl. 42 st. 5 | Pravilnik on which activities count as industry for night work of minors (Federal Minister of Labour) | Not on the Ministry's list of labour bylaws, and no act of that title in the act lists of Službene novine FBiH that could be read, 2016–2026 (MH-257; no title about night work) | **Not found**. It may never have been adopted |
| FBiH Zakon o radu čl. 43 st. 5 | Pravilnik o sadržaju i načinu vođenja evidencije o radnicima i drugim licima angažovanim na radu (Federal Minister of Labour) | Službene novine FBiH 92/16 (18. 11. 2016); Ministry file `f032b7de-3ff0-47db-8a60-8059265a0727` | **Not ingestible**: re-downloaded 2026-12-14 from `api.fmrsp.gov.ba/files/…`; the PDF has no text layer (OCR out of scope). Gazette pages need a subscription. No amending act of this title in the act lists that could be read, 2016–2026 |
| FBiH Zakon o radu čl. 78 st. 3 | Uredba o metodologiji izračuna i usklađivanja najniže plaće (Government of FBiH, on a proposal of the Federal Ministry of Finance) | Službene novine FBiH 106/21 (31. 12. 2021), in the act list of that issue. The Government's 2021 register of uredbe lists the title in both languages and attaches no document and no gazette number; the 106/21 line on that page is a different uredba (prekogranični uticaj na okoliš). The Government's yearly amount decisions cite this uredba as 106/21 | **Not freely available**. No text with a text layer on fbihvlada.gov.ba or fmrsp.gov.ba; gazette pages need a subscription. Commercial copies were not used. No amending uredba of this title in the act lists that could be read, 2016–2026. The yearly amount decisions (3/22, 2/23, 101/23, 104/24, 100/25) are left out (recurring administrative acts) |
| FBiH Zakon o radu čl. 145 st. 2 | Pravilnik o postupku dostavljanja i vođenju evidencije kolektivnih ugovora (Federal Minister of Labour) | Službene novine FBiH 76/16 (28. 9. 2016); Ministry file `1496f596-b1d4-49a6-9121-ec9676692399` | **Not ingestible**: re-downloaded 2026-12-14; scanned PDF, no text layer. Gazette pages need a subscription. No amending act of this title in the act lists that could be read, 2016–2026 |

## FBiH civil service and pay laws (MH-792, MH-864, MH-896, MH-977)

### FBiH civil service and employees laws (MH-792)

`corpus/fbih/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine` and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine`, both built by
`scripts/corpus/fbih_civil_service.py`. Probed on 2026-12-22. REG = `https://fbihvlada.gov.ba/bosanski/zakoni/`.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o državnoj službi u FBiH | 29/03 | REG`2003/zakoni/34bos.htm` |
| izmjene i dopune (čl. 35a; High Representative 23/04, adopted by the Parliament) | 23/04 = 54/04 | REG`2004/zakoni/38bos.htm` |
| izmjena | 39/04 | REG`2004/zakoni/28bos.htm` |
| izmjene | 67/05 | REG`2005/zakoni/35bos.htm` |
| izmjene i dopune | 8/06 | REG`2006/zakoni/8bos.htm` |
| izmjene i dopune (removes the cantons, cities and municipalities; čl. 74a) | 4/12 | REG`2012/zakoni/3.html` |
| izmjene i dopune | 99/15 | REG`2015/zakoni/27.html`; **not applied**: held unconstitutional as a whole (U-13/16, 9/17) |
| Zakon o namještenicima | 49/05 | REG`2005/zakoni/32bos.htm`; agrees with the BPK Ministry of the Interior's PDF |
| izmjene i dopuna | 103/21 | the Parliament's PDF of the law as adopted (`parlamentfbih.gov.ba`, `Usvojeni materijali_2021`), not a gazette page |

- **Court decisions** (ustavnisudfbih.ba, `open_page_nw.php?l=bs&pid=…`): U-16/06 (77/06), U-27/09 (34/10), U-13/16 (9/17),
  U-31/18 (22/19). The 9/17 gazette pages were read from the Wayback Machine's copy of a Kanton Sarajevo PDF (the live address answers 404).
  U-27/09 with its decision of 22. 2. 2011 on non-execution: when the Court's site does not answer, the Wayback Machine has `pid=95`
  (`web.archive.org/web/20221010103449/https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=95`, MH-1008); it has no copy of `pid=135`.
- **Not found**: an official consolidated text. The Agency (adsfbih.gov.ba) lists its regulations through a form;
  the request that answers a script is in `corpus/sources/canton-srednjobosanski.md` (MH-985).
- **Amendment check**: act lists of Službene novine FBiH 2003–2026 (`gazette_toc.py`), no other amending act; six issues list no act
  (72/12, 90/18, 59/19, 61/19, 4/22, 5/22).
- **Bylaws seen in the act lists, not ingested**: 69/05 and 29/06 (supplementary and auxiliary tasks), 75/05 and 46/15 (employees'
  professional exam), 72/04 (disciplinary procedure).
- **Gap closed**: the Zakon o plaćama i naknadama u organima vlasti FBiH (45/10), whose čl. 69 ended the pay provisions of both
  laws, was ingested in MH-864 (next section).

### FBiH law on pay and allowances in the bodies of government (MH-864)

`corpus/fbih/zakon-o-placama-i-naknadama-u-organima-vlasti-federacije-bosne-i-hercegovine`, built by
`scripts/corpus/fbih_civil_service.py` (key `pay`). Probed on 2026-12-22. REG = `https://fbihvlada.gov.ba/bosanski/zakoni/`.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti FBiH | 45/10 (29. 7. 2010) | REG`2010/zakoni/35bos.html` (Croatian `35hrv.html`: the same numbers in every article) |
| izmjene (čl. 59, 60) | 111/12 (26. 12. 2012) | REG`2012/zakoni/40bos.html` (Croatian `40hrv.html`) |
| izmjene (čl. 3, 5, 6, 8) | 20/17 (17. 3. 2017) | REG`2017/zakoni/6.html` (Croatian `6h.html`) |

- **Court decisions** (ustavnisudfbih.ba, `open_page_nw.php?l=bs&pid=…`): U-30/11 (pid 234: čl. 1 not contrary to the
  Constitution), U-31/18 (pid 588, 22/19: two posts of čl. 20 not in conformity; with the ruling of 9 December 2020 that it was
  not executed), U-34/19 (pid 684, 26 February 2020) and U-25/17 (pid 796, 24 January 2023: čl. 23 st. 1 does not bind
  municipalities and cities, no breach of local self-government). U-17/17 (pid 562) and U-25/19 (pid 651) only quote the law,
  judging the fire protection law čl. 112 and 114 and the registers law čl. 72a.
- **How the Court's pages were searched**: the act lists title its acts only 'PRESUDU', without the law concerned, so the pages
  were searched for the law's title: pid 1–251 on the site, and 271 of the 313 pages from pid 252 to 1100 that the Wayback Machine
  holds (`web.archive.org/web/2024id_/…`). Not read: the archived pages 843, 853, 854, 860, 861, 862, 865, 866, 867, 868, 872,
  873, 923, 925, 957, 959, 961, 963, 966, 967, 970, 971, 975, 980, 982, 983, 986, 988, 990, 991, 992, 993, 994, 997, 998, 1000,
  1001, 1002, 1005, 1006, 1008, 1010, which the archive did not return, and every later page it does not hold. **The site stopped
  answering after many requests at once** (pages 1–251 were read, then nothing for the rest of the session): fetch it slowly.
- **Amendment check**: act lists of Službene novine FBiH 2010–2026 (`gazette_toc.py`), no other amending act; six issues list no act
  (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). The Pravilnik o primjeni Zakona o porezu na dohodak cites the law as '45/10, 111/12, 20/17 i
  22/19', which agrees. Working groups for a new law or amendments (7/12, 75/15, 82/16, 12/22, 17/22) led to no act in the lists.
- **Not ingested**: the Zakon o plaćama i drugim naknadama sudija i tužilaca u FBiH (72/05 and
  amendments); the Zakon o sudskoj policiji (19/96, 37/04); the Zakon o pravima izabranih dužnosnika (59/06, 84/08, 9/10).

### Pay of suspended civil servants and employees after 45/10 (MH-1683)

Evidence on whether 45/10 čl. 69 ended the full pay during suspension (Zakon o namještenicima čl. 67, Zakon o državnoj službi čl. 59 st. 3). Read on 2026-12-25; nothing ingested.
PARL = `parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/El_materijali/`.

| Source | Address | What it says |
|---|---|---|
| Izmjene i dopune of the Zakon o državnoj službi, 4/12 čl. 9 | `https://fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/3.html` | Deletes the chapter title 'Plaće i naknade' and čl. 38 to 46; čl. 59 is not touched |
| Audit Office of the FBiH institutions, report on the Federal Administration of Civil Protection for 2020 | `https://www.vrifbih.ba/wp-content/uploads/2021/08/FR_2020_Federalna_uprava_civilne-zastite_20210805-1.pdf` (SHA-256 `81de81ff2789f8a3300faac47601e6ef98bfe97fe73c4dada843b0b9ddebd867`), PDF pp. 10, 23 | Director suspended by the Government on 12. 5. 2020 (30/20), pay went on; only the 20 % supplement for special conditions is questioned |
| Kantonalni sud u Zenici, 43 0 Rs 199721 23 Rsž, 8. 6. 2023 | `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/149584` (SHA-256 `f8d11efad2a07ebd30e07935897af4b2e211feefa1074105293cc5cf4b9c3cf9`), p. 2 | Finds as a fact that a ministry's suspension decision of 19. 7. 2017 gave 'puni iznos svoje osnovne plaće'; the dispute is about dismissal, not that pay |
| Government drafts of a law on civil servants and employees (file dates 2012, 2013) | PARL`Zakon%20o%20drzavnoj%20sluzbi%20i%20namjestenicima.pdf`, `Zakon%20o%20drzavnim%20sluzbenicima%20i%20namjestenicima.pdf`, `Nacrt%20Zakona%20o%20drzavnoj%20sluzbi.pdf` | Pay by a separate law; 'puni iznos plaće' in suspension kept in the part on discipline |
| Press, on the Government's decision and the Agency's statement | `https://avaz.ba/vijesti/bih/569505/sta-pise-u-rjesenju-solak-ce-pod-suspenzijom-primati-punu-placu`; `https://www.faktor.ba/vijest/preventivna-suspenzija-drzavni-sluzbenici-ne-dolaze-na-posao-a-primaju-punu-placu-/12317` (24. 11. 2018) | The decision: 'za vrijeme preventivne suspenzije prima puni iznos plaće'; the Agency: no duty to return the pay after a conviction |

- **Read, no answer**: the bill of 111/12 with its explanation (PARL`Zakon%20o%20placama%20i%20naknadama%20u%20organima%20vlasti.pdf`: čl. 59 and 60 only); the pay rulebook of the Federal Geodetic Administration (fgu.com.ba)
  and one of a Kanton Sarajevo body (vlada.ks.gov.ba), silent on suspension; the Agency's training slides on discipline (18. 5. 2023, hrmis.adsfbih.gov.ba), silent on pay; the pay rulebook of the Prosecutor's Office of Kanton 10
  (`https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/14060`), čl. 10 full pay in suspension, but made under the laws before 45/10; seven audit reports of federal bodies for 2021 to 2025, no suspended employee.
- **Not found**: a judgment of the Vrhovni sud FBiH, the Ustavni sud FBiH or a cantonal court, or a ministry's opinion, that reads čl. 69 on this point; the explanation of the bill of 45/10; anything on a suspended
  namještenik. Only web searches were made: the courts' own decision databases were not searched. **Not read**: the Government's decision in 30/20 itself; a second pay rulebook of the Geodetic Administration (a scan); rec.ba, advokat-prnjavorac.com and sanskimost.gov.ba refuse scripts.

### FBiH law on pay and allowances of police officers (MH-896)

`corpus/fbih/zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-hercegovine`, built by
`scripts/corpus/fbih_civil_service.py` (key `police-pay`). Probed on 2026-12-22.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika FBiH | 45/10 (29. 7. 2010) | `https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/39bos.html` (Croatian `39hrv.html`: the same numbers in every article) |

- **Gazette number** confirmed in the act list of 45/10 and in the register of 2010: the same issue as the law on the bodies of government.
- **Court decision**: U-36/11 (ustavnisudfbih.ba, `open_page_nw.php?l=bs&pid=240`, 17 April 2012): the words of čl. 1 on the cantons and čl. 31–35
  are not contrary to the Constitution. Read in the copy MH-864 fetched the same day; the site did not answer in this session. Of the
  Court's pages MH-864 read (its list above), only pid 232 and 240 name this law.
  **Full text** (MH-1577, 25 December 2026): Službene novine Bosansko-podrinjskog kantona Goražde 9/12 (19. 6. 2012), item 432, pp. 1013–1023, Serbian, Croatian and
  Bosnian, text layer, `https://www.bpkg.gov.ba/media/images/2011/07/novine-09-12.pdf` (SHA-256
  `94b889be5c3a3b59ca3d6fea3050e63b9dee8b4be7541d0bcb93c099ef51d8f3`); the three versions agree on the passages quoted in the notes. The Court's site did not answer
  and the Internet Archive has no copy of pid 240.
- **Read beside it** (MH-1577, not ingested): the ZDK Government's bill for 4/24 with its explanatory note, which cites U-36/11
  (`https://zdk.ba/downloads/send/259-22-sjednica-ix-saziva-skupstine-21-02-2024/1760-05-prijedlog-zakona-o-izmjeni-zakona-o-placama-i-naknadama-policijskih-sluzbenika-zenicko-dobojskog-kantona-skraceni-postupak`).
  Not opened (the servers refused the connection): the Government's bill of 2017 on this law
  (`https://parlamentfbih.gov.ba/dom_naroda/v2/userfiles/file/Materijali%20u%20proceduri_2017/Prijedlog%20zakona%20place_policijski%20sluzbenici%20bos.pdf`) and a court document of the Zeničko-dobojski kanton that a
  search returned (`https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/153435`).
- **Amendment check**: act lists of Službene novine FBiH 2010–2026 (`gazette_toc.py`, read for MH-864 on the same day and searched again
  here for the police), no amending or repealing act; six issues list no act (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). A working group for
  amendments (12/22, 17/22) led to no act.
- **Seen in the act lists, not ingested**: the Government's decisions on the base and its consents to the agreements on it (14/12, 54/12,
  97/13, 33/22, 101/22, 8/24, 7/25, 8/26); their texts in the gazette need a subscription. MH-1836 read 8/24 and 7/25 on the register (section below).
- **Related acts, ingested in MH-977**: the FBiH Zakon o policijskim službenicima (27/05, 70/08, 44/11, 13/18), whose pay provisions čl. 40
  partly ended and to which čl. 2, 16 and 17 refer (next section); the Srednjobosanski kanton police pay law (11/11), which U-36/11 names
  (`corpus/sources/canton-srednjobosanski.md`).

### FBiH law on police officers (MH-977)

`corpus/fbih/zakon-o-policijskim-sluzbenicima-federacije-bosne-i-hercegovine`, built by `scripts/corpus/fbih_police_officers.py` with the edit list
`scripts/corpus/amendments/fbih-zakon-o-policijskim-sluzbenicima-federacije-bosne-i-hercegovine.json` (94 edits). Probed on 2026-12-23.

| Act | Gazette | Text used (`https://fbihvlada.gov.ba/bosanski/zakoni/`) |
|---|---|---|
| Zakon o policijskim službenicima FBiH | 27/05 (4. 5. 2005) | `2005/zakoni/17bos.pdf` (text layer; Croatian `17hrv.pdf` read where the Bosnian left a doubt) |
| Zakon o izmjenama i dopunama | 70/08 (5. 11. 2008) | `2008/zakoni/29bos.htm` |
| Zakon o izmjenama i dopunama | 44/11 (20. 7. 2011) | `2011/zakoni/12bos.html` |
| Zakon o izmjenama i dopunama | 13/18 (21. 2. 2018) | `2018/zakoni/6.htm` |

- **Amendment check**: act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py`), only these four and the pay law 45/10; six issues list
  no act (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). Decisions of the Constitutional Court on this law were not searched.
- The register's texts are the Government's copies, not gazette pages; slips are kept and listed in `meta.json`.

## FBiH laws on representativeness and labour disputes (MH-1000)

`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca` and `corpus/fbih/zakon-o-mirnom-rjesavanju-radnih-sporova`, built by
`scripts/corpus/fbih_labour_relations.py`. Probed on 2026-12-23.

| Act | Gazette | Text used | Compared with (`--compare`) |
|---|---|---|---|
| Zakon o reprezentativnosti sindikata i udruženja poslodavaca | 103/21 (22. 12. 2021) | the Parliament's PDF of the law as adopted, `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon%20o%20repre_%20sindi%20i%20udruz_%20poslod-%20bos.pdf` | the Federal Administration for Inspection Affairs' two copies (fuzip.gov.ba, `/wp-content/uploads/2022/10/Zakon_o_reprezentativnosti_…_103_21.pdf` and `…_103_21-2.pdf`): 'ocijeni' for 'ocjeni' (čl. 11), 'zahtijeva' for 'zahtjeva' (čl. 25), no other word |
| Zakon o mirnom rješavanju radnih sporova | 49/21 (23. 6. 2021) | the same folder, `Zakon%20o%20mirnom%20rjesavanju%20radnih%20sporova%20bos.pdf` | the Government's register page, `https://fbihvlada.gov.ba/bosanski/zakoni/2021/Zakoni/14BOS.htm` (Croatian `14HRV.htm`, not used): the same words but for that page's slips |

- **Government's register 2021**: lists 103/21 with no link to a text; links 49/21 on the server 80.65.161.138, the same path as above.
- **Gazette pages**: not read (subscription).
- **Amendment check**: act lists of Službene novine FBiH 2021–2026 (`gazette_toc.py --match REPREZENTATIVNOST --match "RADNIH SPOROVA"` …): only the
  proclamations, decisions on single trade unions and the Lists of conciliators and arbitrators (76/21, 75/25); 2022/004, 005 not
  conclusive.

## FBiH law on strike (MH-1077)

`corpus/fbih/zakon-o-strajku`, built by `scripts/corpus/fbih_strike.py`. Probed on 2026-12-23.

| Act | Gazette | Text used | Compared with (`--compare`) |
|---|---|---|---|
| Zakon o štrajku | 14/00 (24. 4. 2000) | the Federal Administration for Inspection Affairs' copy, `https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_strajku_sl_novine_fbih_br_14_00-2.pdf` (`…_14_00.pdf`: the same words) | the Government's old register, `https://fbihvlada.gov.ba/bosanski/zakoni/2000/zakoni/14%20b%20o%20strajku.htm` (Croatian `14%20h%20o%20strajku.htm`, not used): no diacritics and paragraphs run together; 'pravo za štrajk' for 'pravo na štrajk' (čl. 5 st. 3) and that page's slips; it shows 'sindikat' where the copy used misprints 'sidnikat' (čl. 13, corrected) |

- **Gazette page**: not read (subscription).
- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py --match ŠTRAJK`): no act amending or repealing it, only a trade
  union's strike rules (54/01, 57/03); issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005
  not conclusive.
- **Brčko District** has a strike law of its own (3/06, seen only as a search result on a commercial site); not in `corpus/`, not read.

## FBiH law on safety at work (MH-1078)

`corpus/fbih/zakon-o-zastiti-na-radu`, built by `scripts/corpus/fbih_labour_relations.py --only zakon-o-zastiti-na-radu`. Probed on 2026-12-23.

- **Text used**: 79/20 (30. 10. 2020), the Parliament's PDF of the law as adopted (text layer),
  `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2020/Zakon%20o%20zastiti%20na%20radu%20%20-%20bosanski%20jezik.pdf`.
  Its list bullets are private-use characters and five compound words lose the hyphen at a line end; both are repaired by the recipe.
- **Compared with** (`--compare`) the Government's 2020 register copy, `https://fbihvlada.gov.ba/bosanski/zakoni/2020/Zakoni/17.htm`
  (Croatian `17h.htm`, not used): the same words but for that page's slips, 'broj' in čl. 92 and 'Federacije BiH' in čl. 93.
- **Gazette pages**: not read (subscription).
- **Amendment check**: act lists of Službene novine FBiH 2020–2026 (`gazette_toc.py --match "ZA[SŠ]TIT[IEU] NA RADU"`): the proclamation,
  the rulebooks 23/21 (two), 34/21, 83/21 (two), 78/23 (two amendments), 42/25 and decisions on the examination commissions; no amending law.
  2022/004, 005 not conclusive.

## FBiH rulebooks under the law on safety at work (MH-1087)

Recipe: `scripts/corpus/fbih_safety_rulebooks.py`. Searched on 2026-12-23. All files are gazette pages with a text layer; the gazette prints
each act in Croatian, Serbian (Cyrillic) and Bosnian, and the Bosnian text is taken.

| Act | Gazette | File | SHA-256 |
|---|---|---|---|
| Pravila o procjeni rizika | 23/21 (24. 3. 2021) | `helpdesk.upfbih.ba/assets/zakonska_regulativa/Pravila20o20procjeni20rizika20FBiH.pdf` | `49b6d7e79d744072a6175b52c976530fb36054deb79d71635895e603d892d327` |
| Pravilnik o … periodičnih pregleda i ispitivanja … | 23/21 | the same folder, `Pravilnik20o20naC48Dinu2C20postupku…FBiH.pdf` | `ee9dad72eabddf1ca49ab49ee60ee0e416a0c18a73cf71f5f3c03733658b440c` |
| Pravilnik o uvjetima … ovlaštene organizacije … | 23/21 | the same folder, `Pravilnik20o20uvjetima20koje…ovlaC5A1tene20organizacije….pdf` | `de57ca410be3a89245b1b63119ad4a886f1012e66765b554b9f0cc439c80d5ca` |
| Pravilnik o načinu i uvjetima obavljanja poslova … kod poslodavca | 34/21 (30. 4. 2021), pp. 11–12 | `feb.ba/wp-content/uploads/2022/06/Pravilnik-o-nacinu-i-uvjetima-….pdf` | `6efceaf5fe54f437a2d412c4d94487fe06f8e0dbd9ad57d4de3cd8e5e43ea610` |
| Pravilnik o sadržaju, programu, načinu i troškovima … | 83/21 (15. 10. 2021) | `pravnapomoc.upfbih.ba/udocs/Pravilnik20o20sadrC5BEaju2C20programu….pdf` | `a577a0561d51a39c29ca72544820c4825e9b22ecdee716d6f1a6c48727c53eed` |
| its amendment | 78/23 (11. 10. 2023), p. 26 | `mup.ks.gov.ba/sites/default/files/2023-11/Pravilnik o izmjenama i dopun Pravilnika o sadržaju , programu itd 78-23.pdf` | `27b45a1f95c396aee3041ae047de3798b79eaa1b229eb9956da4e73904ac5cb5` |
| Pravilnik o uvjetima … radnici za zaštitu na radu … | 83/21 | `okfbih.com/images/preuzimanja/Pravilnik-o-uvjetima.pdf` | `6072ec9bab6c4c889ac99cdc16f0fd694a2d1c9ffbd959c8b84735d7f97029e7` |
| its amendment | 78/23, pp. 28–29 | `mup.ks.gov.ba/sites/default/files/2023-11/Pravilnik o izmjeni id op pravilnika o uvjetima za zaštitu na radu, programu itd 78-23.pdf` | `3c3ea9b4b005e0a3c1784729ddebc22c7157a84fc634601f47a45327b3b1ea73` |
| Pravilnik o upotrebi sredstava i opreme lične zaštite na radu | 42/25 (9. 6. 2025), from p. 55 | `mup.ks.gov.ba/sites/default/files/2025-06/Pravilnik o sredstvima zaštite na radu.pdf` | `274ba5c36077e76f79e8696f7392405b8ff2cf76312174f3fe307d7023fc760d` |

- **Hosts.** Only mup.ks.gov.ba (Kanton Sarajevo ministry of the interior) is a public authority. UPFBiH is the employers' association, okfbih.com the
  FBiH chamber of crafts, feb.ba a private site: used because they hold facsimiles of the gazette pages, not editions of their own. The
  search results give mup.ks.gov.ba files under `/sites/mup.ks.gov.ba/files/`, which returns 404: the path is `/sites/default/files/`.
- **Compared word for word.** 23/21 (three acts) with the copy at basic.com.ba, 34/21 with the copy at fts.ba and the copy at
  basic.com.ba, 83/21 with a second copy of each act (ppp.dws.ba, whose file is byte-identical, and UPFBiH): no difference but hyphens at line ends and two titles cut short.
  42/25 and 78/23 were read in one copy each.
- **Sites tried.** fmrsp.gov.ba (the Ministry) did not answer (it does: MH-1093 below); the Wayback Machine was offline; fuzip.gov.ba has the law and the
  forestry rulebook of 1985 only.
- **Amendment check.** Act lists of Službene novine FBiH 2020–2026 (`gazette_toc.py --gazette fbih --match PRAVIL --body "RADA I SOCIJALNE"`):
  only 78/23 (two). 2022/004, 005 not conclusive.
- **Found but not ingested.** 24/21 (shortening of working time on jobs with increased risk), 9/23 (assignment to jobs with increased risk and
  medical examinations; reports on injuries and occupational diseases), at UPFBiH, in the folder above; 29/25 (amendment of the first
  9/23) and 91/26 (Pravilnik o listi profesionalnih bolesti), seen in the act lists only.
- **Annexes.** Prilozi 1–3 of 42/25 are JPEG scans of 1241 × 1754 pixels inside the PDF (Bosnian from page 34 of the file), legible but
  without a text layer. 78/23 replaces both examination programmes; page 27 of the issue (the rest of the Bosnian one) was not in these
  files. Both gaps are closed in MH-1093, next section.

## FBiH rulebooks on safety at work: annexes and examination programmes (MH-1093)

Searched on 2026-12-23. The Ministry's page `https://fmrsp.gov.ba/zakon-o-zastiti-na-radu` links scans of the gazette pages (no text layer):

| Text | Gazette | File (`https://api.fmrsp.gov.ba/files/…`) | SHA-256 |
|---|---|---|---|
| 42/25 with Prilozi 1–3, Bosnian | 42/25, pp. 85–112 (annexes pp. 88–112) | `69f5eb84-6591-4a45-8346-c92628032750` | `226207a5fde223e555f1466455471d332cb6bf83b86d48b5739b0ed76b1a3559` |
| amendment of the rulebook on the examination for professional safety work, with its programme | 78/23, pp. 26–28 | `5bf25349-3551-47e7-bfe5-68b7a9a9acd7` | `f715ee1776fa6054a7acf374f27cd29e9c558eb6463a479bf948e35345e595a3` |
| amendment of the rulebook on workers of authorised organisations, with its programme | 78/23, pp. 31–32 | `a8ff7330-34ba-40a9-94b3-002df4bcc662` | `0a3fac1c8cd1c82e6b354eea905dbe7831cc04cc98839399284e99ca24d55826` |

- **No text layer.** No copy of the 42/25 annexes with one was found; the UPFBiH copy is Croatian and has them as images too. The Ministry's scan
  (1653 × 2338 pixels a page) is sharper than the mup.ks.gov.ba one and was used.
- **Transcribed by hand** from the page images into `scripts/corpus/transcribed/fbih-…-42-25-prilozi.txt` and two `…-78-23.txt`, which the
  recipe reads. Misprints are kept ('elektrcitet' in Prilog 1).
- **Checked.** Annexes: every page read against the image, and the words compared with OCR (Tesseract, `bos`) of both scans; what differed was
  OCR noise. The turned column headers of p. 89 are garbled in both OCR texts, so they rest on reading alone. Programmes: compared with OCR of
  the scans and with the Ministry's web text (`fmrsp.gov.ba/program-polaganja-strucnog-ispita`, Croatian wording, and
  `…/program-polaganja-strucnog-ispita_strucna-lica-u-ovlastenim-organizacijama`): only OCR noise, 'broj'/'broj:' and Croatian word forms.
- **fmrsp.gov.ba answers** (the row on the Parliament of FBiH in `SOURCES.md`, kept word for word, still says it does not), but leaves out the intermediate certificate, so plain `curl` fails on verification. Give curl a CA bundle
  with the public Sectigo intermediate added (`--cacert`); do not turn verification off.

## FBiH rulebooks on jobs with increased risk and on injury reports (MH-1092)

Recipe: `scripts/corpus/fbih_increased_risk.py`. Searched on 2026-12-23. The gazette files have a text layer, Bosnian text.

| Act | Gazette | File | SHA-256 |
|---|---|---|---|
| Pravilnik o postupku skraćivanja radnog vremena … | 24/21 (26. 3. 2021) | `helpdesk.upfbih.ba/assets/zakonska_regulativa/Pravilnik20o20postupku20skraC487ivanja…rizikom.pdf` | `6ac59b9f9f18472fd81fc1c3a850f8c76c5230e8569b8cdfbf2869fdbff733a4` |
| Pravilnik o postupku raspoređivanja … i ljekarskih pregleda … | 9/23 (8. 2. 2023), from p. 85 | `helpdesk.upfbih.ba/assets/zakonska_regulativa/Pravilnik20o20postupku20rasporeC491ivanja…2092023.pdf` | `2e0d39c202ec94050439cea33ff671dac7a7facf186229aacbaf422465e57cff` |
| Pravilnik o sadržaju i načinu podnošenja izvještaja … | 9/23 | `helpdesk.upfbih.ba/assets/zakonska_regulativa/Pravilnik20o20sadrC5BEaju20i20naC48Dinu…oboljenju.pdf` | `28fbdaa3b6e09fb88abbe982e7a3bb8f4bca0fe0eb3fbfccab22ceefcc3362a9` |
| amendment of the second (čl. 11 st. 3) | 29/25 (18. 4. 2025) | `akta.ba/legislativa/190237/…` (HTML page, changes with the site's news lists) | — |

- **Hosts.** UPFBiH is the employers' association, used because it holds facsimiles of the gazette pages. Akta.ba is a news portal that printed the whole
  text of 29/25 (two articles) and names the gazette as its source. MH-1097 (next section) found the gazette page and read the same words.
- **Not found: 91/26** (18. 11. 2026, Pravilnik o listi profesionalnih bolesti, act no. 1900 of the issue). The Chamber of Notaries' extract of the issue
  (`notaribih.ba/content/9bac01f0-f1a4-498c-b344-2e53d7420c7d`, for the notaries' tariff) ends on its first page, in the Croatian text: only čl. 1 and čl. 2 can be read. They
  repeat čl. 1 and 2 of 45/19 with the pension law cited to 6/26. Akta.ba (`/legislativa/210310/`) has it for subscribers only; not opened.
- **The earlier list**, 45/19 (28. 6. 2019), is at UPFBiH (`Pravilnik20o20listi20profesionalnih20bolesti20452019.pdf`) and pfsa.unsa.ba, amended by 92/20
  (18. 12. 2020). Not ingested: 91/26 has the same title and probably replaces it, but its final article was not read.
- **Sites tried.** sluzbenilist.ba (the PDFs of 29/25 and 91/26 need a login), cms-web.emedit.ba (a copy of the Ministry's site: timed out),
  fmrsp.gov.ba (certificate not verified, not opened), paragraf.ba (404 for the list; its consolidated text of 9/23 was not used).
- **Amendment check.** Act lists of Službene novine FBiH 2020–2026 (`gazette_toc.py --gazette fbih`, titles with 'profesionaln', 'povećan', 'povreda',
  'skraćivanj'): only 29/25 for these acts. 2022/004 and 005 not conclusive.

## FBiH list of occupational diseases (91/26) and the gazette page of 29/25 (MH-1097)

Second search, after MH-1092; on 2026-12-23. It updates the row of the Pravilnik o listi profesionalnih bolesti in the table of pension bylaws above.

- **29/25 found.** The Federal Ministry of Labour and Social Policy lists it on `https://fmrsp.gov.ba/zakon-o-zastiti-na-radu`, file
  `https://api.fmrsp.gov.ba/files/d4940a49-8f22-4127-8997-1d61fe1c2193` (SHA-256 `27968d5ff709755dbc813a2a215a4852f73851ba56611bacb2e88f93083516c2`): a scan
  without a text layer of Službene novine FBiH 29/25 (18. 4. 2025), pp. 36–37, act no. 736. Read by eye: the Bosnian text of čl. 1 (the new čl. 11
  st. 3 of the rulebook 9/23) has the same words as the Akta.ba page used by MH-1092; čl. 2: in force on the day after publication.
- **91/26 not found** (18. 11. 2026, act no. 1900). Only čl. 1 and 2 can be read, in Croatian, on the last page of the Chamber of Notaries' extract
  (`notaribih.ba/content/9bac01f0-f1a4-498c-b344-2e53d7420c7d`). Looked at without result: the Ministry's pages on pension law
  (`/zakon-o-penzijskom-i-invalidskom-osguranju--podzakonski-akti`: the law, its amendments of 2021 and 2022, one other rulebook) and on safety at
  work, and its news (to 15. 12. 2026); the search of the Pension Institute (fzmiopio.ba), the Public Health Institute (zzjzfbih.ba) and the
  Inspection Administration (fuzip.gov.ba); UPFBiH's two lists of regulations (still 45/19); the Wayback Machine for fmrsp.gov.ba; web searches.
  Paragraf's archive of the gazette gives the title only. Cantonal sites were covered by the web searches alone.
- **45/19 with 92/20 not ingested (decision).** 91/26 has the same title and legal basis (čl. 51 of the pension law, one regulation on the list) and
  the same čl. 1 and 2, so it probably ends 45/19; its final article was not read. The norms of a list probably no longer in force would give
  findings on a dead text. If a case needs the earlier list: 45/19 (28. 6. 2019) is at UPFBiH (`Pravilnik20o20listi20profesionalnih20bolesti20452019.pdf`,
  text layer, SHA-256 `2b206e5d8f2d8df725d6913be5da012acde3b1b6ce0eea2f85178f58c5613646`), 92/20 (item 41.a, COVID-19) at
  `akta.ba/legislativa/pravilnik-o-dopuni-pravilnika-o-listi-profesionalnih-bolesti/128479`.
- **Look again** on the Ministry's pension page above: it adds acts late (29/25 of April 2025 was posted on 27. 6. 2025).
- **Looked again on 2026-12-23 (MH-1102):** 91/26 is not on that page (the same four files, all dated 24. 10. 2024) nor on the one on safety at work.
- **How to open fmrsp.gov.ba** (`corpus/SOURCES.md` still says it does not answer). The server leaves out its intermediate certificate, so a client
  reports 'unable to get local issuer certificate'. Verification stays on: download the intermediate that the certificate names
  (`http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt`), check it with `openssl verify`, and give curl the system roots with it
  added (`--cacert`). The acts are under `/oblastrada-zastite-na-radu-i-zaposljavanja`, `/oblast-mirovinskog-i-invalidskog-osiguranja` and
  `/oblast-socijalne-zastite`, one page per law with its bylaws; the data embedded in a page gives each file's `fileId`, served at
  `https://api.fmrsp.gov.ba/files/<fileId>`.

## FBiH: base for police salaries, 2024 to 2026 (MH-1836)

Recipe: `scripts/corpus/fbih_police_pay_base.py`. Probed on 2026-12-25. `fbihvlada.gov.ba` answered every request with a page that asks for a browser ("One moment, please..."); it was not worked around.
The register's pages were read from the Internet Archive, each `source_urls` entry naming the snapshot.

| Act | Gazette | Register page (`https://fbihvlada.gov.ba/bs/…`) | Status |
|---|---|---|---|
| Consent with the agreement on the base, 425 KM (26. 1. 2024) | 8/24 (31. 1. 2024) | `64-odluka-o-davanju-saglasnosti-na-sporazum-o-osnovici-za-obracun-placa-policijskih-sluzbenika` | **Ingested** |
| Consent with the agreement for 2025 (30. 1. 2025) | 7/25 (31. 1. 2025) | `31-odluka-o-davanju-saglasnosti-na-sporazum-o-osnovici-za-obracun-placa-policijskih-sluzbenika` | **Ingested**; the agreement is left out, also on the Croatian page |
| Law on the execution of the budget for 2025 (base 480 KM, čl. 18) | 7/25 | `3-zakon-o-izvrsenju-budzeta-federacije-bosne-i-hercegovine-za-2025-godinu` | **Ingested**, all norms (MH-1843) |
| Law on the execution of the budget for 2026 (base 540 KM, čl. 19) | 6/26 (24. 1. 2026) | see `meta.json` | **Ingested**, the same |
| Consent with the agreement for 2026 | 8/26 | none found in the Archive | **Not found**; the Government's report of its 278th urgent session (28. 1. 2026) names 540 KM |
| Agreements for 2022 (346,50 KM) and 2023 (385 KM) | 33/22, 101/22 | `848-…-na-sporazum-o-osnovici-i-bodu-za-obracun-placa-policijskih-sluzbenika` (101/22) | Read, not ingested: before the cantonal bases in `corpus/` |
| Federal police collective agreement and its annex | 13/25, 19/26 | none found | **Not found** as texts |

- **Comparison**: the numbers of every article of the 2025 law agree with the register's Croatian page, those of the 2026 law with the Serbian page (snapshots of 24. 11. 2025 and 12. 4. 2026).
- **Amendment check**: act lists of 2025 and 2026 (100 issues each, `gazette_toc.py`): no act amending either budget law; no later consent on the police base. Issues 4/22 and 5/22 list no act.
- **Average net salary**: the Federal Institute for Statistics answers the runner; monthly releases at `https://fzs.ba/wp-content/uploads/YYYY/MM/8.1.<month>.pdf` (text layer), about six weeks after the month. Statistics,
  not ingested; the figures used are in `documentation/leads/mh-1836-federal-police-pay-base.md`.
