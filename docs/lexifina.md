# Lexifina upstream: pin and Lean compatibility (MH-343)

Decision record for reusing the jurisdiction-independent `Logic` library of Lexifina's
`lean-us-law` in this project. Later Lexifina issues (MH-347, MH-348, MH-350, MH-351, …)
follow it.

## Source

| | |
|---|---|
| Repository | <https://github.com/lexifina/lean-us-law> |
| Pinned commit | `07d1dc154aefdea4e156a0fdb794ed8ac71d43cc` (2026-12-10, "Logical errors in Lean") |
| Upstream toolchain | `leanprover/lean4:v4.35.0` (`lean-toolchain`) |
| Lake configuration | `lakefile.toml`, libraries `UsLaw`, `States`, `Godel`, `Logic`; **no package dependencies** (no Mathlib; `lake-manifest.json` lists none) |
| Licence | CC0 1.0 Universal (`LICENSE`, copied to `vendor/lexifina/LICENSE`) |

Only the `Logic` library is of interest. Its dependency closure is small and self-contained:
`Logic/Kernel/Law.lean` imports nothing; every other `Logic/Kernel` and `Logic/Schemes` module imports
only `Logic.Kernel.*` (13 Kernel modules and 7 Schemes modules, 2 178 lines). No module in that closure
declares an `axiom` or uses `sorry`, `admit` or `native_decide`. The rest of the repository (the US
corpus, `UsLaw`, `States`, `Godel`, `Logic/Faults`, generated findings, `data/`, `results/`) is not
taken.

## Compatibility test

Done in a scratch Lake project on this project's toolchain, `leanprover/lean4:v4.15.0`, with the 20
modules of `Logic/Kernel` and `Logic/Schemes` at the pinned commit:

- 16 modules compile unchanged: Kernel `Law`, `Norm`, `Sound`, `Resolution`, `Comply`, `Time`,
  `Amend`, `Unify`, `Reading`; all 7 Schemes.
- 4 fail: `Search`, `Refine`, `Measure`, `Grid` (and only because of `Search` for the last two). The
  cause is one core-library change between 4.15 and 4.35: `List.mem_map_of_mem` and
  `List.not_mem_nil` took their first argument explicitly in 4.15 and implicitly later.
- With that adaptation (16 lines in 4 files, no proof changed otherwise) all 20 modules build on
  4.15.0. Replace, in those files only:
  - `List.mem_map_of_mem h` → `List.mem_map_of_mem _ h`
  - `exact List.not_mem_nil this` → `exact List.not_mem_nil _ this`
- Axioms after adaptation: `Logic.Contradiction.inconsistent` depends on none;
  `Logic.DLaw.consistent_iff` (Search) on `propext`, `Classical.choice`, `Quot.sound` only, the
  same standard axioms the BiH proofs use.

## Decision

**Stay on Lean 4.15.0 and adapt the vendored modules; no toolchain upgrade.** The closure is
small and the adaptation is mechanical, so an upgrade (twenty minor versions of core changes
under every BiH proof) buys nothing now. Revisit only if a module needed later fails
on 4.15 for a reason that is not a local, mechanical fix; then test BiH on the upstream toolchain in
its own issue first.

How the code is taken:

- Vendored files live in `vendor/lexifina/` under their upstream module names (`Logic.Kernel.*`,
  namespace `Logic`), so upstream `import` lines work unchanged and each file can be diffed against
  the pinned commit. Lake library `Logic` (`srcDir := "vendor/lexifina"`, every submodule of `Logic`).
- `BihLaw.Core` and `BihLaw.Defeasible` do **not** import `Logic` and stay the proof base of
  findings; a finding is certified only by its `GenuineConflict` theorems and the cross-check, never
  by a Lexifina structure alone. Code that bridges the two lives in BiH's own modules: since MH-348,
  `BihLaw.Search` imports `Logic.Kernel.Search` (see "Finite-case search" below), and since MH-351
  `BihLaw.Threshold` imports `Logic.Kernel.Grid` ("Threshold-grid search").
