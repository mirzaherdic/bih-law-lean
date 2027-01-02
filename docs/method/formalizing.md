# Method: formalizing a finding in Lean

Part of the method (`docs/method.md`). Read for every certify and cross-check issue, and before writing any
module in `BihLaw/Findings/`. Defect kinds add `defects.md`; validity windows add `temporal.md`; tools, `search-tools.md`.

## Procedure: certify

For each candidate of the issue, formalize and prove it as a `GenuineConflict` (`BihLaw/Defeasible.lean`, below; a
defect kind's predicate, `defects.md`), or set it to `rejected` with the reason (a `Settled` theorem where *lex
specialis*, *posterior* or an express clause decides it). At most 5 per issue; leave the rest as candidates. A proven
finding stays `candidate` with `lean` set: file one "Cross-check: BIH-xxxx, …" issue for the findings you proved
(`scripts/cross_check_issue.py`, then `scripts/queue.py add`; `cross-check.md`; one that cites no Tier 1 act
is refused and stays proved once). Never set `certified` yourself.

## Formalizing a candidate

One module per finding: `BihLaw/Findings/Bih0007.lean` for `BIH-0007`, namespace
`BihLaw.Findings.Bih0007`, imported from `BihLaw/Findings.lean` (generated: `python3 scripts/indexes.py`).

1. Choose the smallest situation type `S` and conduct type `C` that captures both norms.
   Use `structure`s with `Bool`/`Nat` fields named after the articles' own terms.
2. Write each norm as a `Norm` (`BihLaw/Defeasible.lean`), or as a `Duty` or `Permission` turned
   into one with `.toNorm`, with its `Source` (exact act title, gazette numbers of the
   consolidated version you read, article and paragraph) and its priority data (below).
3. `scope` (`applies` of a `Duty`/`Permission`) must encode **every** condition of the article,
   including scope and definitions it relies on. Leaving a condition out is the most common way
   to invent a conflict. Write a doc comment above each norm quoting the conditions you encoded.
4. Prove the theorem `conflict : GenuineConflict a b` (new formalizations from MH-261 on): a
   witness situation, the collision in it, and that no reconciling rule decides it (usually one of
   `unsettled_within_act`, `unsettled_within_act_of_incomparable` for one act's norms whose
   conditions cross, `unsettled_of_rank_ne`, `unsettled_of_order_ne`,
   `unsettled_specialis_posterior`). Prove the collision with `fixes_conflict`, or by hand
   (`omega`, `decide`, `simp`); `dutyConflict_iff` and `permissionConflict_iff` turn a
   `DutyConflict`/`PermissionConflict` into it. No `sorry`, no `axiom`.
   For amounts, deadlines, rates and thresholds use the templates of `BihLaw/Patterns/Numeric.lean`
   (`docs/patterns.md`, MH-350): quantities in exact units (fening, calendar or working days), class
   bands worded as the article words them, and the lemmas that tell a floor above a ceiling (a clash)
   from two ceilings or two floors (never a clash between duties).
5. Above the theorem, a doc comment in English: the witness situation in words, and why it
   falls under both articles.

## Exceptions, priority rules and open terms

`BihLaw/Defeasible.lean` (MH-261) lets Lean, not prose, separate a collision the legal order
settles from a genuine conflict. Cross-check modules prove `GenuineConflict` too. A first module
written before MH-261 keeps its `DutyConflict`/`PermissionConflict` theorem; the cross-check session
adds a `genuine` theorem to it after the comparison, as BIH-0007 and BIH-0022 show (the norms turned
into `Norm`s with `.toNorm`, unchanged, and the original theorem reused).

**Exceptions.** Write the article's own conditions in `scope` and each exception written
elsewhere ('osim ako', 'izuzetno', 'ne primjenjuje se na', a later article carving cases out) as
an `Exception` in `exceptions`, with its `Source`. A norm an exception defeats in `s` collides with
nothing in `s` (`not_genuine_of_defeated`). Do not fold an exception into `scope`: kept apart,
it shows which article removes the case. A ban on using a power the same act gives, with no such words, is an
exception of the permission only under the four conditions of `conflicts.md`, "A ban on using a power the same act gives".

**Priority data.** Each `Norm` carries what the four rules need:

| Rule | Prevails | Data |
|---|---|---|
| `specialis` | the norm whose `scope` is strictly narrower, same legal order and rank | `scope` |
| `posterior` | the norm of the later act, same legal order and rank, different acts | `enacted` (`YYYYMMDD` the act entered into force) |
| `superior` | the higher rank in one legal order; the BiH Constitution over entity and cantonal law (čl. III st. 3 tač. b, built in); a norm a constitution gives priority across orders; a bylaw over a bylaw issued under it (below) | `source.rank`, `outranks` (e.g. the Convention and its protocols, čl. II st. 2; a decree over the instruction executing it) |
| `express` | the norm the other `yields` to ('ako zakonom nije drugačije određeno'), or that `overrides` a norm of its own order and rank ('bez obzira na') | `yields`, `overrides` |

