# Method: from articles to certified conflicts

The pipeline has five stages. Each stage writes files in this repository, so every
conclusion can be traced back to the official text.

1. **Corpus**: official texts, split into articles (`corpus/`).
2. **Norm extraction**: each article's norms in a structured form (`corpus/<…>/norms.jsonl`), every paragraph
   and list item linked to a norm or a review record (`scripts/corpus/coverage.py`).
3. **Candidates**: pairs of norms that may conflict, and defects of single provisions
   (`findings/findings.json`, status `candidate`), searched with every technique that applies and recorded in
   the issue's applicable-analysis record (`documentation/screening/`, "Applicable analysis" below).
4. **Formalization**: a Lean theorem proving the conflict between the formal versions
   (`BihLaw/Findings/<Id>.lean`, the finding stays `candidate` with `lean` set), or a rejection with its reason.
5. **Cross-check**: a second formalization made independently, in another session that has not seen the
   first, proves it too (also for the defect kinds with a proof predicate, "Defects other than conflicts") (`BihLaw/Findings/<Id>CrossCheck.lean`, status `certified`). See "Cross-check".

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

## Applicable analysis in every candidate search

Since MH-506 (Lexifina rollout 1) the techniques the Lexifina pilots built (MH-343 to MH-355, MH-357, MH-363,
MH-369, MH-374, MH-383, MH-387, MH-394) are part of every candidate search, not research tracks. A session that
searches for candidates (a domain or canton "Find candidates" stage, a candidate follow-up, a discovery run, a
retrospective sweep) screens its acts for each technique below and writes one **applicable-analysis record**,
`documentation/screening/<issue-id-lower>.json`; `python3 scripts/screening/check.py --new MH-123 <act dir> …`
prints the skeleton with the acts' fingerprints and coverage. This applies to issues already in the queue whatever
their body says.

| Technique | Look for | Tool (supported) | Finding kind |
|---|---|---|---|
| `semantic` | the ordinary pairwise reading of "What counts as a conflict": same addressee and action, compatible conditions, definitions, scope and transitional articles first | reading | `duty_conflict`, `permission_conflict`, `competence`, `inverted_rule` |
| `finite_case` | yes/no features and small categories that sort cases (who, which body, which kind) | `BihLaw/Search.lean`, discovery `features` | conflicts (`gap`, `dead_rule` after reading) |
| `threshold_grid` | amounts, dates, counts and percentages against constant thresholds; **permissions**, **sets** of conducts, **shares** of a measure, exceptions written elsewhere | `scripts/discovery/run.py` schedules, `BihLaw/Threshold.lean` | conflicts (`gap`, `dead_rule` after reading) |
| `dead_rule` | conditions joined so they can never hold together ('i' against 'ili', a cross-reference to a paragraph that cannot apply) | reading, `BihLaw/Defects.lean` | `dead_rule` |
| `impossible_duty` | a duty some situation in its scope cannot meet (a document issued only later, a time limit already past) | reading, `BihLaw/Defects.lean` | `impossible_duty` |
| `definition_defect` | definitions of one term in one scope that no meaning satisfies or that several do | `scripts/corpus/definitions.py`, then reading | `definition_defect` |
| `gap` | a situation of the act's **express** domain no norm gives an outcome for | reading, `checkGaps` on a schedule's domain | `gap` (candidate only) |
| `temporal_scope` | norms that may not govern at the same time: a replaced act, a later date of application, a transitional clause | `BihLaw/Temporal.lean`, generated validity modules | conflicts, or rejections by `not_genuine_of_endsBefore` |
| `joint_compliance` | several duties on parts of one whole (quotas, shares, composition rules) that can be met in pairs but not all together | `BihLaw/Collective.lean`, `BihLaw/Patterns/Shares.lean` (experimental) | none: report as `docs/collective.md` says |

Each technique gets one or more entries, each with its `provisions` and a `note`, in one of five states:

- `found`: searched, and the search produced candidates: `findings` (added in this issue, `found_in` = the issue)
  or `related` (already recorded; a duplicate is not added again).
- `searched_no_defect`: searched, nothing found. For `finite_case`, `threshold_grid` and `joint_compliance` the
  search is the tool's, on an **evidence-linked representation**: `evidence` cites the schedule
  (`scripts/discovery/schedules/<id>.json`, every field checked against `corpus/` by `run.py`) or the Lean module
  the answers are theorems of, and `command` the run (`run.py --search`, not `--check`). For `definition_defect`
  `command` lists the `definitions.py` run and the note says how its questions were answered. The other techniques
  are searched by reading; the note says what was read.
- `not_applicable`: the acts hold no material of that shape (no amounts, no definitions, one version with one set
  of dates); say why.
- `unsupported`: the material is there but no tool here takes it (a computed value, a measure against a measure,
  an open term, shares of two measures, a predicate with no proof shape). Not searched, so it is never reported as
  "no defect"; formalize it by hand when it matters, or leave it recorded.
- `deferred`: not done in this issue; `issue` names the issue that will do it (file one if none covers it).

Partial coverage is written as several entries of one technique (the schedules searched; the provisions
`unsupported`; the rest `deferred`). Rules:

- The ordinary reading is never replaced: `semantic` is searched (or deferred), whatever the tools found. Tools
  only add searches; a technique without a tool is still screened by reading. Most legal text cannot be put on a
  grid or a finite type, and a record never claims it can: an entry covers the provisions it names and no more.
- A tool's raw hit is a lead, not a finding: reread the articles, then add it to `findings.json` as `candidate`
  (with all fields) or drop it with a reason in the note. Candidates go through the usual certify batch and the
  blind cross-check ("Cross-check"); kinds without a proof predicate (`gap`, `inverted_rule`, `competence`, a joint
  conflict) stay candidates and cannot be certified (`scripts/check_findings.py`).
- Mechanical errors (wrong references, `findings/lint.json`, "Mechanical errors") are not findings and are never
  listed in a record; a lint run belongs to the ingest stage.
- Extraction comes first: each act of the record has `norms.jsonl`, and the record carries its subdivision
  coverage (`coverage.py`); unread or ambiguous units need a `coverage_note` saying what was not searched.
- `python3 scripts/screening/check.py` (CI) checks every record: every technique present with a known state,
  provisions, notes, issues for deferrals, evidence that exists, tool artifacts for tool searches, findings that
  exist with a kind the technique can produce, no lint ids, and coverage numbers that match while the acts'
  fingerprint is current (a changed act makes the record **stale**, a warning). Every finding found on or after
  2026-12-19 must be listed under `findings` in the record of its `found_in` issue. The check **never searches**:
  a green check, like `run.py --check`, says the record and the stored answers are consistent, not that a fresh
  search was run. The search is the session's work.
- `documentation/screening/README.md` describes the record and the replay that shows the path end to end
  (`mh-506.json`, the state Zakon o javnim nabavkama); `scripts/screening/fixtures/` holds the fictional fixture
  and the negative controls (`scripts/screening/test_screening.py`).

