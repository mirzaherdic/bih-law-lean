#!/usr/bin/env python3
"""Which Claude model works on what (MH-2329; documentation/routing/README.md). Standard library only: the runner host
keeps a copy of this file and of policy.json next to its `subscription-claude` wrapper.

  route.py launch -- COMMAND… -p PROMPT … --model M …
                             chooses the model of a delivery session, records it, and becomes COMMAND
  route.py task TYPE [--failed N] [--reason R] [--maintenance]
                             prints the model alias for a helper of a session (TYPE: a helper task of policy.json)
  route.py title "TITLE"     prints how an issue would be routed (records nothing)

Everything runs on Opus unless the switch file `routing.json` says {"mode": "pilot"}; without the file, with another
mode or with a file that cannot be read, the mode is `opus-only`. That is also the rollback. The switch file may list
{"unavailable": ["sonnet"]}. Both it and the record `routing.jsonl` are in $BIH_BURST_ROOT, else next to this file.

A model that is missing is replaced only by a stronger one. When Opus is missing, the session is deferred.
"""
import argparse
import json
import os
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
STATE = Path(os.environ.get("BIH_BURST_ROOT") or HERE)
DEFER_MINUTES = 60
EXIT_DEFERRED = 75

# Repository work. Any match keeps the issue on Opus, whatever else its title says. A legal title caught by
# mistake only costs an Opus session.
MAINTENANCE = re.compile(
    r"\b(maint\w*|tool(s|ing|chain)?|dependenc\w+|queues?|scripts?|config\w*|refactor\w*|runners?|deploy\w*|workflows?|"
    r"pipelines?|telemetry|models?|routing|repositor\w+|github|merge\w*|tests?|check(s|er)?|lint\w*|website|generat\w+|"
    r"index\w*|schema|parsers?|builds?|lean|lake|python|readme|documentation|skills?|agents?|pilot|bootstrap|fix\w*|"
    r"performance|benchmark\w*|migrat\w+|clean\w*|upgrad\w+|updat\w+|backlog)\b|(?-i:\bCI\b)|\w\.(py|json|md|yml|lean)\b|"
    r"\b(scripts|docs|corpus|findings)/", re.I)
KINDS = {
    "certification": r"\bcross[- ]?check|\b(certif\w+|prov(e|es|ed|ing)|proofs?|formali[sz]\w+|review\w*)\b",
    "discovery": r"\bcandidates?\b|\bsearch\w*|\bscreen\w*|\bcontradiction\w*|\bdiscover\w*|\bsweep\b",
    "norm_extraction": r"^(re-?)?extract norms\b",
    # Fetching a text and applying its amendments: both retrieval and legal reading, so never cheap on its own.
    "ingest": r"\b(re-?)?ingest\w*|\bsources?\b|\b(fetch|acquire|download|recover)\b",
}
CROSS_CHECK = re.compile(r"cross-check: BIH-", re.I)

START = re.compile(r'(?:Deliver|Continue delivering) Linear issue ([A-Z]+-\d+) \("(.*?)"\) unattended', re.S)
RESUME = re.compile(r"^The session was interrupted: (.*?)\. Continue delivering ([A-Z]+-\d+) from where you stopped", re.S)
STOPPED = re.compile(r"An earlier session stopped: (.*?)\. Follow the ", re.S)
# Stops that say nothing about the model's work: the same model goes on.
NEUTRAL = re.compile(r"hit its usage limit|stopped responding|could not sign in|sent its final report while", re.I)
MISSING = re.compile(r"issue with the selected model|\bmodel\b[^.]{0,80}\b(not exist|not found|not available|unavailable)", re.I)


def policy():
    return json.loads((HERE / "policy.json").read_text(encoding="utf8"))


def switch():
    """(mode, missing models). Anything but a readable {"mode": "pilot"} means Opus only."""
    try:
        data = json.loads((STATE / "routing.json").read_text(encoding="utf8"))
        missing = data.get("unavailable", [])
        if not isinstance(missing, list):
            raise ValueError("unavailable")
        return ("pilot" if data.get("mode") == "pilot" else "opus-only"), {str(m) for m in missing}
    except (OSError, ValueError, AttributeError):
        return "opus-only", set()


def history(issue):
    rows = []
    try:
        with (STATE / "routing.jsonl").open(encoding="utf8") as f:
            for line in f:
                try:
                    row = json.loads(line)
                except ValueError:
                    continue
                if row.get("event") == "launch" and row.get("issue") == issue:
                    rows.append(row)
    except OSError:
        pass
    return rows


def record(row):
    try:
        with (STATE / "routing.jsonl").open("a", encoding="utf8") as f:
            f.write(json.dumps({"at": round(time.time(), 1), **row}, ensure_ascii=False) + "\n")
    except OSError as error:
        print(f"model routing: decision not recorded ({error})", file=sys.stderr)


def classify(title):
    """The task type of an issue by its title; Opus types when in doubt."""
    title = (title or "").strip()
    if not CROSS_CHECK.match(title) and MAINTENANCE.search(title):
        return "maintenance"
    kinds = [kind for kind, pattern in KINDS.items() if re.search(pattern, title, re.I)]
    if len(kinds) > 1 or kinds == ["ingest"] or (kinds == ["norm_extraction"] and re.search(r"\band extract|;.*\bextract", title, re.I)):
        return "mixed"
    return kinds[0] if kinds else "unrecognized"