- `Settled a b`: `a` prevails by `specialis`, `posterior` or `express` and no rule points to `b`.
  That collision is **no defect**: reject the candidate with the theorem.
- `superior` decides which norm to apply (`Prevails`) but does **not** settle: a bylaw against its
  law, or an entity norm against the BiH Constitution, is a genuine conflict and a finding (the
  lower norm is unlawful where it collides). Prove `Prevails` too when it helps the reader.
- Rules that point opposite ways leave the conflict genuine: an earlier special law against a
  later general one (`unsettled_specialis_posterior`); a special or later bylaw against a law
  (`unsettled_of_rank_ne`: specialis and posterior do not reach across ranks).
- Provisions of one act, amendments included once consolidated, are never ordered by
  `posterior`; give two norms of one act the same `source.act`.
- **A bylaw against a bylaw issued under it** (MH-722): `Rank` keeps one level for all bylaws. Where one bylaw was
  issued to execute another (a ministry's instruction or rulebook made under a clause of a Government decree, an
  instruction made under a rulebook), give the higher one's norm `outranks` the lower act (`fun src => src.act =
  <lower act>`), never a finer rank. Source it, quoted in its doc comment, to the higher act's authorising clause,
  the lower act's own words naming it (its preamble, 'na osnovu člana … Uredbe'), and the legal order's law on the
  administration where the corpus has it (FBiH: Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine,
  Službene novine Federacije BiH 35/05, čl. 66 st. 1 'u cilju omogućavanja izvršavanja zakona i drugih propisa za koje
  su zaduženi', čl. 67 st. 1 'samo onda kada su za to izričito ovlašteni … i u granicama ovlaštenja'; cite another
  order's clause only once read in `corpus/`). *Lex superior* then points to the higher bylaw and does not settle,
  so a later or more special lower bylaw is no longer read as displacing the act it executes; where the higher
  norm is not later, not strictly narrower and no clause orders them, `unsettled_of_outranks` proves the pair
  unsettled (BIH-0632, BIH-0633; `BihLaw/Demo.lean`, `demo_issued_under`). Prove what the pair would be without
  `outranks` when it changes the result (`settled_without_hierarchy` in BIH-0632). Why not a finer rank: a rank
  belongs to an act, the priority to a delegation; a ministry's rulebook issued under a law is not shown to be
  below an unrelated decree, and splitting `.bylaw` would reclassify 477 sources without a clause for each.
- **A Government's decision founding one body, against its own decree on such bodies** (Srednjobosanski kanton, fees of the Commission for appeals; MH-2079, BIH-2991 to 2993, proved once): the decision counts as issued under the decree where it
  names the decree as its basis and the decree wants the founding act to be 'u skladu sa ovom Uredbom'. An inference, since one body made both: prove the pair without `outranks` as a control, and with the decree
  giving way where a law leaves the matter to the single act. Without words that decide, the finding stays a `candidate`, also after a cross-check.
- Two bylaws of one legal order, **neither issued under the other** (two rulebooks under one law, BIH-0592), stay
  equal: `posterior` and `specialis` apply across their issuers as across any two acts; set no `outranks`.
- **A minister's rulebook against an earlier Government decision on a matter the law leaves to the Government** (number of pupils in a class, Kanton 10 law čl. 8, 17; MH-3651, BIH-4114, 4115, proved once): the clause says
  who sets the rule, not which text prevails, so *posterior* alone may or may not decide. Look whether the decision calls itself the basis for further rules. Prove both, the decision with `outranks` and the two as equals; without
  words that decide, the finding stays a `candidate`, also after a cross-check. Whether the minister could act at all is a `competence` candidate of its own.
- If the higher bylaw's norm is also strictly narrower than the lower one, or its act later (a new decree that keeps
  an earlier instruction in force), the framework settles the pair for it, unlike a bylaw against its law
  (`unsettled_of_rank_ne`). Do not reject on that `Settled` theorem alone: keep the candidate, write the doubt in its
  `explanation` (the lower provision may be unlawful where it collides), and park a lead (`scripts/queue.py park`) to extend the
  framework.
- **One act under the state criminal code and an entity code** (MH-2455: BIH-3587 to 3590). A different band is no conflict by itself. It is a candidate for a proof only when one act of one person meets both descriptions with all
  their conditions (whose harm, whose territory, where the first offence was committed), and each code says it applies to everyone on its territory (state čl. 8, FBiH čl. 12, RS čl. 10). *Specialis* does not reach across legal orders: where one rule is
  strictly narrower, prove what it would decide in one order as a control and name it as the main objection. Also prove as controls that nothing collides if each code spoke only to its own courts (Zakon o Sudu BiH čl. 7 gives the Court of BiH
  both codes under conditions and does not choose) or if the act were two offences. Read each code's own maximum of prison (RS thirty years, the others twenty) and its rules on mitigation. The bands themselves: `conflicts--penalty-bands.md`, "Two penalty bands for one act".
- `specialis` compares `scope`s as written in Lean, so a restriction you add to one norm only to
  keep the model small (a case left unmodelled) can make it look special. Put such restrictions in
  the situation type, or in both norms alike.
- **A ban on acting only for a certain reason** ('ne može se koristiti samo iz razloga …') against a permission for a special
  situation (MH-1483, a firearm against a fleeing vessel: BIH-0914, BIH-1831). The reason can be modelled in two ways, and
  *lex specialis* turns on the choice: in the ban's `scope` (a rule for the cases with that reason only) the conditions
  usually cross and the conflict is genuine; in its conduct (a limit on every such act, `scope` wide) the permission is
  strictly narrower and prevails. Neither is the default. Look first for words that decide: a priority clause, an exception
  of the ban that names the situation, a permission that names the reason or refers to the ban. Without them, prove both
  (`conflict` and `settled_if_general_limit`), give the grounds for each in `explanation`, and leave the finding a
  `candidate`, also after a cross-check that proves `conflict` (`cross-check.md`, "Cross-check", step 4). Findings on one
  model text in several acts get one treatment, unless an act's own words differ on this point.
- Set `yields`/`overrides`/`outranks` only from a clause you read and quote in the norm's doc
  comment; leave them at their defaults otherwise.

**Open terms.** A condition only a body can decide ('opravdani razlozi', 'javni interes', 'u
razumnom roku', 'teška povreda') is an `OpenTerm` (the words verbatim, `source`, `decidedBy`, `why`),
used in `scope` as `t.Holds s`. `Holds` is opaque: nothing about it can be proved, so a theorem
that needs it takes `Determined [t] witness` (or `t.Holds witness`) as a hypothesis. Such a finding
is a conflict **if** the body determines the term so, and it says so: list each term in the
finding's `open_terms` (`term`, `article`, `decided_by`, `why`); `scripts/check_findings.py`
requires it when the module uses `OpenTerm`, and `FINDINGS.md` prints it. Never encode an open term
as a plain `Bool` the witness sets to `true`: that hides the determination.
`BihLaw/Demo.lean` shows each of these on a fictional law.

## Proof integrity

`lake build` checks every proof, but Lean also accepts proofs that are not checked: `sorry` (a warning
only), a new `axiom`, `native_decide` (the compiler's word, not the kernel's), and metaprograms or options
that bypass the kernel. `python3 scripts/audit/run.py` (in CI after `lake build`, MH-344) rejects them:

1. A source scan (`scripts/audit/scan.py`, also run by `check_findings.py`) of every `BihLaw/**/*.lean`,
   ignoring comments and strings: no `sorry`/`admit`, `native_decide`/`+native`, `axiom`, `unsafe`,
   `implemented_by`/`extern`, `#eval`/`run_cmd`/`elab`/`macro`/`syntax`/`initialize`, `#exit`,
   `set_option debug.…`; `opaque` only in `BihLaw/Defeasible.lean`.
