# Method: the blind cross-check

Part of the method (`docs/method.md`). Read for every certify issue (step 1: filing the cross-check) and every
cross-check issue, before anything else of the finding.

## Procedure: cross-check

Do **not** open the first module (`BihLaw/Findings/<Id>.lean`), the finding's `explanation`, its `FINDINGS.md` entry
or findings-website card, or the certifying PR until your own `BihLaw/Findings/<Id>CrossCheck.lean` builds and is committed. Work from the claim
and the articles in the issue body (`python3 scripts/show.py finding <Id> --blind`,
`python3 scripts/show.py article <act dir> "<citation>" --whole`). Then compare the two, record differences in
`explanation`, and set `lean.cross_check` and `certified`, or send the finding back to `candidate` or `rejected`
(steps 2 to 4 below).

## Cross-check

A single formalization is the weakest point of the pipeline: two careful formalizations of the same
provision often differ, sometimes because the provision is disputed, often because one of them dropped
or merged a condition (a 2026 study, Vernie and Grabmair, arXiv 2605.25186, §5.2, compared pairs of nine models'
formalizations of the same ten EU provisions: among the pairs covering more of the provisions' cases, only about half
were logically equivalent). So a conflict is `certified` only when **two
formalizations made independently** both prove it.

1. **Formalizing session** (a "Certify" issue): formalizes and proves the conflict (`formalizing.md`), sets
   `lean` (module and theorem) and leaves the finding `candidate`. It then files one
   "Cross-check: BIH-xxxx, BIH-yyyy" issue for the findings it proved (at most 5 per issue), with
   `python3 scripts/cross_check_issue.py BIH-xxxx BIH-yyyy > body.md` and
   `python3 scripts/queue.py add --title "Cross-check: BIH-xxxx, BIH-yyyy" --body-file body.md`.
   The body gives each finding's one-sentence claim (its title) and the articles it cites, and
   nothing of the first formalization.
2. **Cross-check session** (a fresh session, on that issue): sees the articles' text in `corpus/` and
   the claim, and **not** the first Lean module, the finding's `explanation`/`explanation_bs`, its
   `FINDINGS.md` entry or findings-website card, or the PR and `docs/progress.md` line of the session that proved it. It writes
   its own module `BihLaw/Findings/<Id>CrossCheck.lean` (namespace `BihLaw.Findings.<Id>CrossCheck`,
   imported from `BihLaw/Findings.lean`), following "Formalizing a candidate" (`formalizing.md`), and commits it
   **before** opening the first module.
3. **Compare.** Then it opens the first module and compares: both must prove the conflict, and their
   `applies` must cover the same legal conditions (the same scope, definitions, exceptions and
   thresholds, whatever the field names). Every difference, and which reading is right and why, goes
   into the finding's `explanation`. A formalization error found in the first module is fixed there.
4. **Outcome.**
   - Both prove the conflict and no condition either leaves out removes it: set `lean.cross_check`
     (`module`, `theorem`, `issue`) and status `certified`.
   - The second cannot prove the conflict, or shows a condition the first left out that removes it:
     the finding goes back to (or stays) `candidate` with the doubt in `explanation`, or becomes
     `rejected` with the reason. Keep both modules if they still build; `lean` is left set.
   - The two differ on a reading the text leaves open (a real dispute rather than an error): the
     finding stays `candidate`, both readings described in `explanation`.

**Dead rules and impossible duties (MH-357).** The same steps, with the claim taken from the finding's `defect`
(`cross_check_issue.py` prints its fields; never the `explanation`) and the predicate of the kind instead of
`GenuineConflict`.

- *What the second session formalizes blind*: the rule's (the duty's) conditions as the article and the
  definitions and scope articles it relies on write them, its exceptions, the situation type, and for an
  impossible duty what complying means and every provision that makes it impossible in the situation (the
  article that issues a document, a time limit, a prerequisite), each quoted. It proves `defect : DeadRule n`
  or `defect : ImpossibleDuty n` in `BihLaw/Findings/<Id>CrossCheck.lean`.
- *What must agree*: the same conditions (the same scope, definitions, exceptions and thresholds, and the same
  reading of 'i' against 'ili' and of which person each condition binds); for an impossible duty also the same
  compliance condition, the same provisions that make it impossible, and the same **witness situation class**:
  both witnesses are cases of `defect.situation`, and each module's witness falls under the other's
  `applies`. A difference is resolved as for conflicts. If either module shows the conditions can hold together,
  or a complying conduct in the situation, the finding goes back to `candidate` or becomes `rejected` (with that
  theorem, `¬ DeadRule`/`¬ ImpossibleDuty`, where it is proved).

**Definition defects (MH-363).** The same steps, with the claim taken from the finding's `defect` (`term`,
`definition_norms`, `failure`, `why`, `reading`; `cross_check_issue.py` prints them) and the predicate of its
`failure` instead of `GenuineConflict`.

- *What the second session formalizes blind*: from the quotes of `definition_norms` and the articles in `corpus/`,
  every definition of the term in its scope and of the terms they use in that scope (it looks for definitions the
  claim does not list: a third definition of the term in the same scope belongs in the set), the scope of each, the
  thing type, and the reading the claim states. It proves `defect : DefinitionUnsatisfiable D` or
  `defect : DefinitionIndeterminate D` in `BihLaw/Findings/<Id>CrossCheck.lean`.
- *What must agree*: the same definitions in the set (no definition of the scope left out or added), the same
  scope for each, the same meaning of each definition (the same conditions, 'i' against 'ili', the same words read
  as defined terms and as facts), the **same reading**, and the same failure. A witness thing of one module must
  be a case where the other's definitions fail too (for `unsatisfiable`, the other's proof on that thing; for
  `indeterminate`, the two meanings differ there in both).
- *Outcome*: as for conflicts. If either module shows a meaning that satisfies the set (`¬ DefinitionUnsatisfiable`)
  or that the set is `Determined`, the finding goes back to `candidate` or is `rejected` with that theorem. If the
  two modules prove the failure on **different readings**, or one session finds the claim's reading not the act's
  (the act itself points to another, as the pilot found for čl. 5 st. 2 of the ZJN), the finding stays a
  `candidate` with both readings in `explanation`: a difference of reading is never resolved by certifying.

The twelve findings certified before this rule (MH-260) were cross-checked in MH-265, MH-266 and
MH-267 (ten certified, BIH-0022 and BIH-0029 back to candidate); the transitional `UNCHECKED` list
of `scripts/check_findings.py` was removed with the last of them.
