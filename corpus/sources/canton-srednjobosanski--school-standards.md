# Sources: Srednjobosanski kanton: school standards

Part of `corpus/sources/canton-srednjobosanski.md`, which names the other parts.

## SBK: textbook standard, pedagogical standards, criteria on redundant teachers (MH-3190)

Read on 2027-01-01 with `scripts/corpus/sbk_school_standards.py`, which holds the addresses and SHA-256 of the files. `mozks` is
`https://mozks-ksb.ba/wp-content/uploads/`, `sbk` is `https://www.sbk-ksb.gov.ba/media/documents/`.

| Act (`canton-srednjobosanski/…`) | Gazette page read | File |
|---|---|---|
| `pravilnik-o-udzbenickom-standardu` | 6/24, item 768, pp. 2757–2761; 4/26, item 378, p. 1641 | `sbk` `Binder%206.pdf`, `NOVINEE%204-26.pdf`, text layer |
| `kriteriji-i-procedure-zbrinjavanja-nastavnika` | 11/20, item 679, pp. 3003–3007 | `sbk` `sluzbene/2020/Slubene%20novine%20SBK%20br.11%20%20-%202020.pdf`, text layer |
| `pedagoski-standardi-za-srednje-skole` | 15/02, item 332, pp. 761–776 | `mozks` `2019/11/Pravilnik-o-pedagoskim-mjerilima-za-srednje-skole.pdf`, scan |
| `pedagoski-standardi-za-predskolski-odgoj-i-obrazovanje` | 17/04, item 360, pp. 1283–1288; 8/06, item 357, p. 979 | `mozks` `2024/06/Pravilnik.pdf`, scan of both |
| `pravilnik-o-pedagoskim-mjerilima-za-osnovne-skole` | none found: 8/05 is the Ministry's statement | `mozks` `2019/11/Pravilnik-o-pedagoškim-mjerilima-za-osnovne-škole.pdf`, made in Word |

**Which criteria are in force.** The Ministry's undated scan "Kriteriji i procedure za zbrinjavanje nastavnika" (2021/09) is the act of
11/20, item 679. Its čl. 16 ends the earlier criteria, so those of 9/18 (and 4/13, item 146) are repealed and were not ingested. The
gazette page is the source; the scan numbers some paragraphs differently and has 22. 7. 2020 by hand where the gazette prints 21. 7. 2020.

**Unavailable** (searched: the Ministry's pages and media library, the web, the gazette's site, which starts with 2013; the Wayback
Machine refused the query with 429):

- 17/04, p. 1289 and after: the end of čl. 16 and every later article of the preschool standards.
- 15/02: the lines cut at the foot of some pages of the scan, marked `[…]`; what the Croatian column has there is in `meta.json`.
- 8/05: its gazette page, item number and date.
- The changes of the secondary school standards for the school year 2020/2021: only the Government's consent is printed (11/20, item 660).

**Later amendments.** Looked for in the registers of 2016 and 2020–2025 and the issues of 2013–2019 and 2026 (to 15/26): only 4/26, for the
textbook standard. Issues between 2003 and 2012 are not posted, so a change in those years cannot be excluded.

**Reading the files.** Plain extraction of 8/05 drops three table cells (12 and 15 in chapter II, the 2 of row 1. 8. in chapter V); the
layout mode of pypdf has them. The points table of 11/20 čl. 12 runs together in the text layer and is set by hand.
