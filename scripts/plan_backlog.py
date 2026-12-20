#!/usr/bin/env python3
"""Files the whole planned backlog of docs/roadmap.md as Linear issues, so the runner never
runs out of work.

  plan_backlog.py --dry-run     print the plan
  plan_backlog.py               file every planned issue that does not exist yet
  plan_backlog.py --refresh [--dry-run]
                                rewrite the body of every planned issue still in Todo to the current template
                                (MH-506: templates change, queued issues follow; nothing is filed)
  plan_backlog.py --reprioritize [--dry-run]
                                raise every planned issue still in Todo to its policy priority; never lowers one
                                (MH-727; nothing is filed)

Priorities follow the queue policy (MH-727, scripts/backlog/queue_policy.py): ingestion and norm extraction, and
a canton's candidate search, are filed at P2 (High), so breadth and scope discovery run first; every other planned
issue (domain candidate searches, certify batches, maintenance, the planning issue) at P4 (Low).

Idempotent: an issue whose title already exists (any state, label BiH-Law) is not filed
again (nor its priority changed), and its identifier is reused for the blocking relations. Issues are filed in plan
order: the runner takes the oldest unblocked issue first, so the plan runs domain by domain,
and a stuck issue only holds up its own domain.

Reads LINEAR_API_KEY from the environment.
"""
import json
import os
import sys
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts/backlog"))
from queue_policy import PLANNED_DEFAULT, priority, raised  # noqa: E402

CONTRACT = json.loads((ROOT / ".agent/runner.json").read_text(encoding="utf8"))
TEAM = CONTRACT["linear"]["teamKey"]
LABEL = CONTRACT["linear"]["queueLabel"]
READY = CONTRACT["linear"]["readyState"]
PROJECT = "BiH law contradictions (Lean)"

# State and entity domains (docs/roadmap.md phase 4), after administrative procedure, which
# its own chain covers. Each: (slug, title, the main laws to look for).
DOMAINS = [
    ("labour", "labour",
     "the labour laws of FBiH, RS and Brčko District and the Law on Labour in the Institutions of BiH; "
     "bylaws on working hours, leave and dismissal"),
    ("taxes", "tax",
     "state laws on indirect taxation and VAT; FBiH and RS laws on income tax, profit tax and tax administration; "
     "Brčko tax laws; their implementing rulebooks"),
    ("company", "company",
     "laws on business companies of FBiH, RS and Brčko; state framework law on registration of business entities; "
     "entity registration laws"),
    ("civil-procedure", "civil procedure",
     "laws on civil procedure of FBiH, RS, Brčko and BiH; laws on enforcement procedure"),
    ("criminal-procedure", "criminal procedure",
     "criminal procedure codes of BiH, FBiH, RS and Brčko; laws on execution of criminal sanctions"),
    ("misdemeanours", "misdemeanour",
     "laws on misdemeanours of BiH, FBiH, RS and Brčko"),
    ("data-protection", "data protection",
     "the state law on personal data protection and the entity and Brčko rules that apply it"),
    ("procurement", "public procurement",
     "the state law on public procurement and its bylaws; entity and Brčko rules on procurement bodies and concessions"),
    ("banking", "banking and AML",
     "FBiH and RS laws on banks and banking agencies; the state law on prevention of money laundering and financing "
     "of terrorist activities; Central Bank law"),
    ("health-insurance", "health insurance",
     "laws on health insurance of FBiH, RS and Brčko; laws on health care where they set insurance rights"),
    ("pensions", "pension and disability insurance",
     "laws on pension and disability insurance of FBiH, RS and Brčko"),
    ("property", "property and inheritance",
     "laws on property relations (stvarna prava), inheritance and land registers of FBiH, RS and Brčko"),
    ("education", "education",
     "the state framework laws on primary, secondary and higher education and the entity and Brčko education laws"),
]

CANTONS = ["Unsko-sanski kanton", "Posavski kanton", "Tuzlanski kanton", "Zeničko-dobojski kanton",
           "Bosansko-podrinjski kanton Goražde", "Srednjobosanski kanton", "Hercegovačko-neretvanski kanton",
           "Zapadnohercegovački kanton", "Kanton Sarajevo", "Kanton 10"]
CANTON_DOMAINS = [
    ("education", "education", "the canton's laws on primary, secondary and higher education"),
    ("health", "health care", "the canton's laws on health care and health institutions"),
    ("internal-affairs", "internal affairs", "the canton's laws on internal affairs and police officials"),
    ("spatial-planning", "spatial planning and construction", "the canton's law on spatial planning and construction"),
]

