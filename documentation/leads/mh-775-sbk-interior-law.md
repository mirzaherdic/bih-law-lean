# MH-775: Srednjobosanski kanton, the Zakon o unutarnjim poslovima — candidate search

Act: `corpus/canton-srednjobosanski/zakon-o-unutarnjim-poslovima` (ZUP, Zakon o unutarnjim poslovima Kantona Središnja
Bosna, Croatian edition, 3/97 with 8/02, 10/02, 17/02, 2/03 and 4/05 applied; 93 entries, 329 norms, every paragraph and
item linked), ingested in MH-773. Compared with
`corpus/canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna` (ZPS, 12/06 … 7/24), which MH-198
searched on its own; MH-198 left the pair to this issue. The leads of `mh-773-sbk-interior-law.md` are all answered below.

Federal law read where it binds the canton (all in `corpus/`): Ustav FBiH čl. IV.C.10, V.1, V.9, V.10, IX.7, IX.11a; FBiH
Zakon o unutrašnjim poslovima 81/14 čl. 1–12 (and čl. 38, 66, 96 through BIH-0404–0406); FBiH Zakon o penzijskom i
invalidskom osiguranju (ZPIO) čl. 1–5, 30–36, 40–46, 128–153; FBiH Zakon o ministarskim, vladinim i drugim imenovanjima
(through BIH-0401–0403); FBiH Zakon o organizaciji organa uprave čl. 46–53, 56–61; FBiH Zakon o radu čl. 1, 168; FBiH
Zakon o zdravstvenom osiguranju čl. 42–47; the state Izborni zakon čl. 1.8. Controls: the interior-law searches of the
other cantons (USK MH-152/153/500, ZDK MH-180, BPK MH-189, HNK MH-207, ŽZH MH-216, KS MH-225, K10 MH-234).

## The transitional rule that decides most pairs

ZPS čl. 137 st. (1): 'Danom stupanja na snagu ovoga zakona prestaju vrijediti odredbe zakona i drugih propisa kojima se
uređuju pitanja propisana ovim zakonom.' It ends the ZUP's provisions on every matter the ZPS regulates. Without it the
ZPS is the later act of the same legal order and rank (posterior) and, for police officers, the special one. ZPS čl. 60
leaves the selection and appointment of the commissioner to the law on the police body, so ZUP čl. 19c–19j stand.
The ZUP provisions still matter for the Ministry's other employees and authorised officials who are not police officers.

## Tool searches

- `scripts/corpus/definitions.py` on both acts: 3 definitions, all of the ZPS, no circle, no pair of one term in one scope.
- No discovery schedule was written: the ZUP has no group of provisions in which an amount, count, date or majority sorts
  cases into outcomes. It leaves the Independent Board's majorities to its rules of procedure (čl. 19g st. 1), so the
  bpk-zup-34 / zdk-zup-31 shape does not arise. ZUP čl. 64 against ZPIO čl. 40–42 (years of service against an age limit
  lowered by a computed increase, two legal orders) is not taken by the grid: read, BIH-0908.

