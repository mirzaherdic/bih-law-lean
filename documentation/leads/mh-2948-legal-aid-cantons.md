# MH-2948: free legal aid laws of Unsko-sanski, Bosansko-podrinjski and Hercegovačko-neretvanski kanton

Acts: the three laws `zakon-o-pruzanju-besplatne-pravne-pomoci` (USK 22/12, 3/16, 7/24; BPK 2/13; HNK 7/13, 3/26), each read whole, within itself and against the provisions named below of the FBiH Zakon o krivičnom postupku (ZKP),
Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (ZZPDM), Zakon o parničnom postupku (ZPP), Zakon o advokaturi and Zakon o upravnom postupku (ZUP). Record: `documentation/screening/mh-2948.json`.
The laws of two cantons are never compared with each other. BIH-1538 to 1541 and 1557 to 1579 (Zapadnohercegovački kanton) were read first: only BIH-1572, 1575 and 1576 touch legal aid, and BIH-1575 is the pattern for the three findings on proof.

## Candidates

| Finding | Pair | Kind |
|---|---|---|
| BIH-4025 | USK čl. 16 st. 4 (no appeal against refusal or withdrawal) vs čl. 19 st. 2 (appeal in eight days) | permission conflict |
| BIH-4026 | USK čl. 14 st. 1 (right by poor means) vs čl. 16 st. 1 a) (refusal when čl. 13 is not met) | duty conflict |
| BIH-4027 | USK čl. 14 st. 3 (an adult family member of means shuts the applicant out) vs st. 4 (an opponent's means are not counted) | duty conflict |
| BIH-4028, 4029, 4030 | who is of poor means: a test of need (USK čl. 4 f, BPK and HNK čl. 3 d) vs a fixed limit (USK čl. 14 st. 2, BPK čl. 12, HNK čl. 13) | definition defect |
| BIH-4031, 4032 | return of the cost after a change of means (BPK čl. 20, HNK čl. 21) vs none after a lost case (BPK čl. 22, HNK čl. 23) | permission conflict |
| BIH-4033, 4034, 4035 | appeal in eight days (USK čl. 19, BPK čl. 17, HNK čl. 18) vs 15 days (ZUP čl. 227 st. 1) | duty conflict, the open question of BIH-0396: no certify issue |
| BIH-4036, 4037, 4038 | the applicant encloses proof (USK čl. 17, BPK čl. 15, HNK čl. 12, 16) vs ZUP čl. 158 st. 4 | duty conflict |

Decided in MH-3538: BIH-4025, 4031 and 4032 proved once (cross-check MH-4034), BIH-4026 and 4027 rejected.
MH-3540 left BIH-4028 to 4030 candidates without a formalization: no words say whether the fixed limit is the measure of the test of need, and that test is an open term, which
`BihLaw/Definitions.lean` cannot take. The signs for each reading are in the findings' `explanation`.

Certify issues: MH-3538 (BIH-4025, 4026, 4027, 4031, 4032), MH-3539 (BIH-4036 to 4038), MH-3540 (BIH-4028 to 4030).

MH-3539 proved BIH-4036 to 4038 once; the reading they rest on (the Institute must require the proof of the applicant) is an inference, with the other readings as controls in each module.

## Schedules

| Schedule | Provision | Result |
|---|---|---|
| `usk-zbpp-16` | aid granted or refused, by status and means | čl. 14 st. 1 and 16 st. 1 a) collide, unsettled: BIH-4026 |
| `usk-zbpp-19` | appeal or none, by the ground of the decision | čl. 16 st. 4 and 19 st. 2 collide; settled by *specialis* if 'korisnik' is anyone the decision addresses, open if it is the person of čl. 4 st. 1 d): BIH-4025 |
| `bpk-zbpp-20`, `hnk-zbpp-21` | return of the cost, by the outcome and a change of means | change and loss collide, unsettled: BIH-4031, 4032 |

## Read and dropped

Within the laws:

- **The 30 days after the representative gives up the mandate** (USK čl. 37 st. 2, BPK čl. 29 st. 2, HNK čl. 31 st. 2). As printed the duty falls away if the party has **not** appointed another representative; ZPP čl. 310 st. 4 keeps it for everyone. The
  cantonal words only take away the cantonal duty and give no permission against the ZPP, so a representative who works on keeps both. No `dead_rule` (another representative may be appointed and work still be needed), and no `inverted_rule`: no purpose
  article says what it is against. Very probably a 'nije' too many.
