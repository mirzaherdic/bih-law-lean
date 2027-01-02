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
`docs/method/conflicts--convictions.md`: what a criminal code lets follow from a conviction (state, RS, FBiH): bars on rights and posts.
`docs/method/conflicts--lists-of-documents.md`: a bylaw's list of papers for a request against its law or the procedure law.
`docs/method/conflicts--taxes-and-contributions.md`: taxes and contributions: the priority clause of the indirect tax procedure law, the RS laws on contributions and on profit tax.
`docs/method/conflicts--cantonal-laws.md`: cantonal laws beside a federal law: rights, conditions and bases, bars on criminal proceedings, appeal periods, free legal aid.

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
- **Applied to noise** (FBiH Zakon o zaštiti od buke čl. 17 st. 2; MH-1974): events 'i kada postoji mogućnost prekoračenja dozvoljenog nivoa buke' name what čl. 19 bans, so nothing collides (BIH-2738, rejected). They do not name the night's rest of
  čl. 20 st. 1: prove as controls the decision bound by it and the night events alone; the finding stays a `candidate`, also after a cross-check (BIH-2739, proved once).
- **'Može oduzeti' beside 'oduzet će se'** in one act (air law čl. 55, 57; MH-1974, BIH-2737, rejected; BIH-3421): the power gives no leave to refrain. An inference: prove the choice as a control.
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
So too an item of a list of competences whose other cases an earlier item of the same list already covers (FBiH water law čl. 139 st. 1 tač. 7, 9; MH-1976, BIH-2746, rejected): compare only what the item adds.

