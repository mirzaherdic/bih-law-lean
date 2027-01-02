# Method: what counts as a conflict

Part of the method (`docs/method.md`). Read for every issue that searches, certifies or cross-checks findings.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`docs/method/conflicts--fines-and-penalties.md`: fines, misdemeanour laws and penalties: čl. 113 of the FBiH misdemeanour law, the limits of the state one, the milder later law, two fine ranges for one act; `docs/method/conflicts--penalty-bands.md`: two penalty bands for one act.
`docs/method/conflicts--companies-and-registration.md`: company laws and the registration of businesses.
`docs/method/conflicts--enforcement.md`: enforcement procedure laws.
`docs/method/conflicts--constitutions-and-elections.md`: constitutions (state, entity, cantonal) and the election law: duties and limits they set, the quorum of the Constitutional Court, seats kept for the constituent peoples, vital national interests.
`docs/method/conflicts--data-protection.md`: the state data protection law of 2025 against older acts, and against the property laws.
`docs/method/conflicts--two-decisions.md`: two laws that each ask for the decision, consent or form of another body.
`docs/method/conflicts--pay-and-collective-agreements.md`: collective agreements against laws and decrees, and the state pay law's clause on earlier pay laws.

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
- **A later rule on all things of a list that names this one in an item of its own** (who adopts the rulebook on the misdemeanour record, state law on the Agency čl. 20, 23 against Zakon o prekršajima čl. 37 st. 6; MH-2764, BIH-3035, proved twice): the
  same question. Against the whole list the earlier rule is special and the conflict genuine; against the item alone the scopes are equal and the later law prevails. Prove both; without words that decide, the finding stays a `candidate`.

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
So too an article that ends a right at the age limits of another and leaves out its exception for the incapable (FBiH veterans' law čl. 20, 37; MH-3076, BIH-2694, rejected): below the limits that exception adds nothing, so those are no other cases of it.

**Not where the permission keeps other cases** (pistols may not be lent, sports weapons may, and these include pistols; MH-2038, BIH-2890, proved once): the conditions cross. Prove as controls the permission for the shared case alone, and the ban as its limit.
No words decide; the finding stays a `candidate`, also after a cross-check.

**One thing in two classes, one banned 'osim ako ovim zakonom nije drugačije propisano'** (a weapon in categories A and B; MH-1987, BIH-2783, proved once): whether the rule on the other class is such a provision decides the pair. Look for provisions that
allow the banned class by name. An inference: prove the pair settled by the proviso as a control.

**A duty to hand a thing to an authority and a duty to apply for its registration** (weapons law of Kanton Sarajevo čl. 85, 86; MH-2046, BIH-2925, rejected) can both be kept unless 'predati' means giving it up for good. See how the act uses the word:
where it means that, it may add 'na uništenje', 'bez prava na naknadu'. An inference: prove the giving up as a control.

**A number in a definition of a document against another in the article that issues it** (the same law, čl. 5, 33; BIH-2932, proved once): first show that both mean one document, then prove as controls that nothing collides if the definition only
describes, and that the article prevails if the definition limits every issue.

## A fixed ban against a treaty freedom with limits

A law forbids something to a class of persons, or orders an authority to refuse it, with no exception and no weighing; a treaty gives everyone the freedom and allows only limits 'potrebna' or 'neophodan u demokratskom društvu'.
Decided in MH-2367 (BIH-3337), MH-2375 (BIH-3371 to 3373) and MH-2377 (BIH-3331, 3377, 3378, 3380); the same answer for the other findings of MH-2085:

- **Necessity stays an `OpenTerm`**, written as an `Exception` of the freedom. That the ban is fixed proves nothing by itself: a legislator may draw a clear line. The theorem takes `¬ necessary.Holds witness` as a hypothesis, and
  `no_collision_if_necessary` is the control. Choose a witness that touches none of the listed aims, or in whose case the ban does not serve them.
- **A fixed line is no answer in the other direction either**: the European Court accepts general measures (Guide on Article 11, § 79) and found rules on the time of notice without exceptions too rigid (§ 111). Prove as a second
  control that nothing collides if a clear line were enough by itself, and say in `explanation` where the witness is weak (BIH-3378: the organiser could have been in time).
- **Only an order collides.** A power ('može', 'ovlašteni su') leaves room for the test. A sentence of the law that its limits are those 'nužna u demokratskom društvu' gives the authority no test: an inference, so prove the other reading as a control.
- **Look for the Court's judgments on that kind of ban**, and cite only those read. They support the hypothesis and do not replace it (automatic exit bans for debts: Riener v. Bulgaria, 46343/99, §§ 127, 128).
- **'Diskriminacija' is an `OpenTerm` too**: the texts do not say when a difference has a sufficient reason. Where the claim is unequal treatment, make that the main theorem (`lean.theorem`), with
  necessity beside it: a cross-check works from the claim, and only what both modules prove is certified (MH-2729, BIH-3798).
- **Which treaty.** The Convention and its protocols stand above the laws (Ustav BiH čl. II st. 2): `outranks`. The Covenant does so only over the Federation's laws (Ustav FBiH
  čl. VII.3, BIH-3374 to 3376); a later state law whose ban is narrower is settled against it. Ustav BiH čl. II st. 4 secures the rights
  of the agreements of Aneks I to all persons without discrimination; a finding on the Covenant against a state law needs that norm and its open term (`BihLaw/Findings/Bih3371.lean`, not to be opened in its cross-check).
