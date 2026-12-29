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
