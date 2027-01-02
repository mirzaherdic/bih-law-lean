# Sources: Posavski kanton (Županija Posavska): social protection, families with children, veterans: laws and bylaws.

Part of `corpus/sources/canton-posavski.md`, which names the other parts; moved here word for word.

## Županija Posavska: social protection, families with children, veterans (MH-3046)

Recipe: `scripts/corpus/zp_social.py` (edits in `scripts/corpus/amendments/canton-posavski-*.json`). Whole issues from the Government's Proton Drive share of the gazette; file names and SHA-256 in each `meta.json`, `source_files`. Read 2026-12-29.

| Act | Base | Amending laws applied | Status |
|---|---|---|---|
| Zakon o socijalnoj zaštiti | 5/04 (from p. 155) | 7/09 (p. 640), 13/19 (from p. 702), 18/25 (pp. 1273–1274; in force 7. 1. 2026) | **Ingested**, 178 articles |
| Zakon o zaštiti obitelji s djecom | 9/26 (from p. 408; in force 23. 7. 2026) | none | **Ingested**, 53 articles |
| Zakon o dopunskim pravima branitelja u Županiji Posavskoj | 7/09 (p. 634) | 8/14 (p. 563), 13/20 (from p. 869), 11/22 (p. 875), 14/23 (p. 774) | **Ingested**, 40 articles |

- **Amendment check**: the text of every issue in the share (1/96 to 15/26) searched for titles, amending laws, corrections, consolidated texts and citations; nothing else. The Government's programme for 2025 (2/25) planned another amendment of the veterans' law; none is published to 15/26.
- **Not compared**: page images; the text rests on the PDFs' text layer and the Word files.
- **Repealed by the 2026 law, not ingested**: maternity pay of employed mothers (7/16, 9/23), child allowance (3/17, 11/22), decisions on unemployed mothers (2/05 to 2/25) and on support (1/25).

Bylaws under these laws: the next section.

Norms: MH-3278; candidate search: MH-3279.

## Županija Posavska: bylaws on families with children, veterans and social protection (MH-3277)

Recipe: `scripts/corpus/zp_social_bylaws.py` with `zp_social_bylaws_acts.py` (issues, PDF pages, layout fixes) and `zp_social_bylaws_notes.py`; edits in `scripts/corpus/amendments/canton-posavski-*.json`. Whole issues from the Government's Proton Drive share of the gazette, read 2027-01-02; file names and SHA-256 in each `meta.json`, `source_files`; numbers, dates and misprints in its `notes`. All **ingested**:

| Law | Bylaw (issue; later acts applied) |
|---|---|
| Families with children | procedure 12/26; amount for newborn equipment 12/26; amount of the child allowance 10/26; health insurance institute: pay for half-time work 10/26, pay during maternity leave 10/26 |
| Veterans | amount of the subsistence benefit 18/23 (8/26); health insurance 14/20 (6/26); orthopaedic aids, medicines and treatment 14/20 (15/23); help in case of death 14/20; one-off help 9/09 |
| Social protection | register of institutions 11/26; home care 6/26; base of the support 1/25; records of a home 14/24; identity card 5/24; share in the costs of placement 13/21 (16/21, 5/25); trainees and professional exam 6/21 (8/21); health insurance 11/20 (2/26); carer's fee 11/20; care for up to ten users 1/19; homes for the elderly 10/14 (3/25); one-off help 2/05; other help 2/05; training for independent life and work 7/04; premises and staff of centres 7/04; the Orašje centre competent for the whole canton 7/04 |

- **Left out**:
  - veterans, sale of flats (1/10): one sale of 20 flats in one building;
  - difference in pay for mothers employed by budget users (5/17, 1/18): made under the maternity pay law of 2016, which the 2026 law ended;
  - yearly budget decisions, consents to statutes and directors, and the institute's lists of aids (`corpus/sources/canton-posavski--health.md`);
  - forms and annexes printed after the articles.
- **Assessment**: the survey of MH-3046 named a bylaw on assessment in 7/04. There is none in 7/04, in the register for 2004 or under čl. 118 of the law in any issue.
- **Ended by the acts above, not ingested**: 7/04 register and share in costs, 2/12; 4/05 and 2/09 carer's fee; 8/06, 1/22, 1/23 base; 9/09 orthopaedic aids and help in case of death, 6/20; 1/13 and 13/19 health insurance of veterans; 5/17 and 14/22, 1/25, 21/23, 3/17, 13/23, 15/24 families.
- **Amendment check**: every issue in the share from 1/03 to 15/26, searched for titles, for acts under the three laws and for amendments and repeals. 16/19 stands in the share without a file ending; it is a PDF.
- **Not compared**: page images.

Norms: MH-3600 (families, veterans), MH-3601 (social protection); candidate search: MH-3602.
