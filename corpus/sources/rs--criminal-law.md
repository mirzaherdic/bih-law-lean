# Sources: Republika Srpska: criminal law

Part of `corpus/sources/rs.md`, which names the other parts and still holds the section on the Criminal Code's chapters (MH-584).

## Juvenile justice law (MH-2315)

`corpus/rs/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku`, built by `scripts/corpus/rs_juveniles.py`. Read on 2026-12-26.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku | 13/10 | National Assembly, adopted text (.doc in a .zip), Cyrillic copy of the page `/ci/akti/usvojeni-zakoni/…`; the Latin copy (`/la/`) is a damaged file |
| izmjene i dopune | 61/13, 68/20 | the same site; both also in Latin letters, the same words |

- **Amendment check**: act lists of Službeni glasnik Republike Srpske (`gazette_toc.py --gazette rs --match MALOLJETNI`), 2010 to 2026: 13/10 (22. 2. 2010), 61/13 (19. 7. 2013), 68/20 (13. 7. 2020) and no other
  amending act. Issues not conclusive: 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104.
- **Not read**: the gazette pages of the three acts (web.archive.org did not answer on 2026-12-26).
- 86/19 has only an Assembly conclusion on the draft that became 68/20; the rulebooks the lists show (101/10, 52/15, 88/23) and the Government's decree 10/10 are bylaws, not ingested.

## Confiscation of property derived from crime; corruption, organised and economic crime (MH-2825)

`corpus/rs/zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela` and
`corpus/rs/zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala`, built by
`scripts/corpus/rs_confiscation_corruption.py`. Read on 2026-12-29.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela | 65/18 (16. 7. 2018) | the whole gazette issue, text layer, Cyrillic: `auoirs.net/wp-content/uploads/2020/03/broj-065.pdf` (Agencija za upravljanje oduzetom imovinom RS) |
| Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala | 39/16 (18. 5. 2016) | gazette pages, text layer, Cyrillic: `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/41330` (Republičko javno tužilaštvo) |
| Zakon o izmjeni i dopunama | 91/17 (4. 10. 2017) | the same, `…/download/157825` (pp. 3–4 of the issue) |

- **Republic Public Prosecutor's Office** (`rt-rs.pravosudje.ba`): its law list as JSON,
  `https://portalfo1.pravosudje.ba/vstvfo-api/news-categories//news?insId=108&categoryId=6434&rowStart=1&rowEnd=150&lang=S` (bylaws:
  `categoryId=6450`), names the gazette pages it posts, files at `…/vstvfo-api/vijest/download/<id>`: also the public prosecution law
  69/16, 48/24, the Criminal Code with its amendments to 85/25, the criminal procedure law to 15/21, and the prosecution's rulebook.
  The text in the body of an article page is an unofficial consolidation and is not used.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2016 to 2026 (to issue 124/2026; `gazette_toc.py --gazette rs`, titles
  with 'oduzimanju … imovine', 'korupcij', 'kriminal', 'oduzet'): no act on either law besides 91/17. Issues not conclusive: 2016/075, 099;
  2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The Constitutional Court of BiH's overview of its rulings on RS acts
  (`ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_1793622859.pdf`) names neither. Decisions of the RS Constitutional
  Court were not searched one by one (the act lists name none on these laws).
- **Not compared**: the National Assembly's adopted texts; `narodnaskupstinars.net` refused every connection on 2026-12-29.
- **Bylaws under 65/18** shown by the act lists, not ingested: rulebooks of the Ministry of Justice on the identity card (100/18), on the records
  and registers of the Agency (21/19) and on the management of confiscated property (91/20). The Agency's page 'Подзаконски акти'
  (`auoirs.net`) posts only the issues with its internal organisation rulebook (86/20, 11/21, 80/23, 14/25, 89/26). No title in the act lists shows
  the rulebook on the costs of keeping the property (čl. 51 st. 2).
