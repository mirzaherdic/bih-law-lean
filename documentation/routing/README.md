# Which Claude model works on what (pilot, MH-2329)

**Status on 26 December 2026: built and tested, not active.** Every session still runs on Opus. The model is chosen on the
runner host, outside this repository, so routing starts only when the owner deploys it ("Deploying" below).

## Where the model is chosen

`monitor.py` in `$BIH_BURST_ROOT` (`~/.local/state/bih-law-burst`) copies `claude_model` from `window.json` to `settings.json`. The runner
passes it as `--model` to `$BIH_BURST_ROOT/subscription-claude`, which starts Claude. That wrapper serves only this project, and
the runner's prompt in its arguments names the issue, its title and why an earlier session stopped. So the router sits there: Tact,
the owner's settings and the provider defaults stay as they are.

## The rules

`scripts/routing/policy.json` holds the table, `scripts/routing/route.py` applies it.

| Work | Model | Then |
|---|---|---|
| Maintenance, tooling, CI, configuration (any sign of it in the title) | Opus | deferred if Opus is missing, also on retries |
| Certify, cross-check, find candidates | Opus | deferred if Opus is missing |
| Ingest, ingest with extraction, several types, unrecognized titles | Opus | deferred if Opus is missing |
| "Extract norms: …" alone | Sonnet | Opus after a failed session or when Sonnet is missing; then it stays on Opus |
| Helper `field_extraction`: numbers, dates, gazette numbers, metadata, with a deterministic check | Haiku | Sonnet, then Opus |
| Helper `norm_fields`: who, which court, whether, exceptions | Sonnet | Opus |
| Helper `proof_fixed`: a proof whose statement is fixed | Sonnet, one repair | Opus |
| Helper `proof_compile_error` | Sonnet | Opus |
| Helper `second_opinion` on candidates | Sonnet | none: skipped when Sonnet is missing |

- An ingest stays on Opus although fetching is simple: the same session applies amendments, which is legal reading.
- A session stopped by a usage limit, a hang or a sign-in problem goes on with the same model: that is no failure of the work.
- An issue whose earlier session is not in the record stays on Opus.
- The router sees only the title. A Sonnet session that meets repository work, an exception it cannot settle or
  conflicting readings gives that part to an Opus helper.

## Helpers

A session asks for the model and passes it to the Agent tool:

```bash
python3 scripts/routing/route.py task proof_fixed                # prints sonnet, or opus while the pilot is off
python3 scripts/routing/route.py task proof_fixed --failed 2 --reason "type mismatch after the repair"
python3 scripts/routing/route.py task norm_fields --maintenance  # anything that touches scripts or CI: always opus
```

- **Fixed proofs.** Write the module with `sorry` for each proof, keep a copy, let the helper fill it in, then run
  `python3 scripts/routing/proof_guard.py FIXED.lean PROVED.lean --compile`. It rejects a changed statement, assumption or
  definition, commands or comments inside a proof, shortcuts, and a Lean version other than `lean-toolchain`. A statement that turns out
  wrong goes back to the session; the helper never changes it. The audit and the build of step 3 still apply.
- **Blind work stays blind.** A helper of a cross-check session gets nothing the session itself may not open.
- **A second opinion only adds.** No candidate is dropped because a model disagrees; the session decides on the text and records why.
- A helper costs about 34,000 tokens before it does anything (measured below). For one short proof the session is cheaper
  doing it itself; use a helper for several proofs or long field lists at once.

## Results so far

### Regression cases (26 December 2026)

Norms already in the corpus: FBiH Zakon o radu čl. 111, state Zakon o PDV-u čl. 5, state Zakon o zabrani diskriminacije čl. 13. Fields:
`scripts/routing/cases.json`, checked with `regress.py`. Proofs: the four theorems of `scripts/routing/fixtures/fixed.lean`, checked with `proof_guard.py --compile`.
Helpers at low effort; the models were confirmed in the transcripts.

