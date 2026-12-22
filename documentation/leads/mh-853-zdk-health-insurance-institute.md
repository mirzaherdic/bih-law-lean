# MH-853: Zeničko-dobojski kanton, the founding law of the health insurance institute — candidate search

Act, read in full (scope and transitional articles first), then article by article against the counterparts:
`corpus/canton-zenicko-dobojski/zakon-o-osnivanju-javne-ustanove-kantonalni-zavod-za-zdravstveno-osiguranje` (11/97, 2/98,
11/98; 27 articles), with the hand transcriptions of the three laws for what 2/98 and 11/98 changed.

Compared with: FBiH Zakon o zdravstvenom osiguranju ("ZZO") čl. 1–18 and 77–129 (whole), and in čl. 28–76 the paragraphs that
name the cantonal institute, its board, the cantonal government or legislature; FBiH Zakon o ministarskim, vladinim i drugim
imenovanjima (all); FBiH Zakon o zdravstvenoj zaštiti, the canton's Zakon o uvjetima koje treba ispunjavati kantonalna bolnica
and its law on the Institut za zdravlje i sigurnost hrane: the provisions a search for the insurance institute, health insurance
and (in the cantonal laws) the Government returned. Not in `corpus/`: the Zakon o ustanovama, the institute's Statute.

## Does the law of 1997 still govern?

ZZO čl. 128 ended on 2. 1. 1998 the application of the regulations on health care and health insurance in the Federation. The
institute's law is read as not ended by it: ZZO čl. 15 has the cantonal institutes founded, the Assembly amended the law as one
in force twice in 1998, and gazette acts up to 2026 cite it (MH-746). The doubt is written in every candidate.

## The two ingest leads

| Lead | Decision |
|---|---|
| Čl. 15 st. 1 alineja 11 (the board appoints and dismisses the director, the Government consents) / čl. 17 as replaced by 2/98 (the Government appoints and dismisses) | **Candidate BIH-1050**; the same alineja against ZZO čl. 105 st. 2 is **BIH-1051** |
| Čl. 15 st. 1 alineja 2 (Statute with the Government's consent) / čl. 23 st. 3 as amended by 11/98 (the Assembly consents) | **Rejected, BIH-1054**: both consents can be obtained |

## Findings added (4 candidates, 1 rejected)

| Id | Kind | Provisions | Weakest point |
|---|---|---|---|
| BIH-1050 | duty_conflict, medium | čl. 15 st. 1 alineja 11; čl. 17 | a court may follow the later text of čl. 17 |
| BIH-1051 | duty_conflict, medium | čl. 15 st. 1 alineja 11; ZZO čl. 105 st. 2 | falls with alineja 11 if BIH-1050 is settled for čl. 17 |
| BIH-1052 | permission_conflict, medium | čl. 12 st. 2; ZZO čl. 108 | 'mogu se koristiti' as leaving the choice to the canton |
| BIH-1053 | duty_conflict, low | čl. 15 st. 1 alineja 9; ZZO čl. 77 st. 1, 103 st. 1 alineja 8 | the Government's act is named only in passing |
| BIH-1054 | duty_conflict, rejected | čl. 15 st. 1 alineja 2; čl. 23 st. 3 | consents add up |

## Leads dropped

| Lead | Reason |
|---|---|
| Čl. 22 (the Government supervises legality) / ZZO čl. 110 (the competent administrative body of the canton) | Closest miss. Two bodies can both supervise; neither text says 'only'. |
| Čl. 16 st. 2 alineja 5 (the director proposes the internal organisation to the board) / ZZO čl. 97 st. 3 (the head adopts the rulebook with the Government's consent) | The cantonal law does not say who adopts it; the director can propose it to the board, then adopt it with the consent. |
| Čl. 15 st. 1 alineja 1, 4, 5 (Government's consent to the policy and the financial plan, minister's to the distribution plan) / ZZO čl. 103 alineja 1, 4 (no consent), čl. 82 st. 2 (yearly plan with the minister's consent) | Consents that can be added; ZZO forbids none. |
| Čl. 20 (commercial loans 'u skladu sa zakonima') / ZZO čl. 107 | Same rule. |
| Čl. 13, 14 (nine members, 3 + 2 + 4, Government on the minister's proposal) / ZZO čl. 101 | Equal; the four-year term and the majority add detail. |
| Čl. 9 (property by the balance of 31. 12. 1996) / ZZO čl. 121 st. 2 (rights and obligations up to the day the institute began to work) | Silence on 1997: unlike the TK law (BIH-0972) it does not refuse the later obligations. |
| Čl. 10 st. 2 (income from pooling or investing funds for profit) / ZZO čl. 80, 95 st. 2, 107 | ZZO allows other income and commercial loans; no provision read forbids investing. |
| Čl. 11 (surplus, with the Government's consent) / ZZO | No contrary federal rule. |
| Čl. 6 / ZZO čl. 99, 46 st. 5, 47 st. 3, 50 st. 3, 52 st. 2 | Equal in substance. |
| Čl. 6 alineja 4 (contracts) / ZZO čl. 38 st. 2, Zakon o zdravstvenoj zaštiti čl. 52 | These add criteria and a procedure. |
| Čl. 15 st. 1 alineja 3 (proposes rates 'saglasno zakonu') / ZZO čl. 85 | Equal. |
| Čl. 17, 14 st. 1 / appointments law čl. 8–12, 18 | It supplements other laws and leaves the appointing body as they set it. |
| Čl. 21 / ZZO čl. 109; čl. 19 / čl. 106 | Equal. |
| Čl. 24, 25 / ZZO čl. 123 (60 days, six months) | Counted from different laws, all spent. |
| Čl. 26 (health insurance money of 1997 under the budget laws) / ZZO | ZZO entered into force on 2. 1. 1998, after the budget year ended. |
| Hospital law čl. 5, 6 (yearly contract with the institute), institute-for-health law čl. 15, 20 (contracts with it) | They presuppose the institute's contracts (čl. 6 alineja 4); nothing contrary. |

## Other techniques

- **finite_case, threshold_grid.** `scripts/bulk/triage.py`: no eligible group. By reading, each amount, period, count and percentage
  stands in one provision (čl. 9, 13, 14, 19, 24, 25), with no second rule of the act on the same measure.
- **dead_rule.** Conditions and internal references read (čl. 12 st. 2, 15, 21 st. 3, 25, 26): each can hold.
- **impossible_duty.** Čl. 24 (15 days), čl. 25 (60 days from the appointment of the board). 2/98 čl. 8 and 9 changed '30' to '60' and
  'Pravila' to 'Statut' when the period of 1997 may already have run; the duty itself is of 1997 and only its words changed,
  so it is not the case of BIH-0429 or BIH-0977, where the duty was new. Same decision as in MH-844 (BPK čl. 25).
- **definition_defect.** `definitions.py`: no definition, four aliases ('Kanton', 'Zavod', 'Vlada', 'ministar').
- **gap.** The law founds one institute and names no domain it regulates in full.
- **temporal_scope.** ZZO čl. 128 above; čl. 26 against ZZO, no common day. Čl. 17 has governed as replaced since 20. 2. 1998 and
  čl. 23 st. 3 since 7. 8. 1998, beside čl. 15, which stands as in 1997 but for 'Statut'.
- **joint_compliance.** A composition rule (čl. 13, 14); no tool searched it. By hand: 3 + 2 + 4 = 9.