**The coverage ledger (MH-507).** `documentation/ledger/` holds one row per act in `corpus/` and one status per
technique (the nine above and `amendment_regression`), derived by `python3 scripts/ledger/ledger.py` from the records,
the pre-rollout pilot evidence in `documentation/ledger/seed.json` and the corpus itself (`documentation/ledger/README.md`).
Entry states are `pending`, `searched`, `not_applicable`, `unsupported`, `blocked`; each entry carries its provisions,
issue, date, the act's fingerprint and version, evidence and result counts, and becomes **stale** when the act changes.
After writing its record, a session rebuilds the ledger and commits it (CI runs `ledger.py --check`); a session that
changes an act rebuilds it too. Mark an entry `whole_act: true` only when it covers every provision of its acts; name a
subset of the record's acts with `acts`, and the issues whose entries it closes with `replaces`. Bulk and retrospective
runs take their work from `documentation/ledger/outstanding.jsonl` (`ledger.py --outstanding`), not from one issue per
act or provision.

**Bulk runs (MH-508).** `scripts/bulk/batch.py` runs a batch (`documentation/bulk/<id>/batch.json`: acts listed or
selected from `outstanding.jsonl`, a budget). It triages the acts (`scripts/bulk/triage.py`: threshold-shaped clauses
grouped per article and measure kind, categories, sets, exceptions, composition rules, definitions). It searches every
discovery schedule of the scope fresh (`run.py --search --resume --only …`), runs `definitions.py`, reports the
joint-compliance pilots, and writes coverage outcomes, one deduplicated list of raw leads and a report. A rerun on
unchanged input does no work (`state.json` keys each step by its inputs); `batch.py check` (CI) never searches. A
triage group is a lead, never a search; the batch writes no schedule, finding or record. The session writes schedules
for the eligible groups, rereads the leads, does the techniques without a tool (`semantic`, `impossible_duty`, `gap`,
`temporal_scope`, the reading of `dead_rule`) and writes the record (`batch.py record` prints a draft). How the
runner reaches that step, the limits and the MH-508 batch are in `documentation/bulk/README.md`.

**Retrospective sweep (MH-509).** The processed corpus is rechecked with these techniques once, as bulk work over a
frozen snapshot (`documentation/bulk/mh-509/retro/`, `scripts/bulk/retro.py`): an act and technique is done once unless
its ledger entry is stale; new candidates go to ordinary certify batches; a finding's conclusion changes only on
evidence from the text. The ordinary reading of acts an earlier domain stage searched is not redone wholesale (it is not
recorded per provision, so the ledger keeps `semantic` pending there); the enhanced techniques reopen it where they
find a lead. The work left is owned by three bulk continuations (MH-531 to MH-533), never by one issue per act.

## Formalizing a candidate

One module per finding: `BihLaw/Findings/Bih0007.lean` for `BIH-0007`, namespace
`BihLaw.Findings.Bih0007`, imported from `BihLaw/Findings.lean`.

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
it shows which article removes the case.

**Priority data.** Each `Norm` carries what the four rules need:

| Rule | Prevails | Data |
|---|---|---|
| `specialis` | the norm whose `scope` is strictly narrower, same legal order and rank | `scope` |
| `posterior` | the norm of the later act, same legal order and rank, different acts | `enacted` (`YYYYMMDD` the act entered into force) |
| `superior` | the higher rank in one legal order; the BiH Constitution over entity and cantonal law (čl. III st. 3 tač. b, built in); a norm a constitution gives priority across orders | `source.rank`, `outranks` (e.g. the Convention and its protocols, čl. II st. 2) |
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
- `specialis` compares `scope`s as written in Lean, so a restriction you add to one norm only to
  keep the model small (a case left unmodelled) can make it look special. Put such restrictions in
  the situation type, or in both norms alike.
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

**Finite-case search (MH-348).** Where the situations a group of norms distinguishes can be listed
(yes/no features, a few categories), `BihLaw/Search.lean` (on Lexifina's `Logic.Kernel.Search`,
`docs/lexifina.md`) searches them for overlaps (two norms govern a situation and fix different values),
situations of an explicitly given domain no norm governs, and norms no situation reaches. Norms enter as
`FixingNorm`: a `Norm` that fixes one value, with a `Bool` test proved equal to `Norm.applies`, so
exceptions are applied before the search. Rules for using it:

- Every entry is sound on any list (`collide_of_mem`, `sound`, `uncovered_sound`). An empty result, or
  a norm listed as unreachable, proves something only over an `Enumeration` (a list with a proof that it
  holds every situation: `noCollision_iff`, `covered_iff`, `unreachable_iff`). Never present a search
  over a sample as exhaustive.
- A search entry is a `Candidate` (a raw `Collide`), not a finding. Certification still proves
  `GenuineConflict` with `¬ Settled` both ways (`Candidate.genuine`); a pair settled by specialis,
  posterior or an express clause has no genuine conflict anywhere (`not_genuineConflict_of_settled`).
  A collision only `superior` decides stays genuine (subordinate illegality). The cross-check is unchanged.
- Whether the situation type, the tests and the values say what the articles say is checked as for any
  formal norm; a search result is never a legal conclusion by itself. `FixingNorm` covers value-fixing
  duties; `MixedNorm` (MH-369) also takes permissions that allow one value (a permission clashes with a
  duty where the values differ, never with another permission). Duties with several lawful conducts are
  formalized by hand.
- `unreachable` lists norms that govern no situation, **exceptions included** (`Norm.applies`). That is
  not the `dead_rule` defect kind ("Defects other than conflicts": `∀ s, ¬ n.scope s`, the article's own
  conditions); a norm that only its exceptions empty out is not a `dead_rule`.

`BihLaw/SearchDemo.lean` shows each case on fictional norms, including a sample that skips a situation
and so misses a collision and wrongly lists a norm as unreachable.

**Joint compliance (MH-352, experimental).** Some duties can each be met in pairs but not all together
(three rules each giving at least 40 % of one fund). `BihLaw/Collective.lean` defines this
(`GenuineJointConflictAt`, `BeyondPairwise`) and proves that for two duties it is exactly
`GenuineConflictAt`. `BihLaw/Patterns/Shares.lean` decides floors on the parts of one whole with one sum.
`docs/collective.md` gives the controls and decisions. Its corpus pilot (MH-364,
`BihLaw/Collective/Composition.lean`) found the composition rules of university senates and of the FBiH and
RS Governments jointly compliable. There is no finding kind for a joint conflict yet:
do not record one as a `duty_conflict` of two of its norms, and do not give it a `BIH-` id; report it as
`docs/collective.md` ("Recording") says.

