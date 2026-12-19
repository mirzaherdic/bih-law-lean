# Agent context and token telemetry (MH-637)

Mandatory instruction files grew from 40,415 characters (25c56a84, 2026-12-16) to 102,678 (e956a661, 2026-12-19),
almost all of it `docs/method.md` (357 to 945 lines), and the deliver skill made every session read all of it.
MH-637 split the method into a core every session reads and modules read by issue type, added targeted readers for
the large files and a short-output check runner, and measured the context before and after. No check, coverage
step, quote check or blind cross-check rule was removed or loosened: every rule is in the same words in its new
place ("Rule map" below; `scripts/telemetry/test_instructions.py` keeps it so).

## Tools

- `python3 scripts/telemetry/sessions.py [--since DATE] [--issue MH-…] [--by-kind] [--tools] [--jsonl]`: one row per
  runner session attempt from the runner's own logs (`~/.local/state/agent-runner/bih-law/logs/<ISSUE>-<ts>-claude.jsonl`;
  `--logs` or `AGENT_RUNNER_LOGS` elsewhere): raw API tokens (input, cache creation, cache read, output), turns,
  minutes, status (success, error, or incomplete when the log has no result line), attempt number (retries and
  resumes are 2, 3, …), issue type from the title, the first call's context, and the characters of instruction files
  and of all tool results read. It prints numbers, tool names and file names only: no prompt, legal text or tool
  input is copied. The runner already logs everything needed, so no new logging was added to sessions.
- `python3 scripts/telemetry/context_size.py [--markdown]`: the instruction context each issue type must load
  before (whole method, roadmap, guidance, skill, CLAUDE.md) and after (core plus the modules of the type's row in the
  skill's step 2 table, read from the skill itself).
- `python3 scripts/show.py`: one finding (`--blind` for cross-checks), a list of findings, one provision of an act.
- `python3 scripts/check_all.py [--ci]`: the skill's checks, one line per passing step, the whole output of a
  failing one.

**Raw tokens are not quota.** The figures are API token counts from the CLI's result lines (and its list-price
`total_cost_usd`). The subscription's quota is a utilisation fraction the runner reads from rate-limit events; no
conversion between the two is published, and none is made here.

## Baseline (runner logs, 2026-12-16 to 2026-12-19 07:36)

Medians over successful first attempts (`sessions.py --since 2026-12-16 --by-kind`); 6 successful retries/resumes and
8 incomplete or failed attempts are left out of the medians. `cc` cache creation, `cr` cache read, `out` output tokens;
`instr ch` characters of instruction files that came back from tools; `tool ch` all tool-result characters.

| Type | n | Turns | Minutes | cc | cr | out | instr ch | tool ch |
|---|---|---|---|---|---|---|---|---|
| bulk | 14 | 112 | 53.2 | 313k | 24.8M | 111k | 52k | 425k |
| candidates | 28 | 70 | 30.6 | 238k | 10.3M | 60k | 81k | 412k |
| certify | 75 | 66 | 24.8 | 207k | 9.7M | 60k | 55k | 284k |
| cross-check | 76 | 63 | 23.8 | 185k | 8.2M | 51k | 43k | 259k |
| extract | 38 | 108 | 34.8 | 252k | 16.9M | 74k | 31k | 760k |
| ingest | 43 | 140 | 43.6 | 296k | 26.8M | 83k | 30k | 400k |
| maintenance | 3 | 121 | 31.5 | 298k | 23.0M | 87k | 27k | 334k |
| other | 63 | 81 | 24.3 | 188k | 10.5M | 61k | 31k | 236k |

Observations:

- Cache reads dominate: every turn re-reads the whole context, so a token loaded early costs about one cache read per
  later turn (60 to 140 turns). The first call's context is about 25k tokens in every session (system prompt, tools,
  CLAUDE.md, prompt); it is not ours to shrink except CLAUDE.md.
- **Sessions could not read the old method in full.** The Read tool stops at about 25k tokens (55.7k characters of
  `docs/method.md`), and `cat docs/method.md` (86k characters) came back as a 2k-character preview with the rest saved
  to a file. So sessions read 27k to 81k characters of instructions (table), not the 102k the skill required: the
  rest was skipped or read in pieces. The split makes the required reading fit in one read per file.
- Over 359 sessions, tool results averaged 447k characters per session: ad-hoc `python3` queries 105k (mostly
  `findings.json` and `articles.jsonl` lookups, each session writing its own `$TMPDIR/art.py` or `show.py`), `sed`
  slices 56k, instruction files 46k, re-reading oversized outputs saved to files 41k, `cat` 34k, `grep` 23k.