- **A duty of an authority to refuse** is met by the authority's duty under the treaty (Ustav BiH čl. II st. 6): a `duty_conflict`. A ban on the person's own act is a `permission_conflict`.

## A law that refers a matter to another law

One article of a law says that a matter is laid down by another law ('Odredbama Zakona o … propisani su …'), and another of its articles has a rule that meets that law. Decided in MH-2439 on the law on courts of Brčko, čl. 38 st. 1 (BIH-3605, 3607, rejected; BIH-3606, certified):

- **Look for such an article before certifying**, and read the law's own rule with it: write the reference as an `Exception` where the rule keeps a field of its own beside it. It is no clause 'osim ako', so an
  inference: say so and prove the conflict without the reference as a control.
- **Not where the reference would empty the rule**: then the law says two things, and the conflict stays, with the other reading as a control.
- **A clause that only asks for conformity** ('prijem, raspoređivanje i prestanak rada … vrši se u skladu sa zakonima', collective agreement 14/25 čl. 8; MH-2745, BIH-2620, proved twice): it may be such a reference or only repeat that
  the lower act must keep to the laws, and no clause decides. Prove both; the finding stays a `candidate`.

- **A law that leaves 'druge kriterije' of a right to the Government** (Kanton Sarajevo social protection law čl. 164; BIH-2106, 2123, 2124, proved twice): whether these include grounds that leave out someone the law names decides the result.
  Prove both; without words that decide, the finding stays a `candidate`. So too where a framework law has a cost borne 'u skladu s odgovarajućim zakonima' of the cantons (state preschool law čl. 44; BIH-2136).

## 'Dozvoljen je samo' in a law on an activity against a ban in a weapons law

FBiH Zakon o lovstvu čl. 54 against a canton's list of prohibited weapons. Decided in MH-2044 (BIH-2919, rejected):

- **A rule on the means of an activity ('odstrjel … dozvoljen je samo lovačkom puškom') is a limit, no right to hold the thing**, where the act punishes the use of other means, does not regulate holding the thing and speaks of the permit for it as given elsewhere.
  Both laws then limit the person side by side. An inference: prove the rule as a free permission as a control.
- **Show that some conduct within the activity keeps both**, not only that the person can stay away; if none does, say so and look again.

## Cantonal laws beside a federal law

Decided in MH-2460 on the labour laws of two cantons:

- **'Na osnovu njega donesenih propisa' in a federal law** does not take in a cantonal law where the federal law calls that 'propis kantona' (BIH-3725, 3726, rejected). An inference: prove the other reading as a control.
- **'Do donošenja propisa' of a canton** fills a gap: it does not reach a matter an older cantonal law still regulates (BIH-3720, rejected). An inference too: the same control.

- **A cantonal law on the execution of the budget against the FBiH Zakon o radu** (MH-2704, BIH-2495, proved twice, left a `candidate`): čl. 1 gives way to a 'drugi zakon'. BIH-1320 keeps a cantonal *general labour law* out of it, not
  a cantonal special law. Whether a budget law that withholds the calculation of a salary 'drugačije određuje' its payment is open: prove the pair as settled if it does, as a control.

- **A cantonal law that gives a right 'u skladu sa Zakonom o …' of the Federation, beside its own general bars** (Kanton Sarajevo social protection law čl. 6, 7, 45; MH-3070, BIH-2622, 2623, proved once): the words may bring in the federal
  conditions or not, and no clause decides. Prove both; the finding stays a `candidate`. Look for the canton's own bylaw first: where it applies the federal rule (the base of payments, BIH-2624, rejected), that supports the reference.

### A cantonal law that bars criminal proceedings

Decided in MH-1985 on weapons handed in voluntarily (BIH-2776, 2777, 2778, proved once):

- **'Osim ako zakonom nije drugačije propisano' (FBiH ZKP čl. 18) does not take in a cantonal law for an offence of the Krivični zakon**: KZ čl. 122 st. 2 leaves freeing from prosecution for those to the Parliament of the Federation, and gives
  a canton only the offences of its own laws. So first ask whose offence it is: for the canton's own, nothing collides. An inference (a standing rule may be no 'amnestija'): prove the pair as settled if any law counts, as a control.
