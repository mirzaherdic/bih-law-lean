# MH-1019: FBiH law on police officials (27/05 with 70/08, 44/11, 13/18)

Acts: `corpus/fbih/zakon-o-policijskim-sluzbenicima-federacije-bosne-i-hercegovine` (ZPS; 145 entries, 789 norms, full coverage, MH-977),
read whole, against `…/zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-hercegovine` (pay law 45/10),
`…/zakon-o-unutrasnjim-poslovima-federacije-bosne-i-hercegovine` (ZUP 81/14), `…/zakon-o-radu` (čl. 1–4, 21, 38, 40, 44, 47, 53, 54, 72,
81, 89, 94, 97, 98, 101, 111, 114) and `…/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine` (čl. 1–9, 74, 75). Ustav FBiH čl. IX.7,
IX.11a and Amandman CXXVIII for one candidate. Controls: the findings on the cantonal police officials laws, which copy the same model.

## Candidates added (6)

BIH-1833 is candidate only; the other five go to the certify batch MH-1342.

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-1829 | ZPS čl. 4 vs ZUP čl. 11 | duty_conflict | 1991 census vs last census; twin of BIH-0391 (USK, certified) |
| BIH-1830 | ZUP čl. 11 vs Ustav FBiH čl. IX.11a, IX.7 | duty_conflict | last census vs 1991; twin of BIH-0390 (USK, certified). Outside the pairs of the issue, seen while reading BIH-1829. Scope `law_vs_law`: no scope names a law against the constitution of the same legal order |
| BIH-1831 | ZPS čl. 31 st. 2 vs 28 st. 2 | permission_conflict | firearm against a fleeing vessel; twin of BIH-0854, 0914 |
| BIH-1832 | ZPS čl. 101 st. 2 | duty_conflict | leave rows share their ends; twin of BIH-0912, 0804 |
| BIH-1833 | ZPS čl. 112 st. 3, 6, 7 | gap | totals with a fraction have no row; twin of BIH-0920, 0811 |
| BIH-1834 | ZPS čl. 131 st. 1 with 5 st. 5 | impossible_duty | item added by 44/11 under a period that ended in 2005; twin of BIH-0719, shape of BIH-0517 (certified) |

## Tool searches

- `scripts/discovery/schedules/fbih-zps-101.json` (čl. 101 st. 2, rows 2–9): fresh Lean search, overlaps at 5, 7, 10, 12, 15 and 20 years, no
  gap from 3 years. Reread: BIH-1832. The first row (months and years) is outside the grid; its shared end at 3 years was read by hand.
- `scripts/corpus/definitions.py` on the ZPS, ZUP and pay law: 17 definitions, 35 aliases, no pair of one term. The three circles (references
  to the criminal codes in ZUP čl. 4; radno mjesto, platni razred and koeficijent in the pay law) are names mentioned, harmless.

## The leads of the issue

| Lead | Disposition | Reason |
|---|---|---|
| čl. 74 st. 3, 76 st. 1, 114 st. 3, 4, 6, 130, 131, 132 (references left behind) | not recorded | mechanical slips, four of them with the linter (LINT-00166 to 00169); the provision meant is plain in each |
| čl. 82 st. 1 item 2 vs čl. 122 item 5 | not added | as BIH-0393 (rejected): the narrower rule decides |
| čl. 113 st. 2 (30 days) vs čl. 124 st. 5 (20 days) | settled | čl. 124 applies 'osim ako ovim Zakonom nije drugačije propisano' |
| čl. 117 (limitation) vs čl. 116 st. 2, 108, 111 | no collision | ceilings, met by deciding earlier; as BIH-0398 (rejected) |
| čl. 133 st. 4 vs čl. 46 (age) | settled | express exception; čl. 133 st. 2 and 3 likewise |
| pay law čl. 17 (70 km) vs čl. 64 st. 2 (60 km) | no collision | different consequences; between 60 and 70 km there is simply no allowance |
| pay law čl. 16 with čl. 90 tač. a (overtime at night) | settled | if regulated differently, ended by pay law čl. 40 tač. 1; else compatible |
| pay law čl. 16 with čl. 90 st. 2, 99 st. 5; čl. 14 with čl. 89 | settled | the same: čl. 40 tač. 1, or compatible |

## Within the ZPS: read and dropped