FOOTER = ("\n\nFollow `.claude/skills/deliver-issue/SKILL.md`, `docs/method.md` and `docs/roadmap.md`. "
          "This issue was filed by `scripts/plan_backlog.py`; if its work turns out to be done already, close it "
          "as Canceled with a one-line reason.")


# MH-260: a certify batch proves; a separate blind session cross-checks before `certified`.
CROSS_CHECK = (" Proven findings stay `candidate` with `lean` set; file one \"Cross-check: BIH-…\" issue for them "
               "(`docs/method/cross-check.md`, \"Cross-check\").")

# MH-506 (Lexifina rollout 1): every candidate search screens for every applicable technique and records it.
SCREENING = (" Read definitions, scope and transitional articles first, then screen the acts for every technique of "
             "`docs/method/candidates.md` \"Applicable analysis in every candidate search\" (finite cases; thresholds, permissions, "
             "sets, shares and exceptions, with evidence-linked schedules and `scripts/discovery/run.py --search`; dead "
             "rules; impossible duties; definitions with `scripts/corpus/definitions.py`; gaps; temporal scope; joint "
             "compliance) and write `documentation/screening/<issue-id-lower>.json` (`scripts/screening/check.py --new`): "
             "each technique found, searched_no_defect, not_applicable, unsupported or deferred (with the issue that will "
             "do it). Tool hits are reread before they become candidates; candidates go to the certify batches and the "
             "blind cross-check. Then rebuild the coverage ledger (`python3 scripts/ledger/ledger.py`, "
             "`documentation/ledger/README.md`) and commit it with the record.")
# MH-345: extraction links every paragraph and list item to a norm or a review record.
COVERAGE = (" Link every paragraph and list item to a norm or a review record (`scripts/corpus/coverage.py`, "
            "`corpus/README.md` \"Coverage by paragraph and list item\") and report what is left unread.")

# MH-510 (Lexifina rollout 5): every maintenance round runs the temporal and amendment checks on what it re-ingested.
MAINTENANCE_CHECKS = (" For each amended act record the amending act's dates and the paragraphs and points it changed in "
                      "`meta.json` `validity` (known with evidence, or `unknown` with `decided_by`; never guessed), then run "
                      "`python3 scripts/maintenance/delta.py --issue <this issue> --md documentation/maintenance/<issue>.md "
                      "--json documentation/maintenance/<issue>.json --lean BihLaw/Maintenance/<Issue>.lean` once for the "
                      "round (`docs/method/maintenance.md`, \"Maintenance: amendments\"; `corpus/MAINTENANCE.md`): it validates the "
                      "edits, lints before and after, maps renumbered citations, compares the applicability windows of the "
                      "affected findings and lists the ledger entries to recheck. Do its actions (re-extract, re-read, "
                      "recheck only `recheck` entries in this issue's applicable-analysis record with an "
                      "`amendment_regression` entry per amended act), rebuild the ledger, and finish with `--strict` "
                      "passing. One consolidated report; no issue per act. Bills and drafts stay out.")

