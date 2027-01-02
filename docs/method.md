# Method: from articles to certified conflicts

The pipeline has five stages. Each writes files in this repository, so every conclusion can be traced back to
the official text.

1. **Corpus**: official texts, split into articles (`corpus/`, `corpus/README.md`).
2. **Norm extraction**: each article's norms (`corpus/<…>/norms.jsonl`), every paragraph and list item linked to a
   norm or a review record (`scripts/corpus/coverage.py`).
3. **Candidates**: pairs of norms that may conflict, and defects of single provisions (`findings/records/`,
   status `candidate`), searched with every technique that applies and recorded in the issue's applicable-analysis
   record (`documentation/screening/`).
4. **Formalization**: a Lean theorem proving the conflict between the formal versions (`BihLaw/Findings/<Id>.lean`;
   the finding stays `candidate` with `lean` set), or a rejection with its reason.
5. **Cross-check**: a second formalization made independently, in a session that has not seen the first, proves it
   too (also for the defect kinds with a proof predicate, `docs/method/defects.md`)
   (`BihLaw/Findings/<Id>CrossCheck.lean`, status `certified`).

This file is the core every session reads. The rest of the method is in `docs/method/`, one module per kind of
work; the deliver skill (`.claude/skills/deliver-issue/SKILL.md`, step 2) names the modules each issue type reads.
A module is never optional for the work it covers: a session that does that work (writes a schedule, a Lean
module, a finding, a lint entry) reads its module first, whatever the issue type.

## Honesty rules

- Never cite an act, article or gazette you have not read in the corpus. If the text is
  not available, the candidate waits; it is not guessed.
- Prefer the official consolidated text. When only the original plus amendments exist,
  apply the amendments yourself and say so in the finding's `explanation`.
- When unsure whether situations overlap, the finding stays `candidate` with the doubt
  written in `explanation`. A wrong certified finding costs more than a missed one.

## Rules for every session

- **Proofs.** No `sorry`, `admit`, new `axiom`, `native_decide` or kernel bypass; `lake build` and
  `python3 scripts/audit/run.py` decide ("Proof integrity" in `docs/method/formalizing.md`). A passing audit says the
  theorems follow from their statements, not that the statements say what the articles say.
- **Blind review.** A finding is `certified` only when two independent formalizations prove it; only a cross-check
  session sets `certified`, never the session that proved it. A cross-check session does not open the first
  module, the finding's `explanation`/`explanation_bs` (so not its file in `findings/records/`), its
  `FINDINGS.md` entry or findings-website card, or the certifying PR and `docs/progress.md` line until its own module
  builds and is committed (`docs/method/cross-check.md`). Before that
  it reads findings only through `python3 scripts/cross_check_issue.py` or `python3 scripts/show.py finding --blind`.
- **Searches.** A tool's hit is a lead, never a finding; a technique not searched is never reported as "no
  defect"; checks (`scripts/screening/check.py`, `run.py --check`, `batch.py check`) never stand in for a search.
- **Human review.** `legal_review` is set only by a lawyer, never by an agent.
- **No weakening.** No check, coverage step, quote check or cross-check is skipped, loosened or sampled to save
  time or tokens. Read what the work needs in full; save tokens only by not reading what it does not need.

## Reading the repository economically

