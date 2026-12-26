# Sources: Republika Srpska: obligations

Part of `corpus/sources/rs.md`, which names the other parts.

## Law on obligations (MH-2320)

Read on 2026-12-26; built by `scripts/corpus/rs_brcko_obligations.py --only rs`. No text of the law published by a body of BiH was found.

| Text | Source | SHA-256 | Use |
|---|---|---|---|
| SFRJ law to 57/89 with SRJ 31/93, ekavian | Anti-Corruption Council of the Government of Serbia: `http://www.antikorupcija-savet.gov.rs/Storage/Global/Documents/zakoni_pdf/Zakon%20o%20obligacionim%20odnosima.pdf` | `6bb8b53ddf74b3c6e8cb865c7297ca8c8dc43c022276e2f5c33f45c44b1ee635` | **the base text**: RS 17/93 made the changes of SRJ 31/93 (compared article by article) |
| RS 74/04 (čl. 40 st. 3) | National Assembly, page of the adopted law: `https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-dopunama-zakona-o-obligacionim-odnosima` | page | applied |
| to RS 3/96, annotated by a lawyer | `https://advokat-prnjavorac.com/zakoni/Zakon-o-obligacionim-odnosima-FBiH-RS.pdf` | `a0b87996d8d12776702305dc83462a9a61df69542ee555325e4737946d7d5c3d` | compared only: its notes quote RS 17/93 and 3/96 |
| to RS 74/04, unofficial | `https://anwalt-bih.de/zakon-o-obligacionim-odnosima-republike-srpske/` | page | compared only, word by word |

- **Amending acts** (dates from the gazette's free act lists, `https://online.slglasnik.org/sr/propisi/<n>-<year>`): 17/93 (22. 9. 1993), 3/96 (27. 2. 1996), 39/03 (3. 6. 2003), 74/04 (18. 8. 2004). 37/01 (3. 8. 2001), which some lists add,
  is the Zakon o zaštiti od klevete. **Not found**: the text of 39/03 (evidently čl. 437 and 438) and the gazette pages of 17/93 and 3/96.
- **Search for later amendments** (2026-12-26): the act lists of every issue of 1992-2008, 2013-2015 and 2020-2022 were read by title with `gazette_toc.py`; where it finds no act on an early page, the page's text was searched for 'облигац'. No other
  amendment. Issues 30/99 and 38/00 have no list. For the other years (2009-2012, 2016-2019, from 2023) the check is the National Assembly's register of adopted laws (`https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=obligacionim`), which has 74/04 alone.
  `gazette_toc.py` reports many early issues as UNCHECKED although the page has the list (17/93 and 3/96 among them): search the cached pages.
