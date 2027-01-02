# Roadmap and queue

The project runs unattended: the agent runner works one Linear issue at a time (team MH,
label `BiH-Law`, state Todo) until the delivery queue is empty, then stops. This file
is the plan those sessions follow.

## Legal orders in scope

| Code | Legal order | Legislature |
|---|---|---|
| `state` | Bosnia and Herzegovina | Parliamentary Assembly of BiH |
| `fbih` | Federation of BiH | Parliament of the Federation |
| `rs` | Republika Srpska | National Assembly of RS |
| `brcko` | Brčko District | Assembly of Brčko District |
| `canton:<name>` | The ten FBiH cantons | Cantonal assemblies |

## Phases

The phases describe how a stage is done. Tier 2 uses the same methods as Tier 1, with its own all-domain inventories.
See [Tier 2 delivery](tier2.md) for what to file and how each workstream continues.

1. **Bootstrap.** Toolchain builds on the runner and in CI; the demo proves.
2. **Sources.** `corpus/SOURCES.md` lists, per legal order, where official texts can be
   read for free, how to fetch them, and their licence position; `corpus/sources/` records where single acts'
   texts came from, one file per legal order (index: `corpus/sources/README.md`). Fetch scripts in `scripts/corpus/`.
3. **Constitutions.** BiH Constitution (Annex 4 of the Dayton Agreement), FBiH Constitution,
   RS Constitution, Brčko Statute, ingested and split into articles.
4. **Domain sweeps** (the main loop). For each domain, in this order:
   administrative procedure → labour → indirect and direct taxes → company law →
   civil procedure → criminal procedure → misdemeanours → personal data → public procurement →
   banking and AML → health insurance → pensions → inheritance and property → education.
   A sweep covers the domain's main law at every level (state, FBiH, RS, Brčko) and its main
   implementing bylaws, and runs as these issues:
   1. *Ingest <domain>*: acts into `corpus/`, `corpus/INDEX.md` updated, and the cross-reference linter run on
      them (`python3 scripts/lint/run.py`, `docs/method/mechanical-errors.md` "Mechanical errors"), its new entries committed.
   2. *Extract norms <domain>*: `norms.jsonl` per act, every paragraph and list item linked to a norm or a review
      record (`python3 scripts/corpus/coverage.py`, `corpus/README.md` "Coverage by paragraph and list item").
   3. *Find candidates <domain>*: within each act, act vs its bylaws, act vs its
      amendments, entity vs state where the state law binds, by reading and with every technique that
      applies (finite cases; thresholds, permissions, sets and shares; dead rules; impossible duties;
      definitions; gaps; temporal scope; joint compliance), recorded in `documentation/screening/<issue>.json`
      (`docs/method/candidates.md`, "Applicable analysis in every candidate search"), then the coverage ledger rebuilt
      (`python3 scripts/ledger/ledger.py`, `documentation/ledger/`). Candidates into `findings/records/`. A stage may
      run its supported searches as a bulk batch (`scripts/bulk/batch.py`, `documentation/bulk/README.md`).
   4. *Certify <domain> (batch N)*: up to 5 candidates per issue formalized and proved (they stay
      `candidate` with `lean` set), or rejected.
   5. *Cross-check: BIH-xxxx, …*: filed by each certify batch for the findings it proved (at most 5
      per issue, P3 medium priority). A fresh session formalizes them again without opening the first
      modules, compares the two, and only then marks them `certified` (`docs/method/cross-check.md`, "Cross-check").
5. **Cantons.** The same sweeps for cantonal laws in the domains cantons legislate
   (education, health, police, spatial planning), one canton per sweep, with the same coverage report for
   extraction and the same applicable-analysis record for each candidate search.
6. **Maintenance.** A round runs only when the owner files it. Check the gazettes for amendments to ingested acts; re-ingest them; run
   `python3 scripts/maintenance/delta.py` on the round (`docs/method/maintenance.md`, "Maintenance: amendments": validated edits,
   affected provisions, dates with evidence or explicitly unknown, pre/post lint, findings and ledger entries to
   recheck, window overlaps) and commit its one consolidated report; re-run only the affected candidates and ledger
   entries; mark findings an amendment resolved as `rejected` ("resolved by …"). No issue per act or amendment.

