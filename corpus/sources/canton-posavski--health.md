# Sources: Posavski kanton: health insurance bylaws

Part of `corpus/sources/canton-posavski.md`, which names the other parts.

## Posavski kanton: health insurance bylaws not yet in the corpus (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below that are not marked as ingested are **not in the corpus** and may not be cited until they are. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** No cantonal health insurance law is known; the federal one applies. The institute posts its acts at `https://www.zzozp.ba/index.php/dokumenti/odluke`, `…/pravilnici` and `…/statut-zavoda`; the gazette is the Government's Proton Drive share (`scripts/corpus/proton_drive.py`). Ingested: the ten acts of the section below (MH-3397), which corrects this table where it was wrong. The rest: MH-3633.

| Subject | Act | Gazette (Narodne novine ŽP) | State |
|---|---|---|---|
| Co-payment in the canton | Decision | 3/19 (p. 98), changes 14/20, 17/23, 10/26 | **Ingested** |
| Co-payment outside the canton and abroad | Decision | 8/20; earlier 6/13. No changes: 13/21 and 14/21 are the decision on refund, 19/23 is the Ministry's rulebook on ambulance transport | **Ingested**, with 19/23 |
| Refund of treatment outside the canton and abroad | Decision | 13/21, printed again in 14/21 | **Ingested** |
| Referral outside the canton | Rulebook | 17/25 of 17. 12. 2025; replaces 2/06 | **Ingested** |
| Sick pay | Decision | 7/05, changes 6/13, 14/19, 15/24 | **Ingested** |
| Medical devices | List and scope | 8/22, changes 19/22, 11/24, 7/25; earlier 2/11, 6/11, 6/13, 10/14, 3/17, 8/18, 7/19, 14/19, 10/20 | **Ingested** |
| Devices for veterans | Rulebook | 14/20, 15/23 | **Ingested** (MH-3277) |
| Rehabilitation | Decision | 14/22, changes 7/24, 7/25 | **Ingested** |
| Care in the other entity and Brčko | Decision | 2/25 (p. 84), missing from the survey | Readable |
| Foreign insurance, treatment abroad | Instructions | 7/25 | Readable |
| Pharmacies | Rulebook on the register | 14/24 | **Ingested** |
| Free choice of doctor | Rulebook | 5/07 | **Ingested** |
| Other | Contributions 17/23 (earlier 6/07, 10/13; cited in 1/26); medicines procedure 3/06; network 4/07; electronic card 21/23, 15/24; statute 13/24 (earlier 2/05) | as named | Readable |

- **Site only**: instruction on one-off aid of 8. 6. 2016.
- The rulebooks on maternity benefits of 27. 8. 2026 on the same site belong to family benefits.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## Posavski kanton: health insurance bylaws, ingested (MH-3397)

Read on 2027-01-02. Recipe: `scripts/corpus/zp_health_insurance_bylaws.py` (acts and issues in `…_acts.py`, notes in `…_notes.py`, the price list by `zp_price_list.py`), on the code of `zp_social_bylaws.py`. File names and SHA-256 are in each act's `meta.json`.

| Act | Narodne novine ŽP (gazette pages) | Entered |
|---|---|---|
| Decision on co-payment in the canton (Assembly) | 3/19 (98-100, price list PDF pp. 33-79), 14/20 (1006), 17/23 (952-955), 10/26 (628) | 20 articles and 'Cjenik', about 1,530 rows |
| Decision on co-payment outside the canton and abroad (institute) | 8/20 (532) | 6 articles |
| Decision on the refund of treatment outside the canton (institute) | 13/21 (806) | 7 |
| Rulebook on referral outside the canton (institute) | 17/25 (1194-1195) | 13; forms not |
| Decision on sick pay (institute) | 7/05 (Word), 6/13, 14/19, 15/24 | 11 |
| Decision on the list of medical devices (institute) | 8/22 (733-736), 19/22 (1558), 11/24 (719), 7/25 (418) | 10; the list in čl. 3 |
| Decision on medical rehabilitation (institute) | 14/22 (1208), 7/24 (379), 7/25 (418) | 10 |
| Rulebook on the register of pharmacies (Minister) | 14/24 (903) | 5; form not |
| Rulebook on free choice of doctor (Minister) | 5/07 (Word) | 16; form not |
| Rulebook on the costs of ambulance transport (Minister) | 19/23 (1022-1023) | 12; form not. Added: čl. 8 of the co-payment decision now refers to it |

- **Amendment check**: the text of all 355 issues in the share from 2000 to 15/26 was searched for the acts' titles, the institute's enacting clauses and amendments and repeals; only the changes above. Judgments published only in Službene novine FBiH were not searched.
- **Price list**: every row with points has a price of 0.8 KM a point and a participation not above the price; the words of each page equal those of its rows.
- **Ended, not ingested** (no later act needs them): co-payment 6/06 and 6/13, refund decision of 5. 3. 2008, referral 2/06, devices 6/13 to 10/20, spas 7/05.
- **Not compared**: page images; the copies on the institute's site.

Norms: MH-3631; candidate search: MH-3632; the rest of the survey: MH-3633.
