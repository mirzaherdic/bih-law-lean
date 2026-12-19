# Competitive intelligence (MH-661)

A daily, deterministic watch on other projects that formalise law, so the owner hears about new
countries, BiH competitors and methods worth taking without paying for an agent session. No LLM
runs: one Python script compares three public sources with yesterday's state and reports only
what changed, with links.

| Part | Where |
|---|---|
| Monitor (Python 3 standard library) | `scripts/intel/monitor.py` |
| What it watches and how it filters | `scripts/intel/config.json` |
| Tests (fictional data, no network; run in CI) | `scripts/intel/test_monitor.py` |
| Schedule (daily 05:17 UTC, and by hand under Actions → "Competitive intelligence" → Run workflow) | `.github/workflows/intel.yml` |
| State and every report | branch `intel-state` (`state.json`, `reports/<date-time>.md`) |
| Where reports arrive | one comment per report on the open GitHub issue with label `intel` (created by the first run that has something to say). GitHub notifies watchers of the repository |

## Sources and what counts as meaningful

- **Lexifina** (GitHub organisation `lexifina`, about 1 300 repositories):
  - a new repository. `bosnia-*` and other BiH names go under BiH. `lean-*` is a new Lean
    formalisation. Other names are new jurisdictions or collections. Repositories of scanned law
    waiting for OCR (`*-ocr-queue`) are counted on one line.
  - new commits in watched repositories or paths (`config.json` → `lexifina.watch`). These are
    the `Logic/` library of `lean-us-law`, which this project vendors at a pin (`docs/lexifina.md`:
    a commit there means the pin may be behind), the nine BiH law repositories that
    `documentation/lexifina/mh-659.md` compared, `tax-code-search`, and the BA folder of
    `lean-tax-models`.
- **Lean Law Map** (<https://lszoszk.github.io/lean-law-map/>, `log.json` and `spotted.json`
  of `lszoszk/lean-law-map`, CC BY 4.0). The curated map of projects that formalise law in Lean:
  - a new entry. The report says **new country** when the entry's jurisdiction, ignoring any
    "(federal)" or "– region" part, was not on the map before.
  - a change to a BiH entry, to this project's own entry ("how the map describes us") or to a
    followed entry (`follow_pattern`, the Lexifina entries). It names the changed fields and gives
    the old and new values of audit figures, corpus size, route and Bommarito level.
  - a change to the technique list of any other entry, and a new technique in the map's vocabulary
    (methodology).
  - a repository the map's own scan spotted that no source had seen.

  Counters (stars, commits, post views), check dates, the audit's `basis` line and the build log
  are ignored, so a refresh of the map that only updates numbers reports nothing.
- **GitHub search** (`config.json` → `github_search`):
  - BiH queries ("bosnia law", "zakoni", …), checked every day without a date limit.
  - Lean queries ("law language:Lean", "deontic language:Lean", …), limited to repositories
    created in the last 3 days.

  A result is reported only if no source has seen it before and its name, description or topics
  read as legal (`legal_pattern`). A BiH result may also just say "law" (`bih_legal_pattern`). A
  Lean result may not, because "law" there is often physics or algebra. At most 20 non-BiH results
  are listed, most stars first, with a search link for the rest.

**Deduplication.** One set of repositories seen across all sources means a repository is reported
once, by the first source that finds it (Lexifina, then the map, then search). Map entries carry a
fingerprint of their meaningful fields, and watched paths carry the last commit seen.

**Baseline.** A source with no state records a baseline. That happens on the first run, after a
reset, or when a source is added later. It reports only BiH items, as the current landscape. The
first report on 2026-12-19 lists those items: the nine Lexifina BiH repositories, and on GitHub
`jurisatlas/ba-legal-mcp`, `Qafana/avdokat-claude-plugin`, `Muhamed2805/LexBH`,
`sibrahimpa1/ossagent` and others.

**Failures.** A source that fails keeps its old state, so nothing is lost. It is reported under
"Monitor problems" after two failed runs in a row. If every source fails, the run fails, and
GitHub emails the owner.

## Tuning

Edit `scripts/intel/config.json` in a PR. The options are: watch a repository or path, add a
search query, change a filter, follow a map entry. A new watch or source starts with its own
baseline. Run `python3 -m unittest discover -s scripts/intel` after changing the code. To try it
locally (it reads `GITHUB_TOKEN` if set):

```bash
python3 -I scripts/intel/monitor.py --state "$TMPDIR/intel/state.json" --report "$TMPDIR/intel/report.md"
```

To reset, delete `state.json` on `intel-state`. The next run then records a new baseline.

What the reports are for: the owner decides. A report is a lead, not a task. A method worth taking
becomes its own Linear issue, filed by the owner or by the weekly review. The monitor files nothing
in Linear, so it can never fill the runner's queue.
