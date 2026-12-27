# Method: what counts as a conflict

Part of the method (`docs/method.md`). Read for every issue that searches, certifies or cross-checks findings.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`docs/method/conflicts--fines-and-penalties.md`: fines, misdemeanour laws and penalties: čl. 113 of the FBiH misdemeanour law, the limits of the state one, the milder later law, two fine ranges or two penalty bands for one act.
`docs/method/conflicts--companies-and-registration.md`: company laws and the registration of businesses.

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

- **A defence that names two offences against a rule of proof in one of them** (RS Krivični zakonik čl. 208g, 208b st. 4; MH-2547, BIH-3476, proved twice): whether the defence is compared whole or per offence, and whether the proof
  is its condition or its conduct, decides *specialis*, in either direction. Prove both orders as controls; without words that decide, the finding stays a `candidate`.

- **A list of persons that ends in 'i druge osobe' against a later ban on one of them** (judges on election commissions, Izborni zakon čl. 2.12 st. 4 against Zakon o VSTV-u čl. 82 st. 5; MH-2561, BIH-3783, proved twice): the rule on the named person
  alone is special and earlier, so the conflict is genuine; the list compared whole crosses with the ban, and the later ban prevails. Prove both; without words that decide, the finding stays a `candidate`. Date the words on that person, not the paragraph.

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

## The RS law on real rights against the older law on obligations

RS Zakon o stvarnim pravima (124/08) against čl. 966 to 996 of the Zakon o obligacionim odnosima (1978) on pledges. Decided in MH-2443 (BIH-3619, 3620, rejected):

- **Čl. 344 st. 1 ('ako posebnim zakonom nije drukčije određeno')**: an older rule that is strictly narrower is the special law it makes room for; one that is not gives way to the later law. So a pair does not become
  genuine through *specialis* against *posterior*. An inference: write the clause as an `Exception` and prove the reading without it as a control.
- **The same clause in the labour laws** (RS Zakon o radu čl. 1 st. 1, Brčko čl. 1: 'ako posebnim zakonom nije drugačije određeno'; MH-2471): an older, strictly narrower rule of the safety or strike law is an `Exception` of
  the labour law's general rule (BIH-3734, 3735, 3736, rejected), with the reading without the clause as a control. Look for such a clause in čl. 1 before filing an older special law against a labour law.
- **Compare all the older rule covers**: čl. 996 extends the rules on pledged things to claims and other rights; čl. 153 st. 1 also covers a pledge given by law.

## A ban and a permission for one of its cases, in one article

'Ne može se održati prije …, niti 15 dana od …', and further on 'mogu se održati istovremeno' (Zakon o stečaju čl. 106 st. 2, 5; MH-2446, BIH-3687, 3691, rejected; RS čl. 101 st. 2, 5; MH-2478, BIH-3794, rejected): if every case of the permission is a case of the ban, the permission would
never apply unless it is the exception. It is the narrower rule and prevails (`Settled`), provided the ban keeps other cases. An inference: say so, and prove the side-by-side reading as a control.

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

## Constitutions against the laws that carry them out

Decided in MH-2475:

- **Look for the constitutional court's reading of the very clause first.** 'Mogu imati … pod uslovom da' (Constitution of BiH čl. I st. 7 tač. d, dual citizenship under a treaty) reads like a ban without the condition; the Court held in U 9/11,
  §§ 35 and 37, that it orders nobody to give up the other citizenship (BIH-3745, rejected). Where the judgment decided another case, say so, and prove the literal reading as a control.
- **A duty with no time and a duty with a date, on different bodies**: write the whole course of events with the times other laws set, and look for one that meets all of them, also if the first duty is due at once (BIH-3751, rejected).
- **A limit that follows a figure outside the law** (the cost of living): put the figure into the situation and prove for which values the norms collide. A witness may use an official figure that was read; name it, its source, and that it is not in `corpus/` (BIH-3752).
- **'Može obavljati najviše jednu …'** (election law čl. 1.8 st. 4, offices held together; MH-2558, BIH-3747, proved twice): a permission or only a limit. Čl. 1.10 st. 1 tač. 8 of that law ends a mandate for offices incompatible
  'kao što je predviđeno zakonom', not 'ovim zakonom', which speaks for a limit. The text leaves it open: the finding stays a `candidate`. Prove both readings.

