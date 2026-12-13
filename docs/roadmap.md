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
   read for free, how to fetch them, and their licence position. Fetch scripts in `scripts/corpus/`.
3. **Constitutions.** BiH Constitution (Annex 4 of the Dayton Agreement), FBiH Constitution,
   RS Constitution, Brčko Statute, ingested and split into articles.
4. **Domain sweeps** (the main loop). For each domain, in this order:
   administrative procedure → labour → indirect and direct taxes → company law →
   civil procedure → criminal procedure → misdemeanours → personal data → public procurement →
   banking and AML → health insurance → pensions → inheritance and property → education.
   A sweep covers the domain's main law at every level (state, FBiH, RS, Brčko) and its main
   implementing bylaws, and runs as these issues:
   1. *Ingest <domain>*: acts into `corpus/`, `corpus/INDEX.md` updated.
   2. *Extract norms <domain>*: `norms.jsonl` per act.
   3. *Find candidates <domain>*: within each act, act vs its bylaws, act vs its
      amendments, entity vs state where the state law binds. Candidates into `findings.json`.
   4. *Certify <domain> (batch N)*: up to 5 candidates per issue formalized and proved, or rejected.
5. **Cantons.** The same sweeps for cantonal laws in the domains cantons legislate
   (education, health, police, spatial planning), one canton per sweep.
6. **Maintenance.** Monthly: check the gazettes for amendments to ingested acts; re-run the
   affected candidates; mark findings an amendment resolved as `rejected` ("resolved by …").

## Keeping the queue alive

Before finishing **any** issue, run `python3 scripts/queue.py list`. If fewer than 3 issues
are open, add the next ones from the phases above with `python3 scripts/queue.py add`, so the
runner always has work. Rules:

- Add the issue that directly follows the one you finished, and at most two more.
- Order them with `--blocked-by` when one needs the other's output.
- Each issue is small enough for one session (about 2 hours): one domain stage, or at most
  5 certifications. Split bigger work.
- Each issue body says what to do, which files change, and when it is done, and links this
  roadmap's phase. Write it for a session with no other context.
- Never add an issue that is already done (check `corpus/INDEX.md`, `findings/findings.json`
  and the git log) or open (the list shows open titles).
- Record where the plan stands in `docs/progress.md` (one line per finished issue, newest first).