## Candidates added (1)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0908 | ZUP čl. 64 vs FBiH ZPIO čl. 4 st. 2, 40, 41, 42 st. 2 | duty_conflict | an employee pensioned without his consent at 20 years of pension service, 10 of them with increased duration, 'sa pravom na starosnu mirovinu … prije ispunjenja općih uvjeta' vs an old-age pension only at 65 (lowered only by the service increase) or 40 years of insurance; no other canton's interior law in corpus/ has the rule |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZUP čl. 16 st. 1 (constituent peoples and Others by the 1991 census until Annex 7 is implemented, then under the Constitution) vs ZPS čl. 4 (1991 census) and Ustav FBiH čl. V.1, V.10, IX.7, IX.11a | no collision | the 1991 census everywhere; no 'last census' rule, so the BIH-0390, 0391 and 0748 conflicts do not arise |
| ZUP čl. 17 st. 4 (3/97: 'svakodnevne operativne odluke' are for heads and unit commanders) vs st. 5 (8/02: 'sve operativne odluke' are the commissioner's, 'sukladno ovom zakonu') | no collision; otherwise settled | the heads and commanders act under the commissioner's orders (čl. 19b st. 1–3, 25 st. 2; he appoints the heads, čl. 11 st. 3), so a daily decision taken in his line honours both, and st. 5 gives him the decisions 'in accordance with this law', st. 4 included. Read as exclusive powers, st. 4's daily decisions are a strict part of st. 5's (specialis within one act; posterior does not order provisions of one act). 8/02 may have meant to replace st. 4: a drafting question |
| ZUP čl. 17 st. 3 item 9 (the minister decides on employees except the commissioner's) vs čl. 19b st. 3 (III.), (IV.), ZPS čl. 54, 58, 64, 67 | no collision | the exception is express; the commissioner consults the minister |
| ZUP čl. 19b st. 4 (four years, one more mandate) vs ZPS čl. 61 | no collision | the same rule |
| ZUP čl. 19c st. 4 (glavni inspektor, three years in rank, ten years in managerial posts) vs ZPS čl. 59 (VII degree or 240 ECTS, glavni inspektor or higher), 71, 126 st. 5 | no collision | cumulative: ZPS čl. 59 st. 2 adds 'druge uvjete utvrđene zakonom'; ZPS čl. 126 st. 5 exempts from the three years this provision sets, only before 1 January 2007 |
| ZUP čl. 19c st. 3 (a disciplinary punishment 'ikada' imposed for a severe breach) vs ZPS čl. 117 st. 7 (erased from the records after five years) | no collision | erasure orders the record, it does not say the punishment counts as never imposed |
| ZUP čl. 19c st. 3 (two grounds joined by 'i') and 19h st. 2 (three dismissal criteria listed) | no dead rule | cumulative or alternative, each can hold; the IPTF criterion is one item of a list read as alternatives |
| ZUP čl. 19h st. 2, 19j (the Board proposes dismissal for a proven offence or severe breach, the case of čl. 61, an IPTF report; its confirmed decision binds the Government) vs ZPS čl. 62 (the appointing body 'može' dismiss on five grounds) | no collision | ZPS čl. 60 leaves the procedure to the ZUP and čl. 62 only permits dismissal; the ZUP does not say 'only' on its grounds (ZDK's did, and was settled); a Government that dismisses when the Board so decides honours both |
| ZUP čl. 19h st. 2 (the Board considers complaints about the commissioner's work) vs ZPS čl. 124 (the police board decides appeals on police officers' status) | no collision | considering a complaint and deciding an appeal can both be done |
| ZUP čl. 61 vs 19h–19j for the commissioner | settled | 19h–19j are the special procedure for him, and take čl. 61 up as a criterion |
| ZUP čl. 19d st. 2, 19e–19g (Independent Board appointed by the Assembly on its Commission's proposal) vs the appointments law | no collision | as BIH-0401–0403 (rejected): the act is silent on the competition, which can be held |
| ZUP čl. 19i, 19j (seven days; the Board may go to the Government itself) | no gap | the direct route covers a silent minister; a Government that neither appoints nor explains breaches st. 2 ('mora'), which is not a case without a rule |
| ZUP čl. 70 st. 2 (commissioner suspends his officers, the minister the others) vs ZPS čl. 114 st. 3 (the commissioner suspends police officers) for the commissioner himself | settled | express (ZPS čl. 137) and posterior point to the ZPS; that he would then decide on himself is a weakness of the text, not a second norm |
| ZUP čl. 70 st. 1 ('udaljit će se') vs ZPS čl. 114 st. 1–2 ('može') | settled | ZPS čl. 137, posterior |
| ZUP čl. 8 vs FBiH 81/14 čl. 6; Ustav FBiH čl. IV.C.10 | no collision | the same rule: the Constitutional Court decides, the federal minister's decision applies until then; the BIH-0780/0803 clash does not arise |
| ZUP čl. 7, 14, 45–54 vs FBiH 81/14 čl. 3, 38, 66, 96 | no collision | as BIH-0405 and BIH-0406 (rejected) |
| ZUP čl. 15 (rulebook by the minister with the Government's consent; the commissioner proposes his part) vs FBiH Zakon o organizaciji organa uprave čl. 51–52 | no collision | the same rule |
| ZUP čl. 31–32, 35 (custody, release after 24 hours) vs ZPS čl. 16 st. 2, 18 st. 2 (six hours) | settled | ZPS čl. 16 st. 2 yields expressly ('ako to drugim propisom nije drugačije određeno'); čl. 18 governs a restriction of movement, not custody |
| ZUP čl. 31–35 vs the criminal procedure law | not compared | the FBiH criminal procedure law is not in corpus/ (domain issues MH-93 to MH-96) |
| ZUP čl. 34 st. 2, 16 st. 2 (six months to claim compensation for unlawful detention, for discrimination) vs the obligations law and the state Zakon o zabrani diskriminacije | not compared | neither is in corpus/ |
| ZUP čl. 24, 26, 28, 29, 36, 39–43 vs ZPS čl. 5–9, 24, 27–32, 41, 58, 69 (uniform, badge, identification, free transport, others' vehicles, force and firearms, the assessment in seven or eight days, legal aid, oath, ranks) | settled | matters the ZPS regulates: čl. 137, posterior; the ZPS's own firearm conflict is BIH-0761 |
| ZUP čl. 40 st. 3 (firearm to stop a suspect about to attack a protected person) vs st. 1 (deadly force only to protect life) | settled | st. 1 orders every measure to be consistent with that priority (as MH-207) |
| ZUP čl. 41 st. 3 (in a unit, only on the commander's order) vs čl. 40 st. 2 | settled | the narrower rule (as MH-207) |
| ZUP čl. 40 st. 4 (weapons larger than a pistol in exceptional circumstances vs no long-barrelled weapon for any unit but special units 'ni u kom slučaju') | settled | the last sentence is the narrower rule within the permission |
| ZUP čl. 25 st. 2 (orders contrary to the constitutions and laws are not carried out) vs ZPS čl. 9 st. 2 (an order that would be an offence is refused) | no collision | the ZPS binds officers to lawful orders only (čl. 9 st. 1, 36 st. 5) |
| ZUP čl. 57, 59, 75 st. 2, 77, 78 (trainee for six months, professional exam) vs ZPS čl. 46–58, 63 (cadet, probation of 12 months) | settled | the ZPS regulates entry and probation: čl. 137, posterior |
| ZUP čl. 58 st. 2 (rights rest while an elected office lasts), st. 3 (minister's approval of other work) vs ZPS čl. 38, 122 st. 1 tač. l (resignation; commissioner's approval) | settled | ZPS čl. 137, posterior |
| ZUP čl. 58 st. 1–2 vs Izborni zakon čl. 1.8 and FBiH Zakon o radu čl. 168 | no collision | čl. 1.8 lets the persons it lists stand if they resign 'ili postupe u skladu sa zakonima kojima se regulira njihov status'; čl. 168 rests the rights on the employee's request |
| ZUP čl. 61 vs ZPS čl. 107, 112, 122 (end of employment) | settled | ZPS čl. 137, posterior; for other authorised officials the ZUP stands alone |
| ZUP čl. 62 vs ZPS čl. 101 st. 6–7 (interrupted leave) | no collision | the same rule |
| ZUP čl. 63 (funds for pay up to 30 % higher) vs ZPS čl. 84–87 | settled | ZPS čl. 137; the ZUP provides funds, the ZPS sets supplements |
| ZUP čl. 65 vs ZPS čl. 93 (death on duty: the pay of the last six months, or six times the last pay) | settled | ZPS čl. 137, posterior |
| ZUP čl. 66 (full pay during sickness, the Ministry pays the difference) vs FBiH Zakon o zdravstvenom osiguranju čl. 46–47 and ZPS čl. 89 | no collision | the federal law sets a floor of 80 % and a ceiling only for the fund's own payment; the ZPS grants full pay for the first period and does not limit what follows |
| ZUP čl. 64 vs ZPS čl. 39 tač. a, 122 st. 1 tač. d for police officers | settled | ZPS čl. 137, posterior; hence BIH-0908's witness is an employee who is not a police officer |
| ZUP čl. 68a, 17 st. 3 item 10, 12 item 21 (complaints office, supervisory commission) vs ZPS čl. 108 | no collision | the ZPS takes the office's chair as one of those who can start a procedure |
| ZUP čl. 71 (an objection does not suspend execution) vs ZPS čl. 124 st. 6 (an appeal to the police board does) | settled | ZPS čl. 137, posterior; also two different remedies |
| ZUP čl. 3 st. 3, 2 item 6 (aliens' movement: administration) vs čl. 23 st. 1 (the police) | no collision | responsibility for a task and taking part in it; neither is exclusive |
| ZUP čl. 2 items 5–6 (identity cards, travel documents, vehicles, aliens, weapons) vs the state and federal laws on them | not compared | not in corpus/; a competence question at most (cf. BIH-0400, rejected) |
| ZUP čl. 55 and the employees' rights vs the civil service laws | not compared | not in corpus/ (MH-792 ingests the federal ones) |
| ZUP čl. 80 st. 3 ('propisa iz stavke 1' leaves out st. 2), čl. 76 st. 3 ('iz stavke 1' for the attendees of st. 2) | not recorded | slips of reference, no effect |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read (table: čl. 19c st. 3, 19h st. 2). Čl. 19k and the IPTF
  clauses (19c st. 2 and 4, 19d st. 2, 19e st. 1) are tied to a mission's mandate: spent in fact, not unsatisfiable.
- impossible_duty: every time limit read. Čl. 80 st. 1–2 (15 days, two months) run from 14. 3. 1997 for duties of 3/97;
  17/02 only changed whom the minister consults and deleted an item of čl. 79, so no later act wrote a duty under a period
  already past (the BIH-0812/0861 shape). Čl. 19i, 19j (seven days), 32, 35 (24 hours), 42 (two and seven days) and 78 st. 4
  can be met.
- definition_defect: the terms fixed in the text (čl. 19c st. 4 'rukovodeća pozicija u policiji', 24 st. 1 'policajac',
  26 st. 1–3 'ovlaštene službene osobe') read by hand: čl. 26 st. 2 says who counts as an authorised official, st. 3 lets
  the rulebook list the posts; the rulebook applies st. 2, no second meaning.
- gap: the express domain (čl. 1) read. The commissioner's substitution (19b st. 4), a silent minister (19i, 19j) and a
  member's resignation (19g st. 2) have outcomes; the Board's quorum is left to its rules of procedure.
- temporal_scope: 3/97 (in force 14. 3. 1997), 8/02, 17/02, 4/05, and the ZPS 12/06 with čl. 137. The gazette date of
  12/06 is not in corpus/, but čl. 81 and the issue numbers put the ZPS later, which is all the settled pairs need.
  BIH-0908's norms both govern today on the text in corpus/ (no act after 4/05 amends the ZUP, meta.json).
- joint_compliance: composition rules čl. 16 st. 1 and 19e (two from the Ministry, five citizens). No Collective/Shares
  module was written; read: they can be met together.
