#!/usr/bin/env python3
"""MH-509 (Lexifina rollout 4): the retrospective sweep's snapshot, checkpoint and consolidated report.

    python3 scripts/bulk/retro.py snapshot DIR     # once, at the start: freeze the corpus the sweep covers
    python3 scripts/bulk/retro.py build DIR        # findings screen, progress and report (generated, idempotent)
    python3 scripts/bulk/retro.py check DIR        # the generated files are what `build` gives now (never searches)

DIR is the sweep's directory (`documentation/bulk/mh-509`). Files in DIR/retro/:

| File | What | Written by |
|---|---|---|
| `snapshot.json` | every act in corpus/ at the start: identity, version, fingerprint, norms, findings citing it, and whether it is in the sweep (extracted) or, if not, which issue or reason owns it | `snapshot`, once |
| `dispositions.json` | the session's decisions: which issue owns each open technique (by domain group), the decision on `semantic` for acts an earlier domain stage read, the rest of acts read on leads (`reading_rest_of_act`), the findings rechecked and their result | by hand |
| `findings-screen.jsonl` | one line per finding: its acts, the enhanced techniques whose tool or lead touches its provisions, whether that tool already ran on them, and its recheck priority | `build` |
| `progress.json` | the checkpoint: per snapshot act and technique, the ledger status now and who owns what is open | `build` |
| `RETRO.md` | the consolidated retrospective report | `build` |

The sweep reads, never edits, the coverage ledger (`documentation/ledger/`): its records go through the ordinary
applicable-analysis record (`documentation/screening/<issue>.json`) and `ledger.py`. `build` derives the checkpoint
from the ledger as it stands, so a continuation session that writes its record and rebuilds the ledger moves the
checkpoint with no other bookkeeping. An act that changed since the snapshot is listed (`changed_since_snapshot`):
its ledger entries are then stale and the act is open again, which is how the ledger already works. Outputs are
sorted and carry no clock time; a build of unchanged inputs rewrites nothing. The outputs describe the ledger and
findings at their last build, like a batch's REPORT.md; CI does not require them current (other sessions change the
ledger and findings without touching the sweep), so a session that continues the sweep runs `build` first and last.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts"))

TECHNIQUES = ["semantic", "finite_case", "threshold_grid", "dead_rule", "impossible_duty", "definition_defect", "gap",
              "temporal_scope", "joint_compliance", "amendment_regression"]
OPEN = {"stale", "blocked", "pending", "partial"}
CLEAN = {"searched", "not_applicable"}
CLOSED_NOT_CLEAN = {"limited", "unsupported"}
TEMPORAL_WORDS = re.compile(r"posterior|derogat|repeal|endsBefore|presta(je|o|la|lo) (da )?važi|prestanka važenja|"
                            r"van snage|no longer in force|ceased to (apply|be in force)", re.I)


def dump(obj) -> str:
    return json.dumps(obj, ensure_ascii=False, indent=1, sort_keys=True) + "\n"


def read_json(p: Path, default=None):
    return json.loads(p.read_text(encoding="utf8")) if p.exists() else default


def read_jsonl(p: Path) -> list[dict]:
    if not p.exists():
        return []
    return [json.loads(line) for line in p.read_text(encoding="utf8").splitlines() if line.strip()]


def write_if_changed(p: Path, text: str) -> bool:
    if p.exists() and p.read_text(encoding="utf8") == text:
        return False
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf8")
    return True


def fold(s: str) -> str:
    s = unicodedata.normalize("NFKD", s.lower())
    return "".join(c for c in s if not unicodedata.combining(c)).replace("đ", "dj")


def base_article(cite: str) -> str:
    m = re.match(r"\s*(čl\.\s*[0-9]+[a-zа-ш]?|čl\.\s*[IVX]+(?:\.[A-Z])?(?:\.[0-9]+)?)", cite or "")
    return re.sub(r"\s+", " ", m.group(1)) if m else (cite or "").strip()


# ---------------------------------------------------------------------------------------------------- snapshot

def snapshot(directory: Path, root: Path = ROOT) -> int:
    out = directory / "retro/snapshot.json"
    if out.exists():
        print(f"{out.relative_to(root)} exists: the snapshot is taken once (delete it by hand to retake)")
        return 1
    import subprocess
    disp = read_json(directory / "retro/dispositions.json", {})
    owners = disp.get("unextracted", {})
    commit = subprocess.run(["git", "rev-parse", "HEAD"], cwd=root, capture_output=True, text=True).stdout.strip()
    acts = []
    for r in read_jsonl(root / "documentation/ledger/ledger.jsonl"):
        row = {k: r[k] for k in ("act", "title", "jurisdiction", "rank", "domain", "version", "fingerprint",
                                 "text_fingerprint", "norms", "prior_findings")}
        if r["norms"] is None:
            o = owners.get(r["act"]) or {"owner": None, "reason": "no norms.jsonl; no owner recorded"}
            row["disposition"] = {"in_sweep": False, **o}
        else:
            row["disposition"] = {"in_sweep": True}
        acts.append(row)
    data = {"issue": "MH-509", "commit": commit, "ledger": "documentation/ledger/ledger.jsonl at that commit",
            "acts": acts, "counts": {"acts": len(acts), "in_sweep": sum(a["disposition"]["in_sweep"] for a in acts)}}
    write_if_changed(out, dump(data))
    print(f"snapshot: {len(acts)} acts at {commit[:7]}, {data['counts']['in_sweep']} in the sweep")
    return 0


# ---------------------------------------------------------------------------------------------------- build

def act_dirs_of(finding: dict, corpus) -> list[str]:
    out = []
    for n in finding.get("norms", []):
        d, _ = corpus.act(n)
        if d is not None:
            rel = f"{d.parent.name}/{d.name}"
            if rel not in out:
                out.append(rel)
    return out


def screen_findings(directory: Path, root: Path) -> list[dict]:
    from check_findings import Corpus  # scripts/check_findings.py
    corpus = Corpus(root / "corpus")
    findings = findings_store.load(root, [])
    steps = directory / "steps"
    triage = {r["act"]: r for r in read_jsonl(steps / "triage.jsonl")}
    defs = read_json(steps / "definitions.json", {"acts": {}})["acts"]
    disc = read_json(steps / "discovery.json", {"schedules": []})
    known = defaultdict(list)
    for s in disc.get("schedules", []):
        for k in s.get("known", []):
            known[k["finding"]].append(s["id"])
        for c in s.get("candidates", []):
            dup = c.get("duplicate_of") or []
            for d in ([dup] if isinstance(dup, str) else dup):
                known[d if isinstance(d, str) else d.get("id", "")].append(s["id"])
    disp = read_json(directory / "retro/dispositions.json", {})
    reviewed = disp.get("findings_reviewed", {})
    questions_read = bool(disp.get("definition_questions_read"))
    rows = []
    for f in findings:
        acts = act_dirs_of(f, corpus)
        by_act = defaultdict(set)
        for n in f.get("norms", []):
            d, _ = corpus.act(n)
            if d is not None:
                by_act[f"{d.parent.name}/{d.name}"].add(base_article(n.get("article", "")))
        quotes = fold(" ".join(n.get("quote", "") for n in f.get("norms", [])))
        checks = {}
        # threshold_grid: an eligible triage group (amounts, percentages, counted units) on a cited article
        groups = [f"{a}: {g['id']} ({g['tool']})" for a, arts in sorted(by_act.items())
                  for g in triage.get(a, {}).get("groups", []) if g["eligible"] and g["article"] in arts]
        if groups or known.get(f["id"]):
            checks["threshold_grid"] = {"leads": groups, "searched_by": sorted(set(known.get(f["id"], [])))}
        # finite_case and joint_compliance: category and composition leads on a cited article
        for tech in ("finite_case", "joint_compliance"):
            leads = [f"{a}: {lead}" for a, arts in sorted(by_act.items())
                     for lead in triage.get(a, {}).get("leads", {}).get(tech, []) if base_article(lead) in arts]
            if leads:
                checks[tech] = {"leads": leads}
        # definition_defect: a definitions.py question of the act whose term the finding's quotes use
        qs = [f"{a}: {', '.join(q['terms'][:3])} ({q['class']}, {', '.join(q['provisions'][:2])})"
              for a in sorted(by_act) for q in defs.get(a, {}).get("questions", [])
              if any(fold(t)[:max(4, len(t) - 2)] in quotes for t in q["terms"])]
        if qs:
            # every question of the batch is read in REVIEW.md before the record is written (dispositions.json)
            checks["definition_defect"] = {"leads": qs, "searched_by": (["definitions.py, questions read in REVIEW.md"]
                                                                        if questions_read else [])}
        # temporal_scope: the finding's reasoning turns on dates, a later act or a transitional clause
        reason = " ".join(str(f.get(k, "")) for k in ("rejected_reason", "explanation"))
        if TEMPORAL_WORDS.search(reason) or f.get("scope") == "amendment":
            checks["temporal_scope"] = {"leads": ["the reasoning or the scope turns on dates or a later text"]}
        status = f.get("status")
        open_checks = [t for t, v in checks.items() if not v.get("searched_by")]
        priority = (0 if status in ("certified", "rejected") else 1, -len(open_checks))
        rows.append({"id": f["id"], "status": status, "kind": f.get("kind"), "scope": f.get("scope"), "acts": acts,
                     "lean": bool(f.get("lean")), "checks": checks, "open_checks": open_checks,
                     "priority": list(priority), "reviewed": reviewed.get(f["id"])})
    rows.sort(key=lambda r: (r["priority"], r["id"]))
    return rows


def owner_of(disp: dict, act: dict, tech: str, row: dict | None = None, ran: frozenset = frozenset()) -> dict:
    """Who takes an open technique of a snapshot act (dispositions.json). `row` is the act's ledger cell for `tech`:
    an entry deferred to an issue that has no record yet (`ran`: the issues of documentation/screening/) names that
    issue; a partial cell whose searched part is the leads reading that
    dispositions.json `reading_rest_of_act` describes is dispositioned, not owned."""
    if not act["disposition"]["in_sweep"]:
        return {"owner": act["disposition"].get("owner"), "why": act["disposition"].get("reason")}
    entries = (row or {}).get("entries", [])
    # an issue with its own record has run: what it left is in its own entries, not in deferrals to it
    deferred = sorted({e["deferred_to"] for e in entries
                       if e.get("deferred_to") and not e.get("stale") and e["deferred_to"] not in ran})
    if deferred:
        return {"owner": ", ".join(deferred), "why": "deferred to it by a record (ledger entry)"}
    rest = disp.get("reading_rest_of_act")
    if (isinstance(rest, dict) and tech in rest.get("techniques", []) and act["domain"] in rest.get("domains", [])
            and (row or {}).get("status") == "partial"
            and any(e.get("issue") == rest.get("issue") and e.get("state") == "searched" for e in entries)):
        return {"owner": None, "why": rest["why"]}
    if tech == "semantic" and act["prior_findings"] and disp.get("semantic_prior_stage"):
        return {"owner": None, "why": disp["semantic_prior_stage"]}
    for rule in disp.get("owners", []):
        if tech in rule["techniques"] and (not rule.get("domains") or act["domain"] in rule["domains"]):
            return {"owner": rule["issue"], "why": rule["what"]}
    return {"owner": None, "why": "no owner recorded"}


def progress(directory: Path, root: Path, snap: dict) -> dict:
    disp = read_json(directory / "retro/dispositions.json", {})
    ledger = {r["act"]: r for r in read_jsonl(root / "documentation/ledger/ledger.jsonl")}
    acts, totals = [], Counter()
    ran = frozenset(p.stem.upper() for p in (root / "documentation/screening").glob("mh-*.json"))
    for a in snap["acts"]:
        now = ledger.get(a["act"])
        row = {"act": a["act"], "domain": a["domain"], "in_sweep": a["disposition"]["in_sweep"],
               "changed_since_snapshot": bool(now and now["fingerprint"] != a["fingerprint"]),
               "removed": now is None, "techniques": {}}
        for t in TECHNIQUES:
            st = now["techniques"][t]["status"] if now else "removed"
            cell = {"status": st}
            if st in OPEN:
                cell.update(owner_of(disp, a, t, now["techniques"][t] if now else None, ran))
                totals["open_owned" if cell["owner"] else "open_dispositioned"] += 1
                if not cell["owner"] and cell["why"] == "no owner recorded":
                    totals["open_unowned"] += 1
            else:
                totals["clean" if st in CLEAN else "closed_not_clean" if st in CLOSED_NOT_CLEAN else st] += 1
            row["techniques"][t] = cell
        acts.append(row)
    return {"snapshot_commit": snap["commit"], "acts": acts, "totals": dict(sorted(totals.items()))}


def amend_reason(r: dict) -> str:
    """The kind of reason amendment.py could not rebuild an act's text before its edits."""
    if r["status"] != "stopped":
        return r["status"]
    m = re.search(r"'([a-z_]+)' does not record the text it replaced", r.get("reason", ""))
    if m:
        return f"an edit ({m.group(1)}) does not record the text it replaced"
    if "deletes text" in r.get("reason", ""):
        return "an edit deletes text without recording where it stood"
    return "undoing an edit does not meet the text it expects (a paragraph number or a phrase moved or repeated)"


