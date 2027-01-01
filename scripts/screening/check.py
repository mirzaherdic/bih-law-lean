#!/usr/bin/env python3
"""Applicable-analysis records of candidate searches (MH-506, Lexifina rollout 1).

  check.py                          validate every record in documentation/screening/ and the findings rule
  check.py --new MH-123 ACT_DIR …   print a skeleton record for an issue (every technique `todo`)
  check.py --stale                  also list records whose acts changed since they were written

Every issue that searches for candidates (a domain or canton "Find candidates" stage, a discovery run, a
retrospective sweep) writes one record, `documentation/screening/<issue-id-lower>.json`, that says for each
technique of `docs/method/candidates.md` "Applicable analysis" what was done on which provisions:

  found               searched, and the search produced candidates (`findings` new in this issue, `related`
                      ones already recorded)
  searched_no_defect  searched (by the tool, or by reading, as the technique allows), nothing found
  not_applicable      the acts hold no material of that shape (no amounts, no definitions, one version …)
  unsupported         the material exists but no tool of this project can take it (a computed value, an open
                      term); not searched, never "no defect"
  deferred            not done in this issue; `issue` names the Linear issue that will do it

**This script never searches.** It checks that a record is complete and that its evidence exists and agrees
with `corpus/` and `findings/records/`; a passing check says the record is well formed, not that the
search was run again. A fresh search is the issue's own work (`scripts/discovery/run.py --search`,
`scripts/corpus/definitions.py`, reading the articles).

Checks:
- every technique appears with at least one entry, each with a known state and a `note`; `todo` fails;
- `found`/`searched_no_defect`/`unsupported`/`deferred` name the `provisions` they cover; `deferred` names an issue;
- tool-backed techniques, when searched, cite the artifact the tool ran on (a discovery schedule or a Lean
  module) or the command (definitions.py), and every `evidence` path exists in the repository;
- `findings` exist, were found in the record's issue and have a kind that technique can produce; `related` exist;
  lint entries (`LINT-…`) are never listed (they stay in `findings/lint.json`); joint compliance has no finding
  kind and lists none;
- each act exists with `norms.jsonl`; its fingerprint (sha256 of articles.jsonl, norms.jsonl, coverage.jsonl) and
  its subdivision coverage (`scripts/corpus/coverage.py`) are recorded; while the fingerprint is current, the
  coverage numbers must match, and unread or ambiguous units need a `coverage_note`; a changed fingerprint makes
  the record stale (a warning: the record describes an earlier text);
- optional entry fields for the coverage ledger (scripts/ledger/ledger.py, MH-507): `whole_act` (a boolean; not on a
  deferral), `acts` (a subset of the record's acts), `replaces` (issue ids); optional technique `amendment_regression` (a `scripts/lint/amendment.py` or `scripts/maintenance/delta.py` run);
- every finding with `found_at` on or after ENFORCED_FROM is listed under `findings` in the record of its
  `found_in` issue: a candidate cannot be added without its issue's record.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import multiprocessing
import os
import re
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts/corpus"))

RECORDS = "documentation/screening"
# Findings found from this day on need a record (sessions that started before the rollout merged are exempt).
ENFORCED_FROM = "2026-12-19"

STATES = {"found", "searched_no_defect", "not_applicable", "unsupported", "deferred"}
SEARCHED = {"found", "searched_no_defect"}
CONFLICT_KINDS = {"duty_conflict", "permission_conflict"}
SCHEDULE = r"^scripts/discovery/schedules/[^/]+\.json$"
LEAN = r"^BihLaw/.+\.lean$"

# technique -> (finding kinds it may produce (None: no finding kind), evidence patterns or command a search must cite)
TECHNIQUES: dict[str, dict] = {
    "semantic": {"kinds": CONFLICT_KINDS | {"competence", "inverted_rule"}, "tool": None},
    "finite_case": {"kinds": CONFLICT_KINDS | {"gap", "dead_rule"}, "tool": {"evidence": [SCHEDULE, LEAN]}},
    "threshold_grid": {"kinds": CONFLICT_KINDS | {"gap", "dead_rule"}, "tool": {"evidence": [SCHEDULE, LEAN]}},
    "dead_rule": {"kinds": {"dead_rule"}, "tool": None},
    "impossible_duty": {"kinds": {"impossible_duty"}, "tool": None},
    "definition_defect": {"kinds": {"definition_defect"}, "tool": {"command": "scripts/corpus/definitions.py"}},
    "gap": {"kinds": {"gap"}, "tool": None},
    "temporal_scope": {"kinds": CONFLICT_KINDS, "tool": None},
    "joint_compliance": {"kinds": None, "tool": {"evidence": [LEAN]}},
}
# techniques a record may add (not required): the amendment regression lint of maintenance (MH-353, MH-365, MH-510)
OPTIONAL_TECHNIQUES: dict[str, dict] = {
    "amendment_regression": {"kinds": None,
                             "tool": {"command": ("scripts/lint/amendment.py", "scripts/maintenance/delta.py")}},
}
# `whole_act`: the entry covers every provision of its acts; `acts`: the record's acts it covers (default all);
# `replaces`: issues whose entries of this technique (for these acts) it replaces. Read by scripts/ledger/ledger.py.
ENTRY_FIELDS = {"state", "provisions", "note", "evidence", "command", "findings", "related", "issue",
                "whole_act", "acts", "replaces"}
RECORD_FIELDS = {"issue", "kind", "title", "date", "acts", "techniques"}
ACT_FIELDS = {"dir", "fingerprint", "coverage", "coverage_note"}
COVERAGE_KEYS = ("paragraphs_unread", "paragraphs_ambiguous", "items_unread", "items_ambiguous")
ISSUE_RE = re.compile(r"^MH-\d+$")


def fingerprint(act_dir: Path) -> str:
    h = hashlib.sha256()
    for name in ("articles.jsonl", "norms.jsonl", "coverage.jsonl"):
        p = act_dir / name
        h.update(name.encode() + b"\0" + (p.read_bytes() if p.exists() else b"") + b"\0")
    return h.hexdigest()


def coverage_counts(act_dir: Path, root: Path) -> dict:
    import coverage  # scripts/corpus/coverage.py
    coverage.CORPUS = root / "corpus"
    m = coverage.load(act_dir).metrics()
    return {f"{lvl}_{c}": m[lvl][c] for lvl in ("paragraphs", "items") for c in ("unread", "ambiguous")}


def _coverage_job(job: tuple[Path, Path]) -> dict:
    return coverage_counts(*job)


def coverage_of(dirs, root: Path) -> dict[Path, dict]:
    """`coverage_counts` of each act directory once, read by up to four processes when there are many (MH-954: records
    name the same act about three times, and the counts of all acts take over a minute in one process).

    Counts are kept between runs (counts_cache): a session changes a few acts and runs this many times."""
    dirs = sorted(set(dirs))
    path = counts_cache()
    if path is None:
        return count_all(dirs, root)
    known = read_counts(path)
    keys = {d: counts_key(d) for d in dirs}
    fresh = count_all([d for d in dirs if keys[d] not in known], root)
    if fresh:
        # what other sessions stored meanwhile stays; an entry lost to a race is only counted again
        write_counts(path, {**read_counts(path), **{keys[d]: c for d, c in fresh.items()}})
    return {d: fresh[d] if d in fresh else dict(known[keys[d]]) for d in dirs}


CACHE_DAYS = 14   # the counts of a version of the code not used for this long are deleted


def counting_code() -> list[Path]:
    """The scripts coverage_counts runs (test_screening.py compares this with what coverage.py loads)."""
    return [ROOT / "scripts/corpus/coverage.py", ROOT / "scripts/corpus/check_norms.py", ROOT / "scripts/findings_store.py",
            ROOT / "scripts/lint_store.py", *sorted((ROOT / "scripts/lint").glob("*.py"))]


def counts_cache() -> Path | None:
    """The file with the counts made by this version of the code; None when off (COVERAGE_CACHE=off). In the folder
    $COVERAGE_CACHE, else ~/.cache/bih-law-lean/coverage, which can be deleted at any time. CI starts without one,
    so the counts of every merged commit are made afresh."""
    setting = os.environ.get("COVERAGE_CACHE", "")
    if setting == "off":
        return None
    try:
        folder = Path(setting) if setting else Path(
            os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "bih-law-lean" / "coverage"
        h = hashlib.sha256(sys.version.encode())
        for p in counting_code():
            h.update(p.name.encode() + b"\0" + hashlib.sha256(p.read_bytes()).digest())
    except (OSError, RuntimeError):
        return None
    return folder / f"{h.hexdigest()}.json"


def counts_key(act_dir: Path) -> str:
    """All of an act that coverage_counts reads: what `fingerprint` covers, and meta.json."""
    meta = act_dir / "meta.json"
    return hashlib.sha256(fingerprint(act_dir).encode() + (meta.read_bytes() if meta.exists() else b"")).hexdigest()


def read_counts(path: Path) -> dict[str, dict]:
    try:
        data = json.loads(path.read_text(encoding="utf8"))
        os.utime(path)
    except (OSError, ValueError):
        return {}
    return {k: c for k, c in data.items() if isinstance(c, dict) and set(c) == set(COVERAGE_KEYS)} \
        if isinstance(data, dict) else {}


def write_counts(path: Path, counts: dict[str, dict]) -> None:
    """A cache that cannot be written never stops a check."""
    temporary = None
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile("w", dir=path.parent, suffix=".tmp", delete=False, encoding="utf8") as file:
            temporary = Path(file.name)
            json.dump(counts, file)
        temporary.replace(path)   # atomic: sessions share the folder
        for old in path.parent.glob("*.json"):
            if old.stat().st_mtime < time.time() - CACHE_DAYS * 86400:
                old.unlink(missing_ok=True)
    except OSError:
        if temporary:
            temporary.unlink(missing_ok=True)


def count_all(dirs: list[Path], root: Path) -> dict[Path, dict]:
    workers = min(4, os.cpu_count() or 1)
    if len(dirs) < 8 or workers < 2 or "fork" not in multiprocessing.get_all_start_methods():
        return {d: coverage_counts(d, root) for d in dirs}
    with multiprocessing.get_context("fork").Pool(workers) as pool:
        return dict(zip(dirs, pool.map(_coverage_job, [(d, root) for d in dirs], chunksize=4)))


def load_findings(root: Path) -> dict[str, dict]:
    return {f["id"]: f for f in findings_store.load(root)}


def current_acts(recs: list, root: Path) -> set[Path]:
    """The act directories whose fingerprint a record states as it is now: `check_act` compares their coverage."""
    prints: dict[Path, str] = {}
    out = set()
    for rec in recs:
        acts = rec.get("acts") if isinstance(rec, dict) else None
        for a in acts if isinstance(acts, list) else []:
            if not isinstance(a, dict) or not isinstance(a.get("dir"), str):
                continue
            d = root / "corpus" / a["dir"]
            if (d / "norms.jsonl").exists():
                if d not in prints:
                    prints[d] = fingerprint(d)
                if a.get("fingerprint") == prints[d]:
                    out.add(d)
    return out


def check_act(a, root: Path, where: str, stale: list[str], counts: dict[Path, dict]) -> list[str]:
    if not isinstance(a, dict) or not isinstance(a.get("dir"), str):
        return [f"{where}: an act needs `dir` (corpus/<jurisdiction>/<act>, relative to corpus/)"]
    errs = [f"{where}: unknown field `{k}`" for k in a if k not in ACT_FIELDS]
    d = root / "corpus" / a["dir"]
    if not (d / "norms.jsonl").exists():
        return errs + [f"{where}: corpus/{a['dir']} has no norms.jsonl (extract norms before searching)"]
    cov = a.get("coverage")
    if not isinstance(a.get("fingerprint"), str) or not isinstance(cov, dict) or set(cov) != set(COVERAGE_KEYS):
        return errs + [f"{where}: needs `fingerprint` and `coverage` with {', '.join(COVERAGE_KEYS)} (use --new)"]
    if any(cov[k] for k in COVERAGE_KEYS) and not a.get("coverage_note"):
        errs.append(f"{where}: unread or ambiguous provisions need a `coverage_note` (what was not searched, why)")
    if a["fingerprint"] != fingerprint(d):
        stale.append(f"{where}: corpus/{a['dir']} changed since the record was written (stale)")
        return errs
    now = counts[d] if d in counts else coverage_counts(d, root)
    if now != cov:
        errs.append(f"{where}: coverage {cov} does not match coverage.py now {now}")
    return errs


def check_entry(e, tech: str, rec_issue: str, root: Path, findings: dict, where: str,
                rec_acts: frozenset[str] = frozenset()) -> list[str]:
    if not isinstance(e, dict):
        return [f"{where}: an entry is an object"]
    errs = [f"{where}: unknown field `{k}`" for k in e if k not in ENTRY_FIELDS]
    state = e.get("state")
    if state not in STATES:
        return errs + [f"{where}: state `{state}` is not one of {sorted(STATES)}"]
    if not isinstance(e.get("note"), str) or not e["note"].strip():
        errs.append(f"{where}: `note` says what was done or why not")
    provisions = e.get("provisions")
    if state != "not_applicable" and (not isinstance(provisions, list) or not provisions
                                      or not all(isinstance(p, str) and p.strip() for p in provisions)):
        errs.append(f"{where}: `provisions` lists what this entry covers")
    evidence = e.get("evidence", [])
    if not isinstance(evidence, list):
        errs.append(f"{where}: `evidence` is a list of repository paths")
        evidence = []
    for p in evidence:
        if not isinstance(p, str) or not (root / p).exists():
            errs.append(f"{where}: evidence `{p}` does not exist")
    commands = e.get("command", [])
    if not isinstance(commands, list):
        errs.append(f"{where}: `command` is a list of the commands run")
        commands = []
    if state == "deferred" and not (isinstance(e.get("issue"), str) and ISSUE_RE.match(e["issue"])):
        errs.append(f"{where}: deferred needs the `issue` (MH-…) that will do it")
    if "whole_act" in e and not isinstance(e["whole_act"], bool):
        errs.append(f"{where}: `whole_act` is true or false")
    if e.get("whole_act") and state == "deferred":
        errs.append(f"{where}: a deferred entry covers nothing yet: drop `whole_act`")
    if "acts" in e and not (isinstance(e["acts"], list) and e["acts"] and all(a in rec_acts for a in e["acts"])):
        errs.append(f"{where}: `acts` lists act dirs of the record's `acts` ({sorted(rec_acts)})")
    if "replaces" in e and not (isinstance(e["replaces"], list)
                                and all(isinstance(i, str) and ISSUE_RE.match(i) for i in e["replaces"])):
        errs.append(f"{where}: `replaces` lists issue ids (MH-…)")
    spec = TECHNIQUES.get(tech) or OPTIONAL_TECHNIQUES[tech]
    tool = spec["tool"]
    if state in SEARCHED and tool:
        if "evidence" in tool and not any(re.match(pat, p) for p in evidence if isinstance(p, str) for pat in tool["evidence"]):
            errs.append(f"{where}: a {tech} search cites the artifact it ran on (a discovery schedule or a Lean module)")
        names = (tool["command"],) if isinstance(tool.get("command"), str) else tool.get("command", ())
        if names and not any(isinstance(c, str) and n in c for c in commands for n in names):
            errs.append(f"{where}: a {tech} search lists the `{'` or `'.join(names)}` command run")
    new, related = e.get("findings", []), e.get("related", [])
    if not isinstance(new, list) or not isinstance(related, list):
        return errs + [f"{where}: `findings` and `related` are lists of BIH ids"]
    if state != "found" and (new or related):
        errs.append(f"{where}: only a `found` entry lists findings")
    if state == "found":
        if spec["kinds"] is None:
            if new or related:
                errs.append(f"{where}: {tech} has no finding kind; report it as docs/collective.md says, list no finding")
            if not evidence:
                errs.append(f"{where}: a {tech} result cites its report and module in `evidence`")
        elif not new and not related:
            errs.append(f"{where}: `found` lists the `findings` added (or `related` ones already recorded)")
    for fid in list(new) + list(related):
        if isinstance(fid, str) and fid.startswith("LINT-"):
            errs.append(f"{where}: {fid} is a lint entry: mechanical errors stay in findings/lint.json, not here")
            continue
        f = findings.get(fid)
        if f is None:
            errs.append(f"{where}: {fid} is not in findings/findings.json")
            continue
        if spec["kinds"] is not None and f.get("kind") not in spec["kinds"]:
            errs.append(f"{where}: {fid} has kind {f.get('kind')}, which {tech} does not produce")
        if fid in new and f.get("found_in") != rec_issue:
            errs.append(f"{where}: {fid} was found in {f.get('found_in')}, not {rec_issue}: list it under `related`")
    return errs


def check_record(rec, path: Path, root: Path, findings: dict, stale: list[str], counts: dict[Path, dict]) -> list[str]:
    where = path.relative_to(root).as_posix()
    if not isinstance(rec, dict):
        return [f"{where}: a record is a JSON object"]
    errs = [f"{where}: unknown field `{k}`" for k in rec if k not in RECORD_FIELDS]
    issue = rec.get("issue")
    if not (isinstance(issue, str) and ISSUE_RE.match(issue)):
        return errs + [f"{where}: `issue` is the Linear id (MH-…)"]
    if path.name != issue.lower() + ".json":
        errs.append(f"{where}: name the file {issue.lower()}.json")
    if rec.get("kind") not in {"sweep", "discovery", "retrospective", "replay"}:
        errs.append(f"{where}: `kind` is sweep, discovery, retrospective or replay")
    if not (isinstance(rec.get("date"), str) and re.match(r"^\d{4}-\d{2}-\d{2}$", rec["date"])):
        errs.append(f"{where}: `date` is YYYY-MM-DD")
    if not isinstance(rec.get("title"), str) or not rec["title"].strip():
        errs.append(f"{where}: `title` is the issue's title")
    acts = rec.get("acts")
    if not isinstance(acts, list) or not acts:
        errs.append(f"{where}: `acts` lists the acts searched")
        acts = []
    for i, a in enumerate(acts):
        errs += check_act(a, root, f"{where} acts[{i}]", stale, counts)
    techs = rec.get("techniques")
    if not isinstance(techs, dict):
        return errs + [f"{where}: `techniques` maps each technique to its entries"]
    rec_acts = frozenset(a["dir"] for a in acts if isinstance(a, dict) and isinstance(a.get("dir"), str))
    for t in techs:
        if t not in TECHNIQUES and t not in OPTIONAL_TECHNIQUES:
            errs.append(f"{where}: unknown technique `{t}`")
    for t in OPTIONAL_TECHNIQUES:
        if t in techs:
            entries = techs[t]
            if not isinstance(entries, list) or not entries:
                errs.append(f"{where}: technique `{t}` has no entries (leave it out instead)")
                continue
            for i, e in enumerate(entries):
                errs += check_entry(e, t, issue, root, findings, f"{where} {t}[{i}]", rec_acts)
    for t in TECHNIQUES:
        entries = techs.get(t)
        if not isinstance(entries, list) or not entries:
            errs.append(f"{where}: technique `{t}` is missing (say not_applicable, unsupported or deferred, with why)")
            continue
        for i, e in enumerate(entries):
            errs += check_entry(e, t, issue, root, findings, f"{where} {t}[{i}]", rec_acts)
    if t := techs.get("semantic"):
        if isinstance(t, list) and all(isinstance(e, dict) and e.get("state") in {"not_applicable", "unsupported"} for e in t):
            errs.append(f"{where}: the ordinary reading (`semantic`) is always applicable: search it or defer it")
    return errs


def check_all(root: Path = ROOT, stale: list[str] | None = None) -> list[str]:
    stale = [] if stale is None else stale
    findings = load_findings(root)
    errs: list[str] = []
    listed: dict[str, set[str]] = {}
    recs: list[tuple[Path, object]] = []
    for path in sorted((root / RECORDS).glob("*.json")):
        try:
            recs.append((path, json.loads(path.read_text(encoding="utf8"))))
        except json.JSONDecodeError as exc:
            errs.append(f"{path.relative_to(root).as_posix()}: invalid JSON ({exc})")
    counts = coverage_of(current_acts([rec for _, rec in recs], root), root)
    for path, rec in recs:
        errs += check_record(rec, path, root, findings, stale, counts)
        if isinstance(rec, dict) and isinstance(rec.get("techniques"), dict):
            for entries in rec["techniques"].values():
                for e in entries if isinstance(entries, list) else []:
                    if isinstance(e, dict) and isinstance(e.get("findings"), list):
                        listed.setdefault(rec.get("issue"), set()).update(x for x in e["findings"] if isinstance(x, str))
    for fid, f in findings.items():
        if f.get("found_at", "") >= ENFORCED_FROM and fid not in listed.get(f.get("found_in"), set()):
            errs.append(f"{fid}: found in {f.get('found_in')} on {f.get('found_at')} but not listed under `findings` in "
                        f"{RECORDS}/{str(f.get('found_in')).lower()}.json (docs/method/candidates.md \"Applicable analysis\")")
    return errs


def skeleton(issue: str, dirs: list[str], root: Path = ROOT) -> dict:
    acts = []
    for d in dirs:
        p = Path(d)
        p = p if p.is_absolute() else (root / p if (root / p).exists() else root / "corpus" / p)
        rel = p.resolve().relative_to((root / "corpus").resolve()).as_posix()
        acts.append({"dir": rel, "fingerprint": fingerprint(p), "coverage": coverage_counts(p, root)})
    return {"issue": issue, "kind": "sweep", "title": "", "date": "", "acts": acts,
            "techniques": {t: [{"state": "todo", "provisions": [], "note": ""}] for t in TECHNIQUES}}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--new", nargs="+", metavar=("ISSUE", "ACT_DIR"), help="print a skeleton record")
    ap.add_argument("--stale", action="store_true", help="list stale records too")
    args = ap.parse_args(argv)
    if args.new:
        if len(args.new) < 2:
            ap.error("--new ISSUE ACT_DIR [ACT_DIR …]")
        print(json.dumps(skeleton(args.new[0], args.new[1:]), ensure_ascii=False, indent=1))
        return 0
    stale: list[str] = []
    errs = check_all(ROOT, stale)
    for e in errs:
        print(e)
    if args.stale:
        for s in stale:
            print("warning:", s)
    n = len(list((ROOT / RECORDS).glob("*.json")))
    print(f"{n} screening record(s), {len(errs)} problem(s), {len(stale)} stale "
          "(records checked for completeness and evidence; nothing was searched again)")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
