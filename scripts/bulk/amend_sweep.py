#!/usr/bin/env python3
"""MH-509: the amendment regression lint (scripts/lint/amendment.py, MH-353) over many acts, resumably.

    python3 scripts/bulk/amend_sweep.py documentation/bulk/mh-509/steps/amendment.jsonl ACT ...
    python3 scripts/bulk/amend_sweep.py OUT.jsonl --outstanding        # the acts the ledger lists open for it

For each act consolidated by scripts/corpus/amend.py it runs amendment.py's look-back form (the text before the
edits rebuilt by undoing them, both texts linted in one run) and appends one line to OUT: the act, the sha256 of its
articles.jsonl, of its edit list and of the linting code (the input key), and either the counts (new, stale, persisting, resolved,
unresolved before and after) or the reason the run stopped (an edit that does not record the text it replaced cannot
be undone). An act whose input key is already in OUT is skipped, so an interrupted run resumes where it stopped. The
corpus is loaded once. Mechanical errors are never findings (docs/method/mechanical-errors.md, "Mechanical errors"); OUT is evidence
for the ledger's `amendment_regression` entries, written into an applicable-analysis record by the session.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/lint"))
sys.path.insert(0, str(ROOT / "scripts/corpus"))


def sha_file(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest() if p.exists() else ""


def tool_key() -> str:
    """The code a run depends on: the linter, amendment.py and amend.py (a parser change can change the defects)."""
    files = sorted((ROOT / "scripts/lint").glob("*.py")) + [ROOT / "scripts/corpus/amend.py"]
    return hashlib.sha256("".join(sha_file(p) for p in files if not p.name.startswith("test_")).encode()).hexdigest()


def key(act: str, tool: str) -> dict:
    j, slug = act.split("/", 1)
    return {"articles": sha_file(ROOT / "corpus" / act / "articles.jsonl"),
            "edits": sha_file(ROOT / "scripts/corpus/amendments" / f"{j}-{slug}.json"), "tool": tool}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out", type=Path)
    ap.add_argument("acts", nargs="*")
    ap.add_argument("--outstanding", action="store_true")
    args = ap.parse_args(argv)
    acts = list(args.acts)
    if args.outstanding:
        for line in (ROOT / "documentation/ledger/outstanding.jsonl").read_text(encoding="utf8").splitlines():
            r = json.loads(line)
            if "amendment_regression" in r["open"] and r["act"] not in acts:
                acts.append(r["act"])
    done = {}
    if args.out.exists():
        for line in args.out.read_text(encoding="utf8").splitlines():
            if line.strip():
                r = json.loads(line)
                done[r["act"]] = r
    import amendment as A  # scripts/lint/amendment.py
    import run as lint     # scripts/lint/run.py
    corpus, tool = None, tool_key()
    for act in sorted(acts):
        k = key(act, tool)
        if done.get(act, {}).get("key") == k:
            continue
        corpus = corpus if corpus is not None else lint.load_acts()
        t0 = time.monotonic()
        row = {"act": act, "key": k}
        if not k["edits"]:
            row["status"] = "no_edit_list"
            row["reason"] = "no scripts/corpus/amendments edit list: amendment.py cannot rebuild the text before"
        else:
            ns = argparse.Namespace(act=act, base=None, meta=None, edits=None, rel=None, pilot=None, json=None)
            try:
                _, data = A.run(ns, corpus)
                row["status"] = "linted"
                row["counts"] = {k2: len(data[k2]) for k2 in ("edits", "new", "persisting", "resolved")}
                row["counts"]["unresolved_before"] = data["unresolved"]["before"]
                row["counts"]["unresolved_after"] = data["unresolved"]["after"]
                row["stale"] = sum(1 for d in data.get("new", []) if d.get("stale"))
            except SystemExit as e:
                row["status"] = "stopped"
                row["reason"] = str(e)[:400]
            except Exception as e:  # noqa: BLE001 - one act's failure must not stop the sweep
                row["status"] = "error"
                row["reason"] = f"{type(e).__name__}: {e}"[:400]
        row["seconds"] = round(time.monotonic() - t0, 1)
        done[act] = row
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text("".join(json.dumps(done[a], ensure_ascii=False, sort_keys=True) + "\n"
                                    for a in sorted(done)), encoding="utf8")
        print(f"{act}: {row['status']} ({row['seconds']} s)", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
