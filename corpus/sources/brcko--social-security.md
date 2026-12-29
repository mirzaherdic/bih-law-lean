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
**None is ingested yet: MH-3263.** First pages read, number 2 whole; the server refused connections after eight parallel requests, so fetch one file at a time.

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
