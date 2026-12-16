#!/usr/bin/env python3
"""MH-355 (Lexifina 9): deterministic discovery on structured fee and threshold schedules.

    python3 scripts/discovery/run.py --check     # validate evidence, regenerate the Lean modules and
                                                 # the reports from the stored answers, fail on a diff
    python3 scripts/discovery/run.py --search    # also ask Lean for the answers again (needs `lake build`)
    python3 scripts/discovery/run.py --search --time   # and measure the search and each module

A schedule (`scripts/discovery/schedules/<id>.json`) is written by hand from the corpus text: measures,
rules (a conjunction of `[op, measure, threshold]` with `op` in lt/le/gt/ge/eq, and a fixed outcome),
the domain a gap is searched in, and what the grid cannot take (`outside`). Nothing is parsed from
English or from the `action` strings of norms.jsonl. Every field is linked to evidence, and `validate`
checks the link against `corpus/` mechanically: each quote is verbatim in the cited article (and
paragraph and item); each threshold and each amount appears in the rule's quote as a KM amount in the
measure's unit; the words just before the threshold give the rule's endpoint (do/od/manja od/veća od/
jednaka ili …, negated by 'nije'); an enum outcome's label is in the quote. Rules a control alters say
so (`altered`) and skip only the endpoint check.

The search is Lean's own: the schedule is written as a probe file (outside `BihLaw/`, which may hold
no `#eval`) whose `#eval`s print the answers of `BihLaw.Threshold.checkOverlaps`/`checkGaps` and of the
probes of `BihLaw.Discovery.Core` (rule reachable, one condition implied by another). The answers are
stored in `scripts/discovery/answers.json`; the generated module `BihLaw/Discovery/<Module>.lean`
states each as a theorem proved by `decide`, so `lake build` fails if one is wrong. For each raw
collision the module also proves the priority verdict on the BiH norms: `GenuineConflictAt` at the
grid point (crossing conditions, one act) or `Settled` (one condition strictly narrower). Raw
collisions are compared with findings/findings.json (duplicates) and exported as finding drafts in
`documentation/discovery/mh-355-candidates.json`; none is written into findings.json by this script.
"""
import argparse
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCHEDULES = ROOT / "scripts/discovery/schedules"
ANSWERS = ROOT / "scripts/discovery/answers.json"
RESULTS = ROOT / "documentation/discovery/mh-355-results.json"
CANDIDATES = ROOT / "documentation/discovery/mh-355-candidates.json"
LEAN_DIR = ROOT / "BihLaw/Discovery"
PROBE_DIR = ROOT / ".lake/discovery"
ISSUE = "MH-355"
FOUND_AT = "2026-12-16"

OPS = {"lt", "le", "gt", "ge", "eq"}
UNIT_FACTOR = {"KM": 100, "fening": 1}  # fening in one unit of the measure

# ---------------------------------------------------------------- corpus and evidence


def load_schedules(directory: Path = SCHEDULES) -> list[dict]:
    return [json.loads(p.read_text(encoding="utf8")) for p in sorted(directory.glob("*.json"))]


