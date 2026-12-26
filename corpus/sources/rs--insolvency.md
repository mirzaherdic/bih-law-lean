# Sources: Republika Srpska: bankruptcy and liquidation

Part of `corpus/sources/rs.md`, which names the other parts.

## Bankruptcy and liquidation laws (MH-2322)

Built by `scripts/corpus/rs_insolvency.py` (`rs_education.build`). Read on 2026-12-26.

| Act | Adopted text (narodnaskupstinars.net) | Gazette page |
|---|---|---|
| Zakon o stečaju, 16/16 (2. 3. 2016), 296 articles | `Zakon_o_stecaju_la.zip` (Latin, legacy .doc; most paragraph and item numbers are Word list numbers and lost) | `66_1. Закон о стечају.pdf` of the Republic Geodetic Administration (rgurs.org), Wayback Machine 20250620071446 |
| Zakon o likvidacionom postupku, 82/19 (4. 10. 2019), 62 articles | `Zak o likvidacionom postupku_la.zip` (Latin) | `Zakon o likvidacionom postupku broj 082 19.pdf` of the Ministry of Economy and Entrepreneurship (vladars.rs), Wayback Machine 20260107011106 |

- **rgurs.org** sends an incomplete TLS chain; the Wayback copy was used, not a disabled check.
- **Checks**: both texts pass the comparison with their gazette page word by word, then with case and punctuation. Bankruptcy law: 632 numbers restored from the page, 298 corrections to
  its wording; liquidation law: 6 corrections. Titles and two sentences the .doc breaks over two lines are joined (`join_lines`).
- **Amendment check**: `gazette_toc.py --gazette rs --match STECAJ --match LIKVIDAC` for 2016 to 2026 (issue 124) names no law amending either act. Inconclusive lists: 75, 99 (2016), 55, 110 (2018),
  113 (2020), 3 (2021), 116 (2022), 74, 104 (2024). The Assembly's list of adopted laws has only these two (and the repealed Zakon o stečajnom postupku).
- **Constitutional Court of RS**: the decision of 31 March 2021 (`ustavnisud.org/OdlukeTxt.aspx?id=4003`) did not accept an initiative against čl. 11 and 12 of the liquidation law. Other decisions were not searched.
- **Bylaws seen in the act lists, not ingested** (outside the issue): 105/16 (examination programme), 11/17 (trustees' code), 54/17 (standards for managing the estate), 30/18 (trustees' fees), 40/20 (forms of the
  liquidation proposal), 45/20 (liquidation trustees' fees); the lists of trustees.