- **USK čl. 10 ('građanin') against čl. 4 st. 1 d) ('svako fizičko lice') and čl. 13 st. 1 i)** (asylum seekers, stateless persons): 'građanin' is used for a person throughout (čl. 2 st. 4, 12, 14), and čl. 13 i) shows it. No defect.
- **USK čl. 14 st. 3 against st. 2**: st. 3 is the written limit of st. 2.
- **BPK čl. 25 (the representative is the director)** against čl. 3 g) (a civil servant), čl. 33 st. 1 (the director's approval) and čl. 37 st. 2 (work shared evenly with the expert advisers): a director can approve an own request, and the
  advisers can take the work of čl. 5 that is not representation. Oddly drafted, but all can be kept.
- **BPK čl. 12 st. 3, HNK čl. 13 st. 3** (income and property as in the cantonal social protection law) beside the limits of st. 1: read as saying which kinds of income and property count. Those laws' own conditions were not compared.
- **HNK čl. 11 st. 1, the paragraph without a letter**: status and means test together, a narrower ground; nothing collides.
- **HNK čl. 41 (no state body may influence the Institute's work)** against čl. 45 (supervision), 46 st. 4 and 49 (the Government's consent): named powers of the same act, each narrower than the ban.
- **BPK čl. 7 e), HNK čl. 7 e) (no aid before the tax authorities)** against čl. 6 (administrative procedure): written exceptions.
- **USK čl. 27 st. 2 to 4 beside čl. 22**: two grounds of return that can both be applied.

Against the federal acts:

- **No appeal (USK čl. 16 st. 4) against ZUP čl. 11 st. 1, 221**: ZUP čl. 222 st. 2, 3 and 6 leave the exclusion to the cantonal law, with the administrative dispute open at once.
- **Times for deciding** (15 or eight days, eight on appeal): ZUP čl. 216 and 244 allow a shorter period by 'posebnim propisom'.
- **Three years of work after the bar exam** (USK čl. 26 a, 31 st. 2; BPK čl. 25; HNK čl. 26 st. 3) against three years in all (ZKP čl. 53 st. 2): the cantonal laws give the post itself only to those who have them, so a representative who
  meets only the ZKP does not exist.
- **Employees of associations as representatives** (USK čl. 26 a, BPK čl. 24 b, HNK čl. 25 b) against ZPP čl. 301 and ZKP čl. 53 st. 2: each article gives the right 'u skladu sa procesnim zakonima'.
- **One party in one case** (BPK čl. 26 st. 2, HNK čl. 27 st. 2) against a common defence counsel (ZKP čl. 54 st. 1): the ZKP lets the accused have a common counsel, and does not oblige a given counsel to take several.
- **Refusing a defence** (USK čl. 36 st. 1) repeats ZKP čl. 55; BPK čl. 28 and HNK čl. 30 send to the procedure laws. **Counsel stays until relieved** (USK čl. 38, BPK čl. 30, HNK čl. 32) as in ZKP čl. 64 st. 2.
- **Counsel for want of means** (ZKP čl. 5 st. 2, 60; ZZPDM čl. 77): the court appoints on its own test, the Institute decides on its own aid, and the cantonal laws give aid in criminal cases 'u skladu' with the ZKP. Nothing binds one to the other's finding.
- **Costs** (ZKP čl. 199 to 204, ZZPDM čl. 115, ZPP čl. 383 to 404): those articles say what the court orders between the parties and its budget; the cantonal ones what a beneficiary returns to the canton. Both can be kept, also after an
  acquittal or an educational measure. ZPP čl. 400 (release from costs) has the court's own test.
- **Zakon o advokaturi**: čl. 5 st. 1 leaves room for a special law, čl. 20 and 21 bind lawyers and the chambers. No overlap with the Institute's staff.
- **Acting director for up to six months** (USK čl. 29 st. 1) against the FBiH appointments law: the answer of BIH-1572 (a civil service post is outside that law).

## Leads outside these acts, not searched

- The pay increase of 20% (USK čl. 33 st. 2, HNK čl. 26 st. 4) against the FBiH pay law čl. 62 st. 2, by which the cantonal government sets the amount of supplements (compare BIH-1541).
- Money for the Institute from the municipalities' budgets (BPK čl. 34 st. 1) against the FBiH laws on local self-government and public revenue.
- The ban on party membership (USK čl. 41 b) against the freedom of association and the canton's civil service law čl. 27.
