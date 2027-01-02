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

## Capital assessment, supervisory review, buffers and banking groups: norms (MH-3428)

Acts in `corpus/fbih/`, 455 norms, written by `scripts/corpus/fbih_bank_risk_norms.py` from `fbih_bank_capital_norms.txt`:

- `odluka-o-internom-procesu-procjene-adekvatnosti-kapitala-i-internom-procesu-procjene-adekvatnosti-likvidnosti-u-banci` (ICAAP and ILAAP; 16/19, 30/20, 92/25): 102
- `odluka-o-postupku-supervizorskog-pregleda-i-procjene-banke` (SREP; 94/21, 101/24, 98/25): 160
- `odluka-o-utvrdjivanju-dodatnih-kapitalnih-zahtjeva-i-mjera-za-ogranicavanje-sistemskih-rizika` (SyRB; 98/23, 100/25): 53
- `odluka-o-nacinu-utvrdjivanja-sistemski-znacajne-banke-i-zastitnog-sloja-kapitala-za-sistemski-znacajnu-banku` (96/24): 32
- `odluka-o-zahtjevima-za-konsolidovanu-bankarsku-grupu` (81/17, 43/22, 55/24): 108

**Dates in the norms**

- `applies_from` stands on the provisions whose rule an amendment changed or added: ICAAP čl. 6 st. 3, čl. 7 st. 4, čl. 17 st. 2 (31 March; 30 April until 31. 12. 2025) and st. 3 from 1. 1. 2026; SREP, 98/25, from reporting with the financial date 31. 12. 2025; SyRB čl. 4 st. 3 and 4, čl. 6 st. 5 and 7 and Prilog 1 from 30. 6. 2024. Changes of words only are in `meta.json`, `validity`.
- SyRB čl. 3 (repealed by 100/25) has no norms.

**Errors of the text, recorded as printed with a condition**

- Groups čl. 8 st. 6: the 'minimalna stopa finansijske poluge' is cited to čl. 41 st. 2 and 9 of the capital decision (how the ratio is calculated; what a bridging loan is). The minimum, 6%, is in its čl. 38 st. 1 tač. d. 55/24 put 'st. (2) i (9)' there.
- Groups čl. 14 st. 3: the exception from the supervisory board's approval is cited to čl. 93 st. 7 of the Zakon o bankama, which bans loans to shareholders in the bank's first year. The exceptions are in st. 4.
- Groups čl. 4 st. 6 'iz prethodne tačke'; SREP čl. 3 st. 1 'kvalitativnih i kvalitativnih'.

**Places to compare in the search (MH-3429; leads, not findings)**

- SyRB: who sets the rate. The Agency determines it (čl. 6 st. 6); the banks determine it under Prilog 1 (čl. 6 st. 7). The Agency reviews the duty every two years (čl. 6 st. 4), the thresholds every year (Prilog 1 tač. 1.8).
- SyRB Prilog 1 tač. 1.1: no rate for an NPL ratio of exactly 5% or an ECL ratio of exactly 65%; tač. 1.2 has the duty start above 5% or under 65%.
- Systemically important banks: the methodology is set by this decision of the Agency, while the Zakon o bankama čl. 141 st. 1 and the capital decision čl. 45 st. 1 want it set jointly with the Central Bank, the Deposit Insurance Agency and the RS Agency. The preamble names no joint act.
- Systemically important banks: the rate may be 0% (čl. 5 st. 3), but the lowest rate of Tabela 2 is 0.5%.
- SREP čl. 4 st. 4: rules for combining the ratings for strong, weak and inadequate control, none for adequate control (rating 2).
- SREP čl. 15 st. 2 and čl. 16 st. 2: the total rating is an arithmetic mean, the increases of the capital ratio are given for ratings 1, 2, 3 and 4 only. Neighbouring ranges share their boundary (0.5%, 1%, 2.5%).
- SREP čl. 16 st. 7: P2G 'nije obavezujući'; st. 8 and 10 set duties for it and st. 13 allows other measures against a bank that disregards it. Compare the Zakon o bankama čl. 27 st. 5 tač. c.
- SREP čl. 16 st. 10 (30 days for the revised plan whenever capital falls under the P2G) and st. 12 ('unutar odgovarajućeg vremenskog okvira').
- SREP čl. 10 st. 7 rests the rating, also of the control of market risk, on st. 1 to 5; the control is assessed in st. 6.
- Groups čl. 7 st. 7: the ultimate parent 'nije obavezno' to include a member under 1%; the Zakon o bankama čl. 126 st. 1 says such members 'ne uključuju se'. The law compares with the 'nadređeni član', the decision with the 'matično ili zavisno društvo'.
- Groups čl. 7 st. 9 speaks of the consolidated calculation, čl. 14 of the capital decision, which it cites, of the individual and sub-consolidated one.
- The RS Agency's decisions on the same matters: `rs/odluka-o-metodologiji-za-utvrdjivanje-sistemski-znacajnih-banaka-…`, `rs/odluka-o-zastitnom-sloju-kapitala-za-sistemski-znacajne-banke`, `rs/odluka-o-stopi-i-nacinu-odrzavanja-zastitnog-sloja-kapitala-za-strukturni-sistemski-rizik`, `rs/odluka-o-zahtjevima-na-konsolidovanoj-osnovi-za-bankarsku-grupu`.

**Reading notes**

- SREP: the rating tables of čl. 6, 7 and 9 to 14 have one norm per rating (32 in all), which names every criterion. The criteria of control that čl. 9 to 12 and 14 print alike are written once in the `.txt` (`= C1` to `= C4`).
- Groups čl. 2 mostly refers to the definitions of the Zakon o bankama: one definition per term with the reference. The forms OKS 1 to 3 are not ingested.
- `coverage.py` does not count the annexes: SyRB Prilog 1 has 12 norms, one for each of its points, Prilog 1 on systemically important banks one for the sources of the ten indicators.
