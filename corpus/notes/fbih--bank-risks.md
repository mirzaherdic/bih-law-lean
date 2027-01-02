# Notes on single acts: Federation of BiH: the Banking Agency's decisions on banks' risks

Part of `corpus/notes/fbih.md`, which names the other parts. Norm conventions: `corpus/conventions/banking.md`; sources: `corpus/sources/fbih--banking.md`.

## Liquidity, interest rate and currency risk: norms (MH-3427)

Acts in `corpus/fbih/`: `odluka-o-upravljanju-rizikom-likvidnosti-banke` (39/21, 327 norms), `odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi` (98/23, 48/25, 41/26, 177 norms), `odluka-o-upravljanju-deviznim-rizikom-banke` (81/17, 37/20, 19 norms). Written by `scripts/corpus/fbih_bank_risk_norms.py` from its `.txt`.

**Dates in the norms**

- Liquidity: čl. 33 to 37 carry `applies_from` 2022-12-31; provisions on both ratios say in a condition from when they apply to the NSFR; čl. 43 st. 8 carries `applies_until` 2022-12-30, so it is not in force beside the NSFR.
- Interest rate: čl. 6 st. 3, čl. 8, čl. 10 st. 1, čl. 14 st. 5 and čl. 16 are the wording of 41/26 (`applies_from` 2026-09-30). The wording of 48/25, in force until 29. 9. 2026, has no norms; it stands in `scripts/corpus/amendments/`.
- Currency: čl. 3 st. 2 tač. b and c, 40% from 31. 5. 2020, 30% until then.

**Errors of the text, recorded as printed with a condition**

- Liquidity: čl. 33 st. 2 cites čl. 2 st. 1 tač. s and t for the ASF and RSF (they are r and s); čl. 18 st. 4 and čl. 40 st. 1 cite a 'stav (1)' of čl. 22 and čl. 7, which have one unnumbered paragraph; čl. 25 st. 1 tač. d point 7, on banks in third countries, sets its amount 'za izdavaoce iz zemalja članica'; Prilog 1 point 5 is read with 15/85.
- Interest rate: čl. 16 st. 2 and 3 cite the effects in 'stav (2)' (they are in st. 1); čl. 9 st. 1 cites a 'stav (1)' of čl. 2.

**Places to compare in the search (MH-3429; leads, not findings)**

- Liquidity čl. 24 st. 1 tač. e: 'minimalno jedan od sljedeća dva uslova', but the two conditions are joined with 'i'.
- Liquidity čl. 27 st. 1: the EUR 250 million is a maximum for each bank, while for issuers from BiH and third countries the same sentence sets a 'minimalni iznos izdanja'.
- Liquidity čl. 27 st. 6 (shares in funds cease to be recognised, no time named) and čl. 28 st. 1 (at the latest 30 days after the breach).
- Falling below the LCR: the bank notifies the Agency 'odmah' (čl. 18 st. 3), the management board 'bez odgode' and also the supervisory board (čl. 40 st. 1).
- Interest rate čl. 16 st. 7: a floor of –150 basis points up to 12 months, rising by three points a year, is –3 points at 50 years, where the text has 0%.
- 'Značajna valuta' is 5% of total liabilities in the liquidity decision (čl. 2 st. 1 tač. b) and 5% of the financial assets or liabilities of the banking book in the interest rate decision (čl. 2 tač. g), with an extension under 90%. Each is for its own decision.
- The same decisions of the RS Agency (`rs/odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi`, `rs/odluka-o-minimalnim-standardima-za-upravljanje-deviznim-rizikom-banaka`) have no norms yet.

**Reading notes**

- Points '1)' inside a lettered item (liquidity čl. 2, 22, 24 to 27, 31) have no `tač.` form: the norm on the letter names them all. Čl. 2 tač. aa to ff of the interest rate decision are further norms on the article.
- `coverage.py` does not count the annexes. Prilog 1 has one norm for each of its five points, Prilog 2 one for its formula.
