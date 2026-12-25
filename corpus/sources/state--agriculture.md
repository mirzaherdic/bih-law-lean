# Sources: Bosnia and Herzegovina (state): agriculture, animals, plants and veterinary matters

Part of `corpus/sources/state.md`, which names the other parts.

## Animal welfare, veterinary, plant health and plant protection products (MH-1637)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o zaštiti i dobrobiti životinja | 25/09 (31. 3. 2009), 9/18 (6. 2. 2018) | vet.gov.ba `/public/data/documents/348/zastita-dobrobit-%2025-Bos.pdf` (retyped by the State Veterinary Office); 9/18: the free act page `sluzbenilist.ba/page/akt/u7hSWLcr8Cc=` | **Ingested** (44 articles), 9/18 applied; 25/09 not compared with the gazette pages |
| state | Zakon o veterinarstvu u Bosni i Hercegovini | 34/02 (22. 11. 2002) | vet.gov.ba `/public/data/documents/346/Zakon%20o%20veterinarstu-bos.pdf` (retyped) | **Ingested** (103 articles, Prilog 1); compared word by word with the gazette pages at fmpvs.gov.ba (`2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zak3402.pdf`), Prilog 1 in MH-1663, which added its footnote from them |
| state | Zakon o zaštiti zdravlja bilja | 23/03 (7. 8. 2003) | uzzb.gov.ba `/wp-content/uploads/2018/04/Zakon-o-zaštiti-zdravlja-bilja.pdf` (gazette pages), Wayback copy 20191113065228 | **Ingested** (94 articles); compared with the same pages at fmpvs.gov.ba (`2017/Sumarstvo-lovstvo/sumarstvo-zakoni/3-Zakon-o-zastiti-zdravlja-bilja.pdf`) |
| state | Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine | 49/04 (2. 11. 2004) | uzzb.gov.ba `/wp-content/uploads/2018/04/Zakon-o-fitofarmaceutskim-sredstvima-BiH.pdf` (gazette pages), Wayback copy 20191113051436 | **Ingested** (67 articles); no second copy compared |

Recipe: `scripts/corpus/state_veterinary.py` (`--only welfare|veterinary|plant|products`, `--offline`, `--repairs` lists the lines
it joined or split). The numbers the issue gave were right. Act lists of Službeni glasnik BiH 2001–2026 (`gazette_toc.py`, 2026-12-25;
titles with VETERIN, ŽIVOTINJ, BILJA, BILJN, FITOFARM, PESTICID): 9/18 is the only amending law; the issues that could not be
checked are in each act's `meta.json` notes.

Sites: the **State Veterinary Office** (https://www.vet.gov.ba, laws at `/bs/item/c309`, files under `/public/data/documents/`) is open
to the runner and posts retyped texts, not gazette pages. The **Administration of BiH for Plant Health Protection** (https://uzzb.gov.ba)
shows automated readers a browser check; the Wayback Machine has its files (`/wp-content/uploads/2018/04/`), gazette pages in a
Latin YU font (`yu_font.decode`). fmpvs.gov.ba sends no intermediate certificate (`fbih_forests.fetch`).

**What the state veterinary law leaves of the FBiH Zakon o veterinarstvu (46/00)**: it does not repeal it (čl. 102 ends 2/92, 13/94 and
14/78 only); čl. 99 names it and gives the entities one year to bring it into line, čl. 98 st. 2 keeps bylaws under it where not
contrary. No FBiH act doing so was found (`corpus/fbih/zakon-o-veterinarstvu/meta.json`).

Lint: 34/02 čl. 93 and 23/03 čl. 84 cite a third paragraph of čl. 53 and čl. 55, which have one paragraph each in the gazette.
Norms: MH-1661 (welfare, plant protection products), MH-1662 (plant health), MH-1663 (veterinary); candidate search: MH-1664.