- **ZKP čl. 228 st. 1 does not meet a bar on proceedings**: a report starts none. It meets only a rule that tells the police not to act on the offence.

### Another appeal period in a cantonal law

FBiH Zakon o upravnom postupku čl. 227 st. 1: 15 days 'ako zakonom nije drugačije određeno'. Looked at in MH-2662 (BIH-0381, 0382, 0383, 0396, 0606, all left open):

- **Whether a cantonal law is such a 'zakon' is open**, and it is the whole question of these pairs. Čl. 2 and 3 said 'zakonom' in 2/98; 48/99 made it 'federalnim zakonom' there and left čl. 227 and 222 st. 2 alone. That speaks for both readings.
- **Leave such a pair a `candidate` without `lean`** until a judgment or a lawyer's reading decides it. If yes, reject by the express clause; if no, the conflict is genuine. It is no `OpenTerm`.
- **It does not reach** the day the period starts (čl. 227 st. 2: BIH-0934) or a conclusion (čl. 220 st. 2: BIH-0933), which have no such reservation, nor a 'prigovor' (BIH-1190).

## 'Smatra se' with and without a proviso on proof

One law deems a fact ('smatra se da je …') 'ako … drugačije ne dokaže', the other deems the same fact without the proviso. Decided in MH-1627 (BIH-1324, rejected):

- **The missing proviso alone is no conflict.** Facts a law presumes may be disproved 'ako zakonom nije što drugo određeno' (FBiH Zakon o parničnom postupku čl. 125 st. 3; Zakon o upravnom postupku
  čl. 158 st. 3): write that rule as an `Exception` of the norm without the proviso. This is an inference: say so, and keep the fixed consequence as the reading not taken.
- **It does not reach** a law that excludes the proof ('ne može se dokazivati suprotno', FBiH Zakon o bankama čl. 210 st. 3), or a 'smatra se' that classes or defines something (night work, a type of contract).
- In another legal order read that order's own procedure law first.

## 'Drugi' as the last kind in an act's list; a body that confirms what another law does

Decided in MH-2379 and MH-2660. Both are inferences: say so, and prove the other reading as a control.

- **'Mirna okupljanja …, javne priredbe i drugi javni skupovi'** (RS law on public assembly čl. 1, 30; BIH-3803, and BIH-3323 for Tuzlanski kanton, rejected): the last kind leaves out the kinds named before it, where each has its own chapter and duty.
- **Two bodies that each lay down rules on one matter of an act** (state animal welfare law čl. 18 st. 5, 25 st. 4 against čl. 40; MH-2011, BIH-2846, 2847, rejected): first ask whether the act names two subjects; if it is one, the rule on a part prevails
  over the rule on the whole (also BIH-0795). It does not reach two provisions that name the same rule in the same words (BIH-0267).
- **'Potvrđuje da je državljanstvo upisano'** (Brčko law on entity citizenship čl. 5 st. 4; BIH-3810, rejected) confirms an entry the entity's law makes and orders none, where the next paragraph says what is done when nothing was entered.

## An annex with its own rule on whom it covers

FBiH rulebook 63/21 čl. 41 st. 2 against čl. 1 of its Lista invaliditeta (MH-3072, BIH-2640, rejected): where the act calls the annex its 'sastavni dio', applying the act applies the annex's own rule on older cases too. Write it as an `Exception`. An inference: prove
the two side by side as a control.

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

## The FBiH criminal code's limits on what follows from a conviction

FBiH Krivični zakon (in force 1 August 2003) čl. 117 to 121: as in the state code, ten years at most. An older federal law with such a bar (BIH-2217, candidate, proved twice in MH-1942) raises the question of BIH-3584 and is treated
alike; a bylaw (BIH-2218) and a cantonal law (another legal order: BIH-2184, 2196, 2210) do not raise it.

The Brčko code (in force 1 July 2003) čl. 117 to 121: the same rules, ten years at most. An older Brčko law with such a bar (BIH-4119, BIH-4120) is treated alike. Date the bar in the original act: consolidated texts do not show which amendment wrote it.

## Profit tax: income with its own treatment, and two statuses of one company

Decided in MH-2583:

- **A base that takes all revenue 'osim prihoda koji u skladu sa ovim zakonom imaju drugačiji tretman'** (RS Zakon o porezu na dobit čl. 6) leaves out income another article taxes finally (čl. 47 st. 2): write it as an `Exception` of the duty to
  include (BIH-3841, rejected). An inference: prove the conflict without it as a control.
- **'Obveznik je i …'** adds a liability; it is no permission to leave out what another paragraph taxes. A company that is resident and non-resident by the act's words can honour both (BIH-3843, rejected). Prove the reading as a limit as a control.
- **'Ulaze u prihode koji se oporezuju u skladu sa ovim zakonom'** (čl. 22 st. 4) against income čl. 7 leaves out (MH-2585, BIH-3840, proved twice): the last words may bring in čl. 7, and no clause decides. Prove both; the finding stays a `candidate`.