- `vendor/LexifinaCompat.lean` (library `LexifinaCompat`) imports `BihLaw` and `Logic.Kernel.Law`
  together, so a name clash or toolchain break fails `lake build`. Its example is fictional (two rules
  giving 8 and 15 days, and a one-rule repaired control) and says nothing about any BiH law. Since MH-350 it also imports `Logic.Schemes.Boundary` and
  `Logic.Schemes.Figures` and proves that the BiH numerical templates (`BihLaw/Patterns/Numeric.lean`,
  `docs/patterns.md`), which were adapted from them and are stated over `BihLaw.Norm`, agree with them
  (the same values covered by closed and strict splits; colliding class rules give upstream's
  `Figures` contradiction).
- The proof integrity audit (MH-344, `docs/method/formalizing.md` "Proof integrity") covers the vendored code:
  the source scan (`scripts/audit/scan.py`, from `run.py` and `check_findings.py`) reads `vendor/` as
  well as `BihLaw/`, and the environment audit checks every declaration of the `Logic` and
  `LexifinaCompat` modules too (`AUDITED_MODULES` in `scripts/audit/run.py`): standard axioms only.
- Every added or adapted file is listed below with its upstream path and change.

## Vendored files

| File | Upstream path at the pinned commit | Git blob | Change |
|---|---|---|---|
| `vendor/lexifina/Logic/Kernel/Law.lean` | `Logic/Kernel/Law.lean` | `22a9c79f381c4bec879db00cd78444429e1cca63` | none (byte-identical) |
| `vendor/lexifina/LICENSE` | `LICENSE` | `0e259d42c996742e9e3cba14c677129b2c1b6311` | none |
| `vendor/lexifina/Logic/Kernel/Search.lean` | `Logic/Kernel/Search.lean` | upstream `41d839a797f62119037e05733b74e438fde34b49`, here `930889f8a052d85d72dfd188f43ce0ce1bcdc068` | adapted (MH-348): `List.mem_map_of_mem _` (3 calls on 2 lines), `List.not_mem_nil _` (2 lines); nothing else |
| `vendor/lexifina/Logic/Schemes/Boundary.lean` | `Logic/Schemes/Boundary.lean` | `14934b719bb192b2ffda211e9c65d451bfac6b8d` | none (byte-identical; MH-350) |
| `vendor/lexifina/Logic/Schemes/Figures.lean` | `Logic/Schemes/Figures.lean` | `7195b957dfbf1326b191e31582ce44b493539387` | none (byte-identical; MH-350) |
| `vendor/lexifina/Logic/Schemes/Definitions.lean` | `Logic/Schemes/Definitions.lean` | `2cd339ef7e5f74e71238069c4feda89607d95cf1` | none (byte-identical; MH-349) |
| `vendor/lexifina/Logic/Kernel/Measure.lean` | `Logic/Kernel/Measure.lean` | upstream `91a032a67977cd47ed3f09cb7112532788b63584`, here `d2bae21e76717955b26bef9078afcd2f602d0917` | adapted (MH-351): `List.mem_map_of_mem _` (1 line), `List.not_mem_nil _` (2 lines); nothing else |
| `vendor/lexifina/Logic/Kernel/Grid.lean` | `Logic/Kernel/Grid.lean` | upstream `fc7829596c15e59d6d50eb5ddc06b7abca9e68e2`, here `8c5eacb8f7cf65dea8e9c33a55d05c2ab47ffe17` | adapted (MH-351): `List.mem_map_of_mem _` (4 lines), `List.not_mem_nil _` (2 lines); nothing else |

Check: `git hash-object <file>` equals the blob above (for an adapted file, the second blob; undo the
listed replacements to get the upstream one), and upstream
`git rev-parse 07d1dc15:<upstream path>` gives the same.

To add a module later: copy it from the pinned commit into `vendor/lexifina/` with its imports' closure,
apply the adaptation above if it fails, add a row here (with "adapted: …" when changed), and run the
checks. Moving to a newer upstream commit is its own issue: re-run the compatibility test and update
the pin and every row.

## Finite-case search (MH-348)

`BihLaw/Search.lean` (namespace `BihLaw.Search`) builds on the vendored `Logic.Kernel.Search`:

- `Enumeration` / `DomainEnumeration`: a list with a proof that it holds every situation (of the type,
  or of a domain); `Enumeration.bool`, `.prod`, `.map` build them for yes/no features.
- On any `Logic.DLaw`: `overlap_sound`, `gap_of_mem` (sound on any list); `consistent_iff`,
  `complete_iff`, `dead_iff` (complete only over an enumeration).