## The Constitution of Republika Srpska against the election law

Decided in MH-2480 and MH-2564 (BIH-3764, 3766, 3767, certified):

- **The Constitutional Court applies the state law** (U-29/25 §§ 64 to 68, end of the President's mandate; U-12/24 §§ 40 to 45, conduct of elections): that names the norm to apply and settles nothing. Neither decision discusses čl. 70, 72 or 87.
- **Čl. 87 as a closed list, 'raspisuje' as the act of one body, the four years of čl. 72 as those of the deputies elected** are inferences: say so, and prove the other reading as a control.

## The quorum of the Constitutional Court of BiH

Decided in MH-2528 on čl. VI st. 2 tač. a of the Constitution ('Većina svih članova suda sačinjava kvorum'):

- **It binds a chamber** that meets in a session of the Court and decides in its name (BIH-3548, certified): the sentence has no limit to the full Court. An inference: prove the other reading as a control.
- **Whether it binds an act made because no session can be held** (the president's interim measure, BIH-3549) is left open: a quorum can be read as a condition of meeting only. The finding stays a candidate.

## Cantonal constitutions against the election law

Decided in MH-2426 and MH-2504 (BIH-3507, proved once; 3470, 3471, certified in MH-2570) and, for the terms, in MH-2480 and MH-2504 (BIH-3769, 3770, certified in MH-2565; 3472, 3473, certified in MH-2570):

- **A bar on candidates that the election law does not have**: čl. 1.4 st. 1 gives the right to be elected 'u skladu s odredbama ovog zakona', so with that law's own limits only. An inference: prove as a control that nothing collides if cantons
  might add bars. For appointed offices it grants nothing.
- **Read čl. 1.6 to 1.7b together**: čl. 1.7b bars for ever whoever was convicted of war crimes, so only a person indicted who obeys the court, or convicted of something else, is a witness.
- **A term extended in war or an emergency**: the four-year rules of the federal Constitution (čl. V.5 st. 2, VI.3 st. 2) and of the election law have no such exception, and čl. 14.2 has its own answer for an election that cannot be held. An
  inference: prove as a control that nothing collides if those rules only secure the seat for four years. A paragraph beside the extension with the same four years is the rule it excepts, no conflict.

## Seats and offices kept for the constituent peoples

A constitution gives an office only to members of certain peoples, or of a people in one entity. Decided in MH-2474 and MH-2557 (BIH-3742 to 3744, certified; the RS twin is BIH-3771):

- **Against Protocol 12 čl. 1**, not only against čl. II st. 4 of the same Constitution: the Protocol is another act of another rank and applies directly (Ustav BiH čl. II st. 2), so the question whether the seat rule is the special rule of its act does not
  reach it. Prove the pair within the Constitution on both readings.
- **Which prevails is disputed** (čl. II st. 2 against the Constitutional Court's U 5/04, reported in U 14/12 § 47). It names the norm to apply and settles nothing: set no `outranks` over the Constitution of BiH.
- **'Diskriminacija' is an `OpenTerm`** that courts have decided: Presidency and House of Peoples of BiH, Sejdić and Finci (27996/06), Zornić (3681/06), Pilav (41939/07, a people in the other entity, Presidency only); presidents and vice-presidents of both
  entities, Constitutional Court U 14/12 (26. 3. 2015; ustavnisud.ba, `uploads/odluke/_bs/U-14-12-734865.pdf`). Read them for the office at hand, and keep the hypothesis.
- **'Pravo utvrđeno zakonom'** is not only the right as the election law bounds it: the right to be elected (Izborni zakon čl. 1.4) is one although the same law keeps the person out (Sejdić and Finci, § 54). Prove the other reading as a control.

## A law that refers a matter to another law

One article of a law says that a matter is laid down by another law ('Odredbama Zakona o … propisani su …'), and another of its articles has a rule that meets that law. Decided in MH-2439 on the law on courts of Brčko, čl. 38 st. 1 (BIH-3605, 3607, rejected; BIH-3606, certified):

- **Look for such an article before certifying**, and read the law's own rule with it: write the reference as an `Exception` where the rule keeps a field of its own beside it. It is no clause 'osim ako', so an
  inference: say so and prove the conflict without the reference as a control.
- **Not where the reference would empty the rule**: then the law says two things, and the conflict stays, with the other reading as a control.

## Cantonal laws beside a federal law

Decided in MH-2460 on the labour laws of two cantons:

- **'Na osnovu njega donesenih propisa' in a federal law** does not take in a cantonal law where the federal law calls that 'propis kantona' (BIH-3725, 3726, rejected). An inference: prove the other reading as a control.
- **'Do donošenja propisa' of a canton** fills a gap: it does not reach a matter an older cantonal law still regulates (BIH-3720, rejected). An inference too: the same control.

## A canton's list that calls itself identical to a federal one

Decided in MH-2571 on the vital national interests (BIH-3465, proved twice, left a candidate; BIH-3466, certified):

- **'Identična je listi sadržanoj u … Ustava Federacije i definisana je na sljedeći način'**: after the federal list was amended, the words can mean the federal list of today or the list written out. The text does not decide, and the conflict rests on it:
  prove both, and leave the finding a `candidate`. A canton's list that names no other list is its own, and the pair can be certified.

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

## The priority clause of the indirect tax procedure law

State Zakon o postupku indirektnog oporezivanja (89/05, 100/13) čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona.' Decided in MH-2216 (BIH-0501, rejected):

- **An earlier state law gives way, also one special for its tax** (the VAT law's text of 9/05), as an earlier law does to čl. 113 (`conflicts--fines-and-penalties.md`). That is an inference: say so and prove the other reading as a control. Date the
  tax law's provision: one that a law after 89/05 wrote is the later one, a candidate as in BIH-1600.
- **First read what the procedure law leaves to the tax laws**: čl. 14 st. 1 and 2 leave them the refund and its time limit, not the interest of st. 3 and 4; čl. 136 the appeal.
- **A rulebook against a tax law so displaced**: write the clause as an `Exception` of the tax law's norm. If the rulebook says what the procedure law says, nothing collides. Always read this law before certifying a rulebook on refunds, interest or control against a tax law.

## The priority clause of the state discrimination law

State Zakon o zabrani diskriminacije (59/09, 66/16) čl. 24 st. 1: 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj zakon.' Used in MH-2190:

- **It reaches only proceedings under that law**: the lawsuit of čl. 12 and, on the law's own usage (čl. 7 st. 2 tač. j, čl. 15 st. 1 with st. 8), misdemeanour proceedings for its čl. 19 to 21. The second is an inference: say so.
  It does not reach what an employer or a superior decides before any proceeding: leave the clause out of `overrides` there.
- **Dates**: čl. 19 to 23 and 24 st. 1 to 3 are from 59/09 (in force 5. 8. 2009). An older state law whose conditions cross with it gives way by *posterior* alone (BIH-3166, 3171, rejected).
- **A later state law** in such proceedings: the clause and the later date point opposite ways, as in BIH-1600.
- **The gender equality law** (32/10; MH-2482): its fines (čl. 30) are of 16/03 and give way to čl. 19 (BIH-3821, rejected); its čl. 20 and 29 are of 102/09, so later. 'Jedan od spolova … 40%' (čl. 20 st. 2) means the less represented
  sex, an inference (BIH-3811, rejected). For election commissions and polling boards of three read Izborni zakon čl. 2.14 and 2.19 (BIH-3812, rejected).

## Special bases, floors and exemptions in the RS law on contributions

RS Zakon o doprinosima. Decided in MH-2441 (BIH-3591, 3594 to 3596, rejected). All are inferences from the act's structure: say so, and prove the other reading as a control.

- **A floor under a base another article gives** ('ne može biti niža od', čl. 10a) goes where that base goes: a special base that displaces the general one displaces its floor. Look for a list of all bases (čl. 24) that leaves the floor out.
- **'Ne plaćaju se' under a heading on exemption** (čl. 21) is an exception of every duty to pay, not a permission beside it, above all where the general rule already leaves the exempt case out.
- **One item names a class, a later item of the same list groups inside it** (čl. 11 tač. 1 and 3): the later item is the special rule for all its groups.
- **'Uvećava se' without a figure** (pension law čl. 155) adds to the rate another law sets; see whether the act speaks of a second payment 'pored' the first.

## The principles clause of the administrative procedure laws

'Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije …, s tim da ne mogu biti suprotna načelima ovog zakona' (čl. 2 of the FBiH and Brčko laws; the state law has 'protivna'). Decided in MH-2431 for Brčko
(BIH-3523, rejected):

- **It does not bind a later law of the same rank**: it tells whoever makes a special law how to make it. A later special law that excludes the appeal prevails. An inference: say so, and prove the other reading as a control.
- **An earlier special law**: *specialis* and *posterior* point opposite ways whatever čl. 2 does (BIH-1695, certified).
- **Which bodies a law on administrative disputes covers** ('Pod organom … podrazumijevaju se'): before reading the list as closed, look for bodies the same law treats as covered though the list leaves them out (FBiH čl. 11: BIH-1854;
  Brčko čl. 7 and 19, the Appeals Commission: BIH-3522). Then it is read by function: whoever rules in an administrative matter in the exercise of public powers.

## The state criminal code's limits on what follows from a conviction

State Krivični zakon (in force 1 March 2003) čl. 113 to 117: consequences only by law, none after a fine or a suspended sentence, a ban on acquiring rights for ten years at most. Decided in MH-2538:

- **A bylaw with such a bar** collides, whatever its date (BIH-3586, certified). A bar written as a condition of the right is still one where the text calls it a right: an inference, so prove the other reading as a control.
- **An older state law with such a bar** (BIH-3584, 3585, candidates): the result turns on what is compared. The bar is narrower only if convictions under the laws of BiH alone are taken; as written it also covers the entity codes, which čl. 13 st. 1 leaves
  out, and the conditions cross, so the later code prevails. Čl. 113 st. 2 has the kind of sentence as a condition: keep it in `scope`. Prove both, and leave the finding a `candidate`, also after a cross-check.
- **The person's record**: a conviction may be erased before the ten years end (čl. 121). Take one that is not: over five years of prison is erased after fifteen.

## The RS criminal code's limits on what follows from a conviction

RS Krivični zakonik (in force 18 July 2017) čl. 86 to 89: as in the state code, but a ban on acquiring rights lasts five years at most. Decided in MH-2555:

- **An older RS law with such a bar** (BIH-3495 to 3498, candidates): the question of BIH-3584. The bar is narrower only if convictions under other codes are left out, which čl. 16 leaves outside the general part; as written it covers them, the conditions
  cross and the later code prevails. A chapter title of the RS code in the bar ('protiv privrede i platnog prometa') is a sign for the first comparison, no clause.
- **A bylaw with such a bar** collides (BIH-3499, certified), unless a law lays the same bar down. Read that law's list with its earlier text: in the school law čl. 102 st. 4 'za krivična djela …' belongs to the convictions too (41/18, before 55/23).
- **The witness**: čl. 9 st. 4 applies the law in force at the time of the offence to its consequences too, so take an offence after 18 July 2017 and a sentence that can have been served since.

## The Constitution of Republika Srpska against a law of the entity

Decided in MH-2479 on criminal procedure and strikes (BIH-3756 to 3759, certified in MH-2562; BIH-3760 to 3763, certified in MH-2563; BIH-3777, rejected):

- **Rank does not settle** (čl. 108 st. 1), so the pair turns on what the Constitution's words cover. An exception for urgency it writes in one article (čl. 15 st. 4, 24 st. 3) is not read into another (čl. 22).
- **Čl. 49 st. 5 and 6** (one sentence in the source) has čl. 13, 22 to 26, 28 and 30 exercised in line with čl. 8 to 11 of the Convention. It does not take away what the Constitution gives beyond them (Convention čl. 53; čl. 49 st. 3). An inference: say so and prove the other reading as a control.
- **A right 'pod uslovima utvrđenim zakonom'** (strike, čl. 42): a rule on how it is used, whose breach costs only the protection of that right, is such a condition and no limit on another freedom (assembly, čl. 30). An inference too. Look first for a fine: a rule with a fine forbids the act itself.
- **Before testing a law against čl. 30**, read the law on public assembly (118/08): it is later than the strike law, and covers every organised gathering in a suitable place.

## A collective agreement against a law

An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law (`rank` `bylaw`).
Decided in MH-1070 on the Kanton Sarajevo police agreement (BIH-1543 to 1546):

- **Its own clause for the most favourable right** does not settle a clash with a law: the clause stands in the lower act. Čl. 19 of the Zakon o radu
  lets an agreement give more than **that** law only; another law needs its own clause (as the USK police law has, BIH-0392).
- **A clause of the law** that agreements apply 'ukoliko nije drugačije određeno ovim zakonom' names the norm to apply. For an agreement made for the
  very persons that law governs it is read like čl. 113 (`conflicts--fines-and-penalties.md`): the lower rule stays a finding. Prove the other reading (an exception) as a control.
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
- **A request for one's own data under an access law is also a request under čl. 17** (MH-2488, MH-2569, BIH-3822, 3823, certified): čl. 53 st. 2 applies the state law there and čl. 17 asks for no citation. An inference: prove the other
  reading as a control. The first copy is of the data, not of the paper: count the pages the data take. Whether a charge is a restriction čl. 25 st. 1 admits is an `OpenTerm`.
- **An association as representative (čl. 111) against the closed lists of the civil procedure laws** (MH-109, BIH-3931, 3932, rejected): those laws apply 'ako posebnim zakonom nije drugačije' provided (FBiH and Brčko čl. 1), so their list
  gives way (`yields`). That čl. 1 takes in a special state law is an inference: prove the conflict without the clause as a control. Read čl. 1 before filing another special rule against a procedure law.
- **A clause of the other law that it is applied 'shodno propisima o zaštiti ličnih podataka'** (Brčko access law čl. 6 st. 4) makes a mere power of that law give way (`yields`; BIH-3824, rejected), with the reading without it as a control.

## Profit tax: income with its own treatment, and two statuses of one company

Decided in MH-2583:

- **A base that takes all revenue 'osim prihoda koji u skladu sa ovim zakonom imaju drugačiji tretman'** (RS Zakon o porezu na dobit čl. 6) leaves out income another article taxes finally (čl. 47 st. 2): write it as an `Exception` of the duty to
  include (BIH-3841, rejected). An inference: prove the conflict without it as a control.
- **'Obveznik je i …'** adds a liability; it is no permission to leave out what another paragraph taxes. A company that is resident and non-resident by the act's words can honour both (BIH-3843, rejected). Prove the reading as a limit as a control.

## Expert costs in the criminal procedure laws

'Troškove vještaka … snosi onaj koji ga je angažovao' against the budget on acquittal (MH-2589, MH-2591, BIH-3857 to 3860, proved twice): prove as controls that nothing collides if the words only say who pays first, and that
they prevail if the two articles on costs are one rule for every outcome. No clause decides either: the finding stays a `candidate`.