**Not where the permission keeps other cases** (pistols may not be lent, sports weapons may, and these include pistols; MH-2038, BIH-2890, proved once): the conditions cross. Prove as controls the permission for the shared case alone, and the ban as its limit.
No words decide; the finding stays a `candidate`, also after a cross-check.
So too emergency slaughter outside a slaughterhouse against sick hoofed animals 'samo u klaonici' (FBiH veterinary law čl. 75 st. 2, 3; MH-1991, BIH-2774, proved once): an exception that names only st. 1 does not say whether it reaches st. 3.
So too a definition with several grounds against 'samo' on one of them (FBiH veterans' law čl. 3 st. 1, 9 st. 3, illness and wound; MH-3950, BIH-2691, proved twice): prove the one ground alone, the 'samo' confined to its own ground, and the 'samo' as a limit.

**One thing in two classes, one banned 'osim ako ovim zakonom nije drugačije propisano'** (a weapon in categories A and B; MH-1987, MH-3978, BIH-2783, proved once, BIH-2956, proved twice): whether the rule on the other class is such a provision decides the pair. Look for provisions that
allow the banned class by name. An inference: prove the pair settled by the proviso as a control. Without words that decide, the finding stays a `candidate`, also after a cross-check.
**Without such a proviso** (a weapon in categories B and C, Srednjobosanski kanton čl. 7; MH-3978, BIH-2949, certified): the rules on the two whole categories cross. See what the wider item would keep if the narrower description took its weapons out: almost
nothing there, and the act writes 'osim onog navedenog' where one category gives way.

**'Ili' and 'i' in the limits of two classes** (air weapons by energy, speed and calibre, Zeničko-dobojski kanton; MH-1988, BIH-2787, proved once): one grouping makes the classes overlap, the other leaves things in no class. Prove both; the finding stays a `candidate`.
**'U svim slučajevima predviđenim ovim zakonom' in a general time limit** (the same law čl. 39 st. 9 against čl. 19 st. 4; BIH-2789, rejected) names the field of the rule and does not set it above a special one. An inference: prove the clause as a control.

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

## A file open 'isključivo' to one body against everyone's right to see their own

Brčko law on persons with mental disorders čl. 14 st. 1 against the later health care law čl. 41 st. 1 (MH-3550, MH-3971, BIH-4080, proved twice): compared by the file, the ban is special and earlier and the conflict genuine; compared whole, with everyone the ban
shuts out, the conditions cross and the later right prevails; if the ban is only about other persons, nothing collides. Prove all three; without words that decide, the finding stays a `candidate`.

## A law that refers a matter to another law

One article of a law says that a matter is laid down by another law ('Odredbama Zakona o … propisani su …'), and another of its articles has a rule that meets that law. Decided in MH-2439 on the law on courts of Brčko, čl. 38 st. 1 (BIH-3605, 3607, rejected; BIH-3606, certified):

- **Look for such an article before certifying**, and read the law's own rule with it: write the reference as an `Exception` where the rule keeps a field of its own beside it. It is no clause 'osim ako', so an
  inference: say so and prove the conflict without the reference as a control.
- **Not where the reference would empty the rule**: then the law says two things, and the conflict stays, with the other reading as a control.
- **A clause that only asks for conformity** ('prijem, raspoređivanje i prestanak rada … vrši se u skladu sa zakonima', collective agreement 14/25 čl. 8; MH-2745, BIH-2620, proved twice): it may be such a reference or only repeat that
  the lower act must keep to the laws, and no clause decides. Prove both; the finding stays a `candidate`.

- **A law that leaves 'druge kriterije' of a right to the Government** (Kanton Sarajevo social protection law čl. 164; BIH-2106, 2123, 2124, proved twice): whether these include grounds that leave out someone the law names decides the result.
  Prove both; without words that decide, the finding stays a `candidate`. So too where a framework law has a cost borne 'u skladu s odgovarajućim zakonima' of the cantons (state preschool law čl. 44; BIH-2136).

- **Special laws 'koji nisu u suprotnosti sa ovim zakonom nastavljaju se primjenjivati'** (FBiH Zakon o zaštiti okoliša 15/21 čl. 147; MH-1976, BIH-2745, rejected): an earlier special law on environmental matters, the water law among them (čl. 14 st. 5),
  gives way where it is contrary, as under the state pay law's čl. 58. Write it as an `Exception`. An inference: prove the pair without it as a control. It does not reach a later law.

## 'Dozvoljen je samo' in a law on an activity against a ban in a weapons law

FBiH Zakon o lovstvu čl. 54 against a canton's list of prohibited weapons. Decided in MH-2044 (BIH-2919, rejected):

- **A rule on the means of an activity ('odstrjel … dozvoljen je samo lovačkom puškom') is a limit, no right to hold the thing**, where the act punishes the use of other means, does not regulate holding the thing and speaks of the permit for it as given elsewhere.
  Both laws then limit the person side by side. An inference: prove the rule as a free permission as a control.
- **Show that some conduct within the activity keeps both**, not only that the person can stay away; if none does, say so and look again.

## 'Do X' beside 'X i više'

- **Certify a collision at exactly X only where the act shows that its 'do' includes the end**: classes that would otherwise leave a hole (BIH-0075), a last class 'preko' or 'više od' the same number (BIH-0270, 1308, 4431), other bands of
  the act (BIH-1663). Without such a sign (travel allowance at 80 km; MH-3980, BIH-2605, proved twice) no words decide, and the finding stays a `candidate`. Prove the reading without the end as a control.

## A body engaged to do the work of a commission

- **A body engaged 'za vršenje poslova' of a commission whose composition the law fixes** (FBiH veterans' law čl. 47 st. 1, 8; MH-3941, BIH-2701, proved twice): whether the composition binds it or it replaces the commission decides the
  result. Prove both; without words that decide, the finding stays a `candidate`.

## Trainees and associates in a law on a profession

FBiH Zakon o advokaturi, within itself. Decided in MH-1978 (BIH-2751 to 2753, rejected). All are inferences: say so, and prove the other reading as a control.

- **'Baviti se' an activity reserved to a profession** is practising it as an occupation, where the act says so elsewhere ('kao zanimanjem', čl. 5); it does not reach a trainee who stands in for the lawyer.
- **'Provede brisanje' and 'donosi rješenje o brisanju'** are two steps, which two bodies can take, where the act has a separate rule on the decision. 'Shodno' takes over no rule on a matter the chapter itself regulates (also BIH-2267).
- **Two articles on when a status ends, one of them with a period of grace**: where the other would end it on the day the period begins, the period is its exception, provided the other keeps cases of its own.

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

## The priority clause of the state discrimination law

State Zakon o zabrani diskriminacije (59/09, 66/16) čl. 24 st. 1: 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj zakon.' Used in MH-2190:

- **It reaches only proceedings under that law**: the lawsuit of čl. 12 and, on the law's own usage (čl. 7 st. 2 tač. j, čl. 15 st. 1 with st. 8), misdemeanour proceedings for its čl. 19 to 21. The second is an inference: say so.
  It does not reach what an employer or a superior decides before any proceeding: leave the clause out of `overrides` there.
- **Dates**: čl. 19 to 23 and 24 st. 1 to 3 are from 59/09 (in force 5. 8. 2009). An older state law whose conditions cross with it gives way by *posterior* alone (BIH-3166, 3171, rejected).
- **A later state law** in such proceedings: the clause and the later date point opposite ways, as in BIH-1600.
- **The gender equality law** (32/10; MH-2482): its fines (čl. 30) are of 16/03 and give way to čl. 19 (BIH-3821, rejected); its čl. 20 and 29 are of 102/09, so later. 'Jedan od spolova … 40%' (čl. 20 st. 2) means the less represented
  sex, an inference (BIH-3811, rejected). For election commissions and polling boards of three read Izborni zakon čl. 2.14 and 2.19 (BIH-3812, rejected).

## The principles clause of the administrative procedure laws

'Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije …, s tim da ne mogu biti suprotna načelima ovog zakona' (čl. 2 of the FBiH and Brčko laws; the state law has 'protivna'). Decided in MH-2431 for Brčko
(BIH-3523, rejected):

- **It does not bind a later law of the same rank**: it tells whoever makes a special law how to make it. A later special law that excludes the appeal prevails. An inference: say so, and prove the other reading as a control.
- **An earlier special law**: *specialis* and *posterior* point opposite ways whatever čl. 2 does (BIH-1695, certified).
- **Which bodies a law on administrative disputes covers** ('Pod organom … podrazumijevaju se'): before reading the list as closed, look for bodies the same law treats as covered though the list leaves them out (FBiH čl. 11: BIH-1854;
  Brčko čl. 7 and 19, the Appeals Commission: BIH-3522). Then it is read by function: whoever rules in an administrative matter in the exercise of public powers.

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
payment honours both. An inference: prove the full stop, whoever receives, as a control. Decided alike for West Herzegovina Canton (MH-3789, BIH-4465). The same pair stands in
BIH-2584 and 4360: read there whether the words name the recipient.

## Two waiting times, a residual word, and an implied limit

Decided in MH-2634 on the RS law on the execution of sanctions (BIH-3937 to 3939, rejected). All are inferences: say so, and prove the other reading as a control.

- **Two bans 'ne može … prije isteka' with different times** are two floors: waiting the longer time keeps both. They collide only with a rule that allows the act earlier ('može se … nakon'), not with one implied from the shorter ban.
- **A minimum sum a body 'utvrđuje' beside a 'najniža suma' in the same law** (FBiH Zakon o advokaturi čl. 39 st. 4, 40; MH-1980, BIH-2759, rejected): again two floors for the insured, and the body keeps both by setting the law's sum.
  They collide only if 'utvrđuje' is a free choice of any sum.
- **'Drugim', 'ostalim' before a class** leaves out whoever the paragraphs before it name, also at a shared end of two bands.
- **A limit read a contrario** ('duže od 24 sata smatra se') against a wider rule of the same act without the limit: compare the scopes before proving. The implied rule is usually the narrower one, so the pair is settled.

## One act with a strict and a mild answer to one failure

FBiH environmental law (15/21; MH-1973, BIH-2731 to 2733, proved once). Each turns on what is compared, and no words decide: prove the readings; without words that decide, the finding stays a `candidate`.

- **'Odbaciti' against 'odbiti' for an application not completed in time**: where the second article adds another ground (inaccurate data), compare the grounds one by one; compared whole, the dismissal is the special rule. Unlike BIH-3904 and 3924, where one list is narrower.
- **Amend a permit, or end it, for one breach**: see whether 'prestane da ispunjava' means every breach (then the rule on the one breach is special) or a lasting one (then the conditions cross).
- **A time with an extension in one article, without it in another**: the extension compared alone crosses with the rule for some bodies; the whole rule on time is the wider one. Prove too the second article as a repetition of the basic time.

## Words that take a class out of a right

Decided in MH-3550 (BIH-4079, rejected): 'Pacijent ima pravo da odbije …, izuzev lica oboljelih od mentalnih bolesti' gives these persons no right there; it is no ban and no licence to treat them. Look for the act's general rule that still covers them (consent of every patient)
and the special law that governs them. An inference: prove the a contrario reading as a control.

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
- **Against the older state laws on animals and plants** (MH-2013): 25/09 is the later law and looks general, but compare the scopes before counting on *specialis*. A rule on all sick animals sent to slaughter crosses with the ban on carrying
  those suspected of infection, so the later ban prevails (BIH-2855, rejected). Čl. 14 st. 1 (euthanasia) can be one rule for every animal or a ban for those in no listed case; that decides *specialis*. Prove both; the finding stays a `candidate` (BIH-2856).

## A waiver of the act's own duty

'Oglašavanje … iz stava (2) ovog člana, nije potrebno' (FBiH private practice rulebook čl. 57 st. 3; MH-3121, BIH-3289, rejected): a waiver that names the paragraph it lifts is an exception of that duty alone. It does not allow
what another act (here the procurement law) forbids. An inference: prove the free permission as a control. It does not reach a provision that itself lets the other act's procedure be left out (BIH-0725).

## The ban on means of catching in the FBiH nature law

Zakon o zaštiti prirode čl. 119 st. 2 against the older hunting and fishing laws (MH-2007). 'Svih sredstava …, a posebno' can mean every means, the listed ones, or only those with the effect named: prove each. Without words that decide, an approval the older law
grants ('može odobriti', 'može se obavljati'; BIH-2836, 2837, 2842, proved once) stays a `candidate`. 'Odredbe stava 3. … ne odnose se na' only lifts the act's own ban (BIH-2838, rejected).

## When a permit ends, and one rule displaced by several

Decided in MH-1975 on the FBiH Zakon o vodama. All are inferences: say so, and prove the other reading as a control.

- **An article on when a permit ends by itself** (čl. 118) gives no right to keep it against an article on taking it away (čl. 137), where the act ends permits on further grounds the first does not name (BIH-2743, rejected). Look
  whom each article reaches before saying that a word such as 'bez opravdanih razloga' would have no effect.
- **A general rule against several special ones that together cover all its cases** (čl. 68 st. 1 against st. 2 to 5; BIH-2742, proved once): one at a time each special rule prevails, compared as one division of the task the scopes are
  equal and the conflict genuine. Prove both; without words that decide, the finding stays a `candidate`.
- **'Ako ovim Zakonom nije drugačije određeno' after a list**: look whether the act has another rule on the last item alone. If it has none, the clause covers the list (BIH-2747, rejected).

## A duty to issue, and a limit on the documents it may be issued on

One article has an authority issue a mark for every thing, another lets it be issued only on certain documents (FBiH veterinary medicines law čl. 39, 40a; MH-1992, BIH-2804, rejected): first look for a power of the same authority that brings
the document about (čl. 32 st. 2, 'koje odredi Ministarstvo'). If using it keeps both, nothing collides. An inference: prove the duty without that power as a control.