def report(directory: Path, root: Path, snap: dict, prog: dict, screen: list[dict]) -> str:
    disp = read_json(directory / "retro/dispositions.json", {})
    spec = read_json(directory / "batch.json", {})
    steps = directory / "steps"
    defs = read_json(steps / "definitions.json", {"acts": {}})["acts"]
    disc = read_json(steps / "discovery.json", {"schedules": []})
    amend = read_jsonl(steps / "amendment.jsonl")
    tri = read_jsonl(steps / "triage.jsonl")
    L = [f"# Retrospective sweep ({spec.get('issue', 'MH-509')})", "",
         "Generated by `python3 scripts/bulk/retro.py build` from `retro/snapshot.json`, `retro/dispositions.json`,",
         "the batch outputs in `steps/`, the coverage ledger and `findings/findings.json`; do not edit. The session's",
         "reading of the leads is in `REVIEW.md`; the batch's own report (tools, leads) is `REPORT.md`.", ""]
    c = snap["counts"]
    L += ["## Snapshot", "",
          f"Corpus at `{snap['commit'][:12]}`: {c['acts']} acts, {c['in_sweep']} extracted (in the sweep), "
          f"{c['acts'] - c['in_sweep']} not extracted (owned by their extraction issue or a recorded reason, below).", ""]
    changed = [a["act"] for a in prog["acts"] if a["changed_since_snapshot"]]
    if changed:
        L += [f"Changed since the snapshot (ledger entries stale, act open again): {len(changed)}: "
              + ", ".join(f"`{a}`" for a in changed), ""]
    L += ["| Act not extracted | Owner | Reason |", "|---|---|---|"]
    for a in snap["acts"]:
        if not a["disposition"]["in_sweep"]:
            L.append(f"| `{a['act']}` | {a['disposition'].get('owner') or '—'} | {a['disposition'].get('reason', '')} |")
    # techniques
    L += ["", "## Checked by technique (acts in the sweep)", "",
          "Counts of (act, technique) pairs among the extracted acts of the snapshot, by the ledger status now.", "",
          "| Technique | clean | limited/unsupported | open, owned | open, dispositioned | open, unowned |",
          "|---|---:|---:|---:|---:|---:|"]
    for t in TECHNIQUES:
        cnt = Counter()
        for a in prog["acts"]:
            if not a["in_sweep"]:
                continue
            cell = a["techniques"][t]
            if cell["status"] in CLEAN:
                cnt["clean"] += 1
            elif cell["status"] in CLOSED_NOT_CLEAN:
                cnt["closed"] += 1
            elif cell.get("owner"):
                cnt["owned"] += 1
            elif cell.get("why") == "no owner recorded":
                cnt["unowned"] += 1
            else:
                cnt["disp"] += 1
        L.append(f"| {t} | {cnt['clean']} | {cnt['closed']} | {cnt['owned']} | {cnt['disp']} | {cnt['unowned']} |")
    L += ["", "Owners of the open work (`retro/dispositions.json`):", ""]
    for rule in disp.get("owners", []):
        doms = ", ".join(rule.get("domains") or ["every domain"])
        L.append(f"- **{rule['issue']}**: {', '.join(rule['techniques'])} ({doms}): {rule['what']}")
    if disp.get("semantic_prior_stage"):
        L.append(f"- `semantic` on acts an earlier domain stage searched (they have findings): {disp['semantic_prior_stage']}")
    early = {k: v for k, v in disp.get("earlier_deferrals_to_mh509", {}).items() if not k.startswith("_")}
    if early:
        L.append("- Earlier records that deferred work to MH-509: " + "; ".join(f"{k} ({', '.join(v)})" for k, v in
                 sorted(early.items())) + ". " + disp["earlier_deferrals_to_mh509"].get("_note", ""))
    # tools this session
    nq = sum(len(v["questions"]) for v in defs.values())
    nd = sum(v["definitions"] for v in defs.values())
    elig = Counter(g["tool"] for r in tri for g in r["groups"] if g["eligible"] and not g["covered_by"])
    st = Counter(r["status"] for r in amend)
    L += ["", "## What the tools did", "",
          f"- `definition_defect`: `definitions.py` over {len(defs)} acts, {nd} definitions, {nq} questions, every "
          "question read (`REVIEW.md`).",
          f"- `threshold_grid`, `finite_case`: {len(disc.get('schedules', []))} discovery schedules in scope, their "
          f"input keys unchanged since their last fresh search (not searched again: `run.py --resume`); "
          f"{sum(elig.values())} eligible triage groups without a schedule ({elig.get('schedule', 0)} KM or percent, "
          f"{elig.get('counted_unit', 0)} counted units).",
          f"- `amendment_regression`: `amendment.py` over {len(amend)} acts the ledger listed pending: "
          + ", ".join(f"{k} {v}" for k, v in sorted(st.items())) + " (`steps/amendment.jsonl`).", ""]
    if amend:
        stopped = Counter(amend_reason(r) for r in amend if r["status"] != "linted")
        L += ["Unsupported or blocked reasons: " + "; ".join(f"{k}: {v}" for k, v in sorted(stopped.items())), ""]
        new = [r for r in amend if r["status"] == "linted" and r["counts"]["new"]]
        L += [f"Linted acts with defects only after the amendment: {len(new)}"
              + ("" if not new else " (" + ", ".join(f"`{r['act']}` {r['counts']['new']}" for r in new) + ")")
              + ". Mechanical errors are never findings (`docs/method/mechanical-errors.md`, \"Mechanical errors\").", ""]
    # findings
    by = Counter(); flag = Counter()
    for r in screen:
        by[r["status"]] += 1
        for t in r["open_checks"]:
            flag[t] += 1
    rev = [r for r in screen if r["reviewed"]]
    L += ["## Existing findings rechecked", "",
          f"{len(screen)} findings screened ({', '.join(f'{k} {v}' for k, v in sorted(by.items()))}). Enhanced checks "
          f"whose tool or lead touches a finding's provisions and that have not run on them: "
          + ", ".join(f"{k} {v}" for k, v in sorted(flag.items())) + " (`retro/findings-screen.jsonl`).", "",
          f"Reread this far: {len(rev)}.", "", "| Finding | Status | Checks | Result |", "|---|---|---|---|"]
    for r in rev:
        L.append(f"| {r['id']} | {r['status']} | {', '.join(r['reviewed'].get('checks', []))} | "
                 f"{r['reviewed']['result']}: {r['reviewed']['note']} |")
    # results
    res = disp.get("results", {})
    L += ["", "## Results", ""]
    for k in ("new_candidates", "duplicates", "confirmations", "changed_or_rejected"):
        items = res.get(k, [])
        L.append(f"- {k.replace('_', ' ')}: " + ("none" if not items else "; ".join(items)))
    L += ["", "## Throughput", ""] + [f"- {t}" for t in disp.get("throughput", [])]
    L += ["", "## Checkpoint", "",
          "`retro/progress.json` holds, per snapshot act and technique, the ledger status and the owner of what is open. "
          "A continuation session writes its record, rebuilds the ledger and runs `retro.py build`; nothing else "
          "is kept by hand but `retro/dispositions.json`.", ""]
    t = prog["totals"]
    L += ["Totals (pairs): " + ", ".join(f"{k} {v}" for k, v in t.items()), ""]
    return "\n".join(L)


