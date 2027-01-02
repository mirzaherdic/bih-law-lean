# Sources: Hercegovačko-neretvanski kanton: social protection, families with children, veterans

Part of `corpus/sources/canton-hercegovacko-neretvanski.md`, which names the other parts.

## Social protection, families with children and veterans of Hercegovačko-neretvanski kanton (MH-3051)

Tier 2, Pensions and social security (inventory `documentation/tier2/mh-2790.md`). Recipe: `scripts/corpus/hnk_veterans.py`. Searched on 2026-12-29.

| Act | Gazette | Status |
|---|---|---|
| Zakon o dopunskim pravima branilaca i članova njihovih porodica | Službene novine HNK 6/18, 4/21, 7/22, 11/23 | ingested |
| Zakon o socijalnoj zaštiti / socijalnoj skrbi | 1/25: a new law adopted on 23. 12. 2024, not an amendment | **no readable official text found** |
| Zakon o materijalnoj podršci porodicama s djecom / potpori obiteljima s djecom | 9/22, 11/23, 1/25, 12/25 | **no readable official text found** |

### Veterans

- The canton's Ministry for veterans has its own site, `https://mb.hnzk.ba`: pages `/hr/mbhnz-akti-4` (laws), `-5` (rulebooks) and `-16` (forms). Rows:
  `/api/table/mbhnz-akti-4?domain=https%3A%2F%2Fmb.hnzk.ba&searchTerm=&page=1&pageSize=100`; files on `https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/…/assets/2026-05-26/`, which
  answers from the runner. Bosnian and Croatian editions of the gazette pages and an unofficial consolidated text of 10. 1. 2024 for each. The Bosnian pages have a text layer except 11/23.
- The City of Mostar's copy (`https://mostar.ba/storage/2024/10/Zakon-o-dopunskim-pravima-branitelja-i-clanova-njihovih-obitelji-u-HNZ-K.doc`), the lead of the inventory, is an unofficial
  consolidated text: used for comparison only, as is the Ministry's (which rewords the law in places).
- The by-laws on the Ministry's lists: the Government's regulation on priority in recruitment (1/24, 5/25, 6/26, with an unofficial consolidation), an instruction 8/26 and eleven
  rulebooks (14/25, 12/25 twice, 10/24, 7/24, 7/23, 2/19, 1/19 with 6/21, 8/18, 9/18, 8/18 with 12/22).

### Social protection and families with children: what was searched

- The **Ministry of Health, Labour and Social Welfare** (`https://mzrss.hnzk.ba`, table 'Zakoni HNZ-K - Sektor socijalne skrbi') lists both laws. Attachments: `Preuzmi.rtf` (Bosnian) and
  `Preuzmi-1.rtf` (Croatian) of the social protection law 1/25; `Zakon-o-materijalnoj-potpori-obiteljima-s-djecom-HNZ-K.pdf` (9/22), `Preuzmi-3.pdf` and `Preuzmi-4.pdf` (1/25) of the other;
  11/23 has no file. All are on `static.vijeceministara.gov.ba`, which the runner cannot reach (every request times out, `corpus/SOURCES.md`); the same paths on the canton's own file host answer 404/403.
- The Ministry's **former site** `mzrss-hnz-k.ba` no longer resolves. In the Wayback Machine the captures of the 9/22 law and of `2025/04/Preuzmi-3.pdf` and `-4.pdf` hold only the site's bot check,
  `2025/05/Preuzmi.rtf` and `Preuzmi-1.rtf` were not captured (404), the page of 11/23 has no attachment. The static host has no capture. Read there: the ministry's instruction on applying
  the family law, 3/25 of 10. 2. 2025, item 157 (`2025/04/Preuzmi-1.pdf` Croatian, `-2.pdf` Bosnian; both captures cut off at 5,242,880 bytes, first two pages only), an earlier instruction
  (`2024/08/Naputak-za-primjenu-Zakona-o-materijalnoj-potpori-obiteljima-s-djecom.pdf`, cut off, not read), and the Government's decision of 24. 4. 2025 under čl. 82 st. 2 of the social protection law
  (`2025/05/Preuzmi-1.pdf`). None gives the text of a law.
- The **Assembly's** sites (`skupstina-hnk.ba`, `skupstina-hnz-k.ba`, posts through the WordPress API): report the adoption of 1/25 and of a further amendment to the family law (12/25 of 6. 8. 2025, item 544;
  adopted 31. 7. 2025), no texts; no later amendment to 23. 12. 2026. The Government's site and the City of Mostar's: nothing.
