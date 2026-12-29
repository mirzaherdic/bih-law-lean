# Sources: Bosnia and Herzegovina (state): criminal law

Part of `corpus/sources/state.md`, which names the other parts.

## Misdemeanour bylaws (MH-2840)

State and FBiH bylaws on the misdemeanour record, the register of fines, the forms and *ne bis in idem*, read on 2026-12-29. Recipe: `scripts/corpus/misdemeanour_bylaws.py`. The list came from MH-99 (`fbih--criminal-law-and-registers.md`) and MH-2788.

| Act | Gazette | Status |
|---|---|---|
| State: rulebook on the misdemeanour record | 43/18 (`/page/akt/L5Hz07OxZQ0=`) | **Ingested**: 14 articles, forms 1 to 8 (they ask for reasons, fix what a certificate holds and say who gets deleted data) |
| The rulebook of the same title | 25/09 | Not ingested: repealed by 43/18 čl. 13. Copy: `mup.ks.gov.ba/propisi_svi`, page 9 of the list |
| State: rulebook on the form of the request to open proceedings | 5/10 (`8W9Eeuw5avw=`: Croatian edition; Bosnian text in the issue's free PDF) | **Ingested**: 6 articles. The form holds no rule |
| State: instruction of the Indirect Taxation Authority on *ne bis in idem* | 66/21 (`zYW7ra5SWds=`) | **Ingested**: 13 articles. Not made under the misdemeanour law, but it says when the Authority may open misdemeanour proceedings. The form of the notice holds no rule |
| The instruction of the same title | 64/16 (`cTSIcqenYMU=`) | Not ingested, read whole: repealed by 66/21 čl. 12 (notice within 10 days, now 15) |
| FBiH: rulebook on the form of the request | 105/14 | **Ingested**: 6 articles, gazette page on `mup.ks.gov.ba/propisi_svi` (page 11 of the list). The form holds no rule |
| FBiH: the rulebook of the same title | 15/14 (the same list) | Not ingested, read whole: made under čl. 41 of the law 31/06, replaced in substance by 105/14, which does not repeal it in words |
| FBiH: rulebook on the misdemeanour record | 50/07 | Not ingested, read whole; see below. Copy, not a gazette page: `web.archive.org/web/20220806170123id_/http://mup.ks.gov.ba/sites/mup.ks.gov.ba/files/pravilnik_o_sadrzaju_i_nacinu_vodenja_prekrsajne_evidencije_50-07.pdf` |
| FBiH: its amendment | 44/08 | **Unavailable** |
| FBiH: instruction on entering data in the register of fines | 80/07 | **Unavailable** from an official source; a commercial site (podaci.net) shows a text, not used |
| FBiH: rulebook on the police warning | 90/15 (`mup.ks.gov.ba/propisi_svi`, page 10 of the list) | Not ingested here: čl. 1 implements the FBiH law on children and juveniles in criminal proceedings (7/14, now 74/20). Lead for MH-2829 |

- **Do the FBiH rulebooks of 2007 and 2008 still apply?** The law 63/14 ends the law 31/06 (čl. 113 st. 1) and no provision of čl. 109 to 114 keeps the acts made under it. Čl. 99 st. 5 has the Minister of the Interior make a new act on the record, čl. 102 st. 3 the Ministry one on entering fines within three months.
  The act lists of 2014 to 2026 show neither. So 50/07 and 80/07 rest on an ended law; whether practice still follows them was not found. Their articles cite 31/06 throughout. Without 44/08 the last text of 50/07 is unknown too, so nothing of it may be cited.
- **Searched for 44/08 and 80/07**: sluzbenilist.ba (titles only; the issue PDFs of 50/07, 80/07, 44/08, 15/14, 105/14 and 90/15 need a login); the list of the Ministry of the Interior of Kanton Sarajevo (15 pages, of which pages 2 and 3 did not answer); the Wayback Machine's files of
  mup.ks.gov.ba, fmup.gov.ba and fmp.gov.ba, by file name; web searches by title and number.
- **Amendment check**: act lists of Službeni glasnik BiH 2009–2026 and Službene novine FBiH 2006–2026, patterns PREKRŠAJ, NOVČANIH KAZN, NE BIS IN IDEM, POLICIJSK… UPOZOR, all issues read. They show nothing later on these acts. The lists of these issues are empty (not checked further):
  BiH 2013: 16, 81; 2014: 33, 91; 2015: 15, 47, 49, 64, 66; 2016: 1, 15, 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 44, 73; 2019: 18, 31, 38, 40, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88;
  2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. FBiH 2012: 72; 2018: 90; 2019: 59, 61; 2022: 4, 5.
- **Access**: sluzbenilist.ba and mup.ks.gov.ba refuse connections for minutes at a time; repeat. The links of `mup.ks.gov.ba` that search engines show (`/sites/mup.ks.gov.ba/files/…`) answer 404, those of the list (`/sites/default/files/…`) work.

## Criminal code of BiH (MH-2313)

`scripts/corpus/state_criminal_code.py` (`--offline` uses `raw/`), edits in `scripts/corpus/amendments/state-krivicni-zakon-bosne-i-hercegovine.json`. Copies of the Prosecutor's Office of BiH, `https://tuzilastvobih.gov.ba/files/docs/` (each URL in `meta.json`).

| Text | File | Use |
|---|---|---|
| 37/03 (22. 11. 2003), law of the Parliamentary Assembly | `Krivicni_zakon_37_03_-_bos.pdf` | The base. It carries the corrections of 32/03 |
| 3/03, law enacted by the High Representative's decision 101/03; 32/03 (28. 10. 2003), its correction | `Krivicni_zakon_3_03_-_bos.pdf`, `Krivicni_zakon_ispravka_32_03_-_bos.pdf` | Compared with the base |
| 54/04, 61/04, 30/05, 53/06, 55/06, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23 | one PDF each; from 47/14 on, 35/18 excepted, gazette pages | Applied; every inserted text found in the act's page |
| 32/07 | not found | The consolidated text says it adopts 54/04, which is applied |
| Unofficial consolidated text (May 2023, to 31/23) | parlament.ba, law 1202 | Every number compared. It stands on the uncorrected 3/03, so it is not the base |

- **Amendment check**: act lists of Službeni glasnik BiH 2003–2026 (`gazette_toc.py --gazette bih`): every amending act in the table is there, 32/07 as 'Zakon o usvajanju Zakona o izmjenama i dopunama Krivičnog zakona', and no other. The lists print some decisions of the High Representative without a title (so 31/23 and 47/23 are not found by a title search): the free PDF editions of 49/11, 22/22, 12/23, 24/24 and 44/25 were searched too and do not amend the code. Unchecked, because the page lists no act and gives no readable edition: since 47/23 the issues 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26 (89/23 and 80/25 open with the customs tariff and are scans after that). Earlier gaps do not matter: 47/23 cites the amendments before it.
- **The register's list was wrong**: 8/17 and 81/23 are decisions on the commission that monitors prisons, not amendments; 31/23 (decision 10/23 of the High Representative, čl. 219b) and 47/23 (decision 13/23, čl. 156, 203a, 239, in force on 2. 7. 2023) were missing.
- **Not read**: judgments of the Constitutional Court of BiH and the Court of BiH on this law; the gazette pages of 37/03 to 8/10 (the Prosecutor's copies are retyped).

## International legal assistance and the Rome Statute (MH-2822)

`scripts/corpus/state_criminal_cooperation.py` (`--offline` uses `raw/`, `--compare` the other copies), edits in `scripts/corpus/amendments/state-zakon-o-medjunarodnoj-pravnoj-pomoci-u-krivicnim-stvarima.json`.

| Text | File | Use |
|---|---|---|
| 53/09 (7. 7. 2009), Zakon o međunarodnoj pravnoj pomoći u krivičnim stvarima | Prosecutor's Office of BiH, `tuzilastvobih.gov.ba/files/docs/Zakon_o_medjunarodnoj_pravnoj_pomoci_53_09_bos.pdf` | **Ingested**, the base |
| 58/13 (23. 7. 2013), its amending law | act page `sluzbenilist.ba/page/akt/3Lshtd1ntvI=`; the same words in the Office's `novi_zakoni/Zakon_o_medjunarodnoj_pravnoj_pomoci_u_krivicnim_stvarima-izmjene.bos.pdf` (the Serbian end, the Bosnian and a Croatian text in one file) | Applied; every inserted text found in the act page |
| 84/09 (27. 10. 2009), Zakon o primjeni Rimskog statuta Međunarodnog krivičnog suda i saradnji s Međunarodnim krivičnim sudom | the Office's `Zakon_o_primjeni_Rimskog_statuta_…_84_09_bos.pdf` | **Ingested** |
| Croatian and Serbian copies of both laws (`…_hrv.pdf`, `…_srp.pdf`; the list with `&jezik=h` and `&jezik=s`) | the same folder; the Serbian 53/09 is in a Cyrillic YU font | Articles, labels and numbers compared: the same, but for numbers in words |

- **Amendment check**: act lists of Službeni glasnik BiH 2009–2026 (`gazette_toc.py --gazette bih`): 58/13 and no other. parlament.ba (law 684) gives no gazette number for it. The issues whose page lists no act are named in `meta.json`.
- **Not read**: the gazette pages of 53/09 and 84/09 (no act page, no free issue PDF). No consolidated text was looked for beyond the Office's library.
- **Not in the corpus**: the Rome Statute (Međunarodni ugovori 2/02) and the instructions and forms of the Minister of Justice and the Ministry of Security under čl. 4, 29, 94, 95 and 96.

## Witness protection and cases transferred from the ICTY (MH-2821)

`scripts/corpus/state_witnesses.py` (`--offline` uses `raw/`, `--compare` lists the differences from the texts only compared), edits in `scripts/corpus/amendments/state-zakon-o-zastiti-svjedoka-….json` and `state-zakon-o-ustupanju-predmeta-….json`. Library of the Prosecutor's Office of BiH, `https://tuzilastvobih.gov.ba/?opcija=sadrzaj&kat=4&id=40` (each URL in `meta.json`).

| Act | Text | Use |
|---|---|---|
| Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka | 21/03 (24. 7. 2003), law of the Parliamentary Assembly, Latin YU font | The base; 61/04 amends it by name |
| | 3/03 (10. 2. 2003), the same law enacted by the High Representative's decision 102/03 | Compared: capital letters and single words only |
| | 61/04 (29. 12. 2004), 55/05 (15. 8. 2005, correction: čl. 19 '13' reads '14') | Applied |
| | Unofficial consolidated text | Compared |
| Zakon o programu zaštite svjedoka u BiH | 36/14 (12. 5. 2014): parlament.ba, law 651; gazette pages at the Prosecutor's Office (`files/docs/novi_zakoni/`) | The first is split, the second compared: the same words. Neither has a čl. 26 |
| | 29/04 (28. 6. 2004), the earlier law | Repealed by 36/14 čl. 27; not ingested |
| Zakon o ustupanju predmeta … | 61/04 (29. 12. 2004) | The base |
| | 46/06 (19. 6. 2006, the High Representative's decision 16/06), 53/06 (13. 7. 2006) | Applied |
| | 76/06 (25. 9. 2006), law adopting 46/06 | Read; no change of text |
| | Unofficial consolidated text | Compared: the same words |

- **Amendment check**: the act lists of Službeni glasnik BiH 2003–2026 (`gazette_toc.py --gazette bih`, titles with 'SVJEDOK', 'SVEDOK', 'USTUPANJU PREDMETA') confirm every number and date above and show no other amendment. On 2026-12-29 www.sluzbenilist.ba refused connections from the runner; the lists were read from the pages other sessions had cached the same day. Unchecked, because the page lists no act and the PDF edition is not conclusive: 17, 25/07; 16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58, 67, 71/19; 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26. A decision the list prints without a title would not be found either.
- **Seen, not ingested**: the Council of Ministers' decisions appointing the Commission for the programme (52/15, 20/16, 14/17, 23/22, 21/23, 56/26), appointments without rules; the decision adopting the rules on the protection of victims of trafficking who are citizens of BiH (66/07), outside this issue. The rulebooks of the director of SIPA under 36/14 (čl. 9, 11, 15, 25) were not searched for.
- **Not read**: the gazette pages of 3/03 to 76/06 (the Prosecutor's copies are retyped or pasted); court decisions on these laws.

## Pardon; free legal aid with its bylaws (MH-2884)

`scripts/corpus/state_legal_aid.py` (`--offline` uses `raw/`), edits in `scripts/corpus/amendments/state-pravilnik-o-nacinu-prijave-….json`. The texts were found by MH-2828 (`several--legal-aid.md`).

| Act | Text | Use |
|---|---|---|
| Zakon Bosne i Hercegovine o pomilovanju 93/05 (30. 12. 2005) | Ministry of Justice, PDF with a text layer, Wayback Machine copy of 10. 12. 2023 (`web.archive.org/web/20231210083126id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/default.aspx?id=2031&langTag=bs-BA`), SHA-256 `6262a5832775f5c3c4de3c2887bd0ee03c0f237ac1343ca2ca3163fd0d8543a9` (checked by the recipe) | **Ingested**, 23 articles |
| Zakon o pružanju besplatne pravne pomoći 83/16 (4. 11. 2016) | act page `swszK4T5D5Y=` | **Ingested**, 48 articles |
| Rulebook on the records 43/18 (26. 6. 2018) | `pxwTMohz4nh78h77pJ4T4=` | **Ingested**, 6 articles |
| Rulebook on the forms 43/18 | `jrbkKWMh4Qg=`; its ten images are the five forms | **Ingested**, 10 articles and the forms, transcribed by hand |
| Rulebook on the list of providers 17/19 (5. 3. 2019) with 29/25 (20. 5. 2025) | `HxFaY4erzBE=`, `VMD55WtNW7g=` | **Ingested**, 11 articles, 29/25 applied |
| Decision on the tariff and costs in criminal proceedings 25/19 (2. 4. 2019) | `ikQ1PoHCjL0=` | **Ingested**, 12 articles |

- **Act pages against the gazette**: each act of 2016 to 2025 was compared from its first to its last line with the free PDF of its issue. Five places were typed differently on the page (four in the rulebook on the records, one in 17/19); the PDF is followed (`PRINTED` in the recipe). A page can drop a paragraph number, which a search line by line does not show.
- **Amendment check**: act lists of Službeni glasnik BiH 2005–2026 (`gazette_toc.py --gazette bih`, patterns POMILOVANJ, PRAVNE POMO, PRAVNU POMO, ADVOKAT and the like): 29/25 and no other amendment. Beside them only decisions pardoning single persons (the last found is 87/16) and the decisions on the pay of the pardon commission's members (96/09, 90/16; not ingested, no rule on pardon).
  Issues whose page lists no act and whose PDF is not conclusive: 17, 25/07; 16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58, 67, 71/19; 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26.
- **Not read**: the gazette page of 93/05 (no act page, no free PDF); the rulebook on the staff of the legal aid office (83/16 čl. 9), which the lists do not show; court decisions on these laws.
- **Access**: on 2026-12-29 the Wayback Machine sent now an HTML page 'Temporarily Offline', now error 503; repeat.

## Prison and detention: house rules, discipline, classification, use of force (MH-2905)

`scripts/corpus/state_prison_bylaws.py` (`--offline` uses `raw/`; the acts and their notes are in `state_prison_bylaws_notes.py`), edits in `scripts/corpus/amendments/state-<slug>.json`. The texts were found by MH-2829 (`several--criminal-bylaws.md`). Pages: `http://www.sluzbenilist.ba/page/akt/<id>`.

| Act | Act page | Use |
|---|---|---|
| House rules 15/20 (28. 2. 2020) | `Ld2mkuHDeMg=` | **Ingested**, 131 articles with the amendments |
| 65/20 (16. 10. 2020), 19/21 (26. 3. 2021), 50/25 (22. 8. 2025) | `yhAk7SGFm78=`, `LbVgztz5k76kjn45h9gztz5k76kjn45hmohz4nh78h77ohz4nh78h77x4=`, `gztz5k76kjn45hMBnMiXagp0=` | applied (108 edits), except 19/21 čl. 19 st. 1 |
| Discipline 22/23 (31. 3. 2023) with 50/23 (18. 7. 2023) | `o8Evb3r6Rjo=`, `TnP2sgztz5k76kjn45hfbUUY=` | **Ingested**, 48 articles, 50/23 applied |
| Classification 28/21 (7. 5. 2021) | `ohz4nh78h77vr85vvBPohz4nh78h77I=`; its eleven images are the nine forms | **Ingested**, 24 articles and the forms, transcribed by hand |
| Use of force 28/21 with 85/26 (27. 11. 2026) | `auE2UUD9geY=`, `4wLGvx6XCsw=` | **Ingested**, 84 articles, 85/26 applied |

- **Act pages against the gazette**: every line of the nine pages was looked up in the free PDF of its issue. Six places were typed differently; the PDF is followed (`PRINTED` in the recipe). The page of 19/21 leaves out the heading 'Član 5.', which the PDF prints.
- **Amendment check**: act lists of Službeni glasnik BiH 2020 to 89/26 (`gazette_toc.py --gazette bih`, patterns SANKCIJ, PRITVOR, ZATVOR, OSUĐEN), read 2026-12-29: the amendments above and no other, no repeal. Issues whose page lists no act and whose PDF is not conclusive: 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26.
- **Unavailable**: the telephone number form of house rules čl. 40a, a part of the rulebook that neither the act page (in three languages) nor the text of the PDF of 65/20 has.
- **Not read**: the rulebook 20/05, 56/21, whose chapters IV and V 22/23 čl. 47 ended (its other chapters, on clothing and food, may still be in force); court decisions and inspection reports on these acts.

## Bylaws on assignment to prisons, pay, work for the common good, security measures, testing and detainees' money (MH-2906)

`scripts/corpus/state_sanctions_bylaws.py` (`--offline` uses `raw/`). The texts were found by MH-2829 (`several--criminal-bylaws.md`). All are act pages, `sluzbenilist.ba/page/akt/<id>`.

| Act | Text | Use |
|---|---|---|
| Criteria for assignment to prisons 103/12 (25. 12. 2012) | `JCx1m3pMCuQ=` | **Ingested**, 30 articles |
| Pay for the work of detainees and prisoners 8/25 (18. 2. 2025) | `zux6F3Yohz4nh78h773m4=` | **Ingested**, 24 articles |
| Work for the common good at liberty, consolidated 97/15 (21. 12. 2015) | `t3JrZJMWgztz5k76kjn45hjo=` | **Ingested**, 45 articles. 18/06, 43/10 and 18/14, which it takes in, were not compared |
| Security measures of psychiatric and addiction treatment, consolidated 20/12 (13. 3. 2012) | `de7rPIY4jHM=` | **Ingested**, 90 articles. 65/05, 58/10 and 2/11, which it takes in, were not compared |
| Testing for infections and drugs 73/13 (23. 9. 2013) | `dyvohz4nh78h77bFvJhhc=`; its three images are the record | **Ingested**, 9 articles and the record, transcribed by hand |
| Instruction on the cash desk of detainees' deposits 35/10 (3. 5. 2010) | `XYEBxkIjYh0=` | **Ingested**, 21 points |

- **Act pages against the gazette**: every line, and every join between two lines, was looked up in the free PDF of the issue. The page of 73/13 numbers the paragraphs of čl. 3 wrongly and has four slips more, that of 8/25 one word; the PDF is followed (`PRINTED` in the recipe). The PDF of 35/10 is in a Latin YU font. The PDF holds
  three editions, so a word that only the Croatian one prints would pass the search line by line.
- **Amendment check**: act lists of Službeni glasnik BiH 2010–2026, to 89/26 (`gazette_toc.py --gazette bih`, patterns for sanctions, prison, detention, convicts, common good, psychiatric, addiction, testing, deposit, cash desk, security measures): no act that amends or repeals any of the six.
  Searched for a repealing clause, none of which names one of the six: 15/20, 65/20, 19/21 and 50/25 (house rules), 22/23 and 50/23 (discipline), 28/21 (classification; use of force), 85/26.
  Issues whose page lists no act and whose PDF is not conclusive: 16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58, 67, 71/19; 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26.
- **Not ingested**: fees of the commissioners 6/16, their choice 54/07 and 41/10, the instruction on the register of convicts (41/10), left out by MH-2829 or without a rule on rights; the director's rulebook on the jobs of prisoners (8/25 čl. 22), an internal act the lists do not show.
- **Not read**: court decisions on these acts.

## Costs of criminal procedure, DNA samples, prisoners' complaints (MH-2907)

`scripts/corpus/state_criminal_bylaws.py` (`--offline` uses `raw/`), notes and SHA-256 of each file in `state_criminal_bylaws_notes.json`, edits in `scripts/corpus/amendments/state-odluka-o-naknadi-troskova-….json`. The sources were found by MH-2829 (`several--criminal-bylaws.md`).

| Act | Text | Use |
|---|---|---|
| Decision on costs 44/05 (5. 7. 2005) | Ministry of Justice, PDF with a text layer, Wayback Machine capture 20180712211949 of `http://www.mpr.gov.ba:80/biblioteka/podzakonski_akti/44_05_BJ_Odluka%20o%20troskovima%20ZKP.pdf` (the captures to 2026 hold the same file) | **Ingested**, 38 articles |
| its amendments 62/10, 80/12, 90/24 | act pages `gLPQQDWTYig=`, `WWOv2A6MsQA=`, `ohz4nh78h77ohz4nh78h77QDQtoXZohz4nh78h77g=` | Applied by us, 6 edits |
| Rulebook on DNA samples 35/07 (14. 5. 2007) | the Ministry's PDF, capture 20080908062436 | **Ingested**, 13 articles |
| Rulebook on requests and complaints 42/05 (28. 6. 2005) | the Ministry's PDF, capture 20081119033234 | **Ingested**, 21 articles |

- **Act pages against the gazette**: every line of the three amendments was found in the free PDF of its issue. That of 62/10 is in the Latin YU font (`yu_font.decode`).
- **The base texts are copies**, not gazette pages: 2005 and 2007 have no act pages on sluzbenilist.ba. The copies of 35/07 and 42/05 leave out the enacting words, number, day and signature.
- **Amendment check**: act lists of Službeni glasnik BiH 2005–2026 (`gazette_toc.py --gazette bih`, words KRIVIČNOG or KAZNENOG POSTUPKA, DEZOKSI, DNK, MOLBI, BIOLOŠK, PODNESAKA): the three amendments and no other act on these subjects.
  Issues whose page lists no act and whose PDF is not conclusive are those named for MH-2884 above (17, 25/07 to 1, 5/26), the same for this search. 44/05, 35/07 and 42/05 may have been changed in one of them. 1/23 has the forms for certificates that no criminal proceedings are running, which are not a change of these acts.
- **Access**: www.sluzbenilist.ba now redirects http to https; the archive answered on the first request.
