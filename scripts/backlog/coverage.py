#!/usr/bin/env python3
"""What of the Tier 1 core is covered, and the finite remainder for the final audit (MH-2299, for MH-239).

  coverage.py             table by legal order, then every entry that is not covered, with its issues; exit 1 if any
  coverage.py --linear    also reads Linear: names the remainders without an open issue (exit 1 only for those)
  coverage.py --json      every entry with its state, for a program

The entries, their absences and their issues are in tier1-register.json. Whether an act is in corpus/, has all its norms
and was searched is read from the repository each time, so the register never goes stale on that:

  covered       in corpus/, every paragraph and list item read, a candidate search recorded
  partial       in corpus/, something of that is lacking (named)
  missing       exists, not in corpus/
  unavailable   exists, no source can be read
  unknown       not settled whether it exists; an open question only if it has a batch or an issue
  inapplicable  no such act: `confirmed_absence` (official act lists read) or `competence` (another level regulates it)
"""
import argparse
import importlib.util
import json
import sys
import unicodedata
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import tier1  # noqa: E402

ROOT = HERE.parents[1]
REGISTER = HERE / "tier1-register.json"
STATES = ("covered", "partial", "missing", "unknown", "unavailable", "inapplicable")
DECLARED = {"unknown", "unavailable", "inapplicable"}
BASES = {"confirmed_absence", "competence"}


def key(jurisdiction: str, title: str) -> tuple[str, str]:
    text = unicodedata.normalize("NFKD", title.casefold().replace("đ", "dj"))
    return jurisdiction, " ".join("".join(c for c in text if not unicodedata.combining(c)).split())


def lines(path: Path):
    with open(path, encoding="utf8") as file:
        yield from (json.loads(line) for line in file if line.strip())


class Coverage:
    def __init__(self, root: Path = ROOT, register: dict | None = None, guard: tier1.Guard | None = None):
        self.root = root
        self.register = register or json.loads(REGISTER.read_text(encoding="utf8"))
        self.guard = guard or tier1.Guard(root)
        self.ledger = {r["act"]: r for r in lines(root / "documentation/ledger/ledger.jsonl")}
        self.searched = {act["dir"] for f in (root / "documentation/screening").glob("*.json")
                         for act in json.loads(f.read_text(encoding="utf8")).get("acts", [])}
        self.titles = {key(r["jurisdiction"], r["title"]): a for a, r in self.ledger.items()}

    def problems(self) -> list[str]:
        """Holes and errors of the register itself."""
        reg, out, covered = self.register, [], set()
        for e in reg["entries"]:
            name = f"{'/'.join(e['jurisdictions'])}: {e['title']}"
            covered |= {(j, e["topic"]) for j in e["jurisdictions"]}
            if set(e["jurisdictions"]) - set(reg["jurisdictions"]) or e["topic"] not in reg["topics"]:
                out.append(f"{name}: unknown legal order or topic")
            if e.get("state") and (e["state"] not in DECLARED or not e.get("evidence")):
                out.append(f"{name}: a declared state is one of {', '.join(sorted(DECLARED))} and has evidence")
            if e.get("state") == "inapplicable" and e.get("basis") not in BASES:
                out.append(f"{name}: inapplicable needs a basis: {', '.join(sorted(BASES))}")
            if not e.get("state") and len(e["jurisdictions"]) != 1:
                out.append(f"{name}: an act belongs to one legal order")
            if e.get("gap") and (e["gap"] not in self.guard.gaps
                                 or e["jurisdictions"][0] not in self.guard.gaps[e["gap"]]["jurisdictions"]):
                out.append(f"{name}: its core gap does not cover it")
            if e.get("batch") and e["batch"] not in reg["batches"]:
                out.append(f"{name}: unknown batch {e['batch']}")
            if e.get("dir") and e["dir"] not in self.ledger:
                out.append(f"{name}: {e['dir']} is not in corpus/")
        out += [f"{j}: nothing on {t}" for j in reg["jurisdictions"] for t in reg["topics"] if (j, t) not in covered]
        return out

    def rows(self) -> list[dict]:
        """Every entry with `state`, `lacks` and `issues`; also registered core acts the register does not name."""
        out, seen = [], set()
        for e in self.register["entries"]:
            act = e.get("dir") or (None if e.get("state") else self.titles.get(key(e["jurisdictions"][0], e["title"])))
            seen.add(act)
            batch = self.register["batches"].get(e.get("batch"), {})
            issues = e.get("issues", []) + ([batch["issue"]] if batch.get("issue") else [])
            lacks = self.lacks(act, e) if act else []
            state = e.get("state") or ("missing" if not act else "partial" if lacks else "covered")
            out.append({**e, "act": act, "state": state, "lacks": lacks, "issues": issues,
                        "unfiled": batch.get("title") if batch and not batch.get("issue") else None})
        for act in sorted(self.guard.core - seen):
            lacks = self.lacks(act, {})
            out.append({"jurisdictions": [act.split("/")[0]], "topic": "(not in the register)", "title": act, "act": act,
                        "state": "partial" if lacks else "covered", "lacks": lacks, "issues": [], "unfiled": None})
        return out

    def lacks(self, act: str, entry: dict) -> list[str]:
        r, out = self.ledger[act], []
        if entry.get("text_gap"):
            out.append("text: " + entry["text_gap"])
        read = r["coverage"] or {}
        unread = read.get("paragraphs_unread", 0) + read.get("items_unread", 0)
        if not r["norms"]:
            out.append("norms")
        elif r["norms_partial"] or unread:
            out.append(f"norms of the rest ({unread} paragraphs and items unread)")
        if act not in self.searched:
            out.append("candidate search")
        return out