def plan() -> list[dict]:
    """Planned issues in order: key, title, body, blocked_by (keys or Linear identifiers)."""
    items: list[dict] = []

    def add(key, title, body, blocked_by=()):
        items.append({"key": key, "title": title, "body": body + FOOTER, "blocked_by": list(blocked_by),
                      "priority": priority(title, PLANNED_DEFAULT)})

    add("constitutions-candidates", "Find candidates: constitutions (entity vs state, competence)",
        "Phase 3 of `docs/roadmap.md`. Compare the BiH Constitution with the FBiH and RS Constitutions and the Brčko "
        "Statute already in `corpus/`. Look for entity or district provisions that contradict a state provision on a "
        "matter both govern, and for competence conflicts. Extract the norms of the articles you compare into "
        "`norms.jsonl` first. Record competence conflicts as `candidate` with kind `competence` (they cannot be "
        "certified). Done when every candidate is in `findings/findings.json` and the PR is merged." + SCREENING,
        ["MH-59"])
    add("admin-certify-1", "Certify: administrative procedure (batch 1)",
        "Phase 4, administrative procedure. Formalize and prove up to 5 `candidate` findings of the administrative "
        "procedure sweep, or reject them with a reason (`docs/method.md`). If candidates remain, file "
        "\"Certify: administrative procedure (batch 2)\" with `scripts/queue.py add`." + CROSS_CHECK,
        ["MH-61"])
    # MH-61 covers the state, FBiH and Brčko laws only; MH-58 ingests the bylaws but nothing
    # extracts or compares them. These two close the administrative procedure sweep.
    add("admin-extract-bylaws", "Extract norms: administrative procedure bylaws",
        "Phase 4, administrative procedure, stage 2b. Write `norms.jsonl` for every administrative procedure bylaw "
        "ingested by MH-58, checked by `scripts/corpus/check_norms.py`, and update the Norms column in "
        "`corpus/INDEX.md`. If MH-58 filed a follow-up for more bylaws, cover only those already in `corpus/`."
        + COVERAGE,
        ["MH-58"])
    add("admin-candidates-rest", "Find candidates: administrative procedure (RS law and bylaws)",
        "Phase 4, administrative procedure, stage 3, the parts MH-61 left out. Compare the norms of the RS Zakon o "
        "opštem upravnom postupku within the act (norms from MH-60), and each administrative procedure bylaw against "
        "the law it implements and within itself. Add every candidate to `findings/findings.json` with all fields; "
        "record nothing for differences between legal orders. If candidates remain uncertified after the existing "
        "certify batches, file the next \"Certify: administrative procedure (batch N)\"." + SCREENING,
        ["MH-60", "admin-extract-bylaws"])

    for n, (slug, name, acts) in enumerate(DOMAINS):
        k = f"d-{slug}"
        add(f"{k}-ingest-laws", f"Ingest {name} laws (state, FBiH, RS, Brčko)",
            f"Phase 4 of `docs/roadmap.md`, {name} sweep, stage 1. Ingest the current versions of {acts}, at every "
            "level that has them, with `scripts/corpus/fetch_act.py` and the sources in `corpus/SOURCES.md`. Apply "
            "amendments where no consolidated text exists and record that in `meta.json`. If one act needs hand "
            "consolidation, ingest the others and file it as its own issue. Done when `corpus/INDEX.md` lists them.")
        add(f"{k}-ingest-bylaws", f"Ingest {name} bylaws (state, FBiH, RS, Brčko)",
            f"Phase 4, {name} sweep, stage 1b. Ingest the main implementing bylaws (rulebooks, decrees, instructions) "
            f"of the {name} laws in `corpus/` that are freely available from official sources. At most about 12 "
            "acts; file the rest as a follow-up issue.", [f"{k}-ingest-laws"])
        add(f"{k}-extract-laws", f"Extract norms: {name} laws",
            f"Phase 4, {name} sweep, stage 2. Write `norms.jsonl` for every {name} law in `corpus/`, checked by "
            "`scripts/corpus/check_norms.py`. If one session cannot cover all, finish whole acts and file the rest."
            + COVERAGE,
            [f"{k}-ingest-laws"])
        add(f"{k}-extract-bylaws", f"Extract norms: {name} bylaws",
            f"Phase 4, {name} sweep, stage 2b. Write `norms.jsonl` for every {name} bylaw in `corpus/`." + COVERAGE,
            [f"{k}-ingest-bylaws"])
        add(f"{k}-candidates", f"Find candidates: {name}",
            f"Phase 4, {name} sweep, stage 3. Compare the {name} norms: within each act, act vs its bylaws, act vs "
            "its amendments, and entity or district vs state where the state law binds them. Add every candidate to "
            "`findings/findings.json` with all fields; record nothing for FBiH/RS divergences." + SCREENING,
            [f"{k}-extract-laws", f"{k}-extract-bylaws"])
        add(f"{k}-certify-1", f"Certify: {name} (batch 1)",
            f"Phase 4, {name} sweep, stage 4. Formalize and prove up to 5 `candidate` findings of the {name} sweep, "
            f"or reject them with a reason. If candidates remain, file \"Certify: {name} (batch 2)\" (and so on) "
            "with `scripts/queue.py add`." + CROSS_CHECK, [f"{k}-candidates"])
        if n % 4 == 3:
            add(f"maintenance-{n // 4 + 1}", f"Maintenance: amendments to ingested acts (round {n // 4 + 1})",
                "Phase 6 of `docs/roadmap.md`. For every act in `corpus/INDEX.md`, check the official gazette's act "
                "lists since the version read for amendments. Re-ingest amended acts, re-extract their norms, and "
                "re-check the findings that cite them: an amendment that resolves a finding makes it `rejected` "
                "(\"resolved by …\"); one that creates a new conflict becomes a candidate (with this issue's "
                "applicable-analysis record, `docs/method.md`)." + MAINTENANCE_CHECKS)

    for canton in CANTONS:
        c = "c-" + canton.lower().replace(" ", "-").replace("č", "c").replace("ž", "z").replace("š", "s")
        for slug, name, acts in CANTON_DOMAINS:
            add(f"{c}-{slug}-ingest", f"{canton}: ingest and extract {name} laws",
                f"Phase 5 of `docs/roadmap.md`. Ingest {acts} (current version, official source, `corpus/canton-"
                f"<name>/`) and write their `norms.jsonl`. If the canton has no such law, close as Canceled with "
                "that reason." + COVERAGE)
            add(f"{c}-{slug}-candidates", f"{canton}: find candidates in {name}",
                f"Phase 5. Compare the canton's {name} norms within each act and against the FBiH and state laws in "
                "`corpus/` that bind the canton (ingest a missing FBiH framework law first, or file it). Add the "
                "candidates to `findings/findings.json`." + SCREENING, [f"{c}-{slug}-ingest"])
        add(f"{c}-certify-1", f"{canton}: certify (batch 1)",
            f"Phase 5. Formalize and prove up to 5 `candidate` findings of {canton}, or reject them. If "
            f"candidates remain, file \"{canton}: certify (batch 2)\"." + CROSS_CHECK,
            [f"{c}-{slug}-candidates" for slug, _, _ in CANTON_DOMAINS])

    add("maintenance-final", "Maintenance: amendments to ingested acts (after the cantons)",
        "Phase 6 of `docs/roadmap.md`, as in the earlier maintenance rounds, for all acts in `corpus/INDEX.md`."
        + MAINTENANCE_CHECKS)
    add("plan-next", "Plan: review coverage and file the next backlog",
        "The planned backlog is worked through. Review `corpus/INDEX.md`, `findings/findings.json` and "
        "`docs/progress.md`: which domains and legal orders are thin, which candidate kinds were most often rejected, "
        "which sources failed. Update `docs/roadmap.md` with a phase 7 (more domains, deeper bylaw coverage, a "
        "maintenance round every month), add its issues to `scripts/plan_backlog.py`, run it, and file this same "
        "planning issue again at the end of the new backlog so the work never runs dry.")
    return items