**Threshold-grid search (MH-351).** Where norms sort cases by amounts, dates or counts compared with
constant thresholds (a fee by the value of the claim, a deadline by the number of employees),
`BihLaw/Threshold.lean` (on Lexifina's `Logic.Kernel.Measure`/`Grid`, `docs/lexifina.md`) decides overlaps
and gaps for **every** value by searching a finite grid: per measure, `0` and the thresholds named for it.
Rules for using it:

- Write each condition in the surface grammar `Condition` with the endpoint as the text gives it (`lt`
  "below/manje od", `le` "up to/do", `gt` "above/više od", `ge` "from/od … i više", `eq`) and the threshold's
  unit; `Condition.eval_compile` proves the compiled form means exactly that. Pick an exact whole unit
  (fening, not KM with decimals; calendar day or working day, never one for the other) and say which in
  the measure's `unit`. "Do 1.000 KM" inclusive or not is a reading of the article: quote it.
- A date is a measure in days counted from a fixed epoch (unit e.g. "day since 1.1.2000"), not a `YYYYMMDD`
  number (`BihLaw.Temporal`'s `Date` is for validity windows, not for the grid): `le`/`gt` move the endpoint by one unit, and the day after 20250131 is not 20250132. Counting
  days between dates is the formalizer's work, done once and stated; date arithmetic inside a condition
  ("15 days from service") is `computed`.
- The checks answer `unsupported` (no result) for a measure compared with another measure, a computed
  value or outcome (a percentage, a date plus some days), an open term, a measure that is not whole and
  non-negative (`Scale.dense`, `.signed`), a threshold in another unit than its measure, an undeclared
  measure. Never "fix" such a case by inventing a threshold; formalize it by hand or leave it. One computed
  outcome is taken (MH-387): an upper bound that is a share of a measure ('neće preći 1,5% procijenjene
  vrijednosti ugovora'), as `SBound` with `Lim.share m p q` (rounded down to whole units, which is exact for a
  ceiling: `Lim.share_exact`). Its clash with another bound is a threshold condition (`clashSC`, proved equal
  to the clash at every value by `clashSC_iff`; `share_lt_iff` gives the derived threshold), so the grid of the
  probe holds the derived thresholds and stays exact. Two shares of **one** measure are compared exactly by a
  finite case split (MH-394, `Lim.lt2`/`shareLtShare`: `⌊x·p/q⌋ < ⌊x·p'/q'⌋` never holds for `p/q ≥ p'/q'`, and
  otherwise holds for every `x ≥ ⌈q·q'/(p'q − pq')⌉` and, below that, at the values listed by computation; it is
  not one threshold, `ShareDemo.not_one_threshold`); shares of two different measures stay `unsupported`.
- `none` is verified for every value (`checkOverlaps_none`, `checkGaps_none`); `found` lists concrete
  counterexamples, each proved real (`checkOverlaps_found`, `checkGaps_found`); `tooLarge` means the grid
  (computed before it is built) exceeds the bound (default 100 000 points) and nothing was searched.
- A gap is always relative to the domain passed to `checkGaps`; state that domain from the act's scope
  article, never "all values" by default (`defects` kind `gap`, "Defects other than conflicts").
- Outcomes clash only if no conduct honours both (`Outcomes.exact` for fixed values, `Outcomes.bounds` for
  "at most"/"at least" limits, `Outcomes.oneOf` for "one of these procedures"): two compatible bounds, or two
  lists with a common member, are no conflict.
- For BiH norms use `ThresholdNorm` (its `when` is the article's conditions minus its exceptions, proved
  equal to `Norm.applies`). A grid entry is a `Collide` (`collide_of_found`) and so only a `Candidate`:
  certification still proves `GenuineConflict` with `¬ Settled` both ways, and the cross-check is unchanged.
- Permissions (MH-369): a mixed list of duties (`ThresholdNorm.toMixed`) and permissions (`PermissionNorm`)
  goes through `mixedSchedule` on `PermOutcomes` (`.exact`, `.bounds`, `.oneOf` for sets of conducts, lawful by
  membership, MH-383); a permission clashes with a duty
  where it allows conduct the duty does not make lawful, never with another permission
  (`PermOutcomes.clashS_iff`); `MixedThresholdNorm.collide_of_found`/`noCollision` as above. A permission
  read *a contrario* from a prohibition ('ne smije … ako prelazi') is a reading: put it in the citation
  (`"čl. 41 st. 1 (a contrario)"`) and quote the article. Its exceptions are `Exception`s; a yes/no
  exception enters the grid as a 0/1 measure that `when` excludes. The grid cannot tell a missing
  exception: a yes/no measure no rule names has only the grid value 0, so leaving the exception out
  gives the same answer (`BihLaw/Benchmark/Bih0124.lean`, `withoutExceptions`). Read the exceptions
  article by article.

`BihLaw/ThresholdDemo.lean` shows each case on fictional schedules; `scripts/audit/test_threshold.py`
checks that a "no overlap"/"no gap" proof does not compile on the defective schedules.

**Deterministic discovery (MH-355, MH-374, MH-383, MH-387, MH-394, pilot).** A threshold schedule can be written as data instead of a module:
`scripts/discovery/schedules/<id>.json` (measures, rules as `[endpoint, measure, threshold]` conjunctions with a
fixed outcome, the gap domain with its quote, readings, constraints between measures, and `outside` for every
provision the grid cannot take). `python3 scripts/discovery/run.py` checks each field against `corpus/` (quote
verbatim; threshold, amount, unit and endpoint words in the quote), asks Lean for the answers (`--search`), and
generates `BihLaw/Discovery/<Module>.lean`, where every answer and each raw collision's priority verdict
(`GenuineConflictAt` or `Settled`) is a theorem; `--check` (CI) fails if a generated file is stale. Rules:

- Write the schedule from the article text; never derive a condition from a norm's `action` string or infer a
  missing one. A computed value (or anything else the grid cannot take) goes into `outside` as `unsupported`, and
  the report says it was not searched, never that it has no defect.
- Sets of conducts and permissions (MH-383): with `outcome.kind = "set"` each value is quoted from the article
  that establishes it and the list as a whole has a `universe` (its quotes and the reading that it is the act's
  whole list). A rule names a set (`members` with the words for each, `all_except` for 'izuzev …', `articles`
  for 'iz čl. 25.-35.') and a `stance` with its words ('može' is a permission; 'dužan', 'obavez…', 'provodi' a
  duty; it must agree with the norm's modality). The search uses `PermOutcomes.oneOf`: two duties clash when no
  conduct is in both sets, a permission and a duty when the permission allows a member the duty does not list,
  two permissions never. A permission that names a duty's cases and allows other conduct there ('može za
  vrijednosti iz st. (2) i (3) provesti …') is read as widening that duty (`also`, with its reading): read apart,
  *lex specialis* points to the duty and the permission would have no effect. The `noexc` variant drops the
  widening and the module proves each removed pair `apart_…`. A threshold written by reference ('od vrijednosti
  iz stava (1)') is an atom with `ref` (the cited quote holds the amount; the rule's words name the paragraph
  and give the endpoint, or `inherit` it), and an endpoint shared by several amounts is `shared`.
- Bounds as a share of a measure (MH-387): with `outcome.kind = "bound"` (an amount in a whole `unit`, with the
  rounding's reading and quotes) a rule gives a `stance` and `out.hi`: none (a permission naming no amount), a
  constant (`0` for 'ne može se zahtijevati': not at all), or a share (`{"share": "1,5%", "of": measure}`).
  `run.py` checks that the percentage and the measure's own `share_words` follow each other in the rule's words
  after a ceiling word ('neće preći', 'ne … u iznosu većem od'), and that the measure is counted in the
  outcome's unit. A prohibition ('ne može', 'neće') states a duty. Each pair of rules is searched with one probe
  (`pairCond`: both conditions and their clash as a threshold condition), so `none` holds for every value and
  each `found` point is a real clash (`fsapart_of_none`, `sclash_of_found`, norms by `fsnorm`). A permission and
  a prohibition of one paragraph with the same conditions ('može zahtijevati …' / '… ne može se zahtijevati u
  iznosu većem od 10%') are read together (`limited_by`, with its reading): read apart they collide and no
  priority rule orders them. The `noexc` variant drops the limit and the module proves the pair `apart_…`. A
  citation may name an item numbered '1)' (`čl. 73 st. 1 tač. 1`, MH-548), a sentence (`čl. 61 st. 2 sentence 2`) or a clause of one (`čl. 94 st. 4 clause 2`, split at
  ', a ' and ', niti ', MH-394). Ceiling words also include 'ne smije prelaziti', 'ne smije biti veći od', 'ne može
  biti veće od', 'ne može preći', 'ne može … imati … koji prelazi' and 'Zabranjeno je … ima … učešće … koje prelazi'
  (MH-538; 'Zabranjeno je' is a prohibition); 'može biti najviše do 15%' sets a maximum and is read as a duty, never a
  permission (MH-538). A measure the act writes in several ways
  lists them all in `share_words`, each in one of its quotes (`evidence`, `also`), backed by its definition
  (`defined`): 'regulatorni kapital' and 'priznati kapital' are one measure only because the Zakon o bankama
  defines them together (čl. 2 tač. kk). A ceiling on another amount than the one the schedule bounds (the
  trading-book part of an exposure, a sum over all persons) goes into `outside`, however close its words.
- Yes/no flags and small categories (MH-374) are `features` (`bool` or `enum`, each quoted from the article that
  defines it), never measures: a rule tests them with `given` (feature, value and the words of its quote that say
  so), takes alternatives with `or` ('kao i', 'odnosno'), and names an exception written in another provision with
  `unless` (feature, value, the provision, its words and the **reading** that makes it an exception). Lean runs one
  grid per feature assignment (`BihLaw.Discovery.FSchedule`), so `none` holds for every assignment and value. A
  schedule with exceptions also runs without them (variant `noexc`): the report lists each collision an exception
  reading removes, and the module proves the pair never collides with it (`apart_…`). Whether a clause is an
  exception is a legal reading: quote it, and if the text does not settle it, the collision stays a candidate.
- One act and version per schedule, one legal order; restrictions of the situation type (a category left out)
  apply to every rule alike.
- Thresholds are checked as KM amounts (a space after the decimal comma, '2.000.000, 00 KM', as some gazettes print
  it, is read as the amount; 'preko X' is above X, MH-508; whole amounts without decimals, 'preko 30.000 KM', MH-531;
  the currency written out, '800 konvertibilnih maraka', MH-538). Counted measures (MH-525) take a unit of `COUNTED_UNITS`
  in `run.py` ('dan', 'radni dan', 'sedmica', 'mjesec', 'godina', 'sat' for sat/čas, 'radnik' for radnik/zaposleni,
  'član', 'lice' for lice/osoba, 'učenik', 'glas', …) or a date as days from an epoch written in the unit ('dan od
  1.1.2000'); a threshold is a count in digits ('180', '1.000') or number words ('deset', 'dvadeset i pet') just
  before a word naming the unit ('navršenih'/'punih' may stand between; in a range 'od 400 do 600 učenika' the first
  number shares the unit word), or a date of the quote ('31.07.1998.', '1. januara 2011.'). Endpoint words for counts
  add 'najmanje', 'ne manje od' (ge), 'najviše', 'ne više od' (le), 'duže od', 'stariji od' (gt), 'kraće od', 'mlađi
  od', 'nema'/'nemaju' (lt: 'koja … nemaju 30 godina', MH-538), with the accusative 'stariju od'/'mlađu od' read like 'stariji od'/'mlađi od' (MH-548), 'ne'/'nije' just before inverting them ('nije stariji od 50 godina' is le), and an 'i više'/'i manje'
  after the count when none stands before it ('za 15 godina penzijskog staža i više' is ge). Units are never
  converted: a calendar day is not a working day, a month is not 30 days, an ordinal ('18. godine') is not a count. A
  canton's schedule names the canton (`canton_name`, 'Unsko-sanski'). Bound outcomes stay in KM. `--search --only ID…`
  (or `--act DIR…`) searches a selection; `--resume` skips a schedule whose input key
  (`scripts/discovery/answer-inputs.json`: its probe, the Lean library it imports, the toolchain) is unchanged.
- A contrario (MH-538): a provision that states one outcome on one side of a threshold ('podnosi se samo za iznose
  … veće od 800 konvertibilnih maraka', 'ne može biti manji od 100') may give a second rule for the other side, cited
  with ' (a contrario)' ('čl. 94 st. 5 (a contrario)') and carrying `contrario` (`of`: the value the words state,
  `words`: what makes the provision exclusive, 'samo', and the `reading`). `run.py` checks it only for a fixed outcome
  of two values and one threshold without alternatives, and checks the endpoint inverted (the words' 'veće od' for the
  rule's `le`). Whether the a contrario argument holds is a legal reading: write it, and where it is doubtful leave the
  rule out. The grid's priority verdict compares the rules' conditions, so when the measure is the conduct both rules
  judge (a notice in days, a class size), a special rule that lowers a floor can come out 'genuine' although it is
  *lex specialis* at the level of the norms' situations (`rs-zor-192`, BIH-0061): reread the verdict.
- A raw collision is matched against `findings.json` and exported as a draft
  (`documentation/discovery/mh-394-candidates.json`); a new one enters `findings.json` as `candidate` only
  after the articles are reread, and is certified only through the cross-check. A gap needs the domain's quote and
  a reading the text itself fixes (the fening holes of ZJN čl. 108 st. 1 are not candidates).
- The pilot, its numbers and the decision: `documentation/discovery/mh-355.md`; features: `mh-374.md`; sets and
  permissions: `mh-383.md`; share bounds: `mh-387.md`; two shares and the FBiH Zakon o bankama: `mh-394.md`. A
  finding that cites both provisions of a raw collision together with another act (a law against its bylaw) is
  listed as `related`, not as a duplicate.

## Temporal scope

Two norms collide only on a day both govern. `BihLaw/Temporal.lean` (MH-347) says when a provision
governs; `BihLaw/TemporalPilot.lean` shows it on the FBiH credit-risk decision 100/25 and the decision it
replaced. Use it when a candidate's norms may not govern at the same time: an act and the act it
replaces, a provision with its own date of application, an amendment applied later, a transitional
clause. Two provisions of one consolidated version with the same dates need none of it.

**Generated dates (MH-368).** For an act whose `meta.json` carries `validity` (`corpus/README.md`, "Validity
dates"), do not write its dates by hand: `scripts/corpus/validity_lean.py` writes
`BihLaw/Validity/Generated/<Act>.lean` with `act S : Validity S` (the act's dates) and `groupN S` for each
`provisions` group (`groupNProvisions`, `groupNBy`), and proves that the known dates are calendar days, that
reckoned dates follow their rule (`addDays 8`), `wellFormed`, and `retroactive = false` where
`scripts/corpus/validity.py` lists no review. Import the module and use `act S` or the group whose provisions
your norm cites, as the pilot does. After changing a `validity`, run the generator and commit its output; CI runs
`--check`.

**Four dates, kept apart.** A `Validity` holds `published` (the gazette issue appeared),
`inForce` ('stupa na snagu'), `appliesFrom` ('a primjenjuje se od …', later than entry into force for
many banking decisions, or set for one article) and `ends` (the first day it no longer applies:
'danom početka primjene ove odluke prestaje da važi …'). Only `appliesFrom` and `ends` decide whether a
norm governs (`AppliesAt`); `InForceAt` is kept for the reader. Windows are half-open: on the day a
successor starts, the predecessor no longer applies. `Norm.enacted` stays the act's entry into force
(`YYYYMMDD`, for *lex posterior*); `Date.key` is the same number and `Date.lt_iff_lex` proves that
comparing it compares dates.

**Evidence, and unknown dates.** A known date carries its `Evidence`: `text` (the act's words, quoted),
`gazette` (the issue's publication day from the gazette's act list) or `reckoned` (counted by a rule the
text gives, with the `article` and `words` that give the rule: 'osmog dana od dana objavljivanja' is
`addDays 8` of the publication day, the day of publication not counted). Never invent a date: a date
not read is `Bound.unknown` (or `Ends.unknown`) with an `OpenTerm` saying which record is missing (`why`) and where it would be found (`decidedBy`).
`OpenTerm.Holds` is opaque, so no theorem can rest on an unknown date without taking it as a hypothesis;
write the gap as an `OpenTerm` definition in the module, list it in the finding's `open_terms`, and say
in `explanation` that the source history is incomplete. `Ends.unrepealed` records the check that found
no repealing act (which act lists, read when); it is the history as read, not a guarantee.

**Dating a norm.** `n.dated τ` adds one `Exception` ("not governed at the situation's date", sourced to
the article giving the dates) and changes nothing else. `τ.time` is the date that places a situation
under a version (the day of the conduct, the start of a procedure, the reporting date), as the
transitional provisions say; compare two dated norms on the same `time`. A transitional clause that
keeps a norm for some situations after its end ('postupci započeti prije … okončat će se po …') is a
`carryover` exception. A date condition on the situation itself ('izloženosti koje su restrukturirane
nakon 01.01.2018. godine') is part of the article's `scope`, not a validity bound.

**What it proves.**
- `not_genuine_of_endsBefore`: where one norm's known end is no later than the other's known start, and
  the earlier one has no carry-over clause, they are in no genuine conflict, whatever they say and
  whatever their other, unknown, dates. Reject such a candidate with this theorem (as
  `no_conflict_across_handover` in the pilot).
- `genuineAt_dated`: a genuine conflict of dated norms is one of the norms in a situation both govern at
  its date; prove a conflict with a witness whose date lies in both windows.
- `prevailsBy_dated`, `settled_dated`, `prevails_dated`, `unsettled_dated_of_rank_ne`: dating changes no
  priority rule. A bylaw that collides with its law while both govern is still a genuine conflict;
  *lex superior* still names the norm to apply without settling.
- `Window.overlaps` decides whether two known windows share a day (`overlaps_iff`; the latest start is
  the common day), and `not_overlaps_handover` checks the end day.

Certified findings were read on the version in `corpus/` at the time of reading and are not re-dated;
a later session dates a finding only when its norms' windows are in question, in its own issue.

## Maintenance: amendments

Since MH-510 (Lexifina rollout 5) every maintenance round (phase 6 of `docs/roadmap.md`, `corpus/MAINTENANCE.md`)
runs the temporal and amendment checks on what it re-ingested, in one step and one report, without issues per act:

```bash
python3 scripts/maintenance/delta.py --issue MH-123 --md documentation/maintenance/mh-123.md \
    --json documentation/maintenance/mh-123.json --lean BihLaw/Maintenance/Mh123.lean --strict
```

It compares every act whose text in `corpus/` changed since the round began (the merge-base with `origin/main`, or
`--since REV`) with the act as it was, and reuses the tools above, no new parser:

- **The amendment**, as data: the new edits of `scripts/corpus/amendments/` must turn the text before into the text now
  (`amend.apply`, each edit exactly as written: *validated*). A text fetched again as a consolidation is compared as
  article edits read off the two texts; a change that cannot be written so (an article removed or moved, a title
  changed) is `unsupported` and read by hand, never filled in. Affected provisions are listed per edit as `čl. N`,
  `čl. N st. M` or `čl. N st. M tač. x`, changed, inserted, replaced, deleted or repealed.
- **Dates**: each new amending act needs its `provisions` group in `meta.json` `validity` (corpus/README.md "Validity
  dates") listing the provisions it changed or inserted, with each date known with evidence or `unknown` with
  `decided_by`. An act with no `validity` gets one (its own dates may be unknown). Unknown dates stay unknown; the
  report does not infer them. Then `scripts/corpus/validity_lean.py` regenerates the Lean modules.
- **Pre/post lint** (`scripts/lint/amendment.py`, "Mechanical errors"): defects the amendment introduced (stale where
  it did not edit the citing text), resolved and kept; shifted references; renumbering clauses against the text.
  New errors of the amended text are recorded with `scripts/lint/run.py --issue` as usual; a `shifted_ref` is a review
  aid, not an entry.
- **Findings** that cite the act: their citations mapped through the renumbering, and for each pair of norms one of
  which the amendment touched, the windows compared only where they can overlap: `overlap from D`, `no common day`
  (`not_genuine_of_endsBefore` may reject the candidate after reading for a carry-over clause), or `unknown` naming the
  unknown bound. A deleted provision's last wording ends when its deleting act applies from. `--lean` states each
  comparison with known dates as a theorem about `Window.overlaps` (`BihLaw/Maintenance/`, `decide`).
- **Norms and coverage**: the norms of the affected provisions are re-extracted, `coverage.py` run again.
- **Ledger**: the act's entries before the round are `recheck` (whole act, or an affected provision) or `untouched`.
  The round's applicable-analysis record (`documentation/screening/<issue>.json`) has an `amendment_regression`
  entry per amended act (`command`: the delta run) and rechecks only the `recheck` entries; an `untouched` entry is
  restated for the new fingerprint with the same provisions, its note citing the report. Then `ledger.py` rebuilds.

Rules: the report changes nothing itself. A finding an amendment resolved becomes `rejected` ("resolved by …") after
reading; a certified finding whose provisions changed keeps its certification for the wording it was proved on and is
re-read; a changed conflict goes through the usual certify batch and the blind cross-check, never certified by
maintenance alone. Bills and drafts stay in `scripts/lint/drafts/` (linted with `amendment.py --edits`, "Drafts" in
`docs/amendment-lint.md`) and never enter `corpus/`, the report or a finding. The round commits the report under
`documentation/maintenance/` and closes with `--strict` passing: every action of kind `record` done. The fixture
(`scripts/maintenance/fixtures/`, `test_delta.py`, `BihLaw/Maintenance/Fixture.lean`) shows each case: a resolved and
two introduced defects, a renumbered citation, an overlap, a handover with no common day and an unknown date.

## Cross-check

A single formalization is the weakest point of the pipeline: two careful formalizations of the same
provision often differ, sometimes because the provision is disputed, often because one of them dropped
or merged a condition (a 2026 study, arXiv 2605.25186, found about half of nine models' formalizations
of the same ten EU provisions not logically equivalent). So a conflict is `certified` only when **two
formalizations made independently** both prove it.

1. **Formalizing session** (a "Certify" issue): formalizes and proves the conflict as above, sets
   `lean` (module and theorem) and leaves the finding `candidate`. It then files one
   "Cross-check: BIH-xxxx, BIH-yyyy" issue for the findings it proved (at most 5 per issue), with
   `python3 scripts/cross_check_issue.py BIH-xxxx BIH-yyyy > body.md` and
   `python3 scripts/queue.py add --title "Cross-check: BIH-xxxx, BIH-yyyy" --body-file body.md`.
   The body gives each finding's one-sentence claim (its title) and the articles it cites, and
   nothing of the first formalization.
2. **Cross-check session** (a fresh session, on that issue): sees the articles' text in `corpus/` and
   the claim, and **not** the first Lean module, the finding's `explanation`/`explanation_bs`, its
   `FINDINGS.md` entry, or the PR and `docs/progress.md` line of the session that proved it. It writes
   its own module `BihLaw/Findings/<Id>CrossCheck.lean` (namespace `BihLaw.Findings.<Id>CrossCheck`,
   imported from `BihLaw/Findings.lean`), following "Formalizing a candidate", and commits it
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
   `ALLOWED_OPAQUE` in `run.py`; and every theorem `findings.json` and `lint.json` name exists as a theorem.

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

## Recording a finding

`findings/findings.json` holds one object per finding (schema checked by
`scripts/check_findings.py`):

```json
{
  "id": "BIH-0007",
  "title": "Appeal deadline: 8 days in Art. 12 vs 15 days in Art. 40",
  "kind": "duty_conflict",
  "scope": "intra_act",
  "status": "certified",
  "severity": "medium",
  "norms": [
    { "jurisdiction": "fbih", "rank": "law", "act": "Zakon o …", "gazette": "Službene novine FBiH 2/98, 48/99",
      "article": "čl. 12 st. 1", "url": "https://…", "quote": "Rok za žalbu je osam dana …" }
  ],
  "explanation": "Plain English: who is affected, what each article requires, why both cannot be followed.",
  "explanation_bs": "Optional, in Bosnian.",
  "lean": { "module": "BihLaw.Findings.Bih0007", "theorem": "BihLaw.Findings.Bih0007.conflict",
            "cross_check": { "module": "BihLaw.Findings.Bih0007CrossCheck",
                             "theorem": "BihLaw.Findings.Bih0007CrossCheck.conflict", "issue": "MH-130" } },
  "open_terms": [ { "term": "iz opravdanih razloga", "article": "čl. 9 st. 1",
                    "decided_by": "the authority deciding the appeal, under court review",
                    "why": "the law gives no criteria" } ],
  "found_in": "MH-123",
  "found_at": "2026-12-14"
}
```

- `quote`: the original-language words of the article that carry the norm, copied
  exactly from the official text. Short: the operative sentence, not the whole article.
  `scripts/check_findings.py` checks it (MH-371): the act is the one in `corpus/<jurisdiction>/` whose
  `meta.json` title is `act` (and `gazette`, where two share a title), and the quote is verbatim in the
  provision `article` cites, read as `scripts/corpus/check_norms.py` reads norms (whitespace may differ,
  " … " joins pieces in order; a point may be quoted with its paragraph's lead-in; a sub-point or indent,
  "podtač. 5", "alineja 1", is checked against its point; an entry not numbered "čl.", such as "Amandman
  CXXIII", is cited by its name, optionally with a note in brackets). A norm whose act is not in `corpus/`
  or whose provision the reader cannot resolve (a paragraph number printed twice) is listed in the
  finding's `quote_exceptions` (`norm`: its 1-based number, `reason`); its quote must then still be in the
  cited article, and an entry the check no longer needs is reported.
- `severity`: `high` if people or authorities cannot comply with both in common cases
  (deadlines, sanctions, rights); `medium` for real but narrow cases; `low` for drafting
  slips with little practical effect.
- `lean` is set by the session that proves the conflict; the finding stays `candidate` until
  `lean.cross_check` is set by the cross-check session (`issue`: that session's issue). `certified`
  needs both; `scripts/check_findings.py` enforces it.
- `kind`: `duty_conflict` or `permission_conflict` for conflicts, `competence` (above), or a kind of "Defects
  other than conflicts" with its `defect` object.
- `open_terms` only when the theorem rests on an `OpenTerm` (see above); otherwise leave it out.
- `legal_review` only from a lawyer (see "Four separate axes").
- `status: rejected` needs `rejected_reason`. Keep rejected candidates: they stop the next
  session from re-proposing them.

After any change run `python3 scripts/render_report.py` so `FINDINGS.md` stays current.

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
  `BihLaw/` with fictional positive and repaired controls, (2) "Cross-check" below describes what the second session
  formalizes blind and what must agree, and (3) it is added to `PROOF_PREDICATE` in `scripts/check_findings.py`.
  There is no catch-all: a defect that fits none of the kinds is not recorded as one. `competence` and `other` (kept
  for old findings; do not use it for new ones) are candidate only too.
- **Formalizing a dead rule or an impossible duty** (`BihLaw/Defects.lean`): one module per finding as for a
  conflict (`BihLaw/Findings/<Id>.lean`), the norm written as a `Norm` following "Formalizing a candidate" (every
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

## Four separate axes

A finding is described along four axes that do not imply each other:

1. **Kind**: the shape of the defect (`duty_conflict`, `permission_conflict`, `competence`, the kinds above).
2. **Proof status**: `candidate`; proven once (`candidate` with `lean`); `certified` (two independent
   formalizations, `lean.cross_check`); `rejected` (with the reason, a `Settled` theorem where possible). Only kinds
   with a proof predicate get past `candidate`.
3. **Interpretation**: what the result rests on that the text leaves to someone: `open_terms` (a body decides the
   term), a definition defect's `defect.reading`, and readings the text leaves open, written in `explanation`. A certified conflict that rests on an open
   term is a conflict only if the body determines the term so.
4. **Human legal review**: `legal_review` (`reviewer`, `date` `YYYY-MM-DD`, `verdict` `agrees`/`disagrees`/`unsure`,
   `note`), set only by a lawyer who has read the finding, never by an agent session. Certified means proved twice
   from formal versions of the text; it does not mean reviewed, and compiling proves nothing about whether a
   formal version says what the article says.

## Mechanical errors

Besides conflicts, the project records **mechanical errors**: cross-references whose target does not exist in the
text (MH-258), dates that do not exist, deadlines already past when the act was published and words repeated by
typo (MH-259), modelled on the DVNS Law project. `python3 scripts/lint/run.py` reads every
`corpus/*/*/articles.jsonl` and writes `findings/lint.json`, one entry per error:

| Category | Example |
|---|---|
| `broken_internal_ref` | "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" in an article with three paragraphs; "stava 1. tačka g) ovog člana" where st. 1 lists points a) to f) |
| `ref_to_deleted` | a reference to an article whose whole text is "(brisano)" / "(brisan Amandmanom C)" |
| `broken_external_ref` | "člana 12. Zakona o …" where that act is in `corpus/` (same legal order, title matched exactly) and has no čl. 12 |
| `impossible_date` | "31. aprila", "30. veljače", "31. априла", "29.02.2019." |
| `expired_at_publication` | "najkasnije do 31. decembra 2019. godine" in an act first published in 2020 |
| `repeated_word` | "u roku od godinu dana dana stupanja na snagu" |

- A reference is resolved only when its chain ends in an anchor: "ovog člana", "ovog zakona" (the noun must name
  the act's own kind: zakona, statuta, ustava, pravilnika, uredbe, odluke, uputstva, protokola), the exact title of
  another corpus act, or a parenthesis holding nothing but the chain ("(član 49. stav 2.)", as penal provisions
  cite; read as this act and marked `probable`). Everything else is counted as unresolved and never reported.
- Anchor rules for chains with none (MH-263), each read as this act and marked `probable`; `--show rules` lists every
  chain so resolved:
  - `penal`: in an article that sets a fine, a chain that ends its clause (";", ")", "]", end of line, ", u vezi s")
    with no act named before it on that line ("suprotno odredbi člana 58 stava 3;");
  - `roman_self`: in the FBiH Constitution, an id of more than one part ("članom IV. C. 10. (1)") not followed by an
    act's name (no other corpus act numbers so; "(1)" after the id is its paragraph);
  - `title`: the act's own title after the chain, also with "BiH" for "Bosne i Hercegovine" ("članova 1.8а, 1.8b ili
    1.8с Izbornog zakona BiH"), unless a gazette follows (an earlier act of the same title);
  - `ustava`: "Ustava" with no qualifier after the chain in a constitution's own text ("čl. 85. do 89. Ustava").
- Labels are read as printed with two normalisations: in a text mostly in Latin letters, a Cyrillic letter that looks
  like a Latin one is read by shape ("1.8с" is 1.8c); an article's letter after a dot is its suffix ("IX.11.a.",
  "1.7.a" are IX.11a, 1.7a; "IV.A.18.a)" is left unread). In an act numbered 1, 2, 3, … the letter after a dot is
  read so only when a separator or an anchor follows it ("čl. 6, 86.c, 86.d i 86.e ovog zakona" are čl. 86c, 86d,
  86e; "5.a)" stays a point; MH-274). The FBiH Constitution also cites the numbered subsection
  before the article ("IV.5.17.a", "V.4.11", as Amendment CXXVI does with "IV.6.18.a" and "V.2.7b"): such an id is the
  only article of that chapter with that number in a subsection of that number (čl. IV.A.17a, čl. V.11), and its
  entries are `probable`; `--show sections` lists them.
- Printing slips read over (MH-270): "t." for tačka before a label closed by ")" ("stav 1. t. 1) i 2)"); lettered
  points with a dot ("tačka a.", "tač. g., h. i l."; list items "k.otkaznom roku" too); stray dots ("članom 73..",
  "stav (1).", "tačka g).", "stav. 4.", "čl. 60. do. 62."); "f)i g)"; a line break right after "do" ("čl. 80. do\n86.");
  ranges with "od … do" ("tačke od 6. do 11.", "člana 81. do člana 85."); ", odnosno" between groups; a point number
  in quotation marks ("tačkama 1, 6 i “10”"). ", odnosno iz" right before an article keyword joins two chains under
  one anchor ("iz člana 208. stav (1), odnosno iz člana 235. stav (1) ovog zakona", MH-274); "i uvjerenja iz" and
  the like are not read, as there the first chain belongs to another noun. Other separators still stay on one line.
- Short form (MH-421): some state laws print the paragraph in parentheses right after the article number and the
  point after it, without "stav" or "tačka" ("člana 41. (1) a) ovog zakona", "člana 42. (1) i (2)", "čl. 21. (1), 23.
  i 53. (1) a)", "čl. 41. (1) d) i 54. (2)", "stava (1) a), b) ovog člana", state Zakon o azilu). Each reads as
  "člana N. stav (P) tačka t)". In such a list a bare number is an article ("23." above), read only when another
  article or an anchor follows it; a paragraph after a space is read only up to two digits (no years). "(1)" of an
  article with one unnumbered paragraph is that paragraph, so nothing is reported for it.
- Paragraphs printed "1)" (MH-540): the FBiH Zakon o inspekcijama numbers its paragraphs "1)", "2)", … and cites them so
  ("stava 1) ovog člana", "st. 1), 2) i 3) ovog člana", "člana 110. st. 2) i 3) ovog zakona", "stav 2) tačka 1)"), its
  items "(2)" too ("stava 1) tačka (2) ovog člana"). A paragraph "N)" is read with its ")" only when another label "N)", a
  point, indent or article keyword, or an anchor follows, so that a ")" closing a parenthesis around the chain ("(član 49.
  stav 2)") stays outside it. An article whose every paragraph opens "1)", "2)", … in order is numbered, and the first
  line's "3)" is the paragraph's own number, so items "1)" … "10)" under it are its list, "3)" included (čl. 90 st. 3). A
  point list stops where its label style changes: in "tačka 1) i (8) tačka 2) Zakona" the "(8)" is a paragraph. Across
  the corpus this resolved 69 more chains and changed no entry.
- A keyword repeated after a list separator ("," / "i" / "ili" / "odnosno") starts a new chain (MH-273): "člana 7.2a,
  člana 7.3 stav (1) tačka 3) i 7)" is čl. 7.2a and čl. 7.3 st. 1 t. 3 and 7, not points of both articles (Izborni
  zakon BiH čl. 6.4, 6.6). A repeated article keeps no lower levels; a repeated paragraph or point keeps the levels
  above it ("članom 179. stav 1. tačka 2) i stav 2." is st. 2 of čl. 179). A chain that begins below the article keeps
  one list when its first keyword repeats ("stava 1. i stava 2. člana 5.": the article that follows is the article of
  both paragraphs).
- Articles, paragraphs, points (tačka) and indents (alineja) are checked (points and indents from MH-262, MH-269). A
  paragraph's items are the lines after its first that start "1)", "a)", "1.", "a.", "(1)", "(a)" or a dash ("-", "–",
  "•"), as `corpus/README.md` keeps lists, also after an opening quotation mark ("„e) …", amended text an unofficial
  consolidation quotes; MH-73); a point cited by number is looked up among numbered points, by letter among
  lettered ones, and an indent by its position among the dashes. A nested list (points with sub-points "1) … a) …",
  points with indents) is read by its top level: the lines in the style of its first item; lines in other styles are
  sub-items of the item above them and are not checked. A point is reported when the cited paragraph's top-level
  items are all of that kind and regularly labelled (1, 2, 3, …; letters a, b, c, … each the next of the one before
  in the Latin alphabet, the BiH one without q, w, x, y, the one with diacritics, or the Cyrillic azbuka, so a gap
  such as "k), 1), m)" for a misprinted "l)" leaves the list unread), and none has the label. A list that runs
  through a whole alphabet may go on with its letters doubled in the same order ("…, v), z), aa), bb)", FBiH Zakon o
  bankama čl. 2; MH-377). Labels printed inside the last item's line(s) that continue the run exactly, outside
  citations, are items too (MH-385): "c) izvedbeni projekat i d) projekat izvedenog stanja." lists a) to d) (KS Zakon o
  prostornom uređenju čl. 95), "z) …, aa) …, bb) …" goes on to bb) (state procurement Uputstvo čl. 20). Reading them,
  rather than leaving such a list unread, keeps the point checks of its other items and the coverage item units of
  its lines (only item lines have a `tač.` unit; the labels inside a line stay in the unit of the line). A label that
  does not continue the run (a sub-item "a)" inside "c)", a gap, "tačke cc) ovoga člana") is passed over; tripled
  labels ("aaa)") are not read, and no citation of one is parsed.
- A point cited in a paragraph that prints **no item of its kind** at any level, as a line or inside its text outside
  citations (MH-269), is reported too, as `probable`: no items at all ("stava (2) tačke d) i e)" where st. 2 is one
  sentence and st. 3 has the points, Izborni zakon BiH čl. 3.8), or items of the other kind only ("tačka b)" into a
  list numbered 1) to 8), RS Zakon o radu čl. 265). Such a reference is wrong as printed, but often a number left
  over from an amendment, and what was meant is a reading. Only when the paragraph is cited or the article has a
  single paragraph, and not for a number no greater than the article's paragraph count when no paragraph is cited:
  "tačka" sometimes names a paragraph (Brčko ZUP čl. 274, "članu 59 tačkama 3 i 4", means čl. 59 st. 3 and 4). Indents
  are left out of this reading (dashes also run inside sentences as punctuation).
