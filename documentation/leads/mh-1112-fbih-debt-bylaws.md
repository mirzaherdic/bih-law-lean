# MH-1112: the eight bylaws of the FBiH debt law, second reading

MH-1090 searched the Zakon o dugu, zaduživanju i garancijama u Federaciji BiH (45/25; "D") with its eight bylaws and gave every lead of
MH-1112 a result (`mh-1090-fbih-debt.md`). This session read the eight bylaws whole again, with D čl. 1–72 and 88–94, checked those results and
looked for what was missed. "GR" is the guarantee rulebook 98/25, "ER" the external debt rulebook 98/25, "GF" the fund decision 3/26.

## Candidates added (5)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-2025 | D čl. 52 st. 6 vs GR Prilog 2, Član 2 st. 5, 3 st. 4, 4 st. 5 | duty_conflict | percentage fixed once, reduction for one fiscal year |
| BIH-2026 | GR Prilog 2 Član 3, Z-score table vs matrix | duty_conflict | base rate +30 % is not the matrix's rate |
| BIH-2027 | D čl. 45 st. 8 vs GR čl. 7 st. 1 | permission_conflict | 90 days, exception without a state aid decision |
| BIH-2028 | D čl. 45 st. 9 vs GR čl. 7 st. 1 | permission_conflict | extension for an outside adviser |
| BIH-2029 | ER čl. 4 st. 4 vs čl. 7 st. 2 d, 12 st. 1 e | permission_conflict | internal check recommended, its form required |

MH-1090 had dropped the reductions of the premium ("discretion") and ER čl. 4 st. 4 ("special rule"). The first did not look at the time limit of the
reduction; for the second no provision names the special rule (doubt in the finding).

## The leads of the issue

| Lead | Result | Reason |
|---|---|---|
| GR čl. 9 st. 7, commission returned | BIH-2002 | |
| GR čl. 4 st. 1 vs D čl. 42 st. 2 | compatible | two ceilings; D does not grant the 60 days, it limits them |
| GR čl. 8 st. 2 vs D čl. 52 st. 7, GF VI st. 2 | compatible | the Single Treasury Account is the system of the budget's bank accounts (Zakon o budžetima čl. 2 tač. 32); the budget has a deposit account (čl. 51) |
| Prilog 2 Član 3, Granična and Loša, missing row | BIH-2006, BIH-2007 | |
| 92/25 čl. 10 st. 2 b vs 97/25 čl. 6 st. 2 | compatible | a report made by 31 March can be with the Government by 30 April |
| ER čl. 5 st. 4 vs D čl. 25 st. 8 | BIH-2004 | |

## Read and dropped

- 97/25 čl. 3 st. 4 (negative statement instead of the quarterly report) vs D čl. 71 st. 1, 92/25 čl. 9 st. 3 and 10: D leaves the content to the minister
  (čl. 72), and the empty forms can be sent too.
- 92/25 čl. 7 st. 2 vs D čl. 66 st. 2: čl. 7 st. 1 has the users of all levels report to the Ministry as well.
- GR čl. 11 st. 4 vs D čl. 47, 48: payment before the contract also comes before the guarantee.
- GR čl. 13 st. 2 b vs D čl. 57 st. 1: the creditor can enclose more; the issuer pays 'pod uslovima utvrđenim garancijom'.
- Review čl. 9 st. 2 vs 10 st. 3: 'Iznimno', an express exception. Čl. 7 'Umjeren' and čl. 10 'srednji' name one class in two ways (drafting).
- Collection čl. 5 st. 4 and 6 st. 4 vs 7: the phases have the same days; court proceedings follow the other measures.
- ER čl. 9 st. 2 (postpone) vs 10 st. 1 d (refuse): two permissions. ER čl. 13 st. 2 vs D čl. 26 st. 5: same order.
- GF IX st. 3 (25 % in term deposits) vs D čl. 53 st. 1: 'može' does not exclude deposits.

## Tools

`definitions.py` on the nine acts: 45 definitions; the pair 'državni dug' (D čl. 2 tač. 8, čl. 4 st. 1) only adds. The rates and Z-scores are decimals, which the
threshold grid does not take; read by hand. No page of the gazette for ER was found in the corpus, so its quotes are from the Ministry's Word file.