def gql(query: str, variables: dict) -> dict:
    request = urllib.request.Request("https://api.linear.app/graphql",
        data=json.dumps({"query": query, "variables": variables}).encode(),
        headers={"Authorization": os.environ["LINEAR_API_KEY"], "Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=60) as response:
        body = json.load(response)
    if body.get("errors"):
        raise SystemExit(f"Linear error: {body['errors']}")
    return body["data"]


def existing() -> dict[str, dict]:
    """Every issue with the label, any state: lower-cased title -> {id, identifier}."""
    found: dict[str, dict] = {}
    after = None
    while True:
        data = gql("""query($team: String!, $label: String!, $after: String) {
          issues(first: 100, after: $after, includeArchived: false,
                 filter: { team: { key: { eq: $team } }, labels: { some: { name: { eq: $label } } } }) {
            nodes { id identifier title } pageInfo { hasNextPage endCursor } } }""",
                   {"team": TEAM, "label": LABEL, "after": after})["issues"]
        for node in data["nodes"]:
            found[node["title"].strip().lower()] = node
        if not data["pageInfo"]["hasNextPage"]:
            return found
        after = data["pageInfo"]["endCursor"]


def refresh(items: list[dict], dry_run: bool) -> int:
    """Rewrite the body of each planned issue that is still in the ready state to its current template."""
    by_title = {item["title"].strip().lower(): item for item in items}
    changed = 0
    after = None
    while True:
        data = gql("""query($team: String!, $label: String!, $state: String!, $after: String) {
          issues(first: 100, after: $after, filter: { team: { key: { eq: $team } },
                 labels: { some: { name: { eq: $label } } }, state: { name: { eq: $state } } }) {
            nodes { id identifier title description } pageInfo { hasNextPage endCursor } } }""",
                   {"team": TEAM, "label": LABEL, "state": READY, "after": after})["issues"]
        for node in data["nodes"]:
            item = by_title.get(node["title"].strip().lower())
            body = (node["description"] or "").strip()
            if item is None or body == item["body"].strip():
                continue
            # Only a body the template merely grew from (an older template, not edited by hand) is replaced.
            if not item["body"].replace(FOOTER, "").startswith(body.replace(FOOTER.strip(), "").strip()):
                print(f"Skipped {node['identifier']} {node['title']}: its body was edited by hand")
                continue
            changed += 1
            print(f"{'Would refresh' if dry_run else 'Refreshed'} {node['identifier']} {node['title']}")
            if not dry_run:
                gql("mutation($id: String!, $input: IssueUpdateInput!) { issueUpdate(id: $id, input: $input) { success } }",
                    {"id": node["id"], "input": {"description": item["body"]}})
                time.sleep(0.2)
        if not data["pageInfo"]["hasNextPage"]:
            break
        after = data["pageInfo"]["endCursor"]
    print(f"{changed} planned issue(s) in {READY} {'to refresh' if dry_run else 'refreshed'}.")
    return 0


def reprioritize(items: list[dict], dry_run: bool) -> int:
    """Raise each planned issue still in the ready state to its policy priority (MH-727); never lower one.

    Issues In Progress are left alone (a running session is not disturbed), and so is any issue whose priority is
    already that high or higher."""
    by_title = {item["title"].strip().lower(): item for item in items}
    changed = 0
    after = None
    while True:
        data = gql("""query($team: String!, $label: String!, $state: String!, $after: String) {
          issues(first: 100, after: $after, filter: { team: { key: { eq: $team } },
                 labels: { some: { name: { eq: $label } } }, state: { name: { eq: $state } } }) {
            nodes { id identifier title priority } pageInfo { hasNextPage endCursor } } }""",
                   {"team": TEAM, "label": LABEL, "state": READY, "after": after})["issues"]
        for node in data["nodes"]:
            item = by_title.get(node["title"].strip().lower())
            new = raised(node["priority"], item["priority"]) if item else None
            if new is None:
                continue
            changed += 1
            print(f"{'Would raise' if dry_run else 'Raised'} {node['identifier']} P{node['priority']} -> P{new} "
                  f"{node['title']}")
            if not dry_run:
                gql("mutation($id: String!, $input: IssueUpdateInput!) { issueUpdate(id: $id, input: $input) { success } }",
                    {"id": node["id"], "input": {"priority": new}})
                time.sleep(0.2)
        if not data["pageInfo"]["hasNextPage"]:
            break
        after = data["pageInfo"]["endCursor"]
    print(f"{changed} planned issue(s) in {READY} {'to raise' if dry_run else 'raised'}.")
    return 0


def main() -> int:
    items = plan()
    if "--refresh" in sys.argv:
        return refresh(items, "--dry-run" in sys.argv)
    if "--reprioritize" in sys.argv:
        return reprioritize(items, "--dry-run" in sys.argv)
    if "--dry-run" in sys.argv:
        for i, item in enumerate(items, 1):
            print(f"{i:3}. P{item['priority']} {item['title']}"
                  + (f"  [after {', '.join(item['blocked_by'])}]" if item["blocked_by"] else ""))
        print(f"{len(items)} planned issues")
        return 0
    ids = gql("""query($team: String!, $label: String!, $project: String!) {
      teams(filter: { key: { eq: $team } }) { nodes { id states { nodes { id name } } } }
      issueLabels(filter: { name: { eq: $label } }) { nodes { id } }
      projects(filter: { name: { eq: $project } }) { nodes { id } } }""", {"team": TEAM, "label": LABEL, "project": PROJECT})
    team = ids["teams"]["nodes"][0]
    state = next(s["id"] for s in team["states"]["nodes"] if s["name"] == READY)
    label = ids["issueLabels"]["nodes"][0]["id"]
    project = ids["projects"]["nodes"][0]["id"] if ids["projects"]["nodes"] else None
    have = existing()
    by_key: dict[str, dict] = {}
    created = 0
    for item in items:
        known = have.get(item["title"].strip().lower())
        if known:
            by_key[item["key"]] = known
            continue
        payload = {"teamId": team["id"], "stateId": state, "labelIds": [label], "title": item["title"],
                   "description": item["body"], "priority": item["priority"]}
        if project:
            payload["projectId"] = project
        issue = gql("mutation($input: IssueCreateInput!) { issueCreate(input: $input) { issue { id identifier } } }",
                    {"input": payload})["issueCreate"]["issue"]
        by_key[item["key"]] = issue
        created += 1
        for blocker in item["blocked_by"]:
            ref = by_key.get(blocker)
            if ref is None:
                ref = gql("query($id: String!) { issue(id: $id) { id identifier } }", {"id": blocker})["issue"]
            gql("mutation($input: IssueRelationCreateInput!) { issueRelationCreate(input: $input) { success } }",
                {"input": {"issueId": ref["id"], "relatedIssueId": issue["id"], "type": "blocks"}})
        print(f"Filed {issue['identifier']} P{item['priority']} {item['title']}")
        time.sleep(0.3)
    print(f"Done: {created} filed, {len(items) - created} already existed, {len(items)} planned.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