def choose(task, failed, mode, missing, rules):
    """(model alias or None to defer, escalation reason or None). `failed`: tries that did not succeed."""
    rule = rules["tasks"][task]
    ladder = [rule["first"]] * rule.get("tries", 1) + rule["escalate"]
    if mode != "pilot":
        return (None if "opus" in missing else "opus"), None
    index = min(failed, len(ladder) - 1)
    why = f"{failed} failed" if ladder[index] != ladder[0] else None
    # A second opinion is worth nothing from the model it checks: skip it (None) rather than use Opus.
    if task == "second_opinion":
        return (None if ladder[index] in missing else ladder[index]), None
    order = ["haiku", "sonnet", "opus"]
    for model in order[order.index(ladder[index]):]:
        if model not in missing:
            return model, why if model == ladder[index] else f"{ladder[index]} unavailable"
    return None, "opus unavailable"


def read_prompt(prompt):
    """(issue, title or None, why the earlier session stopped or None) of a runner prompt."""
    if m := RESUME.search(prompt):
        return m[2], None, m[1]
    if m := START.search(prompt):
        stopped = STOPPED.search(prompt)
        return m[1], m[2], stopped[1] if stopped else ("" if prompt.startswith("Continue") else None)
    return None, None, None


def decide(prompt):
    rules, (mode, missing) = policy(), switch()
    issue, title, stopped = read_prompt(prompt)
    past = history(issue) if issue else []
    last = next((row for row in reversed(past) if row.get("model")), {})    # deferred launches ran on no model
    task = classify(title) if title else last.get("task", "unrecognized")
    if task not in rules["tasks"] or rules["tasks"][task]["scope"] != "session":
        task = "unrecognized"
    failed, reason = 0, None
    if stopped is not None and not NEUTRAL.search(stopped):
        failed = 1
        reason = "the earlier session failed"
        if MISSING.search(stopped) and last.get("model"):
            missing, reason = missing | {last["model"]}, f"{last['model']} was reported missing"
    if last.get("model") == "opus" or (stopped is not None and not last):
        # Once on Opus, an issue stays there; so does work begun before routing was recorded.
        failed, reason = max(failed, 1), reason or "already on Opus"
    model, why = choose(task, failed, mode, missing, rules)
    first = rules["tasks"][task]["first"]
    escalated = why and (reason if failed and "unavailable" not in why else why)
    return {"event": "launch", "issue": issue, "task": task, "mode": mode, "attempt": len(past) + 1,
            "first_choice": first, "model": model, "model_id": rules["models"].get(model),
            "previous_model": last.get("model"), "escalation": escalated or None,
            "stopped": (stopped or "")[:300] or None}


def option(args, name):
    return args[args.index(name) + 1] if name in args[:-1] else None


def with_model(args, model_id):
    """`args` with exactly one --model and no --fallback-model (it could lower the model unseen)."""
    out, skip = [], False
    for index, arg in enumerate(args):
        if skip:
            skip = False
        elif arg in ("--model", "--fallback-model") and args[index - 1] != "-p":
            skip = True
        elif not arg.startswith(("--model=", "--fallback-model=")) or args[index - 1] == "-p":
            out.append(arg)
    return [*out, "--model", model_id]


def launch(command):
    prompt = option(command, "-p")
    if prompt is None:
        os.execvp(command[0], command)
    try:
        row = decide(prompt)
    except Exception as error:      # a broken policy file must not stop deliveries: the runner's own model (Opus) stays
        print(f"model routing failed, the runner's model stays: {error!r}", file=sys.stderr, flush=True)
        os.execvp(command[0], command)
    record({**row, "session": option(command, "--resume") or option(command, "--session-id")})
    if row["model"] is None:
        # The runner reads this event as a provider at its limit: it cools down and resumes the same issue later.
        until = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() + 60 * DEFER_MINUTES))
        print(json.dumps({"type": "result", "subtype": "error_during_execution", "is_error": True,
                          "result": f"Claude Opus is unavailable; {row['task']} work waits and is never moved to a smaller "
                                    f"model. Handled like a usage limit: resets {until}"}), flush=True)
        return EXIT_DEFERRED
    print(f"model routing: {row['issue']} {row['task']} -> {row['model_id']} ({row['mode']}"
          + (f"; {row['escalation']}" if row["escalation"] else "") + ")", file=sys.stderr, flush=True)
    command = with_model(command, row["model_id"])
    os.execvp(command[0], command)


def helper(args):
    rules, (mode, missing) = policy(), switch()
    if rules["tasks"].get(args.type, {}).get("scope") != "helper":
        names = ", ".join(t for t, r in rules["tasks"].items() if r["scope"] == "helper")
        print(f"no helper task {args.type!r} (one of: {names}); use opus", file=sys.stderr)
        return 2
    task = "maintenance" if args.maintenance else args.type
    model, why = choose(task, args.failed, mode, missing, rules)
    record({"event": "task", "worktree": Path.cwd().name, "task": task, "mode": mode, "failed": args.failed, "model": model,
            "escalation": why and (args.reason or why)})
    if model is None:
        print("deferred: the model for this task is unavailable", file=sys.stderr)
        return EXIT_DEFERRED
    print(model)
    return 0


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if argv[:2] == ["launch", "--"] and len(argv) > 2:
        return launch(argv[2:])
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    p = commands.add_parser("task")
    p.add_argument("type")
    p.add_argument("--failed", type=int, default=0, help="how many tries have failed so far")
    p.add_argument("--reason", help="why it escalates, for the record")
    p.add_argument("--maintenance", action="store_true", help="the work touches scripts, CI, configuration or shared tooling")
    p = commands.add_parser("title")
    p.add_argument("title")
    args = parser.parse_args(argv)
    if args.command == "task":
        return helper(args)
    task = classify(args.title)
    print(f"{task}: {policy()['tasks'][task]['first']} in pilot mode; the switch is {switch()[0]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
