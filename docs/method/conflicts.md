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

## Čl. 113 of the FBiH misdemeanour law

The FBiH Zakon o prekršajima (63/14, 19/25) limits fines and protective measures (čl. 12, 22, 28–34) and says: "U slučaju da su drugi
zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon" (čl. 113 st. 2). Decided in MH-988:

- **A cantonal law outside the limits**: a candidate (`cross_jurisdiction`). The clause names the norm to apply, but across legal orders
  that is a finding of subordinate illegality, not a settled pair. St. 4 (six months to align the fines, long over) does not cure it.
- **A federal decree or rulebook outside the limits**: a candidate (`law_vs_bylaw`); a higher rank never settles.
- **A federal law earlier than 63/14**: settled. The clause is later, of the same order and rank, and aimed at exactly this case.
- **A federal law later than 63/14**: a candidate (`law_vs_law`). The later and special law and the clause point opposite ways (BIH-1600).

## A collective agreement against a law

An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law (`rank` `bylaw`).
Decided in MH-1070 on the Kanton Sarajevo police agreement (BIH-1543 to 1546):

- **Its own clause for the most favourable right** does not settle a clash with a law: the clause stands in the lower act. Čl. 19 of the Zakon o radu
  lets an agreement give more than **that** law only; another law needs its own clause (as the USK police law has, BIH-0392).
- **A clause of the law** that agreements apply 'ukoliko nije drugačije određeno ovim zakonom' names the norm to apply. For an agreement made for the
  very persons that law governs it is read like čl. 113 above: the lower rule stays a finding. Prove the other reading (an exception) as a control.
- **Where the law's figure is a minimum**, or the law gives more than the agreement, nothing collides.
