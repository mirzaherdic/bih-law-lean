# Sources: Brčko District: unemployment, social protection, veterans

Part of `corpus/sources/brcko.md`: sources of the acts on social security (the domain "Pensions and social security"). The District has no pension
law (`corpus/sources/brcko.md`, MH-129).

## Employment and rights during unemployment (MH-3042)

`corpus/brcko/zakon-o-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti`, built by `scripts/corpus/brcko_employment.py`. Read on 2026-12-29.

| Gazette | File in the Assembly's register, folder 'Zakon o zapos--ljavanju i pravima za vrijeme nezapos' | SHA-256 |
|---|---|---|
| 1/23 | '01B01-23 …' | `a4b90d6a17c4ad263c96c6352232d1825c620effdb3aa9addbf82499dbec74e7` |
| 19/23 | '02B19-23 …' | `830dd12c476e26792ce0d45725c166cdc11a9b24f5bc7e5081ca6f31666f83f2` |
| 31/24 | '03B31-24 …' | `7be266462560df1bb8cf09f1ec5663326d58a7819cb4d7a13e9c1decd8286a7d` |
| 38/26 | '04B38-26 …' | `9648a4fdcc0321f607e5208669976299c375a29de28ff0e5480c12f63012fb06` |

- **Amendments**: the folder holds nothing else and no consolidated text; the Croatian page lists the same four acts (compared). The Serbian page answered 503.
- **Not read**: the gazette pages, so no day of publication is known, also not that of 38/26 (adopted 2 December 2026). `sg.skupstinabd.ba` needs a login, bdcentral.net timed out.
- **Pension law assumed**: neither entity's by name. Čl. 63 st. 1 says 'u skladu s entitetskim propisima'; the Institute's rulebook of 2016 leaves it to the entity fund 'u čiju korist se uplata vrši' (čl. 3).

Bylaws: the Employment Institute posts them on `zzzbrcko.org`, a JavaScript app whose pages are JSON (`https://zzzbrcko.org/api/pages/<slug>`: `pravilnici`, `statut`, `zakoni`, `odluka-o-utvrdivanju-obveznika-…`).
**All eight are ingested (MH-3263)** by `scripts/corpus/brcko_employment_bylaws.py`; the files, also the Cyrillic copies, and their whole hashes are in `brcko_employment_bylaws_acts.py`. The server refused connections after eight parallel
requests, so fetch one file at a time. No Cyrillic copy of number 1 was found; number 6 has the Government's consent, number 1 dates its consent in the enacting clause, number 3 needs one (čl. 20) and names none. Whether numbers 2, 7 and 8 still apply: `corpus/notes/brcko.md`.

| No. | Act | File under `zzzbrcko.org/` | State | SHA-256 |
|---|---|---|---|---|
| 1 | Odluka o utvrđivanju obveznika, osnovici i stopi doprinosa …, 04-786/23, 11. 4. 2023 (law čl. 51) | `dokumenti/odluka o utvrdjivanju obveznika lat.pdf` | scan, 3 pages | `be075ab6881d…` |
| 2 | Pravilnik o uslovima i načinu za ostvarivanje prava na uplatu doprinosa za penzijsko-invalidsko osiguranje nezaposlenih lica, 04-736/16, 2. 6. 2016 (repealed law 33/04) | `legislativa/pravilnik - dokup staž latinica.pdf` | text layer, 5 pages, Cyrillic look-alike letters | `c02f4bc53035…` |
| 3 | Pravilnik o vođenju evidencija, aktivnom traženju zaposlenja, prijavi i javljanju lica na evidenciju, 04-899/25, 30. 5. 2025 | `dokumenti/zakoni/pravilnik o evidenciji 25 lat.pdf` | scan, 11 pages | `dfd2cc9fe803…` |
| 4 | Pravilnik o sadržaju evidencija, 04-828/23, 19. 4. 2023 | `dokumenti/pravilnik o sadrzaju evidencija.pdf` | scan, 4 pages | `2cdf2ec2ccde…` |
| 5 | Pravilnik o mjerama za podsticaj zapošljavanja, October 2025 | `dokumenti/ostali dokumenti/prav mjer pods zapos lat.pdf` | scan, 11 pages | `ff8184745a47…` |
| 6 | Statut Zavoda, 04-230/25, 6. 2. 2025, and the decision adopting it | `dokumenti/Statut Latinica.pdf`, `dokumenti/Odluka Zavoda latinica.pdf` | scans, 10 pages and 1 | `967d1d5612d6…`, `13f1a2a2653a…` |
| 7 | Pravilnik o korišćenju sredstava Zavoda, 3. 7. 2015, and its amendment 04-649/20 (repealed law) | `dokumenti/ostali dokumenti/Pravilnik o koristenju sredstava Zavoda - latinica.pdf`, `…/Dopuna Pravilnika o koristenju sredstava Zavoda.pdf` | scans, 6 pages and 2 | `fbc7cb6947b7…`, `53b03bb4fa3c…` |
| 8 | Pravilnik o finansiranju i sufinansiranju programa i projekata od javnog interesa …, October 2021 (repealed law) | `dokumenti/Pravilnik o finansiranju i sufinansiranju programa i projekata od javnog interesa sa aneksima - latinica.pdf` | text layer, 29 pages with forms | `501015148243…` |

- **Left out**: the Institute's internal acts on the same page (work, discipline, hiring, stamps, procurement, accounts, travel, fire).
- **Not found**: the Government's bylaw on premises and staff of employment agencies (law čl. 23 st. 2); the Institute's page does not list it.

## Social protection, child protection and parent carers (MH-3043)