## Expert costs in the criminal procedure laws

'Troškove vještaka … snosi onaj koji ga je angažovao' against the budget on acquittal (MH-2589, MH-2591, BIH-3857 to 3860, proved twice): prove as controls that nothing collides if the words only say who pays first, and that
they prevail if the two articles on costs are one rule for every outcome. No clause decides either: the finding stays a `candidate`.

## Handing in and receipt; one judgment with several parts

Decided in MH-2640 on the RS Zakon o parničnom postupku:

- **'Predaja' is not 'prijem'** (čl. 325 st. 3, 337v st. 2; BIH-3947, rejected): a rule on the day a court receives a document does not decide whether a time limit is kept where the law ties that to the handing in. See first what the law counts from
  receipt. An inference: prove receipt as handing in as a control.
- **A bar on a remedy against a judgment 'kojom je brak … razveden'** (čl. 433m; BIH-3950, rejected) reaches the part on the marriage where the family law cuts the judgment into parts. An inference: prove the whole judgment as a control.

## Nothing paid to the accused, half paid to the family

'Osobi … ne isplaćuju se novčana primanja' while proceedings for a war crime last, against half of the benefits paid to the family during custody (FBiH law on civilian victims of war čl. 13 st. 4, 14 st. 2; MH-3068, BIH-2596, rejected): two recipients, so one
payment honours both. An inference: prove the full stop, whoever receives, as a control. The same pair stands in BIH-2584, 4360 and 4465: read there whether the words name the recipient.

## Two waiting times, a residual word, and an implied limit

Decided in MH-2634 on the RS law on the execution of sanctions (BIH-3937 to 3939, rejected). All are inferences: say so, and prove the other reading as a control.

- **Two bans 'ne može … prije isteka' with different times** are two floors: waiting the longer time keeps both. They collide only with a rule that allows the act earlier ('može se … nakon'), not with one implied from the shorter ban.
- **'Drugim', 'ostalim' before a class** leaves out whoever the paragraphs before it name, also at a shared end of two bands.
- **A limit read a contrario** ('duže od 24 sata smatra se') against a wider rule of the same act without the limit: compare the scopes before proving. The implied rule is usually the narrower one, so the pair is settled.

## Founding a new register from old books

Decided in MH-2777 on the Brčko land register law (BIH-3960 to 3962, rejected). All are inferences: say so, and prove the other reading as a control.

- **A transitional article that carries old entries over** (čl. 266, 267) reaches what the founding procedure has established (čl. 243), not what another article has already left out (čl. 237 st. 2).
- **Count the books each law names**: a law on entries 'u zemljišnim knjigama' does not reach the book of deposited contracts, so the older rule on both books is not the narrower one.
- **A day a ruling must name although it runs from delivery** can be written on the copy at delivery, where the law has the court write on that copy later. No `impossible_duty`.

## The state law on conflict of interest

Zakon o sprečavanju sukoba interesa (18/24), within itself and beside the Council law (Zakon o VSTV-u). Decided in MH-2178 (BIH-3156 to 3160, rejected). All are inferences: say so, and prove the other reading as a control.

- **Does it cover judges, prosecutors and members of the Council?** On the words yes (čl. 4 tač. a, m), for the state level only; čl. 35 st. 8 with čl. 4 tač. k ('organ vlasti': legislative and executive) is a sign against. Look first whether the result depends on it.
- **A freedom the act gives from its own duty or ban** ('ne treba ga prijaviti', 'Izuzetno od stava (1)') is no right against another law's duty; čl. 5 st. 3 has the office-holder keep the other laws. Read as such a right, the conditions cross with the Council law's rule and the later law prevails.
- **Dates**: 18/24 is in force since 23. 3. 2024 and the Council law's čl. 82 to 86k (63/23) since 23. 9. 2023, but čl. 86 to 86e apply only from 28. 2. 2025.
- **'U vezi s' and 'radi' obavljanja funkcije**: two conditions; the ban on the gift 'radi' is the special one, also for small gifts.

## The state animal welfare law and hunting

State Zakon o zaštiti i dobrobiti životinja (25/09) against the FBiH Zakon o lovstvu. Decided in MH-2014 (BIH-2860, 2862, rejected). Both are inferences: say so, and prove the other reading as a control.

- **A hunt according to the hunting law** is an exception from the general bans of čl. 4: čl. 13 tač. a names that law for killing game, čl. 22 leaves the manner of hunting to special rules. Not from a ban that says 'u lovu' (tač. j).
- **'Ukloniti' a dog or cat** names a result, not killing: it is met through the hygiene service.