- Counted as unresolved, never reported: irregular labels, a letter cited where the letters are only sub-items of a
  numbered list (or the reverse), a point of an indent or of several articles or paragraphs at once, "stav 1" of an
  article whose entries and paragraph count differ (RS ZUP čl. 129 and 248 print one entry of points "1)" … that
  another reading counts as paragraphs), and letters in another script than the list (the Izborni zakon BiH prints
  Cyrillic "с" and "а" among Latin items and citations, which transliteration would read as "s" and "a"). Without a
  cited paragraph, the point is in the article's only paragraph, or its only paragraph with a list. "stav 2" of an
  article whose paragraphs are not all numbered is its second entry, and only when the entries match the count; such
  an entry is `probable`. `python3 scripts/lint/run.py --show points` lists every point reference checked and the list
  it was read against.
- Paragraphs are counted as the act numbers them. Where an article's paragraphs are not all numbered, the count is
  the largest any reading of the printed text gives, and the entry is `probable`; so is an entry whose provision
  our own consolidation (`scripts/corpus/amend.py`) edited. An act whose `meta.json` sets `paragraphs_by_position` (it numbers no
  paragraph, cites them by position, and its entries are the paragraphs as the source prints them, `corpus/README.md`)
  has "stavak N" read as its N-th entry, so the lines "1.", "2.", … inside an entry are its points and are checked
  (MH-521, Županija Posavska Zakon o zdravstvenoj zaštiti: 8 point references checked that were skipped before).
