# Sources: Srednjobosanski kanton: health insurance law and bylaws

Part of `corpus/sources/canton-srednjobosanski.md`, which names the other parts.

## SBK: health insurance law and bylaws: the survey (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below were not in the corpus then. MH-3394 ingested the insurance law, co-payment, sick pay, medical devices and the statute (the section below, which corrects this table); the others may not be cited until ingested. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The insurance institute has a new site, `https://zzo-ksbsbk.com.ba` ('Zakoni i pravilnici', 'Pravilnici', 'Premije', 'Ortopedska pomagala', 'Statut'); paths below are under `/wp-content/uploads/`. Issues of the gazette from 2013 on are in the Government's archive. Ingest: MH-3394.

| Subject | Act | Gazette (Službene novine SBK) | State |
|---|---|---|---|
| **Health insurance law** | Zakon o zdravstvenom osiguranju | 13/00, 13/02, 11/04, 5/05, 12/09, 10/12, 12/15 (item 501, čl. 101), 11/21 (about item 586), 12/25 (item 1221, p. 4842) | Base text **found**: `2021/02/ZAKON-O-ZDRAVSTVENOM-OSIGURANJU-SBK.pdf` (35 pages, text layer, 123 articles). 12/15 (`2021/02/zakon-o-izmjeni-zakona-o-zdr_osig.pdf`, scan), 11/21 (`2026/12/Zakon-o-izmjeni-Zakona-o-zdravstvenom-osiguranju-2021.pdf`) and 12/25 (gazette archive) are readable. **13/02, 11/04, 5/05, 12/09, 10/12 not found** |
| Health care law | Zakon o zdravstvenoj zaštiti | 13/00, 13/02, 13/03 | **Unavailable**: only in a subscription database and as a user upload; not on the institute's site. The search ends here |
| Co-payment | Decision on the premium and the insured persons' share | 11/08 (item 560, p. 1436, 18. 12. 2008), change 12/15 (item 504; found by MH-3394) | Readable, scan of 10 pages (`2026/12/Odluka-o-premiji.pdf`) |
| Sick pay | Rulebook 05-4-22/16 of 28. 1. 2016 | 2/16 (item 80, p. 834), changes 12/19 (item 718, p. 3278), 3/22 (p. 1499), 4/22 (item 431, p. 1882), 5/23 (item 481, p. 1910), 12/26 (item 949, p. 3673) | Readable (`2021/04/Pravilnik_refundacija-placa-na-bolovanju.pdf`; changes in `2026/12/`) |
| Medical devices | Rulebook 08-33-641/26 of 27. 1. 2026 with the list | 4/26 of 18. 3. 2026 (item 374, p. 1354), change in the same issue (item 375, p. 1361) | Readable in the gazette and at `2026/02/2.Pravilnik-ortopedska-pomagala.pdf`, `3.Lista-ortopedskih-pomagala.pdf`. Replaces 4/08 with its 17 changes to 11/25 |
| Statute of the institute | Statut | 16/12, changes 5/17, 3/22 (item 284 or 285), 1/24 | Readable (`2021/02/Zavod_statutB.pdf`, `…H.pdf`, `Odluka_o_izmjeni_statuta.pdf`); 1/24 (item 18) read by MH-3394 |

- **Which text the posted insurance law is.** It prints no gazette number. Its čl. 101 lacks the wording of 12/15 and its čl. 95 asks for the Government's consent where the statute of 2012 names the Assembly's: it seems to be the original of 13/00, at least older than 12/15. The five missing amendments mean that the current text cannot be fully established. The ingest must say so and may state nothing as current law without checking it against later acts.
- **Site only**: assisted reproduction (2021), treatment in the other entity (3. 2. 2025). Ingest: MH-3618.
- The 'Zakon o pravima pacijenta' on the site is the federal law.
- **Pharmacies** and **treatment outside the canton**: no act found, only a list of contracted pharmacies.
- The veterans' aid for devices (changed in 4/26 and 8/26) belongs to veterans' rights.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## SBK: health insurance law and bylaws ingested (MH-3394)

Read on 2027-01-02. Recipe: `scripts/corpus/sbk_health_insurance.py` (URLs, SHA-256 and pages of every file are in it); base texts in `scripts/corpus/transcribed/canton-srednjobosanski-<slug>.txt`, compared letter by letter with the files.

| Act | Base text | Changes applied |
|---|---|---|
| `zakon-o-zdravstvenom-osiguranju` | the institute's copy | 12/15 (item 501), 11/21 (item 586), 12/25 (item 1221) |
| `pravilnik-o-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-place-…` | 2/16 (item 80, pp. 765–767) | 12/19 (718), 3/22 (285), 4/22 (431), 5/23 (481, p. 2097), 12/26 (949, p. 3621) |
| `pravilnik-o-pravu-osiguranih-osoba-na-koristenje-ortopedskih-…` | 4/26 (item 374, pp. 1633–1639) | 4/26 (item 375) |
| `odluka-o-premiji-…` | 11/08 (scan of pp. 1436–1444, `2026/12/Odluka-o-premiji.pdf`, pages 1–9; page 10 is 12/15) | 12/15 (item 504) |
| `statut-zavoda-…` | the institute's `Zavod_statutB.pdf`, checked with `…H.pdf` | 5/17 (item 187), 3/22 (item 284), 1/24 (item 18) |

- **13/02, 11/04, 5/05, 12/09 and 10/12 are unavailable**: the gazette's archive begins in 2013, and neither the institute's site nor a web search has them. The search ends here.
- **The institute's copy of the law** applies none of the changes that can be read, so nothing shows that it applies any of the missing ones.
- **The institute's `Odluka_o_izmjeni_statuta.pdf`** (29. 4. 2016) is a draft; 5/17 differs from it.
- **Later changes**: the registers of 2016 and 2020–2025, and the contents of 1/26–15/26, list none besides those applied. 15/26 still cites the co-payment decision as '11/08 i 12/15' (the institute's financial decision for 2027, čl. 14); 12/26 cites the sick pay rulebook and the statute with the changes applied here.
- **Archive file names mislead**: `sluzbene/2024/Binder2.pdf` is 1/24, `Binder2.pdf` is 2/24, `files/SN%20-%20br.%2012.pdf` is 12/26, `novine%2012%20slz.pdf` is 12/25.