Large files are read by query, not whole, unless the work needs all of them (an extraction reads every article of
its act): `findings/findings.json` (8 MB, generated), `FINDINGS.md`, `findings/lint.json` (generated; one act's entries: `findings/lint/<act dir>.json`),
`documentation/ledger/*.jsonl`, `docs/progress.md`, an act's `articles.jsonl` or `norms.jsonl`, bulk `candidates.json`,
build logs.

- `python3 scripts/show.py finding BIH-0123 [--fields …] [--blind]`: one finding (`--blind` leaves out everything a
  cross-check session may not see before its module is committed).
- `python3 scripts/findings_store.py add|update|reserve`: the only way to write a finding (`docs/method/findings.md`).
- `python3 scripts/show.py article <act dir> "čl. 12 st. 1"`: one provision (`--norms` adds its norms).
- `python3 scripts/show.py articles <act dir> 12 13 "Prilog 1"` or `--from 12 --to 40` (all entries without
  either): whole entries, in pages under the CLI's inline limit, each page ending with the command for the next;
  `show.py toc <act dir>`: names, sizes and headings; `show.py search "<regex>" <act dir> …`: matching paragraphs.
  Use them instead of ad-hoc `articles.jsonl` scripts; an output over about 30,000 bytes (some 17,000 characters
  of a Cyrillic act) is saved to a file and has to be read a second time.
- A file to be read whole that is longer than that (`corpus/README.md`, `corpus/SOURCES.md`, the education and
  internal-affairs conventions and their parts: `wc -c`), or several modules together: the Read tool, one file per call, not `cat`.
- `python3 scripts/show.py findings --act <act dir>` / `--status candidate`: ids and titles only;
  `show.py finding BIH-0123 BIH-0124 --fields status,lean`: several findings at once.
- `python3 scripts/check_all.py --changed`: builds only the Lean modules you changed. Without an option: all of CI (GitHub runs it on every PR; not on the runner host), one line per passing step and the full output of a failing one
  (`--preflight`: the fast checks only; `--regenerate`: rewrite the generated files, `scripts/integrate.py`; its `--merge origin/main` also brings in main).
- `python3 scripts/progress.py add MH-123 "…"`: adds the session's line to `docs/progress.md` without opening it.
- Read a module section with `sed -n '/^## Title/,/^## /p' docs/method/<module>.md` when only it applies.

## File size

A Markdown file that sessions read or edit stays under 40,000 characters, so that one Read call shows all of it and
parallel PRs rarely meet in it. This is every session's job, without an issue of its own: `check_all.py --changed` fails
when you changed a file over that size (CI only at 55,000, which leaves room for PRs that land together).

- **Split it in the same PR**, by what a reader looks for (legal order, domain, kind of act, kind of work), never by date,
  number or "part 2": a session should be able to tell from the name which part it needs. Leave room to grow: no part over
  about 30,000 characters where the subject allows it.
- `python3 scripts/split_doc.py FILE` lists the blocks with their sizes; with `--to TOPIC --about "…" PATTERN …` it moves
  blocks, word for word, to `FILE--TOPIC.md`. The old file stays, names its parts and keeps what is general. Then run
  `python3 scripts/integrate.py`.
- Add new text to the part of its subject, not to the file that names the parts. No fitting part: the file itself.
- An index of files or sections is generated (`scripts/indexes.py`), never a table that every PR edits by hand.
- Never shorten a rule, a source record or a note to get under the size, and never raise a limit or add an exemption
  (`scripts/text_sizes.py`) for a file that sessions read. Records of one issue, logs and generated reports are exempt.

## Modules

The deliver skill's step 2 says which modules each issue type reads; a tooling issue reads those of what it changes.

| Module | Holds |
|---|---|
| `docs/method/corpus-work.md` | Procedures for ingest and norm extraction (rules for texts: `corpus/README.md`; conventions per kind of act: `corpus/conventions/`; notes on single acts: `corpus/notes/`) |
| `docs/method/conflicts.md` | What counts as a conflict (scopes, non-conflicts, `competence`) |
| `docs/method/conflicts--fines-and-penalties.md` | Its part on fines, misdemeanour laws and penalties: read it too when a norm sets or limits a fine or a penalty |
| `docs/method/conflicts--two-fine-ranges.md` | Its part on two fine ranges for one act: read it too when two provisions fine the same act |
| `docs/method/conflicts--penalty-bands.md` | Its part on criminal penalties: two penalty bands for one act, and the trial of an adult for an offence committed as a minor. Read it too when a norm sets or limits a penalty of a criminal code or a cantonal offence |
| `docs/method/conflicts--criminal-procedure.md` | Its part on criminal procedure, witness protection and amnesty: read it too when a norm is of one of these laws |
| `docs/method/conflicts--companies-and-registration.md` | Its part on company laws and the registration of businesses |
| `docs/method/conflicts--enforcement.md` | Its part on enforcement procedure laws |
| `docs/method/conflicts--constitutions-and-elections.md` | Its part on constitutions and the election law: read it too when a norm is of a constitution or the election law |
| `docs/method/conflicts--obligations-and-property.md` | Its part on bankruptcy, obligations and pledges, real rights and land registers: read it too when a norm is of such a law |
| `docs/method/conflicts--data-protection.md` | Its part on the state data protection law of 2025 |
| `docs/method/conflicts--treaties.md` | Its part on treaties against laws: read it too when a norm is of a treaty or convention |
| `docs/method/conflicts--taxes-and-contributions.md` | Its part on taxes and contributions: read it too when a norm is of a tax law or a law on contributions |
| `docs/method/conflicts--cantonal-laws.md` | Its part on cantonal laws beside a federal law: read it too when a norm is of a cantonal law |
| `docs/method/conflicts--free-legal-aid.md` | Its part on free legal aid in the cantons: read it too when a norm is of a law on free legal aid |
| `docs/method/conflicts--hunting-and-animals.md` | Its part on hunting, animal welfare and the means of catching game: read it too when a norm is of such a law |
| `docs/method/conflicts--house-rules.md` | Its part on house rules of prisons and of the correctional home, and on waiting times and limits in the laws on the execution of sanctions: read it too when a norm is of one of these |
| `docs/method/conflicts--two-decisions.md` | Its part on two laws that give a decision, consent or form to two bodies |
| `docs/method/conflicts--lists-of-documents.md` | Its part on a bylaw's list of papers to enclose: read it too when a norm says what is enclosed with a request |
| `docs/method/conflicts--judicial-council.md` | Its part on the Judicial Council (its law and rules of procedure) and the state law on conflict of interest: read it too when a norm is of one of these |
| `docs/method/conflicts--convictions.md` | Its part on what a criminal code lets follow from a conviction: bars on rights and posts |
| `docs/method/conflicts--equality.md` | Its part on the state laws on discrimination and on gender equality: read it too when a norm is of one of them, or when a law fixes a board or commission at exactly three members |
| `docs/method/conflicts--veterans.md` | Its part on the FBiH laws on veterans' benefits: read it too when a norm is of a law on veterans or war honours |
| `docs/method/conflicts--pay-and-collective-agreements.md` | Its part on collective agreements and the state pay law: read it too when a norm is of a collective agreement or sets pay in the institutions of BiH |
| `docs/method/candidates.md` | Applicable analysis in every candidate search; the coverage ledger; bulk runs; the retrospective sweep |
| `docs/method/search-tools.md` | Finite-case search; joint compliance; threshold-grid search |
| `docs/method/discovery.md` | Deterministic discovery schedules (`scripts/discovery/`) |
| `docs/method/findings.md` | Recording a finding (schema, quotes, severity); four separate axes |
| `docs/method/defects.md` | Defects other than conflicts: kinds, fields, proof predicates, definition circles |
| `docs/method/formalizing.md` | Formalizing a candidate; exceptions, priority rules and open terms; proof integrity |
| `docs/method/temporal.md` | Temporal scope: validity windows, generated dates, evidence |
| `docs/method/cross-check.md` | The blind cross-check, also for defect kinds |
| `docs/method/maintenance.md` | Maintenance rounds (`scripts/maintenance/delta.py`) |
| `docs/method/mechanical-errors.md` | The cross-reference and text linter, amendment regression lint |

Older files cite sections as `docs/method.md`, "Section": `docs/method/README.md` says which module holds each.