- Croatian forms (MH-495, MH-521): "članak", "članka", "članku", "člankom", "članci", "članaka", "člancima"; "stavak",
  "stavka", "stavku", "stavkom", "stavci", "stavaka", "stavcima"; "točka" … "točkama", "toč."; "ovog(a) članka" is the
  article's own anchor and "ovog(a) Zakona" (any case) the act's. A keyword must end with its word: "članak 38." is
  not "člana" + "k 38.", and "stavlja" holds no "stav".
- Each entry has a Lean certificate: `scripts/lint/gen_lean.py` copies each cited act's article list, paragraph
  counts, list item labels (paragraphs whose items are regularly labelled; the top level of a nested list) and the
  kinds of item labels each paragraph prints (`ItemKinds`, MH-269) into `BihLaw/Lint/Generated/Facts/`, with a theorem
  `consistent` that every list's kind is among its paragraph's kinds, and writes one theorem per entry (`BrokenRef` or
  `RefToDeleted`, defined in `BihLaw/Lint/Core.lean`) proved by `decide +kernel` through a soundness lemma. For a point
  or indent, `BrokenRef` also states that the target can be looked up (`Listed`): the cited paragraph lists items of
  that kind, so the missing label is a missing item, or it prints no item of that kind at all (`Unlisted`), so no
  label of that kind is there (`not_resolves_of_unlisted`). `lake build` checks
  them all; `scripts/check_findings.py` checks that each entry's quote is verbatim and its theorem exists.
