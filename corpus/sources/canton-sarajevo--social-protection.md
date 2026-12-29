# Sources: Kanton Sarajevo: veterans, and the bylaws under the social protection law (that law itself is in the main file).

Part of `corpus/sources/canton-sarajevo.md`, which names the other parts.

## Kanton Sarajevo: veterans' law and bylaws under the social protection law (MH-3054)

Recipe: `scripts/corpus/ks_veterans.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-zakon-o-dopunskim-pravima-….json` and `…-uredba-o-realizaciji-….json`. Read on 2026-12-29. Addresses and SHA-256: each act's `meta.json`.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine | 31/22 (4. 8. 2022), 8/24 (29. 2. 2024), 13/25 (3. 4. 2025) | **Ingested**, both amending laws applied (44 edits); 83 articles. Ended the consolidated law 18/21 |
| Uredba o realizaciji dnevne/radno-okupacione radionice i pružanja podrške osobama sa invaliditetom | 39/24 (3. 10. 2024), 41/25 (16. 10. 2025) | **Ingested**, 41/25 applied (4 edits); 5 articles. 41/25, which the inventory named, only amends 39/24. Its basis is the Government law and the law on the institution Mjedenica, not the social protection law |
| Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti … | 20/26 (21. 5. 2026) | **Ingested**, as published; 6 articles: rules beside the yearly amounts. Ended 14/25, 18/25, 35/25, 6/26, which were not ingested |

- **Where**: the Ministry for Veterans (`https://mbp.ks.gov.ba/propisi`), the Ministry of Education (`https://mo.ks.gov.ba/propisi-ministarstva`), the labour and social policy ministry (`https://mrsri.ks.gov.ba/propisi`), all gazette pages.
- **31/22 is a scan with an OCR layer** (JBIG2 with refinement, which `scripts/corpus/jbig2.py` does not read; rendered with pdf.js). The layer was compared with the reprint in the Government's proposal of the 2024 law (`https://skupstina.ks.gov.ba/sites/default/files/2024-08/zakon_borci_skraceni_postupak.pdf`, an independent OCR; 75 differences, all of them recognition errors, headers or capitals) and every page was read on renderings.
- 8/24, 39/24 and 41/25: fonts give č, Č, ž, Ž, đ as ĉ, Ĉ, ţ, Ţ, Ċ.
- **Later amendments**: act lists of every issue 2022 to the end of 2026 (`gazette_toc.py --gazette ks`; 'BRANIL', 'BORAC', 'BORACA', 'BRANITELJ', 'RADIONIC', 'INVALIDITET', 'IZNOSIMA NOVČANIH DAVANJA', 'ISPRAVK'): none.
- Linter: one entry, a false one (the residence day of čl. 40 read as a deadline), recorded in `scripts/lint/text.py` `PERIOD_ENDS`.

**Instructions on documents.** None in force was found in the ministry's list or in the act lists. Instrukcija 12/22 (what a report on a placement must contain, social protection law čl. 58 st. 5; `…/mrsri.ks.gov.ba/files/`, text drawn as images) and 27/26 (supervision fee for 2026) were seen and left to the follow-up.

**Found and left to follow-up issues** (MH-3297, MH-3298, MH-3299, in this order)

- *Under the veterans' law* (`https://mbp.ks.gov.ba/propisi?page=0` to `2`): decrees on scholarships (41/22, 37/24, 38/25, 27/26), housing needs (43/22, 13/26), building land (51/22), sustainable return (2023, 2025); rulebooks on one-off aid (11/26 and its correction), spa treatment (11/26), flats in ownership, flats let (47/22), Aleja veterana (48/22), remaining working capacity; instructions on the subsistence allowance and personal assistance (33/22, 12/24), rent for land (45/22, 49/24), free transport (50/22), funerals (2022, 2024, 2025), employment (38/20, 28/21).
- *Under the social protection law* (`https://mrsri.ks.gov.ba/propisi?page=2`, `5`, `6`, `7`): decrees on funeral costs (31/17, 1/22, 21/23, 28/23, 13/24, 16/26), heating (4/05 to 50/20; amounts 44/26), hot meals (10/17, 22/19, 19/22, 5/26), pocket money (29/14, 31/21), rent (9/20); rulebooks on supervision (31/24), founding institutions (24/10, 46/15, 9/16, 9/22), their directors (49/18, 22/19), relatives' contributions (22/13, 34/14, 8/15), personal documents (4/17), classification of children (26/08, 5/12, 4/15, 4/18, 36/22), medical assessment (1/03, 26/03); instructions 12/22, 34/05, 27/26. Also the law on pay in social protection institutions (17/15, 18/22).
- *The unemployed*: the canton has a **law on employment mediation and the social security of the unemployed** (4/04, 29/09, 18/13, 23/24; files on `szks.ba/zakoni/`), which the inventory of MH-2790 missed.
