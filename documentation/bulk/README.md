# Bulk runs of the supported searches (MH-508)

Lexifina rollout 3. Bulk runs take their acts from the coverage ledger (`documentation/ledger/`, MH-507). For each
act they triage the material the deterministic tools take and run those tools where an evidence-linked input
exists. They then write, in one place, what was searched, what was not and why, and the raw leads for a session
to reread. There is no second legal parser and no new solver. Lean searches only schedules a session wrote from the
article text, and `scripts/discovery/run.py` validates every schedule against `corpus/` first.

| File | What |
|---|---|
| `scripts/bulk/triage.py` | leads per act: threshold-shaped clauses grouped by article and measure kind, categories, permissions next to duties, sets, exceptions, composition rules, definitions, bound-order dead-rule leads; ranked by domain impact |
| `scripts/bulk/batch.py` | the batch runner: `run`, `check` (CI), `record` (a draft applicable-analysis record) |
| `scripts/bulk/category_screen.py` | MH-538: classes the triage's category (`finite_case`) and composition (`joint_compliance`) leads: `single`, `delegated`, `open`, `sanction`, or `pair` (another rule of the article on the same category value or body, to read); leads only. MH-1446: Cyrillic acts too, and act directories instead of a batch (`category_screen.py corpus/rs/ACT … --summary`) |
| `scripts/bulk/reading_leads.py` | MH-532: per act, the provisions to read for the reading techniques: express domain clauses with the parts and headings (`gap`), transitional and final provisions and dates (`temporal_scope`), time limits counted from an entry into force, marked where an amending act wrote them (`impossible_duty`), exclusive 'i' leads and references into paragraphs an amendment moved (`dead_rule`); leads only |
| `documentation/bulk/<id>/batch.json` | a batch's scope and budget, by hand |
| `documentation/bulk/<id>/steps/` | step outputs (generated) |
| `documentation/bulk/<id>/outcomes.jsonl`, `candidates.json`, `REPORT.md` | consolidated coverage outcomes, raw leads, the report (generated) |
| `documentation/bulk/<id>/state.json` | each step's input key and last runtime (generated) |
| `documentation/bulk/<id>/REVIEW.md` | the session's review of the leads, by hand |

```bash
python3 scripts/bulk/triage.py --outstanding --summary                      # rank every open act (about 65 s)
python3 scripts/bulk/triage.py --outstanding --domain labour --technique threshold_grid --limit 5
"$BIH_BURST_ROOT/bin/lake" build                                            # discovery needs the built library
python3 scripts/bulk/batch.py run documentation/bulk/<id>                   # only the steps whose inputs changed
python3 scripts/bulk/batch.py run documentation/bulk/<id> --force           # everything again, every schedule searched
python3 scripts/bulk/batch.py check --all                                   # CI: never searches
python3 scripts/bulk/batch.py record documentation/bulk/<id> > draft.json   # then complete it by hand
```

## A batch

`batch.json` names the acts (`acts`), or how to take them from the ledger (`select`: `technique`, `domain` (a list),
`jurisdiction`, `limit`; the open acts with norms, ranked by triage priority), and a `budget` (`max_schedules`,
`max_assignments`, `max_grid_points`). The scope is resolved once and then frozen (`steps/select.json`). A later
ledger rebuild, such as the one the batch's own record causes, does not move the batch onto other acts.
`--reselect` resolves the scope again.

| Step | Tool | Output | Skipped when |
|---|---|---|---|
| select | the ledger's `outstanding.jsonl` or the listed acts | `steps/select.json` | the spec is unchanged |
| triage | `triage.py` | `steps/triage.jsonl` | per act: its fingerprint, `triage.py` and the schedules are unchanged |
| discovery | `run.py --search --resume --only <the scope's schedules>` (Lean) | `steps/discovery.json` | every schedule's input key (its probe file, the Lean library it imports, the toolchain) is unchanged |
| definitions | `scripts/corpus/definitions.py` on the scope | `steps/definitions.json` | the acts' text and `definitions.py` are unchanged |
| joint | the joint-compliance pilot modules (`JOINT_PILOTS` in `batch.py`) | `steps/joint.json` | the modules are unchanged |
| consolidate | `batch.py` (a function of the step outputs alone) | `outcomes.jsonl`, `candidates.json`, `REPORT.md` | — (writes only what changed) |

`run.py` itself is resumable (MH-508): `--only ID…` and `--act DIR…` select schedules for `--search`, and `--resume`
skips a schedule whose stored input key (`scripts/discovery/answer-inputs.json`) is unchanged.

