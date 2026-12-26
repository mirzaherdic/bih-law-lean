# Sources: records that cover several legal orders: Laws on weapons, public order, public gatherings and defamation, and on entity citizenship in Brčko

Part of `corpus/sources/several.md`, which names the other parts; moved here word for word.

## FBiH cantons: laws on weapons and on public order (MH-1625)

Lead of MH-1313: KZ FBiH čl. 371 against cantonal rules on handing weapons in. Searched on 2026-12-24.

| Canton | Weapons | Public order | Status |
|---|---|---|---|
| Unsko-sanski | 15/21, 16/22 | 15/10 | **Ingested** (`canton-unsko-sanski.md`) |
| Zeničko-dobojski | 9/13 – prečišćeni tekst, 1/14, 13/18 | 12/16 – prečišćeni tekst, 6/17, 10/21 | **Ingested** (`canton-zenicko-dobojski.md`) |
| Tuzlanski | 3/25, 10/26 | 9/01, 11/01, 11/07, 14/11, 5/21 | **Ingested** (`canton-tuzlanski.md`) |
| Posavski | 4/18, 11/22, 8/25 (earlier 7/09, 7/10, 9/14) | 2/16, 18/21 (earlier 5/00) | **Ingested** (`canton-posavski.md`, MH-1648) |
| Bosansko-podrinjski | 10/17, 13/19, 11/21, 16/23 (a new law was drafted in June 2026) | 11/14 (ended 10/00, 8/08, 9/08) | **Ingested** in MH-1647 (`canton-bosansko-podrinjski.md`) |
| Srednjobosanski | 12/14, 9/15, 10/22 | 3/10 | **Ingested** in MH-1649 (`canton-srednjobosanski.md`) |
| Hercegovačko-neretvanski | 5/17, 5/20 | 9/09 | **Ingested** (`canton-hercegovacko-neretvanski.md`): public order MH-1649, weapons MH-1675 |
| Zapadnohercegovački | 5/17, 16/18, 9/19, 2/21 (a new law was drafted in April 2026) | 4/09 | **Ingested** (`canton-zapadnohercegovacki--police.md`, MH-1648) |
| Sarajevo | 18/26 (ended 1/18, 13/18, 30/19) | 18/07, 7/08, 34/20 | **Ingested** in MH-1647 (`canton-sarajevo.md`) |
| Kanton 10 | 7/26 (ended 6/13, 8/13, 7/18, 6/21) | 6/23, 7/23 | **Ingested** (`canton-10.md`; public order in MH-1649, weapons in MH-1677) |

The gazette numbers of the rows not ingested come from the ministries' pages and from citations: each is to be checked in the issue itself.

## FBiH cantons: laws on public gatherings (MH-1977)

Gap found in MH-1651: ZDK public order law čl. 1 announces the conditions for public gatherings, and no article lays them down. Searched on 2026-12-25.

| Legal order | Law | Status |
|---|---|---|
| Unsko-sanski | 4/24: mirno okupljanje, javne priredbe | **Ingested** (`canton-unsko-sanski.md`) |
| Zeničko-dobojski | 18/23: mirno okupljanje, javne priredbe | **Ingested** (`canton-zenicko-dobojski.md`) |
| Tuzlanski | 1/12, 11/15: javno okupljanje | **Ingested** (`canton-tuzlanski.md`) |
| Federation | No law of its own found: the act lists of Službene novine FBiH 1996 to 2026 (issues to 100/26; `gazette_toc.py`, 'okuplj', 'skupov', 'skupu') name only a rulebook on the registrars' yearly meeting (55/15) and the appointment of a group to prepare a preliminary draft of a law on public gatherings (11/17). Not conclusive for 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22, whose lists show no act | Nothing to ingest |
| Republic law taken over | Zakon o javnim skupovima, Službene novine SR BiH 41/90, Službeni list RBiH 13/93, 13/94 | Not ingested, no free official text found. ZDK 10/16 čl. 46 ended its application in that canton. **No canton is left without a law of its own** (MH-2000: a law was found and read for each of the ten), so whether it still applies in such a canton does not arise. Only HNK čl. 20 (čl. 21 before 13/08) ends earlier law on the subject without naming it. Whether anything of it remains beside the cantonal laws was not examined, since its text was not found |
| Srednjobosanski | 10/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-srednjobosanski.md`) |
| Zapadnohercegovački | 17/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-zapadnohercegovacki--police.md`) |
| Posavski | 13/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-posavski.md`) |
| Kanton 10 | 5/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-10--police-and-weapons.md`) |
| Sarajevo | 32/09, 11/11: javno okupljanje | **Ingested** in MH-2000 (`canton-sarajevo--police-and-pay.md`) |
| Bosansko-podrinjski | 11/15: javno okupljanje | **Ingested** in MH-2000 (`canton-bosansko-podrinjski--police-and-pay.md`) |
| Hercegovačko-neretvanski | 4/00, 13/08: javno okupljanje | **Ingested** in MH-2000 (`canton-hercegovacko-neretvanski.md`) |

## Public assembly and defamation in RS and Brčko, entity citizenship in Brčko (MH-2332)

`scripts/corpus/assembly_defamation.py` (`--offline` uses `raw/`). URLs, checks and repairs: each act's `meta.json`.

| Act | Gazette | Source |
|---|---|---|
| RS Закон о заштити од клевете | 37/01 | parlament.ba, `/data/dokumenti/press-kutak/zakon_o_zastiti_od_klevete_republike_srpske_sr.pdf` (also `_bs`, `_hr`, and the FBiH law `…_federacije_bih_…`) |
| RS Zakon o javnom okupljanju | 118/08 | the National Assembly's list, a `.doc` in a ZIP |
| Brčko Zakon o zaštiti od klevete | 14/03 | the Assembly's register, Win2PDF |
| Brčko Zakon o mirnom okupljanju | 29/20 | the Assembly's register |
| Brčko Zakon o izboru i promjeni entitetskog državljanstva | 32/09 | the Assembly's register |

- **RS laws older than December 2003**: the Parliamentary Assembly's press section (`press-kutak`) posts some laws of the entities on the media in three languages, as retyped copies without the gazette number; the numbers are in the High
  Representative's list 'Adoption dates and official gazettes numbers' (ohr.int, `/ohr_archive/adoption-dates-and-official-gazettes-numbers/?print=pdf`).
- **Not read**: a gazette page of any of the five. The Internet Archive was offline on 26 December 2026, so the RS Government's archived files were not searched; a page of 118/08 would settle what follows item đ) of čl. 12.
- **Gazette lists**: the RS list of 37/01 names no law, and 38 issues of 2001 list nothing.
- **Win2PDF in Times** (14/03): `win2pdf.py` now reads its letters and quotation marks.
