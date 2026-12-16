# Candidates, health insurance part 2 (MH-426): leads weighed and pairs dropped

Follow-up of MH-127 (`mh-127-health-candidates.md`). MH-416 ingested two of the three RS rulebooks under the Zakon o obaveznom
zdravstvenom osiguranju ("ZZO", 93/22 with 132/22 and 67/26):

- **48/23**: Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу,
  садржају и поступку издавања и употребе електронске здравствене картице (48/23 with 72/23 and 52/25; 11/24 and 102/25
  replace forms only).
- **44/23**: Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова
  (44/23 with 98/26).

The third, **106/23** (approving treatment outside RS and health care abroad), is not in `corpus/` (a traced scan with no
text, MH-425). So it was not compared, and candidate BIH-0153 (rehabilitation in Serbia vs ZZO čl. 62–63) is unchanged. The
106/23 comparison and its bearing on BIH-0153 wait for MH-425.

Read first: both rulebooks in full. In the ZZO: čl. 2, 3, 14–29a, 38–42, 48–49, 85, 101, 103, 106 and 112–118, with the
amendment record for čl. 15, 19, 20, 26, 28 and 40 (`scripts/corpus/amendments/rs-zakon-o-obaveznom-zdravstvenom-osiguranju.json`).
In the RS Zakon o poreskom postupku (78/20, 37/22): čl. 64–65 (deferred payment). In the RS Zakon o zdravstvenoj zaštiti
(57/22, 62/25, 59/26): čl. 45, 161, 169 and 217.

## Recorded

