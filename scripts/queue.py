#!/usr/bin/env python3
"""The project's Linear delivery queue (docs/roadmap.md).

  queue.py list                       open queue issues (Todo / In Progress) with the label
  queue.py add --title T --body-file F [--blocked-by MH-12] REFERENCE [--dry-run]
                                      files one issue in Todo, if its core reference holds (--dry-run: only says so)
      REFERENCE, one or more of:
        --core-act fbih/zakon-o-radu        an approved core act (scripts/backlog/tier1.json)
        --core-gap civil-procedure          an approved core gap; only for an ingest
        --core-finding BIH-0123             a live finding that cites a core act (those in the title count already)
        --dependency FILE.json              an act outside the core that a core provision cannot be decided without
      Or for Tier 2:
        --tier2-domain NAME                 domain from corpus/legal-domains.json
        --tier2-act ORDER/ACT               corpus act in the domain (repeat for a batch)
        --primary-law TITLE                 for an ingest: the law or treaty it ingests
        --needed-for BIH-0123               for a bylaw: the live finding that cannot be decided without it
  queue.py seed-tier2 [--parent MH-123] [--dry-run]
                                      files the initial inventory for each registered domain once
  queue.py check MH-123               may this issue run? (step 1 of the deliver skill; reads only)
  queue.py audit                      the same for every open issue (reads only)
  queue.py handoff [--finished MH-123] [--dry-run]
                                      moves the parked final audit to Todo once nothing it waits for is left; else does nothing
  queue.py park --issue MH-123 --title T --reason R [--act A]
                                      keeps a lead outside the scope in documentation/leads/out-of-scope/; files nothing

Exit status: 0 done, or an issue already covers it; 2 refused (nothing was filed).
Guides: docs/tier2.md and documentation/tier1-queue.md.

Reads LINEAR_API_KEY from the environment. Priorities follow scripts/backlog/queue_policy.py (MH-727): ingestion,
source acquisition, norm extraction and a canton's candidate search at P2 (High), everything else at P3 (Medium).
"""
import argparse
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "backlog"))
import tier1  # noqa: E402
import tier2  # noqa: E402
from queue_policy import FOLLOW_UP_DEFAULT, priority  # noqa: E402

CONTRACT = json.loads((Path(__file__).resolve().parent.parent / ".agent/runner.json").read_text(encoding="utf8"))
TEAM = CONTRACT["linear"]["teamKey"]
LABEL = CONTRACT["linear"]["queueLabel"]
READY = CONTRACT["linear"]["readyState"]
RUNNING = CONTRACT["linear"]["runningState"]
PARKED = CONTRACT["linear"]["handBackState"]
FINISHED = CONTRACT["linear"]["unblockingStates"]
PROJECT = "BiH law contradictions (Lean)"
LEADS = Path(__file__).resolve().parent.parent / "documentation/leads/out-of-scope"
REFUSED = 2