- Adapter `FixingNorm` (a BiH `Norm` fixing one value, with a test equal to `Norm.applies`, exceptions
  included) → `Logic.DRule`; `collisions`, `report`, `uncovered`, `unreachable` with `collide_of_mem`,
  `sound`, `mem_of_collide`, `noCollision_iff`, `uncovered_sound`, `covered_iff`, `unreachable_iff`.
- Adapter `MixedNorm` (MH-369): a value-fixing duty or a permission allowing one value (`Stance`), with
  `MixedNorm.clash_iff` (the clash test is `Deontic.Clash`), `collisions`, `report`, `collide_of_mem`,
  `sound`, `mem_of_collide`, `noCollision_iff`, `not_collide_of_permissions`; `FixingNorm.toMixed`,
  `Candidate.ofMixedMem`. Gaps and unreachable norms do not depend on the deontic and stay on `FixingNorm`.
- Bridge: `Candidate` (a raw `Collide`), `Candidate.genuine` (needs `¬ Settled` both ways),
  `not_genuineConflict_of_settled`.

`BihLaw/SearchDemo.lean` holds the fictional controls: a genuine law/rulebook conflict found by the search
(and `Prevails` for the law), a specialis collision proved settled, an exception that leaves the search
empty over all situations, a sample that skips a situation (no collision found, a live norm listed as
unreachable), uncovered situations on an explicit domain, and an unreachable norm. No corpus-wide search
and no finding uses the search yet; `docs/method/search-tools.md` "Finite-case search" gives the rules.

## Adapted ideas (not vendored)

`BihLaw/Temporal.lean` (MH-347) takes two ideas from the pinned commit and rewrites them for
`BihLaw.Defeasible`, importing nothing from `Logic`:

| Upstream file | Git blob | Idea taken | Where |
|---|---|---|---|
| `Logic/Kernel/Time.lean` | `c7f52700f321c7e9dfdc89f5e614146fe9ec8683` | a rule carries the day it takes effect and the first day it no longer applies (`Versioned.inForce`); a fault is a fault of the law at a date (`VLaw.onDay`) | `Validity`, `Temporal`, `Norm.dated` |
| `Logic/Kernel/Amend.lean` | `7c345a319828d03636a71a43e2bb120b64244187` | a repeal only removes rules, so it cannot create a contradiction (`consistent_of_sub`) | `not_genuine_of_endsBefore`: a norm that has ended collides with nothing |

Differences: dates are calendar `Date`s ordered by `YYYYMMDD` (proved lexicographic), not bare `Nat`
days; entry into force and the first day of application are separate; a bound may be unknown (an
`OpenTerm`, so nothing is proved from it); priority is BiH's (`PrevailsBy`, unchanged by dating), not
upstream's `prevailing` by rank.

## Definition circles (MH-349)

Lexifina's `tools/defs.py` (not vendored: it reads the US Code's layout) finds two "means" definitions of one term
with nested scopes. `scripts/corpus/definitions.py` adapts the idea to the BiH corpus and goes further: every
definition of a domain's acts keyed by legal order, act, article, scope and version, the uses between them (resolved
by explicit article references first, never across legal orders), strongly connected components, and a triage of
each cycle after the schemes of `Logic/Schemes/Definitions.lean` (`restriction`, `exclusion`, `inclusion`,
`excludingRestriction`, `selfDenial`, `self`). The pilot on procurement and concessions and its review are in
`documentation/definitions/mh-349-pilot.md`.

`Logic.Schemes.Definitions` is vendored unchanged (it imports only `Logic.Kernel.Law` and builds on 4.15.0).
`BihLaw/Definitions.lean` (MH-363) makes this the proof predicate of `definition_defect`: a `DefinitionSet` of
sourced, quoted definitions (several per term allowed) turned into one `Logic.Defs` (`toDefs`, `satisfied_iff`),
`DefinitionUnsatisfiable` (a `Logic.Paradox`), `DefinitionIndeterminate` (a `Logic.Circular`), the reading each
result rests on (`Reading`), and the inductive reading (`LeastMeaning`, `NoLeastMeaning`), which upstream does not
model. `BihLaw/DefinitionsDemo.lean` (fictional) holds the controls, with `Defs.Determined` for each repaired set or
other reading (`docs/method/defects.md` "Defects other than conflicts").

