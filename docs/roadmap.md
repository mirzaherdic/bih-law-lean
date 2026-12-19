# Roadmap and queue

The project runs unattended: the agent runner works one Linear issue at a time (team MH,
label `BiH-Law`, state Todo), and every session leaves the next issue(s) behind. This file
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

1. **Bootstrap.** Toolchain builds on the runner and in CI; the demo proves.
2. **Sources.** `corpus/SOURCES.md` lists, per legal order, where official texts can be
   read for free, how to fetch them, and their licence position; `corpus/sources/` records where single acts'
   texts came from, one file per legal order. Fetch scripts in `scripts/corpus/`.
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
      (`python3 scripts/ledger/ledger.py`, `documentation/ledger/`). Candidates into `findings.json`. A stage may
      run its supported searches as a bulk batch (`scripts/bulk/batch.py`, `documentation/bulk/README.md`).
   4. *Certify <domain> (batch N)*: up to 5 candidates per issue formalized and proved (they stay
      `candidate` with `lean` set), or rejected.
   5. *Cross-check: BIH-xxxx, …*: filed by each certify batch for the findings it proved (at most 5
      per issue, medium priority). A fresh session formalizes them again without opening the first
      modules, compares the two, and only then marks them `certified` (`docs/method/cross-check.md`, "Cross-check").
5. **Cantons.** The same sweeps for cantonal laws in the domains cantons legislate
   (education, health, police, spatial planning), one canton per sweep, with the same coverage report for
   extraction and the same applicable-analysis record for each candidate search.
6. **Maintenance.** Monthly: check the gazettes for amendments to ingested acts; re-ingest them; run
   `python3 scripts/maintenance/delta.py` on the round (`docs/method/maintenance.md`, "Maintenance: amendments": validated edits,
   affected provisions, dates with evidence or explicitly unknown, pre/post lint, findings and ledger entries to
   recheck, window overlaps) and commit its one consolidated report; re-run only the affected candidates and ledger
   entries; mark findings an amendment resolved as `rejected` ("resolved by …"). No issue per act or amendment.

## Keeping the queue alive

The whole plan above is filed in Linear by `scripts/plan_backlog.py` (low priority, in plan
order, each domain's stages blocking each other), so the runner always has work and runs
domain by domain. The last planned issue, "Plan: review coverage and file the next backlog",
extends the plan, so the queue never runs dry.

Sessions still file follow-ups with `python3 scripts/queue.py add` (medium priority, so they run
before the planned backlog):

- the next certify batch when candidates remain;
- a "Cross-check: BIH-xxxx, …" issue for the findings a certify batch proved (body from
  `python3 scripts/cross_check_issue.py BIH-xxxx …`), not blocked by anything;
- the remainder of an issue that was too big for one session;
- a gap the issue revealed (a missing framework law, an act that needs hand consolidation).
- a technique a candidate search recorded as `deferred` (`docs/method/candidates.md`, "Applicable analysis in every candidate
  search"), unless an open issue already takes it (the Lexifina rollout issues take the bulk and retrospective
  searches: MH-508 to MH-510, and the retrospective sweep's continuations MH-531 to MH-533, which take their work from the
  coverage ledger `documentation/ledger/outstanding.jsonl` and the checkpoint `documentation/bulk/mh-509/retro/`);
  never one issue per act or provision.

Rules:

- Before adding, check that no planned or open issue already covers it (`python3 scripts/queue.py list`
  and the planned titles in `python3 scripts/plan_backlog.py --dry-run`).
- Order follow-ups with `--blocked-by` when one needs another's output.
- Each issue is small enough for one session (about 2 hours). Write its body for a session
  with no other context: what to do, which files change, when it is done.
- Record each finished issue in `docs/progress.md` (one line, newest first).
