# Sources: Srednjobosanski kanton: the budget laws, appeals against the administration, the working bodies, the law on pay and fees and its bylaws, police allowances

Part of `corpus/sources/canton-srednjobosanski.md`, which names the other parts; moved here word for word.

## Srednjobosanski kanton: laws on the execution of the budget, 2024 to 2026 (MH-1842)

Recipe: `scripts/corpus/sbk_budget_execution.py`. Files: whole issues on `https://www.sbk-ksb.gov.ba/` (each `source_urls` entry). The site answered on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Budget execution law for 2024 (385 KM) | 1/24 (16. 1. 2024) | **Ingested** |
| Amendments: 410 KM from 1. 7. 2024 | 8/24 (item 867; the file is named `Binder1-sl Novine - B-H-S.pdf`, its masthead reads 'Broj 8') | **Applied** |
| Budget execution law for 2025 (425 KM) | 1/25 (6. 1. 2025) | **Ingested** |
| Amendments; the second: 460 KM from 1. 7. 2025 | 7/25 (item 784), 9/25 (item 910) | **Applied** |
| Budget execution law for 2026 (480 KM) | 1/26 (5. 1. 2026) | **Ingested** |
| Correction of čl. 21 st. 7; amendments: 500 KM from 1. 7. 2026 | 2/26, 9/26 (item 723) | **Applied** |

- **Amendment check**: later acts cite the laws as '1/24 i 8/24', '1/25, 7/25 i 9/25' and '1/26, 2/26-ispravka i 9/26'.
- No agreement with the police union on the base was found; police pay law čl. 8 st. 1 has this law set the base.

## SBK: appeals against the cantonal administration; the law on cantonal administration (MH-2058)

Recipe: `scripts/corpus/sbk_appeals_commission.py`. Searched on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Odluka o osnivanju Komisije za drugostepeno upravno rješavanje (Government) | 7/26 (9. 6. 2026, item 583, pp. 2338–2339) | **Ingested**, Bosnian edition, as published |
| The decision of 2003 on the same commission | 11/03, 7/06, 9/06, 12/08, 4/20, 11/22 | Ended by 7/26 čl. 10; only 4/20 and 11/22 are online. Not ingested |
| Zakon o kantonalnoj upravi (Croatian edition: Zakon o županijskoj upravi) | 5/98, 10/01, 15/01 | **Not ingested: no official text online** |
| Zakon o Vladi Srednjobosanskog kantona | 5/03 (consolidated), 14/03 | **Not ingested: no official text found.** The decision rests on its čl. 17 st. 1 tač. g) and čl. 30 |

- **7/26**: the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/NOVINE%207-26.pdf` (SHA-256 `357ae9cd…e15350`), 249 pages with a text layer; Croatian edition on p. 2188.
- **Zakon o kantonalnoj upravi, where it was looked for**: the Government's gazette list (nothing before 2013), the Assembly's pages 'Propisi' and 'Zakoni' (laws of 2023 to 2026 only), five web searches. The Wayback Machine was offline that day,
  so its list of the Government's site was not searched again for this title.
- **Whether it is in force**: no repeal was found in the issues posted from 2013 to 15/26, and acts of the canton cite it as valid, as '5/98, 10/01 i 15/01' (čl. 30 and 53, as the basis of ministers' and Government acts; last in 15/26 of 24. 12. 2026). Issues before 2013 were not read.
- **A lead only**: a law office's site (advokat-prnjavorac.com) shows a text of the law. It is not an official source, so nothing was taken from it and no conclusion rests on it. It gives a rule on appeals only for administrations within a ministry (čl. 24)
  and for inspectors (čl. 89), none for a ministry's own decisions. To check against 5/98 when the gazette office supplies it.
- **Constitution of the canton** (`https://skupstina.sabor.sbk-ksb.gov.ba/media/attachments/2024/07/10/ustav-sbk-hr.pdf`, SHA-256 `b985751c…01cc6`, Croatian): searched for 'žalb', 'priziv' and 'drugostup'; no hit. Ingested in MH-2074 from the Bosnian edition (last section), where čl. 59 and 60 speak of appeals to the cantonal court only.
- **To request from the Government's gazette office**: 5/98, 10/01, 15/01, 5/03, 14/03.