## Joint compliance (MH-352)

`BihLaw/Collective.lean` adds joint compliance of a list of norms, which neither the BiH pairwise model
nor upstream's `Law.Consistent` covers. Upstream `Logic/Kernel/Comply.lean` (`Law.Compliable`) was read at
the pinned commit for comparison and not vendored. `docs/collective.md` gives the comparison.

## Threshold-grid search (MH-351)

`BihLaw/Threshold.lean` (namespace `BihLaw.Threshold`) builds on the vendored `Logic.Kernel.Grid`
(`GCond`, `grid`, `repv`, `take_repv_mem`, `GCond.eval_repv`/`eval_congr`) for amounts, dates and counts
compared with constant thresholds, over any number of measures:

- Surface grammar `Condition` (endpoints `lt`/`le`/`gt`/`ge`/`eq`, the threshold's unit; unsupported atoms
  for measure-vs-measure, computed values and open terms) compiled to `GCond`, proved faithful
  (`Condition.eval_compile`); `Unsupported` lists why a schedule gets no result.
- `checkOverlaps` / `checkGaps` search the grid of the deduplicated thresholds, after computing its size
  (`gridSize`, proved equal to the grid's length, `length_grid`) and refusing it above a bound (`tooLarge`).
  `checkOverlaps_none`/`checkGaps_none` give the property for every value, `checkOverlaps_found`/
  `checkGaps_found` prove each counterexample. The proofs restate upstream's `GLaw.consistent_iff`/
  `complete_iff` for a threshold list containing the law's (here the deduplicated one).
- `Outcomes.exact`, `Outcomes.bounds` (`Bound.clash_iff`); adapter `ThresholdNorm` (exceptions included) with
  `noCollision` and `collide_of_found` into `Collide`, then `BihLaw.Search.Candidate`.
- Permissions (MH-369): `PermOutcomes` (outcomes with `escapes`: some conduct one allows that the other
  does not), `PermOutcomes.exact`, `PermOutcomes.bounds` (`Bound.escapes_iff`); `PermissionNorm` and
  `MixedThresholdNorm` (`ThresholdNorm.toMixed`, `PermissionNorm.toMixed`), `mixedSchedule` over
  `Stance × Out` with `PermOutcomes.clashS` proved to be `Deontic.Clash` (`clashS_iff`), and
  `MixedThresholdNorm.collide_iff`, `noCollision`, `collide_of_found`, `not_collide_of_permissions`.

`BihLaw/ThresholdDemo.lean` holds the fictional controls; `docs/method/search-tools.md` "Threshold-grid search" the rules.

## Reproduce

```bash
export PATH="$HOME/.elan/bin:$PATH"
rm -rf .lake && lake build      # builds BihLaw, Logic and LexifinaCompat on 4.15.0
python3 scripts/audit/run.py
python3 scripts/check_findings.py
```

## Benchmark against existing findings (MH-354)

`BihLaw/Benchmark/` re-encodes six findings (BIH-0075, 0057, 0124, 0076 certified; BIH-0015, 0084
rejected) from the corpus text into the threshold grid and the finite-case search, without their
existing modules, and states each search answer as a theorem. Sample in `scripts/benchmark/cases.json`,
measurements by `scripts/benchmark/run.py`, results and the go/no-go in
`documentation/benchmark/mh-354.md`: 3 of 4 known defects found (BIH-0057 unsupported: computed
outcome), 2 certified through the adapters (BIH-0124 not: the adapters take duties only, MH-369), both
rejected cases found as raw collisions and proved `Settled`. Go for the narrow MH-355 pilot on fee and
threshold schedules under the rollout conditions listed there; no corpus-wide run.

## Deterministic discovery pilot (MH-355)

`BihLaw/Discovery/Core.lean` adds grid probes on top of `BihLaw.Threshold`: a rule no value reaches
(`unreachable_of_none`), one condition implying another for every value (`implies_of_none`, hence *lex specialis*
via `moreSpecific_of_grid`), and a non-inclusion witness (`not_moreSpecific_of_witness`). `scripts/discovery/run.py`
turns evidence-linked JSON schedules into generated modules (`BihLaw/Discovery/Zjn108.lean`, `Zjn93`, `Zjn87`) whose
answers are `decide` theorems. On three ZJN schedules: BIH-0075 found and carried to `GenuineConflictAt`, BIH-0084
found and `Settled`, čl. 93 st. 7–8 free of overlaps and gaps, controls behave; no new candidate. Report and decision:
`documentation/discovery/mh-355.md`.

### Finite features (MH-374)

Yes/no flags and small categories enter as fields of a finite type `F`, never as measures: `FRule` (a rule whose
conditions are alternatives, each a test on `F` and a threshold condition), `FSchedule.at f` (the threshold schedule
under one assignment), and over an `Enumeration F` the answers hold for every assignment and value
(`FSchedule.consistent_of_none`, `complete_of_none`, `unreachable_of_none'`, `implies_of_none'`; every `found` entry
real: `collide_of_found'`, `gap_of_found'`). `fnorm` is a BiH duty whose exceptions written elsewhere are feature tests
(`fnorm_applies_iff`, `fcollide_iff`, `apart_of_none`, `fmoreSpecific`). The fictional control is
`BihLaw/Discovery/FeatureDemo.lean`. Re-run on the three ZJN schedules with čl. 108 st. 5, the authority category of
čl. 93 st. 7 and works in čl. 87 st. 2: no new candidate (`documentation/discovery/mh-374.md`).

## Rollout 1: applicable analysis in every sweep (MH-506)

The pilots above (MH-343 to MH-355 and their follow-ups MH-357, MH-363, MH-369, MH-374, MH-383, MH-387, MH-394) are
now part of every candidate search: the session screens its acts for each technique (finite cases; thresholds,
permissions, sets and shares; dead rules; impossible duties; definitions; gaps; temporal scope; joint compliance)
next to the ordinary reading, and writes an applicable-analysis record (`documentation/screening/`,
`docs/method/candidates.md` "Applicable analysis in every candidate search", checked by `scripts/screening/check.py`). The
record tells `unsupported`, `not_applicable`, `deferred` and `searched_no_defect` apart; tool hits enter the usual
certification and blind cross-check. The replay on the state Zakon o javnim nabavkama is
`documentation/screening/mh-506.json`. Later rollout issues add the per-act ledger (MH-507), bulk runs (MH-508),
the retrospective sweep (MH-509) and maintenance (MH-510).

## Rollout 2: the per-act coverage ledger (MH-507)

`scripts/ledger/ledger.py` derives `documentation/ledger/` (one row per corpus act, one status per technique, with
provisions, input fingerprints, evidence and result counts; stale when the act changes) from the applicable-analysis
records, the pilot evidence of `documentation/ledger/seed.json` (MH-349, MH-353, MH-366, MH-370, MH-394, each fingerprinted
at its commit) and the corpus. `outstanding.jsonl` is the work queue of MH-508 to MH-510; `documentation/ledger/README.md`
gives the states and rules.

## Rollout 3: bulk triage and supported searches (MH-508)

`scripts/bulk/triage.py` finds, per act, the shapes the tools take (threshold-shaped clauses by article and measure
kind, categories, sets, exceptions, composition rules, definitions) and ranks the open acts of the ledger;
`scripts/bulk/batch.py` runs a bounded, resumable batch: a fresh Lean search of the scope's schedules
(`run.py --search --resume --only …`), `definitions.py`, the joint-compliance pilots, and one report of coverage
outcomes and deduplicated raw leads. Nothing is parsed into a schedule automatically; sessions write schedules from the
text and reread every lead. The representative batch (11 acts, 8 domains, two new schedules on the state Pravilnik o
kontroli i ograničenoj provjeri indirektnih poreza čl. 18) found no new candidate; counted measures (days, persons)
wait for MH-525. `documentation/bulk/README.md`.

## The BiH law repositories (MH-659)

Lexifina also publishes BiH law as git histories (`lexifina/bosnia-and-herzegovina-law`, `bosnia-federation-law`,
`bosnia-republika-srpska-law`, `bosnia-brcko-law` and five cantons). `documentation/lexifina/mh-659.md` compares them
with this corpus, its findings and methods, and covers their licences. `scripts/lexifina/compare_bih.py` repeats the
comparison from local clones: overlap of acts, amending acts in Lexifina's gazette indexes that our `meta.json` does
not name, and laws we lack. No text and no code is taken from them.
