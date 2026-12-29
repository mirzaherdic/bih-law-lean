# Sources: Bosansko-podrinjski kanton Goražde: social protection and veterans

Part of `corpus/sources/canton-bosansko-podrinjski.md`, which names the other parts.

## BPK Goražde: social protection and veterans' supplementary rights (MH-3049)

Acts: `corpus/canton-bosansko-podrinjski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-sa-djecom`,
`corpus/canton-bosansko-podrinjski/zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica-u-bosansko-podrinjskom-kantonu-gorazde`. Recipe: `scripts/corpus/bpk_social.py`
(functions of `bpk_education.py`); notes in `scripts/corpus/bpk_social_notes.py`; one edit list per act in `scripts/corpus/amendments/`. Read on 2026-12-29.

| Issue | Holds | File |
|---|---|---|
| 8/22, 16. 9. 2022 | social protection law, item 710, Cyrillic only | https://www.bpkg.gov.ba/media/images/2022/10/novine-08-22.pdf |
| 2/24, 11. 3. 2024 | veterans law (item 177); amending law on social protection (item 181); Bosnian | https://bpkg.gov.ba/media/images/2024/03/Broj-2.pdf |
| 3/24, 2. 4. 2024 | correction of čl. 44 of the veterans law, p. 1004–1005, no item number | https://bpkg.gov.ba/media/images/2011/07/Broj-3.pdf |
| 4/24, 30. 4. 2024 | amending law on veterans, item 426, Cyrillic | in `bpk_education.py` (`ISSUES`) |
| 6/25, 4. 6. 2025 | amending law on social protection, item 498, Croatian | in `bpk_education.py` (`ISSUES`) |
| 7/26, 4. 6. 2026 | amending law on social protection, item 632, Bosnian | https://bpkg.gov.ba/media/images/2026/06/novine-7-26.pdf |

- **Fetching.** The archive's own links go through `/ocms/../media/…`; a request with a short user agent got a 289-byte page instead of the PDF: use the links as
  the recipe has them and check the SHA-256 it records.
- **Search for other acts.** All 68 issues 1/22–15/26 have a text layer and were searched, transliterated. The issue's list (from the inventory MH-2790) lacked the correction 3/24 and the law 4/24
  on veterans. No consolidated text of either law was found. The judgment U-9/24 of the Constitutional Court of the FBiH (4/25, item 265) upheld čl. 105 st. (3) of the social protection law.
- **Repealed laws, not ingested:** social protection 10/00, 5/03, 5/05, 3/08, 2/13, 12/13, 4/14, 13/20; veterans 9/13, 11/14, 15/19, 5/22.
