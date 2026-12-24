# Agent context and token telemetry (MH-637)

Mandatory instruction files grew from 40,415 characters (25c56a84, 2026-12-16) to 102,678 (e956a661, 2026-12-19),
almost all of it `docs/method.md` (357 to 945 lines), and the deliver skill made every session read all of it.
MH-637 split the method into a core every session reads and modules read by issue type, added targeted readers for
the large files and a short-output check runner, and measured the context before and after. No check, coverage
step, quote check or blind cross-check rule was removed or loosened: every rule is in the same words in its new
place ("Rule map" below; `scripts/telemetry/test_instructions.py` keeps it so).

## Tools

- `python3 scripts/telemetry/sessions.py [--since DATE|TIME] [--issue MH-…] [--model ID] [--by-kind] [--tools] [--routing] [--jsonl]`: one row per
  runner session attempt from the runner's own logs (`~/.local/state/agent-runner/bih-law/logs/<ISSUE>-<ts>-claude.jsonl`;
  `--logs` or `AGENT_RUNNER_LOGS` elsewhere): raw API tokens (input, cache creation, cache read, output), turns,
  minutes, status (success, error, or incomplete when the log has no result line), attempt number (retries and
  resumes are 2, 3, …), issue type from the title, the first call's context, and the characters of instruction files
  and of all tool results read. It prints numbers, tool names and file names only: no prompt, legal text or tool
  input is copied. The runner already logs everything needed, so no new logging was added to sessions.
  MH-639 added: `--since` takes a time (`2026-12-19T08:02Z`, or with an offset), so a count can start at a merge;
  `--tools` ends with the outputs the CLI saved to a file (over about 30,000 characters; the session sees a
  2,000-character preview), grouped by the command or file that produced them, with how often and how much of the
  saved file was read back; `--routing` shows, per session, how much of each module of its type's row it read
  (`full`, `part NN%`, `-`) and, for cross-check sessions, file-name reads of the first module `Bih<NNNN>.lean`
  before the session committed its own `Bih<NNNN>CrossCheck.lean`, plus leads for a reader (commands on
  FINDINGS.md, findings.json or `show.py finding` without `--blind` naming that finding or none).
- `python3 scripts/telemetry/context_size.py [--markdown]`: the instruction context each issue type must load
  before (whole method, roadmap, guidance, skill, CLAUDE.md) and after (core plus the modules of the type's row in the
  skill's step 2 table, read from the skill itself).
- `python3 scripts/show.py`: one or several findings (`--blind` for cross-checks), a list of findings, one provision
  of an act; since MH-639 also `articles` (whole entries by name or range, paged under the inline limit, each page
  ending with the command for the next), `toc` (an act's entries with sizes and headings) and `search` (matching
  paragraphs across acts).
- `python3 scripts/telemetry/ci_report.py`: how often CI fails, why, and the minutes lost, from the Actions API (MH-956, `documentation/telemetry/ci.md`).
- `python3 scripts/check_all.py`: the validation delivery sessions and CI share (MH-954, `documentation/validation.md`),
  one line per passing step, the whole output of a failing one.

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
session) that `scripts/show.py` replaces, and the 41k of oversized outputs re-read per session. These are
estimates; the after-numbers are in "After MH-637" below.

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
| Skill step 3: the six check commands | `python3 scripts/check_all.py` runs the same commands (since MH-954 with all of CI, and the regeneration apart, `--regenerate`); lint-after-ingest and reread-findings unchanged |
| Skill steps 1, Resume, 4 to 7 | unchanged |
| `docs/roadmap.md`, `documentation/agent-guidance/README.md`, CLAUDE.md, AGENTS.md | unchanged in content; pointers updated |

