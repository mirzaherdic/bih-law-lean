# Sources: Federation of BiH: bankruptcy and liquidation

Part of `corpus/sources/fbih.md`, which names the other parts.

## Bankruptcy and liquidation laws (MH-2321)

Built by `scripts/corpus/insolvency.py`. Read on 2026-12-26. Brčko's two laws: `corpus/sources/brcko.md`, the same heading.

| Act, gazette | Text used | SHA-256 |
|---|---|---|
| Zakon o stečaju, 53/21 | Government's register, `/bosanski/zakoni/2021/Zakoni/15BOS.htm` | `6a0862c6a544f8b5fd058e114a2e7eece8b5c036f1abc3368a283e32a20e0326` |
| the same, second copy | Parliament, `Usvojeni materijali_2021/Zakon o stecaju bos.pdf` | `eb9c21205ba0c38de21f455b7a33a7a86b31e37a2e6e8e8bb2d456413c77d949` |
| Zakon o dopunama, 19/25 | Government, `/bs/11-zakon-o-dopunama-zakona-o-stecaju` | the page carries the day's news, so its hash changes |
| the same, second copy | Parliament, `Usvojeni materijali_2025/B Zakon o dopunama Zakona o stečaju.pdf` | `e110d6a0246d154b2aa3164e64dc8f2d0fd03b65026987558c49ff13ee42b4f2` |
| Zakon o likvidacionom postupku, 29/03 | Government's register, `/bosanski/zakoni/2003/zakoni/33bos.htm` (Croatian: `33hrv.htm`) | `2a8a3fc38ff9915f3c7f259772ff4007e1ff315a8adc059ec8878aafdec5d6d0` |

- **Address**: the 2021 register links 53/21 on the old server 80.65.161.138, which does not answer; the same path on fbihvlada.gov.ba does.
- **Comparison**: 53/21 has the same words in both copies (30 differences in spacing, punctuation, a repeated title, capitals). 29/03 has no second Bosnian copy.
- **Amendments**: the act lists of Službene novine FBiH 2003–2026 (`gazette_toc.py --match STEČAJ --match LIKVIDAC`) name 53/21 (7. 7. 2021), 19/25 (14. 3. 2025) and 29/03 (30. 6. 2003), and no other act that amends them. Not
  conclusive: 2012/072, 2018/090, 2019/059, 2019/061, 2022/004, 2022/005. The rulebooks of 53/21 čl. 297 are in 4/22 (14. 1. 2022); none under čl. 75a was found.
- **Not read**: the gazette pages. **Not ingested**: the repealed Zakon o stečajnom postupku (29/03, 32/04, 42/06, 52/18), which still governs procedures opened under it, and those rulebooks.
