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
| Bylaws of the Government and the ministries under both laws | various, several in the issues of 2026 | Not ingested here: surveyed in MH-3282, the section below |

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

## Tuzlanski kanton: bylaws on social protection and veterans not yet in the corpus (MH-3282)

Searched on 2027-01-02. A survey: titles and numbers come from registers, contents, enacting clauses and repeal clauses; the acts below are **not in the corpus** and may not be cited until ingested. 'In force' means: no repeal found in the issues read.

**Basis.** The Assembly's chronological registers 1994–2025 (those of 2000 and 2002–2004 gave no text; those before 2006 are patchy), the full text of the issues 2020 to 14/26 and chosen issues of 2009–2019, all at `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>` (the file names differ from issue to issue: take them from the site's list). 15/26 to 21/26 answered 404, so **later changes are not excluded**. The pages of both ministries at `vladatk.gov.ba` post none of these acts. 'čl.' is the article of the cantonal law that the act carries out.

### Under the law on the supplementary rights of veterans (8/26)

| čl. | Act | Gazette (Službene novine TK) | State | Ingest |
|---|---|---|---|---|
| 6 | Odluka o proširenom obimu prava iz oblasti zdravstvene zaštite | official consolidated text 10/26 (item 696, p. 1192, Serbian edition, Cyrillic) of 11/20 (p. 1055), 17/23 (item 985), 9/24 (item 515), 8/26 (item 534) | In force | MH-3593 |
| 6 | Pravilnik on paying contributions for health insurance | 3/25 (item 251, p. 228), 4/26 (item 361, p. 398) | In force; ended a rulebook of 27. 12. 2021 that was not in the gazette | MH-3593 |
| 7 | Pravilnik on orthotic-prosthetic and other devices | 9/24 (item 575, p. 1251), 1/25 (item 164, p. 128) | In force | MH-3593 |
| 7 | Odluka on the Ministry's share in buying devices | 6/24 (item 378, p. 868) | In force; see the doubts | MH-3593 |
| 11 | Uredba on financial aid for treatment | 4/26 (item 292, p. 325) | In force; ended 14/16, 1/18, 5/19 | MH-3593 |
| 12 | Pravilnik on medical rehabilitation | 9/24 (item 574, p. 1244), 4/26 (item 362, p. 406) | In force | MH-3593 |
| – | Odluka on temporary health cover of war invalids, 2026 | 2/26 (item 151, p. 123) | Yearly; ended 4/25 | MH-3593 |
| 42 | Pravilnik on one-off money aid | 3/26 (item 290, p. 312) | In force from 1. 1. 2026; ended two rulebooks that were not in the gazette | MH-3593 |
| 14 | Pravilnik o jedinstvenim kriterijima i pravilima za zapošljavanje branilaca | 9/14 (item 363, p. 363), 6/15 (item 297, p. 977) | In force, adopted under the former čl. 16 | MH-3594 |
| 16 | Odluka on funds for self-employment and employment | 11/25 (item 592, p. 1361), 9/26 (item 620, p. 1123) | In force; **ended 8/23 and 7/24** | MH-3594 |
| 17 | Odluka on priority in professional training without employment | 6/24 (item 381, p. 914), 9/24 (item 520, p. 1099) | In force | MH-3594 |
| 17 | Odluka on volunteer internship | 5/19 (item 280, p. 418) | Uncertain; see the doubts | MH-3594 |
| 20 | Odluka on scholarships | 5/24 (item 353, p. 799), 5/26 (item 372, p. 415), 12/26 (item 855, p. 1478) | In force; ended 16/15, 2/18, 4/23 | MH-3594 |
| 46 | Uredba o novčanoj egzistencijalnoj naknadi | 12/23 (item 747, p. 1696), 16/24 (item 1055, p. 2276), 6/26 (item 399) | In force; ended 11/20, 3/23 | MH-3594 |
| 23 | Uredba on aid for housing needs | 10/11 (item 248), 14/11 (item 495), 3/13 (item 216, p. 201) | Uncertain; see the doubts | MH-3595 |
| 23 | Odluka on interest-free housing credits | registers: items 375/2010 and 357/2011 | Uncertain | MH-3595 |
| 25 | Pravilnik on granting flats into ownership | 12/20 (item 767, p. 1252) | In force; ended 5/09, 6/09 | MH-3595 |
| 31, 33, 34, 41 | Program of use of the funds for supplementary rights, with criteria, 2026 | 3/26 (item 279, p. 283), 11/26 (item 740, p. 1317), 12/26 (item 860, p. 1485) | Yearly; sets amounts and conditions | MH-3595 |
| 43 | Odluka on co-financing the sport of disabled veterans | 13/22 (item 582, p. 1485), 10/24 (item 584, p. 1297) | In force; ended 11/20, 9/21 | MH-3595 |
| 59 | Uredba on funds for veterans' associations | 3/25 (item 171, p. 176), 6/26 (item 401, p. 577) | In force | MH-3595 |
| 59 | Odluka on the cantonal associations | 4/26 (item 317, p. 363) | In force; ended 9/21, 17/22 | MH-3595 |
| 62 | Pravilnik on financial supervision and justification of funds | 3/25 (item 252, p. 233) | In force; ended 12/24 (item 807) | MH-3595 |

