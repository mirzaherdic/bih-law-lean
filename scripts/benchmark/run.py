#!/usr/bin/env python3
"""MH-354 benchmark of the reusable searches against existing BiH findings.

    python3 scripts/benchmark/run.py            # static: frozen sample vs findings.json, module sizes
    python3 scripts/benchmark/run.py --time     # also elaborate each module (after `lake build`),
                                                # wall time and peak RSS, and write --out (JSON)

The sample is `scripts/benchmark/cases.json`. The searches' answers themselves are kernel-checked
theorems in `BihLaw/Benchmark/*.lean` (`lake build` fails if one changes); this script only
reports status drift since the freeze and measures cost. Timings depend on the machine; they are
recorded, never compared against a fixed number. Token counts are not measured: the runner exposes
no reliable per-session counter.
"""
import argparse
import json
import os
import platform
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
CASES = ROOT / "scripts/benchmark/cases.json"


def load_cases(path: Path = CASES) -> dict:
    return json.loads(path.read_text(encoding="utf8"))


def findings_by_id(root: Path = ROOT) -> dict:
    return {f["id"]: f for f in findings_store.load(root)}


def code_lines(text: str) -> int:
    """Lines of Lean that are neither blank nor inside a comment (doc comments included)."""
    text = re.sub(r"/-.*?-/", "", text, flags=re.S)
    return sum(1 for line in text.splitlines() if line.strip() and not line.strip().startswith("--"))


def size(rel: str, root: Path = ROOT) -> dict:
    text = (root / rel).read_text(encoding="utf8")
    return {"file": rel, "lines": len(text.splitlines()), "code_lines": code_lines(text)}


def drift(cases: dict, findings: dict) -> list[str]:
    """Differences between the frozen sample and the findings as they are now."""
    out = []
    for c in cases["cases"]:
        f = findings.get(c["id"])
        if f is None:
            out.append(f"{c['id']}: no longer in findings.json")
        elif f["status"] != c["status"]:
            out.append(f"{c['id']}: frozen {c['status']}, now {f['status']}")
        elif f["kind"] != c["kind"]:
            out.append(f"{c['id']}: frozen kind {c['kind']}, now {f['kind']}")
    return out


def elaborate(rel: str, root: Path = ROOT) -> dict:
    """Elaborate one module with `lake env lean` under /usr/bin/time: wall seconds, peak RSS in MB."""
    env = dict(os.environ, PATH=str(Path.home() / ".elan/bin") + os.pathsep + os.environ.get("PATH", ""))
    proc = subprocess.run(["/usr/bin/time", "-f", "BENCH %e %M", "lake", "env", "lean", rel],
                          cwd=root, env=env, capture_output=True, text=True)
    m = re.search(r"BENCH ([\d.]+) (\d+)", proc.stderr)
    return {"file": rel, "ok": proc.returncode == 0, "wall_s": float(m.group(1)) if m else None,
            "peak_rss_mb": round(int(m.group(2)) / 1024) if m else None}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--time", action="store_true", help="elaborate each module and measure it")
    ap.add_argument("--out", type=Path, help="write the results as JSON here")
    args = ap.parse_args(argv)

    cases = load_cases()
    findings = findings_by_id()
    result = {"issue": cases["issue"], "host": {"machine": platform.machine(), "cpus": os.cpu_count()},
              "tokens": "not available (no reliable per-session counter)", "drift": drift(cases, findings),
              "cases": []}
    for c in cases["cases"]:
        row = {"id": c["id"], "status": findings.get(c["id"], {}).get("status"), "search": c["search"],
               "expected": c["expected"], "certificate": c["certificate"],
               "benchmark": size(c["module"]), "existing": [size(e) for e in c["existing"]]}
        if args.time:
            row["benchmark"].update(elaborate(c["module"]))
            for e in row["existing"]:
                e.update(elaborate(e["file"]))
        result["cases"].append(row)

    for d in result["drift"]:
        print("DRIFT", d)
    print(f"{'id':9} {'search':9} {'expected':11} {'bench code':>10} {'existing code':>13}"
          + ("  bench s / MB    existing s / MB" if args.time else ""))
    for r in result["cases"]:
        ex = sum(e["code_lines"] for e in r["existing"])
        line = f"{r['id']:9} {r['search']:9} {r['expected']:11} {r['benchmark']['code_lines']:>10} {ex:>13}"
        if args.time:
            b = r["benchmark"]
            exs = ", ".join(f"{e['wall_s']} / {e['peak_rss_mb']}" for e in r["existing"]) or "-"
            line += f"  {b['wall_s']} / {b['peak_rss_mb']}    {exs}"
        print(line)
    if args.out:
        args.out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    if args.time and not all(r["benchmark"].get("ok") for r in result["cases"]):
        print("a benchmark module failed to elaborate", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