Older files (findings' explanations, Lean comments, records, `docs/progress.md`) cite `docs/method.md`, "Section":
`docs/method.md` points to `docs/method/README.md`, whose section map names the module of every old section. Active
pointers in scripts and documentation were updated to the modules; Lean comments were left as they are (editing them
would rebuild the library for no change in meaning).

## Oversized outputs (MH-639)

MH-639 was to measure the split after 30 sessions on it. When it ran (2026-12-19, about 09:40 CET) only 3 attempts
had started after the merge (dfcf5107, 2026-12-19 08:02 UTC; `sessions.py --since 2026-12-19T08:02Z`), none of them
finished, so there is nothing to compare yet. It did the part that needs no new sessions, finding the oversized
outputs and adding helpers for them, and filed the measurement (and the routing check on new sessions) as MH-643,
blocked by MH-167 so that about 30 sessions run first.

`sessions.py --since 2026-12-16 --tools`, last table: 364 attempts (the baseline period and the first 3 after the
merge). 888 outputs passed the inline limit (40.7 MB); sessions read 15.1M characters of the saved files back
(41k per attempt). By what produced them:

| Command or file | Saved | Sessions | KB saved | Read back | Chars read back | Now |
|---|---|---|---|---|---|---|
| instruction files (`cat docs/method.md`, …) | 240 | 198 | 12,466 | 108 | 4,153,675 | MH-637: the method is split; every module and the core fit in one read |
| ad-hoc scripts on `articles.jsonl` | 195 | 79 | 8,344 | 176 | 4,980,916 | `show.py articles` / `toc` / `search` (this PR) |
| `corpus/README.md` | 79 | 33 | 3,499 | 60 | 1,984,703 | MH-638 (merged while this ran): general rules apart from per-act notes |
| source texts (pdf, html, txt while ingesting) | 106 | 70 | 4,410 | 31 | 806,636 | not changed: one-off per source; read in slices |
| ad-hoc scripts on `findings.json` | 52 | 45 | 2,174 | 22 | 784,767 | MH-637 `show.py finding`; now several ids and `--fields` (this PR) |
| other ad-hoc `python3` (own helper scripts in `$TMPDIR`, mostly over acts) | 43 | 23 | 1,744 | 37 | 831,464 | `show.py articles` (this PR) |
| `corpus/SOURCES.md` | 29 | 26 | 1,219 | 5 | 83,449 | MH-642: split per legal order |
| `docs/progress.md` | 28 | 27 | 1,109 | 2 | 38,487 | MH-637 `scripts/progress.py add` |
| ad-hoc scripts on `norms.jsonl` | 19 | 11 | 714 | 5 | 145,197 | `show.py article … --norms` (MH-637) |

No repository check script is among them. The two saved outputs filed under `scripts/ledger/ledger.py` and
`scripts/screening/check.py` (341 and 331 KB, one session, not read back) came from the same compound commands'
`git diff` of `documentation/ledger/*.jsonl`, whose lines are long; `check_all.py` (MH-637) already prints one line
per passing step and the whole output of a failing one, so nothing was cut there.
Ad-hoc scripts on `articles.jsonl` were also the largest source of output that stayed under the limit: 2,924 calls in
327 attempts returned 19.9M characters (61k per attempt), mostly whole articles by number (`art.py 16 39 40`),
article ranges, tables of contents and text searches, which are what the three new subcommands print.
`docs/method.md` ("Reading the repository economically") and `docs/method/corpus-work.md` ("Procedure: extract
norms") point to them. They read the same text as the ad-hoc scripts: nothing is shortened inside an entry.

**Blind order in cross-check sessions before the split** (`sessions.py --since 2026-12-16 --routing`): in 76
cross-check sessions (271 findings) no session read the first module `Bih<NNNN>.lean` before committing its own,
by file name. 93 findings have leads (a command on `findings.json` or `FINDINGS.md`, naming the finding or no finding,
before the commit); the ones sampled were ad-hoc `findings.json` scripts written before `show.py finding --blind`
existed, some printing whole findings. They were not read one by one here. MH-643 reads the leads of the sessions after the split.

## After MH-637 (MH-643)

`sessions.py --since 2026-12-19T08:02Z` on 2026-12-23: 307 attempts started 2026-12-19 08:04 to 2026-12-23 06:39 UTC,
287 successful first attempts; left out of the medians: 5 successful retries/resumes and 15 incomplete or failed
attempts (several incomplete ones were still running, this session among them).

**Read this first: the comparison is not of the split alone.**

- **Model.** Every baseline session ran on `claude-opus-5-5`. So did the 162 attempts up to 2026-12-21; the 145 from
  2026-12-22 ran on `claude-opus-5-6`. `sessions.py --model` (new) keeps one model; only the Opus 5.5 rows are compared
  with the baseline.
- **Work.** "extract" was 21 of 39 "Ingest and extract" issues in the baseline and 96 of 103 after, so it now includes an
  ingest; "candidates" was 9 of 28 cantonal searches and is now 83 of 93. The corpus also grew. Certify, cross-check
  and "other" are the types whose work changed least by title.
- **Checks.** The validation and merge steps changed during the period (MH-954, the merge queue), which moves minutes.

Medians, successful first attempts; change against the baseline in brackets.

| Type (Opus 5.5) | n | Turns | Minutes | cc | cr | out | instr ch | tool ch |
|---|---|---|---|---|---|---|---|---|
| candidates | 43 | 93 (+33%) | 51.2 (+67%) | 314k (+32%) | 19.7M (+91%) | 91k (+52%) | 79k (−2%) | 529k (+28%) |
| certify | 22 | 60 (−9%) | 36.3 (+46%) | 165k (−20%) | 7.4M (−24%) | 45k (−25%) | 48k (−13%) | 213k (−25%) |
| cross-check | 22 | 57 (−10%) | 32.0 (+34%) | 175k (−5%) | 7.8M (−5%) | 49k (−4%) | 49k (+14%) | 214k (−17%) |
| extract | 41 | 151 (+40%) | 68.2 (+96%) | 381k (+51%) | 37.3M (+121%) | 110k (+49%) | 41k (+32%) | 866k (+14%) |
| ingest | 12 | 138 (−1%) | 73.1 (+68%) | 353k (+19%) | 33.1M (+24%) | 113k (+36%) | 59k (+97%) | 519k (+30%) |
| maintenance | 1 | 93 | 42.2 | 235k | 15.3M | 49k | 42k | 354k |
| other | 20 | 68 (−16%) | 38.9 (+60%) | 162k (−14%) | 8.3M (−21%) | 51k (−16%) | 51k (+65%) | 260k (+10%) |

No bulk session ran. The Opus 5.6 sessions, for a later comparison (there is no baseline on that model):

| Type (Opus 5.6) | n | Turns | Minutes | cc | cr | out | instr ch | tool ch |
|---|---|---|---|---|---|---|---|---|
| candidates | 50 | 72 | 67.8 | 356k | 7.4M | 53k | 109k | 574k |
| extract | 62 | 91 | 77.3 | 427k | 10.5M | 80k | 70k | 602k |
| ingest | 2 | 134 | 101.8 | 431k | 14.8M | 96k | 63k | 342k |
| maintenance | 1 | 39 | 35.5 | 201k | 3.2M | 21k | 75k | 296k |
| other | 11 | 48 | 63.9 | 212k | 5.6M | 46k | 59k | 278k |

What it shows:

- Certify and "other" sessions used fewer raw tokens after the split (cache reads −24% and −21%), more than the 3%
  estimated for certify; cross-checks about the same (−5%). These are differences between periods, not a measured
  effect of the split.
- Candidates, extract and ingest used more. The change of work above can explain it, and these numbers cannot separate it
  from the split.
- Minutes rose in every type, also where turns and tokens fell. The logs do not say why (waits for builds, CI and
  merges are included).
- Instruction characters did not fall across the board: sessions now read their modules in full (below), where before
  they got a preview of a file too long to print. `instr ch` counts by the command's path, so a
  `cd docs/method; cat candidates.md` is missed.

**Outputs saved to a file.** 933 in 307 attempts (3.0 per attempt; 2.4 in the MH-639 table), 41.0 MB; 13.4M characters read
back (44k per attempt; 41k). Per attempt 2.2 on Opus 5.5 and 4.0 on Opus 5.6, which joins more reads in one command.

| Command or file | MH-639: saved (364 attempts) | After: saved (307) | After: chars read back | Now |
|---|---|---|---|---|
| `scripts/show.py` | not listed | 157 | 2,635,436 | fixed here, see below |
| source texts (pdf, html, txt) | 106 | 128 | 736,846 | one-off per source; read in slices |
| `corpus/README.md` | 79 | 116 | 2,158,203 | grown to 49,437 characters: `cat` cannot show it, the Read tool can (`docs/method.md`) |
| instruction files | 240 | 83 | 1,667,254 | mostly several modules in one `cat`: one Read per file (`docs/method.md`) |
| `corpus/SOURCES.md` | 29 | 74 | 1,578,140 | as `corpus/README.md` |
| ad-hoc `norms.jsonl` | 19 | 47 | 337,466 | `show.py article … --norms` exists |
| ad-hoc `findings.json` | 52 | 38 | 740,790 | `show.py finding … --fields` exists |
| ad-hoc `articles.jsonl` | 195 | 26 | 693,418 | replaced by `show.py articles` |
| `docs/progress.md` | 28 | 13 | 124,436 | compound commands that also name the file |

`show.py articles` overflowed although it pages: **the CLI's limit is in bytes, not characters**. A 24,000-character page
of a Cyrillic act was 41 KB, so it was saved and read again. Pages of `articles` and `search` are now at most 27,000
bytes (`--max-bytes`; `--max-chars` still works as its old name): that page is now 24 KB. `show.py toc` printed the part's
title on every line; it now prints each part once, above its entries (the Tuzlanski kanton health care act: 37 KB to 23 KB).
Nothing is left out. `show.py finding` is not paged, because scripts parse its JSON: use `--fields` for several findings. Several
`show.py` commands in one call can still pass the limit together. No check was changed.

**Routing.** The old test guessed from the command what a session had read and missed `git show origin/main:docs/method/…`,
`cd docs/method; cat …` and saved outputs read back, so it reported many full reads as `part 0%`. `--routing` now
compares the text of the results with every committed version of the module. Of the 292 successful attempts, 31 are of type
"other" (no fixed modules); of the 261 with a row, 242
read every module of their row in full. The other 19:

- 5 certify: `cross-check.md` not read (MH-646, 648, 698) or in part (MH-641 84%, also `findings.md` 94%; MH-684 31%).
- 2 cross-check: `conflicts.md` not read (MH-652, 654). 1 ingest: `mechanical-errors.md` 36% (MH-653).
- 3 candidate searches read only `candidates.md` (MH-187, 205; MH-223 48% of it): health care in cantons, where the
  other modules were not opened. 1 more is a rounding case (MH-940, `findings.md` 99%).
- 5 are second attempts that did not read again (MH-745, 780, 866, 874, 900).
- 2 "maintenance" by title only (MH-741, 854: finding or applying single amendments): `temporal.md` not read, in
  MH-741 also not `maintenance.md`.

**Blind order: 0 breaches** in 22 cross-check sessions (63 findings). The tool first reported 2 (MH-666, BIH-0261 and
BIH-0391): a `grep -ln … | grep -v "Bih0391.lean\|Bih0261.lean"`, which prints file names and leaves these out;
the tool now tells such commands apart. All 20 "may show it" leads (7 sessions), read by hand:

| Session | Findings | What the command showed | Explanation or first module? |
|---|---|---|---|
| MH-645 | BIH-0274, 0280, 0284, 0285 | `grep … findings.json \| head -0`: nothing (the same line counted the `.canton "…"` strings over all modules) | no |
| MH-672 | BIH-0587 | file names; `finding BIH-0310 --fields title,status`; titles matching a word, own finding skipped; the file's type | no |
| MH-682 | BIH-0595 | ids, statuses and titles of the `impossible_duty` findings | no |
| MH-686 | BIH-0596 to 0598 | file names, own finding excluded; ids, statuses, titles and cross-check issue of the `impossible_duty` findings | no |
| MH-708 | BIH-0617 | `show.py finding BIH-0617`: the whole finding, with its explanation | explanation, allowed: MH-702 had already merged the blind module, and this issue only finished the finding |
| MH-723 | BIH-0634 to 0638 | `findings --act`: ids, statuses, kinds, titles | no |
| MH-725 | BIH-0640 to 0644 | the same | no |

As a check that does not depend on commands, every result before the commit was also compared with the text of the
first module and of the explanation: only MH-708 showed a substantial part of either. Smaller overlaps were
quotes both share with the corpus, the issue text or other modules.

## Not done here (follow-ups)

- `corpus/README.md` (133k characters, mostly per-act notes): split by MH-638 (below). `corpus/SOURCES.md` (319k) split by
  MH-642 (below).
- After-measurement once about 30 sessions have run on the merged instructions: done by MH-643 ("After MH-637" above).
- The runner prompt (agent-runner repository, `src/prompts.ts`) carries a visual self-check and screenshot clause that
  this project never uses; it is small (about 100 tokens) and outside this repository.
- Batch sizes were not changed: there is no quality or throughput evidence for another size yet.

## `corpus/README.md` split (MH-638)

Ingest and extraction sessions must read the corpus rules, but `corpus/README.md` (132,337 characters, 1,118 lines,
about 55k tokens at 2.4 characters per token) did not fit one Read call, so sessions grepped it. MH-638 sorted its 87
blocks (paragraphs, top-level list items, headings, code fences) and moved them unchanged:

| File | Holds | Characters |
|---|---|---|
| `corpus/README.md` | General rules: layout, text rules, `articles.jsonl` forms for kinds of act (constitutions, chapters, annexes, tables, treaties, hand consolidation), the `norms.jsonl` schema and the MH-56 conventions, constitutions, partial extraction, excerpts, "Coverage by paragraph and list item", "Validity dates"; an index of every moved block (since MH-1039 in `corpus/conventions-and-notes.md`) | 31,031 (about 12.9k tokens) |
| `corpus/conventions/<domain>.md` (10 files) | Norm conventions for a kind of act (a block whose lead names a domain's laws or bylaws: "Labour laws (MH-69)", "Cantonal education laws (MH-148)", …) | 2,287 to 26,983 (education); 76,507 in all |
| `corpus/notes/<jurisdiction>.md` (5 files) | Notes on one act or a few acts of one legal order (a block whose lead names the act: "The RS Zakon o …", the Izborni zakon, the unknown validity dates), one section per act with an "Acts:" line of act directories | 1,612 to 16,823; 38,053 in all |

Required reading of the corpus rules, before and after: an ingest session read (by grep) parts of 132,337 characters and
now reads the README whole (31,031) and its legal order's notes (at most 16,823); an extraction session now reads the
README, its domain's conventions file (2,287 to 26,983) and the notes on its acts: about 33k to 64k characters (the
most for a USK education act), against 132,337 that could not be read whole.

Choices: notes are per legal order (`corpus/notes/<jurisdiction>.md`), not per act directory, because several notes
cover more than one act (the six Posavski health bylaws, the two RS banking decisions with unknown dates) and would
otherwise be split or copied; one file per legal order stays small enough to read whole. The conventions for kinds of
act were rules (group (a) of the issue), but together 77k characters, so keeping them in the README would have left it
unreadable in one go; one file per domain is read only by that domain's extraction. Two general rules that name an act
as their example got a pointer to the act's new file (`; its notes: …`, `; its norm conventions: …`), and the README
says where the conventions, notes and unknown dates went; no other word changed.
`scripts/telemetry/test_corpus_readme.py` checks every old block, by SHA-256 (`corpus_readme_blocks.json`), word for
word in its file and nowhere else, the README under 50,000 characters, the index complete, and the notes' act
directories existing.

MH-1039: the index had grown to 20,943 of the README's 49,903 characters, one or two rows per ingest. It is now
`corpus/conventions-and-notes.md`, generated by `scripts/indexes.py` from the openings of the conventions' list items and
the headings of the notes' sections; the README has 29,055 characters and needs no row for a new block.

## `corpus/SOURCES.md` split (MH-642)

Ingest sessions must read their legal order's sources (deliver skill, step 2), but `corpus/SOURCES.md` (309,044
characters, 323,669 bytes, 1,555 lines; about 129k tokens at 2.4 characters per token) did not fit one Read call, so
sessions grepped it. Its first 94 lines and the section "Gaps" are the general part; the other 49 sections, one per
ingest or follow-up issue ("Tax bylaws (MH-74)", …), record the sources of particular acts. MH-642 split the file into
643 blocks (headings, paragraphs, top-level list items, table headers and single table rows) and moved them unchanged:

| File | Holds | Characters |
|---|---|---|
| `corpus/SOURCES.md` | The general part, every block where it was: opening, licence position, one section per legal order (State, Federation of BiH, Republika Srpska, Brčko District, Cantons), "Gaps"; an index of the moved sections and their files | 52,904 (read in one call by MH-642) |
| `corpus/sources/<jurisdiction>.md` (6 files: `state`, `fbih`, `rs`, `brcko`, `canton-unsko-sanski`, `canton-posavski`) | The records of one legal order's acts: each section under its old heading, with its rows (by the table's "Legal order" cell) and the paragraphs on that legal order's acts | 10,565 (`canton-unsko-sanski`) to 111,758 (`rs`); 244,093 in all |
| `corpus/sources/several.md` | The blocks of a sweep that concern several legal orders at once (a sweep's lead: what was searched, where, with which recipe; one row "state, brcko"), under the sweep's heading | 28,009 |

Required reading, before and after: an ingest session grepped parts of 309,044 characters it could not read whole; it
now reads `corpus/SOURCES.md` whole (52,904) and, by section, the records of its legal order and domain
(`grep -n '^## ' corpus/sources/<jurisdiction>.md`, then the section; the sweep leads in `several.md`).

Choices: the per-act records went to a new `corpus/sources/` rather than to `corpus/notes/<jurisdiction>.md`, because
the notes are read by every extraction session for its acts' text and norms, while the source records serve ingest and
maintenance; merged, `corpus/notes/rs.md` would grow from 11k to 123k characters. "Gaps" stayed in `SOURCES.md`: the
opening cites it ('scanned PDFs need OCR, see "Gaps"') and its items are open access limits of whole sites and
gazettes (no OCR, unreachable sites, laws before 2019 or 2003 not on official registers), with a few per-act gaps among
them; together 5,494 characters. A section that covered several legal orders was split by legal order under its own
heading, repeated in each file (23 of the 49 sections are in more than one file), and its table header repeated before
the rows of each legal order; table rows went by their "Legal order" cell, the two tables without one ("Law,
provision": by the first word of the row) and the sections about one legal order whole. Blocks whose text concerns
several legal orders (mostly the sweep leads, the pension bylaws' list of places searched, notes on agencies or tools of
the whole sweep) went to `several.md`, not to one legal order chosen at random; a lead of a one-legal-order section that
mentions another (the USK health section names the FBiH framework laws) stays with its section's legal order. Words in
the moved text such as "above", "below" or "the RS table" are not changed; each file's opening and the index say where
to look. References that cite a moved section now name its file (`corpus/sources/rs.md, MH-395`; `corpus/sources/`
where the section is in several files): the skill, `docs/method/corpus-work.md`, `docs/roadmap.md`, the corpus README's
layout, `corpus/INDEX.md`, 45 docstrings and notes in 25 recipes of `scripts/corpus/` and the same notes in 17 acts' `meta.json`
(their `articles.jsonl` is unchanged). References to the general part (gazettes with no free act lists, subscriptions,
the Cantons table) stay. `scripts/telemetry/test_corpus_sources.py` checks every old block by SHA-256
(`corpus_sources_blocks.json`) word for word in its file and nowhere else (headings and table headers in each file of
their section), nothing else in the new files but their opening, `SOURCES.md` under 55,000 characters, the index
complete, and no remaining reference that cites a moved section in `SOURCES.md`.

MH-768 moved the index, which grew by a row per ingest issue until `SOURCES.md` reached its cap, to
`corpus/sources/README.md` (90 rows, unchanged). `SOURCES.md` went from 55,995 to 49,285 characters and its cap is back at
55,000 (MH-229 had raised it to 56,000 for the index); the test checks the index in its new file as before, and that
neither file holds anything else.
