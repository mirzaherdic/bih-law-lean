# Sources: Bosnia and Herzegovina (state): criminal law

Part of `corpus/sources/state.md`, which names the other parts.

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