def build(directory: Path, root: Path = ROOT, write: bool = True) -> dict[Path, str]:
    snap = read_json(directory / "retro/snapshot.json")
    if snap is None:
        raise SystemExit("no retro/snapshot.json: run `retro.py snapshot` first")
    screen = screen_findings(directory, root)
    prog = progress(directory, root, snap)
    outs = {directory / "retro/findings-screen.jsonl": "".join(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n"
                                                              for r in screen),
            directory / "retro/progress.json": dump(prog),
            directory / "retro/RETRO.md": report(directory, root, snap, prog, screen)}
    if write:
        changed = [p for p, text in outs.items() if write_if_changed(p, text)]
        print("outputs: " + (", ".join(p.name for p in changed) if changed else "unchanged (nothing to do)"))
    return outs


def check(directory: Path, root: Path = ROOT) -> int:
    problems = []
    for p, text in build(directory, root, write=False).items():
        if not p.exists() or p.read_text(encoding="utf8") != text:
            problems.append(f"{p.relative_to(root)} is not current: run `python3 scripts/bulk/retro.py build {directory.relative_to(root)}`")
    for p in problems:
        print(p)
    if not problems:
        print(f"{directory.relative_to(root)}/retro: current")
    return 1 if problems else 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["snapshot", "build", "check"])
    ap.add_argument("dir", type=Path)
    args = ap.parse_args(argv)
    d = args.dir.resolve()
    if args.command == "snapshot":
        return snapshot(d)
    if args.command == "build":
        build(d)
        return 0
    return check(d)


if __name__ == "__main__":
    sys.exit(main())
