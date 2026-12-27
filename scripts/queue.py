#!/usr/bin/env python3
"""The project's bounded Linear queue: Tier 1 only, until v1.0 (MH-2298; docs/roadmap.md "The bounded queue").

  queue.py list                       open queue issues (Todo / In Progress) with the label
  queue.py add --title T --body-file F [--blocked-by MH-12] REFERENCE [--dry-run]
                                      files one issue in Todo, if its core reference holds (--dry-run: only says so)
      REFERENCE, one or more of:
        --core-act fbih/zakon-o-radu        an approved core act (scripts/backlog/tier1.json)
        --core-gap civil-procedure          an approved core gap; only for an ingest
        --core-finding BIH-0123             a live finding that cites a core act (those in the title count already)
        --dependency FILE.json              an act outside the core that a core provision cannot be decided without
  queue.py check MH-123               may this issue run? (step 1 of the deliver skill; reads only)
  queue.py audit                      the same for every open issue (reads only)
  queue.py park --issue MH-123 --title T --reason R [--act A]
                                      keeps a lead outside the scope in documentation/leads/out-of-scope/; files nothing

Exit status: 0 done, or an issue already covers it; 2 refused (nothing was filed). An empty queue is the intended end:
nothing here refills it. Guide: documentation/tier1-queue.md.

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
from queue_policy import FOLLOW_UP_DEFAULT, priority  # noqa: E402

CONTRACT = json.loads((Path(__file__).resolve().parent.parent / ".agent/runner.json").read_text(encoding="utf8"))
TEAM = CONTRACT["linear"]["teamKey"]
LABEL = CONTRACT["linear"]["queueLabel"]
# Team MH, BiH Law tier / Tier 1. Use the stable UUID, not the ambiguous leaf name.
TIER1_LABEL_ID = "02493dd9-057f-4c89-96bb-c487200eca5f"
READY = CONTRACT["linear"]["readyState"]
RUNNING = CONTRACT["linear"]["runningState"]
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


def unfinished() -> list[dict]:
    """Open and deferred issues: everything not completed or canceled, the Backlog too."""
    return issues({"state": {"type": {"nin": ["completed", "canceled", "duplicate"]}}})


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
    print("Outside Tier 1? Keep the lead with `queue.py park`; file nothing (documentation/tier1-queue.md).")
    return REFUSED


def add_issue(args) -> int:
    title = " ".join(args.title.split())
    body = Path(args.body_file).read_text(encoding="utf8")
    guard = tier1.Guard()
    try:
        dependencies = [json.loads(Path(f).read_text(encoding="utf8")) for f in args.dependency]
    except (OSError, ValueError) as e:
        return refuse([f"dependency file: {e}"])
    ref = {"acts": args.core_act, "gaps": args.core_gap, "dependencies": dependencies,
           "findings": list(dict.fromkeys(tier1.finding_ids(title) + args.core_finding))}
    problems = guard.problems(title, ref)
    if tier1.MARKER in body:
        problems.append("the body already holds a core reference: give it as options, the script writes the block")
    if not problems and "cross_check" in tier1.kinds(title):
        expected = tier1.cross_check_issue.body(ref["findings"], guard.findings)
        if body.strip() != expected.strip():
            problems.append("the body of a cross-check is exactly what scripts/cross_check_issue.py prints (blind review)")
    if problems:
        return refuse(problems)
    known = unfinished()
    if issue := covering(title, known):
        print(f"Not added: {issue['identifier']} ({issue['state']['name']}) already covers it.")
        return 0
    limit, count = guard.registry["limits"]["max_open"], sum(map(is_open, known))
    if count >= limit:
        problems.append(f"{count} queue issues are already open (max {limit})")
    problems += guard.over_limit(title, ref, guarded())
    if problems:
        return refuse(problems)
    if args.dry_run:
        print(f"Would add at priority {priority(title, FOLLOW_UP_DEFAULT)}: {title}")
        return 0
    # Looked up before anything is created, so a wrong --blocked-by leaves no unblocked issue behind.
    blocker = None
    if args.blocked_by:
        blocker = gql("query($id: String!) { issue(id: $id) { id } }", {"id": args.blocked_by})["issue"]["id"]
    i = ids()
    # The queue policy (MH-727): breadth work at P2, other follow-ups (the next certify batch, a cross-check) at P3.
    payload = {"teamId": i["team"], "stateId": i["state"], "labelIds": [i["label"], TIER1_LABEL_ID], "title": title,
               "description": body.rstrip() + tier1.block(ref), "priority": priority(title, FOLLOW_UP_DEFAULT)}
    if i["project"]:
        payload["projectId"] = i["project"]
    created = gql("""mutation($input: IssueCreateInput!) { issueCreate(input: $input) { issue { id identifier url } } }""",
                  {"input": payload})["issueCreate"]["issue"]
    if blocker:
        gql("""mutation($input: IssueRelationCreateInput!) { issueRelationCreate(input: $input) { success } }""",
            {"input": {"issueId": blocker, "relatedIssueId": created["id"], "type": "blocks"}})
    print(f"Added {created['identifier']} at priority {payload['priority']} {created['url']}")
    return 0


def admission(issue: dict, guard: tier1.Guard, others_open: int) -> list[str]:
    """Why an existing issue may not run; empty when it may."""
    if TIER1_LABEL_ID not in {label["id"] for label in issue.get("labels", {}).get("nodes", [])}:
        return ["missing the BiH Law tier / Tier 1 label"]
    number = int(issue["identifier"].split("-")[1])
    if number == guard.registry["final_audit"]:
        return [f"the final audit waits for the queue to drain ({others_open} other open issues)"] if others_open else []
    if number in guard.registry["owner_issues"] or number in guard.registry["migration_issues"]:
        return []
    ref = tier1.parse(issue["description"])
    return ["no valid core reference in its body"] if ref is None else guard.problems(issue["title"], ref)


def check_issue(identifier: str) -> int:
    issue = gql("query($id: String!) { issue(id: $id) { identifier title description state { name } labels { nodes { id } } } }",
                {"id": identifier})["issue"]
    others = [i for i in unfinished() if is_open(i) and i["identifier"] != issue["identifier"]]
    problems = admission(issue, tier1.Guard(), len(others))
    if problems:
        print(f"{identifier} may not run:", *problems, sep="\n- ")
        return REFUSED
    print(f"{identifier} is in scope")
    return 0


def audit() -> int:
    guard = tier1.Guard()
    current = issues({"state": {"name": {"in": [READY, RUNNING]}}}, "description labels { nodes { id } }")
    bad = 0
    for issue in current:
        if problems := admission(issue, guard, len(current) - 1):
            bad += 1
            print(f"{issue['identifier']}\t{issue['state']['name']}\t{issue['title']}\n  - " + "\n  - ".join(problems))
    print(f"{len(current)} open, {bad} may not run (max open {guard.registry['limits']['max_open']})")
    return REFUSED if bad else 0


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
    add = sub.add_parser("add")
    add.add_argument("--title", required=True)
    add.add_argument("--body-file", required=True)
    add.add_argument("--blocked-by")
    add.add_argument("--dry-run", action="store_true")
    for option in ("--core-act", "--core-gap", "--core-finding", "--dependency"):
        add.add_argument(option, action="append", default=[])
    lead = sub.add_parser("park")
    for option in ("--issue", "--title", "--reason"):
        lead.add_argument(option, required=True)
    lead.add_argument("--act", action="append", default=[])
    args = parser.parse_args()
    if args.command == "add":
        return add_issue(args)
    if args.command == "check":
        return check_issue(args.issue)
    if args.command == "audit":
        return audit()
    if args.command == "park":
        return park(args)
    current = issues({"state": {"name": {"in": [READY, RUNNING]}}})
    for issue in current:
        print(f"{issue['identifier']}\t{issue['state']['name']}\t{issue['title']}")
    print(f"{len(current)} open (max {tier1.Guard().registry['limits']['max_open']}); an empty queue is the intended end")
    return 0


if __name__ == "__main__":
    sys.exit(main())
