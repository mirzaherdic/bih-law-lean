#!/usr/bin/env python3
"""Keeps this project's Linear queue alive (docs/roadmap.md "Keeping the queue alive").

  queue.py list                       open queue issues (Todo / In Progress) with the label
  queue.py add --title T --body-file F [--blocked-by MH-12]
                                      files one issue in Todo with the label, in the project

Reads LINEAR_API_KEY from the environment. The priority follows the queue policy (MH-727,
scripts/backlog/queue_policy.py): ingestion, source acquisition and norm extraction (also their follow-up
splits and missing framework acts) and a canton's candidate search are filed at P2 (High); everything else,
certify batches and cross-checks included, at P3 (Medium), so it still runs before the P4 planned backlog.
"""
import argparse
import json
import os
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "backlog"))
from queue_policy import FOLLOW_UP_DEFAULT, priority  # noqa: E402

CONTRACT = json.loads((Path(__file__).resolve().parent.parent / ".agent/runner.json").read_text(encoding="utf8"))
TEAM = CONTRACT["linear"]["teamKey"]
LABEL = CONTRACT["linear"]["queueLabel"]
READY = CONTRACT["linear"]["readyState"]
RUNNING = CONTRACT["linear"]["runningState"]
PROJECT = "BiH law contradictions (Lean)"
# The planned backlog (scripts/plan_backlog.py) keeps a few hundred issues open; this only stops a runaway.
MAX_OPEN = 400


def gql(query: str, variables: dict) -> dict:
    request = urllib.request.Request("https://api.linear.app/graphql",
        data=json.dumps({"query": query, "variables": variables}).encode(),
        headers={"Authorization": os.environ["LINEAR_API_KEY"], "Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=60) as response:
        body = json.load(response)
    if body.get("errors"):
        raise SystemExit(f"Linear error: {body['errors']}")
    return body["data"]


def open_issues() -> list[dict]:
    data = gql("""query($team: String!, $label: String!, $states: [String!]) {
      issues(first: 250, filter: { team: { key: { eq: $team } }, labels: { name: { eq: $label } },
                                   state: { name: { in: $states } } }) {
        nodes { identifier title state { name } } } }""", {"team": TEAM, "label": LABEL, "states": [READY, RUNNING]})
    return data["issues"]["nodes"]


def ids() -> dict:
    data = gql("""query($team: String!, $label: String!, $project: String!) {
      teams(filter: { key: { eq: $team } }) { nodes { id states { nodes { id name } } } }
      issueLabels(filter: { name: { eq: $label } }) { nodes { id } }
      projects(filter: { name: { eq: $project } }) { nodes { id } } }""", {"team": TEAM, "label": LABEL, "project": PROJECT})
    team = data["teams"]["nodes"][0]
    return {"team": team["id"], "state": next(s["id"] for s in team["states"]["nodes"] if s["name"] == READY),
            "label": data["issueLabels"]["nodes"][0]["id"],
            "project": data["projects"]["nodes"][0]["id"] if data["projects"]["nodes"] else None}


def main() -> int:
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    add = sub.add_parser("add")
    add.add_argument("--title", required=True)
    add.add_argument("--body-file", required=True)
    add.add_argument("--blocked-by")
    args = parser.parse_args()
    current = open_issues()
    if args.command == "list":
        for issue in current:
            print(f"{issue['identifier']}\t{issue['state']['name']}\t{issue['title']}")
        print(f"{len(current)} open (max {MAX_OPEN})")
        return 0
    if len(current) >= MAX_OPEN:
        print(f"Not added: {len(current)} queue issues are already open (max {MAX_OPEN}).")
        return 0
    if any(issue["title"].strip().lower() == args.title.strip().lower() for issue in current):
        print("Not added: an open issue has the same title.")
        return 0
    i = ids()
    # The queue policy (MH-727): breadth work at P2, other follow-ups (the next certify batch, a
    # cross-check) at P3; both run before the planned backlog, which is filed at P4.
    payload = {"teamId": i["team"], "stateId": i["state"], "labelIds": [i["label"]], "title": args.title,
               "description": Path(args.body_file).read_text(encoding="utf8"),
               "priority": priority(args.title, FOLLOW_UP_DEFAULT)}
    if i["project"]:
        payload["projectId"] = i["project"]
    created = gql("""mutation($input: IssueCreateInput!) { issueCreate(input: $input) { issue { id identifier url } } }""",
                  {"input": payload})["issueCreate"]["issue"]
    if args.blocked_by:
        blocker = gql("query($id: String!) { issue(id: $id) { id } }", {"id": args.blocked_by})["issue"]["id"]
        gql("""mutation($input: IssueRelationCreateInput!) { issueRelationCreate(input: $input) { success } }""",
            {"input": {"issueId": blocker, "relatedIssueId": created["id"], "type": "blocks"}})
    print(f"Added {created['identifier']} at priority {payload['priority']} {created['url']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
