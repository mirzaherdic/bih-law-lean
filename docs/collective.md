# Joint compliance beyond pairwise conflicts (MH-352, experimental)

The project proves conflicts between **two** norms (`GenuineConflict a b`, `BihLaw/Defeasible.lean`).
Lexifina's kernel is pairwise in the same way: its `Law.Consistent` asks that no two outcomes a law
gives in one case clash. A pairwise check cannot see a set of duties every two of which can be met
while all of them together cannot. The standard example: three rules each give a different recipient at
least 40 % of one fund. Any two take 80 % and can be met; all three take 120 %, which no division of
the fund meets.

This pilot defines joint compliance, links it to the pairwise notions, proves the example and its
controls on a fictional act, and records what it decides. **No finding, finding kind or schema field
uses it**; nothing here certifies anything.

## What was built

| File | Content |
|---|---|
| `BihLaw/Collective.lean` | The predicates and their links to the pairwise model (below). |
| `BihLaw/Patterns/Shares.lean` | Arithmetic template: floors on the parts of one finite whole. |
| `BihLaw/CollectiveDemo.lean` | Fictional controls ("DEMO Law on Cultural Funds"). |

### Predicates (`BihLaw.Collective`)

For a situation `s` and a finite list `ns` of `Norm`s:

| Name | Meaning |
|---|---|
| `Governs ns s n` | `n` is in the list and governs `s`: its conditions hold and **no exception** does (`Norm.applies`). |
| `Honours n s c` | what `n` asks of one course of conduct `c`: a duty, that `c` complies; a permission asks nothing. |
| `JointlyCompliable ns s` | one course of conduct honours every governing norm. `JointConflictAt`: none does. |
| `Unsettled ns s` | no governing norm is `Settled` over another (*lex specialis*, *posterior*, express clause). |
| `GenuineJointConflictAt ns s` | `JointConflictAt` and `Unsettled`: the analogue of `GenuineConflictAt`. |
| `PairwiseCompliable ns s` | every two governing norms can be honoured together. |
| `BeyondPairwise ns s` | `GenuineJointConflictAt` and `PairwiseCompliable`: what a pairwise check misses. |
| `PermissionBlocked ns s p` | a governing permission allows conduct the governing norms together forbid. |

Links proved:

- **Pairs are unchanged.** For two different duties, `GenuineJointConflictAt [a, b] s` ↔
  `GenuineConflictAt a b s` (`genuine_of_pair`, `pair_of_genuine`). Two governing duties that clash make
  every list holding them jointly impossible and not pairwise-compliable (`jointConflict_of_clash`).
- **Joint implies pairwise** (`pairwiseCompliable_of_jointly`), so `BeyondPairwise` is exactly the gap.
- **Permissions add no case beyond pairs.** The project reads a permission as making every conduct it
  allows lawful (`Deontic.Clash`). Under that reading, a permission blocked by the duties together already
  clashes with one of them (`permissionBlocked_pairwise`, converse `permissionBlocked_of_clash`). Only
  the duties' joint satisfiability is new.
- **Exceptions** work as in the pairwise case: a defeated norm does not govern (`not_governs_of_defeated`).

### Priority: why "no settled pair" and not "drop the settled norm"

The obvious alternative was to drop every norm another governing norm is `Settled` over and test the rest.
It was not taken. `Settled` compares conditions (`scope`), not subject matter. A special rule about one
recipient ("in an emergency year, theatres at least 10 %") is strictly narrower than the general rules
about the *other* recipients too. Dropping those would wrongly call the set compliable. `GenuineJointConflictAt`
therefore asks that no governing norm be settled over another at all. That choice is conservative: a
priority relation anywhere in the set stops the conflict from being reported, and never creates one
(`not_genuineJoint_of_settled`). A session that meets such a case states the reading separately: which
norm gives way, and the joint test on the rest (`specialis_rest_compliable` shows the shape).

### Arithmetic template (`BihLaw.Patterns.Shares`)

- `floors_compliable_iff`: floors on the parts of a whole `W` can all be met **exactly when they add up
  to at most `W`**; `floors_pair_iff` is the two-floor case.
- `minPart p W` (`p` % of `W` rounded up) with `le_part_iff`: in fening, a floor "najmanje p %" of an
  amount is met by `x` exactly when `x ≥ minPart p W`. A joint test on amounts adds the rounded floors,
  not the percentages (`rounding_matters`: 40 %, 40 % and 10 % of one fening cannot be met together).

