# Independent legal review (MH-658)

**Status on 2 January 2027: packets renewed, not sent, no response received. No finding of this project has been
reviewed by a lawyer.** Until a qualified lawyer's written response is received, no document, release, report or
statement of the project may say or suggest that a finding was externally reviewed. After a response, only the
findings it covers may be described as reviewed, and only with the verdict the lawyer gave.

Certified means proved twice in Lean 4 from formal versions of the provisions, the second time blind
(`docs/method/cross-check.md`). A proof shows that the conflict follows from the formal versions; it does not show that
the formal versions say what the articles say, or that a court would see a conflict. This review asks a lawyer exactly
that, for 20 findings.

## The 20 findings

`packets/README.md` lists them, with links to one packet per finding (`packets/BIH-xxxx.md`). They cover administrative
and tax procedure, labour, public procurement, pensions, health insurance, property, education, VAT and excise, criminal
law, elections and public assembly; the state, the Federation, Republika Srpska and Brčko District; and every kind of
conflict scope the project certifies except amendments and conflicts across legal orders other than state against entity.

How they were chosen (`selection.json`, which also says why each one was picked):

1. Automatic criteria: certified with a blind cross-check; a conflict between norms (`duty_conflict` or
   `permission_conflict`), not a defect of a single provision; scope not `amendment` (drafting slips of amending acts);
   severity `high` or `medium` (the agent's own estimate); no `open_terms` (the proof does not rest on a term a body or
   court decides); no `quote_exceptions` (every quote is checked verbatim against the cited provision).
2. By hand: one finding per family of near-identical findings, spread over domains and legal orders, preferring those
   that affect many people. BIH-0001 stands for the same rule in four laws on administrative procedure, BIH-0292 for who
   appoints school directors, BIH-3740 for the same clash in seven cantonal constitutions, BIH-3790 for the laws on
   assembly, and BIH-2237 and BIH-3527 for the large family of criminal articles that set two penalty bands for one act.

On 2 January 2027 eight findings of the first selection (19 December 2026) of narrower interest (BIH-0079, 0091, 0098,
0106, 0180, 0219, 0274, 0487) gave way to eight of high severity found since (BIH-1850, 2237, 2549, 3229, 3527, 3740,
3764, 3790). The first set was never sent. All 20 are certified in v1.0, and the proof links point to its commit. None of
the 20 is among the cross-checks whose blind order v1.0 leaves in doubt (`docs/releases/v1.0-readiness.md`).

The selection is not a random sample: it was picked for clear texts and wide effect. The share of it that a lawyer
confirms says nothing exact about the other certified findings.

Several proofs rest on a question the project cannot decide, and the packets ask it: whether the State could bind the
entities in education (BIH-0289, 0292), whether one act is one offence or two (BIH-2237, 2549, 3527).

## What a packet holds

Packets are in Bosnian only, like everything the lawyer gets (`CLAUDE.md`, "Language"); this guide is for the repository.

1. The claim (`claim_bs`), its kind, scope, severity and proof status, and why it was selected.
2. Every article the finding cites, whole and verbatim from `corpus/`, with the quotes the finding rests on and the sources.
3. The version read: gazette numbers, whether the text is an official consolidation, another body's or the project's own
   (`meta.json` `consolidation`, MH-673), and the dates the corpus records. Where it records none, the packet asks.
4. The priority analysis the proofs use (lex specialis, lex posterior, lex superior, express clauses), in words.
5. Links to both Lean modules at the commit of v1.0 (`source_commit` in `selection.json`).
6. The explanation, `explanation_bs`. For the findings added on 2 January 2027 it is a summary of the longer English one.
7. Seven general questions and one for that finding.
8. A response form. Its verdicts map onto `legal_review.verdict`: "slažem se" `agrees`, "ne slažem se" `disagrees`,
   "nisam siguran/sigurna" `unsure`.

`packets/README.md` is the overview for the lawyer, with the note on what is asked.

## For the owner

1. Engage a lawyer qualified in Bosnia and Herzegovina (an advokat, or a law teacher of public or administrative law)
   who has had no part in the project, and ask them to declare any conflict of interest. One reviewer for all 20 is
   enough to start; a second reviewer for the findings the first marks `unsure` is worth considering.
2. Send `packets/README.md` and the 20 packets (Markdown; `pandoc packets/BIH-0001.md -o BIH-0001.pdf` makes a PDF). Agree the fee and a reply date. A draft e-mail, in Bosnian, is
   in `invitation.md`.
3. Before sending, run `python3 scripts/legal_review/packets.py --check`. If it reports packets as stale (a finding or
   an act changed since they were made), regenerate them with `python3 scripts/legal_review/packets.py` and send the
   new ones.
4. When a response arrives, store it unchanged in `responses/` (`responses/BIH-xxxx.md` or the signed PDF), then enter
   the lawyer's verdict in the finding's `legal_review` (`scripts/findings_store.py update`): `reviewer` (name and
   qualification), `date` (of the response), `verdict` (as the lawyer ticked it), `note` (the lawyer's main reason, in
   their words, and the file in `responses/`). Run `python3 scripts/check_findings.py` and
   `python3 scripts/render_report.py`. Only the lawyer's own verdict goes there: an agent session never writes
   `legal_review`, not even from a response (`docs/method.md`, "Rules for every session").
5. File an issue for each `disagrees` or `unsure`: a session then reads the response against the articles and either
   keeps the finding with the lawyer's reasoning added to `explanation`, returns it to `candidate`, or rejects it with
   the reason. The answers to the general questions (a later amendment, case law, a priority rule the project does not
   model) may also call for changes to the method or to other findings.

## What the answers decide

Tier 2 pauses after its current limits are worked off (`docs/tier2.md`), and the owner decides with the answers whether
to go on. Count the verdicts, and read Q5 (is it settled by a priority rule), Q6 (does practice settle it) and Q7 (does
it matter). If most findings are `disagrees`, or are settled in practice and of no weight, more searching is not
worth its cost; the reasons then show which kinds of finding to drop or to read differently.

## Files

- `invitation.md`: the draft e-mail to the lawyer, in Bosnian. Nobody has sent it.

- `selection.json`: the 20 ids, the criteria, why each was chosen, the Bosnian claim and the question for each finding,
  and the commit the proof links point to.
- `packets/`: generated by `scripts/legal_review/packets.py`; do not edit by hand. `--check` fails when a selected
  finding no longer meets the criteria, a phrase the selection quotes is not verbatim in the cited articles, a Lean
  module is missing from the pinned commit, or a packet is missing; it reports stale packets without failing.
- `responses/`: the lawyer's responses, unchanged (empty until one is received).
