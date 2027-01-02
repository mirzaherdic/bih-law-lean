# Method: defects other than conflicts

Part of the method (`docs/method.md`). Read when a candidate search screens for `dead_rule`, `impossible_duty`,
`definition_defect` or `gap`, and when an issue records, certifies or cross-checks a finding of a defect kind.

## Defects other than conflicts

Besides conflicts between norms, a provision can be defective on its own or by what it leaves out (MH-346,
after Lexifina's defect shapes). Five kinds are recorded, each with a narrow mathematical and legal meaning. In
the formulas `n` is a `Norm` read with every condition of its article and the definitions and scope articles it
relies on, `S` the situations the act's own definitions admit.

| Kind | Meaning | Not this kind |
|---|---|---|
| `gap` | The act **expressly** names a domain it governs (`D`, quoted: "ovim zakonom uređuje se upis, promjena i brisanje …"), and in a situation of that domain no norm of the act, of the acts it refers to, or of the general act that applies subsidiarily gives an outcome: `∃ s, D s ∧ ∀ n ∈ N, ¬ n.applies s`. | Silence on a matter the act never says it governs; a matter left to a body's discretion or decision (a power to decide is an outcome); a matter a residual or subsidiary rule covers (ZUP, a general clause); a bylaw the law calls for and nobody adopted (a failure to implement, not a defect of the text). |
| `dead_rule` | A rule's conditions, as written, can never hold together: `∀ s : S, ¬ n.scope s`. | A condition nobody meets today in fact; a rule an exception removes in some cases; a rule whose only cases are rare. |
| `impossible_duty` | A duty's scope is non-empty and in a relevant situation within it no conduct complies: `∃ s, n.applies s ∧ ∀ c, ¬ compliant s c` (a duty to enclose a certificate issued only after the act it is enclosed for). | A duty that is costly, slow or hard; a situation outside the duty's scope; two duties that cannot both be met (that is `duty_conflict`). |
| `definition_defect` | The definitions of one term in one scope fail: `unsatisfiable` (no meaning satisfies them all) or `indeterminate` (several meanings do, and nothing in the act picks one). | A cycle alone: recursion that fixes one meaning is harmless (MH-349 sorts the cases); two definitions in different scopes ("u smislu ovog člana", another act). |
| `inverted_rule` | An **express** purpose provision of the act ("cilj ovog zakona je …", quoted) and a rule of the same act that, in a situation within its scope, produces the outcome that purpose is against, where not applying it would serve the purpose. | A purpose inferred from the title, the materials or policy; a rule that serves the purpose less well than another would. |

How they are recorded (`scripts/check_findings.py` enforces it):

- `norms`: one or more cited provisions (a conflict needs two). Each has `quote`, `gazette` and `url` as usual.
- `defect`: the claim, with exactly the fields of its kind; `*_norm` fields are 1-based numbers into `norms`, and
  the words marked verbatim must be copied from that norm's quote.

| Kind | `defect` fields |
|---|---|
| `gap` | `domain` (what the act says it governs), `domain_norm` (where it says so), `situation` (a case of the domain with no outcome), `searched` (every provision and act read for an outcome, the subsidiary ones included), `not_discretion` (why it is neither silence, a discretion nor covered by a residual rule) |
| `dead_rule` | `rule_norm`, `condition` (verbatim in its quote), `why_unsatisfiable` |
| `impossible_duty` | `duty_norm`, `situation` (a case in its scope: the scope is not empty), `why_impossible` |
| `definition_defect` | `term` (verbatim in one of the definitions' quotes), `definition_norms` (a list), `failure` (`unsatisfiable` or `indeterminate`), `why`, `reading` (the reading the failure rests on: which definition each ambiguous use takes, and for `indeterminate` why the act does not pick one meaning, the least included) |
| `inverted_rule` | `purpose_norm`, `purpose` (verbatim in its quote), `rule_norm`, `situation`, `why_inverted` |

- **Proof predicates (MH-357, MH-363).** `dead_rule`, `impossible_duty` and `definition_defect` can be proved and
  certified like conflicts; `gap` and `inverted_rule` are still **candidate only** (no `lean`, never `certified`, and
  `scripts/cross_check_issue.py` refuses them). A kind becomes certifiable only when (1) its predicate is defined in
  `BihLaw/` with fictional positive and repaired controls, (2) "Cross-check" (`cross-check.md`) describes what the second session
  formalizes blind and what must agree, and (3) it is added to `PROOF_PREDICATE` in `scripts/check_findings.py`.
  There is no catch-all: a defect that fits none of the kinds is not recorded as one. `competence` and `other` (kept
  for old findings; do not use it for new ones) are candidate only too.
- **Formalizing a dead rule or an impossible duty** (`BihLaw/Defects.lean`): one module per finding as for a
  conflict (`BihLaw/Findings/<Id>.lean`), the norm written as a `Norm` following "Formalizing a candidate" (`formalizing.md`) (every
  condition of the article and the definitions and scope articles it relies on, quoted in a doc comment), and a
  theorem `defect : DeadRule n` or `defect : ImpossibleDuty n`; `check_findings.py` requires the theorem (and
  the cross-check's) to conclude the kind's predicate, and only a rejected finding's to conclude its negation.
  - `DeadRule n := ∀ s, ¬ n.scope s`, on the article's **own** conditions. Exceptions do not count: a rule that
    only exceptions empty out is not a dead rule (`deadRule_exceptions`). Read whether the conditions are joined
    ('i', 'koje', a relative clause) or listed as alternatives ('ili', a list of points one of which suffices)
    before encoding them: that reading decides the finding. An open term in `scope` can never be what kills the
    rule (`Holds` cannot be refuted): the proof must come from the formal conditions alone (`deadRule_of_formal`),
    and a rule that is dead only if a body determines a term one way stays a candidate.
  - `ImpossibleDuty n := ∃ s, ImpossibleDutyAt n s`: the duty **governs** `s` (`n.applies`, exceptions included:
    a situation an exception removes is no witness) and no conduct meets its `compliant s c`. `compliant` must
    say what the duty asks **and** what the legal order makes possible in `s` (a certificate can be enclosed only
    if it exists, and the article that issues it says when), each from a provision read and quoted; a compliance
    condition that is false by fiat proves nothing. An open term in `scope` stays a hypothesis, as in
    `GenuineConflict` (`impossibleDuty_of_determined`, `Determined [t] w`, listed in `open_terms`); an open term
    in the compliance condition ('u razumnom roku') cannot be refuted, so such a candidate stays a candidate. A
    permission is never an impossible duty, and a duty that is merely costly or slow is not one.
  - An impossible duty clashes with every other duty governing the same situation (`ImpossibleDutyAt.clash`):
    record it once, as `impossible_duty` of that norm, not as `duty_conflict`s with arbitrary partners.
  - Reject a candidate with a theorem where you can: `¬ DeadRule n` (`not_deadRule_of_scope`, a situation that
    meets the conditions) or `¬ ImpossibleDuty n` (`not_impossibleDuty_of_meetable`).
  - **Before a dead rule, read the act's definitions of the terms its conditions use**: they may separate two articles whose words run together (MH-2447, BIH-3690, 3694 and MH-2478, BIH-3795, rejected: 'organizacioni dio' for the
    centre of business in one article and for a unit in the next).
  - **'Samo' in a definition against a rule of the same act on the case it leaves out** ('recenzija … samo … u sklopu akreditacije', 'proces recenzije koji nije u sklopu akreditacije', accreditation rulebook of Kanton Sarajevo čl. 2, 22;
    MH-3650, BIH-4111, rejected): where the act writes the two cases as a pair with different steps, and 'samo' still shuts something out (there the other models of accreditation), it does not reach the second case. An inference: prove the
    definition to the letter as a control.
  - **'Navedeno u' another item, with a number that item seems to exclude** (a weapon listed by a magazine for more than 10 rounds that holds at most three; weapons law of Kanton Sarajevo čl. 6, the same item in five other cantons; MH-2047,
    BIH-2929, rejected): see whether the two numbers can be about two states or parts of one thing (two removable magazines). An inference: prove both measured at one moment as a control.
  - **A formula that has lost a word** ('zbir aritmetičkih svih pojedinačnih ocjena', FBiH training programme for foster carers, point 23.4; MH-3080, BIH-2728, rejected): where a word left standing has a meaning only with the lost one, and
    with it the result fits the scale and the limit the act uses, read it so. An inference: prove the formula without that word as a control.
  - **Before a dead rule on a document no longer issued, read the text before the last amendment**: documents issued under it may still be held (certificates of report for weak air weapons, weapons law of Zeničko-dobojski kanton čl. 11a st. 2;
    MH-1988, BIH-2788, rejected). An inference where no transitional rule speaks: prove the rule with new documents only as a control.
  - **Two words for money in one act** ('prihod' in a definition, 'finansijska korist' in the rule; Kanton Sarajevo law on public gatherings čl. 32, 34; MH-3664, BIH-4158, rejected): a saving is a benefit without income, so the rule has cases, where the
    definition itself leaves room for economic interests. An inference: prove the two words as one as a control.
  - **Two conditions on one fact that belong to two times** ('korisnicima sa prebivalištem u inozemstvu' where the beneficiary is by definition resident in the canton; MH-3790, BIH-4467, rejected): look whether the act parts the
    times (amounts paid in arrears, or withheld and paid later). Then the rule has cases. An inference: prove both conditions on one day as a control.
  - **A rule that takes over another article's conditions and adds its own** ('ispunjava uvjete propisane članom 6. …, a koji je zaključio ugovor o radu'; MH-2677, BIH-2749, 2750; MH-2047, BIH-2930; rejected): a general condition taken
    over ('da nije u radnom odnosu') is read beside the special one of the same sentence, as meant for other cases, where the act elsewhere assumes the special one is met. An inference: say so, and prove the literal reading as a control.
  - **'Korisnik prava' in a rule on someone who has lost the right** (13/25 čl. 22, 23 st. 1; MH-3067, BIH-2583, rejected): whoever was given the right by a decision, where the rule itself says that the right does not belong to this
    person. Then it is superfluous, not dead. An inference: prove the holder of a right still valid as a control.
  - **A certificate 'o izmirenim obavezama'** is no impossible duty for a debtor that owes: read first who issues it and from what. Where the law has it issued on request from the official record, with no
    condition that nothing is owed, it can always be filed. An inference: prove the strict reading as a control (MH-2447, BIH-3699; MH-2461, BIH-3711, both rejected).
    Where the one who must file it is not the debtor, also read whether the authority gives it the data.
  - **A certificate of a fact the definition asks for only in some kinds of a thing** ('potvrda o onesposobljenosti' for a trophy sabre, weapons law of Kanton Sarajevo čl. 34 st. 3; MH-2046, BIH-2933, rejected) is owed for those
    kinds. An inference: prove the letter of the duty as a control.
  - **One list of papers for several kinds of founder** (Unsko-sanski kanton, higher education law čl. 36 st. 1, registration and existing programmes asked of a natural person; MH-3216, BIH-3989, rejected): a paper that proves a condition is
    asked where the law makes it a condition for that founder. Look at the bylaw on the procedure, which may ask founder by founder. An inference: prove the list asked of everyone as a control.
  - **'Dokaz o postojanju' of study programmes for a university not yet founded** (the same law čl. 36 st. 2; BIH-3990, rejected): read the act's definition; where a programme is a set of subjects, it exists once written. An inference: prove programmes already
    carried out as a control. Not for 'dokaz o akreditaciji' (BIH-0844, certified).
  - **A last hour for a ban that a late report itself brings about** ('mora se donijeti najkasnije 24 sata prije', RS law on public assembly čl. 13; MH-2658, MH-2729, BIH-3801, proved twice): a duty that remains, or the limit of the
    power, after which nothing is asked. Prove both; without words that decide, the finding stays a `candidate`. A deadline for deciding an appeal the act orders to be decided is another matter (BIH-3344).
  - **A period from an event before the law** (a first report 'u roku od 15 dana od dana izdržane kazne', owed by persons released years earlier; RS law on the register of sexual offenders against children čl. 13, 16 st. 2; MH-3672, BIH-4188,
    proved once): to the letter the duty is impossible; if it is owed only where the period was still open (a ban on retroactive effect speaks for it, Ustav RS čl. 110), or runs from the notice, it can be met. Prove all three.
  - **A period that runs back from the use of a right** ('najkasnije 30 dana prije početka korištenja prava', FBiH Zakon o advokaturi čl. 45 st. 2; MH-1979, BIH-2757, rejected) is no impossible duty for a sudden event where the person
    chooses the day of use. Prove as a control the reading that the use begins with the event.
  - **A proposal due 'N dana prije isteka' of a time a court may set shorter than N days** (placement without consent, FBiH čl. 34, Brčko čl. 25; MH-3700, BIH-3826, 3827, proved twice): impossible if it means at the latest that day, always
    met if it means within the last N days. Look how the act's own fine words the duty: 'u roku od N dana prije isteka' leaves the reading open, and the finding stays a `candidate`. Without such words: BIH-3963, certified.
  - **A duty to send something to a recipient described by a relation** (the court 'na čijem području zavještalac ima prebivalište', the institution that holds the information) is owed where there is such a recipient: no impossible duty
    where there is none (BIH-2023, 2111, 3958, and 4249, a parcel without the sender's name, rejected). An inference: prove the duty without the relation as a control. It does not reach a duty owed in every case, such as a tax, that only lacks a way to perform it (BIH-0608, 0612, 0613, certified).
  - **The consent of a body 'of' a territory that has no such body of its own** (the regulatory body of Brčko District for a bank's branch; MH-3556, BIH-4099, 4100, rejected): first read whom that territory's own law makes competent,
    here an entity agency, and whether the act uses the same words for it elsewhere. Otherwise it is a recipient described by a relation, as above. Two inferences with one result: prove both, and the territory's own body in every case as a control.
  - **A reference to 'komisije iz člana …' after an amendment left only another body there** (Unsko-sanski kanton social protection law čl. 9, 25, 115; MH-3738): where the rule asks for the very opinion the article still gives, it means whoever gives it
    now (the Institute, which works through commissions; BIH-4290, rejected). An inference: prove the letter as a control. Where it asks for another finding (BIH-4291, proved once), no words decide; the finding stays a `candidate`.
  - **A document to be filed by a day before it can exist** (the decision on voluntary pension insurance, FBiH rulebook on the unified system čl. 6 st. 2, 10 st. 2; MH-3086, BIH-2560, certified): also model an incomplete application supplemented later
    (FBiH Zakon o upravnom postupku čl. 67 st. 2, with the time the special rule gives). It removes the defect only if it covers every delay the law allows the issuing body; else it narrows the cases, and the `explanation` says so.
  - **Papers 'pojedinačno za svaki mjesec … sve dok' a right lasts, enclosed with a claim due early in that time** (doctor's certificates, Kanton 10 maternity decision točka VI; MH-3762, BIH-4434, rejected): a series that runs with the right, where the act also pays
    month by month for the month past. Look too whether any provision says that the paper cannot be issued ahead; without one the letter is not shown impossible either. An inference: prove the letter as a control.
  - **A right to one's own data, and an article of the same act under which data are given 'samo na osnovu ovlaštenja' of someone who no longer exists** (Uputstvo 27/00 čl. 5, 7; MH-2172, BIH-2357, proved twice): if the authorisation also
    holds for the person's own data, the duty is impossible; if the right is the special rule, it prevails and can be met. Prove both; without words that decide, the finding stays a `candidate`.
  - **A duty to enter or report a change within days 'od dana nastale promjene'** (MH-1575, BIH-2140; MH-3069, BIH-2633, rejected) is owed by whoever knew or had to know of the change while the days ran: lack of knowledge is no lack of a
    way to comply. An inference: prove the duty for unknown changes as a control. It does not reach a form that must hold a finding not yet made (BIH-1993, certified).
  - **A threshold printed wrong in a paragraph that names what the duty is for** ('rashodi prelaze 10% … prihoda', a plan to cover 'višak rashoda nad prihodima'; MH-3069, BIH-2603, rejected): the duty is owed where there is such an
    excess, when the paragraphs around it are about nothing else. An inference: prove the printed threshold alone as a control.
  - **A paper to be issued by the body it is filed with, which establishes no such fact** ('ispravama izdanim od Zavoda kojima je utvrđen status', free legal aid law of Županija Posavska čl. 12; MH-3536, BIH-4022, rejected): compare the
    same sentence in the sister laws and the act's own form. Where they name the competent body and the letter would leave the right with no proof at all, the name is a slip for that body. An inference: prove the letter as a control.
  - **Something to be returned by a day, and 'ne vraća se' on a ground that arises later** (the second-ranked bidder's deposit, RS rulebook 91/20 čl. 55; MH-3676, BIH-4202, rejected): in one article the second paragraph is an
    exception, and where its cases come after the day it also covers the time until the ground is known. No impossible duty. An inference: prove the paragraphs side by side as a control.
  - **A table whose rows add up to more than the total it prints** (45 hours of tasks in a week of 40, Kanton 10 rulebook 7/06 čl. 11; MH-3651, BIH-4118, proved once): work out which single rows could be misprinted. Where two or more
    could, the plain sense corrects nothing. Prove as controls the rows as upper limits, and an hour of another length where the act uses one. Rows that add up to less than the total can be met.
  - **A list 'čuva se do isteka' a time, and a later duty to take someone from it** (reserve list, state civil service law čl. 28 st. 5, 29 st. 5; MH-2290, BIH-2485, proved twice): the end of the list, or the least time of keeping it. With
    'najduže' it is an upper limit (BIH-1426, 1446, certified). Prove both; without words that decide, the finding stays a `candidate`.
  - **Several acts joined by 'i' under one 'dužno je da'** that exclude each other (keep, sell, give up an inherited weapon; RS weapons law čl. 52 st. 1; MH-3549, BIH-4070, rejected): see whether the act puts 'i' before the last point
    of lists whose points are each enough alone. Then they are alternatives. An inference: prove all of them owed at once as a control.
  - **Intent and accident in one sentence, parted by 'u suprotnom'** ('u namjeri da prikrije …, ima rok od 15 dana da ispravi … ako je došlo do pogreške slučajno, u suprotnom krši obveze', Posavina law on officials' property čl. 21; MH-3692, BIH-4267,
    rejected): the words on intent describe the case that is fined, no condition of the period. An inference: prove all conditions joined as a control. The Kanton Sarajevo law 18/19 čl. 21 had the same sentence.
  - **A statement whose content the law prints ('izjavu da nisu …') and that is untrue for some** (the same law čl. 11 st. 2; BIH-4266, proved once), **and a duty to hand over a gift that was a service** (čl. 14 st. 5; BIH-4268, proved once): owed by all or
    only where it can be met. Look for a bylaw that narrows it (Kanton Sarajevo decree čl. 10 st. 7). Prove both; without words that decide, the finding stays a `candidate`.
  - `BihLaw/DefectsDemo.lean` proves the fixtures BIH-9002 (under 18 and at least 65) and BIH-9003 (a certificate issued
    only after the entry it must be enclosed for) and their repaired versions not defective;
    `scripts/audit/test_audit.py` shows the defect proofs fail on the repaired norms.
- **Formalizing a definition defect** (`BihLaw/Definitions.lean`, MH-363): one module per finding
  (`BihLaw/Findings/<Id>.lean`). Write the definitions of the term **in its scope**, and of every term they use that
  is defined in the same scope, as a `DefinitionSet`: one `Definition` per definition (its `Source`, the scope
  words and its own words verbatim, and its `meaning` given the meanings of all terms), several for one term where
  the act defines it more than once in that scope. Words the set does not define (facts, terms of another act or
  scope) are fields of the thing type, never terms (`defined`). Then prove `defect : DefinitionUnsatisfiable D`
  (`failure: unsatisfiable`, Lexifina's `Logic.Paradox`: no meaning satisfies the definitions; `unsatisfiable_of`,
  usually on one thing, the witness) or `defect : DefinitionIndeterminate D` (`failure: indeterminate`,
  `Logic.Circular`: two meanings satisfy them and differ; `indeterminate_of`, two meanings and the thing they differ
  on); `check_findings.py` requires the theorem to conclude the predicate of the finding's `failure`.
  - **The reading.** Every choice the text leaves to the reader goes into the set's `readings` (`Reading`: the words
    verbatim, their source, the reading taken, why) and the finding's `defect.reading`, as an open term goes into
    `open_terms`. Where the text allows more than one reading (which definition "ugovorni organ u smislu ovog
    zakona" takes in čl. 5 st. 2), write the set as a function of an inductive type with one constructor per reading
    and let the theorem name the one it rests on (`DefinitionUnsatisfiable (sector .whole)`). Prove the other
    reading's result too where it helps (`Determined`, as the pilot's repaired reading): the reader sees what the
    finding depends on.
  - **Indeterminate needs more than a circle.** A chain built step by step ("supervised by a public body") is
    satisfied by many meanings, and its **least** meaning (`LeastMeaning`) is the usual, inductive reading: such a
    circle is harmless unless `reading` says why the act cannot mean the least one (it would leave the term empty
    where the act plainly applies it, as in fixture BIH-9004). Where no least meaning exists (`NoLeastMeaning`,
    mutual exclusion), say so and prove it.
  - Definitions that rest on an open term cannot be written here (meanings are `Bool`, and an open term may not
    be decided); such a candidate stays a candidate. Reject a candidate with a theorem where you can:
    `¬ DefinitionUnsatisfiable D` (`not_unsatisfiable_of_satisfied`, a meaning that satisfies them) or
    `¬ DefinitionIndeterminate D` (`not_indeterminate_of_determined`).
  - **'… organizirana u skladu s ovim zakonom' in a glossary, beside a full definition in another article** ('javna priredba', five cantons; MH-2852, MH-3666, BIH-3346 to 3348, 4164, 4165, rejected): first look whether the law uses the term for
    what breaks its rules (a ban, a fine for holding it without a notice) and adds the compliance where it means it ('koja se održava u skladu s odredbama ovog Zakona'). Then the words name what the law governs and set no condition
    (BIH-0419 read 'u skladu sa odredbama ovog Zakona' so too). An inference: prove the condition as a control.
  - **A term defined in the glossary and again, for fewer persons, at the head of its own article** ('poklon', Una-Sana law on officials' property; MH-3535, BIH-4016, rejected): look whether the next paragraphs give rules on the
    term for persons the second text leaves out. Then it is a short form, no closed definition. An inference: prove the closed reading as a control. Without such a rule the failure stays (BIH-4015; BIH-4039, 4254, where
    each text also covers something the other leaves out; proved once).
  - **A definition built on a term that is itself defined twice** ('protokolarni poklon' on 'poklon', Kanton Sarajevo; MH-3688, BIH-4255, proved once): give the inner term one meaning at a time and prove the failure for each, or the theorem
    only repeats the other finding. Where the second text names no scope ('smatraju se', without 'u smislu ovog zakona'), prove as a control that nothing fails if it speaks for its own article.
  - **A term defined in the glossary and again, from another class and with its own 'osim', at the head of its chapter** ('ribolovne vode', FBiH freshwater fishing law čl. 2, 3; MH-1990, BIH-2768, proved once): equal definitions fail, exceptions leave one
    meaning. Prove both; without words that decide, the finding stays a `candidate`, also after a cross-check.
  - **A glossary an amendment wrote again beside an older definition in the term's own article** ('trofej', 'vrhunski trofej', FBiH hunting law čl. 2, 64, 67; MH-1989, BIH-2763, 2764, proved once): that the later paragraphs fit one of them better is a sign,
    no clause. Prove each alone, and both read together, as controls; without words that decide, the finding stays a `candidate`, also after a cross-check.
  - **A defined term that a later article uses as the short name of something wider** ('(u daljem tekstu: ugroženo područje)', FBiH veterinary law čl. 10 st. 4, 41 st. 1; MH-1991, BIH-2775, rejected): 'u daljem tekstu' reaches only the text
    after it. Where the later rules need the wider meaning and the narrow one is used only before, each holds in its own part and the term has one meaning at every place. An inference: prove both for the whole act as a control. It does not reach
    a short name in the act's first article, which covers the whole text (BIH-4015).
  - **Two lists in brackets behind one name** (the armed forces in the FBiH early retirement law čl. 1, 4; MH-3082, BIH-2976, rejected): look first for an article on the act's terms. Where it takes them from elsewhere, the brackets name the
    subject and one group of beneficiaries and define nothing. An inference: prove the two lists as definitions as a control.
  - **'U smislu ovog zakona ne smatra se …' after a list of definitions** (MH-2046, BIH-2934, rejected): first look whether the act calls that paragraph 'izuzeci', also in a definition of another term. Then it is an exception and the
    definitions have a meaning. An inference: prove the two paragraphs side by side as a control.
  - `BihLaw/DefinitionsDemo.lean` proves fixture BIH-9004 (household and family member, indeterminate), two
    definitions of one term in one scope (unsatisfiable), the MH-349 circle through a negation on the reading that
    makes it a paradox, and the supervision circle with its least meaning; the repaired sets and the other reading
    are proved not to fail, and `scripts/audit/test_audit.py` shows the failure proofs do not compile on them.
- `scripts/schema/fixtures/defect_kinds.json` has one fictional finding of each kind;
  `scripts/schema/test_findings_schema.py` shows each passes and that a missing scope or evidence field fails.
- **Definition circles** (MH-349): `python3 scripts/corpus/definitions.py [ACT_DIR …]` lists a domain's definitions
  keyed by legal order, act, article, scope and version, which definition uses which (never across legal orders),
  the circles, and pairs of definitions of one term (same scope: a candidate; a narrower scope, a bylaw's own scope,
  another act or legal order: controls, never compared). Its classes (`no_meaning?`, `multiple_meanings?`,
  `harmless_recursion?`, `needs_interpretation`) are questions for a reader: a circle is a `definition_defect` only
  after reading the whole act, and most are harmless (a tenderer submits a tender, a tender is what a tenderer
  submits). Record one only when the failure survives the reading the act itself suggests, and say which reading
  it rests on. The pilot and its review: `documentation/definitions/mh-349-pilot.md`; the labour and indirect-tax run
  (`--domain labour`, `--domain indirect-tax`) and its review, which found BIH-0147: `documentation/definitions/mh-370-review.md`;
  the proof shape: "Formalizing a definition defect" above.
