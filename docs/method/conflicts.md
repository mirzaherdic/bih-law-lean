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
