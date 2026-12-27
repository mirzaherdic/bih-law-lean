# RS laws on civil procedure and enforcement: not ingested, not filed (MH-85)

Both are Tier 1 (core gap `civil-procedure`). `queue.py add` refused them on 26 December 2026 because 150 issues were open, and a refusal is final (`docs/roadmap.md`). The two texts below are ready as issue bodies for the owner or a later audit.

## Ingest civil procedure laws, part 2: RS Zakon o parničnom postupku

Done in MH-2616 (`corpus/sources/rs--civil-procedure.md`).

Part of MH-85 (civil procedure sweep, stage 1), split off because the act needs hand consolidation. Ingest the RS Zakon o parničnom postupku, "Službeni glasnik RS" 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 27/24, 29/26, as in force now. Recipe to extend: `scripts/corpus/civil_procedure.py`; sources go in `corpus/sources/rs.md`.

Findings of a helper of MH-85, to be checked: 
- Gazette pages 58/03 (pp. 1–38, 461 articles, YU font), 85/03 (p. 39, čl. 456 st. 1), 74/05, 63/07, 49/09, 61/13 in one PDF of the Republic Geodetic Administration: https://web.archive.org/web/20230314105602id_/https://www.rgurs.org/uploads/laws/28_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BF%D0%B0%D1%80%D0%BD%D0%B8%D1%87%D0%BD%D0%BE%D0%BC%20%D0%BF%D0%BE%D1%81%D1%82%D1%83%D0%BF%D0%BA%D1%83%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf
- 27/24 and 29/26: ZIP files on the National Assembly's page of adopted laws (https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=parnicnom).
- Constitutional Court of RS U-101/20 (109/21): čl. 247 st. 6. Issues 105/08 and 45/09 (probably court decisions, čl. 13 and čl. 412) were not found.
- The act lists of Službeni glasnik RS were not read to the end: check them with `gazette_toc.py --gazette rs --match PARNICN`.

Add the act to `corpus/index/rs.md` and to the `civil-procedure` gap in `scripts/backlog/tier1.json`. Done when `corpus/index/rs.md` lists it.

## Ingest civil procedure laws, part 3: RS Zakon o izvršnom postupku

Part of MH-85 (civil procedure sweep, stage 1), split off because the act needs hand consolidation. Ingest the RS Zakon o izvršnom postupku, "Službeni glasnik RS" 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 66/18, 119/26, as in force now. Recipe to extend: `scripts/corpus/civil_procedure.py`; sources go in `corpus/sources/rs.md`.

Findings of a helper of MH-85, to be checked: 
- Gazette pages 59/03 (pp. 1–28, 233 articles; the headings of čl. 79 and 135 are glued to subtitles), 85/03 (p. 29, čl. 231a), 64/05 to 66/18 in one PDF of the Republic Geodetic Administration: https://web.archive.org/web/20230314105602id_/https://www.rgurs.org/uploads/laws/27_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%B8%D0%B7%D0%B2%D1%80%D1%88%D0%BD%D0%BE%D0%BC%20%D0%BF%D0%BE%D1%81%D1%82%D1%83%D0%BF%D0%BA%D1%83%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf
- 119/26: ZIP file on the National Assembly's page of adopted laws (https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=izvrsnom).
- Constitutional Court of RS U-65/15 (5/17): čl. 166 st. 8, 9. Constitutional Court of BiH U-2/17 (43/17; ruling 47/18): čl. 93 st. 4; U-7/17 (90/17): čl. 109 st. 6. Issue 58/18 probably reprints the ruling of 47/18.
- The act lists of Službeni glasnik RS were not read to the end: check them with `gazette_toc.py --gazette rs --match IZVRSNOM`.

Add the act to `corpus/index/rs.md` and to the `civil-procedure` gap in `scripts/backlog/tier1.json`. Done when `corpus/index/rs.md` lists it.
