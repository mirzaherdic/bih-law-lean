# Method: what counts as a conflict

Part of the method (`docs/method.md`). Read for every issue that searches, certifies or cross-checks findings.

## What counts as a conflict

A conflict needs **one situation governed by both norms** in which **no conduct honours both**
(`DutyConflict`), or in which one norm **allows** what the other **forbids** (`PermissionConflict`),
and which **no reconciling priority rule decides** (`GenuineConflict`, see "Exceptions, priority
rules and open terms").

Look for:

| Scope | Example |
|---|---|
| `intra_act` | Art. 12 gives 8 days to appeal, Art. 40 of the same law gives 15 for the same decisions. |
| `amendment` | An amendment changes a deadline in one article but leaves a cross-reference fixing the old one. |
| `law_vs_bylaw` | A rulebook requires a document the law it implements says may not be required. |
| `law_vs_law` | Two laws of the same legal order regulate the same situation differently, neither saying which prevails, and neither the later nor the more special one (or the later one is the more general: *lex posterior generalis* against *lex prior specialis*). |
| `entity_vs_state` | An entity law regulates a matter the state law governs, in a way the state law forbids. |
| `cross_jurisdiction` | Only where both norms really govern the same situation (e.g. a state law that binds entity bodies). |

These are **not** conflicts:

- FBiH and RS (or two cantons) regulating the same matter differently. They are separate
  legal orders; a difference is a divergence, not a contradiction. Record nothing.
- A special rule that expressly or by settled principle overrides a general one
  (*lex specialis*), or a later rule that expressly repeals an earlier one. Where feasible,
  **prove** it settled (`Settled`, or `¬ GenuineConflictAt`) in the finding's module and reject
  it with that theorem named in `rejected_reason`; reject by prose only where the override cannot
  be encoded (say why). Keep the candidate if the override itself is unclear.
- Norms whose situations cannot overlap once both are read in full (definitions, scope
  articles, transitional provisions). Read the definitions and scope articles first.

`competence` findings (a body regulating outside its constitutional competence) cannot be
proved in this framework. Record them as `candidate` with kind `competence`, never `certified`.

## A ban on using a power the same act gives

One article lets someone do an act on stated grounds ('Poslodavac može otkazati ugovor o radu … u slučaju …'); another article of the same act
forbids that act towards certain persons or for a time, with no exception. The conditions cross, so *lex specialis* does not order them. Decided
in MH-1626 for dismissal during pregnancy and maternity leave (BIH-0054, 0066, 1329):

- **The ban is a limit on the power, and the pair is no finding**, when all four hold. Write the ban as an `Exception` of the permission, prove
  `¬ GenuineConflict`, and reject with that theorem; keep the literal collision as a control.
  1. Both stand in one act, and the ban names the very act the power allows ('otkazati ugovor o radu').
  2. The act allows it only on listed grounds (FBiH and Kanton 10 Zakon o radu čl. 96, 97, 102; Brčko čl. 112, 113, 120). A dismissal without a
     ground is unlawful anyway, so a ban that gave way to the grounds would forbid nothing new.
  3. The ban's words reach the ground: it runs for a time or a person ('za vrijeme trudnoće', 'tokom trudnoće') and names no reason or ground.
  4. Another ban of the act on the same conduct shows that such bans reach the ground unless they say otherwise: it writes the exception
     ('osim ako je počinio teži prijestup ili težu povredu', FBiH and Kanton 10 čl. 71; Brčko čl. 85, narrower) or a way out by consent
     (čl. 103; Brčko čl. 121).
- **This is an inference from the act's words, not a clause**: say so in `rejected_reason`. The other reading of čl. 60 and 76, by their headings or
  first limb (only a dismissal *because of* pregnancy), leaves no collision either. Only two articles read side by side, neither limiting the
  other, collide.
- **A ban worded by reason or ground** never meets the other grounds, so nothing collides: RS čl. 105 ('zbog trudnoće') and 183 st. 2 (only čl. 179
  st. 1 t. 1, 3 and 4, so not the serious breach of st. 2), state čl. 34 ('zbog toga stanja'), Brčko čl. 112 st. 4 (only st. 1 a).
- **It does not settle** where one of the four is missing. That a norm protects someone is no priority rule by itself: without point 4 the finding
  stays a `candidate` with the doubt in `explanation`. A permission that names the protected person or the ban is read as an exception to the ban. Two acts, ranks
  or legal orders follow the ordinary rules. A ban on acting only for a certain reason has its own rule (`formalizing.md`, "Priority data").
- **Treaties**: FBiH and Kanton 10 čl. 1 give way to a treaty that provides otherwise. None does (MH-1970, `documentation/leads/mh-1970-maternity-treaties.md`): the
  revised European Social Charter čl. 8 st. 2 forbids the dismissal too, and its Dodatak lets a state lay down an exception for misconduct but makes none; ILO
  Convention 183 čl. 8 and CEDAW čl. 11 st. 2 a are minimum standards, and more favourable national law is kept (Charter čl. H, CEDAW čl. 23). Going below the
  Charter (state čl. 34, RS čl. 37 st. 7) is no finding either: next section. A special law on public employment that is
  silent on pregnancy has the protection of the labour law it sends to: a full ban in the FBiH and cantons, the ban by reason in the state laws (BIH-3316 to 3320;
  `documentation/leads/mh-1995-civil-service-police-maternity.md`).

## A treaty that binds only the state

A treaty tells the state how its law should treat an act ('Zemlje potpisnice preuzimaju obavezu da: … smatra nezakonitim da …'); a law allows a private person or an employer that
act. Decided in MH-1996 for the revised European Social Charter čl. 8 st. 2 (BIH-2791, 2792, 2824) and applied in MH-2364 to the state civil service, police and indirect taxation laws (BIH-3316 to 3320), all rejected:

- **Read first whom the treaty binds, and how it says it is applied.** The Charter binds the contracting states, is implemented 'putem zakona i propisa' or other suitable means (čl. I), and its Dodatak,
  Dio III, says that it holds 'pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru predviđenom u njenom Dijelu IV'. So its Dio II gives an employer no command: put the
  person whose conduct is judged into the situation, and no situation falls under both norms (`not_genuine`). An employer that is an institution of BiH changes nothing: the duty is about what the law says, not about the notice.
- **It is not cured, only no collision**: a law below the Charter may breach what BiH undertook, which the Charter leaves to its own supervision. Say so in `rejected_reason`; no defect kind covers it.
- **Prove the direct reading as a control**, with the priority rules. Between a treaty and a law of the state (both `rank` `law`) *posterior* decides where the scopes cross: date the treaty by its entry into force for BiH
  and the law's article by the act that last wrote it. So state čl. 71 (60/10) prevails over the Charter (1 December 2008), and the Charter over state čl. 88 (26/04).
  Date each ground on its own (BIH-3316: probation from 43/09, two negative ratings from 19/02). An amendment that only names another appeal board does not date the ground (BIH-3318, 3319). Against an entity law nothing
  settles, so there the rejection rests on the addressee alone. The BiH Constitution čl. II st. 2 ranks only the European
  Convention and its protocols above the laws. The FBiH Constitution čl. VII.3 ranks every treaty in force above the Federation's legislation: that says which norm prevails, not whom it binds, and does not reach state or RS laws.
- **Exceptions given as examples** ('mogu se predvidjeti izuzeci, na primjer'): the list is open and gives no test, so whether another ground (poor results, an abolished post) may be added is an `OpenTerm`. Never read it as closed.
- **It does not reach** a treaty that speaks to the person itself (ILO Convention 183 čl. 8 st. 1, 'Protivzakonito je da poslodavac …'), nor one a constitution makes directly
  applicable (European Convention) or annexes to itself (the 1961 Charter in the FBiH Constitution): decide those on their own words.

## The bankruptcy law against rights from another law

FBiH Zakon o stečaju (53/21) against the older law on obligations. Decided in MH-2382 (BIH-3392, 3393, rejected), and in MH-2442 for the laws of RS (16/16) and Brčko (BIH-3613 to 3618, rejected):

- **The trustee's choice (čl. 124 st. 1) is a permission.** It does not take from the partner a right to end the contract that a law gives: where the bankruptcy law wants that, it writes 'ne može otkazati' (čl. 64 st. 1, 132),
  and čl. 136 voids only contracts. An inference: say so, and prove the bound partner as a control.
- **A ban for a phase or after a silence** ('Tokom trajanja prethodnog postupka', 'Ako … ne dostavi izjavu') has that phase or silence as a condition, in `scope`. A special contract rule without it then crosses with the ban, and the later
  bankruptcy law prevails. With the condition moved into the conduct, the contract rule would be special and earlier and the conflict genuine: prove that as a control. A contract rule itself written for the same phase is narrower: keep it.
- **A mandate for the mandatary's own claim** (law on obligations čl. 770) against the end of mandates on assets of the estate (RS čl. 129, Brčko čl. 134): the assets are a condition, so the conditions cross and the bankruptcy law prevails. Prove the
  words as a limit on the effect as a control.
- **'Trajni obligacioni odnos'** (čl. 64) is not defined. Look first whether the result depends on it.

## A fixed ban against a treaty freedom with limits

A law forbids something to a class of persons, or orders an authority to refuse it, with no exception and no weighing; a treaty gives everyone the freedom and allows only limits 'potrebna' or 'neophodan u demokratskom društvu'.
Decided in MH-2367 (BIH-3337), MH-2375 (BIH-3371 to 3373) and MH-2377 (BIH-3331, 3377, 3378, 3380); the same answer for the other findings of MH-2085:

- **Necessity stays an `OpenTerm`**, written as an `Exception` of the freedom. That the ban is fixed proves nothing by itself: a legislator may draw a clear line. The theorem takes `¬ necessary.Holds witness` as a hypothesis, and
  `no_collision_if_necessary` is the control. Choose a witness that touches none of the listed aims, or in whose case the ban does not serve them.
- **A fixed line is no answer in the other direction either**: the European Court accepts general measures (Guide on Article 11, § 79) and found rules on the time of notice without exceptions too rigid (§ 111). Prove as a second
  control that nothing collides if a clear line were enough by itself, and say in `explanation` where the witness is weak (BIH-3378: the organiser could have been in time).
- **Only an order collides.** A power ('može', 'ovlašteni su') leaves room for the test. A sentence of the law that its limits are those 'nužna u demokratskom društvu' gives the authority no test: an inference, so prove the other reading as a control.
- **Look for the Court's judgments on that kind of ban**, and cite only those read. They support the hypothesis and do not replace it (automatic exit bans for debts: Riener v. Bulgaria, 46343/99, §§ 127, 128).
- **'Diskriminacija' is an `OpenTerm` too**: the texts do not say when a difference has a sufficient reason.
- **Which treaty.** The Convention and its protocols stand above the laws (Ustav BiH čl. II st. 2): `outranks`. The Covenant does so only over the Federation's laws (Ustav FBiH
  čl. VII.3, BIH-3374 to 3376); a later state law whose ban is narrower is settled against it. Ustav BiH čl. II st. 4 secures the rights
  of the agreements of Aneks I to all persons without discrimination; a finding on the Covenant against a state law needs that norm and its open term (`BihLaw/Findings/Bih3371.lean`, not to be opened in its cross-check).