Built by `scripts/corpus/brcko_social_protection.py` from the Assembly's register of laws (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-29.

| Act, gazette | File in the register | SHA-256 | Use |
|---|---|---|---|
| Zakon o socijalnoj zaštiti, consolidated text 20/20 | folder 'Zakon o socijalnoj zas--titi', '07B20-20 …' | `dca89a252e0507664b04fd2f9a82097024a250aac408220aa5c3465812efcd11` | the text |
| 27/25 | the same folder, '08B27-25 …' | `191b9d5385122d3b7a7f08c08698c7755808262ed76fe86a1fcb82888ff76f0a` | applied |
| 20/20, Serbian edition | the same folder under `/sr/`, '08S20-20 …' | `e78a4bb653aa1bd314ef7b10d58b04ed7d3a5fdd886e5837e9463de4f0708b03` | article numbers |
| Zakon o dječijoj zaštiti, consolidated text 7/26 | folder 'Zakon o djec--ijoj zas--titi', '18B7-26 …' | `85f5a7c66e73343f9785a254012890718c5a301587bf0a05571e0f4cbfc2e0db` | the text |
| 29/20, 41/20, 13/21, 17/23, 8/25, 43/25 | the same folder, '12B29-20 …' to '17B43-25 …' | – | comparison |
| Zakon o roditeljima njegovateljima, 37/25 | folder 'Zakon o roditeljima njegovateljima u Brc--ko distriktu Bosne i Hercegovine', '01B37-25 …' | `1e045c9adf1056555edc4f1d43c21c7bd7adeee5e530890a1282a8bb22379e15` | the text |

- **Later amendments**: the folders list none. The District's gazette has no free act lists to check that against, and its pages were not read, so the days of publication are not known.
- **Not ingested**: the child protection law as it stood until 30 April 2026 (18/20, '11B18-20 …', with the five acts to 8/25). All of it is in the same folder, if a finding needs that period.
- **Bosnian file of 20/20**: it prints 'ČLAN 19' over twelve articles besides čl. 19. The Serbian edition prints their numbers. The Croatian page answered 503.
- **Original text of 1/03 and the amendments 4/04, 19/07, 2/08, 21/18, 32/19: unavailable** (searched again on 2027-01-02 for the date of čl. 84, BIH-4119, MH-3657). The register's Bosnian and Serbian folders hold only 20/20 and 27/25, the Croatian
  page answered 404; paragraf.ba has no page at the two addresses tried (404), advokat-prnjavorac.com refused the request (406; the search result shows the text of 20/20 with 27/25); three web searches found no other copy.
- **Implementing acts** the three laws call for (Government and Department of Health) were not looked for: the register holds laws only, and bdcentral.net does not answer from the runner (MH-3012).
- The register answers 503 at times, also between two requests: the recipe repeats a request a few times.

## Civilian war victims and veterans (MH-3044)

Built by `scripts/corpus/brcko_veterans.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-29.

| Act, gazette | File in the register | SHA-256 |
|---|---|---|
| Zakon o civilnim žrtvama rata, 24/22 | folder 'Zakon o civilnim z--rtvama rata Brc--ko distrikta BiH', '01B24-22 …' | `33525e048c0c594ddbb022dfe6f645ae35661de17b0264a4b9f844678524311e` |
| Zakon o dopunskim pravima demobilisanih boraca i članova porodica demobilisanih boraca, 13/26 | folder 'Zakon o dopunskim pravima demobilisanih boraca i c--lanova porodica demobilisanih boraca', '01B13-26 …' | `2bc11a012c2c5f81ec2e1ca174a3f4b6c7b5da35b1847d3b23614183fafc2033` |
| Zakon o dopunskim pravima porodica poginulih boraca i ratnih vojnih invalida, 26/04 | folder 'Zakon o dopunskim prav. porodica poginulih boraca', '000 26-04 …' | `05dca690de0818478eff19d505fbff78b1c8fb0989aa203357dbc40784a73444` |
| its amending law of 25. 2. 2015, 3/15 | the same folder, '000 00-00 …' | `476037ee299e7d002bafce792ce41b4fa859ad67c908c50cd2eba2abf4c68852` |
| judgment of the Appellate Court of 23. 4. 2015, 6/15 (gazette pages) | the same folder, '01P6-15 …' | `ea4891146b01e2014fa7336d754739002769ce27ae665ea37ce55ba8d24b1176` |

- **The amending law '000 00-00' is 3/15**: its file prints no gazette number; the judgment names it, quotes its čl. 3, 4 and 7 and gives 'broj 3/15'.
- **What is in force of 26/04**: the judgment ended čl. 3, 4 and 7 of 3/15 on 5. 5. 2015, which had replaced čl. 9 (spa treatment) and 13 (housing) and inserted čl. 24a. Whether the old
  wording of čl. 9 and 13 is valid again it does not say; the corpus keeps the three articles empty and the old wording in the `meta.json` notes.
- **Amendment check**: the folders hold nothing else. The gazette has no free act lists and, apart from the judgment, its pages were not read, so the days of publication are not known.
- **Not ingested**: the Odluka o zaštiti civilnih žrtava rata 33/12, repealed by 24/22 čl. 24; the Zakon o povjeravanju javnih ovlašćenja 6/04, 19/07, 11/09, which the judgment applies. The bylaws the three
  laws call for (24/22 čl. 12 st. 5; 13/26 čl. 5, 7 to 9, 11, 12; 26/04 čl. 20, 26, 28) are the Government's or the mayor's, whose site (bdcentral.net) the runner does not reach: not searched.
- The register's server refuses connections after a few requests in a row ('No route to host', 503); it answered again after about a minute.