### Controls (`BihLaw.CollectiveDemo`, fictional)

| Control | Theorem | Result |
|---|---|---|
| Three 40 % floors of the culture fund | `beyond_pairwise`, `joint_conflict` | genuine joint conflict, every pair compliable |
| The pairwise model on the same norms | `pairwise_model_silent` | no `GenuineConflictAt` between any two, in any situation |
| Repaired to 30 % each | `repaired_compliable` | compliable in every situation |
| One floor on another fund (sport) | `different_funds` | compliable in every situation: a rule on another whole does not govern |
| Exception "not in an emergency year" on Art. 4 | `exception_removes`, `exception_keeps` | compliable in emergency years, conflict in others |
| Special rule Art. 5 over Art. 2 | `specialis_not_genuine`, `specialis_rest_compliable`, `specialis_other_years` | joint conflict in emergency years but not genuine; genuine in other years |

Every assumption is stated in the demo's header and comes from the fictional act or from arithmetic.
The finite whole is the conduct type's bound (`Split.within`: parts add up to at most 10 000 basis
points), not a rule. Which whole a rule governs is part of its conditions (`Plan.fund`). All proofs use
`decide`, `omega`, `simp` and the template; the audit (`scripts/audit/run.py`) finds only the three
standard axioms.

## Lexifina

At the pinned commit (`docs/lexifina.md`), upstream `Logic/Kernel/Comply.lean` (read, not vendored)
defines `Law.Compliable`: in every case, one world meets every outcome the law gives. That is joint, like
`JointlyCompliable`, but upstream uses it only one way (`consistent_of_compliable`: compliable implies
pairwise consistent). For limits on one number it proves the converse too: pairwise agreement is enough
on the line (Helly's theorem in one dimension). Parts of one whole are several numbers tied by a sum, so
that argument does not carry over. The 40 % example is the smallest case where it fails. Nothing was vendored
for this pilot.

## Decisions

**Tractability.**

- The predicates are general: any conduct type, any duties. In general, deciding joint compliance is
  as hard as the conduct constraints are. There is no decision procedure, and this pilot adds no solver
  (no SMT).
- Floors on the disjoint parts of one whole are decided by one sum (`floors_compliable_iff`), linear in
  the number of rules. Pairwise checks cost a sum per pair and can pass while the joint test fails.
  Mixed floors and ceilings on the parts, or a whole that must be used up exactly, are still linear
  arithmetic: `omega` proves a fixed instance, and a template can be added when a corpus case needs it.
- Exhaustive enumeration (`BihLaw.Search`) lists **situations**, not conduct. A split of a fund in basis
  points has about 1.7 × 10¹¹ values for three parts, so enumerating conduct is not the route. Templates are.
- Not covered: overlapping parts (the FBiH and RS bank decisions ask that at least 40 % of a variable
  remuneration be deferred and at least 50 % be paid in instruments; one KM can be both, so these are
  not parts of a sum); floors that depend on other parts; wholes that change with the conduct.

**Corpus pilot: warranted, but narrow.** A regex scan of every `articles.jsonl` (2026-12-16) found 111
percentage floors ("najmanje / ne manje od N %") in 36 acts. Most are thresholds in a condition
(representative unions, qualified holdings, related persons), single floors (reserve funds, wage
compensation), or overlapping parts. None is a duty in a fund-allocation set like the example. The
shape that does recur is the **composition of one body** set by several provisions, sometimes across a
state framework law and an entity or Brčko law. Examples: the senate of an RS university (Zakon o visokom
obrazovanju čl. 53 st. 3 lists its members by office; st. 5 asks at least 15 % students), university
senates under the state framework law (čl. 16) and the Brčko law (čl. 52 st. 2), and the governments
under the FBiH Constitution čl. IV.B.4 and the RS Constitution čl. 92. Whether any of these is jointly
impossible was **not** examined here: no legal reading was made. That is the continuation (filed in
MH-364).

**Recording.** The finding schema has no aggregate kind and no cross-check contract for a list of norms.
A joint conflict found in the corpus is not recorded as a finding until (1) a kind is added (for example
`joint_conflict`, with `norms` of three or more and the proof predicate `GenuineJointConflictAt`), (2)
`docs/method.md` describes what the second session formalizes blind (the same list of provisions; its
own situation, conduct and whole), and (3) `scripts/check_findings.py` accepts it. Until then a pilot
reports joint conflicts in its PR and `docs/progress.md` only, with no `BIH-` id.