Not filed: the programs that only divide funds among associations (11/26, item 827; 12/26, item 859).

### Under the law on social protection (18/23, 7/24)

| čl. | Act | Gazette (Službene novine TK) | State | Ingest |
|---|---|---|---|---|
| 37, 44 | Pravilnik on conditions for the activity of social protection | 10/24 (item 625, p. 1342) | In force; ended 1/16 (item 199) and 18/23 (item 1071) | MH-3596 |
| 42 | Pravilnik on the register | 16/25 (item 963, p. 2092) | In force | MH-3596 |
| 77 | Pravilnik on maternity wage compensation | 13/11 (item 460), 14/12 (item 955), 8/14 (item 336, p. 327), 1/16 (item 200, p. 76), 19/23 (item 1121, p. 2757) | In force; no consolidated text | MH-3596 |
| 77 | Uredba on employed mothers | 21/22 (item 1160, p. 2398), 4/23 (item 327, p. 651) | In force; **ended 9/22 and 11/22** | MH-3596 |
| 79 | Uredba on unemployed mothers | 21/22 (item 1161, p. 2399), 4/23 (item 326, p. 651) | In force | MH-3596 |
| 101 | Pravilnik o načinu isplate i kontroli | 15/23 (item 891, p. 2165) | In force; ended a rulebook of 2019 that was not in the gazette | MH-3596 |
| 77 | Instrukcija (finance) on paying the compensation to budget employees | 6/25 (item 435, p. 440) | In force | MH-3596 |
| – | Instrukcija on the monthly amounts, 2026 | 6/26 (item 507, p. 810) | Yearly, from 1. 1. 2026 | MH-3597 |
| 80, 83 and others | Decisions of the Government for 2026: kindergarten, transport, ill children, persons with disabilities, unemployed and employed mothers, school meal | 2/26 (items 144–150, pp. 119–122) | Applied to 31. 12. 2026; those for 2027 not found | MH-3597 |
| 88 and others | Decisions for 2026: maintenance in foster families; one-off aid for the third and further child | 6/26 (items 408, 409, p. 665) | Applied to 31. 12. 2026 | MH-3597 |
| – | Programs: materially endangered persons; subsidising preschool | 8/26 (item 583, p. 1068); 11/26 (item 826, p. 1413), 12/26 (item 861, p. 1486) | Yearly | MH-3597 |
| – | Odluka on social, health and veterans' rights of returnees to RS and Brčko | 8/12 (item 519) | Uncertain: no repeal found | MH-3597 |

Ended, not to be ingested for the law in force: the rulebook on space, staff and equipment for children and youth 8/13 (item 329) and the earlier conditions 8/13 (item 328), by 1/16; the rulebook on medical commissions, by 2/22 (item 272, p. 218); the transport decisions 6/25 (items 360, 361), by 12/26 (items 853, 854).

### Doubts and gaps

