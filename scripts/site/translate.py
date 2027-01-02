#!/usr/bin/env python3
"""Translates the findings' English text into Bosnian for the website with the Claude CLI (MH-2644).

    python3 scripts/site/translate.py BIH-0123 …     # these findings
    python3 scripts/site/translate.py --changed      # the findings this branch changed (the delivery skill, step 3)
    python3 scripts/site/translate.py --all          # every finding without a current translation
        [--jobs N] [--limit N] [--model sonnet]

Only fields whose English changed are sent. A reply that loses a number, an id, a name or words quoted from a law
(scripts/site/translations.py `problems`) is asked for again with the faults named, and the last time from the stronger model; one that still
fails is not written and is listed. Haiku was tried and mistranslated legal statements, so the default is Sonnet.
Everything runs when the site is not being built: the website itself calls no service.
"""
import argparse
import json
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import translations as tr  # noqa: E402

PROMPT = (Path(__file__).resolve().parent / "translate_prompt.md").read_text(encoding="utf8")
STRONGER = "opus"


def ask(model: str, text: str) -> tuple[dict, float]:
    with tempfile.TemporaryDirectory() as empty:    # no project instructions, no tools: only the prompt
        p = subprocess.run(["claude", "-p", "--model", model, "--output-format", "json", "--tools", "", "--system-prompt", PROMPT,
                            "--no-session-persistence", "--strict-mcp-config"],
                           input=text, capture_output=True, text=True, cwd=empty, timeout=900)
    try:
        reply = json.loads(p.stdout)
    except ValueError:
        raise RuntimeError((p.stdout + p.stderr).strip()[:300]) from None
    if reply.get("is_error"):
        raise RuntimeError(str(reply.get("result"))[:300])
    body = reply["result"].strip()
    return json.loads(body[body.index("{"): body.rindex("}") + 1]), reply.get("total_cost_usd") or 0.0


def translate(f: dict, old: dict | None, model: str) -> tuple[dict | None, list[str], float]:
    english, done = tr.fields(f), tr.current(f, old)
    cost, faults = 0.0, []
    for attempt, use in enumerate((model, model, STRONGER)):
        todo = {k: v for k, v in english.items() if k not in done}
        if not todo:
            break
        text = json.dumps(todo, ensure_ascii=False)
        if faults:
            text += "\n\nAn earlier translation had these faults; avoid them:\n" + "\n".join(faults[:12])
        try:
            reply, spent = ask(use, text)
        except (ValueError, KeyError) as e:
            faults = [f"the reply was not the JSON object asked for ({e})"]
            continue
        cost += spent
        faults = []
        for name, source in todo.items():
            bosnian = reply.get(name)
            bad = tr.problems(f, name, source, bosnian) if isinstance(bosnian, str) and bosnian.strip() else [f"{name}: missing"]
            if bad:
                faults += bad
            else:
                done[name] = bosnian.strip()
    if not done:
        return None, faults, cost
    marks = tr.sources(f)
    return {"id": f["id"], "source": {k: marks[k] for k in english if k in done},
            "text": {k: done[k] for k in english if k in done}}, faults, cost


def changed() -> set[str]:
    out = subprocess.run(["git", "diff", "--name-only", "origin/main...", "--", "findings/records"], cwd=tr.ROOT,
                         capture_output=True, text=True, check=True).stdout
    out += subprocess.run(["git", "status", "--porcelain", "--", "findings/records"], cwd=tr.ROOT,
                          capture_output=True, text=True, check=True).stdout
    return {Path(line.split()[-1]).stem for line in out.splitlines() if line.strip()}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("ids", nargs="*")
    ap.add_argument("--changed", action="store_true")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--limit", type=int)
    ap.add_argument("--model", default="sonnet")
    a = ap.parse_args()
    if not (a.ids or a.changed or a.all):
        ap.error("give finding ids, --changed or --all")
    wanted = set(a.ids) | (changed() if a.changed else set())
    rank = {"certified": 0, "candidate": 1, "rejected": 2}
    old = tr.load()
    todo = [f for f in tr.records() if (a.all or f["id"] in wanted) and tr.state(f, old.get(f["id"])) != "current"]
    todo.sort(key=lambda f: (rank.get(f["status"], 3), {"high": 0, "medium": 1}.get(f["severity"], 2), f["id"]))
    todo = todo[:a.limit]
    tr.BOSNIAN.mkdir(parents=True, exist_ok=True)
    total, lock, left = len(todo), threading.Lock(), {}
    spent, stop, start = [0.0], [0], time.monotonic()

    def work() -> None:
        while True:
            with lock:
                if not todo or stop[0] >= 8:    # a limit or an outage: every call fails
                    return
                f = todo.pop(0)
            try:
                result, faults, cost = translate(f, old.get(f["id"]), a.model)
                stop[0] = 0
            except (RuntimeError, subprocess.TimeoutExpired) as e:
                result, faults, cost = None, [f"call failed: {e}"], 0.0
                stop[0] += 1
            with lock:
                spent[0] += cost
                if result:
                    (tr.BOSNIAN / f"{f['id']}.json").write_text(json.dumps(result, ensure_ascii=False, indent=1) + "\n",
                                                                encoding="utf8")
                if faults:
                    left[f["id"]] = faults
                print(f"{f['id']} {'ok' if not faults else 'INCOMPLETE ' + '; '.join(faults)[:300]} "
                      f"({total - len(todo)}/{total}, ${spent[0]:.2f}, {time.monotonic() - start:.0f}s)", flush=True)

    threads = [threading.Thread(target=work) for _ in range(max(1, a.jobs))]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    print(f"{total - len(todo) - len(left)} translated, {len(left)} incomplete, {len(todo)} not tried, ${spent[0]:.2f}")
    return 1 if left or todo else 0


if __name__ == "__main__":
    sys.exit(main())