- Dates (`scripts/lint/text.py`): digits with a year ("30.06.2016.") or followed by "tekuće/naredne/… godine", and
  month names in Bosnian, Croatian and Serbian, Latin or Cyrillic, in any case form ("decembra", "prosinca",
  "септембром"). February of an unknown year may have 29 days. A date in digits is `probable` (digits can be
  something else); a date with a month name is `certain`.
- Deadlines: only a date with a year after a strong deadline word (najkasnije, najdalje, najduže, zaključno sa,
  u roku do) counts. "do <date>" alone is as often a cut-off ("diplome izdate do 6. aprila 1992. godine") and is
  left out. A strong word can also close a period the provision counts ("poseban staž … računa se … a najdalje do 19.
  juna 1996. godine"): such a date, once read in its sentence, is listed in `text.py` `PERIOD_ENDS` and left out (MH-393). "do juna 2004" and "do kraja 2019. godine" are read as the last day of the month or year. The
  deadline is compared with the act's **first** publication: `meta.json` `"published": {"issue", "date", "source"}`,
  else a date printed right after the first issue in `"gazette"` ("31/23 (28. 4. 2023)") unless that issue is a
  consolidated text. A provision added by a later amendment was published later still, so a deadline past at the
  first issue was past then too; a deadline in an act with no publication date is counted as unresolved. Add
  `published` (read from the gazette or its act list, never guessed) when a deadline needs it; `fetch_act.py` keeps
  it on a re-fetch, and a recipe that writes `meta.json` itself must write it too (`rs_education.py`).
- Repeated words: the same word twice on one line, one space apart. Roman numerals ("I I"), point labels, "da da"
  (often "da da" = "that (he) gives"), the end of a hyphenated word ("PDV-u u roku", MH-73), repetitions across a
  line break and two cells of one table row that print
  the same word (`TABLE_CELLS` in `text.py`, with the row: "TETANUS TETANUS", Bosnian and Latin names; MH-283) and
  two different words spelled alike (`TWO_WORDS`, with the sentence: "u svojoj poreznoj prijavi prijavi poreznu obavezu",
  noun and verb; MH-288) are left out. An entry is `probable`
  unless the repetition was read on the gazette page (`GAZETTE_CHECKED` in `text.py`, with where it was read).
- `future_break` (a provision the text says stops applying on a stated date, still cited by another): candidates are
  listed by `run.py --show future` for a reader and never recorded, since whether the citing provision relies on
  the sunset one after that date is a reading, not a mechanical fact.
- The text checks' certificates (`BihLaw/Lint/Text.lean`): `ImpossibleDate` and `ExpiredAtPublication` on the day,
  month, year and publication date read, and `RepeatedWord` on the whole paragraph copied from `articles.jsonl`
  (cut as before ++ word ++ " " ++ word ++ after), each proved by `decide +kernel` through a soundness lemma.
- A mechanical error is not a conflict and gets no `BIH-` id. If a wrong reference also makes two norms collide,
  record that as a finding as usual.
- After ingesting or re-consolidating acts, run `python3 scripts/lint/run.py --issue MH-<n> <jurisdiction>/<slug> …`
  on them, read every new entry against `articles.jsonl`, and commit `findings/lint.json`, the generated Lean files
  and `FINDINGS.md`. Ids of entries already recorded are kept.
- Amendment regression lint (pilot, MH-353; `docs/amendment-lint.md`): `python3 scripts/lint/amendment.py` lints an
  act before and after an amendment in one run (the text before rebuilt by undoing `amend.py` edits, or a draft's
  edits applied to the act as it stands) and lists defects as new (stale where the citing text was not edited),
  persisting and resolved, plus `shifted_ref` (a reference to "st. N" whose paragraph the amendment moved). It
  writes nothing to `corpus/` or `findings/`; its output is a review aid, not an entry or a finding. Maintenance runs it
  on every amended act through `scripts/maintenance/delta.py` ("Maintenance: amendments").

## Honesty rules

- Never cite an act, article or gazette you have not read in the corpus. If the text is
  not available, the candidate waits; it is not guessed.
- Prefer the official consolidated text. When only the original plus amendments exist,
  apply the amendments yourself and say so in the finding's `explanation`.
- When unsure whether situations overlap, the finding stays `candidate` with the doubt
  written in `explanation`. A wrong certified finding costs more than a missed one.