- **Share in buying devices**: 6/24 ends 2/18 and 12/19, which 15/20 (p. 1461) had already ended, and does not name 15/20 or its changes 5/22 (item 301), 2/23 (item 173), 16/23 (item 910).
- **Training**: 6/24 ends only 9/14 (p. 355), which 5/19 had already ended, and does not name 5/19.
- **Housing**: no repeal of the decree of 2011 or of the credit decision was found, but čl. 23 st. 4 of 8/26 gives the matter to the Ministry. No act of the Ministry was found.
- **Acts the veterans' law asks for and none found** (gazette and `vladatk.gov.ba`): čl. 18 st. 3, 19 st. 2, 26 st. 3, 48 st. 2 (Government); 23 st. 4, 31 st. 2, 33 st. 3, 34 st. 5, 41 st. 3 (Ministry). Recorded as unavailable. The Ministry has acts that it did not publish: later repeal clauses name them.
- **Acts the social protection law asks for and none found**: čl. 10, 17 st. 4, 18 st. 8, 23, 31 st. 3, 41 st. 2, 49 st. 2, 80 st. 8, 88 st. 4, and the instruction on the school meal. Recorded as unavailable.
- **Burial costs of displaced persons** (registers: items 163/2010, 505/2011): only the register entries were read; not filed.
- **Health insurance**: the insurance institute's own acts are in `canton-tuzlanski--health.md` (MH-3105); MH-3400 and MH-3401 do not cover the veterans' acts listed there, MH-3593 does.

## Tuzlanski kanton: earlier texts of the social protection law, read for its wording (MH-3751)

Read on 2027-01-02 from the whole issues at `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>` with the functions of `tk_education.py`.
**Not ingested**: history of the text in force, for the readings of BIH-4382 to 4385 and 4391. The issues of 2000 and 2002 have a text layer in an old font
code ('}' for 'ć', '{' for 'š', '~' for 'č').

| Issue | File, SHA-256 | What it shows (numbers of its own text) |
|---|---|---|
| 12/00 (item 352) | `2000/sl_novine_12-2000.pdf`, `d3428a7e15488ab64811cc2b9a947a99011891a3ad26d11a2b3ffb8292c577d1` | čl. 6 st. 2: claimed where the person has residence, no length; čl. 16: the permanent allowance is the difference between the sufficient income of čl. 15 (15 %) and the household's income; čl. 17: disability benefits are no income, no source named; čl. 127: today's čl. 109 on liquidity |
| 5/02 | `2002/sl_novine_5-2002.pdf`, `1f8469fcb7f38ba045d5e44d62a6ee353d5d7ab5b8a36627e4f88c750e89a1f8` | čl. 6 st. 2: after 'prebivalište' the words 'odnosno boravište u posljednjih 6 mjeseci' |
| 5/12, first consolidated text, Croatian edition | `2012/Sluzbene_novine_TK_broj_5.pdf`, `1b534008fb5f81a3b7bf714f55f6318ed03ffeab5578fd9a0e2525656b9dc8ee` | čl. 14: 16 %; čl. 17 to 19: the care allowance; čl. 92, 93: the canton's own aid for a mother without employment, 15 %; čl. 123: today's čl. 109 |
| 7/14 (item 248), Serbian edition | `2014/SluzbeneNovineTK_BR_7_2014.pdf`, `61d60327ce6cd49ee492eb6b60d973147adfc045de66c057eb4293cfd5ea7522` | čl. 1 to 3: čl. 17 to 19 deleted, the care allowance struck from čl. 123, every allowance ended |
| 11/15 (item 594) | `2015/Sluzbene novine TK br. 11 - 2015.pdf`, `674c5549ac0c4d15a06434324231a8bbb7ce002eac464483fda5bee7e00a5227` | čl. 4: today's čl. 15 st. 4 with its list, without 'ostvareni u skladu sa …' |
| 5/22, Croatian edition | `2022/SluzbennovineTKBR5-2022.pdf`, `de557ba6a7a423701c2b2d9e7e6f33417ae7aec33d5527ef95b48acb94702dd9` | čl. 2: the aid for a mother without employment (čl. 92) only if the canton's budget has the money, under a Government decision; čl. 4: čl. 93 deleted |
| 19/22 (item 1123) | `2022/Službene novineTK BR. 19-2022.pdf`, `7bf27da0a81844ea0e2e396d5c71192f284a4b0fa4222926d6d0ab1b49731864` | čl. 3: the law on support to families with children added to čl. 15 st. 4, where 'Federalnim zakonom' already stood; čl. 13: today's čl. 79; applied from 9. 10. 2022 |

4/18, 12/20, 22/21, 5/22, 8/22, 10/22 and 14/22 were searched for a change of čl. 15 st. 4: none has one. **13/16 was not found** under the file names
tried (404); it probably added 'ostvareni u skladu sa …'.
