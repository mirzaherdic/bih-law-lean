# MH-791: Hercegovačko-neretvanski kanton, internal affairs, part 2 — the police officials law

Acts: `corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona` (ZPS, Narodne
novine HNŽ 9/07 with 9/12, 7/19, 5/22, 12/22, 5/23 and 12/25 applied; 145 entries, 863 norms, full coverage, MH-784/785) and
`…/zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona` (ZUP, the Ministry's unofficial consolidation to 6/08 with
5/22 and 12/25 applied, 345 norms; searched alone in MH-207, `mh-207-hnk-internal-affairs.md`).

Federal law read where it binds the canton: Zakon o upravnom postupku čl. 1, 2, 222, 227; Zakon o penzijskom i invalidskom
osiguranju čl. 2, 34, 36–38, 40, 45, 46; Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1, 3, 6, 8, 9, 12 (all as
quoted in the control findings); Zakon o radu čl. 1, 38, 47; Ustav FBiH čl. V.1, IX.7, IX.11a (as quoted in BIH-0748), III.2.
Controls: the police officials findings of the USK, Posavski, Tuzlanski, ZDK, BPK, SBK, ŽZH, Sarajevo and Kanton 10.

## What was read

Both acts whole, scope and definitions first (ZPS čl. 1–3, 38 st. 3, 104a st. 1), then the transitional articles (ZPS čl.
126–138), then every chapter; each ZPS provision against the ZUP provision on the same matter.

## Tool searches

- `scripts/discovery/schedules/hnk-zps-101.json` (ZPS čl. 101 st. 2, table rows 2–9): fresh Lean search, overlaps at 5, 7, 10,
  12, 15 and 20 years, no gap from 3 years. Reread: BIH-0912. The first row (months and years) is outside; its shared end at 3
  years was read by hand and is named in BIH-0912.
- `scripts/corpus/definitions.py` on both acts: 3 definitions (a sentence of ZPS čl. 105 st. 3 and two headings), 9 aliases, no
  circle, no pair.

## Candidates added (9)

Certify batches: MH-876 (BIH-0912, 0913, 0914, 0919), MH-877 (BIH-0915 to 0918). BIH-0920 is candidate only.

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0912 | ZPS čl. 101 st. 2 | duty_conflict | leave rows share their ends; counterpart of BIH-0804, 0759, 0742, 0710 |
| BIH-0913 | ZPS čl. 92 st. 2 vs 3 | duty_conflict | severance at exactly 15 years; counterpart of BIH-0805, 0760, 0711 |
| BIH-0914 | ZPS čl. 31 st. 2 vs 28 st. 2 | permission_conflict | firearm against a fleeing vessel; counterpart of BIH-0806, 0761, 0743, 0712 |
| BIH-0915 | ZPS čl. 104a st. 2 vs FBiH ZPIO čl. 45, 46 | duty_conflict | best five years vs all years; counterpart of BIH-0807, 0762, 0744, 0713 |
| BIH-0916 | ZPS čl. 104b vs FBiH ZPIO čl. 37, 38 | duty_conflict | special service as insurance service; counterpart of BIH-0808, 0763, 0745, 0714 |
| BIH-0917 | ZPS čl. 63 st. 3 tač. b vs FBiH ZUP čl. 227 | duty_conflict | eight vs 15 days; counterpart of BIH-0809, 0764, 0715 |
| BIH-0918 | ZPS čl. 125 st. 3 vs the appointments law | duty_conflict | police board from proposals; counterpart of BIH-0810, 0765, 0747, 0716 |
| BIH-0919 | ZPS čl. 112 st. 9 vs st. 3 with st. 6 | duty_conflict | termination mandatory at 60 points while the row for the total (16) caps the sanction at a fine; counterpart of BIH-0859, 0896, with the factor 0,2 taken into account |
| BIH-0920 | ZPS čl. 112 st. 3, 6, 7 | gap | totals with a fraction have no row; counterpart of BIH-0811, 0602, 0686 |

The words behind BIH-0919 stand also in the USK, Tuzlanski, ZDK and ŽZH laws (and, in another form, the BPK law), whose searches did
not record the pair: MH-879.

## The ZPS against the ZUP