| Pair | Disposition | Reason |
|---|---|---|
| čl. 112 st. 9 (60 points) vs the table | not added | as BIH-0859, 0896 and 0919 (rejected): special rule |
| čl. 112 st. 8 (items 13–26) vs the table; st. 10 vs čl. 122 item 9 | no collision | those items carry 25 or 30 points, in the row that ends with termination |
| čl. 108 st. 4 vs 116 st. 1 | no collision | nested ceilings, as BIH-0398 |
| čl. 110 st. 2 (commission) | no collision | can be formed when the chair counts among the members of rank |
| čl. 42, 70 st. 1–2 | no collision | čl. 69 st. 1 ties the first rank to the level of entry |
| čl. 68 st. 1 ('isključivo') vs st. 2 (security obstacle) | settled | later special rule (44/11) |
| čl. 72 vs 126 st. 2; 75 st. 3 item 4 vs 77 st. 6 | settled | special rules |
| čl. 78 with 75 | no collision | the joined conditions can hold |
| čl. 53, 79, 113 vs 124 st. 6 (suspensive effect) | settled | 'ukoliko nije drugačije propisano' |
| čl. 106 item 4, 107 st. 1 items 4 and 20 (absences) | no gap recorded | no provision claims to cover every absence; other items catch the rest |
| čl. 114 st. 2 (suspension at discretion), 115; 119 vs 121 st. 2; 123 st. 1 and 2 | no collision | each pair can be met |
| čl. 128a vs poglavlje V; čl. 130 (regulation under deleted čl. 95) | settled; slip | express exception, spent since 21. 1. 2012; leftover of 44/11 |
| appeals in 8 days vs the administrative procedure law | settled | special law of the same rank |

## Against the ZUP (81/14)

| Pair | Disposition | Reason |
|---|---|---|
| ZUP čl. 88–94 (director's discipline) vs ZPS čl. 105–113 | settled | later and special |
| ZUP čl. 54 vs ZPS čl. 59 (conditions for director); 55 st. 4 vs 61 (mandate) | no collision | conditions add up (ZPS čl. 59 st. 2); the same rule |
| ZUP čl. 57–60 vs ZPS čl. 62, 80–81 (dismissal, grading of the director) | settled | later and special |
| ZUP čl. 14, 25 (training programme) vs ZPS čl. 55, 132 | no collision | both can be met |
| ZUP čl. 80 st. 2, 81 st. 1 (15 days) vs ZPS čl. 111 st. 1 (7 days), 108 st. 3 (24 hours) | no collision | different triggers; ceilings that can both be met |
| ZUP čl. 64 st. 2, 79 st. 1 (appeals) vs ZPS čl. 113 | settled or compatible | the special law names the body |
| ZUP čl. 8 st. 2 (use of force) vs ZPS čl. 27–31 | no collision | refers back to the ZPS |

## Against the labour and civil service laws

- Zakon o radu yields where another law provides otherwise (čl. 1), and ZPS čl. 97 says the same: leave (18 vs 20 days), overtime, paid leave, the
  break, probation, retirement and severance are all settled.
- Zakon o državnoj službi čl. 5 st. 6 does not apply to 'pripadnike policije': no common situation.

## Other techniques

- dead_rule: every joined condition and reference read; none that can never hold.
- impossible_duty: BIH-1834. The other items of čl. 131 are duties of 27/05 with a period that could be met; čl. 128a st. 5 (30 days from 44/11) too.
- gap: BIH-1833. The point groups of čl. 107 st. 2 cover every item once; leave below six months is left to the labour law.
- temporal_scope: ZPS in force 5. 5. 2005, 13. 11. 2008, 21. 7. 2011, 1. 3. 2018; pay law since 30. 7. 2010, its čl. 40 ended ZPS pay rules it
  regulates differently; ZUP 81/14 is later than ZPS čl. 4. The norms of each conflict candidate govern together today.
- joint_compliance: the commissions and the police board can each be formed; no tool searched them.

## Left

- čl. 104a, 104b (13/18) against the pension law, čl. 125 against the appointments law and appeals against the administrative procedure law were not
  part of the issue; the cantonal twins of the first two were rejected. čl. 46 tač. g against the Krivični zakon is MH-1306.
- ZUP čl. 48 st. 4 (Independent Board by the last census) against Ustav FBiH čl. IX.7: not a ministry, so not part of BIH-1830.
- The minister's bylaws (čl. 99, 105, 131) are not in `corpus/`.