**Idempotence and deduplication.** Outputs are sorted and carry no clock time. Leads are keyed (act, source,
provisions, kind) and listed once. A discovery collision is matched against `findings/records/`
(`duplicate_of`) and a definition question against the `definition_defect` findings of its act (`related`). The
batch writes nothing to `findings/records/` or to `documentation/screening/`. A rerun on unchanged input does no work
and rewrites nothing. `scripts/bulk/test_bulk.py` checks this on a fictional act, and the MH-508 batch showed it
(below). `check` warns when an act has changed since the scope was resolved: the batch then describes an earlier
text, like a stale ledger entry, and the next `run` triages that act again.

**Budget and limits.** A schedule over the budget is listed `over_budget` and not searched. Triage enumerates
nothing: an eligible group is a place to write a schedule, never a search. Its heuristics miss shapes and over-match
others (the first MH-508 run's only dead-rule lead was a ladder of bands, and the heuristic was tightened), so a
triage count is not coverage. Groups carry `tool`. MH-508 marked days, months, years, ages, persons, hours and dates
`counted_unit`, which run.py's evidence check did not take; since MH-525 it takes them (`COUNTED_UNITS`, dates as days
from a stated epoch: `docs/method/discovery.md`, "Deterministic discovery"), so every group is `schedule` (triage VERSION 3).

## What still needs a session (agent semantic modelling)

| Technique | Batch does | The session does |
|---|---|---|
| `threshold_grid`, `finite_case` | triage groups; a fresh Lean search of every schedule of the scope; unsupported provisions from the schedules' `outside` | writes schedules from the article text for the eligible groups (measures, endpoints, features, exceptions with their readings: `docs/method/discovery.md`, "Deterministic discovery"); rereads each raw collision |
| `definition_defect` | `definitions.py` on the scope; the questions (circles, two definitions in one scope) | reads each question against the whole act, records the answer (a `REVIEW.md`) |
| `joint_compliance` | reports the pilot results for the scope's acts; composition leads | formalizes composition rules by hand (`BihLaw/Collective.lean`, experimental, no finding kind) |
| `dead_rule` | bound-order leads | reads every condition ('i' against 'ili'); proves `DeadRule` |
| `semantic` | nothing | the ordinary reading |
| `impossible_duty`, `gap`, `temporal_scope` | nothing (`reading_leads.py` lists the provisions to read) | compliance conditions, the act's express domain, dates and transitional clauses |

**How the unattended runner invokes it.** There is no separate agent step inside `batch.py`. A bulk issue (MH-509,
MH-525, a domain "Find candidates" stage that chooses to use a batch) is run by the agent runner like any other
issue, through `.claude/skills/deliver-issue/SKILL.md`. The session:

1. creates or reuses `documentation/bulk/<id>/batch.json` and runs `batch.py run`;
2. reads `REPORT.md`, writes schedules for eligible groups where the text allows (and records the rest
   `unsupported` with the reason), and runs `batch.py run` again: only the new schedules go to Lean;
3. rereads every lead in `candidates.json` and writes `REVIEW.md`; a new candidate is added (`docs/method/findings.md`) only
   after the articles are reread (`docs/method/findings.md`, "Recording a finding"), then goes through the usual certify
   batch and blind cross-check; a machine draft is never certified alone;