def norm_ws(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def articles(act_dir: str, root: Path = ROOT) -> dict:
    out = {}
    for line in (root / "corpus" / act_dir / "articles.jsonl").read_text(encoding="utf8").splitlines():
        if line.strip():
            a = json.loads(line)
            out[a["article"]] = a["paragraphs"]
    return out


CITE = re.compile(r"^(čl\. [0-9]+[a-z]?)(?: st\. ([0-9]+))?(?: tač\. ([a-zčćšđž]+))?$")


def locate(arts: dict, cite: str) -> str | None:
    """The text of an article, paragraph (`st.`) or list item (`tač.`), or None if it does not exist."""
    m = CITE.match(cite)
    if not m or m.group(1) not in arts:
        return None
    paras = arts[m.group(1)]
    if not m.group(2):
        return " ".join(paras)
    start = next((i for i, p in enumerate(paras) if p.startswith(f"({m.group(2)})")), None)
    if start is None:
        return None
    block = [paras[start]]
    for p in paras[start + 1:]:
        if re.match(r"^\(\d+\)", p):
            break
        block.append(p)
    if not m.group(3):
        return " ".join(block)
    lines = [ln.strip() for p in block for ln in p.split("\n")]
    return next((ln for ln in lines if ln.startswith(f"{m.group(3)})")), None)


KM = re.compile(r"(\d{1,3}(?:\.\d{3})*),(\d{2}) KM")


def km_amounts(text: str) -> list[tuple[int, int]]:
    """Each KM amount in the text: (value in fening, start offset)."""
    return [(int(m.group(1).replace(".", "")) * 100 + int(m.group(2)), m.start()) for m in KM.finditer(text)]


INVERT = {"ge": "lt", "gt": "le", "lt": "ge", "le": "gt", "eq": None}


def endpoint(before: str) -> str | None:
    """The endpoint the words just before an amount give, or None if they give none we know."""
    w = norm_ws(before.lower())
    w = re.sub(r"\b(u iznosu|iznosa|iznosu) (većem|veći|veća|manjem|manji|manja) od$", r"\2 od", w)
    stripped = re.sub(r"\s*\b(u )?(iznosa|iznosu) od$", "", w)
    if stripped != w and re.search(r"(veća|većem|veći|više|prelazi|manja|manjem|manji|niža|ispod)( od)?$", stripped):
        w = stripped
    pats = [("ge", r"jednaka ili veća od$|jednak ili veći od$|i više od$"),
            ("le", r"jednaka ili manja od$|jednak ili manji od$"),
            ("gt", r"(veća|većem|veći|više|prelazi)( od)?$"),
            ("lt", r"(manja|manjem|manji|niža|ispod)( od)?$"),
            ("ge", r"(^|\s)od$"),
            ("le", r"(^|\s)do$")]
    for op, pat in pats:
        m = re.search(pat, w)
        if m:
            negated = re.search(r"\bnije( jednaka ili)?( jednak ili)? ?$", w[:m.start()].strip() + " ") is not None
            return INVERT[op] if negated else op
    return None


def to_fening(k: int, unit: str) -> int:
    return k * UNIT_FACTOR[unit]


def check_rule(rule: dict, arts: dict, units: dict, outcome: dict, label: str) -> list[str]:
    problems = []
    text = locate(arts, rule["cite"])
    if text is None:
        return [f"{label}: {rule['cite']} not found in the corpus"]
    q = rule["evidence"]
    if norm_ws(q) not in norm_ws(text):
        problems.append(f"{label}: evidence is not verbatim in {rule['cite']}")
    amounts = km_amounts(q)
    for op, measure, k in rule["when"]:
        if op not in OPS:
            problems.append(f"{label}: unknown endpoint {op}")
            continue
        if measure not in units:
            problems.append(f"{label}: undeclared measure {measure}")
            continue
        f = to_fening(k, units[measure])
        hits = [pos for v, pos in amounts if v == f]
        if not hits:
            problems.append(f"{label}: threshold {k} {units[measure]} is not an amount of the quote")
        elif not rule.get("altered") and not any(endpoint(q[:pos][-60:]) == op for pos in hits):
            got = sorted({str(endpoint(q[:pos][-60:])) for pos in hits})
            problems.append(f"{label}: endpoint {op} for {k} {units[measure]} not what the words say ({', '.join(got)})")
    if outcome["kind"] == "amount":
        if not any(v == rule["out"] for v, _ in amounts):
            problems.append(f"{label}: outcome {rule['out']} fening is not an amount of the quote")
    else:
        labels = {v["ctor"]: v["label"] for v in outcome["values"]}
        if rule["out"] not in labels:
            problems.append(f"{label}: outcome {rule['out']} is not a declared value")
        elif labels[rule["out"]] not in q:
            problems.append(f"{label}: outcome label '{labels[rule['out']]}' is not in the quote")
    return problems


def norms_index(act_dir: str, root: Path = ROOT) -> dict:
    out = {}
    for line in (root / "corpus" / act_dir / "norms.jsonl").read_text(encoding="utf8").splitlines():
        if line.strip():
            n = json.loads(line)
            out[n["id"]] = n
    return out


def validate(sch: dict, root: Path = ROOT) -> list[str]:
    """Every link between the schedule and the corpus, checked mechanically."""
    problems = []
    arts = articles(sch["act_dir"], root)
    meta = json.loads((root / "corpus" / sch["act_dir"] / "meta.json").read_text(encoding="utf8"))
    for key in ("act", "jurisdiction", "rank", "gazette"):
        want = meta["title"] if key == "act" else meta[key]
        if sch[key] != want:
            problems.append(f"{sch['id']}: {key} '{sch[key]}' differs from meta.json '{want}'")
    norms = norms_index(sch["act_dir"], root)
    evid = [m["evidence"] for m in sch["measures"]] + [o for o in sch.get("outside", [])]
    if sch.get("domain"):
        evid.append(sch["domain"]["evidence"])
    elif not sch.get("no_domain_why"):
        problems.append(f"{sch['id']}: no domain and no no_domain_why")
    for e in evid:
        text = locate(arts, e["article"])
        if text is None:
            problems.append(f"{sch['id']}: {e['article']} not found in the corpus")
        elif norm_ws(e["quote"]) not in norm_ws(text):
            problems.append(f"{sch['id']}: quote for {e['article']} is not verbatim")
    fields = [m["field"] for m in sch["measures"]]
    if len(set(fields)) != len(fields):
        problems.append(f"{sch['id']}: duplicate measure field")
    for k in sch.get("constraints", []):
        if k["left"] not in fields or k["right"] not in fields or k["op"] not in OPS:
            problems.append(f"{sch['id']}: constraint {k} names an undeclared measure or endpoint")
    variants = [("text", None, sch["rules"])] + [(v["name"], v, v["rules"]) for v in sch.get("variants", [])]
    for name, v, rules in variants:
        unit = v.get("unit") if v else None
        units = {m["field"]: unit or m["unit"] for m in sch["measures"]}
        cites = [r["cite"] for r in rules]
        if len(set(cites)) != len(cites):
            problems.append(f"{sch['id']}/{name}: two rules with one citation")
        for r in rules:
            label = f"{sch['id']}/{name} {r['cite']}"
            if r.get("altered") and not (v and v["kind"] == "control"):
                problems.append(f"{label}: only a control may alter a rule")
            n = norms.get(r.get("norm", ""))
            if n is None:
                problems.append(f"{label}: norm {r.get('norm')} not in norms.jsonl")
            elif not r["cite"].startswith(n["article"]) or norm_ws(r["evidence"])[:40] not in norm_ws(n["quote"]) + " " + norm_ws(locate(arts, r["cite"]) or ""):
                problems.append(f"{label}: norm {r['norm']} is not this provision")
            if '"' in r["cite"] or "\\" in r["cite"]:
                problems.append(f"{label}: citation may not hold quotes or backslashes")
            problems += check_rule(r, arts, units, sch["outcome"], label)
    for k in sch.get("known", []):
        if not all(c in cites_of(sch) for c in k["pair"]):
            problems.append(f"{sch['id']}: known pair {k['pair']} not among the rules")
    return problems


def cites_of(sch: dict) -> list[str]:
    return [r["cite"] for r in sch["rules"]]

# ---------------------------------------------------------------- Lean text


def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def cond(when: list, fields: list[str], unit: str | dict) -> str:
    atoms = []
    for op, measure, k in when:
        i = fields.index(measure)
        u = unit[measure] if isinstance(unit, dict) else unit
        atoms.append(f"(.atom (.cmp {i} .{op} {k} {lean_str(u)}))")
    if not atoms:
        return ".always"
    out = atoms[-1]
    for a in reversed(atoms[:-1]):
        out = f"(.and {a} {out})"
    return out


def out_lean(sch: dict, o) -> str:
    return str(o) if sch["outcome"]["kind"] == "amount" else f"Outcome.{o}"


def ident(cite: str) -> str:
    """A Lean identifier for a citation: 'čl. 108 st. 1 tač. f' -> 'c108_1_f'."""
    m = CITE.match(cite)
    parts = [m.group(1)[4:]] + [g for g in m.groups()[1:] if g]
    tr = str.maketrans("čćšđž", "ccsdz")
    return "c" + "_".join(p.translate(tr) for p in parts)


def variant_list(sch: dict) -> list[tuple[str, dict | None, list]]:
    return [("text", None, sch["rules"])] + [(v["name"], v, v["rules"]) for v in sch.get("variants", [])]


def defs_text(sch: dict) -> str:
    """Definitions shared by the probe and the module: source, outcome type, measures, schedules."""
    fields = [m["field"] for m in sch["measures"]]
    oc = sch["outcome"]
    out_ty = "Nat" if oc["kind"] == "amount" else "Outcome"
    lines = [f"/-- The source of a provision of the {sch['act']} ({sch['gazette']}). -/",
             "def src (article : String) : Source :=",
             f"  {{ jurisdiction := .{sch['jurisdiction']}, rank := .{sch['rank']}, act := {lean_str(sch['act'])},",
             f"    gazette := {lean_str(sch['gazette'])}, article }}", ""]
    if oc["kind"] == "enum":
        lines += [f"/-- {oc['doc']}. -/", "inductive Outcome where"]
        for v in oc["values"]:
            lines.append(f"  /-- {v['label']} -/")
            lines.append(f"  | {v['ctor']}")
        lines += ["  deriving DecidableEq, Repr", ""]
    for name, v, rules in variant_list(sch):
        unit = (v or {}).get("unit")
        units = {m["field"]: unit or m["unit"] for m in sch["measures"]}
        doc = "the provisions as written" if v is None else f"{v['kind']}: {v['doc']}"
        lines += [f"namespace {name.capitalize()}", "", f"/-! {doc[0].upper() + doc[1:]}. -/", ""]
        ms = ", ".join(f"{{ name := {lean_str(m['name'])}, unit := {lean_str(units[m['field']])} }}"
                       for m in sch["measures"])
        lines += [f"def measures : List Measure := [{ms}]", ""]
        for r in rules:
            note = f" ({r['altered']})" if r.get("altered") else ""
            lines += [f"/-- {r['cite']}{note}: \"{r['evidence']}\" -/",
                      f"def {ident(r['cite'])} : Condition := {cond(r['when'], fields, units)}"]
        lines += ["", f"def rules : List (Rule {out_ty}) :="]
        items = [f"⟨{lean_str(r['cite'])}, {ident(r['cite'])}, .fixed {out_lean(sch, r['out'])}⟩" for r in rules]
        lines += ["  [" + ",\n   ".join(items) + "]", ""]
        lines += [f"def schedule : Schedule {out_ty} :=",
                  f"  {{ measures := measures, rules := rules, clash := (Outcomes.exact {out_ty}).clash }}", ""]
        if sch.get("domain"):
            lines += [f"/-- The domain a gap is searched in: {sch['domain']['doc']}. -/",
                      f"def domain : Condition := {cond(sch['domain']['when'], fields, units)}", ""]
        lines += [f"end {name.capitalize()}", ""]
    return "\n".join(lines)


def probe_text(sch: dict) -> str:
    ns = f"BihLaw.DiscoveryProbe.{sch['module']}"
    lines = ["import BihLaw.Discovery.Core", "", f"namespace {ns}", "",
             "open BihLaw.Threshold BihLaw.Discovery", "", defs_text(sch)]
    for name, _, rules in variant_list(sch):
        V = name.capitalize()
        lines.append(f'#eval IO.println ("ANSWER {name} overlaps " ++ overlapsJson (checkOverlaps {V}.schedule))')
        if sch.get("domain"):
            lines.append(f'#eval IO.println ("ANSWER {name} gaps " ++ gapsJson (checkGaps {V}.schedule {V}.domain))')
        for r in rules:
            c = ident(r["cite"])
            lines.append(f'#eval IO.println ("ANSWER {name} reach {c} " ++ gapsJson (checkGaps (probe {V}.measures []) {V}.{c}))')
        for a in rules:
            for b in rules:
                if a is not b:
                    ca, cb = ident(a["cite"]), ident(b["cite"])
                    lines.append(f'#eval IO.println ("ANSWER {name} incl {ca} {cb} " ++ '
                                 f'gapsJson (checkGaps (probe {V}.measures [{V}.{cb}]) {V}.{ca}))')
    lines += ["", f"end {ns}", ""]
    return "\n".join(lines)


def lake_env() -> dict:
    return dict(os.environ, PATH=str(Path.home() / ".elan/bin") + os.pathsep + os.environ.get("PATH", ""))


def run_lean(path: Path, timed: bool = False) -> tuple[str, dict]:
    cmd = ["lake", "env", "lean", str(path)]
    if timed:
        cmd = ["/usr/bin/time", "-f", "DISCOVERY %e %M"] + cmd
    t0 = time.monotonic()
    proc = subprocess.run(cmd, cwd=ROOT, env=lake_env(), capture_output=True, text=True)
    wall = time.monotonic() - t0
    if proc.returncode != 0:
        raise SystemExit(f"lean failed on {path}:\n{proc.stdout}\n{proc.stderr}")
    m = re.search(r"DISCOVERY ([\d.]+) (\d+)", proc.stderr)
    cost = {"wall_s": float(m.group(1)) if m else round(wall, 2),
            "peak_rss_mb": round(int(m.group(2)) / 1024) if m else None}
    return proc.stdout, cost


def search(sch: dict, timed: bool = False) -> tuple[dict, dict]:
    """Ask Lean for every answer of the schedule (overlaps, gaps, reachability, inclusions)."""
    PROBE_DIR.mkdir(parents=True, exist_ok=True)
    path = PROBE_DIR / f"{sch['module']}Probe.lean"
    path.write_text(probe_text(sch), encoding="utf8")
    out, cost = run_lean(path, timed)
    ans: dict = {}
    for line in out.splitlines():
        if not line.startswith("ANSWER "):
            continue
        parts = line.split(" ", 3)
        variant, what, rest = parts[1], parts[2], parts[3]
        v = ans.setdefault(variant, {"reach": {}, "incl": {}})
        if what in ("overlaps", "gaps"):
            v[what] = json.loads(rest)
        elif what == "reach":
            c, js = rest.split(" ", 1)
            v["reach"][c] = json.loads(js)
        elif what == "incl":
            a, b, js = rest.split(" ", 2)
            v["incl"][f"{a} {b}"] = json.loads(js)
    return ans, cost

# ---------------------------------------------------------------- analysis


def lean_list_found(entries: list) -> str:
    return "[" + ",\n      ".join(f"([{', '.join(map(str, e[0]))}], {lean_str(e[1])}, {lean_str(e[2])})" for e in entries) + "]"


def lean_points(points: list) -> str:
    return "[" + ", ".join("[" + ", ".join(map(str, p)) + "]" for p in points) + "]"


def lean_gaps(g: dict) -> str:
    return ".none" if g["result"] == "none" else f".found {lean_points(g['points'])}"


def collisions(sch: dict, answers: dict, variant: str) -> list[dict]:
    """Raw collisions of a variant as unordered pairs, each with its first grid point and the verdict
    of the priority layer (both rules of one act and rank: only specialis can settle)."""
    a = answers[variant]
    if a["overlaps"]["result"] != "found":
        return []
    rules = {r["cite"]: r for r in dict((n, rs) for n, _, rs in variant_list(sch))[variant]}
    seen, out = set(), []
    for point, c1, c2 in a["overlaps"]["entries"]:
        key = tuple(sorted((c1, c2), key=list(rules).index))
        if key in seen:
            continue
        seen.add(key)
        x, y = key
        ix, iy = ident(x), ident(y)
        xy, yx = a["incl"][f"{ix} {iy}"], a["incl"][f"{iy} {ix}"]
        if xy["result"] == "none" and yx["result"] == "found":
            verdict, special = "settled", x
        elif yx["result"] == "none" and xy["result"] == "found":
            verdict, special = "settled", y
        elif xy["result"] == "found" and yx["result"] == "found":
            verdict, special = "genuine", None
        else:
            verdict, special = "same_conditions", None
        c = {"pair": [x, y], "witness": point, "verdict": verdict, "more_specific": special,
             "x_not_y": xy.get("points", [None])[0], "y_not_x": yx.get("points", [None])[0]}
        c["constraints_broken"] = [f"{k}: {v}" for k in ("witness", "x_not_y", "y_not_x") if c[k]
                                   for v in broken_constraints(sch, c[k])]
        out.append(c)
    return out


CMP = {"lt": lambda a, b: a < b, "le": lambda a, b: a <= b, "gt": lambda a, b: a > b,
       "ge": lambda a, b: a >= b, "eq": lambda a, b: a == b}


def broken_constraints(sch: dict, point: list) -> list[str]:
    """The constraints between measures (`constraints`, which the grid cannot take) a point breaks."""
    fields = [m["field"] for m in sch["measures"]]
    val = dict(zip(fields, point))
    return [f"{k['left']} {k['op']} {k['right']}" for k in sch.get("constraints", [])
            if not CMP[k["op"]](val[k["left"]], val[k["right"]])]


def known_findings(root: Path = ROOT) -> list[dict]:
    return json.loads((root / "findings/findings.json").read_text(encoding="utf8"))


def duplicates(sch: dict, pair: list[str], findings: list[dict]) -> list[dict]:
    """Findings of the same act citing both provisions of the pair."""
    out = []
    for f in findings:
        arts = {n["article"] for n in f["norms"] if n["act"] == sch["act"] and n["jurisdiction"] == sch["jurisdiction"]}
        if all(c in arts for c in pair):
            out.append({"id": f["id"], "status": f["status"], "kind": f["kind"]})
    return out


def analyse(schedules: list[dict], answers: dict, findings: list[dict]) -> tuple[dict, list]:
    res = {"issue": ISSUE, "schedules": []}
    cands = []
    for sch in schedules:
        ans = answers[sch["id"]]
        entry = {"id": sch["id"], "title": sch["title"], "module": f"BihLaw.Discovery.{sch['module']}",
                 "rules": len(sch["rules"]), "outside": [{"article": o["article"], "status": o["status"], "why": o["why"]}
                                                         for o in sch.get("outside", [])],
                 "variants": []}
        for name, v, rules in variant_list(sch):
            a = ans[name]
            unreachable = [r["cite"] for r in rules if a["reach"][ident(r["cite"])]["result"] == "none"]
            cols = collisions(sch, ans, name)
            for c in cols:
                c["duplicates"] = duplicates(sch, c["pair"], findings) if v is None else []
            ve = {"name": name, "kind": "text" if v is None else v["kind"],
                  "overlaps": a["overlaps"]["result"], "gaps": a.get("gaps", {}).get("result", "not searched"),
                  "gap_points": a.get("gaps", {}).get("points", []), "unreachable": unreachable,
                  "collisions": cols}
            entry["variants"].append(ve)
            if v is None:
                for c in cols:
                    cands.append(candidate(sch, c))
        known = []
        text = entry["variants"][0]
        for k in sch.get("known", []):
            hit = next((c for c in text["collisions"] if set(c["pair"]) == set(k["pair"])), None)
            known.append({"finding": k["finding"], "role": k["role"], "found": hit is not None,
                          "verdict": hit["verdict"] if hit else None})
        entry["known"] = known
        res["schedules"].append(entry)
    return res, cands


def candidate(sch: dict, c: dict) -> dict:
    rules = {r["cite"]: r for r in sch["rules"]}
    meta = json.loads((ROOT / "corpus" / sch["act_dir"] / "meta.json").read_text(encoding="utf8"))
    x, y = c["pair"]
    w = ", ".join(f"{m['name']} = {v} {m['unit']}" for m, v in zip(sch["measures"], c["witness"]))
    norms = [{"jurisdiction": sch["jurisdiction"], "rank": sch["rank"], "act": sch["act"], "gazette": sch["gazette"],
              "article": cite, "url": meta["source_urls"][0], "quote": rules[cite]["evidence"]} for cite in (x, y)]
    dup = c["duplicates"]
    if c["constraints_broken"]:
        status_note = f"a witness breaks a constraint between measures ({'; '.join(c['constraints_broken'])}): review by hand"
    elif c["verdict"] == "settled":
        status_note = f"settled by lex specialis ({c['more_specific']} is strictly narrower): not a candidate"
    elif c["verdict"] == "genuine":
        status_note = "crossing conditions in one act: no priority rule settles it (GenuineConflictAt proved at the grid point)"
    else:
        status_note = "the two rules have the same conditions: review by hand"
    draft = {"title": f"{sch['title'].split(':')[0]}: {x} and {y} both apply at {w}",
             "kind": "competence" if sch["outcome"].get("type") == "Body" else "duty_conflict",
             "scope": "intra_act", "status": "candidate", "severity": "medium", "norms": norms,
             "explanation": (f"Found by the MH-355 threshold-grid search on {sch['id']}: at {w} both {x} and {y} apply and "
                             f"fix different outcomes. Priority: {status_note}. Readings taken as input: "
                             + " ".join(sch.get("readings", [])) + " Not modelled: "
                             + "; ".join(f"{o['article']} ({o['why']})" for o in sch.get("outside", [])) + "."),
             "found_in": ISSUE, "found_at": FOUND_AT}
    return {"schedule": sch["id"], "pair": c["pair"], "witness": c["witness"], "verdict": c["verdict"],
            "lean": {"module": f"BihLaw.Discovery.{sch['module']}",
                     "theorem": f"BihLaw.Discovery.{sch['module']}.{'genuine' if c['verdict'] == 'genuine' else 'settled'}_{ident(x)}_{ident(y)}"},
            "constraints_broken": c["constraints_broken"], "duplicate_of": dup,
            "new": not dup and c["verdict"] == "genuine" and not c["constraints_broken"], "finding_draft": draft}

# ---------------------------------------------------------------- module


def situation_text(sch: dict) -> list[str]:
    fields = [m["field"] for m in sch["measures"]]
    n = len(fields)
    S = sch["situation"]["name"]
    lines = [f"/-- {sch['situation']['doc']} -/", f"structure {S} where"]
    for m in sch["measures"]:
        lines.append(f"  /-- {m['name']}, in {m['unit']} -/")
        lines.append(f"  {m['field']} : Nat")
    lines += ["  deriving DecidableEq, Repr", ""]
    read = " else ".join(f"if i = {i} then s.{f}" for i, f in enumerate(fields[:-1]))
    read = (read + f" else s.{fields[-1]}") if n > 1 else f"s.{fields[0]}"
    if n == 1:
        proof = ["    have : i = 0 := by simp [Text.measures] at hi; omega", "    subst this; rfl"]
    else:
        alts = " ∨ ".join(f"i = {i}" for i in range(n))
        pats = " | ".join("rfl" for _ in range(n))
        proof = [f"    have : {alts} := by simp [Text.measures] at hi; omega", f"    rcases this with {pats} <;> rfl"]
    lines += [f"/-- The measures of a `{S}`, as the grid reads them (the measures of `Text`). -/",
              f"def reading : Reading {S} where", "  measures := Text.measures",
              f"  read s {'i' if n > 1 else '_'} := {read}",
              f"  build x := ⟨{', '.join(f'x {i}' for i in range(n))}⟩",
              "  read_build x i hi := by"] + proof + [""]
    return lines


def module_text(sch: dict, ans: dict, results_entry: dict) -> str:
    mod = sch["module"]
    oc = sch["outcome"]
    out_ty = "Nat" if oc["kind"] == "amount" else "Outcome"
    S = sch["situation"]["name"]
    hdr = [f"import BihLaw.Discovery.Core", "", "/-!", f"# BihLaw.Discovery.{mod}", "",
           f"**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/{sch['id']}.json` (MH-355); do",
           "not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved by",
           "`decide`, so `lake build` fails if the stored answer is wrong.", "",
           f"{sch['title']}.", "",
           f"* act: {sch['act']}, {sch['gazette']}; jurisdiction `{sch['jurisdiction']}`, rank `{sch['rank']}`;",
           f"  version: {sch['version']}.",
           f"* situation: {sch['situation']['doc']}",
           "* measures: " + "; ".join(f"{m['name']} ({m['unit']}; {m['evidence']['article']}: \"{m['evidence']['quote']}\")"
                                      for m in sch["measures"]) + "."]
    if sch.get("domain"):
        hdr.append(f"* gap domain: {sch['domain']['doc']} ({sch['domain']['evidence']['article']}: \"{sch['domain']['evidence']['quote']}\").")
    else:
        hdr.append(f"* no gap search: {sch['no_domain_why']}.")
    for r in sch.get("readings", []):
        hdr.append(f"* reading: {r}")
    for k in sch.get("constraints", []):
        hdr.append(f"* constraint the grid does not take (checked on every witness by `run.py`): "
                   f"{k['left']} {k['op']} {k['right']}: {k['why']}.")
    for o in sch.get("outside", []):
        hdr.append(f"* not modelled ({o['status']}): {o['article']}, \"{o['quote']}\": {o['why']}.")
    hdr += ["", "A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding",
            "says what the articles say, and certification still needs the independent cross-check.", "-/", "",
            f"namespace BihLaw.Discovery.{mod}", "", "open BihLaw.Threshold BihLaw.Discovery", ""]
    body = [defs_text(sch), "/-! ## Answers -/", ""]
    for name, v, rules in variant_list(sch):
        V = name.capitalize()
        a = ans[name]
        ov = a["overlaps"]
        if ov["result"] == "none":
            body += [f"/-- {V}: no two rules give different outcomes for any value. -/",
                     f"theorem {name}_overlaps : checkOverlaps {V}.schedule = .none := by decide", "",
                     f"theorem {name}_consistent : {V}.schedule.Consistent := Schedule.checkOverlaps_none {name}_overlaps", ""]
        elif ov["result"] == "found":
            body += [f"/-- {V}: raw collisions (grid point, the two rules, each pair in both orders). -/",
                     f"theorem {name}_overlaps : checkOverlaps {V}.schedule =",
                     f"    .found {lean_list_found(ov['entries'])} := by decide", ""]
        else:
            body += [f"-- {V}: overlap check answered {ov['result']} (no result)", ""]
        if sch.get("domain"):
            g = a["gaps"]
            if g["result"] == "none":
                body += [f"/-- {V}: every value of the domain has an outcome. -/",
                         f"theorem {name}_gaps : checkGaps {V}.schedule {V}.domain = .none := by decide", "",
                         f"theorem {name}_complete : {V}.schedule.Complete {V}.domain := Schedule.checkGaps_none {name}_gaps", ""]
            elif g["result"] == "found":
                body += [f"/-- {V}: values of the domain with no outcome. -/",
                         f"theorem {name}_gaps : checkGaps {V}.schedule {V}.domain = {lean_gaps(g)} := by decide", ""]
        for r in rules:
            c = ident(r["cite"])
            g = a["reach"][c]
            if g["result"] == "none":
                body += [f"/-- {V}: {r['cite']} applies to no value. -/",
                         f"theorem {name}_unreachable_{c} : ∀ x, ¬ {V}.{c}.Holds x :=",
                         f"  unreachable_of_none (show checkGaps (probe {V}.measures []) {V}.{c} = .none by decide)", ""]
            elif g["result"] == "found":
                body += [f"theorem {name}_reach_{c} : {V}.{c}.Holds (Logic.vecFun {lean_points([g['points'][0]])[1:-1]}) :=",
                         f"  reachable_of_found (show checkGaps (probe {V}.measures []) {V}.{c} = {lean_gaps(g)} by decide)",
                         "    (List.Mem.head _)", ""]
    cols = results_entry["variants"][0]["collisions"]
    if cols:
        body += ["/-! ## Priority layer on the BiH norms (the provisions as written) -/", ""]
        body += situation_text(sch)
        oarg = f"(Outcomes.exact {out_ty})"
        body += [f"abbrev N := ThresholdNorm {S} {out_ty} {out_ty} {oarg} reading", ""]
        done = set()
        for c in cols:
            for cite in c["pair"]:
                if cite in done:
                    continue
                done.add(cite)
                r = next(r for r in sch["rules"] if r["cite"] == cite)
                body += [f"/-- {cite}, a duty with no exception written elsewhere. -/",
                         f"def n_{ident(cite)} : N := plain {oarg} reading (src {lean_str(cite)}) Text.{ident(cite)} {out_lean(sch, r['out'])}", ""]
            x, y = c["pair"]
            ix, iy = ident(x), ident(y)
            w = "⟨" + ", ".join(map(str, c["witness"])) + "⟩"
            body += [f"theorem collide_{ix}_{iy} : Collide n_{ix}.norm n_{iy}.norm {w} :=",
                     f"  (collide_iff n_{ix} n_{iy} _).2 ⟨by decide, by decide, by decide⟩", ""]
            if c["verdict"] == "genuine":
                p, q = "⟨" + ", ".join(map(str, c["x_not_y"])) + "⟩", "⟨" + ", ".join(map(str, c["y_not_x"])) + "⟩"
                body += [f"/-- Crossing conditions of one act (a situation under {x} only, one under {y} only): no",
                         "priority rule settles the collision. -/",
                         f"theorem genuine_{ix}_{iy} : GenuineConflictAt n_{ix}.norm n_{iy}.norm {w} :=",
                         f"  ⟨collide_{ix}_{iy}, unsettled_within_act_of_incomparable rfl",
                         f"    (not_moreSpecific_of_witness {p} (by decide) (by decide))",
                         f"    (not_moreSpecific_of_witness {q} (by decide) (by decide))",
                         "    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩", ""]
            elif c["verdict"] == "settled":
                sp = c["more_specific"]
                gen = y if sp == x else x
                isp, ige = ident(sp), ident(gen)
                t = c["y_not_x"] if sp == x else c["x_not_y"]
                tt = "⟨" + ", ".join(map(str, t)) + "⟩"
                body += [f"/-- {sp} is strictly narrower than {gen} (one act and rank): settled by *lex specialis*. -/",
                         f"theorem settled_{ix}_{iy} : Settled n_{isp}.norm n_{ige}.norm :=",
                         "  settled_specialis_within_act rfl rfl rfl",
                         f"    (moreSpecific_of_grid (implies_of_none (show checkGaps (probe Text.measures [Text.{ige}]) Text.{isp} = .none by decide))",
                         f"      {tt} (by decide) (by decide))",
                         "    (fun _ h => h) (fun _ h => h) (fun _ h => h)", "",
                         f"theorem not_genuine_{ix}_{iy} : ¬ GenuineConflict n_{ix}.norm n_{iy}.norm :=",
                         f"  BihLaw.Search.not_genuineConflict_of_settled ({'.inl' if sp == x else '.inr'} settled_{ix}_{iy})", ""]
    return "\n".join(hdr + body + [f"end BihLaw.Discovery.{mod}", ""])


def aggregator(schedules: list[dict]) -> str:
    lines = ["import BihLaw.Discovery.Core"] + [f"import BihLaw.Discovery.{s['module']}" for s in schedules]
    lines += ["", "/-!", "# BihLaw.Discovery", "",
              "MH-355 (Lexifina 9): deterministic discovery on structured fee and threshold schedules. The",
              "schedule modules are generated by `scripts/discovery/run.py`; the pilot and its review are in",
              "`documentation/discovery/mh-355.md`. Nothing here is a finding or changes one.", "-/", ""]
    return "\n".join(lines)

# ---------------------------------------------------------------- main


def dump(obj) -> str:
    return json.dumps(obj, ensure_ascii=False, indent=2) + "\n"


def outputs(schedules: list[dict], answers: dict) -> dict[Path, str]:
    res, cands = analyse(schedules, answers, known_findings())
    files = {RESULTS: dump(res), CANDIDATES: dump({"issue": ISSUE, "candidates": cands}),
             LEAN_DIR.parent / "Discovery.lean": aggregator(schedules)}
    for sch, entry in zip(schedules, res["schedules"]):
        files[LEAN_DIR / f"{sch['module']}.lean"] = module_text(sch, answers[sch["id"]], entry)
    return files


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--search", action="store_true", help="ask Lean for the answers again (needs lake build)")
    ap.add_argument("--time", action="store_true", help="with --search: measure the probes and the modules")
    ap.add_argument("--check", action="store_true", help="fail if a generated file differs from the stored one")
    args = ap.parse_args(argv)

    schedules = load_schedules()
    problems = [p for s in schedules for p in validate(s)]
    if problems:
        print("\n".join(problems))
        return 1
    answers = json.loads(ANSWERS.read_text(encoding="utf8")) if ANSWERS.exists() else {}
    costs = {}
    if args.search:
        for s in schedules:
            answers[s["id"]], costs[s["id"]] = search(s, args.time)
        ANSWERS.write_text(dump(answers), encoding="utf8")
    missing = [s["id"] for s in schedules if s["id"] not in answers]
    if missing:
        print(f"no stored answers for {', '.join(missing)}: run with --search")
        return 1
    files = outputs(schedules, answers)
    if args.check:
        stale = [str(p.relative_to(ROOT)) for p, t in files.items() if not p.exists() or p.read_text(encoding="utf8") != t]
        if stale:
            print("stale generated files (run scripts/discovery/run.py):\n  " + "\n  ".join(stale))
            return 1
    else:
        for p, t in files.items():
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(t, encoding="utf8")
    if args.time:
        timing = {"search": costs, "modules": {}}
        for s in schedules:
            _, timing["modules"][s["module"]] = run_lean(LEAN_DIR / f"{s['module']}.lean", True)
        (ROOT / "documentation/discovery/mh-355-cost.json").write_text(dump(timing), encoding="utf8")
    if args.check:
        print("discovery: evidence valid, generated files current")
        return 0
    res = json.loads(files[RESULTS])
    for e in res["schedules"]:
        for v in e["variants"]:
            print(f"{e['id']}/{v['name']} ({v['kind']}): overlaps {v['overlaps']}, gaps {v['gaps']}"
                  + (f" {v['gap_points']}" if v["gap_points"] else "")
                  + (f", unreachable {v['unreachable']}" if v["unreachable"] else "")
                  + "".join(f"\n    collision {c['pair']} at {c['witness']}: {c['verdict']}"
                            + (f", duplicate of {[d['id'] + ' (' + d['status'] + ')' for d in c['duplicates']]}" if c["duplicates"] else "")
                            for c in v["collisions"]))
        for k in e["known"]:
            print(f"  known {k['finding']} ({k['role']}): {'found, ' + k['verdict'] if k['found'] else 'MISSED'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