| Task | Haiku 5.5 | Sonnet 5.6 | Opus 5.6 |
|---|---|---|---|
| 18 fields, right answers per run | 18, 17 | 18, 18 | 18 |
| 4 fixed proofs | not tried | all proved, second compilation | all proved, first compilation |
| Tokens per helper, as the Agent tool reports them | 34,945; 35,580 | fields 34,274; 34,242, proofs 34,162 | fields 34,309, proofs 33,068 |

- Haiku's wrong answer is again about venue: it said the court of general jurisdiction loses its competence (čl. 13 st. 1 says
  the other courts are added to it). The issue reports that Haiku reversed a venue rule in the earlier benchmark of the same day. All its numbers were right.
  Hence `norm_fields` starts at Sonnet and Haiku keeps only numbers, dates and metadata.
- The check finds such an error only because the expected answers are known. On a new act nothing deterministic would.
- One or two runs per model on three articles show that a route is not obviously broken, not that quality is equal.

### Real issues: the Opus baseline

`python3 scripts/routing/report.py --since 2026-12-25 --task norm_extraction --ci`, run on 26 December 2026. "Accepted" is the session's outcome
`implemented`; minutes and API list price are medians per accepted issue. The list price is not subscription use.

| Task | Model | Issues | Accepted | Extra sessions | Failed CI runs | Minutes | List price USD |
|---|---|--:|--:|--:|--:|--:|--:|
| norm_extraction | Opus 5.6 | 81 | 81 | 0 | 1 | 44 | 3.96 |
| norm_extraction | Sonnet 5.6 | 0 | - | - | - | - | - |

Weekly allowance: 618 accepted issues of all types for 61 percentage points in the same period, 10.1 per point. The meter covers the whole
subscription in whole points while up to 12 sessions run, so it cannot be split by task or model; compare it between periods with a similar mix.
Rework and missed legal issues are in no log: take the matched issues' cross-checks and later corrections.

### What is kept

| Route | Decision |
|---|---|
| Maintenance on Opus | fixed, whatever the pilot shows |
| Extraction on Sonnet | undecided: no real issue has run on it |
| Fixed proofs on Sonnet | allowed in the pilot: a wrong proof cannot pass the guard and the kernel |
| Numbers and metadata on Haiku, norm fields on Sonnet | allowed in the pilot, with a check of every field |
| Everything else | Opus |

**The remaining queue offers few cheaper sessions.** On 26 December every "Extract norms" issue was already in progress on Opus, and
the waiting ones are candidate searches, certifications, cross-checks and one unrecognized title: all Opus by the table. A live comparison of extraction needs
new Tier 1 extraction issues; none may be filed only for the pilot.

## Deploying (owner, on the runner host)

1. Copy `scripts/routing/route.py` and `scripts/routing/policy.json` to `$BIH_BURST_ROOT`. Copy them again after a change here.
2. In `$BIH_BURST_ROOT/subscription-claude`, replace the `exec` line at the end with:

   ```bash
   root="$(dirname "$0")"
   start=(/usr/bin/python3 "$root/admission_gate.py" "$claude" "$@" --effort low)
   [[ -f "$root/route.py" ]] && exec /usr/bin/python3 "$root/route.py" launch -- "${start[@]}"
   exec "${start[@]}"
   ```

   Running sessions are not affected. Without a switch file the router keeps Opus and only records.
3. Start the pilot: `echo '{"mode": "pilot"}' > "$BIH_BURST_ROOT/routing.json"`. Add `"unavailable": ["sonnet"]` for a missing model.

**Back to Opus only:** delete `routing.json`. It applies to the next session or helper; nothing needs a restart.

Decisions are appended to `$BIH_BURST_ROOT/routing.jsonl`: issue, task, attempt, model, previous model, escalation reason. The model
that really ran is in the session log, which `report.py` reads. When Opus is missing, the router answers like a usage limit, so the runner
waits an hour and resumes the same issue.

The switch also governs helpers: `route.py task` reads the same file, so setting it without steps 1 and 2 starts the pilot for helpers only.

## Tests

`python3 -m unittest discover -s scripts/routing` (in the preflight; no network): maintenance first, mixed titles, missing models, escalation,
second opinions, the launch through real processes, weakened statements, the reversed venue rule.