## Tier 2

The owner authorized Tier 2 in MH-2785, covering all registered legal domains across the applicable legal orders.
Each domain starts with an inventory and files the batches it needs through the existing runner, from source
acquisition to independent proof checks. See [Tier 2 delivery](tier2.md). Since 2 January 2027 it is limited to the eight
domains already started, with proof work first, and then pauses for a lawyer's review ("Current limits" there).

## The bounded queue

These are the Tier 1 rules used through its closure audit. Tier 2 uses the separate scope above.

Owner's decision, 26 December 2026 (MH-2298): **only Tier 1, through v1.0; then the project pauses.** The queue is
meant to drain. An empty queue is the intended end, not a fault: no session refills it, and there is no Tier 2 or
Tier 3 fallback, monthly reseeding or next planning cycle. What is already ingested and found stays as it is.

**Tier 1**: constitutions and fundamental rights; criminal law and procedure; civil procedure and enforcement;
administrative procedure and disputes; obligations; property; inheritance; family; employment; company registration and
insolvency; core taxes with VAT and contributions; data protection; discrimination; the essential rules on courts and
jurisdiction, in all 14 legal orders where they apply. **Not Tier 1**: general sector sweeps, annual budgets, technical
forms, narrow institutional rules, repetitive collective agreements.

The scope is a frozen list, `scripts/backlog/tier1.json`: approved core acts, approved core gaps (core acts still to be
ingested) and the issues approved before the cutover. Only a core gap audit the owner ordered (MH-2299) adds gaps. What is covered and
what remains, act by act: `python3 scripts/backlog/coverage.py` (register `scripts/backlog/tier1-register.json`).
The rule is the same for ingestion, norm extraction, candidate searches, certification and cross-checks.

An act outside the core is a **dependency** only when a specific core provision or live core finding cannot be decided
without it: name the core act, the provision and the decision it changes. That a core act refers to it is not enough.

A session files a follow-up only when its own work left something in Tier 1 unfinished, with
`python3 scripts/queue.py add` and a core reference (`documentation/tier1-queue.md`: options, examples, limits):

- the next certify batch, when candidates that cite a core act remain;
- one "Cross-check: BIH-xxxx, …" issue for the findings a certify batch proved (body from
  `python3 scripts/cross_check_issue.py BIH-xxxx …`, unchanged; at most 5), not blocked by anything;
- the remainder of a core issue that was too big for one session;
- an indispensable dependency, or a technique a core search recorded as `deferred`; never one issue per provision.

Rules:

- Nothing to file is the normal case. A refusal by `queue.py add` is final: never reword a title, stretch a reference or
  write to Linear another way to get past it.
- A lead outside the scope is kept with `python3 scripts/queue.py park`, which files no issue.
- `add` finds duplicates among open and deferred (Backlog) issues. Never move a Backlog issue to Todo: the owner parked it
  (`queue.py handoff` moves MH-239, and only that).
- Order follow-ups with `--blocked-by` when one needs another's output.
- Each issue is small enough for one session (about 2 hours). Write its body for a session with no other context: what to
  do, which files change, when it is done.
- Record each finished issue in `docs/progress.md` (`python3 scripts/progress.py add`).
- Priorities come from the title (`scripts/backlog/queue_policy.py`, MH-727): ingestion, source acquisition, norm
  extraction and a canton's candidate search P2 (High), every other follow-up P3 (Medium).
- MH-239 is the only final audit. It runs when nothing else is open except what it blocks itself, and files nothing after it.
  `queue.py handoff` starts it (`documentation/tier1-queue.md`). It starts with
  `python3 scripts/backlog/coverage.py --linear`.

The old plan is closed. `python3 scripts/plan_backlog.py --dry-run` prints
it for inspection; no command files, refreshes or reprioritizes it.
