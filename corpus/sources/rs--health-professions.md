# Sources: Republika Srpska: pharmacy, health records, health chambers, narcotic drugs and medicines

Part of `corpus/sources/rs.md`, which names the other parts.

## Pharmacy, health documentation, health chambers; narcotic drugs and medicines (MH-3097)

`corpus/rs/zakon-o-apotekarskoj-djelatnosti`, `corpus/rs/zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama-u-oblasti-zdravstva` and `corpus/rs/zakon-o-zdravstvenim-komorama`, built by `scripts/corpus/rs_health_laws.py`. Read on 2026-12-29 and 2026-12-30.

| Act | Source | Second copy |
|---|---|---|
| Pharmacy 119/08, 1/12, 33/14, 90/23 | gazette pages of all four laws in one PDF of the Pharmaceutical Chamber, `fkrs.org/wp-content/uploads/2020/01/Zakon_o_apotekarskoj_djelatnosti.pdf` (119/08 in the Cyrillic YU font, 1/12 spaced into syllables, 33/14 in shifted code points, 90/23 plain text) | `portalfo2.pravosudje.ba/vstvfo-api/vijest/download/18423` (HJPC consolidation to 33/14); 90/23 also as a whole issue, `rzs.rs.ba/static/uploads/pravni_akti/o_zavodu/SluzbeniGlasnik_90_23.pdf` |
| Health documentation 57/22 | gazette pages, `komorastomatologa.com/wp-content/uploads/2023/03/SG_57-22-Zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama.pdf`; the same file on porodicnamedicina.com | `vstv.pravosudje.ba/vstvfo-api/vijest/download/90774` |
| Health chambers 35/03 | gazette pages, `fkrs.org/wp-content/uploads/2020/01/1Zakon_o_zdravstvenimKomoramaRS.pdf`; the same text on porodicnamedicina.com | retyped: `komorastomatologa.com/wp-content/uploads/2022/05/Zakon-o-zdravstvenim-komorama.pdf`, `komoradoktorars.org/zakon_o_zdravstvenim_komorama.pdf` |

- **Hosts that did not answer**: narodnaskupstinars.net and zdravstvo-srpske.org (connection refused), vladars.rs and vladars.net (timeout), web.archive.org (429).
- **Act lists** of Službeni glasnik Republike Srpske 1998 to 2026 (`gazette_toc.py`), read by title: no amendment besides those applied. Issues without a readable list are named in each `meta.json`.

### Zakon o proizvodnji i prometu opojnih droga 110/03: not found

- **Text unavailable.** The gazette's contents lists show the law (110/03, 20 December 2003) and a correction (29/04, 1 April 2004). No free copy was found: web search by title, number and gazette in both scripts; the sites of the
  chambers, the HJPC, FAOLEX and the Statistics Institute; the hosts above did not answer. Commercial databases were not used. Its contents are not described here because they were not read.
- **What the state law did.** `corpus/state/zakon-o-sprecavanju-i-suzbijanju-zloupotrebe-opojnih-droga` (8/06) čl. 99 st. 1: on its entry into force the provisions of entity laws that govern the matters of its čl. 2 t. 2), 3) and 4)
  cease to be in force (classification of drugs, plants and substances; conditions of cultivation, production, trade and possession; supervision). St. 2 gives a year to harmonise the other laws.
- **Conclusion.** No RS act list to 2026 shows a repeal of 110/03, so it was not formally repealed by title. Its provisions on the matters named ceased through the state law. Whether a provision outside them remains cannot be said without
  the text. Search results show RS acts still citing 110/03 (a decision in 2/21 and a rulebook on hemp); neither was opened. Do not cite 110/03 as law in force on production, trade or possession; use the state law.

### Medicines: the RS laws are not ingested

- **118/21** (28 December 2021) and 15/22 were struck down by the BiH Constitutional Court in U-17/22 (`ustavnisud.ba/uploads/odluke/_bs/U-17-22-1354686.pdf`, 1 and 2 December 2022); they cease to be in force on the day after the decision's
  publication in Službeni glasnik BiH.
- **The earlier Zakon o lijekovima** (19/01, 113/05, 34/08) was repealed by čl. 136 of 118/21, quoted in the decision (para. 21). The decision does not say whether the repealed law revives, and the act lists of 2022 to 2026 show no new RS
  law on medicines. **Whether 19/01 formally remains is therefore unsettled**: treat it as neither in force nor certainly repealed.
- **Before that** it had not been repealed: the state law 58/08 čl. 141 obliged the entities to harmonise their rules within 90 days and repealed no entity law; the pharmacy law 119/08 čl. 55 ended only its čl. 61 to 64 and čl. 53 st. 2
  kept its bylaws for the transition.
- **For norms** use the state law `corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima`. An RS bylaw based on 118/21 or 19/01 needs its basis checked first.