- **A duty of an authority to refuse** is met by the authority's duty under the treaty (Ustav BiH čl. II st. 6): a `duty_conflict`. A ban on the person's own act is a `permission_conflict`.

## A law that refers a matter to another law

One article of a law says that a matter is laid down by another law ('Odredbama Zakona o … propisani su …'), and another of its articles has a rule that meets that law. Decided in MH-2439 on the law on courts of Brčko, čl. 38 st. 1 (BIH-3605, 3607, rejected; BIH-3606, proved once):

- **Look for such an article before certifying**, and read the law's own rule with it: write the reference as an `Exception` where the rule keeps a field of its own beside it. It is no clause 'osim ako', so an
  inference: say so and prove the conflict without the reference as a control.
- **Not where the reference would empty the rule**: then the law says two things, and the conflict stays, with the other reading as a control.

## 'Smatra se' with and without a proviso on proof

One law deems a fact ('smatra se da je …') 'ako … drugačije ne dokaže', the other deems the same fact without the proviso. Decided in MH-1627 (BIH-1324, rejected):

- **The missing proviso alone is no conflict.** Facts a law presumes may be disproved 'ako zakonom nije što drugo određeno' (FBiH Zakon o parničnom postupku čl. 125 st. 3; Zakon o upravnom postupku
  čl. 158 st. 3): write that rule as an `Exception` of the norm without the proviso. This is an inference: say so, and keep the fixed consequence as the reading not taken.