def gql(query: str, variables: dict) -> dict:
    request = urllib.request.Request("https://api.linear.app/graphql",
        data=json.dumps({"query": query, "variables": variables}).encode(),
        headers={"Authorization": os.environ["LINEAR_API_KEY"], "Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=60) as response:
        body = json.load(response)
    if body.get("errors"):
        raise SystemExit(f"Linear error: {body['errors']}")
    return body["data"]


def issues(where: dict, fields: str = "") -> list[dict]:
    """Every issue of the queue's label that matches `where`, page by page."""
    found, after = [], None
    base = {"team": {"key": {"eq": TEAM}}, "labels": {"some": {"name": {"eq": LABEL}}}}
    while True:
        page = gql("""query($filter: IssueFilter!, $after: String) {
          issues(first: 100, after: $after, filter: $filter) {
            nodes { identifier title state { name } %s } pageInfo { hasNextPage endCursor } } }""" % fields,
                   {"filter": {**base, **where}, "after": after})["issues"]
        found += page["nodes"]
        if not page["pageInfo"]["hasNextPage"]:
            return found
        after = page["pageInfo"]["endCursor"]


def unfinished(fields: str = "") -> list[dict]:
    """Open and deferred issues: everything not completed or canceled, the Backlog too."""
    return issues({"state": {"type": {"nin": ["completed", "canceled", "duplicate"]}}}, fields)


def is_open(issue: dict) -> bool:
    return issue["state"]["name"] in (READY, RUNNING)


def guarded() -> list[tuple[str, dict]]:
    """Title and reference of every issue filed through the guard, in any state."""
    found = issues({"description": {"contains": tier1.MARKER}}, "description")
    return [(i["title"], ref) for i in found if (ref := tier1.parse(i["description"]))]


def ids() -> dict:
    data = gql("""query($team: String!, $label: String!, $project: String!) {
      teams(filter: { key: { eq: $team } }) { nodes { id states { nodes { id name } } } }
      issueLabels(filter: { name: { eq: $label } }) { nodes { id } }
      projects(filter: { name: { eq: $project } }) { nodes { id } } }""", {"team": TEAM, "label": LABEL, "project": PROJECT})
    team = data["teams"]["nodes"][0]
    return {"team": team["id"], "state": next(s["id"] for s in team["states"]["nodes"] if s["name"] == READY),
            "label": data["issueLabels"]["nodes"][0]["id"],
            "project": data["projects"]["nodes"][0]["id"] if data["projects"]["nodes"] else None}


def normal(title: str) -> str:
    return " ".join(title.split()).casefold()


def covering(title: str, known: list[dict]) -> dict | None:
    """The unfinished issue that already has this title or, for a cross-check, one of its findings."""
    mine = set(tier1.finding_ids(title)) if "cross_check" in tier1.kinds(title) else set()
    for issue in known:
        if normal(issue["title"]) == normal(title):
            return issue
        if mine and "cross_check" in tier1.kinds(issue["title"]) and mine & set(tier1.finding_ids(issue["title"])):
            return issue
    return None


def refuse(problems: list[str]) -> int:
    print("Not added:", *problems, sep="\n- ")
    print("See docs/tier2.md and documentation/tier1-queue.md for queue references and `queue.py park`.")
    return REFUSED


def add_issue(args) -> int:
    title = " ".join(args.title.split())
    body = Path(args.body_file).read_text(encoding="utf8")
    guard = tier1.Guard()
    if tier1.MARKER in body or tier2.MARKER in body:
        return refuse(["give the reference as options; the script writes the block"])
    if args.tier2_domain:
        if any((args.core_act, args.core_gap, args.core_finding, args.dependency)):
            return refuse(["use either a Tier 1 or a Tier 2 reference"])
        ref = {"domain": args.tier2_domain, "acts": args.tier2_act}
        problems = tier2.problems(guard, title, **ref) or tier2.limits(
            guard, title, **ref, needed_for=args.needed_for, primary_law=args.primary_law, filing=True)
        reference = tier2.block(**ref, needed_for=args.needed_for)
        if args.primary_law:
            body = f"{body.rstrip()}\n\nPrimary law: {args.primary_law}\n"
    elif args.tier2_act or args.primary_law or args.needed_for:
        return refuse(["--tier2-act, --primary-law and --needed-for require --tier2-domain"])
    else:
        try:
            dependencies = [json.loads(Path(f).read_text(encoding="utf8")) for f in args.dependency]
        except (OSError, ValueError) as e:
            return refuse([f"dependency file: {e}"])
        ref = {"acts": args.core_act, "gaps": args.core_gap, "dependencies": dependencies,
               "findings": list(dict.fromkeys(tier1.finding_ids(title) + args.core_finding))}
        problems = guard.problems(title, ref)
        reference = tier1.block(ref)
    if not problems and "cross_check" in tier1.kinds(title):
        expected = tier1.cross_check_issue.body(tier1.finding_ids(title), guard.findings)
        if body.strip() != expected.strip():
            problems.append("the body of a cross-check is exactly what scripts/cross_check_issue.py prints (blind review)")
    if problems:
        return refuse(problems)
    known = unfinished("description" if args.tier2_domain else "")
    if args.tier2_domain:
        # A backlog item parked under the old scope will never run for this programme.
        known = [issue for issue in known if is_open(issue) or tier2.parse(issue["description"])]
        if tier1.CROSS_CHECK_TITLE.fullmatch(title):
            named = tier1.finding_ids(title)
            remaining = [i for i in named if not covering(f"Cross-check: {i}", known)]
            if 0 < len(remaining) < len(named):
                return refuse(["other issues already cover part of this batch; file a blind batch for "
                               + ", ".join(remaining)])
    if issue := covering(title, known):
        print(f"Not added: {issue['identifier']} ({issue['state']['name']}) already covers it.")
        return 0
    if not args.tier2_domain:
        limit, count = guard.registry["limits"]["max_open"], sum(map(is_open, known))
        if count >= limit:
            problems.append(f"{count} queue issues are already open (Tier 1 filing limit {limit})")
        problems += guard.over_limit(title, ref, guarded())
        if problems:
            return refuse(problems)
    level = tier2.priority(guard, title) if args.tier2_domain else priority(title, FOLLOW_UP_DEFAULT)
    if args.dry_run:
        print(f"Would add at priority {level}: {title}")
        return 0
    # Looked up before anything is created, so a wrong --blocked-by leaves no unblocked issue behind.
    blocker = None
    if args.blocked_by:
        blocker = gql("query($id: String!) { issue(id: $id) { id } }", {"id": args.blocked_by})["issue"]["id"]
    create_issue(ids(), title, body.rstrip() + reference, blocker=blocker, level=level)
    return 0


def create_issue(i: dict, title: str, description: str, blocker: str | None = None, parent: str | None = None,
                 level: int | None = None) -> None:
    payload = {"teamId": i["team"], "stateId": i["state"], "labelIds": [i["label"]], "title": title,
               "description": description, "priority": level or priority(title, FOLLOW_UP_DEFAULT)}
    if i["project"]:
        payload["projectId"] = i["project"]
    if parent:
        payload["parentId"] = parent
    created = gql("""mutation($input: IssueCreateInput!) { issueCreate(input: $input) { issue { id identifier url } } }""",
                  {"input": payload})["issueCreate"]["issue"]
    if blocker:
        gql("""mutation($input: IssueRelationCreateInput!) { issueRelationCreate(input: $input) { success } }""",
            {"input": {"issueId": blocker, "relatedIssueId": created["id"], "type": "blocks"}})
    print(f"Added {created['identifier']} at priority {payload['priority']} {created['url']}")


def seed_tier2(parent_identifier: str | None, dry_run: bool) -> int:
    """Create the starting inventories once, including across retries after a partial launch."""
    if tier2.PAUSED and not dry_run:
        return refuse(["the remaining domains are paused (docs/tier2.md, \"Current limits\")"])
    existing = issues({"description": {"contains": tier2.MARKER}}, "description")
    filed = {(normal(issue["title"]), ref["domain"]) for issue in existing
             if (ref := tier2.parse(issue["description"]))}
    pending = [(domain, title, body) for domain, title, body in tier2.inventories()
               if (normal(title), domain) not in filed]
    if not pending or dry_run:
        for _, title, _ in pending:
            print(f"Would add: {title}")
        print(f"{len(pending)} Tier 2 inventories to file")
        return 0
    parent = None
    if parent_identifier:
        parent = gql("query($id: String!) { issue(id: $id) { id } }", {"id": parent_identifier})["issue"]["id"]
    i = ids()
    for domain, title, body in pending:
        create_issue(i, title, body + tier2.block(domain, []), parent=parent)
    print(f"Filed {len(pending)} Tier 2 inventories")
    return 0


def final_audit(guard: tier1.Guard) -> str:
    return f"{TEAM}-{guard.registry['final_audit']}"


def linked(identifier: str, field: str, end: str) -> dict[str, str]:
    """Identifier and state of every issue at the `end` of a "blocks" relation of `identifier`, page by page."""
    found, after = {}, None
    while True:
        page = gql("""query($id: String!, $after: String) { issue(id: $id) { %s(first: 100, after: $after) {
          nodes { type %s { identifier state { name } } } pageInfo { hasNextPage endCursor } } } }""" % (field, end),
                   {"id": identifier, "after": after})["issue"][field]
        found |= {n[end]["identifier"]: n[end]["state"]["name"] for n in page["nodes"] if n["type"] == "blocks"}
        if not page["pageInfo"]["hasNextPage"]:
            return found
        after = page["pageInfo"]["endCursor"]


def blocks(identifier: str) -> dict[str, str]:
    return linked(identifier, "relations", "relatedIssue")


def blocked_by(identifier: str) -> dict[str, str]:
    return linked(identifier, "inverseRelations", "issue")


def audit_waits_for(audit_id: str, known: list[dict]) -> list[str]:
    """The open issues the final audit waits for: all others, except those that wait for the audit itself (MH-2708).

    Only a direct relation exempts an issue, and not one that blocks the audit too. Being exempt here admits nothing:
    such an issue still needs its own authorization.
    """
    others = [i["identifier"] for i in known if is_open(i) and i["identifier"] != audit_id]
    if not others:
        return []
    behind = set(blocks(audit_id))
    if behind & set(others):
        behind -= set(blocked_by(audit_id))
    return [i for i in others if i not in behind]


def some(identifiers: list[str]) -> str:
    return ", ".join(identifiers[:10]) + (", …" if len(identifiers) > 10 else "")


def admission(issue: dict, guard: tier1.Guard, known: list[dict]) -> list[str]:
    """Why an existing issue may not run; empty when it may. `known` holds at least every open issue."""
    number = int(issue["identifier"].split("-")[1])
    if number == guard.registry["final_audit"]:
        waits = audit_waits_for(issue["identifier"], known)
        return [f"the final audit waits for the queue to drain ({len(waits)} other open issues: {some(waits)})"] if waits else []
    if number in guard.registry["owner_issues"] or number in guard.registry["migration_issues"]:
        return []
    body = issue["description"] or ""
    if tier2.MARKER in body:
        tier2_ref = tier2.parse(body)
        if tier2_ref is None or tier1.MARKER in body:
            return ["no valid Tier 2 reference in its body"]
        needed_for = tier2_ref.pop("needed_for", [])
        return (tier2.problems(guard, issue["title"], **tier2_ref)
                or tier2.limits(guard, issue["title"], **tier2_ref, needed_for=needed_for))
    ref = tier1.parse(body)
    return ["no valid core reference in its body"] if ref is None else guard.problems(issue["title"], ref)


def check_issue(identifier: str) -> int:
    issue = gql("query($id: String!) { issue(id: $id) { identifier title description state { name } } }",
                {"id": identifier})["issue"]
    problems = admission(issue, tier1.Guard(), unfinished())
    if problems:
        print(f"{identifier} may not run:", *problems, sep="\n- ")
        return REFUSED
    print(f"{identifier} is in scope")
    return 0


def audit() -> int:
    guard = tier1.Guard()
    current = issues({"state": {"name": {"in": [READY, RUNNING]}}}, "description")
    bad = 0
    for issue in current:
        if problems := admission(issue, guard, current):
            bad += 1
            print(f"{issue['identifier']}\t{issue['state']['name']}\t{issue['title']}\n  - " + "\n  - ".join(problems))
    print(f"{len(current)} open, {bad} may not run (Tier 1 filing limit {guard.registry['limits']['max_open']})")
    return REFUSED if bad else 0


def handoff(finished: str | None, dry_run: bool) -> int:
    """Move the parked final audit to Todo when nothing it waits for is left (MH-2708). Files nothing; safe to repeat.

    `finished` is the issue of the calling session: its work is merged, but the runner closes it only after the session.
    It is made a blocker of the audit, so that the runner starts the audit only then.
    """
    guard = tier1.Guard()
    if problems := guard.registry_problems():
        print("No handoff:", *problems, sep="\n- ")
        return REFUSED
    audit_id = final_audit(guard)
    if finished == audit_id:
        print(f"{audit_id} is the final audit: nothing follows it")
        return 0
    query = "query($id: String!) { issue(id: $id) { id identifier state { name } } }"
    issue = gql(query, {"id": audit_id})["issue"]
    if issue["state"]["name"] != PARKED:
        print(f"{audit_id} is in {issue['state']['name']}: nothing to hand off")
        return 0
    own = gql(query, {"id": finished})["issue"] if finished else None
    running = own is not None and own["state"]["name"] == RUNNING
    blockers = blocked_by(audit_id)
    # An unfinished blocker outside the open queue (handed back to the Backlog) holds the audit too, as in the runner.
    waits = dict.fromkeys(audit_waits_for(audit_id, unfinished()) + [i for i, s in blockers.items() if s not in FINISHED])
    if running:
        waits.pop(own["identifier"], None)
    if waits:
        parked = [i for i in waits if blockers.get(i, READY) not in (READY, RUNNING)]
        print(f"{audit_id} stays in {PARKED}: it waits for {len(waits)} issues ({some(list(waits))})")
        if parked:
            print(f"Of these, no longer in the queue and for the owner to settle: {some(parked)}")
        return 0
    if dry_run:
        print(f"Would move {audit_id} to {READY}" + (f", blocked by {finished} until it is closed" if running else ""))
        return 0
    if running and own["identifier"] not in blockers:
        gql("""mutation($input: IssueRelationCreateInput!) { issueRelationCreate(input: $input) { success } }""",
            {"input": {"issueId": own["id"], "relatedIssueId": issue["id"], "type": "blocks"}})
    gql("""mutation($id: String!, $input: IssueUpdateInput!) { issueUpdate(id: $id, input: $input) { success } }""",
        {"id": issue["id"], "input": {"stateId": ids()["state"]}})
    print(f"Moved {audit_id} to {READY}")
    return 0


def park(args) -> int:
    if not re.fullmatch(r"MH-\d+", args.issue):
        print("--issue is the issue that found the lead (MH-123)")
        return REFUSED
    LEADS.mkdir(parents=True, exist_ok=True)
    for file in LEADS.glob("*.jsonl"):
        for line in file.read_text(encoding="utf8").splitlines():
            if line.strip() and normal(json.loads(line)["title"]) == normal(args.title):
                print(f"Already parked in {file.name}")
                return 0
    lead = {"title": " ".join(args.title.split()), "reason": args.reason, "acts": args.act}
    file = LEADS / f"{args.issue.lower()}.jsonl"     # one file per issue: parallel PRs never meet in it
    with open(file, "a", encoding="utf8") as out:
        out.write(json.dumps(lead, ensure_ascii=False) + "\n")
    print(f"Parked in documentation/leads/out-of-scope/{file.name}; commit it with your work")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    sub.add_parser("audit")
    sub.add_parser("check").add_argument("issue")
    hand = sub.add_parser("handoff")
    hand.add_argument("--finished", metavar="MH-123")
    hand.add_argument("--dry-run", action="store_true")
    seed = sub.add_parser("seed-tier2")
    seed.add_argument("--parent", metavar="MH-123")
    seed.add_argument("--dry-run", action="store_true")
    add = sub.add_parser("add")
    add.add_argument("--title", required=True)
    add.add_argument("--body-file", required=True)
    add.add_argument("--blocked-by")
    add.add_argument("--dry-run", action="store_true")
    add.add_argument("--tier2-domain")
    add.add_argument("--primary-law")
    for option in ("--core-act", "--core-gap", "--core-finding", "--dependency", "--tier2-act", "--needed-for"):
        add.add_argument(option, action="append", default=[])
    lead = sub.add_parser("park")
    for option in ("--issue", "--title", "--reason"):
        lead.add_argument(option, required=True)
    lead.add_argument("--act", action="append", default=[])
    args = parser.parse_args()
    if args.command == "add":
        return add_issue(args)
    if args.command == "seed-tier2":
        return seed_tier2(args.parent, args.dry_run)
    if args.command == "check":
        return check_issue(args.issue)
    if args.command == "audit":
        return audit()
    if args.command == "handoff":
        return handoff(args.finished, args.dry_run)
    if args.command == "park":
        return park(args)
    current = issues({"state": {"name": {"in": [READY, RUNNING]}}})
    for issue in current:
        print(f"{issue['identifier']}\t{issue['state']['name']}\t{issue['title']}")
    print(f"{len(current)} open")
    return 0


if __name__ == "__main__":
    sys.exit(main())
