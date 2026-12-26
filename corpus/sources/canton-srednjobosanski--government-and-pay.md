# Sources: Srednjobosanski kanton: the budget laws, appeals against the administration, the working bodies, the law on pay and fees and its bylaws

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
