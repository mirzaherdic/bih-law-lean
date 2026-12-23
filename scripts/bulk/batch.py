#!/usr/bin/env python3
"""MH-508 (Lexifina rollout 3): bounded, repeatable bulk runs of the supported searches.

    python3 scripts/bulk/batch.py run documentation/bulk/<id>       # do the steps whose inputs changed
    python3 scripts/bulk/batch.py run documentation/bulk/<id> --force   # redo every step, every schedule searched
    python3 scripts/bulk/batch.py check documentation/bulk/<id>     # CI: outputs current, never searches
    python3 scripts/bulk/batch.py check --all                       # every batch under documentation/bulk/
    python3 scripts/bulk/batch.py record documentation/bulk/<id>    # a draft applicable-analysis record

A batch is a directory with a hand-written `batch.json` (its scope and budget, below). `run` takes the acts, triages
them (`scripts/bulk/triage.py`), runs the tools this project has on the material that has an evidence-linked input,
and writes what was searched, what was not and why, and one consolidated list of raw leads:

| Step | Tool | Input it needs | Output |
|---|---|---|---|
| `select` | the coverage ledger (`documentation/ledger/outstanding.jsonl`) or the listed acts | `batch.json` | `steps/select.json` |
| `triage` | `scripts/bulk/triage.py` | each act's text and norms | `steps/triage.jsonl` |
| `discovery` | `scripts/discovery/run.py --search --only … --resume` (Lean) | the schedules of the scope's acts | `steps/discovery.json` |
| `definitions` | `scripts/corpus/definitions.py` | the acts' text | `steps/definitions.json` |
| `joint` | the joint-compliance pilot modules (`JOINT_PILOTS`) | their Lean modules | `steps/joint.json` |
| consolidate | this script | the step outputs | `outcomes.jsonl`, `candidates.json`, `REPORT.md` |

**Resume and idempotence.** `state.json` keeps, per step (per act for `triage`), the sha256 of everything the step
reads (`key`). A step whose key is unchanged and whose output exists is skipped; `run` on unchanged input does no
work and rewrites nothing. The scope is resolved once (`select`) and then frozen: a later change of the ledger
(this batch's own record rebuilds it) does not move the batch onto other acts; `--reselect` resolves it again.
Discovery is resumable per schedule (`run.py --resume`, `scripts/discovery/answer-inputs.json`). Outputs are sorted
and carry no clock time; the runtime of the last run of each step is in `state.json` and the report.

**Budget.** The batch never writes a schedule and never enumerates a search space of its own: Lean searches only the
schedules a session wrote and `run.py` validated against `corpus/`. A schedule whose feature assignments or grid
points exceed `budget` is not searched and is listed `over_budget`. Triage groups without a schedule are
`awaiting_schedule` (a session writes one from the article text, or records the provisions `unsupported`).

**What it does not do.** It writes nothing to `findings/findings.json` or to an applicable-analysis record: raw
collisions, definition questions and dead-rule leads go to `candidates.json` for a session to reread; `record`
prints a draft the session completes and checks. The ordinary reading (`semantic`), `impossible_duty`, `gap` and
`temporal_scope` have no tool here and stay with the session (`documentation/bulk/README.md`).

`batch.json`:

    {"id": "mh-508", "issue": "MH-508", "title": "…",
     "acts": ["state/zakon-o-javnim-nabavkama", …],                  # explicit scope, and/or
     "select": {"technique": "threshold_grid", "domain": ["labour"], "jurisdiction": null, "limit": 5},
     "budget": {"max_schedules": 20, "max_assignments": 64, "max_grid_points": 100000}}
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "scripts/discovery"))
sys.path.insert(0, str(ROOT / "scripts/corpus"))

import triage as T  # noqa: E402

BULK = ROOT / "documentation/bulk"
DEFAULT_BUDGET = {"max_schedules": 20, "max_assignments": 64, "max_grid_points": 100000}
# Joint-compliance pilots this project has (docs/collective.md): the Lean module and the acts whose composition
# rules it decides. A batch reports them for the acts of its scope; it builds nothing new.
JOINT_PILOTS = {
    "BihLaw/Collective/Composition.lean": {
        "issue": "MH-364",
        "acts": {
            "rs/zakon-o-visokom-obrazovanju": "čl. 53 st. 3, 5 (university senate)",
            "state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini": "čl. 16 st. 1, 4, 5 (university senate)",
            "brcko/zakon-o-visokom-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine":
                "čl. 52 st. 1, 2, čl. 53 st. 3 (university senate)",
            "fbih/ustav-federacije-bosne-i-hercegovine": "čl. IV.B.4 st. 1, 2, čl. IV.D.1 st. 2 (Government)",
            "rs/ustav-republike-srpske": "čl. 92 st. 3–6, čl. 69 st. 7 (Government)",
        },
        "result": "jointly compliable for every situation the texts allow (one witness composition per body)",
    },
}
# Techniques with no tool here: the session does them by reading (docs/method/candidates.md, "Applicable analysis").
AGENT_TECHNIQUES = {
    "semantic": "the ordinary pairwise reading; never replaced by a tool",
    "impossible_duty": "reading: what complying means and which provision makes it impossible (BihLaw/Defects.lean)",
    "gap": "reading: the act's express domain, then checkGaps on a schedule's quoted domain",
    "temporal_scope": "reading of dates and transitional clauses; BihLaw/Temporal.lean and the generated validity modules",
}
DEFINITION_QUESTIONS = {"no_meaning?", "multiple_meanings?"}


# ---------------------------------------------------------------- helpers

def sha(*parts) -> str:
    h = hashlib.sha256()
    for p in parts:
        h.update((p if isinstance(p, bytes) else str(p).encode("utf8")) + b"\0")
    return h.hexdigest()


def file_sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest() if p.exists() else "-"


def dump(obj) -> str:
    return json.dumps(obj, ensure_ascii=False, indent=1, sort_keys=False) + "\n"


def read_json(p: Path, default=None):
    return json.loads(p.read_text(encoding="utf8")) if p.exists() else default


def write_if_changed(p: Path, text: str) -> bool:
    if p.exists() and p.read_text(encoding="utf8") == text:
        return False
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf8")
    return True


def rel(p: Path, root: Path) -> str:
    return p.relative_to(root).as_posix()


class Batch:
    def __init__(self, directory: Path, root: Path = ROOT):
        self.dir = directory.resolve()
        self.root = root
        self.spec = read_json(self.dir / "batch.json")
        if not isinstance(self.spec, dict) or not self.spec.get("id") or not self.spec.get("issue"):
            raise SystemExit(f"{self.dir}/batch.json: needs `id` and `issue`")
        self.budget = {**DEFAULT_BUDGET, **self.spec.get("budget", {})}
        self.state_path = self.dir / "state.json"
        self.state = read_json(self.state_path, {"steps": {}})
        self.steps = self.dir / "steps"
        self.log: list[str] = []

    # ------------------------------------------------------------ state

    def fresh(self, step: str, key: str, *outputs: Path) -> bool:
        st = self.state["steps"].get(step)
        return bool(st) and st.get("key") == key and all(p.exists() for p in outputs)

    def done(self, step: str, key: str, t0: float, **extra) -> None:
        self.state["steps"][step] = {"key": key, "runtime_s": round(time.monotonic() - t0, 1), **extra}

    def save_state(self) -> bool:
        self.state["steps"] = dict(sorted(self.state["steps"].items()))
        return write_if_changed(self.state_path, dump(self.state))

    # ------------------------------------------------------------ steps

    def select(self, reselect: bool = False) -> list[dict]:
        out = self.steps / "select.json"
        key = sha(json.dumps({k: self.spec.get(k) for k in ("acts", "select")}, sort_keys=True), T.VERSION)
        if not reselect and self.fresh("select", key, out):
            return read_json(out)["acts"]
        t0 = time.monotonic()
        acts = [T.act_id(a, self.root) for a in self.spec.get("acts", [])]
        sel = self.spec.get("select")
        if sel:
            doms = sel.get("domain") or [None]
            pool = []
            for d in (doms if isinstance(doms, list) else [doms]):
                pool += [a for a in T.outstanding_acts(sel.get("technique"), d, sel.get("jurisdiction"), self.root)
                         if a not in pool and a not in acts]
            sched = T.schedule_cites(self.root)
            ranked = sorted((T.triage(a, self.root, sched) for a in pool), key=lambda r: (-r["priority"], r["act"]))
            acts += [r["act"] for r in ranked[:sel.get("limit") or len(ranked)]]
        rows = []
        for a in acts:
            d = self.root / "corpus" / a
            rows.append({"act": a, "fingerprint": T.fingerprint(d), "norms": (d / "norms.jsonl").exists()})
        write_if_changed(out, dump({"batch": self.spec["id"], "acts": rows}))
        self.done("select", key, t0)
        self.log.append(f"select: {len(rows)} acts")
        return rows

    def triage(self, acts: list[dict]) -> list[dict]:
        out = self.steps / "triage.jsonl"
        stored = {}
        if out.exists():
            for line in out.read_text(encoding="utf8").splitlines():
                if line.strip():
                    r = json.loads(line)
                    stored[r["act"]] = r
        sched_key = sha(*(file_sha(p) for p in sorted((self.root / "scripts/discovery/schedules").glob("*.json"))))
        code = file_sha(HERE / "triage.py")
        keys = self.state["steps"].get("triage", {}).get("acts", {})
        sched, rows, redone, t0 = None, [], 0, time.monotonic()
        new_keys = {}
        for a in acts:
            if not a["norms"]:
                continue
            k = sha(T.fingerprint(self.root / "corpus" / a["act"]), code, sched_key)
            new_keys[a["act"]] = k
            if keys.get(a["act"]) == k and a["act"] in stored:
                rows.append(stored[a["act"]])
                continue
            sched = sched if sched is not None else T.schedule_cites(self.root)
            rows.append(T.triage(a["act"], self.root, sched))
            redone += 1
        if redone or set(new_keys) != set(keys) or not out.exists():
            write_if_changed(out, "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows))
            prev = self.state["steps"].get("triage", {})
            self.done("triage", sha(*sorted(new_keys.values())), t0, acts=dict(sorted(new_keys.items())))
            if not redone:
                self.state["steps"]["triage"]["runtime_s"] = prev.get("runtime_s", 0)
        self.log.append(f"triage: {redone} of {len(rows)} acts triaged, {len(rows) - redone} unchanged")
        return rows

    def schedules(self, acts: list[dict]) -> tuple[list[dict], list[dict]]:
        import run as R  # scripts/discovery/run.py
        scope = {a["act"] for a in acts}
        chosen, over = [], []
        for s in R.load_schedules(self.root / "scripts/discovery/schedules"):
            if s["act_dir"] not in scope:
                continue
            n_assign = len(R.assignments(s))
            points = n_assign * grid_points(s)
            if n_assign > self.budget["max_assignments"] or points > self.budget["max_grid_points"]:
                over.append({"id": s["id"], "act": s["act_dir"], "assignments": n_assign, "grid_points": points})
            elif len(chosen) >= self.budget["max_schedules"]:
                over.append({"id": s["id"], "act": s["act_dir"], "reason": "max_schedules"})
            else:
                chosen.append(s)
        return chosen, over

    def discovery(self, acts: list[dict], search: bool = True, resume: bool = True) -> dict:
        import run as R
        out = self.steps / "discovery.json"
        chosen, over = self.schedules(acts)
        keys = {s["id"]: R.input_key(s, self.root) for s in chosen}
        key = sha(json.dumps(keys, sort_keys=True), json.dumps(over, sort_keys=True),
                  *(file_sha(self.root / "scripts/discovery/schedules" / f"{i}.json") for i in sorted(keys)))
        if self.fresh("discovery", key, out):
            self.log.append(f"discovery: {len(chosen)} schedules unchanged, not searched again")
            return read_json(out)
        t0 = time.monotonic()
        ran = []
        if chosen and search:
            if not any((self.root / ".lake/build/lib" / sub / "BihLaw/Discovery/Core.olean").exists()
                       for sub in ("", "lean")):
                raise SystemExit("discovery needs its Lean library: run lake build BihLaw.Discovery.Core first")
            cmd = [sys.executable, str(self.root / "scripts/discovery/run.py"), "--search",
                   *(["--resume"] if resume else []), "--only", *sorted(keys)]
            proc = subprocess.run(cmd, cwd=self.root, capture_output=True, text=True)
            if proc.returncode != 0:
                raise SystemExit(f"run.py failed:\n{proc.stdout}\n{proc.stderr}")
            m = re.search(r"^searched: (.*?)(?:;|$)", proc.stdout, re.M)
            ran = [] if not m or m.group(1) == "none" else m.group(1).split(", ")
        stored = read_json(self.root / "scripts/discovery/answer-inputs.json", {})
        unsearched = sorted(i for i in keys if stored.get(i) != keys[i])
        results = read_json(self.root / "documentation/discovery/mh-394-results.json", {"schedules": []})
        cands = read_json(self.root / "documentation/discovery/mh-394-candidates.json", {"candidates": []})
        by_id = {e["id"]: e for e in results["schedules"]}
        data = {"command": "python3 scripts/discovery/run.py --search --resume --only " + " ".join(sorted(keys)),
                "searched_this_run": sorted(ran), "not_searched": unsearched, "over_budget": over, "schedules": []}
        for s in chosen:
            e = by_id.get(s["id"], {})
            data["schedules"].append({
                "id": s["id"], "act": s["act_dir"], "title": s["title"], "module": f"BihLaw.Discovery.{s['module']}",
                "input_key": keys[s["id"]],
                "provisions": [r["cite"] for r in s["rules"]],
                "features": [f["field"] for f in s.get("features", [])],
                "outcome": (s.get("outcome") or {}).get("kind", "enum"),
                "outside": [{"provision": o.get("article") or o.get("cite"), "status": o.get("status"),
                             "why": o.get("why") or o.get("reason")} for o in e.get("outside", [])],
                "variants": [{"name": v["name"], "kind": v["kind"], "overlaps": v["overlaps"], "gaps": v["gaps"],
                              "unreachable": v["unreachable"], "collisions": len(v["collisions"])}
                             for v in e.get("variants", [])],
                "known": [{"finding": k["finding"], "found": k["found"]} for k in e.get("known", [])],
                "candidates": [{"pair": c["pair"], "verdict": c["verdict"], "witness": c["witness"],
                                "lean": c["lean"]["theorem"], "duplicate_of": c["duplicate_of"], "new": c["new"]}
                               for c in cands["candidates"] if c["schedule"] == s["id"]],
            })
        write_if_changed(out, dump(data))
        self.done("discovery", key, t0)
        self.log.append(f"discovery: {len(chosen)} schedules, searched {len(ran)}, resumed {len(chosen) - len(ran)}"
                        + (f", over budget {len(over)}" if over else ""))
        return data

    def definitions(self, acts: list[dict]) -> dict:
        import definitions as D  # scripts/corpus/definitions.py
        out = self.steps / "definitions.json"
        dirs = [self.root / "corpus" / a["act"] for a in acts]
        key = sha(file_sha(self.root / "scripts/corpus/definitions.py"),
                  *(a["act"] + ":" + file_sha(d / "articles.jsonl") for a, d in zip(acts, dirs)))
        if self.fresh("definitions", key, out):
            self.log.append("definitions: unchanged")
            return read_json(out)
        t0 = time.monotonic()
        D.CORPUS = self.root / "corpus"
        g = D.build([D.read_act(d.resolve()) for d in dirs if (d / "articles.jsonl").exists()])
        by_id = {d["id"]: d for d in g["definitions"]}
        findings = findings_store.load(self.root, [])
        per = {a["act"]: {"definitions": 0, "circles": {}, "questions": []} for a in acts}
        for d in g["definitions"]:
            per[d["act"]]["definitions"] += 1
        for c in g["circles"]:
            act = by_id[c["nodes"][0]]["act"]
            per[act]["circles"][c["class"]] = per[act]["circles"].get(c["class"], 0) + 1
            if c["class"] in DEFINITION_QUESTIONS:
                per[act]["questions"].append({"kind": "circle", "class": c["class"],
                                              "terms": sorted({by_id[n]["term"] for n in c["nodes"]}),
                                              "provisions": sorted({by_id[n]["provision"] for n in c["nodes"]})})
        for p in g["pairs"]:
            if p["kind"] != "same_scope":
                continue
            a, b = by_id[p["a"]], by_id[p["b"]]
            per[a["act"]]["questions"].append({"kind": "same_term_same_scope", "class": p["kind"], "terms": [p["key"]],
                                               "provisions": sorted({a["provision"], b["provision"]})})
        for act, v in per.items():
            title = next((x["title"] for x in g["acts"] if x["id"] == act), None)
            for q in v["questions"]:
                q["related"] = sorted(f["id"] for f in findings if f.get("kind") == "definition_defect"
                                      and any(n.get("act") == title for n in f.get("norms", []))
                                      and any(t.lower() in json.dumps(f.get("defect", {}), ensure_ascii=False).lower()
                                              for t in q["terms"]))
            v["circles"] = dict(sorted(v["circles"].items()))
        data = {"command": "python3 scripts/corpus/definitions.py " + " ".join(f"corpus/{a['act']}" for a in acts),
                "acts": per}
        write_if_changed(out, dump(data))
        self.done("definitions", key, t0)
        self.log.append(f"definitions: {sum(v['definitions'] for v in per.values())} definitions, "
                        f"{sum(len(v['questions']) for v in per.values())} questions")
        return data

    def joint(self, acts: list[dict]) -> dict:
        out = self.steps / "joint.json"
        key = sha(json.dumps(JOINT_PILOTS, sort_keys=True), *(a["act"] for a in acts),
                  *(file_sha(self.root / m) for m in sorted(JOINT_PILOTS)))
        if self.fresh("joint", key, out):
            return read_json(out)
        t0 = time.monotonic()
        data = {"acts": {}}
        for a in acts:
            mods = [{"module": m, "issue": p["issue"], "provisions": p["acts"][a["act"]], "result": p["result"]}
                    for m, p in sorted(JOINT_PILOTS.items()) if a["act"] in p["acts"]
                    and (self.root / m).exists()]
            if mods:
                data["acts"][a["act"]] = mods
        write_if_changed(out, dump(data))
        self.done("joint", key, t0)
        return data

    # ------------------------------------------------------------ consolidation (pure: step outputs only)

    def consolidate(self) -> dict[Path, str]:
        sel = read_json(self.steps / "select.json")
        if sel is None:
            raise SystemExit(f"{self.dir}: no steps/select.json (run the batch first)")
        tri = {}
        if (self.steps / "triage.jsonl").exists():
            for line in (self.steps / "triage.jsonl").read_text(encoding="utf8").splitlines():
                if line.strip():
                    r = json.loads(line)
                    tri[r["act"]] = r
        disc = read_json(self.steps / "discovery.json", {"schedules": [], "over_budget": [], "not_searched": []})
        defs = read_json(self.steps / "definitions.json", {"acts": {}})
        joint = read_json(self.steps / "joint.json", {"acts": {}})
        outcomes, cands = [], []
        for a in sel["acts"]:
            act = a["act"]
            t = tri.get(act)
            row = {"act": act, "fingerprint": a["fingerprint"], "domain": t["domain"] if t else None,
                   "norms": a["norms"], "techniques": {}}
            if not t:
                row["techniques"] = {"*": {"state": "blocked", "note": "no norms.jsonl: extract norms first"}}
                outcomes.append(row)
                continue
            schs = [s for s in disc["schedules"] if s["act"] == act]
            searched = [s for s in schs if s["id"] not in disc.get("not_searched", [])]
            grid = {"searched": [{"schedule": s["id"], "provisions": s["provisions"],
                                  "result": sorted({v["overlaps"] for v in s["variants"] if v["kind"] == "text"}),
                                  "candidates": len(s["candidates"])} for s in searched],
                    "unsupported": unsupported(searched),
                    "awaiting_schedule": [{"group": g["id"], "provisions": g["provisions"], "flags": g["flags"],
                                           "tool": g.get("tool", "schedule")}
                                          for g in t["groups"] if g["eligible"] and not g["covered_by"]],
                    "not_searched": [s["id"] for s in schs if s["id"] in disc.get("not_searched", [])],
                    "over_budget": [o for o in disc.get("over_budget", []) if o["act"] == act],
                    "single_provision_groups": sum(1 for g in t["groups"] if not g["eligible"])}
            row["techniques"]["threshold_grid"] = grid
            row["techniques"]["finite_case"] = {
                "searched": [{"schedule": s["id"], "features": s["features"]} for s in searched if s["features"]],
                "leads": t["leads"]["finite_case"]}
            d = defs["acts"].get(act, {"definitions": 0, "circles": {}, "questions": []})
            row["techniques"]["definition_defect"] = {"searched": True, "definitions": d["definitions"],
                                                      "circles": d["circles"], "questions": len(d["questions"])}
            row["techniques"]["joint_compliance"] = {"pilots": joint["acts"].get(act, []),
                                                     "leads": t["leads"]["joint_compliance"]}
            row["techniques"]["dead_rule"] = {"leads": len(t["leads"]["dead_rule"]), "by": "reading"}
            for k, why in AGENT_TECHNIQUES.items():
                row["techniques"][k] = {"by": "reading", "note": why}
            outcomes.append(row)
            for s in searched:
                for c in s["candidates"]:
                    cands.append({"key": f"{act}|discovery|{s['id']}|{' + '.join(c['pair'])}", "source": "discovery",
                                  "act": act, "schedule": s["id"], "provisions": c["pair"], "verdict": c["verdict"],
                                  "witness": c["witness"], "lean": c["lean"],
                                  "duplicate_of": [f"{d['id']} ({d['status']})" if isinstance(d, dict) else d
                                                   for d in c["duplicate_of"]],
                                  "status": "duplicate" if c["duplicate_of"] else
                                            ("settled" if c["verdict"] == "settled" else "review")})
            for q in d["questions"]:
                cands.append({"key": f"{act}|definitions|{' + '.join(q['provisions'])}|{q['class']}",
                              "source": "definitions", "act": act, "provisions": q["provisions"], "class": q["class"],
                              "terms": q["terms"], "related": q["related"],
                              "status": "related" if q["related"] else "review"})
            for lead in t["leads"]["dead_rule"]:
                cands.append({"key": f"{act}|dead_rule|{lead['provision']}|{lead['lower']} / {lead['upper']}",
                              "source": "triage", "act": act, "provisions": [lead["provision"]], "words": lead["words"],
                              "status": "review"})
        seen, unique = set(), []
        for c in sorted(cands, key=lambda c: c["key"]):
            if c["key"] not in seen:
                seen.add(c["key"])
                unique.append(c)
        files = {
            self.dir / "outcomes.jsonl": "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in outcomes),
            self.dir / "candidates.json": dump({"batch": self.spec["id"], "issue": self.spec["issue"],
                                                 "note": "raw leads for a session to reread; none is a finding",
                                                 "candidates": unique}),
        }
        files[self.dir / "REPORT.md"] = self.report(sel, outcomes, unique, disc, defs)
        return files

    def report(self, sel: dict, outcomes: list[dict], cands: list[dict], disc: dict, defs: dict) -> str:
        sp = self.spec
        st = self.state["steps"]
        L = [f"# Bulk batch {sp['id']} ({sp['issue']})", "",
             f"{sp.get('title', '')}".strip(), "",
             "Generated by `python3 scripts/bulk/batch.py run` from `batch.json` and the step outputs in `steps/`; do not",
             "edit. Raw leads are in `candidates.json`; none is a finding until a session rereads the articles and adds",
             "it to `findings/findings.json` (`docs/method.md`). The acts' fingerprints are those of the scope's first",
             "resolution (`steps/select.json`); `check` warns when an act has changed since.", "",
             "## Runtime (last run of each step)", "", "| Step | Seconds |", "|---|---:|"]
        for k in ("select", "triage", "discovery", "definitions", "joint"):
            if k in st:
                L.append(f"| {k} | {st[k].get('runtime_s', 0)} |")
        tri = [o for o in outcomes if "threshold_grid" in o["techniques"]]
        n_groups = sum(len(o["techniques"]["threshold_grid"]["awaiting_schedule"]) for o in tri)
        n_sched = sum(1 for o in tri for a in o["techniques"]["threshold_grid"]["awaiting_schedule"]
                      if a["tool"] == "schedule")
        L += ["", "## Coverage by technique", "",
              f"Acts: {len(outcomes)} ({len(tri)} with extracted norms).", "",
              "| Technique | Done by the batch | Left |", "|---|---|---|",
              f"| threshold_grid | {sum(len(o['techniques']['threshold_grid']['searched']) for o in tri)} schedules searched "
              f"(fresh Lean search) | {n_groups} eligible groups without a schedule ({n_sched} a schedule can take now, "
              f"{n_groups - n_sched} whose units run.py does not take yet); "
              f"{sum(len(o['techniques']['threshold_grid']['unsupported']) for o in tri)} provisions unsupported; "
              f"{len(disc.get('over_budget', []))} over budget |",
              f"| finite_case | {sum(len(o['techniques']['finite_case']['searched']) for o in tri)} schedules with features "
              f"| {sum(len(o['techniques']['finite_case']['leads']) for o in tri)} category leads (reading or a schedule) |",
              f"| definition_defect | definitions.py over {len(tri)} acts: "
              f"{sum(o['techniques']['definition_defect']['definitions'] for o in tri)} definitions | "
              f"{sum(o['techniques']['definition_defect']['questions'] for o in tri)} questions to read |",
              f"| joint_compliance | {sum(len(o['techniques']['joint_compliance']['pilots']) for o in tri)} pilot results "
              f"| {sum(len(o['techniques']['joint_compliance']['leads']) for o in tri)} composition leads (experimental; "
              f"by hand) |",
              f"| dead_rule | {sum(o['techniques']['dead_rule']['leads'] for o in tri)} bound-order leads | the reading |",
              "| semantic, impossible_duty, gap, temporal_scope | nothing (no tool) | the reading |", "",
              f"Command: `{disc.get('command', '')}`.", "",
              "## Acts", "",
              "| Act | Domain | Schedules searched | Unsupported | Awaiting schedule | Definitions (questions) | Joint pilot | Leads |",
              "|---|---|---:|---:|---:|---:|---|---:|"]
        for o in outcomes:
            if "threshold_grid" not in o["techniques"]:
                L.append(f"| {o['act']} | {o['domain'] or '—'} | blocked: no norms | | | | | |")
                continue
            g, d = o["techniques"]["threshold_grid"], o["techniques"]["definition_defect"]
            j = o["techniques"]["joint_compliance"]["pilots"]
            n = sum(1 for c in cands if c["act"] == o["act"])
            L.append(f"| {o['act']} | {o['domain']} | {len(g['searched'])} | {len(g['unsupported'])} | "
                     f"{len(g['awaiting_schedule'])} | {d['definitions']} ({d['questions']}) | "
                     f"{', '.join(p['issue'] for p in j) or '—'} | {n} |")
        L += ["", "## Schedules searched", "", "| Schedule | Act | Provisions | Overlaps (text) | Raw collisions |",
              "|---|---|---|---|---:|"]
        for s in disc.get("schedules", []):
            ov = ", ".join(sorted({v["overlaps"] for v in s["variants"] if v["kind"] == "text"})) or "—"
            L.append(f"| `{s['id']}` | {s['act']} | {', '.join(s['provisions'])} | {ov} | {len(s['candidates'])} |")
        by_status: dict[str, int] = {}
        for c in cands:
            by_status[c["status"]] = by_status.get(c["status"], 0) + 1
        L += ["", "## Leads (`candidates.json`)", "",
              ", ".join(f"{k}: {v}" for k, v in sorted(by_status.items())) or "none", "",
              "| Source | Act | Provisions | Status | What |", "|---|---|---|---|---|"]
        for c in cands:
            what = (c.get("verdict") or c.get("class") or c.get("words", ""))[:80]
            dup = ", ".join(c.get("duplicate_of") or c.get("related") or [])
            L.append(f"| {c['source']} | {c['act']} | {', '.join(c['provisions'])} | {c['status']}"
                     f"{' (' + dup + ')' if dup else ''} | {what} |")
        L += ["", "## Awaiting a schedule (eligible triage groups no schedule covers)", ""]
        for o in tri:
            aw = o["techniques"]["threshold_grid"]["awaiting_schedule"]
            if aw:
                L.append(f"- {o['act']}: " + "; ".join(f"{a['group']} ({len(a['provisions'])}"
                                                       f"{', counted unit' if a['tool'] == 'counted_unit' else ''})"
                                                       for a in aw))
        return "\n".join(L) + "\n"

    # ------------------------------------------------------------ record draft

    def record_draft(self) -> dict:
        sys.path.insert(0, str(self.root / "scripts/screening"))
        import check as C  # scripts/screening/check.py
        outcomes = [json.loads(line) for line in (self.dir / "outcomes.jsonl").read_text(encoding="utf8").splitlines()
                    if line.strip()]
        disc = read_json(self.steps / "discovery.json", {"schedules": []})
        defs = read_json(self.steps / "definitions.json", {"acts": {}, "command": ""})
        acts = [o["act"] for o in outcomes if o["norms"]]
        rec = {"issue": self.spec["issue"], "kind": "discovery", "title": self.spec.get("title", ""),
               "date": "YYYY-MM-DD", "acts": [], "techniques": {}}
        for a in acts:
            d = self.root / "corpus" / a
            rec["acts"].append({"dir": a, "fingerprint": C.fingerprint(d), "coverage": C.coverage_counts(d, self.root)})
        grid = []
        for s in disc["schedules"]:
            if s["act"] not in acts:
                continue
            ev = [f"scripts/discovery/schedules/{s['id']}.json", s["module"].replace(".", "/") + ".lean"]
            grid.append({"state": "found" if s["candidates"] else "searched_no_defect", "acts": [s["act"]],
                         "provisions": s["provisions"], "evidence": ev, "command": [disc["command"]],
                         "note": "TODO: the fresh search's result, and each raw collision reread", "related": []})
            uns = [o for o in s["outside"] if o["status"] == "unsupported"]
            if uns:
                grid.append({"state": "unsupported", "acts": [s["act"]],
                             "provisions": [f"{o['provision']} ({o['why']})" for o in uns],
                             "evidence": ev[:1], "note": "in the schedule's `outside`; not searched"})
        for o in outcomes:
            aw = o["techniques"].get("threshold_grid", {}).get("awaiting_schedule", [])
            if aw:
                grid.append({"state": "deferred", "acts": [o["act"]], "issue": "MH-???",
                             "provisions": [f"{a['group']}: {', '.join(a['provisions'])}" for a in aw],
                             "note": "eligible triage groups with no schedule yet (documentation/bulk/<id>/outcomes.jsonl)"})
        rec["techniques"]["threshold_grid"] = grid or [{"state": "todo", "note": "TODO"}]
        rec["techniques"]["finite_case"] = [{"state": "todo", "note": "TODO: schedules with features, category leads"}]
        rec["techniques"]["definition_defect"] = [{"state": "searched_no_defect", "provisions": ["every definition"],
                                                   "whole_act": True, "command": [defs["command"]],
                                                   "note": "TODO: how each question was answered"}]
        for k in ("semantic", "dead_rule", "impossible_duty", "gap", "temporal_scope", "joint_compliance"):
            rec["techniques"][k] = [{"state": "todo", "note": "TODO"}]
        return rec


def unsupported(schedules: list[dict]) -> list[dict]:
    """The `outside` provisions of the schedules marked unsupported, once per provision (two schedules of one article
    list the same paragraphs), with the schedules that list them."""
    out: dict[str, dict] = {}
    for s in schedules:
        for o in s["outside"]:
            if o["status"] == "unsupported":
                e = out.setdefault(o["provision"], {"provision": o["provision"], "why": o["why"], "schedules": []})
                e["schedules"].append(s["id"])
    return [out[k] for k in sorted(out, key=T._citekey)]


def grid_points(sch: dict) -> int:
    """Points of one threshold grid of a schedule: per measure, 0 and each threshold named for it (and the next
    value of each), multiplied; an upper estimate of what Lean builds per feature assignment."""
    per: dict[str, set] = {}
    for r in sch.get("rules", []):
        for alt in [r, *r.get("or", [])]:
            for atom in alt.get("when", []):
                if isinstance(atom, list) and len(atom) >= 3:
                    per.setdefault(atom[1], set()).add(atom[2])
    n = 1
    for m in sch.get("measures", []):
        n *= 1 + 2 * len(per.get(m["field"], ()))
    return n


def run_batch(directory: Path, force: bool = False, reselect: bool = False, search: bool = True,
              root: Path = ROOT) -> Batch:
    b = Batch(directory, root)
    if force:
        b.state["steps"] = {}
    acts = b.select(reselect or force)
    b.triage(acts)
    with_norms = [a for a in acts if a["norms"]]
    b.discovery(with_norms, search, resume=not force)
    b.definitions(acts)
    b.joint(acts)
    state_changed = b.save_state()  # first: the report shows the runtimes it holds
    changed = [p for p, t in b.consolidate().items() if write_if_changed(p, t)]
    b.log.append("outputs: " + (", ".join(rel(p, b.dir) for p in changed) if changed or state_changed
                                else "unchanged (nothing to do)"))
    return b


def check_batch(directory: Path, root: Path = ROOT) -> tuple[list[str], list[str]]:
    """(errors, warnings): the consolidated outputs equal what the stored step outputs give; acts changed since the
    scope was resolved are warnings (the batch describes an earlier text)."""
    b = Batch(directory, root)
    errors, warnings = [], []
    for p, t in b.consolidate().items():
        if not p.exists() or p.read_text(encoding="utf8") != t:
            errors.append(f"{rel(p, root)} is not what the stored steps give (run scripts/bulk/batch.py run)")
    for a in read_json(b.steps / "select.json")["acts"]:
        d = root / "corpus" / a["act"]
        if not d.exists():
            errors.append(f"{rel(b.dir, root)}: act {a['act']} is no longer in corpus/")
        elif T.fingerprint(d) != a["fingerprint"]:
            warnings.append(f"{rel(b.dir, root)}: {a['act']} changed since the batch resolved its scope (stale)")
    return errors, warnings


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["run", "check", "record"])
    ap.add_argument("batch", nargs="?", type=Path)
    ap.add_argument("--all", action="store_true", help="check: every batch under documentation/bulk/")
    ap.add_argument("--force", action="store_true", help="run: redo every step")
    ap.add_argument("--reselect", action="store_true", help="run: resolve the scope again")
    ap.add_argument("--no-search", action="store_true", help="run: do not call Lean (unsearched schedules are listed)")
    args = ap.parse_args(argv)
    if args.command == "check":
        dirs = sorted(p.parent for p in BULK.glob("*/batch.json")) if args.all else [args.batch]
        errs, warns = [], []
        for d in dirs:
            e, w = check_batch(d)
            errs += e
            warns += w
        for w in warns:
            print(f"warning: {w}")
        if errs:
            print("\n".join(errs))
            return 1
        print(f"bulk: {len(dirs)} batch(es) current" + (f", {len(warns)} stale act(s)" if warns else ""))
        return 0
    if not args.batch:
        ap.error("name the batch directory")
    if args.command == "record":
        print(dump(Batch(args.batch).record_draft()), end="")
        return 0
    t0 = time.monotonic()
    b = run_batch(args.batch, args.force, args.reselect, not args.no_search)
    print("\n".join(b.log))
    print(f"total {round(time.monotonic() - t0, 1)} s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