## SBK: decree on working bodies and their fees (MH-2073)

Recipe: `scripts/corpus/sbk_working_bodies.py`. Searched on 2026-12-25.

| Act | Gazette | Status |
|---|---|---|
| Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela … | 4/26 (18. 3. 2026, item 305, pp. 1537–1540) | **Ingested**, Bosnian edition, as published |
| The decision of 2005 it replaces | 3/05, 12/05; ended by 4/26 item 366 (p. 1606) | Not ingested, not looked for |
| Zakon o platama i naknadama u organima vlasti (its basis, čl. 38) | 12/25 (26. 11. 2025) | **Ingested** in MH-2078, next section |

- **4/26**: the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/NOVINEE%204-26.pdf` (SHA-256 `b02b475a…d6eb23`), 436 pages with a text layer; the decree is on 0-based pages 286 to 289.
- **Amendment check**: the text of all eleven issues 5/26 to 15/26 was searched for the title and for '4/26'; they cite the decree, none amends it. The file of 14/26 is named only `images/NOVINE/Binder1.pdf`.

## SBK: law on pay and fees in the bodies of government (MH-2078)

Recipe: `scripts/corpus/sbk_pay.py`. Searched on 2026-12-25.

- **12/25** (26. 11. 2025, item 1225): the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/novine%2012%20slz.pdf` (SHA-256 `b2a1c5c9…ca499e4`), Bosnian edition on 0-based pages 2 to 10. As published.
- **Amendment check**: the texts of 13/25 and 1/26 to 15/26 (12/26 is at `/files/SN%20-%20br.%2012.pdf`) were searched for the title in the three languages, for '12/25' and for corrections. Acts cite the law; none amends, corrects or ends it. 2/26 has two and 7/26 one page with almost no text layer; they were not read.
- **Not ingested**: the earlier law it ends (2/12, 3/12, 5/14, 7/14, 12/15, 15/17, 2/19, 5/24). Three acts of 2/26 made under it were ingested in MH-2091 (last section).

## SBK: bylaws under the law on pay and fees: allowances, official travel, flat payment (MH-2091)

Recipe: `scripts/corpus/sbk_pay_bylaws.py`. Searched on 2026-12-25.

- **2/26** (29. 1. 2026): the whole issue, `https://www.sbk-ksb.gov.ba/media/documents/novine%202-26.pdf` (SHA-256 `6076e08c…5b34e3`), 470 pages; Bosnian edition. The decision (item 27) is on 0-based page 160 (p. 709), the decree on allowances (item 29) on 161 to 165, the decree on official travel (item 31) on 165 to 171. All as published.
- **Forms**: Prilog 2 to 4 of the travel decree are forms with dotted lines; the recipe holds their text and compares it with the page letter for letter. Prilog 1 is a table of 150 rows.
- **Amendment check**: the texts of 3/26 to 15/26 were searched for the titles and for '2/26' and corrections. None amends, corrects or ends the three acts. 12/26 (item 882) amends only the separate travel decree of police officers (1/19, 6/25).
- **Made under the allowances decree**: 14/26 (item 1153, 3. 12. 2026) sets the table of the daily transport allowance from 1. 1. 2027. Not ingested.
- **Not ingested**: the earlier decrees they end (allowances 3/12 to 9/25, whose table still applies in 2026; travel 8/18, 3/25), the police travel decree, the Croatian and Serbian editions (not compared).

## SBK: police allowances: the Government's decree and the police collective agreement (MH-2217)

Recipe: `scripts/corpus/sbk_police_allowances.py`. Searched on 2026-12-26, for the act that sets the compensation of police officers for weekend work (BIH-2050): **no act found sets one.**