**The rule that decides most pairs.** ZPS čl. 136 st. 1: on its entry into force (22. 11. 2007) 'prestaju važiti odredbe zakona
i drugih propisa kojima se uređuju pitanja propisana ovim Zakonom'. That ends the ZUP provisions then in force so far as they
govern police officers on a matter the ZPS regulates; the ZPS is also the later law and the special one (police officers are some of
the ZUP's 'ovlaštena službena lica'), so all three rules point the same way. The Ministry's consolidation still prints those
provisions. Which article 5/08 and 6/08 (after the ZPS) wrote was not read; for a provision they wrote, čl. 136 would not
apply, but the special rule would. The provisions 5/22 and 12/25 wrote (ZUP čl. 17 tač. 10, 19, 19a, 19b tač. 4, 19c st. 4, 19f, 19g,
19gg, 19i–19k, 61 st. 3) are later and were compared one by one.

| Pair | Disposition | Reason |
|---|---|---|
| ZUP čl. 19j st. 2 (5/22: where the commissioner cannot act 'zbog isteka mandata' the deputy leads until a new one is appointed) vs ZPS čl. 61 st. 2 (12/25: after the mandate the commissioner and the deputy go on until the new appointment) | settled for the ZPS | both reach a commissioner whose mandate has expired. ZPS čl. 61 st. 2 is later (in force 14. 8. 2025; čl. 19j since 2. 7. 2022), narrower (only expiry, 'Izuzetno') and in the later law; ZUP čl. 19j also speaks only of a commissioner who 'nije u mogućnosti' to act, which the ZPS now removes for expiry. 12/25 struck 'isteka mandata' out of čl. 19k but left it in 19j: a leftover, not a conflict without a rule |
| ZUP čl. 19c st. 4 (three years in managing positions, glavni inspektor) vs ZPS čl. 59 st. 1 (VII degree or 300 ECTS, glavni inspektor or higher) | no collision | conditions add up (ZPS čl. 59 st. 2, ZUP čl. 19c last paragraph) |
| ZUP čl. 19c st. 4 ('rukovodna pozicija u policiji' = 'pozicija inspektora ili viša') vs ZPS čl. 69 st. 3, 6, 80 st. 4 | no collision | 'inspektor' is the sixth rank; every post corresponds to a rank (čl. 69 st. 6), so the words name a post for that rank or a higher one. ZPS čl. 80 st. 4 lets a rulebook name the managing posts for performance grades only |
| ZUP čl. 19k st. 4–5 (acting commissioner: glavni inspektor, or samostalni inspektor with three years) vs ZPS čl. 59 st. 1, 71 | no collision | ZPS čl. 59 and 71 govern the appointed commissioner; an acting one keeps his rank |
| ZUP čl. 19a st. 2 vs ZPS čl. 61 st. 1 (four years, once more) | no collision | the same rule |
| ZUP čl. 19f, 19gg (dismissal on the Board's proposal; the Government's duty to relieve) vs ZPS čl. 62 ('može ih razriješiti') | no collision | a permission with grounds and a duty in narrower cases; ZPS čl. 60 leaves the procedure to the ZUP |
| ZUP čl. 61 st. 3 vs ZPS čl. 122 st. 3 (retirement ground not applied to the commissioner and the deputy) | no collision | the same rule, written by the two laws in 12/25 |
| ZUP čl. 61 st. 1 tač. 1 (65 years or 40 years of pension service) vs ZPS čl. 39 tač. a, 122 st. 1 tač. c (65 years with 15 years of insurance or 20 of pension service, or 40 of insurance service) | settled for the ZPS | an officer with 40 years of pension service but fewer of insurance would lose his post only under the ZUP; čl. 136, later and special law. The rest of ZUP čl. 61 st. 1 (tač. 2–6) likewise; 12/25 uses those items only as grounds for relieving the commissioner (19f) |
| ZUP čl. 19b tač. 4 (5/22: the deputy's consent to the make-up of commissions, consultation on transfers) vs ZPS čl. 48, 64, 77, 110 (the commissioner sets up commissions, transfers) | no collision | the ZPS is silent on consent; the commissioner can obtain it |
| ZUP čl. 26 st. 9, 78 (ranks: the Government; the minister 'bliže propise … o činovima i zvanjima') vs ZPS čl. 69 st. 5 (the Government) | settled for the ZPS | ZPS čl. 69 st. 5 is the later and special basis; within the ZUP the minister's closer rules can leave the granting of ranks to the Government |
| ZUP čl. 26 st. 7 (oath: the minister), 78 (service card: the minister) vs ZPS čl. 58 st. 3, 5 st. 4 (the Government) | settled for the ZPS | čl. 136 |
| ZUP čl. 69 (removal: 'udaljit će se'; the minister may act before the procedure) vs ZPS čl. 114 (may be suspended; the commissioner decides) | settled for the ZPS | čl. 136 |
| ZUP čl. 70 (an objection does not delay enforcement) vs ZPS čl. 124 st. 6 (an appeal does) | settled for the ZPS | čl. 136 |
| ZUP čl. 60a, 67, 68 (disciplinary procedure started by the minister; further severe breaches) vs ZPS čl. 105–112 | settled for the ZPS | čl. 136; čl. 105 st. 1 limits liability to breaches 'propisane ovim Zakonom' |
| ZUP čl. 59, 77 (trainee, six months, professional exam) vs ZPS čl. 55, 58, 63 (cadet, 12 months of probation) | settled for the ZPS | čl. 136 |
| ZUP čl. 56 st. 2 (employment without a public notice if the minister decides) vs ZPS čl. 42 st. 2, 45 (public competition) | settled for the ZPS | čl. 136 |
| ZUP čl. 58 st. 3–4 (elected officer: rights suspended; other work with the minister's consent) vs ZPS čl. 38 st. 1 tač. b, st. 2 (resignation; the commissioner's consent) | settled for the ZPS | čl. 136 |
| ZUP čl. 64 st. 2 (death on duty: the pay of six months) vs ZPS čl. 93 st. 3 (three net salaries) | settled for the ZPS | čl. 136 |
| ZUP čl. 40 st. 3–4, 41 st. 3, 42 (firearms, a commander's order, assessment in two and seven days) vs ZPS čl. 9, 28–32 (assessment in three and eight days) | settled for the ZPS | čl. 136; the time limits are ceilings that can all be met anyway |
| ZUP čl. 32 (24 hours) vs ZPS čl. 16 st. 2, 18 st. 2 (six hours) | no collision | detention of a suspect for a judge vs bringing in for identity or an interview; criminal procedure is MH-96 |
| ZUP čl. 16 st. 1 vs ZPS čl. 4 | no collision | the 1991 census in both, as the FBiH Constitution (čl. V.1, IX.7, IX.11a) says; the BIH-0390, 0391 and 0748 pairs do not arise |

## Within the ZPS and against federal law: read and dropped

| Pair | Disposition | Reason |
|---|---|---|
| čl. 61 st. 2 (the commissioner goes on after the mandate) vs čl. 71 st. 3 (loses the rank and is reassigned at its end) | settled | čl. 61 st. 2 is the exception ('Izuzetno') until the new appointment |
| čl. 61a (rights suspended while commissioner elsewhere) vs čl. 38 st. 2 (resignation on appointment) | settled | čl. 61a is the special rule |
| čl. 51 st. 5, 53a, 53b, 54 st. 1 (medical examination of the candidates on the scored list and on the final list; two final lists; contracts by the list of čl. 53 st. 3) | no collision | the persons of the final list are among those of the scored list, and one examination meets both; contracts by the first list after the second is published honour both. Clumsy drafting by 12/25 |
| čl. 46 tač. f (traffic offences excepted) vs čl. 47 st. 1 (dangerous driving under alcohol excludes) | no collision | conditions add up ('Pored općih uvjeta') |
| čl. 76 st. 1 tač. 3 (four years with a first cycle; two with a first cycle of 240 ECTS) | settled | the 240 ECTS case is the narrower one; no BIH-0692 gap, since a first cycle of 180 ECTS falls under the first |
| čl. 75 st. 2 tač. 4 (internal exams passed) vs 77 st. 6 (officers who need not take them) | settled | čl. 77 st. 6 is the special rule |
| čl. 42 st. 1, 70 st. 1–2 (a graduate who enters as policajac) | no collision | čl. 69 st. 1 ties the first rank to the level of entry |
| čl. 82 st. 1 tač. 2 vs čl. 122 st. 1 tač. d | not added | as BIH-0393 (rejected, MH-627) |
| čl. 108 st. 4 vs 116 st. 1; 108 st. 5, 111, 116 st. 2, 117 | no collision | ceilings on nested stretches (BIH-0398, rejected); limitation is honoured by deciding earlier |
| čl. 110 st. 2 ('Dva člana i jedan zamjenik' of the rank of viši inspektor, 'a drugi član' a civil servant, of three with the chairman) | not added | with the chairman, himself a police officer, counted among the 'dva člana', the commission can be formed; only a reading that leaves him out makes it impossible. The same words stand in the USK, ZDK, SBK and ŽZH laws |
| čl. 112 st. 8 (mandatory termination, items 13–26) vs the table | no collision | those breaches carry 25 or 30 points, in the row whose maximum is termination (no BIH-0858/0895 pair) |
| čl. 112 st. 10 (final prison sentence of six months or more) vs the table | not recorded apart | named in BIH-0919; employment ends by law as well (čl. 122 st. 1 tač. g) |
| čl. 100 st. 2 (overtime 20 hours a week), 101 (18 days of leave) vs FBiH Zakon o radu čl. 38, 47 (eight hours; 20 days) | settled | the Zakon o radu yields where another law provides otherwise (čl. 1), and ZPS čl. 97 says the same |
| čl. 104 (12 months as 16) vs FBiH ZPIO | no collision | ZPIO čl. 34 lets a cantonal law set such posts |
| čl. 113 st. 1, 114 st. 6 (15 days) vs FBiH ZUP čl. 227 | no collision | the same period |
| čl. 134 st. 1–2 vs st. 3 (UN/IPTF certification) | settled | st. 3 is an express exception |
| čl. 71 st. 3 ('čin iz st. 1.' for the deputy), 111 ('inicijativa'/'zahtjev'), 131 ('članak 128. stavak 6.') | not recorded | slips of reference or wording |

## Single-provision techniques

- dead_rule: every joined condition read; čl. 31 st. 2 can hold (the canton has a coast at Neum), čl. 78 and 104a can hold; čl. 126,
  129 and 135 are spent, not dead. None.
- impossible_duty: čl. 130–133 and 136 st. 2 run from 22. 11. 2007 for duties 9/07 itself wrote and could be met; no amending
  law edited them, so the BIH-0517/0719 pattern does not arise. 5/22 and 12/25 made the bylaws of čl. 127 and 69 st. 5 optional. The
  periods of čl. 32, 52, 61b, 108, 111, 113, 123 and 124 can be met. None.
- gap: BIH-0920. The point groups of čl. 107 st. 2 cover every item once; leave below six months is left to the labour law (čl. 97);
  čl. 76 st. 1 covers every step that is not an appointment; an officer's failed security check (čl. 122 st. 1 tač. l) has an
  outcome although this law orders the check only for candidates.
- definition_defect: 'Policijski službenik' (čl. 2 st. 2; čl. 104a st. 1 through ZPIO čl. 2, which refers back), 'članovi uže
  obitelji' (čl. 38 st. 3), 'policijski službenik' and 'stručna sprema' 'u smislu ovog članka' (čl. 127, 129): one meaning each.
- joint_compliance: the commissions of čl. 48, 77, 110, 125 and 128 can each be formed.

## Deferred

- ZUP čl. 2 tač. 6, 12 tač. 17 and 23 (identity cards, residence, aliens, police control of crossing the state border): MH-880,
  after MH-870 (identity cards, traffic, personal names) and MH-878 (aliens, border control, Border Police, residence). Already in
  `corpus/`: the state Zakon o ministarstvima čl. 14 gives the protection of international borders to the Ministry of Security, with the Border
  Police and the Service for Foreigners' Affairs under their own laws; Ustav FBiH čl. III.2 tač. f shares the enforcement of the rules on
  aliens' stay and movement between the Federation and the cantons, so čl. 2 tač. 6 has a basis for aliens. ZUP čl. 12 tač. 17
  (border control) is the open question; whether a state law gives cantonal police any part of it was not read.
- ZUP čl. 55–61, 67–70 against the FBiH civil service laws: MH-863. Detention (ZUP čl. 31–35): MH-96.
