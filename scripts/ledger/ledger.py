#!/usr/bin/env python3
"""Per-act analysis coverage ledger (MH-507, Lexifina rollout 2).

  ledger.py                     rebuild documentation/ledger/{ledger.jsonl,SUMMARY.md,outstanding.jsonl}
  ledger.py --check             fail if the stored ledger is not what a rebuild gives, or a source is invalid (CI)
  ledger.py --outstanding [--technique T] [--domain D] [--jurisdiction J] [--status S]
                                print the open work (pending, partial, stale, blocked) as JSON lines
  ledger.py --fingerprint-at REV ACT_DIR …
                                print the fingerprints and version of acts as they were at git revision REV
                                (for a seed entry: the input the pilot ran on)

One row per act in `corpus/` (identity and version from its `meta.json`) and, for each technique, the entries that
say what was done on which provisions and on which input. The ledger is **derived**: it is rebuilt from three
sources, never edited by hand, so a rebuild of unchanged sources gives the same files (idempotent).

1. The applicable-analysis records `documentation/screening/*.json` (MH-506): every candidate search writes one.
   found / searched_no_defect -> `searched`, not_applicable, unsupported, deferred -> `pending` (with the issue).
2. `documentation/ledger/seed.json`: evidence from before the rollout (the Lexifina pilots), each entry with the
   commit its input was read at and the fingerprints of the acts at that commit (`--fingerprint-at`).
3. Facts read from the corpus itself, marked `derived`: an act without `norms.jsonl` is `blocked` for the
   techniques that read norms; units `coverage.py` lists unread or ambiguous are `blocked`; for
   `amendment_regression`, one gazette version and no edit list is `not_applicable`, amendments without an edit
   list `unsupported` (amendment.py cannot rebuild the text before), an edit list `pending`.

Entry states: pending, searched, not_applicable, unsupported, blocked. An entry covers its `provisions` and no more;
unless an entry covers the whole act (`whole_act`), the rest of the act gets a derived `pending` entry, so partial
coverage is always explicit. An entry is **stale** when the act's fingerprint (sha256 of articles.jsonl,
norms.jsonl, coverage.jsonl, as `scripts/screening/check.py`; for text-only techniques with a `text_fingerprint`,
articles.jsonl alone) or its version (meta.json `gazette`) differs from the one the entry was made on. A later
entry that is not pending and not stale supersedes an earlier one of the same act and technique when it covers the
whole act, names the same provisions, or lists the earlier issue in `replaces`. A deferral (pending, with the issue it
is deferred to) is superseded by that issue's own entry, earlier or later, when it is done, not stale, and covers the
whole act or the same provisions.

Status of an act's technique (rollup, most urgent first): `stale` (an entry is stale), `blocked` (every entry
blocked), `pending` (nothing done), `partial` (some done, some pending or blocked), `limited` (done where a tool
or reading could, the rest unsupported), `unsupported`, `not_applicable`, `searched`. Only `searched` and
`not_applicable` are clean. Domains are a derived grouping for summaries (DOMAIN_RULES), not legal metadata.

**This script never searches.** A `searched` entry repeats what a record or seed says was done.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts/screening"))
sys.path.insert(0, str(ROOT / "scripts/corpus"))

import check as screening  # noqa: E402  scripts/screening/check.py

OUT = "documentation/ledger"
SEED = f"{OUT}/seed.json"
LEDGER = f"{OUT}/ledger.jsonl"
SUMMARY = f"{OUT}/SUMMARY.md"
OUTSTANDING = f"{OUT}/outstanding.jsonl"

TECHNIQUES = list(screening.TECHNIQUES) + ["amendment_regression"]
# techniques that read the text alone (articles.jsonl), not norms: not blocked by missing norms
TEXT_ONLY = {"definition_defect", "amendment_regression"}
STATES = ("pending", "searched", "not_applicable", "unsupported", "blocked")
FROM_SCREENING = {"found": "searched", "searched_no_defect": "searched", "not_applicable": "not_applicable",
                  "unsupported": "unsupported", "deferred": "pending"}
STATUSES = ("stale", "blocked", "pending", "partial", "limited", "unsupported", "not_applicable", "searched")
OPEN = {"stale", "blocked", "pending", "partial"}
SEED_FIELDS = {"issue", "date", "commit", "technique", "state", "acts", "provisions", "whole_act", "note", "evidence",
               "command", "findings", "related", "counts", "replaces"}
SEED_ACT_FIELDS = {"dir", "fingerprint", "text_fingerprint", "version", "findings", "related", "counts",
                   "provisions", "whole_act", "state", "note"}
GAZETTE_NO = re.compile(r"\b\d{1,3}/\d{2}\b")

# Derived grouping for summaries, first match on the act's directory name. Not legal metadata: an act may belong to
# several domains; it is listed under the first rule that matches.
DOMAIN_RULES: list[tuple[str, str]] = [
    ("constitutions", r"^ustav-|^statut-|amandmani-na-ustav|deblokira-imenovanje|ispravlja-prijevod|protokol|pakt-o-"),
    ("administrative-procedure", r"upravnom-postupku|upravnim-sporovima|iskazivanja-podataka-u-godisnjim"),
    ("procurement", r"nabav|koncesi|ugovorn|e-aukcij|tendersk|garancije-za|ponuda|direktnog-sporazuma"),
    ("pensions", r"penzijsk|invalidsk|staz-osiguranja|tjelesnih-ostecenja|profesionalnih-bolesti|socijalnom-osiguranju"),
    ("health", r"zdravstv|bolnic|lijek|medicinsk|participacij|sprijecenosti-za-rad|zaraznih"),
    ("banking", r"bank|izlozenost|kreditnim-rizik|pranja-novca|neprofitnim"),
    ("taxes", r"porez|poresk|akciz|dodatu-vrijednost|indirekt|transfern|amortizacij|kala-rastura|autorskih-prava|"
              r"preplacenih-javnih-prihoda|oporeziv"),
    ("labour", r"zakon-o-radu|radni-odnos|mladji-radnik|radnoj-knjizici|kolektivnih-ugovora|ugovora-o-radu|"
               r"obracuna-plate|sindikalnih|prisustvu-radnika|internom-premjestaju|porodiljsko|karakter-place|"
               r"sluzbena-putovanja|zaposljavanju"),
    ("company", r"privrednim-drustvima|preduzecima|registraciji-poslovnih|zakon-o-obrtu"),
    ("property", r"nasljed|testament|ostavinsk|stvarn|zemljisn|katast|premjer|nepokretnost|registru-zemljista|"
                 r"vlasnistv|zemljist|legalizacij|ulozenih-ugovora|vanparnicn|vodova"),
    ("education", r"obrazovanj|skol|ucenik|matursk|nastavnik|univerzitet|akreditacij|visokoskolsk|naucnoistrazivack|"
                  r"kvalifikacij|pedagosk|zvanja|casovnoj"),
    ("spatial-planning", r"prostorn|gradjenj"),
    ("internal-affairs", r"unutrasnjim-poslovima|unutarnjim-poslovima|policijsk"),
    ("elections", r"izborni"),
]


# ---------------------------------------------------------------- inputs

def text_fingerprint(act_dir: Path) -> str:
    p = act_dir / "articles.jsonl"
    return hashlib.sha256(p.read_bytes() if p.exists() else b"").hexdigest()


def domain_of(act: str) -> str:
    name = act.split("/")[-1]
    for dom, rx in DOMAIN_RULES:
        if re.search(rx, name):
            return dom
    return "other"


def read_json(path: Path):
    return json.loads(path.read_text(encoding="utf8"))


def corpus_acts(root: Path) -> dict[str, dict]:
    """Identity, version and inputs of every act directory with a meta.json."""
    acts = {}
    corpus = root / "corpus"
    counts = screening.coverage_of(
        [p.parent for p in corpus.glob("*/*/norms.jsonl") if p.read_text(encoding="utf8").strip()], root)
    for meta_path in sorted(corpus.glob("*/*/meta.json")):
        d = meta_path.parent
        rel = d.relative_to(corpus).as_posix()
        meta = read_json(meta_path)
        has_norms = (d / "norms.jsonl").exists()
        norms = sum(1 for line in (d / "norms.jsonl").read_text(encoding="utf8").splitlines() if line.strip()) \
            if has_norms else None
        cov = counts[d] if has_norms and norms else None
        edits_file = root / "scripts/corpus/amendments" / f"{rel.replace('/', '-')}.json"
        edits = None
        if edits_file.exists():
            data = read_json(edits_file)
            edits = len(data if isinstance(data, list) else data.get("edits", []))
        acts[rel] = {
            "act": rel,
            "title": meta.get("title", ""),
            "jurisdiction": meta.get("jurisdiction", rel.split("/")[0]),
            "rank": meta.get("rank", ""),
            "domain": domain_of(rel),
            "version": meta.get("gazette", ""),
            "consolidated": bool(meta.get("consolidated")),
            "articles": meta.get("articles"),
            "fingerprint": screening.fingerprint(d),
            "text_fingerprint": text_fingerprint(d),
            "norms": norms,
            "norms_partial": bool(meta.get("norms_partial")),
            "coverage": cov,
            "_gazette_numbers": len(set(GAZETTE_NO.findall(meta.get("gazette", "")))),
            "_edits": edits,
        }
    return acts


def prior_findings(root: Path, acts: dict[str, dict]) -> dict[str, list[str]]:
    """Findings whose norms cite an act (matched by title and legal order); informational, never a coverage state."""
    def jur_key(j: str) -> str:
        return j.lower().replace("canton:", "canton-").replace(" ", "-").translate(str.maketrans("čćšžđ", "ccszd"))  # MH-176: corpus/canton-zenicko-dobojski
    by_title: dict[tuple[str, str], str] = {}
    for rel, a in acts.items():
        by_title[(jur_key(a["jurisdiction"]), a["title"].strip().lower())] = rel
    out: dict[str, set[str]] = {}
    for f in findings_store.load(root):
        for n in f.get("norms", []):
            rel = by_title.get((jur_key(str(n.get("jurisdiction", ""))), str(n.get("act", "")).strip().lower()))
            if rel:
                out.setdefault(rel, set()).add(f["id"])
    return {k: sorted(v) for k, v in out.items()}


# ---------------------------------------------------------------- entries from the sources

def _ids(xs) -> list[str]:
    return sorted({x for x in xs or [] if isinstance(x, str)})


def screening_entries(root: Path, acts: dict[str, dict], errors: list[str]) -> list[tuple[str, str, dict]]:
    out = []
    for path in sorted((root / screening.RECORDS).glob("*.json")):
        src = path.relative_to(root).as_posix()
        try:
            rec = read_json(path)
        except json.JSONDecodeError as exc:
            errors.append(f"{src}: invalid JSON ({exc})")
            continue
        if not isinstance(rec, dict) or not isinstance(rec.get("techniques"), dict):
            continue
        rec_acts = {a["dir"]: a for a in rec.get("acts", []) if isinstance(a, dict) and isinstance(a.get("dir"), str)}
        for d in rec_acts:
            if d not in acts:
                errors.append(f"{src}: act {d} is not in corpus/ (moved or removed?)")
        for tech, entries in rec["techniques"].items():
            if tech not in TECHNIQUES or not isinstance(entries, list):
                continue
            for e in entries:
                if not isinstance(e, dict) or e.get("state") not in FROM_SCREENING:
                    continue
                state = FROM_SCREENING[e["state"]]
                covered = e.get("acts") or list(rec_acts)
                for d in covered:
                    if d not in rec_acts or d not in acts:
                        if d not in rec_acts:
                            errors.append(f"{src}: {tech} entry names act {d}, which is not in the record's `acts`")
                        continue
                    entry = {
                        "state": state,
                        "provisions": list(e.get("provisions") or []),
                        "whole_act": bool(e.get("whole_act")) or e["state"] == "not_applicable",
                        "note": e.get("note", ""),
                        "issue": rec.get("issue"),
                        "date": rec.get("date", ""),
                        "source": src,
                        "fingerprint": rec_acts[d].get("fingerprint"),
                        "evidence": list(e.get("evidence") or []),
                        "command": list(e.get("command") or []),
                        "findings": _ids(e.get("findings")),
                        "related": _ids(e.get("related")),
                        "replaces": _ids(e.get("replaces")),
                    }
                    if e["state"] == "deferred":
                        entry["deferred_to"] = e.get("issue")
                    out.append((d, tech, entry))
    return out


def seed_entries(root: Path, acts: dict[str, dict], findings: dict, errors: list[str]) -> list[tuple[str, str, dict]]:
    path = root / SEED
    if not path.exists():
        return []
    try:
        seed = read_json(path)
    except json.JSONDecodeError as exc:
        errors.append(f"{SEED}: invalid JSON ({exc})")
        return []
    out = []
    for i, s in enumerate(seed.get("entries", []) if isinstance(seed, dict) else []):
        where = f"{SEED} entries[{i}]"
        if not isinstance(s, dict):
            errors.append(f"{where}: an entry is an object")
            continue
        errors += [f"{where}: unknown field `{k}`" for k in s if k not in SEED_FIELDS]
        tech, state = s.get("technique"), s.get("state")
        if tech not in TECHNIQUES:
            errors.append(f"{where}: technique `{tech}` is not one of {TECHNIQUES}")
            continue
        if not (isinstance(s.get("issue"), str) and screening.ISSUE_RE.match(s["issue"])):
            errors.append(f"{where}: `issue` is the Linear id of the pilot (MH-…)")
        if not (isinstance(s.get("date"), str) and re.match(r"^\d{4}-\d{2}-\d{2}$", s["date"])):
            errors.append(f"{where}: `date` is YYYY-MM-DD")
        if not (isinstance(s.get("commit"), str) and re.match(r"^[0-9a-f]{7,40}$", s["commit"])):
            errors.append(f"{where}: `commit` is the git commit whose corpus the pilot read")
        if not isinstance(s.get("note"), str) or not s["note"].strip():
            errors.append(f"{where}: `note` says what the pilot did and how it is traced")
        for p in s.get("evidence", []):
            if not isinstance(p, str) or not (root / p).exists():
                errors.append(f"{where}: evidence `{p}` does not exist")
        if not s.get("evidence"):
            errors.append(f"{where}: a seed entry cites the pilot's report or artifact in `evidence`")
        for a in s.get("acts", []):
            if not isinstance(a, dict) or not isinstance(a.get("dir"), str):
                errors.append(f"{where}: an act is {{\"dir\": …, \"fingerprint\": …}}")
                continue
            errors += [f"{where} {a['dir']}: unknown field `{k}`" for k in a if k not in SEED_ACT_FIELDS]
            if a["dir"] not in acts:
                errors.append(f"{where}: act {a['dir']} is not in corpus/")
                continue
            st = a.get("state", state)
            if st not in STATES:
                errors.append(f"{where} {a['dir']}: state `{st}` is not one of {STATES}")
                continue
            if not (isinstance(a.get("fingerprint"), str) or isinstance(a.get("text_fingerprint"), str)):
                errors.append(f"{where} {a['dir']}: needs the act's `fingerprint` (or `text_fingerprint`) at the "
                              "pilot's commit (ledger.py --fingerprint-at)")
            if a.get("text_fingerprint") and tech not in TEXT_ONLY:
                errors.append(f"{where} {a['dir']}: `text_fingerprint` is for text-only techniques {sorted(TEXT_ONLY)}")
            provisions = a.get("provisions", s.get("provisions"))
            whole = bool(a.get("whole_act", s.get("whole_act"))) or st == "not_applicable"
            if st != "not_applicable" and not provisions and not whole:
                errors.append(f"{where} {a['dir']}: `provisions` (or `whole_act`) says what the entry covers")
            new, related = _ids(a.get("findings", s.get("findings"))), _ids(a.get("related", s.get("related")))
            for fid in new + related:
                if fid not in findings:
                    errors.append(f"{where} {a['dir']}: {fid} is not in findings/findings.json")
            if new and st != "searched":
                errors.append(f"{where} {a['dir']}: only a `searched` entry lists findings")
            entry = {
                "state": st,
                "provisions": list(provisions or (["the whole act"] if whole else [])),
                "whole_act": whole,
                "note": a.get("note") or s.get("note", ""),
                "issue": s.get("issue"),
                "date": s.get("date", ""),
                "source": SEED,
                "commit": s.get("commit"),
                "fingerprint": a.get("fingerprint"),
                "evidence": list(s.get("evidence") or []),
                "command": list(s.get("command") or []),
                "findings": new,
                "related": related,
                "replaces": _ids(s.get("replaces")),
            }
            if a.get("text_fingerprint"):
                entry["text_fingerprint"] = a["text_fingerprint"]
            if a.get("version") is not None:
                entry["version"] = a["version"]
            counts = {**(s.get("counts") or {}), **(a.get("counts") or {})}
            if counts:
                entry["counts"] = counts
            out.append((a["dir"], tech, entry))
    return out


def derived_entries(act: dict, tech: str, has_whole: bool, has_any: bool = False) -> list[dict]:
    """Facts read from the corpus: blocked for missing extraction, the rest of the act, amendment applicability."""
    base = {"whole_act": False, "derived": True}
    if has_whole:
        return []
    if tech == "amendment_regression":
        if act["_edits"]:
            return [{**base, "state": "pending", "whole_act": True, "provisions": ["the whole act"],
                     "note": f"amend.py edit list, {act['_edits']} edits; amendment.py not run"}]
        if act["_gazette_numbers"] >= 2:
            return [{**base, "state": "unsupported", "whole_act": True, "provisions": ["the whole act"],
                     "note": "several gazette issues, no amend.py edit list: amendment.py cannot rebuild the text before"}]
        return [{**base, "state": "not_applicable", "whole_act": True, "provisions": [],
                 "note": "one version: one gazette issue, no amendment applied"}]
    if act["norms"] is None and tech not in TEXT_ONLY:
        return [{**base, "state": "blocked", "whole_act": True, "provisions": ["the whole act"],
                 "note": "no norms.jsonl: extraction comes first"}]
    out = [{**base, "state": "pending", "provisions": ["the rest of the act" if has_any else "the whole act"],
            "note": "no recorded search covers it"}]
    if tech not in TEXT_ONLY:
        cov = act["coverage"] or {}
        unread = cov.get("paragraphs_unread", 0) + cov.get("items_unread", 0)
        ambiguous = cov.get("paragraphs_ambiguous", 0) + cov.get("items_ambiguous", 0)
        if unread or ambiguous or act["norms_partial"]:
            what = []
            if unread or ambiguous:
                what.append(f"{cov.get('paragraphs_unread', 0)} paragraphs and {cov.get('items_unread', 0)} items "
                            f"unread, {cov.get('paragraphs_ambiguous', 0)} and {cov.get('items_ambiguous', 0)} "
                            "ambiguous (scripts/corpus/coverage.py)")
            if act["norms_partial"]:
                what.append("meta.json norms_partial")
            out.append({**base, "state": "blocked", "provisions": ["units not yet extracted: " + "; ".join(what)],
                        "note": "not extracted, so not searchable"})
    return out


# ---------------------------------------------------------------- combining

def _order(e: dict) -> tuple:
    m = re.match(r"^MH-(\d+)$", e.get("issue") or "")
    return (e.get("date") or "", int(m.group(1)) if m else 0)


def stale(e: dict) -> bool:
    return bool(e.get("stale"))


def is_stale(e: dict, act: dict) -> bool:
    if e.get("derived"):
        return False
    if e.get("version") is not None and e["version"] != act["version"]:
        return True
    if e.get("text_fingerprint"):
        return e["text_fingerprint"] != act["text_fingerprint"]
    return e.get("fingerprint") != act["fingerprint"]


def supersedes(later: dict, earlier: dict) -> bool:
    if (earlier["state"] == "pending" and earlier.get("deferred_to") and later.get("issue") == earlier["deferred_to"]
            and later["state"] != "pending" and not stale(later)
            and (later["whole_act"] or later["provisions"] == earlier["provisions"])):
        # a deferral to an issue whose own entry already did that work, whether that entry came before or after the
        # deferral (MH-598: the techniques MH-155 searched, left to it by its follow-up's record)
        return True
    if later["state"] == "pending" or stale(later):
        return False
    named = bool(earlier.get("issue")) and earlier["issue"] in later.get("replaces", [])
    if named and (later.get("date") or "") == (earlier.get("date") or "") and later.get("issue") != earlier["issue"]:
        return stale(earlier) or _order(later) > _order(earlier)   # same day: the text decides, not the number (MH-1152)
    if _order(later) <= _order(earlier):
        return False
    return later["whole_act"] or later["provisions"] == earlier["provisions"] or named


def rollup(entries: list[dict]) -> str:
    states = [e["state"] for e in entries]
    if any(stale(e) for e in entries):
        return "stale"
    if all(s == "blocked" for s in states):
        return "blocked"
    done = [s for s in states if s in {"searched", "not_applicable", "unsupported"}]
    if not done:
        return "pending"
    if len(done) < len(states):
        return "partial"
    if "unsupported" in done:
        return "limited" if "searched" in done else "unsupported"
    if "searched" in done:
        return "searched"
    return "not_applicable"


def build(root: Path = ROOT) -> tuple[list[dict], list[str]]:
    errors: list[str] = []
    acts = corpus_acts(root)
    findings = screening.load_findings(root)
    prior = prior_findings(root, acts)
    sourced: dict[tuple[str, str], list[dict]] = {}
    for d, tech, e in screening_entries(root, acts, errors) + seed_entries(root, acts, findings, errors):
        sourced.setdefault((d, tech), []).append(e)
    rows = []
    for rel, act in acts.items():
        techs = {}
        for tech in TECHNIQUES:
            entries = sorted(sourced.get((rel, tech), []), key=_order)
            for e in entries:
                e["stale"] = is_stale(e, act)
            kept, superseded = [], []
            for e in entries:
                if any(supersedes(f, e) for f in entries if f is not e):
                    superseded.append(f"{e.get('issue')} ({e['source']})")
                else:
                    kept.append(e)
            has_whole = any(e["whole_act"] and e["state"] != "pending" and not stale(e) for e in kept)
            has_any = any(not stale(e) for e in kept)
            for e in derived_entries(act, tech, has_whole, has_any):
                e["stale"] = False
                kept.append(e)
            for e in kept:
                if e.get("derived"):
                    if not e["whole_act"]:
                        e.pop("whole_act")
                    e.pop("stale")
                    continue
                counts = e.pop("counts", {})
                if e["state"] == "searched":
                    e["results"] = {"findings": len(e["findings"]), "related": len(e["related"]), **counts}
                for k in ("replaces", "command", "evidence", "findings", "related"):
                    if not e.get(k):
                        e.pop(k, None)
            t = {"status": rollup(kept), "entries": kept}
            if superseded:
                t["superseded"] = superseded
            techs[tech] = t
        row = {k: v for k, v in act.items() if not k.startswith("_")}
        row["prior_findings"] = prior.get(rel, [])
        row["techniques"] = techs
        rows.append(row)
    return rows, errors


# ---------------------------------------------------------------- outputs

def outstanding(rows: list[dict]) -> list[dict]:
    out = []
    for r in rows:
        for tech, t in r["techniques"].items():
            if t["status"] not in OPEN:
                continue
            open_entries = [e for e in t["entries"] if e["state"] in {"pending", "blocked"} or stale(e)]
            out.append({
                "act": r["act"], "domain": r["domain"], "jurisdiction": r["jurisdiction"], "technique": tech,
                "status": t["status"],
                "work": [{"state": "stale" if stale(e) else e["state"], "provisions": e["provisions"],
                          **({"issue": e["deferred_to"]} if e.get("deferred_to") else {}),
                          **({"from": e["issue"]} if e.get("issue") else {})} for e in open_entries],
            })
    return out


def outstanding_by_act(rows: list[dict]) -> list[dict]:
    """The persisted work list: one line per act with open techniques, each with its status and open entries."""
    out: dict[str, dict] = {}
    for item in outstanding(rows):
        a = out.setdefault(item["act"], {"act": item["act"], "domain": item["domain"],
                                         "jurisdiction": item["jurisdiction"], "open": {}})
        a["open"][item["technique"]] = {"status": item["status"], "work": item["work"]}
    return list(out.values())


def _table(counter: dict[str, dict[str, int]], keys: list[str], label: str) -> list[str]:
    lines = [f"| {label} | " + " | ".join(STATUSES) + " | open |", "|---|" + "---:|" * (len(STATUSES) + 1)]
    for k in keys:
        c = counter.get(k, {})
        lines.append(f"| {k} | " + " | ".join(str(c.get(s, 0)) for s in STATUSES)
                     + f" | {sum(c.get(s, 0) for s in OPEN)} |")
    return lines


def summary(rows: list[dict]) -> str:
    by_tech: dict[str, dict[str, int]] = {}
    by_dom: dict[str, dict[str, int]] = {}
    by_jur: dict[str, dict[str, int]] = {}
    for r in rows:
        for tech, t in r["techniques"].items():
            for key, ctr in ((tech, by_tech), (r["domain"], by_dom), (r["jurisdiction"], by_jur)):
                ctr.setdefault(key, {}).setdefault(t["status"], 0)
                ctr[key][t["status"]] += 1
    n_norms = sum(1 for r in rows if r["norms"])
    sources = sorted({e["source"] + (f" ({e['issue']})" if e.get("issue") else "")
                      for r in rows for t in r["techniques"].values() for e in t["entries"] if not e.get("derived")})
    found = sorted({f for r in rows for t in r["techniques"].values() for e in t["entries"]
                    if e["state"] == "searched" for f in e.get("findings", []) + e.get("related", [])})
    out = [
        "# Analysis coverage ledger: summary",
        "",
        "Generated by `python3 scripts/ledger/ledger.py` from `corpus/`, `documentation/screening/` and",
        "`documentation/ledger/seed.json`; do not edit. Each cell counts (act, technique) pairs by status. Only",
        "`searched` and `not_applicable` are clean; `limited` means searched where a tool or reading could and",
        "unsupported elsewhere; `partial` has pending or blocked provisions left; open = stale + blocked + pending +",
        "partial. `README.md` explains the states; `outstanding.jsonl` lists the open work.",
        "",
        f"Acts: {len(rows)} ({n_norms} with extracted norms). Techniques: {len(TECHNIQUES)}. "
        f"Pairs: {len(rows) * len(TECHNIQUES)}.",
        "",
        "## By technique",
        "",
        *_table(by_tech, TECHNIQUES, "Technique"),
        "",
        "## By domain (derived from the act's directory name, `DOMAIN_RULES`)",
        "",
        *_table(by_dom, sorted(by_dom), "Domain"),
        "",
        "## By legal order",
        "",
        *_table(by_jur, sorted(by_jur), "Legal order"),
        "",
        "## Acts with recorded analysis",
        "",
        "| Act | " + " | ".join(TECHNIQUES) + " |",
        "|---|" + "---|" * len(TECHNIQUES),
    ]
    for r in rows:
        if any(not e.get("derived") for t in r["techniques"].values() for e in t["entries"]):
            out.append(f"| `{r['act']}` | " + " | ".join(r["techniques"][t]["status"] for t in TECHNIQUES) + " |")
    out += ["", "## Sources", ""] + [f"- `{s}`" for s in sources]
    out += ["", f"Findings named by `searched` entries (new or related): {len(found)}.", ""]
    return "\n".join(out)


def render(rows: list[dict]) -> dict[str, str]:
    return {
        LEDGER: "".join(json.dumps(r, ensure_ascii=False, sort_keys=False) + "\n" for r in rows),
        SUMMARY: summary(rows),
        OUTSTANDING: "".join(json.dumps(i, ensure_ascii=False) + "\n" for i in outstanding_by_act(rows)),
    }


# ---------------------------------------------------------------- fingerprints at a revision

def fingerprint_at(rev: str, act: str, root: Path = ROOT) -> dict:
    def show(name: str) -> bytes:
        r = subprocess.run(["git", "-C", str(root), "show", f"{rev}:corpus/{act}/{name}"], capture_output=True)
        return r.stdout if r.returncode == 0 else b""
    h = hashlib.sha256()
    for name in ("articles.jsonl", "norms.jsonl", "coverage.jsonl"):
        h.update(name.encode() + b"\0" + show(name) + b"\0")
    meta = show("meta.json")
    if not meta:
        raise SystemExit(f"corpus/{act} has no meta.json at {rev}")
    return {"dir": act, "fingerprint": h.hexdigest(), "text_fingerprint": hashlib.sha256(show("articles.jsonl")).hexdigest(),
            "version": json.loads(meta).get("gazette", "")}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="fail if the stored ledger is not current")
    ap.add_argument("--outstanding", action="store_true", help="print open work as JSON lines")
    ap.add_argument("--technique")
    ap.add_argument("--domain")
    ap.add_argument("--jurisdiction")
    ap.add_argument("--status", choices=sorted(OPEN))
    ap.add_argument("--fingerprint-at", nargs="+", metavar=("REV", "ACT_DIR"))
    ap.add_argument("--root", default=str(ROOT), help=argparse.SUPPRESS)
    args = ap.parse_args(argv)
    root = Path(args.root)
    if args.fingerprint_at:
        rev, *dirs = args.fingerprint_at
        for d in dirs:
            print(json.dumps(fingerprint_at(rev, d.removeprefix("corpus/").rstrip("/"), root), ensure_ascii=False))
        return 0
    rows, errors = build(root)
    if args.outstanding:
        for item in outstanding(rows):
            if all(v is None or item[k] == v for k, v in (("technique", args.technique), ("domain", args.domain),
                                                           ("jurisdiction", args.jurisdiction),
                                                           ("status", args.status))):
                print(json.dumps(item, ensure_ascii=False))
        return 1 if errors else 0
    for e in errors:
        print(e)
    files = render(rows)
    if args.check:
        differ = [p for p, text in files.items()
                  if not (root / p).exists() or (root / p).read_text(encoding="utf8") != text]
        for p in differ:
            print(f"{p} is not current: run `python3 scripts/ledger/ledger.py` and commit the result "
                  "(a changed act, screening record or seed changes the ledger)")
        stale = sum(1 for r in rows for t in r["techniques"].values() if t["status"] == "stale")
        print(f"ledger: {len(rows)} acts, {stale} stale (act, technique) pair(s), {len(errors)} source problem(s), "
              f"{len(differ)} file(s) out of date (nothing was searched)")
        return 1 if errors or differ else 0
    if errors:
        print(f"{len(errors)} source problem(s); ledger not written")
        return 1
    for p, text in files.items():
        (root / p).parent.mkdir(parents=True, exist_ok=True)
        (root / p).write_text(text, encoding="utf8")
    print(f"wrote {', '.join(files)} ({len(rows)} acts)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