- Characters per token, measured: reading 55.7k characters of `docs/method.md` grew the context by 21.7k to 24.8k
  tokens in nine sessions (that turn's own output included), about 2.3 to 2.6 characters per token. The usual 4 would
  understate these files; estimates below use 2.4 and give the 4-character figure too.

## Mandatory instruction context, before and after

`python3 scripts/telemetry/context_size.py --markdown` (after = this PR's files). "Before" is what the old skill
required of every type; "conditional" modules are read only when the work needs them (a schedule, a defect kind,
several versions of an act).

| Issue type | Before: chars (tokens) | After: mandatory chars (tokens) | Saved | Conditional modules: chars |
|---|---|---|---|---|
| Sources / ingest | 102,165 (42.6k) | 38,100 (15.9k) | 63% | 0 |
| Extract norms | 102,165 (42.6k) | 21,327 (8.9k) | 79% | 0 |
| Find candidates | 102,165 (42.6k) | 50,740 (21.1k) | 50% | 23,097 |
| Bulk and retrospective runs | 102,165 (42.6k) | 40,169 (16.7k) | 61% | 16,868 |
| Certify | 102,165 (42.6k) | 42,897 (17.9k) | 58% | 25,468 |
| Cross-check: BIH-… | 102,165 (42.6k) | 38,120 (15.9k) | 63% | 12,091 |
| Maintenance | 102,165 (42.6k) | 46,207 (19.3k) | 55% | 0 |
| Plan | 102,165 (42.6k) | 20,495 (8.5k) | 80% | 0 |
| Bootstrap / tooling / anything else | 102,165 (42.6k) | 16,449 (6.9k) | 84% | 0 |

Shared core after (CLAUDE.md, skill, method core, guidance, roadmap queue section): 16,449 characters, about 6.9k
tokens at 2.4 characters per token (4.1k at 4). That is above the issue's illustrative 2 to 3k: about a third of it is
the skill's start, resume, merge, hand-back and report steps, which every session needs.

**Measured against estimated savings.** The table above is the required context. Against what sessions actually
read (baseline `instr ch`), the saving is smaller: certify 55k to 42.9k characters, cross-check 43k to 38.1k,
candidates 81k to 50.7k, extract 31k to 21.3k; ingest rises from 30k to 38.1k, because `mechanical-errors.md`, which
ingest sessions mostly skipped, is now read in full. Estimated per-session effect: a certify session that loads about
5k fewer instruction tokens early saves about 5k × 60 turns ≈ 0.3M cache-read tokens (about 3% of its 9.7M); a
candidate search about 13k × 70 ≈ 0.9M (about 9%). The bigger lever is the ad-hoc querying (105k characters per
session) that `scripts/show.py` replaces, and the 41k of oversized outputs re-read per session. **None of this is
measured yet**: after-numbers need sessions run on the merged instructions. Rerun
`python3 scripts/telemetry/sessions.py --since <merge date> --by-kind` after about 30 sessions and compare with the
baseline table (follow-up issue).

## Rule map

Where every rule of the old mandatory instructions is now. Text moved unchanged except cross-references between
sections, which name the module (`"Cross-check"` became `` `cross-check.md` ``), and the pipeline intro, rewritten to
point at the modules.

| Old place (e956a661) | New place |
|---|---|
| `docs/method.md` intro (five stages) | `docs/method.md` intro |
| "What counts as a conflict" | `docs/method/conflicts.md` |
| "Applicable analysis in every candidate search" (with the coverage ledger, bulk runs, the retrospective sweep) | `docs/method/candidates.md` |
| "Formalizing a candidate" | `docs/method/formalizing.md` |
| "Exceptions, priority rules and open terms": Exceptions, Priority data, Open terms | `docs/method/formalizing.md` |
| same section: Finite-case search, Joint compliance, Threshold-grid search | `docs/method/search-tools.md` |
| same section: Deterministic discovery | `docs/method/discovery.md` |
| "Temporal scope" | `docs/method/temporal.md` |
| "Maintenance: amendments" | `docs/method/maintenance.md` |
| "Cross-check" (with dead rules, impossible duties, definition defects) | `docs/method/cross-check.md` |
| "Proof integrity" | `docs/method/formalizing.md`; summary in `docs/method.md` "Rules for every session" |
| "Recording a finding", "Four separate axes" | `docs/method/findings.md` |
| "Defects other than conflicts" | `docs/method/defects.md` |
| "Mechanical errors" | `docs/method/mechanical-errors.md` |
| "Honesty rules" | `docs/method.md` "Honesty rules" (verbatim) |
| Skill: "Read all three before you start" | Skill intro: core and guidance always; modules by type (step 2 table); roadmap whole for planning issues, "Phases" for planned stages, queue section at step 4 |
| Skill step 2: ingest, extract norms | `docs/method/corpus-work.md` "Procedure: sources and ingest", "Procedure: extract norms" |
| Skill step 2: find candidates, bulk and retrospective runs | `docs/method/candidates.md` "Procedure: find candidates", "Procedure: bulk and retrospective runs" |
| Skill step 2: certify | `docs/method/formalizing.md` "Procedure: certify" |
| Skill step 2: cross-check | `docs/method/cross-check.md` "Procedure: cross-check"; the blind rule also in `docs/method.md` "Rules for every session" |
| Skill step 2: maintenance | `docs/method/maintenance.md` "Procedure: maintenance" |
| Skill step 2: bootstrap / tooling | Skill step 2 table |
| Skill step 3: the six check commands | `python3 scripts/check_all.py` runs the same commands in the same order (the skill lists them); lint-after-ingest and reread-findings unchanged |
| Skill steps 1, Resume, 4 to 7 | unchanged |
| `docs/roadmap.md`, `documentation/agent-guidance/README.md`, CLAUDE.md, AGENTS.md | unchanged in content; pointers updated |

Older files (findings' explanations, Lean comments, records, `docs/progress.md`) cite `docs/method.md`, "Section":
`docs/method.md` points to `docs/method/README.md`, whose section map names the module of every old section. Active
pointers in scripts and documentation were updated to the modules; Lean comments were left as they are (editing them
would rebuild the library for no change in meaning).

## Not done here (follow-ups)

- `corpus/README.md` (133k characters, mostly per-act notes): split by MH-638 (below). `corpus/SOURCES.md` (319k) is
  still whole (follow-up MH-642).
- Oversized outputs: the scripts whose output is saved to a file and re-read (41k characters per session) should be
  found per command and given short default output, with full output on failure.
- After-measurement once about 30 sessions have run on the merged instructions.
- The runner prompt (agent-runner repository, `src/prompts.ts`) carries a visual self-check and screenshot clause that
  this project never uses; it is small (about 100 tokens) and outside this repository.
- Batch sizes were not changed: there is no quality or throughput evidence for another size yet.

## `corpus/README.md` split (MH-638)

Ingest and extraction sessions must read the corpus rules, but `corpus/README.md` (131,014 characters, 1,107 lines,
about 55k tokens at 2.4 characters per token) did not fit one Read call, so sessions grepped it. MH-638 sorted its 86
blocks (paragraphs, top-level list items, headings, code fences) and moved them unchanged:

| File | Holds | Characters |
|---|---|---|
| `corpus/README.md` | General rules: layout, text rules, `articles.jsonl` forms for kinds of act (constitutions, chapters, annexes, tables, treaties, hand consolidation), the `norms.jsonl` schema and the MH-56 conventions, constitutions, partial extraction, excerpts, "Coverage by paragraph and list item", "Validity dates"; an index of every moved block | 30,919 (about 12.9k tokens) |
| `corpus/conventions/<domain>.md` (10 files) | Norm conventions for a kind of act (a block whose lead names a domain's laws or bylaws: "Labour laws (MH-69)", "Cantonal education laws (MH-148)", …) | 2,287 to 26,983 (education); 75,183 in all |
| `corpus/notes/<jurisdiction>.md` (5 files) | Notes on one act or a few acts of one legal order (a block whose lead names the act: "The RS Zakon o …", the Izborni zakon, the unknown validity dates), one section per act with an "Acts:" line of act directories | 1,612 to 16,823; 38,053 in all |

Required reading of the corpus rules, before and after: an ingest session read (by grep) parts of 131,014 characters and
now reads the README whole (30,919) and its legal order's notes (at most 16,823); an extraction session now reads the
README, its domain's conventions file (2,287 to 26,983) and the notes on its acts: about 33k to 64k characters (the
most for a USK education act), against 131,014 that could not be read whole.

Choices: notes are per legal order (`corpus/notes/<jurisdiction>.md`), not per act directory, because several notes
cover more than one act (the seven Posavski health bylaws, the two RS banking decisions with unknown dates) and would
otherwise be split or copied; one file per legal order stays small enough to read whole. The conventions for kinds of
act were rules (group (a) of the issue), but together 75k characters, so keeping them in the README would have left it
unreadable in one go; one file per domain is read only by that domain's extraction. Two general rules that name an act
as their example got a pointer to the act's new file (`; its notes: …`, `; its norm conventions: …`), and the README
says where the conventions, notes and unknown dates went; no other word changed.
`scripts/telemetry/test_corpus_readme.py` checks every old block, by SHA-256 (`corpus_readme_blocks.json`), word for
word in its file and nowhere else, the README under 50,000 characters, the index complete, and the notes' act
directories existing.

