# Sources: Federation of BiH: fire protection and firefighting

Part of `corpus/sources/fbih.md`, which names the other parts.

## FBiH law on fire protection and firefighting (MH-1716)

Recipe: `scripts/corpus/fbih_fire_protection.py` (edits `scripts/corpus/amendments/fbih-zakon-o-zastiti-od-pozara-i-vatrogastvu.json`), 2026-12-25.
Amendments were looked for in the act lists of Službene novine FBiH 2009 to 2026 (`gazette_toc.py --gazette fbih --match VATROGAS --match POŽAR`): only
77/25. Issues without a conclusive list: 2012/072, 2018/090, 2019/059, 2019/061, 2022/004, 2022/005.

Bylaws under the law seen in the same lists, not ingested: Government 8/11 (service rules, plans, uniforms, exams, posts with increased insurance period,
risk assessment methodology), 93/12 and 105/14 (exams), 78/15; Federal Administration for Civil Protection 59/10, 55/11, 7/12, 104/12, 107/12, 67/13, 69/13,
37/15, 2/18, 56/18, 104/18, 27/25; Federal Ministry of the Interior 23/11, 46/11, 35/14 (its inspection); 22/16 (inspection by the civil protection
bodies); Ministry of Spatial Planning 79/11, 81/11, 86/11, 87/11; Ministry of Energy 6/12, 11/12, 64/12, 112/12, 69/23, 11/25; Ministry of Transport 70/12.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o zaštiti od požara i vatrogastvu | 64/09 (12. 10. 2009), 77/25 (8. 10. 2025) | https://fucz.gov.ba/download/42100/ (`SNFBIH-2009_64-2025_77.pdf`, gazette pages of both issues, Federal Civil Protection Administration; 64/09 in an old YU font) | **Ingested**, 77/25 applied |
| fbih | The same law, second copy | 64/09 | https://kucz.sbk-ksb.gov.ba/wp-content/uploads/2024/05/Zakon_pozar_vatrogastvo.pdf (Srednjobosanski kanton) | Compared: the same text line for line, without 77/25 |
| canton-srednjobosanski | Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona | 15/12, by its heading | https://kucz.ks.gov.ba/sites/kucz.ks.gov.ba/files/2025-03/zakon_o_zastiti_od_pozara_i_vatrogastvu_srednjobosanskog_kantona.pdf (site of the Sarajevo canton's administration; blanks for session and date) | **Ingested** in MH-1726; replaced by the issue 15/12 in MH-1731 (`corpus/sources/canton-srednjobosanski.md`) |