def remainder(rows: list[dict]) -> list[dict]:
    """What v1.0 still waits for. An unknown without an issue or a batch is a recorded limit, not work."""
    return [r for r in rows if r["state"] in ("partial", "missing") or r["state"] == "unknown" and (r["issues"] or r["unfiled"])]


def orphaned(left: list[dict], alive: set[str]) -> list[dict]:
    """Remainders without an open issue, by number or, for a batch filed after the register was closed, by title."""
    return [r for r in left if not alive & {*r["issues"], r["unfiled"]}]


def linear_queue():
    spec = importlib.util.spec_from_file_location("tier1_queue", ROOT / "scripts/queue.py")
    queue = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(queue)
    return queue


def open_issues() -> set[str]:
    """Numbers and titles of the open issues."""
    queue = linear_queue()
    return {i[field] for i in queue.unfinished() if queue.is_open(i) for field in ("identifier", "title")}


def unfinished_titles() -> list[str]:
    """Titles of the open and the deferred (Backlog) issues."""
    return [i["title"] for i in linear_queue().unfinished()]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--linear", action="store_true")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    coverage = Coverage()
    if problems := coverage.problems():
        print("tier1-register.json:", *problems, sep="\n- ")
        return 2
    rows = coverage.rows()
    left = remainder(rows)
    alive = open_issues() if args.linear else None
    orphans = orphaned(left, alive) if alive is not None else []
    if args.json:
        print(json.dumps(rows, ensure_ascii=False, indent=1))
    else:
        print("legal order".ljust(30), *(s.rjust(12) for s in STATES))
        for j in coverage.register["jurisdictions"]:
            n = Counter(r["state"] for r in rows if j in r["jurisdictions"])
            print(j.ljust(30), *(str(n[s] or "-").rjust(12) for s in STATES))
        print(f"\nRemainder: {len(left)}")
        for r in left:
            what = "; ".join(r["lacks"]) or r["state"]
            if r["act"] is None and r.get("gazette"):
                what += f" ({r['gazette']})"
            who = ", ".join(r["issues"]) or "no issue"
            if r["unfiled"]:
                who += f'; to be filed: "{r["unfiled"]}"'
            print(f"- {r['jurisdictions'][0]}: {r['title']}: {what} [{who}]{'  NO OPEN ISSUE' if r in orphans else ''}")
        limits = [r for r in rows if r["state"] in ("unknown", "unavailable") and r not in left]
        gaps = [r for r in rows if r.get("text_limit")]
        print(f"\nRecorded limits: {len(limits) + len(gaps)}", *(f"- {', '.join(r['jurisdictions'])}: {r['title']}: {r['state']}; {r['evidence']}"
                                                    for r in limits),
              *(f"- {r['jurisdictions'][0]}: {r['title']}: text unavailable: {r['text_limit']}" for r in gaps), sep="\n")
    if alive is not None:
        print(f"\n{len(orphans)} without an open issue", file=sys.stderr)
    return int(bool(left if alive is None else orphans))


if __name__ == "__main__":
    sys.exit(main())
