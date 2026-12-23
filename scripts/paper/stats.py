#!/usr/bin/env python3
"""Empirical results of the research paper (MH-660), computed from a pinned release.

  python3 scripts/paper/stats.py                 # compute from tag v0.1.0, print the tables
  python3 scripts/paper/stats.py --write         # write docs/paper/results-v0.1.0.json and .md
  python3 scripts/paper/stats.py --check         # recompute and fail if the committed files differ
  python3 scripts/paper/stats.py --ref <tag|sha> # another release (writes results-<ref>.*)

The ref is exported with `git archive` into a temporary directory (under $TMPDIR), so the numbers are those of
the committed tree at that ref, never of the working tree. Paragraph and list-item coverage comes from that tree's
own `scripts/corpus/coverage.py --json`. Every number in docs/paper/paper.md section "Results" is in the output.
Needs the tag locally (`git fetch --tags`).
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tarfile
import tempfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
OUT = ROOT / "docs/paper"
STATUSES = ["certified", "proven_once", "candidate", "rejected"]
ORDERS = ["state", "fbih", "rs", "brcko", "canton-unsko-sanski", "canton-posavski", "canton-sarajevo"]


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()


def export(ref: str, dest: Path) -> None:
    tar = dest / "tree.tar"
    with open(tar, "wb") as fh:
        subprocess.run(["git", "archive", "--format=tar", ref], cwd=ROOT, check=True, stdout=fh)
    with tarfile.open(tar) as tf:
        tf.extractall(dest / "tree", filter="data")
    tar.unlink()


def proof_status(f: dict) -> str:
    if f["status"] == "candidate" and f.get("lean"):
        return "proven_once"
    return f["status"]


def table(counter: Counter, rows: list, cols: list) -> dict:
    return {r: {c: counter[(r, c)] for c in cols} for r in rows}


def findings_stats(tree: Path) -> dict:
    F = findings_store.load(tree)
    st = Counter(proof_status(f) for f in F)
    kinds = sorted({f["kind"] for f in F}, key=lambda k: -sum(1 for f in F if f["kind"] == k))
    scopes = sorted({f["scope"] for f in F}, key=lambda k: -sum(1 for f in F if f["scope"] == k))
    by_kind = Counter((f["kind"], proof_status(f)) for f in F)
    by_scope = Counter((f["scope"], proof_status(f)) for f in F)
    cert = [f for f in F if f["status"] == "certified"]
    rej = [f for f in F if f["status"] == "rejected"]
    juris = Counter()
    for f in cert:
        juris[" + ".join(sorted({n.get("jurisdiction", "?") for n in f["norms"]}))] += 1
    sev = Counter((f["severity"], proof_status(f)) for f in F)
    return {
        "total": len(F),
        "ids": [F[0]["id"], F[-1]["id"]],
        "by_status": {s: st[s] for s in STATUSES},
        "by_kind": table(by_kind, kinds, STATUSES),
        "by_scope": table(by_scope, scopes, STATUSES),
        "by_severity": table(sev, ["high", "medium", "low"], STATUSES),
        "certified_conflicts": sum(1 for f in cert if f["kind"] in ("duty_conflict", "permission_conflict")),
        "certified_single_provision": sum(1 for f in cert if f["kind"] not in ("duty_conflict", "permission_conflict")),
        "certified_with_cross_check": sum(1 for f in cert if (f.get("lean") or {}).get("cross_check")),
        "certified_with_open_terms": sum(1 for f in cert if f.get("open_terms")),
        "certified_with_quote_exceptions": sum(1 for f in cert if f.get("quote_exceptions")),
        "certified_jurisdictions": dict(juris.most_common()),
        "rejected_with_lean_theorem": sum(1 for f in rej if f.get("lean")),
        "rejected_prose_only": sum(1 for f in rej if not f.get("lean")),
        "legal_review_set": sum(1 for f in F if f.get("legal_review")),
        "found_at": [min(f["found_at"] for f in F), max(f["found_at"] for f in F)],
    }


def corpus_stats(tree: Path) -> dict:
    acts = sorted(p.parent for p in (tree / "corpus").glob("*/*/meta.json"))
    per_order = Counter(a.parent.name for a in acts)
    articles = sum(sum(1 for ln in (a / "articles.jsonl").read_text(encoding="utf8").splitlines() if ln.strip())
                   for a in acts if (a / "articles.jsonl").exists())
    with_norms = [a for a in acts if (a / "norms.jsonl").exists()]
    norms = sum(sum(1 for ln in (a / "norms.jsonl").read_text(encoding="utf8").splitlines() if ln.strip())
                for a in with_norms)
    cov = json.loads(subprocess.run([sys.executable, "-I", "scripts/corpus/coverage.py", "--json"], cwd=tree,
                                    check=True, capture_output=True, text=True).stdout)
    par, item = Counter(), Counter()
    for a in cov:
        par.update(a["paragraphs"])
        item.update(a["items"])
    return {
        "acts": len(acts),
        "acts_by_order": {o: per_order[o] for o in ORDERS if per_order[o]} | {o: n for o, n in per_order.items() if o not in ORDERS},
        "article_entries": articles,
        "acts_with_norms": len(with_norms),
        "acts_norms_partial": sum(1 for a in cov if a["partial"]),
        "norms": norms,
        "paragraphs": dict(par),
        "items": dict(item),
    }


def lean_stats(tree: Path) -> dict:
    files = sorted((tree / "BihLaw").rglob("*.lean")) + [tree / "BihLaw.lean"]
    findings = sorted((tree / "BihLaw/Findings").glob("Bih*.lean"))
    cross = [p for p in findings if p.stem.endswith("CrossCheck")]
    lines = lambda ps: sum(len(p.read_text(encoding="utf8").splitlines()) for p in ps)  # noqa: E731
    return {
        "lean_files": len(files),
        "lean_lines": lines(files),
        "finding_modules_first": len(findings) - len(cross),
        "finding_modules_cross_check": len(cross),
        "finding_modules_lines": lines(findings),
        "toolchain": (tree / "lean-toolchain").read_text(encoding="utf8").strip(),
    }


def process_stats(tree: Path) -> dict:
    lines = [ln for ln in (tree / "docs/progress.md").read_text(encoding="utf8").splitlines() if ln.startswith("- ")]
    dates = sorted(ln[2:12] for ln in lines if re.match(r"- \d{4}-\d\d-\d\d", ln))
    kinds = Counter()
    for ln in lines:
        parts = ln.split(" · ", 2)
        text = parts[2] if len(parts) == 3 else ""
        if text.startswith("Cross-check"):
            kinds["cross_check"] += 1
        elif re.match(r"(Certify|Prove)", text):
            kinds["certify"] += 1
    lint = json.loads((tree / "findings/lint.json").read_text(encoding="utf8"))
    records = sorted((tree / "documentation/screening").glob("mh-*.json"))
    return {
        "progress_lines": len(lines),
        "progress_dates": [dates[0], dates[-1]],
        "progress_cross_check_lines": kinds["cross_check"],
        "progress_certify_lines": kinds["certify"],
        "lint_entries": len(lint),
        "lint_by_category": dict(Counter(e["category"] for e in lint).most_common()),
        "screening_records": len(records),
    }


def ledger_stats(tree: Path) -> dict:
    text = (tree / "documentation/ledger/SUMMARY.md").read_text(encoding="utf8")
    sec = text.split("## By technique", 1)[1].split("\n## ", 1)[0]
    rows = [r.strip().strip("|").split("|") for r in sec.splitlines() if r.startswith("| ") and "---" not in r]
    head = [c.strip() for c in rows[0]]
    out = {}
    for r in rows[1:]:
        cells = [c.strip() for c in r]
        out[cells[0]] = {h: int(v) for h, v in zip(head[1:], cells[1:])}
    m = re.search(r"Acts: (\d+) \((\d+) with extracted norms\)\. Techniques: (\d+)\. Pairs: (\d+)", text)
    return {"acts": int(m[1]), "techniques": int(m[3]), "pairs": int(m[4]), "by_technique": out}


def compute(ref: str) -> dict:
    sha = git("rev-list", "-n1", ref)
    base = Path(os.environ.get("TMPDIR") or tempfile.gettempdir())
    with tempfile.TemporaryDirectory(dir=base, prefix="paper-stats-") as d:
        export(ref, Path(d))
        tree = Path(d) / "tree"
        return {
            "ref": ref,
            "commit": sha,
            "commit_date": git("show", "-s", "--format=%cI", sha),
            "corpus": corpus_stats(tree),
            "findings": findings_stats(tree),
            "lean": lean_stats(tree),
            "process": process_stats(tree),
            "ledger": ledger_stats(tree),
        }


LABEL = {"certified": "Certified", "proven_once": "Proven once", "candidate": "Candidate", "rejected": "Rejected"}


def md_table(title: str, data: dict, cols: list) -> list:
    out = [f"| {title} | " + " | ".join(LABEL.get(c, c) for c in cols) + " | Total |",
           "|---|" + "---:|" * (len(cols) + 1)]
    for row, vals in data.items():
        out.append(f"| `{row}` | " + " | ".join(str(vals[c]) for c in cols) + f" | {sum(vals[c] for c in cols)} |")
    tot = [sum(v[c] for v in data.values()) for c in cols]
    out.append("| **Total** | " + " | ".join(f"**{t}**" for t in tot) + f" | **{sum(tot)}** |")
    return out


def render(r: dict) -> str:
    c, f, le, p, lg = r["corpus"], r["findings"], r["lean"], r["process"], r["ledger"]
    L = [f"# Results at {r['ref']} (generated)", "",
         f"Generated by `python3 scripts/paper/stats.py --write` from the tree of `{r['ref']}` (commit `{r['commit']}`,",
         f"{r['commit_date']}); do not edit. `--check` recomputes it. The paper (`paper.md`) cites these tables.", "",
         "## Corpus and extraction", "",
         "| Measure | Value |", "|---|---:|",
         f"| Acts | {c['acts']} |"]
    L += [f"| Acts, `{o}` | {n} |" for o, n in c["acts_by_order"].items()]
    L += [f"| Article entries (`articles.jsonl` lines) | {c['article_entries']} |",
          f"| Acts with `norms.jsonl` | {c['acts_with_norms']} |",
          f"| of which partially extracted (`norms_partial`) | {c['acts_norms_partial']} |",
          f"| Norms | {c['norms']} |",
          "", "Subdivision coverage (`scripts/corpus/coverage.py --json`, acts with norms):", "",
          "| Unit | Total | Linked to a norm | Reviewed | Unread | Ambiguous |", "|---|---:|---:|---:|---:|---:|"]
    for name, key in (("Paragraphs", "paragraphs"), ("List items", "items")):
        u = c[key]
        L.append(f"| {name} | {u['total']} | {u['linked']} | {u['reviewed']} | {u['unread']} | {u['ambiguous']} |")
    L += ["", f"## Findings ({f['total']} entries, {f['ids'][0]} to {f['ids'][1]})", "",
          "\"Proven once\" = status `candidate` with one Lean proof (`lean` set), awaiting its blind cross-check.", ""]
    L += md_table("Kind", f["by_kind"], STATUSES) + [""]
    L += md_table("Scope", f["by_scope"], STATUSES) + [""]
    L += md_table("Severity (agent's estimate)", f["by_severity"], STATUSES) + [""]
    L += ["| Measure | Value |", "|---|---:|",
          f"| Certified conflicts between norms | {f['certified_conflicts']} |",
          f"| Certified single-provision defects | {f['certified_single_provision']} |",
          f"| Certified with `lean.cross_check` set | {f['certified_with_cross_check']} |",
          f"| Certified resting on an open term (`open_terms`) | {f['certified_with_open_terms']} |",
          f"| Certified with a `quote_exceptions` entry | {f['certified_with_quote_exceptions']} |",
          f"| Rejected with a Lean theorem (`lean` set) | {f['rejected_with_lean_theorem']} |",
          f"| Rejected in prose only | {f['rejected_prose_only']} |",
          f"| Findings with `legal_review` (set only by a lawyer) | {f['legal_review_set']} |",
          f"| `found_at` range | {f['found_at'][0]} to {f['found_at'][1]} |", "",
          "Certified findings by the legal orders of their cited norms:", "",
          "| Legal orders | Certified |", "|---|---:|"]
    L += [f"| {k} | {v} |" for k, v in f["certified_jurisdictions"].items()]
    L += ["", "## Lean and process", "", "| Measure | Value |", "|---|---:|",
          f"| Toolchain | `{le['toolchain']}` |",
          f"| Lean files under `BihLaw/` (with `BihLaw.lean`) | {le['lean_files']} |",
          f"| Lines of Lean | {le['lean_lines']} |",
          f"| First finding modules (`BihLaw/Findings/Bih*.lean`) | {le['finding_modules_first']} |",
          f"| Cross-check modules (`Bih*CrossCheck.lean`) | {le['finding_modules_cross_check']} |",
          f"| Lines in finding modules | {le['finding_modules_lines']} |",
          f"| Issues in `docs/progress.md` | {p['progress_lines']} ({p['progress_dates'][0]} to {p['progress_dates'][1]}) |",
          f"| of which cross-check sessions | {p['progress_cross_check_lines']} |",
          f"| of which certify sessions | {p['progress_certify_lines']} |",
          f"| Applicable-analysis records (`documentation/screening/`) | {p['screening_records']} |",
          f"| Mechanical-error entries (`findings/lint.json`) | {p['lint_entries']} |", "",
          "Mechanical errors by category:", "", "| Category | Entries |", "|---|---:|"]
    L += [f"| `{k}` | {v} |" for k, v in p["lint_by_category"].items()]
    cols = list(next(iter(lg["by_technique"].values())))
    L += ["", f"## Coverage ledger ({lg['acts']} acts × {lg['techniques']} techniques = {lg['pairs']} pairs)", "",
          "| Technique | " + " | ".join(cols) + " |", "|---|" + "---:|" * len(cols)]
    L += [f"| `{t}` | " + " | ".join(str(v[k]) for k in cols) + " |" for t, v in lg["by_technique"].items()]
    return "\n".join(L) + "\n"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--ref", default="v0.1.0")
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--write", action="store_true")
    g.add_argument("--check", action="store_true")
    args = ap.parse_args(argv)
    r = compute(args.ref)
    js = json.dumps(r, ensure_ascii=False, indent=1) + "\n"
    md = render(r)
    jp, mp = OUT / f"results-{args.ref}.json", OUT / f"results-{args.ref}.md"
    if args.write:
        OUT.mkdir(parents=True, exist_ok=True)
        jp.write_text(js, encoding="utf8")
        mp.write_text(md, encoding="utf8")
        print(f"wrote {jp.relative_to(ROOT)}, {mp.relative_to(ROOT)}")
    elif args.check:
        bad = [p.name for p, t in ((jp, js), (mp, md)) if not p.exists() or p.read_text(encoding="utf8") != t]
        if bad:
            print("stale: " + ", ".join(bad) + f" (run python3 scripts/paper/stats.py --ref {args.ref} --write)")
            return 1
        print(f"paper results match {args.ref}")
    else:
        sys.stdout.write(md)
    return 0


if __name__ == "__main__":
    sys.exit(main())