- `konjic.ba` holds the **draft** of the social protection law of July 2022 (`https://www.konjic.ba/ba/images/2023/Nacrt-Zakona-o-socijalnoj-zatiti.pdf`): not the law as adopted, not used.
- Commercial and law-office copies turned up by the web search were not opened: they are no source.

To try again: the static host from another network, or a new home for the Ministry's files on the `hnzk.ba` host.

## By-laws on veterans of Hercegovačko-neretvanski kanton, part 1 (MH-3292)

Recipe: `scripts/corpus/hnk_veterans_bylaws.py` (files, SHA-256 and notes in `hnk_veterans_bylaws_notes.py`). Read on 2027-01-02 from the same lists (`mbhnz-akti-4`, `-5`),
Bosnian editions; each has a Croatian one beside it, not read.

| Act | Gazette | File |
|---|---|---|
| Uredba o jedinstvenim kriterijima i pravilima za zapošljavanje branilaca | 1/24, 5/25, 6/26 | 1/24 a scan; 5/25, 6/26 and the unofficial consolidated text of 26. 5. 2026 with a layer |
| Instrukcija o bližoj primjeni odredbi i kriterija vrednovanja | 8/26 | layer; the form of Prilog 1 is printed turned |
| Pravilnik o ostvarivanju prava na stambeno zbrinjavanje | 12/25, item 558 | scan, turned by 180° |
| Pravilnik o postupku ostvarivanja prava na pomoć u projektima samozapošljavanja | 12/25, item 559 | scan, turned by 180° |
| Pravilnik o ostvarivanju prava na olakšice kod plaćanja naknada u obrazovnim ustanovama | 14/25 | layer that loses c, ć, š and ž; the last page an image |
| Pravilnik o kriterijima i postupku ostvarivanja prava na medicinsku prevenciju i rehabilitaciju | 10/24 | layer that runs words together |

- Not found: the Minister's first instruction on the regulation (8. 4. 2025, broj 01-02-890/25-10; on neither list, ended by 8/26), and the days on which the Government consented to the two rulebooks
  of 12/25, on which their entry into force depends (they apply from 7. 8. 2025 in any case).
- Superseded and not ingested: the rulebooks on housing 2/19, 7/21, 2/23, self-employment 7/23, fees 10/22 and rehabilitation 2/19, 6/22. The other by-laws on the lists: MH-3293.

## By-laws on veterans of Hercegovačko-neretvanski kanton, part 2 (MH-3293)

Same recipe; files, SHA-256 and notes in `scripts/corpus/hnk_veterans_bylaws_aid_notes.py`. Read on 2027-01-02 from the list `mbhnz-akti-5`, Bosnian editions.

| Act | Gazette | File |
|---|---|---|
| Pravilnik … na jednokratnu novčanu pomoć pri liječenju i … za stanje socijalne potrebe | 7/24, item 316 | layer |
| Pravilnik … na sufinansiranje troškova smještaja u gerijatrijske centre | 7/23, item 489 | scan |
| Pravilnik … na doškolovanje, stručno osposobljavanje i prekvalifikaciju | 2/19, item 140 | scan |
| Pravilnik … na ortopedska i druga pomagala | 1/19, item 80; 6/21, item 412 | scans |
| Pravilnik … na zdravstveno osiguranje, with Obrazac 1 and 2 | 8/18, item 594 | layer |
| Pravilnik … za pokrivanje troškova sahrane/dženaze | 8/18, item 593; 12/22, item 838 | scans |
| Pravilnik … za … podizanje nadgrobnog spomenika/nišana ili spomen obilježja | 9/18, item 653 | scan |

- **Not found: 4/19 on the orthopaedic aids.** 6/21 cites that rulebook as '1/19 i 4/19' in its Bosnian and its Croatian edition; the Ministry's list names only 1/19 and 6/21. Searched: the Ministry's lists
  (laws, rulebooks, forms), its former address `www.mbhnz-k.ba` (redirects to `mb.hnzk.ba`), three web searches. The Wayback Machine answered 429 (automated traffic refused) on 2027-01-02, so whether it holds
  captures of the former site is not known: the one place left to try.
- Still in force as far as the Ministry shows: the rulebooks of 2018 and 2019 are on its list of 26. and 27. 5. 2026 with no later act, and its forms of 14. 9. 2026 still carry the numbers of their forms
  (orthopaedic aids 1 and 2, health insurance 1 and 2, funeral 1, gravestone 1). No such form is posted for the retraining rulebook, whose applications follow a public call (čl. 7).
- The Croatian edition (not ingested) settles one clause: 12/22 čl. 1 amends čl. 1 of the funeral rulebook, where the Bosnian edition prints čl. 2 st. (1).
- The gazette's forms of 1/19, 8/18 (funeral) and 9/18 are not among the pages posted.