| Finding | Pair | Severity |
|---|---|---|
| BIH-0180 | 48/23 čl. 26 st. 1 (the Fund pays for the first card of every insured person) vs ZZO čl. 26 st. 3–4 (the osiguranik pays, at actual cost) | medium |
| BIH-0181 | 48/23 čl. 26 st. 4 (52/25: a replacement card costs 10 KM) vs ZZO čl. 26 st. 3 (actual cost) | low |
| BIH-0182 | 48/23 čl. 26 st. 2 (the insured person or the legal representative pays for a replacement card) vs ZZO čl. 26 st. 4 (the osiguranik pays, also for an insured family member's card) | low |
| BIH-0183 | 44/23 čl. 4 st. 3 (98/26: a medicine of exceptional importance may go on all lists on the Fund commissions' proposal) vs ZZO čl. 40 st. 1, 3 (67/26: only the lists of čl. 38 st. 1 t. 2–4) | medium |

## Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| MH-416 #1: card costs, 48/23 čl. 26 st. 1 vs ZZO čl. 26 st. 4 | **candidate** BIH-0180 | The law sets no exception for the first card. ZZO čl. 26 has not changed since 93/22. The transitional articles (ZZO čl. 113 st. 3; 48/23 čl. 35–36) say nothing on its cost. |
| MH-416 #2: fixed 10 KM, 48/23 čl. 26 st. 4 vs ZZO čl. 26 st. 3 | **candidate** BIH-0181 (low) | Inside the bylaw, st. 4 is lex specialis to st. 3. Against the law, the clash holds only where the actual cost is not 10 KM, a fact corpus does not give. That doubt is in the finding. |
| MH-416 #3: exceptional medicines on every list, 44/23 čl. 4 st. 3 vs ZZO čl. 40 st. 3 | **candidate** BIH-0183 | 67/26 replaced ZZO čl. 40 st. 3 and confined the exception to lists t. 2–4. 98/26, adopted later, put it in the bylaw for 'листе лијекова', which čl. 1 defines as all four lists. |
| MH-416 #4: 44/23 čl. 6 st. 1 tač. 11 'накнаде за подношење приједлога из члана 4.' | dropped (drafting slip) | The fee is in ZZO čl. 40 st. 4–6, not in bylaw čl. 4. The reference reads 'the proposal of čl. 4' and can stand. Its target exists, so it is no `broken_internal_ref`. |
| MH-127 cluster G: ZZZ čl. 217 st. 2–3 fine Agency, Fund and insurer staff and students for 'st. 1 tačka 12)' | **not recorded** (not a `dead_rule`) | Since 62/25, t. 12 is the čl. 161 duty to record a patient's self-discharge or notify the guardianship body. Only the responsible health worker (čl. 161 st. 1) and the institution (st. 2–3) hold it. Read on the article's own words, though, the offence's conditions can hold together. A doctor employed part-time in the Fund may also be employed in a hospital, and ZZZ čl. 133 provides for work outside one's own employer's working hours with consent. A health worker may be enrolled as a student of medical or health sciences. Such a person can be the responsible health worker who fails to record the self-discharge. So `∀ s, ¬ scope s` fails: the rule has rare cases, and the method excludes rules "whose only cases are rare". The real defect is a stale reference: the fine was meant for t. 13 (professional secrecy, čl. 169 st. 2 binds exactly these persons). That is an amendment slip with no collision between two norms. |

## Own pairs considered and dropped

- **48/23 čl. 34 vs ZZO čl. 28 st. 2.** The bylaw approves rights for one month where contributions were not paid
  regularly, if current contributions are paid and the old debt is paid under a deferral ruling. The law grants health
  care 'pod uslovom da su uplaćene sve dospjele obaveze'. Dropped: ZZO čl. 85 st. 5 applies the same words of its st. 1
  ('U skladu sa stavom 1. …') exactly as the bylaw does, with the deferral formula. So the law itself reads 'all due
  obligations paid' as met by a payer who keeps to a deferral ruling. The deferral rules (a separate law, not in corpus)
  were not read. Worth a look if that law is ingested.
- **48/23 čl. 10 st. 1 tač. 2 vs ZZO čl. 19 st. 5.** The bylaw accepts a common child's birth extract instead of both
  partners' certified statement of cohabitation. The law says cohabitation 'dokazuje se izjavom oba lica'. Dropped: the
  bylaw only lists documents, and its st. 2 lets the Fund require more 'због утврђивања тачног чињеничног стања'. The Fund
  can always ask for the statement, which honours both. No conduct is forced against the law.
- **48/23 čl. 11 'чланом 15. став 1. т. од 1) до 17)'** (the statement of applicants under ZZO čl. 20). The bylaw was
  written for 132/22, where t. 1–17 were every basis but voluntary insurance. 67/26 inserted t. 5–6 and renumbered, so t. 1–17
  now leave out t. 18 (foreign students) and t. 19 (unemployed parents of four). ZZO čl. 20 st. 1 itself now says
  't. 1) do 19)'. This is a stale reference in a document requirement. The law's condition still governs the decision, so
  no norms collide. Mechanical, not recorded.
- **48/23 čl. 31 st. 2** (automatic approval periods) lists no period for ZZO čl. 15 t. 5 (elected officials) or t. 6
  (temporary work), which 67/26 added. The bylaw is silent, nothing collides, and the rule on an approval period is a
  matter of procedure. Not recorded.
- **48/23 čl. 11 tač. 3** asks persons over 65 to state that they receive no foreign pension, while ZZO čl. 20 st. 1 t. 3
  excludes only persons insured under čl. 15 (t. 7 covers a foreign pension earned on most of the insurance record abroad). A
  person with a minority foreign pension and no domestic one is, under the social-security treaties (ZZO čl. 15 t. 7, čl. 21),
  normally insured by the foreign insurer. The treaties are not in corpus. Dropped as unverifiable.
- **44/23 čl. 4 st. 13** (the Fund 'разматра могућност брисања' when a price increase was not announced) vs ZZO čl. 42
  (the cases of deletion). The bylaw only has the Fund consider deletion. The decision is the Board's under ZZO čl. 39 st. 3,
  on grounds such as čl. 42 t. 3 (the Fund's later evaluation). No collision.
- **44/23 čl. 5 st. 3** (commission members from medicine, pharmacy and economics) vs ZZO čl. 38 st. 5. The bylaw narrows
  the law, and appointing within the narrower set honours both.
- **44/23 čl. 20 st. 2** (a new proposal only six months after a negative opinion): the law is silent, so this is procedure.
  **44/23 čl. 10, čl. 15 st. 2, čl. 19** repeat ZZO čl. 41 st. 1–2 and čl. 39 st. 2–3.
- **48/23 čl. 28 st. 3** (an unreported lost card: the insured person is jointly liable with the provider for
  misuse). The law has no rule on this, so nothing collides.