2. An audit of the built environment (`scripts/audit/Check.lean.tmpl`): every declaration of a `BihLaw`
   module depends on no axiom but Lean's standard three (`propext`, `Quot.sound`, `Classical.choice`);
   none is an axiom or unsafe (the compiler's own auxiliaries aside); opaque constants only from
   `ALLOWED_OPAQUE` in `run.py`; and every theorem the findings and `lint.json` name exists as a theorem.

**Axioms and open terms differ.** An axiom asserts a proposition without proof; every theorem may use it,
and it shows only in `#print axioms`. `OpenTerm.Holds` is an opaque *constant*: it asserts nothing, so
nothing about it can be proved, and a theorem that needs it to hold takes `Determined [t] s` as a
hypothesis in its own statement, where the reader sees it and the finding lists it in `open_terms`. A new
opaque constant needs the same reasoning and an entry in `ALLOWED_OPAQUE`; a new axiom is never allowed.

The negative controls (`scripts/audit/test_audit.py`, fictional fixtures in `scripts/audit/fixtures/`) show
the check works: a fictional conflict and its repaired version (with a proof of no conflict) pass; the
conflict's proof, unchanged, fails to compile on the repaired norms; and `sorry`, an axiom, `native_decide`
or `#exit` standing in for that proof is rejected. A passing audit says only that the theorems are proved
from their statements; whether the statements say what the articles say is the cross-check's job.