4. writes the applicable-analysis record (`batch.py record` gives the draft; every `todo` is the session's), rebuilds
   the ledger (`ledger.py`) and commits the batch directory with them.

A batch that is too big for one session is continued in the same directory: the state and the frozen scope carry
over, and the next session's `run` does only what is left.

## The MH-508 batch (`mh-508/`)

Eleven acts in eight domains: the state ZJN and the FBiH Zakon o bankama (the earlier schedules), the state
Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza (two new schedules, čl. 18 st. 2 and st. 3), the RS
and FBiH Zakon o radu, the RS Zakon o PIO, the USK Zakon o policijskim službenicima and Zakon o unutrašnjim
poslovima (MH-500's deferral), the USK Pedagoški standardi za osnovno obrazovanje, the RS Zakon o visokom obrazovanju
(the MH-364 joint pilot), and the RS Zakon o obaveznom zdravstvenom osiguranju (taken by `select` from the ledger:
the health act with the highest triage priority).

| | Result |
|---|---|
| Schedules searched (fresh Lean search) | 9 (7 earlier, 2 new); the earlier answers equal the stored ones; the new ones: no overlap, no gap |
| Raw collisions | 6: 2 duplicates (BIH-0075, BIH-0084), 4 settled; no new candidate |
| Unsupported (schedules' `outside`) | 28 provisions |
| Eligible groups without a schedule | 60 (13 KM or percentage, deferred to MH-509; 47 counted units, deferred to MH-525) |
| Definitions | 162; 10 questions, all read, none a defect (`mh-508/REVIEW.md`) |
| Findings added | none |
| Record | `documentation/screening/mh-508.json` (ledger rebuilt) |

Runtime on the runner host (two build slots shared): triage of all 226 extracted acts 65 s; the batch cold
(scope, triage of 11 acts, 9 Lean searches, definitions) 53 s, and 46 s with `--force` (29 s of it Lean); a rerun
of unchanged input 0.1 s, with "outputs: unchanged (nothing to do)" and no file rewritten. After the ledger rebuild
and after `--force`, the step keys, `answers.json`, `outcomes.jsonl` and `candidates.json` were byte-identical; only
the runtimes in `state.json` and `REPORT.md` changed.

## The retrospective sweep (MH-509, `mh-509/`)

Lexifina rollout 4 rechecks the whole processed corpus with the enhanced techniques. It does not redo ingestion,
extraction or a pilot's still-valid evidence. It is one batch over every act that had `norms.jsonl` at the start
(`batch.json` lists the 229 acts of 259 that had norms; a list, not a `select`, so a change of `triage.py` cannot move the scope), plus a checkpoint kept by `scripts/bulk/retro.py`:

| File | What |
|---|---|
| `mh-509/retro/snapshot.json` | the corpus at the start (2946c12): every act, its fingerprint and version, the findings citing it, and for the 30 acts without norms the issue that extracts them (MH-75 tax laws, MH-81 company laws) or why none does (context acts ingested for one finding, constitutional instruments mapped into the FBiH Constitution) |
| `mh-509/retro/dispositions.json` | by hand: which issue owns each open technique by domain, the decision on `semantic`, findings rechecked, results, throughput |
| `mh-509/retro/findings-screen.jsonl` | each finding with the enhanced checks whose tool or lead touches its provisions (threshold groups, category and composition leads, definition questions, temporal reasoning) and whether they ran |
| `mh-509/retro/progress.json`, `RETRO.md` | the checkpoint (per act and technique: ledger status, owner) and the consolidated report |
| `mh-509/steps/amendment.jsonl` | `scripts/bulk/amend_sweep.py`: `amendment.py`'s look-back lint over the acts the ledger listed pending, resumable, the corpus loaded once |

```bash
python3 scripts/bulk/batch.py run documentation/bulk/mh-509                 # the batch (resumes; 0.1 s when unchanged)
python3 scripts/bulk/amend_sweep.py documentation/bulk/mh-509/steps/amendment.jsonl --outstanding   # resumes per act
python3 scripts/bulk/retro.py build documentation/bulk/mh-509              # after a record and a ledger rebuild
```

The first session (MH-509) took the techniques a script can carry across all 229 acts. `definition_defect`: every
definition (1725) and every question (59) read, and the technique is now searched on every extracted act; two
candidates came out of it (BIH-0419, BIH-0420). `amendment_regression`: every consolidated act amendment.py can rebuild
was linted (none has a defect only after its amendment), and the rest are `unsupported` (their edits do not record the replaced text). Triage covered every act.
The rest is owned by three bulk continuations that share the checkpoint: MH-531 (schedules, category and composition
leads, threshold rechecks of findings), MH-532 and MH-533 (the reading techniques and the temporal rechecks of findings,
split by domain). The ordinary reading of acts an earlier domain stage searched is not redone wholesale; its reading
is not recorded per provision, so `semantic` stays pending there and is reopened only where a lead points to it.
MH-533 took the reading techniques for education, property, internal affairs, spatial planning, constitutions,
elections and other (101 acts), in parallel with MH-532, with its own lead script: `scripts/bulk/reading_screen.py` lists,
per act, the provisions those techniques look at (the same shapes as `reading_leads.py`; one of the two should absorb the
other): express domain clauses (`gap`), transitional and final provisions (`temporal_scope`), time limits counted from an
entry into force or to a date, marked when an amending act wrote them (`impossible_duty`, the BIH-0409 shape), 'i'-joined
exclusive conditions and references into articles an amendment restructured (`dead_rule`, the BIH-0407 shape). The leads
of 98 acts and the whole text of the acts no finding cited were read; the readers' notes and candidates are in
`mh-509/steps/reading-mh533.jsonl` (8 recorded, BIH-0440 to BIH-0447; 34 left to MH-543). The rest of each act beyond
the leads is dispositioned, not owned (`reading_rest_of_act` in `retro/dispositions.json`): the ledger shows those
pairs `partial`, and `retro.py` names as owner the issue an entry is deferred to when that issue has no record yet.
Unlike the ledger, the retro outputs are not checked in CI: they describe the ledger and findings at their last build.
A session that continues the sweep runs `retro.py build` before and after its record.

**MH-531 (continuation 1, the KM and percent groups).** All 74 eligible triage groups of KM amounts and percentages
were read in full and dispositioned (`documentation/screening/mh-531.json`, `retro/dispositions.json`). Most percentage
groups are not grid material: a share of another quantity (a ratio of two amounts or counts), a computed outcome (a fee
as a range of rates, an allowance as a share of a salary), a single rule with nothing to set against it, or two rules
that answer different questions; each is recorded `unsupported` with its reason, never as "no defect". Three became
schedules: `pppnip-24` (state Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 24: a gap at a
principal debt of exactly 30.000 KM, BIH-0448), `zkonc-rs-30j` (RS Zakon o koncesijama čl. 30j: no overlap, no gap) and
`odvi-fbih-9` (FBiH Odluka o velikim izloženostima čl. 9 with čl. 14 as an exception: one raw collision, settled). With
MH-525 merged, three counted-unit schedules followed: `fpio-140` (FBiH ZPIO čl. 140, a date measure: BIH-0192 found
again as positive control), `usk-pson-41` and `usk-pspo-12` (USK pedagogical standards: incumbents with 'preko 25' and
'manje od 25' years of experience leave exactly 25 years without an outcome; BIH-0449, BIH-0450). Two RS and state groups
a schedule could take need run.py words first (RS Zakon o bankama čl. 111: 'Zabranjeno je … koje prelazi', 'ne smije
preći'; PDV pravilnik čl. 94: amounts written 'konvertibilnih maraka'); they, the remaining counted-unit groups and the
category and composition leads went to MH-538. `run.py` now reads whole KM amounts without decimals ('preko 30.000 KM')
and Roman article numbers (`čl. XII`). The 17 findings these groups and schedules touch were reread
(`findings_reviewed`): none changed.

**MH-538 (continuation 4).** `run.py` now reads the currency written out ('800 konvertibilnih maraka'), 'Zabranjeno je
… koje prelazi' as the ceiling of a prohibition, 'može biti najviše do' as a duty's maximum, 'nemaju 30 godina' as
fewer than 30, and rules read a contrario (cited '… (a contrario)', `docs/method/discovery.md`). Four schedules: `zbanke-rs-111`
(RS Zakon o bankama čl. 111 st. 1–3, no overlap) and `pdv-pravilnik-94` (PDV pravilnik čl. 94 st. 5–6, no overlap, no
gap; st. 6 an exception to st. 5's a contrario part), MH-531's two deferrals; `usk-zoo-167` (no overlap, no gap) and
`rs-zor-192` (BIH-0061 found again; the grid's verdict is 'genuine' at the level of conditions, the rejection by lex
specialis stands) among the counted-unit groups. The 31 counted-unit groups that touch existing findings were read and
recorded (most are not grid material; class-size bounds on a count as the conduct are not supported), and their
findings reread (none changed). `scripts/bulk/category_screen.py` classes the triage's 956 category and 261
composition leads (single, delegated, open, sanction, pair; `steps/category-screen.jsonl`); the 134 pair leads were read
(no candidate), the rest recorded `unsupported` by class. The 103 counted-unit groups that touch no finding went to
MH-548. Record: `documentation/screening/mh-538.json`.

**MH-548 (continuation 6, the rest of MH-538).** The 103 counted-unit groups that touch no finding (74 periods, 18
counts, 9 dates, 2 ages in 53 acts) were read in full, each with its article. Five ladders became schedules: `fpio-81`
(FBiH ZPIO čl. 81 st. 2, the floor of the lowest pension by years of service: no overlap, no gap), `usk-pson-11` (USK
primary-school standards čl. 11 st. 5, posts by pupils: no overlap, no gap), `usk-zso-155` (USK Zakon o srednjem
obrazovanju čl. 155, the assistant director by pupils: one raw collision at 200 pupils, two permissions, not a
candidate), `rs-zozo-73` (RS Zakon o obaveznom zdravstvenom osiguranju čl. 73, nursing leave by the child's age: a gap at
15 years, BIH-0535) and `fbih-pbu-145` (FBiH Pravilnik o bližim uvjetima prostora čl. 145, floor area per bed by age: a gap
at 7 years, BIH-0536; the overlap at 2 years is two minimum areas). The other 98 are recorded `unsupported` with their
reasons, never as no defect: single rules, rules that answer different questions, periods from events, computed dates
and sums, eligibility floors of different persons, compositions, bounds on a count as the conduct, express exceptions,
permissions, and age bands whose endpoints the text leaves to ordinary usage. The record's entries name the same
provisions as MH-538's deferrals, so they supersede them in the ledger. MH-538's 6-hour lead (USK Zakon o predškolskom
odgoju i obrazovanju čl. 5 st. 5–6) is not a candidate: the bylaw's staffing by 'cjelodnevni'/'poludnevni boravak'
carries no hours and its rows are jointly satisfiable for a 6-hour group. Reading that bylaw found BIH-0537 (čl. XIV st. 7:
no number of meals for 9- to 11-hour programmes; the triage does not read counts written '4-satni'). `run.py` now reads
the accusative 'stariju od'/'mlađu od' and items numbered '1)'. Record: `documentation/screening/mh-548.json`.