- **It does not reach** a law that excludes the proof ('ne može se dokazivati suprotno', FBiH Zakon o bankama čl. 210 st. 3), or a 'smatra se' that classes or defines something (night work, a type of contract).
- In another legal order read that order's own procedure law first.

## General majority rules and tasks given to other rules

Decided in MH-2261 on the Constitution of Kanton 10:

- **A general majority rule** ('Ostale odluke … donosi natpolovičnom većinom') says how many votes a decision needs, not that nothing else can be asked. A higher act that adds a condition for some acts (the
  clubs' majorities, FBiH čl. V.7b) can be met together with it: reject, and prove the other reading as a control (BIH-3255). Where the lower text lays down the majorities of that same procedure, compare them (BIH-2999).
- **'Propisima osigurat će se …'** gives a task to whoever writes those rules. It binds nobody who applies the rules in force, so it does not collide with them (BIH-3263). A right the text itself gives
  ('garantuje se jedno mjesto'), with the rules only for carrying it out, is not covered (BIH-3006).
- **A sentence that only describes a body** ('Nacionalna struktura poslanika u Skupštini odražava …'), with no authority, means or measure, is such a task too, where the same text's election rules know only votes and lists
  (MH-2426, BIH-3508, rejected). 'Mora odražavati' or a task given to a named body is not covered.
- **Two paragraphs that name the same persons, one in the plural ('tvrde'), one in the singular ('tvrdi')**, and take over a model that divides 'više od jednog' from 'samo jedan': read them as that division, and prove the literal
  'ili' as a control (MH-2426, BIH-3504, rejected; with other words BIH-3020).

## Čl. 113 of the FBiH misdemeanour law

The FBiH Zakon o prekršajima (63/14, 19/25) limits fines and protective measures (čl. 12, 22, 28–34) and says: "U slučaju da su drugi
zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon" (čl. 113 st. 2). Decided in MH-988:

- **A cantonal law outside the limits**: a candidate (`cross_jurisdiction`). The clause names the norm to apply, but across legal orders
  that is a finding of subordinate illegality, not a settled pair. St. 4 (six months to align the fines, long over) does not cure it.
- **A federal decree or rulebook outside the limits**: a candidate (`law_vs_bylaw`); a higher rank never settles.
- **A federal law earlier than 63/14**: settled. The clause is later, of the same order and rank, and aimed at exactly this case.
- **A federal law later than 63/14**: a candidate (`law_vs_law`). The later and special law and the clause point opposite ways (BIH-1600).
- **A federal law earlier than 63/14 whose fine a later amendment set** (MH-1894): date the fine by the amendment that replaced the amount, so it counts as later (BIH-2545, 2546). An amendment that
  left the amount alone does not count. Prove the result of the other date as a control.
- **A federal law with a priority clause of its own** (MH-1711): the next section. An earlier one, as the law on courts (38/05 čl. 80 st. 2), gives way to 63/14 (BIH-2284).
- **The limits of čl. 22 st. 4 and 5 are worded for the legislator** ('ne može se propisati') but meet the power to fine (MH-1285): st. 2 here tells whoever
  applies the laws to apply this one, and čl. 19 keeps even a mitigated fine at the least statutory amount. Prove the other reading as a control (BIH-1776).

## Two laws that each claim priority

Two laws of one legal order and rank, each with a clause that it applies where other laws are contrary to it. Decided in MH-1711 (BIH-2284):

- **Between these two laws only the later clause counts.** It speaks of the other laws it found in force, the earlier law with its clause among them; if the
  earlier clause withstood it, the later one would say nothing against that law. This is *lex posterior* applied to the clauses, an inference and no clause: say so.
  Leave the later law out of the earlier norm's `overrides`, with the reason in the doc comment, and prove the other reading (both clauses at full strength) as a control.
- **Date the clause, not the last amendment of the act**: a clause enacted again or replaced has the date of that amendment; one that an amendment left alone, or only gave an exception, keeps its own.
- **Then the other rules.** The later law is later and has the clause. If the earlier norm is not strictly narrower, the pair is settled: reject with `Settled`. If it is, *specialis* points
  back and the finding stays.
- **Only a clause on contrary laws counts.** An order to align other laws, or an article that says which bodies act, is none. Where only the earlier law has a clause, nothing changes: a later law
  without one stays a finding (BIH-1600).
- Applied in MH-1770 to the budget law (102/13 čl. 105) against the courts law (38/05): BIH-1987 settled for the budget law, BIH-1988 certified (the courts law's norm is the narrower).

## The limits of the state misdemeanour law

The state Zakon o prekršajima (41/07 to 65/20) limits the fines of state acts (čl. 19), protective measures (čl. 20) and limitation (čl. 22), but has no clause like čl. 113 st. 2 above. Used in MH-1478:

- **A state law earlier than the limit**: a candidate (`law_vs_law`): later general law against earlier special law. **A later one**: settled, special and later.
- **Date each limit**: the lowest fines of čl. 19 st. 2 (500 KM for a legal person, before 200) and čl. 15d are from 36/14 (20. 5. 2014); čl. 19 st. 3 to 6, 20 and 22 from 41/07.
- **A bylaw outside the limits**: a candidate (`law_vs_bylaw`).
- **The state as offender (čl. 15d, MH-1811)**: a law that fines 'ako zakonom nije drugačije propisano' gives way to čl. 15d, whether or not that article covers ministries: write the clause as an exception (BIH-2403, rejected).
- **Čl. 19 is worded for whoever lays a fine down ('može se propisati') but reaches the power to fine under an older law** (MH-1810, BIH-2396 to 2400): čl. 1 speaks to those who decide on misdemeanours;
  čl. 8 st. 2 treats Poglavlje II, where čl. 19 stands, as the court's general substantive law; and since no law binds later laws, st. 3 would otherwise limit no law. This is an inference, weaker than
  for the FBiH law: say so in `explanation` and prove the other reading as a control (`no_conflict_if_legislator_only`; the limits of čl. 19 are in `BihLaw/Findings/Bih2396.lean`, not to be opened in the cross-check of BIH-2396 to 2400).
- **Tax and customs fines** (MH-1809): čl. 19 st. 6 is special. It allows a multiple of the tax or a percentage or multiple of the value of the goods for every kind of offender, names no lowest amount and stops at 200.000 KM. A percentage of turnover is
  neither, so st. 3 and 5 apply (BIH-3196, 3197).
- **The gravest rule for one act** (MH-2201): čl. 103 st. 3 of the indirect tax procedure law (89/05) applies only the rule with the greatest sanction where one act falls under several, for the misdemeanours of every
  indirect tax law (čl. 108 st. 1). Write it as an `Exception` of the lighter VAT fine (čl. 67, text of 9/05) and look for that law's own fine for the same act before formalizing. Against the excise law (49/09, later and special) the texts
  do not decide (MH-2402): prove both readings and leave the finding a `candidate`, also after a cross-check (BIH-3200).
- **The indirect tax procedure law** (89/05) has a clause on contrary laws (čl. 2 st. 2) but is earlier than this law, which has none: a candidate, as under "Two laws that each claim priority" (BIH-3194 to 3198).
- **The Authority's own procedure for indirect tax fines has ended** (MH-2202, BIH-3202 to 3205, rejected): čl. 68 of the law on the Authority (89/05) kept it only until the entity misdemeanour laws were aligned, and this law applies
  only since those laws do (čl. 49). Write čl. 68 as an exception of the special norm. It reaches how a fine is imposed and contested (procedure law čl. 123–128, VAT law čl. 68 as to fines), not amounts, limitation or concurrence.
  An inference: say so, and prove the other reading as a control. A special law without such an end stays a finding (BIH-2408, 2813).
- **Limitation** (MH-2200, BIH-3194, 3195): čl. 22 st. 1 speaks to whoever prosecutes, and st. 2 is its only exception, so an older law's period over three years collides; prove it for every period of at most three years. An inference: prove the
  reading that leaves older periods standing as a control.
- **Deletion from the register of fines after five years** (čl. 40 st. 2) is no limitation of the debt: čl. 43 st. 6 says 'brisat će se … i neće biti naplaćena' where both are meant. A longer time to collect is no conflict (BIH-3207, rejected).

## The priority clause of the indirect tax procedure law

State Zakon o postupku indirektnog oporezivanja (89/05, 100/13) čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona.' Decided in MH-2216 (BIH-0501, rejected):

- **An earlier state law gives way, also one special for its tax** (the VAT law's text of 9/05), as an earlier law does to čl. 113 above. That is an inference: say so and prove the other reading as a control. Date the
  tax law's provision: one that a law after 89/05 wrote is the later one, a candidate as in BIH-1600.
- **First read what the procedure law leaves to the tax laws**: čl. 14 st. 1 and 2 leave them the refund and its time limit, not the interest of st. 3 and 4; čl. 136 the appeal.
- **A rulebook against a tax law so displaced**: write the clause as an `Exception` of the tax law's norm. If the rulebook says what the procedure law says, nothing collides. Always read this law before certifying a rulebook on refunds, interest or control against a tax law.

## The priority clause of the state discrimination law

State Zakon o zabrani diskriminacije (59/09, 66/16) čl. 24 st. 1: 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj zakon.' Used in MH-2190:

- **It reaches only proceedings under that law**: the lawsuit of čl. 12 and, on the law's own usage (čl. 7 st. 2 tač. j, čl. 15 st. 1 with st. 8), misdemeanour proceedings for its čl. 19 to 21. The second is an inference: say so.
  It does not reach what an employer or a superior decides before any proceeding: leave the clause out of `overrides` there.
- **Dates**: čl. 19 to 23 and 24 st. 1 to 3 are from 59/09 (in force 5. 8. 2009). An older state law whose conditions cross with it gives way by *posterior* alone (BIH-3166, 3171, rejected).
- **A later state law** in such proceedings: the clause and the later date point opposite ways, as in BIH-1600.

## The milder later law and misdemeanours

A law that keeps the old, heavier fines for earlier misdemeanours ('na prekršaje počinjene prije … primijenit će se'), without an exception for a milder new law (MH-2059, BIH-2989, candidate):

- **The rules**: Covenant on Civil and Political Rights čl. 15 st. 1, third sentence (printed); European Convention čl. 7 st. 1 (the Court's reading: Scoppola v. Italy (No. 2), §§ 103–109). The FBiH and state misdemeanour laws have none,
  and FBiH čl. 18 does not take over KZ čl. 5.
- **They reach misdemeanours** on the Court's case law: what is 'criminal' follows the nature of the offence, not its name (Muslija v. BiH, §§ 25–31). For the Covenant that is open.
- **Witness**: an offence whose old and new ranges do not meet, by one person under both laws, without mitigating circumstances, not yet barred by limitation (FBiH čl. 50, 52 st. 3).
- Silence of the new law is no conflict: only an express rule that keeps the old fines is.

## Two fine ranges for one act

FBiH Zakon o prekršajima čl. 24: where one act is several misdemeanours ("više prekršaja"), a fine is fixed for each and a single one imposed
from them. Ask first how many misdemeanours there are (čl. 2 st. 1: each is the breach of a regulation). Decided in MH-831 and MH-1161:

- **Laws of two bodies (canton and Federation)**: two. Each body may fine only breaches of its own regulations (čl. 12 st. 3), also where its
  own duty is worded by reference to the other's law. Each range bounds its own fine: no collision, reject with `not_genuine` (BIH-0887, BIH-0709).
- **Two points of one act that punish the breach of the same rule by the same act of the same offender**: one misdemeanour, described twice.
  Čl. 24 has nothing to join and both ranges bound the one fine: a finding if specialis does not order them (BIH-0096, BIH-0274). Add the
  control that nothing collides if they are two (`no_collision_if_two`).
- **One prohibition stated in two articles** (MH-1247): where both forbid the same act of the same person on the same thing, it is one rule stated twice.
  An article that only classes conduct (traffic law čl. 42a, 'smatra se') is no rule of its own; the rule is the one breached.
- **Which conditions to compare for specialis** (MH-1247): alternatives that are different facts (alcohol 'ili' drugs) are compared one by one, on both
  sides (BIH-1679 settled); a list that names one thing with its parts, or a class, is compared whole. Prove what the other division gives.
- **Two points that punish breaches of different rules**, though by one act: two misdemeanours, no collision.
- **Two laws of one body**: čl. 12 st. 3 does not separate them. Apply the same-rule test; if they are one, specialis and posterior come next.
- **A weapon at a gathering, gathering law and later weapons law of one canton** (MH-2368): one rule stated twice. Compare the rules that fine (who is fined), not the bans they refer to. 'Oružje' is a class, compared whole:
  where the weapons law bans only some kinds at gatherings ('vatrenog, vazdušnog i hladnog'), a gas pistol falls under the gathering law alone, the conditions cross and the later weapons law prevails (BIH-3353 to 3355, rejected).
  Where it bans every weapon, the gathering law is strictly narrower and earlier, and the finding stays (BIH-3351). Prove the other division as a control. An earlier law's 'samo ovim zakonom mogu se propisati …' speaks to
  lawmakers and is no clause of priority: an inference, so prove the other reading too.
- Čl. 19 lets a fine go below the minimum in mitigating circumstances: use a witness without them, or one above a ceiling.
- **Fines of state acts** (state Zakon o prekršajima, 41/07 to 65/20; MH-1466): the same tests. Čl. 21 has the rule of čl. 24 and binds the courts of both
  entities and Brčko (čl. 8 st. 2). All state fines come from laws of BiH or decisions of the Council of Ministers (čl. 4), so two state laws are 'two laws of
  one body'. The law has no rule on mitigation: čl. 8 st. 2 leaves that to the entity or Brčko law of the court, so choose the witness as under čl. 19 above.
- **The indirect tax procedure law** (89/05; MH-2200, MH-2230): čl. 109 st. 2 has a fine imposed for each of several misdemeanours, also by one act; čl. 103 st. 3 (the gravest rule only) is read as the case of one misdemeanour
  that several rules describe. An inference: only so do both keep a use. No conflict between them, nor of čl. 103 st. 3 with čl. 21 of the state law (BIH-3237, 3206, rejected).
- **Two ranges in the state law on customs misdemeanours** (28/22; MH-2417, BIH-3405 to 3410): čl. 103 st. 3 above does not bind the courts there. 'Odgovorna lica' are those who commit what is laid down 'u ovom
  zakonu' (čl. 106 st. 1), čl. 108 st. 3 leaves customs misdemeanours to a special law, and 28/22 čl. 43 has the courts apply the material provisions 'ovog zakona' (so also Zakon o prekršajima čl. 8 st. 1). The 'carinska pitanja'
  of čl. 103 st. 1 are then the customs breaches the procedure law fines itself. An inference: say so and prove the other reading as a control
  (`BihLaw/Findings/Bih3405.lean`, not to be opened in the cross-checks of BIH-3405 to 3410). For an act that the procedure law fines
  too, see the next item; VAT and excise fines, which no special law takes out, are above.
- **A customs breach that the procedure law fines too** (MH-2419, BIH-3415 to 3418, rejected): čl. 108 st. 3 gives it to 28/22, so čl. 116 to 121 give way where that law fines the act, and čl. 2 st. 2 does not take back what
  the same law gives away. An inference (čl. 116 and 119 name customs papers): prove the other reading as a control. Čl. 103 st. 3 then has one rule only. Read čl. 6 first: 'indirektni porezi' covers import and export duties
  only where they are named, so čl. 117 and 121 do not reach them. Not decided: VAT or excise lost through the same customs declaration.
- **The same rule, in that law**: look at the article of the customs law each point cites. The same article and the same carrying or filing: one misdemeanour. Different articles: a doubt (BIH-3406), stated in `explanation`.
  Where one point is narrower than several others taken together, prove that comparison as a control: the text does not say whether they are one rule (BIH-3406, 3410).
  Applied in MH-2418: the same article for a warehouse keeper's removal of goods (BIH-3411); different ones, so a doubt that keeps the finding a `candidate` also after a cross-check, in BIH-3412 to 3414.
  'Ne ispunjava obaveze' is a class, compared whole; prove the duties one by one as a control.
- The FBiH law covers misdemeanours of federal, cantonal and municipal regulations tried in the Federation. For fines of an RS or Brčko act
  read that order's own misdemeanour law; until it is in `corpus/`, the doubt stays in `explanation`.

## Special bases, floors and exemptions in the RS law on contributions

RS Zakon o doprinosima. Decided in MH-2441 (BIH-3591, 3594 to 3596, rejected). All are inferences from the act's structure: say so, and prove the other reading as a control.

- **A floor under a base another article gives** ('ne može biti niža od', čl. 10a) goes where that base goes: a special base that displaces the general one displaces its floor. Look for a list of all bases (čl. 24) that leaves the floor out.
- **'Ne plaćaju se' under a heading on exemption** (čl. 21) is an exception of every duty to pay, not a permission beside it, above all where the general rule already leaves the exempt case out.
- **One item names a class, a later item of the same list groups inside it** (čl. 11 tač. 1 and 3): the later item is the special rule for all its groups.
- **'Uvećava se' without a figure** (pension law čl. 155) adds to the rate another law sets; see whether the act speaks of a second payment 'pored' the first.

## Two penalty bands for one act

FBiH Krivični zakon (KZ) čl. 54 st. 1: where one act is several offences ('više krivičnih djela'), a sentence is determined for each, within its own
band, and nothing collides. The KZ does not say when one act is several, so ask that first. Decided in MH-1611 for the pairs of MH-1312:

- **One offence described twice**: the same person, the same act on the same object (thing, loan, tax debt) and the same harm, and the two descriptions
  differ only in what else each reaches (other persons, objects, ways of acting), or only one of them adds something (an aim, a duty). Čl. 54 has nothing
  to join and both bands bound the one sentence: a finding if specialis does not order them (BIH-2237 to 2241).
- **Several offences**: each description takes in a harm present in the act that the other leaves out (another victim, another protected interest).
  Each band bounds its own sentence: reject with `not_genuine`. So a protected database of personal data (the persons in it; the holder whose
  protection is broken: BIH-2262) and ethnic hate speech in a medium (the peaceful relations of the peoples; public order endangered: BIH-2265).
- **A graver paragraph against another article's offence** (MH-1621, MH-1622): where that offence is narrower than the basic form and the graver paragraph grades 'krivično
  djelo iz stava 1', the special offence displaces the whole article: reject (BIH-2253, BIH-2255, BIH-2261). Where the paragraph names the fact instead, the reading is weaker: prove both.
- **The chapter** of an offence hints at the protected interest and decides nothing alone: money laundering and concealment, or abuse of powers and tax evasion, stand in
  two chapters and can be one harm.
- **An express clause** ('a time nije učinjeno drugo krivično djelo za koje je propisana teža kazna', čl. 216 st. 2, 227, 270, 315) settles its own article only. Its absence
  elsewhere proves neither one offence nor two; the doubt stays in `explanation`, with the control `no_collision_if_two`.
- **Then specialis**, as under "Two fine ranges": a class ('novac ili drugu imovinu') is compared whole. Within one article the paragraph for the graver form takes the case
  from the lighter one: write it as an exception, or leave those cases out of the situation.
- **A graver and a milder paragraph of one article** (MH-1613): read the reference. Where the KZ gives the small case its own paragraph, 'krivično djelo iz stava 1' does not mean that case
  (čl. 287 st. 1 and 3, čl. 290 st. 6), so a graver paragraph written for 'stav 1' leaves it to the milder one: reject (BIH-2249).
- **A special offence and the graver paragraphs of the general article** (MH-1612, MH-1621, MH-1623): where every case of the special offence is a case of st. 1 of the general article, and the graver
  paragraph grades 'krivično djelo iz stava 1', the special offence displaces the whole article: reject with `Settled` (BIH-2244, 2256, 2261), and prove the graver paragraph alone as the reading not
  taken. Where that paragraph names the fact and not the offence of st. 1 ('protupravno lišenje slobode', BIH-2236), compare it on its own.
  The same where the graver paragraph grades that offence by a kind of object it names ('mjenice, čeka', čl. 373 st. 2 against čl. 256; MH-1997, BIH-2250).
- **Mitigation** (čl. 50, 51) lowers floors, never lifts a ceiling: prefer a sentence above a ceiling, or a fine where only prison is laid down with a
  minimum. Otherwise say that the witness has no mitigating circumstances.
- **'Ako je krivičnim djelom … teško tjelesno ozlijeđen…' against an offence of intended injury** (MH-1955): the KZ uses this formula where only an unintended injury can be meant (čl. 175 st. 3,
  176 st. 2, 337 st. 2) and adds 's umišljajem' for an intended one (čl. 288, 289 st. 2). Whether it also covers the intended injury is open. A pair with čl. 172 st. 1, 2 or 4 that rests on it alone
  stays a `candidate` (BIH-2227); look for another ground of the paragraph, as a child victim in čl. 222 st. 3 (BIH-2224).
- **'Ili na drugi način'** closing a list makes the acts before it ways of the last one (čl. 179, 251, 272, 300). Where that reading is disputed, look for a witness that
  meets both readings before resting the finding on one.

## The principles clause of the administrative procedure laws

'Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije …, s tim da ne mogu biti suprotna načelima ovog zakona' (čl. 2 of the FBiH and Brčko laws; the state law has 'protivna'). Decided in MH-2431 for Brčko
(BIH-3523, rejected):

- **It does not bind a later law of the same rank**: it tells whoever makes a special law how to make it. A later special law that excludes the appeal prevails. An inference: say so, and prove the other reading as a control.
- **An earlier special law**: *specialis* and *posterior* point opposite ways whatever čl. 2 does (BIH-1695, certified).
- **Which bodies a law on administrative disputes covers** ('Pod organom … podrazumijevaju se'): before reading the list as closed, look for bodies the same law treats as covered though the list leaves them out (FBiH čl. 11: BIH-1854;
  Brčko čl. 7 and 19, the Appeals Commission: BIH-3522). Then it is read by function: whoever rules in an administrative matter in the exercise of public powers.

## A collective agreement against a law

An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law (`rank` `bylaw`).
Decided in MH-1070 on the Kanton Sarajevo police agreement (BIH-1543 to 1546):

- **Its own clause for the most favourable right** does not settle a clash with a law: the clause stands in the lower act. Čl. 19 of the Zakon o radu
  lets an agreement give more than **that** law only; another law needs its own clause (as the USK police law has, BIH-0392).
- **A clause of the law** that agreements apply 'ukoliko nije drugačije određeno ovim zakonom' names the norm to apply. For an agreement made for the
  very persons that law governs it is read like čl. 113 above: the lower rule stays a finding. Prove the other reading (an exception) as a control.
- **Where the law's figure is a minimum**, or the law gives more than the agreement, nothing collides.

### A collective agreement against a decree

Decided in MH-1834 on the Županija Posavska police agreement, signed by the Government whose decree gives less (BIH-2425 to 2429):

- **The agreement stands below the decree too.** Čl. 141 st. 1 names 'drugi propisi' beside the law. `Rank` has one level for both, so give the decree's norm `outranks` the agreement, sourced to that
  sentence. The agreement's clause (`overrides`) and later date point the other way: nothing settles the pair (`unsettled_of_outranks`). This is an inference: the agreement is not issued under the decree.
  Say so in `explanation` and prove the other reading (both equal, the agreement prevails) as a control; `BihLaw/Findings/Bih2426.lean` has both lemmas (not to be opened in the cross-check of BIH-2425 to 2428).
- **Where a law itself orders the decree's figure to be used** ('pomnoži sa koeficijentom … iz članka 93.'), the clash is with the law (`rank` `law`). A law that only leaves an amount to the Government does not raise the decree's rank.
- **A condition for payment** (household, budget, consent) stands in the decree's amount (the sum, or none), not in its `scope`: otherwise the decree looks special only because it gives less often.

## The state data protection law of 2025 against older acts

State Zakon o zaštiti ličnih podataka (12/25), applied since the beginning of October 2025. Decided in MH-1769 (BIH-2342 to 2348):

- **Čl. 116 st. 1** (other laws are to be aligned by 8. 3. 2027) is an order to lawmakers: it suspends nothing and names laws, not bylaws. **St. 2** gives controllers that time for
  processing already begun: write it as an `Exception` and take a witness whose processing began after October 2025.
- **Čl. 25 st. 1** lets a special law restrict only čl. 7, 14–24 and 36, under conditions that are a judgment. Against a law that excludes more, use a duty outside that list
  (čl. 32). A bylaw restricts nothing.
- **Čl. 8 st. 3 and čl. 54 st. 1** say what a law must contain and speak to the lawmaker; they forbid a controller nothing. What binds it is čl. 8 st. 1 with st. 2 (the
  ground is laid down by a law). For a personal number use čl. 18 st. 1 of the state law on the number (only where a law expressly prescribes it).
- **Biometric data**: čl. 57a and 57b add conditions and lift no ban of čl. 11, whose exceptions are in its st. 2.
