# Sources: Tuzlanski kanton: social protection and veterans

Part of `corpus/sources/canton-tuzlanski.md`, which names the other parts.

## Tuzlanski kanton: social protection and veterans' laws (MH-3047)

Tier 2, pensions and social security. Recipe: `scripts/corpus/tk_social_protection.py` (notes in
`tk_social_protection_notes.py`; reads the issues with `tk_education.py`); edit list
`scripts/corpus/amendments/canton-tuzlanski-zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom.json`
(8 edits). Searched on 2026-12-29.

| Act | Gazette | Status |
|---|---|---|
| Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom | Službene novine TK 12/00 (item 352); second consolidated text 18/23 (item 988, p. 2627, Bosnian edition); 7/24 (item 442, p. 975, Serbian edition, Cyrillic; in force 10. 5. 2024, applied from 1. 1. 2024) | **Ingested**, 7/24 applied; 124 articles |
| Zakon o dopunskim pravima branilaca i članova njihovih porodica | 3/07 (item 26); third consolidated text 8/26 (item 537, p. 988, Serbian edition, Cyrillic) of 10/20, 14/22, 9/23, 5/24, 13/24, 3/26 | **Ingested** as published; 68 articles. The Tier 2 inventory (MH-2790) had not found this law |
| Zakon o dopunskim pravima boraca-branilaca i članova njihovih porodica | 7/02 | Not ingested: replaced by 3/07 (čl. 66 of the law in force) |
| Zakon o preuzimanju prava osnivača nad JU Dom za djecu bez roditeljskog staranja Tuzla | register 1997 (item 13), 9/15 (item 488) | Not ingested: a founder's law, no rights of beneficiaries |
| Laws on the centre for autism (8/22, item 395) and on the institute for the education of persons with disabilities (2/20; 7/24, item 443; 10/25, item 540) | as given | Not ingested: founders' laws and education, seen in the registers only |
| Bylaws of the Government and the ministries under both laws | various, several in the issues of 2026 | Not ingested here: their sources are MH-3282 |

Files (`https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`): `2023/SlužbenenovineTKBR.18-20223.pdf` (sic: '20223'),
`2024/SluzbenenovineTKBR.7-2024.pdf`, `2026/Sluzbene_novine_TK_BR_8-2026.pdf`; all with a text layer. SHA-256 in the recipe.

How the version was found: the Assembly's chronological registers 1994–2025 and the text of the issues 1/26–14/26 (the last
on the site's list) searched for 'socijaln', 'civilnih žrtava', 'porodice sa djecom', 'branilaca', 'branitelja', 'boraca' and
their Cyrillic forms. Acts of 2/26 and 6/26 cite the social protection law as '18/23 i 7/24'; 11/26 and 12/26 cite the
veterans' law as 'трећи пречишћени текст' 8/26. The five amending laws of the veterans' law were read against 8/26: every
wording they insert stands in it.

Quirks: 18/23 numbers no paragraph, and the act cites them by position (`paragraphs_by_position`); its list dash is mapped to
U+0520 in the text layer and is an en dash on the page. 8/26 has no masthead in its text layer; the date is in its running
head. Citations that do not fit the numbering of 18/23 (čl. 108, 121) and other slips are kept and listed in `meta.json`.
