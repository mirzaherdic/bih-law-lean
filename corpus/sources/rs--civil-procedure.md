# Sources: Republika Srpska: civil procedure

Part of `corpus/sources/rs.md`, which names the other parts.

## RS law on civil procedure (MH-2616)

| Act | Text taken | Checked against |
|---|---|---|
| Zakon o parničnom postupku, 58/03, 85/03, 74/05, 63/07, 49/09, 61/13 | gazette pages (Cyrillic) in one PDF of the Republic Administration for Geodetic and Property Affairs, rgurs.org `uploads/laws/28_1. …pdf`, read through the Wayback Machine (snapshot 20230314105602) | 61/13: word by word with the National Assembly's adopted text (`Zakon_o_izmj_i_dop_Zakona_o_parnicnom_postupku_0.zip`) |
| 27/24, 29/26 | ZIP files of the adopted texts (Latin) on narodnaskupstinars.net, page of adopted laws | no gazette page found |
| Constitutional Court of RS U-101/20 (109/21): čl. 247 st. 6 | `ustavnisud.org/database/pdf/U-101_20.pdf` | — |
| Constitutional Court of RS decisions in 105/08 and 45/09 | **not found** | see below |

- **Recipe**: `python3 scripts/corpus/civil_procedure.py --only rs-civil` (`rs_civil_procedure.py`; edits in
  `scripts/corpus/amendments/rs-zakon-o-parnicnom-postupku.json`). The pages of 58/03 to 49/09 use a YU Cyrillic font (`yu_font.py`); running
  headers and two mastheads inside articles are taken out by the script.
- **Act lists** (`gazette_toc.py --gazette rs --match PARNICN`, 2003–2026, read 2026-12-27): the seven amending laws and no other. Issues that list no act and
  were not conclusive: 2003: 4, 25, 46, 72; 2004: 79; 2006: 48, 55, 80, 89, 96, 114; 2007: 21, 25, 33; 2008: 50, 58, 82, 109, 119; 2010: 45, 48, 51, 130; 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104.
- **105/08 and 45/09.** 27/24 čl. 1 and 29/26 čl. 1 cite them as decisions of the Constitutional Court of RS on this law. The act lists give the case
  numbers: 105/08: U-53/08, U-10/07, U-63/05, U-71/07, U-55/07 (ruling U-27/07); 45/09: U-54/05, U-69/06 (rulings U-89/04, U-96/06, U-14/07, U-25/07,
  U-59/07, U-12/07). Searched without result on 2026-12-27: `ustavnisud.org/database/pdf/U-NN_YY.pdf` for each decision (404), the site's search by case number and by
  'Zakona o parničnom postupku' (4 pages), its category 'Parnični postupak' (9 decisions, none before 2013), and two web searches. Which provisions
  they struck is not known: čl. 13 st. 2, 3 (deleted by 49/09) and čl. 412 are guesses.
- **Other court decisions** found on the site (U-3/13, U-37/15, U-8/17, U-16/17, U-32/17, U-65/17, U-17/18, U-54/19, U-41/21, U-51/21) rejected or did
  not accept the initiatives. The Constitutional Court of BiH's overview of reviewed RS acts lists only findings of conformity for this law.
- **Date of 27/24**: 26. 3. 2024 in the act list, 2. 4. 2024 on the Assembly's page.
