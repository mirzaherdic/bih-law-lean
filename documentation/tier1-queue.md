# The Tier 1 queue guard (MH-2298)

The rule is in `docs/roadmap.md`, "The bounded queue". This is how to use the guard and how to verify it.

| File | Holds |
|---|---|
| `scripts/backlog/tier1.json` | the owner's frozen lists (core acts, issues approved before the cutover, owner's issues, gap audits), the core gaps, the limits |
| `scripts/backlog/tier1.py` | the checks; no network |
| `scripts/queue.py` | `add`, `check`, `audit`, `handoff`, `park`, `list` |
| `scripts/backlog/tier1-register.json` | the finite register: every core act, missing act and absence in the 14 legal orders, with its issues (MH-2299) |
| `scripts/backlog/coverage.py` | what of the register is covered now, and the remainder; `test_coverage.py` |
| `scripts/backlog/closure.py` | the open candidates and searches of the core acts, for the closure audit; `test_closure.py` |
| `scripts/backlog/test_tier1.py` | tests on a fake Linear; they write no real issue |
| `documentation/leads/out-of-scope/mh-123.jsonl` | leads parked by an issue |

## Filing a follow-up

```bash
# extraction or a search on an approved core act
python3 scripts/queue.py add --title "Extract norms: FBiH Zakon o radu, part 2" --body-file body.md --core-act fbih/zakon-o-radu
# ingestion of a missing core act
python3 scripts/queue.py add --title "Ingest civil procedure laws, part 2" --body-file body.md --core-gap civil-procedure
# certification and cross-checks: the findings named in the title are the reference
python3 scripts/queue.py add --title "Certify: … (batch 2): BIH-0101, BIH-0102" --body-file body.md
python3 scripts/cross_check_issue.py BIH-0101 > body.md
python3 scripts/queue.py add --title "Cross-check: BIH-0101" --body-file body.md
# an act outside the core that a core provision cannot be decided without
python3 scripts/queue.py add --title "Ingest …" --body-file body.md --dependency dependency.json
```

`--dry-run` runs every check, reads Linear and files nothing. `dependency.json` (`finding` is optional):

```json
{"needs": "the act, and the provision in it",
 "core_act": "fbih/zakon-o-radu", "provision": "čl. 12 st. 1",
 "decision": "what about that provision cannot be decided without it, and how the answer changes",
 "finding": "BIH-0101"}
```

`add` writes the reference as a JSON block at the end of the body; do not write or edit it by hand. It refuses (exit 2,
nothing filed) when:

- there is no reference, or an act, gap, provision or finding in it does not exist or is not approved;
- a finding cites no core act, is not live, or (certify, cross-check) is not an open candidate; a cross-check also needs
  a first proof;
- a cross-check's title is more than its ids, or its body is not word for word what `cross_check_issue.py` prints. The
  guard's messages name ids and statuses only, so a blind session may read them;
- an ingest names only a core act (allowed for "Re-ingest …"), or the title names an act outside the core without a
  dependency;
- the title is a planning issue, a maintenance round or a retrospective sweep;
- `max_open` issues are open, or a reference has used up its number of searches, ingests or extractions (`limits`;
  issues of every state count, so discovery on one act ends).

An open or deferred issue with the same title, or a cross-check of the same finding, is a duplicate: exit 0, nothing filed.

The guard checks that the evidence exists, not that it is a good reason. Whether a dependency is indispensable is the
session's judgment, and the `decision` text is there for the final audit to read.

## Core gaps

A gap names a domain, its legal orders, the most acts it may bring in and the audit that approved it (`approved_by`). The five
from MH-2298 are the ingests the owner approved by number. A session that ingests an act for a gap adds its folder to the
gap's `acts` in the same PR; from then on it is a core act. Its main domain (`domains.json`) and legal order must be the
gap's. New gaps came only from the audit in `gap_audits` (MH-2299: ten gaps). The frozen lists are pinned by a hash in
`tier1.py`: only the owner's decision changes them.

## Coverage and the remainder (MH-2299)

```bash
python3 scripts/backlog/coverage.py            # table by legal order and the remainder; exit 1 while there is one
python3 scripts/backlog/coverage.py --linear   # exit 1 when a remainder has no open issue: the command for MH-239
```