| Act | Issue | Status |
|---|---|---|
| Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika (police pay law čl. 31) | 13/26 (13. 11. 2026, item 951, pp. 3922–3926) | **Ingested**, Bosnian edition |
| The same title, the first decree under čl. 31 | 14/11 (21. 12. 2011, item 557, pp. 1438–1443; Government, 12. 12. 2011, Broj: 01-02-648/11), 10/14 (item 364), 9/19, 5/22, 10/25; ended by 13/26 | Read, **not ingested** (below) |
| Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova | 7/25 (30. 5. 2025, item 792, pp. 2854–2863) | **Ingested**, with its annex |
| Sporazum o produženju važenja of that agreement | 8/26 (27. 7. 2026, item 714, p. 2574) | **Ingested** |
| The earlier police collective agreement | 3/22 (item 276), extended by 6/23 | Read, not ingested (expired; čl. 38 on the increases is the same) |
| Pravilnik o plaćama i naknadama (police pay law čl. 29) | none | **Not found** |
| Pravilnik o uvećanju osnovne plate policijskog službenika za noćni rad i rad u vrijeme državnih praznika (čl. 17 st. 4), and its amendment, which čl. 3 st. (2) of 13/26 names | none | **Not found**; its title covers night work and state holidays, not weekends |
| A minister's bylaw under čl. 99 st. 5 of the police officials law | none | **Not found** |

- **13/26**: `https://www.sbk-ksb.gov.ba/images/NOVINE/Binder1%20sluzbene%20novine%2013-26.pdf` (SHA-256 `7c86275b…5be41b1`), 0-based pages 184 to 188.
- **7/25**: `https://www.sbk-ksb.gov.ba/media/documents/novine%207-25.pdf` (SHA-256 `7af8002d…646fd54`), 0-based pages 169 to 178.
- **8/26**: `https://www.sbk-ksb.gov.ba/images/NOVINE/NOVINE%208-26.pdf` (SHA-256 `98845d86…f24ee57`), 0-based page 205; the Croatian text, page 319, has the end date 31. 7. 2027 where the Bosnian has 31. 7. 2026.
- **14/11**: the Ministry's scan `https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/uredba-o-naknadama-i-dodacima-na-platu-policijskih-sluzbenika.pdf` (9 pages, no text layer, read by eye; 10/14 is on its last two pages). Čl. 2: the allowances 'propisani su Zakonom o plaćama …'; čl. 3 lists those of the pay law, with overtime, night work and state holidays and **without weekend work**; the increase for night work and holidays is left to the minister's rulebook. Čl. 22 ended the Government's decree on police pay 9/07, 5/08, 1/09 as a whole. Applied from 1. 10. 2011. The amendments read (10/14, 9/19, 5/22, 10/25) concern illness, death and transport.
- **Where the rest was looked for**: the texts of the issues of 2013 to 15/26 on the Government's site (about 225 files to 13/26, then 14/26 and 15/26); the Ministry's pages 'Zakoni', 'Pravilnici' and 'Ostalo' (`https://www.mupsbk-ksb.gov.ba/zakoni/?prikaz=zakoni`) and the site's list of uploaded files, searched for 'plat', 'pravilnik', 'naknad', 'kolektiv'.
- **What could not be read**: the issues of 2012 and most of 2013 are on no free official site (of 2013 only 1, 2, 4 and 5 are posted); parts II and III of 2/17 have no text layer. A minister's rulebook under čl. 29 or 17 st. 4 may be there, or never have been published.
- **Amendment check**: 14/26 and 15/26 hold no act on the decree or the agreement.

## SBK: rules of procedure of the Assembly (MH-2132)

Recipe: `scripts/corpus/sbk_assembly_rules.py`. Read on 2027-01-02, for who sits in the Kolegij (BIH-3095).

- **Text**: `https://skupstina.sabor.sbk-ksb.gov.ba/images/Poslovnici/bosanski_jezik_poslovnik_skupstine_final.pdf` (SHA-256 `906cc3de…efafb4b`, 56 pages, 'Travnik, novembra 2026. godine'), linked from the Assembly's page 'Poslovnik'. It prints the rules of 3/04 and the decisions of 6/13 and 16/20 one after the other; the recipe applies the two. The Assembly's page 'Javnost rada' names the same three issues.
- **Not checked**: the gazette's own pages, and the gazette's issues for a later decision. The Croatian and Serbian editions were not compared.
- **Members of the Kolegij by name**: the Assembly's page 'Kolegij' lists nine, without saying who holds the office professionally.
