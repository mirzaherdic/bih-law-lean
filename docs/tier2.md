# Tier 2 delivery (MH-2785)

Tier 2 covers every domain in `corpus/legal-domains.json`. Check the state, FBiH, RS, Brčko and all ten cantons
where each domain applies. The initial inventory for each domain is a workstream in Linear. The existing `BiH-Law`
runner picks up its issues in the normal delivery queue.

## Current limits

Owner's decision, 2 January 2027: settle what is already found, finish the domains already started, and then pause for
a lawyer's review (`documentation/legal-review/README.md`) before deciding whether to go on. `scripts/queue.py` enforces it
(`scripts/backlog/tier2.py`, `STARTED` and `limits`):

- **No new domain.** Only the eight inventoried domains go on: constitutional law and elections, personal data,
  misdemeanours, criminal law, pensions and social security, education, health, banking. The other inventories are parked in
  Backlog. Certify and cross-check work on findings already recorded is filed in every domain.
- **Proof work first.** Certify and cross-check issues are filed at P2, or P1 when a finding has high severity; ingesting,
  extraction and searches at P3.
- **Laws, and a bylaw only when needed.** An ingest names the law or treaty it takes up (`--primary-law "<title>"`). Work
  on bylaws alone needs a live candidate that cannot be decided without them (`--needed-for BIH-0123`); that a law refers
  to the bylaw is not enough. Otherwise file nothing: name the bylaw in the lead file or the source notes. An issue on a law
  may still compare it with bylaws that are in the corpus with their norms.

A refusal is final: do not reword a title to pass it. Where the sections below ask for more, these limits apply.

## What to cover

- Inventory current primary legislation and implementing acts that materially affect the rules being checked.
  Include earlier versions where their application periods affect a finding. Reuse existing corpus texts,
  source records, norms, screening records and findings. An act spanning several domains only needs to be
  ingested once. Coordinate overlapping work in Linear.
- Record one section per legal order in `documentation/tier2/<inventory-issue>.md`. For each identified gap,
  record the instrument, sources, current stage, and the issue taking the next step. Where a legal order has
  no applicable act or no readable source, give the basis or the sources checked and finish the other work.
  Split large inventories by legal order and link the continuation issues. Keep batch outcomes in their usual
  corpus, screening and findings records.
- Finish the missing stages in order: ingest and lint, extract or repair norm coverage, search applicable
  techniques and record coverage, decide whether to certify or reject candidates, then independently cross-check
  proofs. Use the coverage ledger to target outstanding work. Reuse a current record for work it already covers.
- Include the earlier open candidates in the inventory. Where the record already explains why a candidate stays
  open, revisit it when new text, evidence or a technique addresses that reason. Record remaining assumptions,
  unsupported techniques and legal uncertainties. See `docs/method/cross-check.md` before any blind review.

The Tier 1 register and its December 28 closure audit remain the record for v1.0. Tier 2 uses the same legal and
formal methods. It continues through the recorded domain work and ends when the inventories and their follow-ups
are accounted for. Routine maintenance rounds and recurring reseeding are outside this programme.

## Filing and running

The launch command is rerunnable. An inventory already filed once, in any state, is left to its existing issue.

```bash
python3 scripts/queue.py seed-tier2 --parent MH-2785 --dry-run
python3 scripts/queue.py seed-tier2 --parent MH-2785
python3 scripts/queue.py audit
```

In an inventory or delivery issue, file session-sized follow-ups while the context is fresh:

```bash
python3 scripts/queue.py add --tier2-domain "Education" \
  --title "Ingest the current primary education acts, part 1" --body-file ingest.md
python3 scripts/queue.py add --tier2-domain "Education" --tier2-act <order/act> \
  --title "Extract norms: primary education acts, part 1" --body-file extract.md --blocked-by <ingest-issue>
python3 scripts/cross_check_issue.py BIH-0123 > blind.md
python3 scripts/queue.py add --tier2-domain "Education" \
  --title "Cross-check: BIH-0123" --body-file blind.md
```

Use the full registered domain name. Start titles with `Tier 2 inventory:`, `Sources:`, `Ingest`, `Re-ingest`,
`Extract norms:`, `Find candidates:`, `Certify:` or `Cross-check:`. Give the exact corpus folders for extraction and
search. For an act still to be ingested, write its title, legal order and source in the issue body. File an extraction
after its acts exist, or have the ingest issue file it when their corpus entries are ready. When the input already
exists, use `--blocked-by` to order an issue after work that changes the input. Certify and cross-check at most five
live candidates at a time. Use the blind issue body verbatim. It takes only the finding IDs in the title.

Close out each stage by filing the next runnable or dependency-blocked batches, or by recording why the work ends
there. The queue reuses active issues and existing Tier 2 work. Earlier issues parked in Backlog stay there, and
Tier 2 can file the work it still needs. For a cross-check batch with partial overlap, file a blind issue for the
IDs the queue says remain. The launch issue lists the initial inventories. Each inventory links its delivery batches, and the
coverage ledger shows the searches on disk.
