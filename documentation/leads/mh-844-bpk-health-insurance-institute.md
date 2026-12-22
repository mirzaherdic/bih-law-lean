# MH-844: Bosansko-podrinjski kanton Goražde, the health insurance institute's law — candidate search

Act, read in full (scope and transitional articles first), then article by article against the counterparts:
`corpus/canton-bosansko-podrinjski/zakon-o-kantonalnom-zavodu-zdravstvenog-osiguranja` (8/97, 8/99, 5/16; 26 articles), with
the hand transcriptions of 8/97 and 8/99 for what 8/99 changed.

Compared with: FBiH Zakon o zdravstvenom osiguranju ("ZZO") čl. 1–18, 41, 42, 46, 48–57, 62–66, 77, 80–112 and 119–129; FBiH
Zakon o zdravstvenoj zaštiti čl. 1, 4, 52, 179 and its other mentions of the cantonal institutes; FBiH Pravilnik o načinu
ostvarivanja prava iz obaveznog zdravstvenog osiguranja čl. 1, 39–41; FBiH Zakon o ministarskim, vladinim i drugim imenovanjima
(all); FBiH Zakon o doprinosima, its provisions on health insurance. Not in `corpus/`, so not compared: the Zakon o ustanovama,
the canton's seal law (čl. 5), the institute's Statute (6/16).

## Does the law of 1997 still govern?

ZZO čl. 128 ended on 2. 1. 1998 the application of the regulations on health care and health insurance in the Federation. The
institute's law is read as not ended by it: ZZO čl. 15 has the cantonal institutes founded, and the Assembly amended the law as
one in force in 1999 and 2016. The doubt is written in both candidates.

## Candidates added (2)

| Id | Kind | Provisions | Weakest point |
|---|---|---|---|
| BIH-1020 | duty_conflict, medium | čl. 13 st. 2 (nine members); čl. 14 st. 2 (3 + 2 + 1 + 1 = 7) | 'sastoji se od' as a complete list, not a minimum; 8/99 read in a typescript |
| BIH-1021 | duty_conflict, low | čl. 14 st. 2; ZZO čl. 101 st. 2 (3 + 2 + 4 = 9) | the same reading; falls if BIH-1020 does |

Already recorded: čl. 15 st. 1 indent 8 (the board decides in second instance on beneficiaries' rights) against Pravilnik čl. 41
(the Federal Ministry, for rights paid by the solidarity fund). The cantonal provision only repeats the two instances of ZZO
čl. 62; the departure is the rulebook's and is the certified BIH-0160, for every cantonal institute. Not added again.

## Leads dropped

| Lead | Reason |
|---|---|
| Čl. 15 st. 1 indent 3 (Statute with the Assembly's consent) / čl. 23 st. 3 (Government consents to the 'Pravila') (recorded by MH-758) | A remnant: 8/99 čl. 13 changed 'Pravila' to 'Statut' in čl. 23 st. 1 and 2 only. If 'Pravila' is the Statute, both consents can be asked for; if it is another general act (čl. 23 st. 2), the two provisions speak of different acts. No situation in which both cannot be met. Not a dead rule either: nothing in the act excludes a general act so named. |
| Čl. 20 (reserve 'služe za' liquidity and losses) / ZZO čl. 107 (also commercial loans) | Closest miss. The TK law forbids other uses in words (BIH-0971, MH-836); this one does not. ZZO čl. 107 opens with the same words and still adds the loans, so the words alone do not exclude them. |
| Čl. 25 (30 days for the Statute, a word 8/99 put in place of 'Pravila') / the period ended in 1997 | Closest miss to BIH-0425 and BIH-0429. There the duty itself was new; here 8/99 renamed the basic act the board already had to adopt within the period of 1997. |
| Čl. 15 st. 1 indent 6 (board adopts the financial plan; 8/99 deleted the minister's consent) / ZZO čl. 82 st. 2 (yearly plan with the minister's consent) | Silence: the board can adopt the plan and have the consent. ZZO čl. 103 indent 4 omits it too. |
| Čl. 16 st. 2 indent 16 (director sets the internal organisation) / ZZO čl. 97 st. 3 (with the Government's consent) | Silence; the consent can be added. |
| Čl. 14 st. 1 (Government appoints the board) / ZZO čl. 101 st. 2 (on the minister's proposal) | Silence; the proposal can be added. |
| Čl. 14 st. 1 (re-appointment if results were positive), čl. 17 / appointments law čl. 8–12 | A further condition, not a permission without competition; that law is read as a supplement to others (its čl. 18). |
| Čl. 12 st. 2 (the founder finds that losses are objective; budget covers them) / ZZO čl. 108 (the Government finds it; 'u iznosu koji nedostaje') | The founder is the canton (čl. 1), which the Government can represent ('Vlada osnivača', čl. 14); the cantonal text sets no lower amount, unlike the TK law (BIH-0970). |
| Čl. 15 st. 1 indent 8 / ZZO čl. 55 st. 4 (the medical commission's decision on incapacity is final) | One decides on the doctor's assessment, the other on decisions about rights. |
| Čl. 15 st. 1 indent 8 'prigovor' / ZZO čl. 62, 63 and administrative procedure (žalba) | A name; the second instance is the same. |
| Čl. 15 st. 1 indent 4 (board proposes rates) / Zakon o doprinosima čl. 10–10b (federal rates) | A proposal 'saglasno zakonu'. |
| Čl. 11 (surplus, with the Government's consent), čl. 9 (property) / ZZO čl. 121 | No contrary federal rule. |
| Čl. 24, 25 / ZZO čl. 123 (60 days, six months) | Counted from different laws, all spent. |
| Čl. 6, 17 st. 1, 19, 21, 22 / ZZO čl. 99, 105 st. 2, 106, 109, 110 | Equal in substance. |
| Čl. 6 st. 2 indent 4 (contracts) / Zakon o zdravstvenoj zaštiti čl. 52 | The later law adds the procedure. |

## Other techniques

- **finite_case, threshold_grid.** `scripts/bulk/triage.py`: no eligible group (one lone percentage, čl. 19, the 5 % of ZZO
  čl. 106). By reading, the Cyrillic parts included: each period and count stands in one provision, but for the board's size
  (BIH-1020), which has no condition a grid could sort.
- **dead_rule.** No condition is joined with one it excludes (čl. 12 st. 2, 14 st. 1, 17 st. 2, 23 st. 2–3).
- **impossible_duty.** Every time limit read (čl. 15 indent 15, 24, 25): see the lead on čl. 25 above.
- **definition_defect.** `definitions.py`: no definition, two short names ('osnivač', 'Zavod'); 'Zavod' is introduced twice
  (čl. 1, 6 st. 1) for the same institute.
- **gap.** The law founds one institute and names no domain it regulates in full.
- **temporal_scope.** One version, one set of dates per provision; the question that matters is ZZO čl. 128, above.
- **joint_compliance.** A composition rule (čl. 13, 14); no tool searched it. By hand: 3 + 2 + 1 + 1 = 7, not 9 (BIH-1020).