`coverage.py` does not look at what became of the findings or at how much of an act each technique covered:
`python3 scripts/backlog/closure.py --linear --ids` does (MH-239; result: `docs/releases/v1.0-readiness.md`).

The register was closed on 26 December 2026. Nothing is added to it by discovery; a new core gap is the owner's decision.
Whether an act is in `corpus/`, has all its norms and was searched is read live, so finished work needs no edit. States:

- **covered / partial**: in `corpus/`; partial names what is lacking (text, norms, candidate search).
- **missing**: it exists and is to be ingested, by the entry's `issues` or its `batch`. **unavailable**: it exists and no source can be read.
- **inapplicable**, with a basis: `confirmed_absence` (the official act lists or registers were read) or `competence`
  (another level regulates the matter; no gazette search of its own). **unknown** is neither: whether it exists is not settled.

A session that ingests a missing act:

1. adds its folder to the `acts` of the gap in `tier1.json` (above);
2. gives it the register's title, or puts `"dir": "rs/…"` in its entry when the official title differs; then
   `coverage.py` shows it as partial or covered instead of missing;
3. removes `text_gap` when it completed the text of an excerpt; when the missing text cannot be found on any source, renames it to
   `text_limit`: the act then counts as covered, and the gap is printed under "Recorded limits" for v1.0;
4. when an act turns out not to exist, to be repealed or to have no readable source, writes `state`, `basis` and `evidence` into its entry.

A batch with `"issue": null` was approved and not filed, because the queue was at its limit. The first Tier 1 session that
finds room files it (`queue.py add`, with the batch's title and its `gaps` or `acts` as reference; body: the batch's entries and
the steps above). Its number need not be written here: `--linear` finds a batch by its title.

`dependencies` has this audit's decisions on acts outside the core. `optional_leads` and `parked_issues` are not in the
queue: only the owner moves them.

## Before a session starts

`python3 scripts/queue.py check MH-123` (deliver skill, step 1) admits an issue approved before the cutover, an issue of
the owner's list, or one whose block still holds. Everything else is handed back to the Backlog. This also stops issues
filed by an old copy of `queue.py` in a worktree from before MH-2298, or by hand. MH-239 is admitted only when nothing else is open,
leaving out issues that MH-239 directly blocks (they wait for it; an issue that also blocks MH-239 counts). `check` and `audit`
use the same rule. An issue left out is not admitted by that: it still needs its own reference or authorization.

To add work of their own, the owner files it with `queue.py add`, or adds its number to `owner_issues` with the hash.

## Handing off to the final audit (MH-2708)

```bash
python3 scripts/queue.py handoff --finished MH-123   # deliver skill, step 5: MH-123 is this session's merged issue
python3 scripts/queue.py handoff --dry-run           # what it would do now; writes nothing
python3 scripts/queue.py handoff                     # by hand, when no session is running
```

It moves MH-239 from Backlog to Todo when no open issue is left that MH-239 waits for and every issue that blocks MH-239 is
finished. Otherwise it changes nothing and names what is left (exit 0). It files nothing and may be repeated: an MH-239 in
any state but Backlog (also Done) is left alone. The calling session's issue is still In Progress then, so it is made a
blocker of MH-239: the runner starts the audit only when that issue is closed.

Two cases need the owner:

- An issue that blocks MH-239 was handed back to the Backlog. The runner would not start the audit either. Finish or cancel
  the issue, or remove the relation, then run the command by hand.
- The last sessions ended at almost the same moment, each while the other's issue was still In Progress. Then none moved
  MH-239. Run the command by hand once `queue.py list` shows nothing open.

## Leads outside the scope

```bash
python3 scripts/queue.py park --issue MH-123 --title "…" --reason "why it is not Tier 1" --act fbih/…
```

One line in a file of that issue, committed with its PR. Nothing reads it automatically and no issue is filed.

## Verifying

```bash
python3 -m unittest discover -s scripts/backlog   # the guard, the queue and the closed plan; no network
python3 scripts/queue.py audit                    # reads Linear: every open issue that may not run (exit 2 if any)
python3 scripts/plan_backlog.py                   # refuses; --dry-run prints the closed plan
```

The tests also run in every PR (`scripts/check_all.py`, "queue policy tests"), so a changed seed or a wrong gap act fails CI.
