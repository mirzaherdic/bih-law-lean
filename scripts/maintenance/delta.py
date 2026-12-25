#!/usr/bin/env python3
"""Maintenance delta (MH-510, Lexifina rollout 5): what a round's amendments change, in one consolidated report.

  python3 scripts/maintenance/delta.py --issue MH-123 [--since REV] [ACT …] [--md OUT.md] [--json OUT.json]
                                       [--lean BihLaw/Maintenance/Mh123.lean] [--strict]

A maintenance round (docs/roadmap.md phase 6, corpus/MAINTENANCE.md) re-ingests the acts the gazettes show amended.
This script then compares each act whose text in corpus/ changed since REV (default: the merge-base of HEAD and
origin/main, the corpus before the round) with the act at REV, and puts together what the existing tools say. It is
no new parser and no new legal reading:

1. The amendment. The amending acts new since REV (the `by` of the edits in scripts/corpus/amendments/ and the gazette
   numbers in meta.json). An edit list that extends the one at REV must turn the text at REV into the text now when
   only its new edits are applied (amend.apply, every edit exactly as written): "validated". A text fetched again (an
   official consolidation) or a rewritten edit list is compared as article edits read off the two texts
   (replace_article, insert_article; "derived from the texts"); where that cannot give the text now (an article
   removed or moved), the comparison is `unsupported` and says why. Nothing is fabricated to fill the gap.
2. Affected provisions: per edit, the article, paragraph or point it changed, inserted or deleted, numbered as the
   edit names it (paragraph numbers as the text stood when the edit ran).
3. Pre/post lint (scripts/lint/amendment.py on the two texts, same parser, one run): defects new (stale where the
   citing article was not edited), persisting and resolved; shifted references (paragraphs, points, indents);
   renumbering clauses against the computed shift.
4. Dates (corpus/README.md "Validity dates"; BihLaw/Temporal.lean): validity.py's check of the act now; each new
   amending act needs a `provisions` group with `by` (known dates with evidence, or `unknown` with `decided_by`: an
   explicit unknown is a record, a missing group is not) listing the provisions it changed or inserted; the generated
   Lean module (validity_lean.py) must be current.
5. Findings that cite the act (title and legal order, as scripts/ledger/ledger.py matches them): each citation is
   mapped through the renumbering (the paragraph's text before, word for word, after); a finding is affected when a
   citation meets an affected provision or was renumbered. For each pair of its norms with an affected one, the
   applicability windows `[applies_from, ends)` are compared as `Window.overlaps` does: "overlap from D", "no common
   day" (one ends no later than the other starts: `not_genuine_of_endsBefore` may reject it, after reading for a
   carry-over clause), or "unknown" naming the unknown bound. A provision's window is that of every validity group it
   meets (the act's where no group covers it); an act without `validity` has unknown dates. Dates are never inferred.
6. Norms of the affected articles (re-extraction) and the extraction coverage now (scripts/corpus/coverage.py).
7. Ledger entries of the act at REV (documentation/ledger/ledger.jsonl): "recheck" when the entry covers the whole act
   or an affected provision, "untouched" when the amendment edited none of its provisions (its fingerprint is stale
   all the same: the round's record restates it, citing this report, or rechecks it).

The report lists actions; it changes no finding, no record and no corpus file. Statuses change only as the method
says: a finding an amendment resolved becomes `rejected` ("resolved by …") after reading; a certified finding whose
provisions changed is re-read, never re-certified here (docs/method/cross-check.md "Cross-check"). Bills and drafts
(scripts/lint/drafts/) are proposals, not law: they are linted with scripts/lint/amendment.py --edits and never enter
this report. --strict exits 1 while an action of kind `record` is open (dates or provisions not recorded, validity
problems, a stale generated module); an unsupported comparison is an action of kind `read`, recorded as such. --lean writes the known window comparisons as a Lean module (`decide` on
`Window.overlaps`) and BihLaw/Maintenance.lean, the index of that directory.

Python 3 standard library only.
"""
from __future__ import annotations

import argparse
import copy
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts" / "lint"))
sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
import amend  # noqa: E402
import amendment  # noqa: E402
import run as lint  # noqa: E402
import validity  # noqa: E402

# A gazette issue "96/16"; the case number of a judgment, "U-8/16", is none.
GAZETTE_NO = re.compile(r"(?<![A-Za-z]-)\b\d{1,3}/\d{2}\b")
PROVISION = re.compile(r"^(čl\. [0-9]+[a-zа-ш]?)(?: st\. ([0-9]+))?(?: (?:tač|al)\. ([^ ]+))?")
LEDGER = "documentation/ledger/ledger.jsonl"
LEAN_DIR = ROOT / "BihLaw" / "Maintenance"
LEAN_INDEX = ROOT / "BihLaw" / "Maintenance.lean"


# ---------------------------------------------------------------- the two trees

class Tree:
    """The repository at a git revision, or a directory laid out like it (fixtures, the working tree)."""

    def __init__(self, root: Path | None = None, rev: str | None = None):
        self.root, self.rev = root, rev

    def read(self, path: str) -> str | None:
        if self.rev is not None:
            r = subprocess.run(["git", "show", f"{self.rev}:{path}"], cwd=ROOT, capture_output=True)
            return r.stdout.decode("utf8") if r.returncode == 0 else None
        p = self.root / path
        return p.read_text(encoding="utf8") if p.exists() else None

    def json(self, path: str, default=None):
        text = self.read(path)
        return default if text is None else json.loads(text)

    def jsonl(self, path: str) -> list[dict] | None:
        text = self.read(path)
        return None if text is None else [json.loads(x) for x in text.splitlines() if x.strip()]

    def act(self, rel: str) -> dict | None:
        meta = self.json(f"corpus/{rel}/meta.json")
        arts = self.jsonl(f"corpus/{rel}/articles.jsonl")
        if meta is None or arts is None:
            return None
        edits = self.json(f"scripts/corpus/amendments/{rel.replace('/', '-', 1)}.json", None)
        if isinstance(edits, dict):
            edits = edits.get("edits", [])
        return {"meta": meta, "articles": arts, "edits": edits,
                "norms": self.jsonl(f"corpus/{rel}/norms.jsonl"),
                "amending": self.jsonl(f"corpus/{rel}/amending_acts.jsonl") or []}


def changed_acts(before: Tree, rev: str) -> list[str]:
    """Acts in corpus/ whose articles.jsonl or meta.json differ between REV and the working tree, and existed at REV."""
    r = subprocess.run(["git", "diff", "--name-only", rev, "--", "corpus"], cwd=ROOT, capture_output=True, text=True)
    rels = sorted({"/".join(p.split("/")[1:3]) for p in r.stdout.split()
                   if p.endswith(("/articles.jsonl", "/meta.json")) and p.count("/") == 3})
    return [rel for rel in rels if before.read(f"corpus/{rel}/articles.jsonl") is not None]


# ---------------------------------------------------------------- the amendment

def by_act(edit: dict) -> str:
    """'61/06 čl. 1' -> '61/06'; the amending act an edit carries out."""
    return str(edit.get("by", "?")).split(" ")[0]


def edit_article(edit: dict) -> str | None:
    art = edit.get("article")
    return art["article"] if isinstance(art, dict) else art


def derived_edits(before: list[dict], after: list[dict]) -> list[dict] | None:
    """Article edits that turn `before` into `after` (None: not expressible, an article removed or moved)."""
    ids_b = [e["article"] for e in before]
    ids_a = [e["article"] for e in after]
    if len(set(ids_b)) != len(ids_b) or len(set(ids_a)) != len(ids_a):
        return None
    if [a for a in ids_a if a in ids_b] != ids_b:
        return None
    old = {e["article"]: e for e in before}
    out, prev = [], None
    for e in after:
        o = old.get(e["article"])
        if o is None:
            if prev is None:
                return None
            out.append({"op": "insert_article", "by": "text comparison", "after": prev, "article": copy.deepcopy(e)})
        elif o != e:
            if {k: v for k, v in o.items() if k != "paragraphs"} != {k: v for k, v in e.items() if k != "paragraphs"}:
                return None   # a title changed: not an article edit amend.py derives here
            out.append({"op": "replace_article", "by": "text comparison", "article": e["article"],
                        "paragraphs": list(e["paragraphs"])})
        prev = e["article"]
    return out


def amendment_edits(b: dict, a: dict) -> dict:
    """{mode, edits, new_acts, problem}: the edits that take the text at REV to the text now."""
    eb, ea = b["edits"] or [], a["edits"] or []
    gazette_new = sorted(set(GAZETTE_NO.findall(a["meta"].get("gazette", "")))
                         - set(GAZETTE_NO.findall(b["meta"].get("gazette", ""))))
    out = {"mode": None, "edits": [], "new_acts": [], "gazette_new": gazette_new, "problem": None}
    if ea[:len(eb)] == eb and len(ea) > len(eb):
        suffix = ea[len(eb):]
        text = copy.deepcopy(b["articles"])
        try:
            amend.apply(text, suffix)
        except amend.EditError as e:
            out.update(mode="unsupported", problem=f"the new edits do not apply to the text at the base: {e}")
            return out
        if text != a["articles"]:
            out.update(mode="unsupported", problem="the new edits applied to the text at the base do not give the "
                                                   "text now (the text was also changed otherwise)")
            return out
        new = []
        for e in suffix:
            if by_act(e) not in new:
                new.append(by_act(e))
        out.update(mode="validated", edits=suffix, new_acts=new)
        return out
    if b["articles"] == a["articles"]:
        out.update(mode="no text change", new_acts=gazette_new)
        return out
    derived = derived_edits(b["articles"], a["articles"])
    why = "the edit list was rewritten" if ea != eb else "the text was fetched or split again"
    if derived is None:
        out.update(mode="unsupported", new_acts=gazette_new,
                   problem=f"{why}, and the change is not expressible as article edits (an article removed, moved, "
                           "or its titles changed): compare by reading")
        return out
    text = copy.deepcopy(b["articles"])
    amend.apply(text, derived)
    assert text == a["articles"]
    out.update(mode="derived from the texts", edits=derived, new_acts=gazette_new,
               problem=None if gazette_new else f"{why}; no new gazette number in meta.json")
    return out


def paragraph_count(articles: list[dict], art: str) -> int:
    return next((len(e["paragraphs"]) for e in articles if e["article"] == art), 0)


def affected_units(edits: list[dict], before: list[dict], after: list[dict]) -> list[dict]:
    """[{provision, effect, by, edit}] per edit: changed, inserted, deleted, replaced, repealed, renumbered or title."""
    out = []
    text = copy.deepcopy(before)
    for e in edits:
        op, art, by = e.get("op"), edit_article(e), e.get("by", "?")
        units: list[tuple[str, str]] = []
        single = paragraph_count(text, art) <= 1 if art and art != "*" else False
        if op == "replace":
            if e.get("field"):
                units.append((f"{art}", "title"))
            elif art == "*":
                units.append(("the whole act", "changed"))
            elif "paragraph" in e and not single:
                prov = f"{art} st. {e['paragraph']}"
                if number_only(e):
                    units.append((prov, "renumbered"))
                else:
                    point = item_of(text, art, e["paragraph"], e.get("new", ""))
                    units.append((f"{prov} tač. {point}" if point else prov, "changed"))
            else:
                units.append((art, "changed"))
        elif op == "replace_paragraph":
            units.append((art if single else f"{art} st. {e['paragraph']}", "changed"))
        elif op in ("delete_paragraph", "not_applied"):
            units.append((f"{art} st. {e['paragraph']}", "deleted"))
        elif op == "insert_paragraph":
            units.append((f"{art} st. {e['after'] + 1}", "inserted"))
        elif op == "replace_article":
            units.append((art, "replaced"))
        elif op == "insert_article":
            units.append((art, "inserted"))
        elif op == "repeal":
            ids = [x["article"] for x in text]
            if art in ids and e.get("through", art) in ids:
                for x in ids[ids.index(art):ids.index(e.get("through", art)) + 1]:
                    units.append((x, "repealed"))
        elif op in ("set_title", "delete_title"):
            units.append((art, "title"))
        try:
            amend.apply(text, [e])
        except amend.EditError:
            pass
        for prov, effect in units:
            out.append({"provision": prov, "effect": effect, "by": by_act(e), "edit": f"{by} {op}"})
    return out


def number_only(edit: dict) -> bool:
    """True where the edit only gives a paragraph its new printed number ('(4) ' to '(3) ', MH-1686): the paragraph keeps
    its words and the act's dates (corpus/README.md, "Validity dates")."""
    label = re.compile(r"^\([0-9]+[a-z]?\) ?$")
    return bool(label.match(edit.get("old", "")) and label.match(edit.get("new", "")))


def item_of(text: list[dict], art: str, n: int, new: str) -> str | None:
    """The label of the list item whose line the replacement text lands in ('a', '3'), if it is one item's line."""
    para = next((x["paragraphs"] for x in text if x["article"] == art), [])
    if not new.strip() or not 1 <= n <= len(para):
        return None
    lines = [ln for ln in new.split("\n") if ln.strip()]
    if len(lines) != 1:
        return None
    m = re.match(r"^\s*[„“\"]?\(?([0-9]+|[^\W\d_]{1,2})[).]\s", lines[0])
    return m.group(1) if m else None


# ---------------------------------------------------------------- provisions and windows

def parts(provision: str) -> tuple | None:
    m = PROVISION.match(provision.strip())
    if not m:
        return None
    return tuple(x for x in m.groups() if x is not None)


def meets(p: str, q: str) -> bool:
    """One provision contains the other ('čl. 2' and 'čl. 2 st. 3'; 'the whole act' meets everything)."""
    if "the whole act" in (p, q):
        return True
    a, b = parts(p), parts(q)
    if a is None or b is None:
        return False
    k = min(len(a), len(b))
    return a[:k] == b[:k]


def bound(record) -> tuple[str | None, str | None]:
    """(ISO date, None) for a known bound, (None, why) for an unknown one, (None, None) for an open end."""
    if not isinstance(record, dict):
        return None, "not recorded"
    if "unrepealed" in record:
        return None, None
    if "unknown" in record:
        return None, f"{record['unknown']} (decided by {record.get('decided_by', '?')})"
    if "date" in record:
        return record["date"], None
    return None, "not recorded"


class Windows:
    """The applicability windows of an act's provisions, from its meta.json `validity` (BihLaw/Temporal.lean)."""

    def __init__(self, rel: str, meta: dict):
        self.rel, self.v = rel, meta.get("validity")

    def _window(self, label: str, applies, ends) -> dict:
        start, swhy = bound(applies)
        stop, ewhy = bound(ends)
        unknown = [f"applies_from of {label}: {swhy}"] if swhy else []
        unknown += [f"ends of {label}: {ewhy}"] if ewhy else []
        return {"label": label, "start": start, "stop": stop, "unknown": unknown}

    def of(self, provision: str) -> list[dict]:
        """Every window the provision's parts have: of each group it meets, and the act's where none covers it."""
        if not isinstance(self.v, dict):
            return [{"label": f"{self.rel} (no validity in meta.json)", "start": None, "stop": None,
                     "unknown": [f"{self.rel}: no validity recorded in meta.json"]}]
        ends = self.v.get("ends")
        out, covered = [], False
        for i, g in enumerate(self.v.get("provisions", []), 1):
            hits = [p for p in g.get("provisions", []) if meets(p, provision)]
            if hits:
                out.append(self._window(f"group{i} ({g.get('by') or 'own date'}: {', '.join(g['provisions'])})",
                                        g.get("applies_from"), ends))
                covered = covered or any(len(parts(h) or ()) <= len(parts(provision) or ()) for h in hits)
        if not covered:
            out.append(self._window(f"{self.rel} (act)", self.v.get("applies_from"), ends))
        return out

    def start_of(self, by: str) -> tuple[str | None, str | None]:
        """When the wording an amending act wrote starts to apply (= the end of the wording before it)."""
        if not isinstance(self.v, dict):
            return None, "no validity recorded in meta.json"
        for g in self.v.get("provisions", []):
            if g.get("by") == by:
                return bound(g.get("applies_from"))
        return None, f"no validity group for {by}"


def compare_windows(left: list[dict], right: list[dict]) -> dict:
    """overlap / no common day / unknown over every pair of windows (Window.overlaps; half-open windows)."""
    verdicts, unknown, known = [], [], []
    for x in left:
        for y in right:
            if x["unknown"] or y["unknown"] or x["start"] is None or y["start"] is None:
                unknown += x["unknown"] + y["unknown"]
                verdicts.append("unknown")
                continue
            start = max(x["start"], y["start"])
            ok = all(stop is None or start < stop for stop in (x["stop"], y["stop"]))
            known.append({"left": x, "right": y, "overlaps": ok, "from": start if ok else None})
            verdicts.append("overlap" if ok else "no common day")
    if "overlap" in verdicts:
        day = min(k["from"] for k in known if k["overlaps"])
        verdict = {"verdict": "overlap", "from": day}
    elif verdicts and all(v == "no common day" for v in verdicts):
        verdict = {"verdict": "no common day"}
    else:
        verdict = {"verdict": "unknown", "unknown": sorted(set(unknown))}
    verdict["known"] = known
    return verdict


# ---------------------------------------------------------------- findings

def jur_key(j: str) -> str:
    return j.lower().replace("canton:", "canton-").replace(" ", "-").translate(str.maketrans("čćšžđ", "ccszd"))  # MH-176: corpus/canton-zenicko-dobojski


def renumbering_map(before: list[dict], after: list[dict], arts: set[str]) -> dict:
    """{(article, paragraph before): paragraph after or None} for the paragraphs of these articles."""
    out = {}
    for (art, unit, _), moved in amendment.computed_shifts(before, after, arts).items():
        if unit == "paragraph":
            for f, t in moved.items():
                out[(art, int(f))] = None if t is None else int(t)
    return out


def map_citation(article: str, shifts: dict, before: list[dict], after: list[dict]) -> tuple[str, str | None]:
    """(the citation in the text now, a note) for a finding's citation recorded on the text before."""
    p = parts(article)
    if not p or len(p) < 2 or not article.strip().startswith(f"{p[0]} st. ") or not p[1].isdigit():
        return article, None   # no paragraph cited: "čl. 2 tač. c" (MH-238)
    art, n = p[0], int(p[1])
    if (art, n) not in shifts:
        return article, None
    m = shifts[(art, n)]
    if m is None:
        return article, f"{art} st. {n}: its text before is not found word for word now (changed or deleted)"
    if m == n:
        return article, None
    now = article.replace(f"{art} st. {n}", f"{art} st. {m}", 1)
    return now, f"renumbered: {art} st. {n} is {art} st. {m} now"


def affected_findings(rel: str, title: str, jur: str, findings: list[dict], units: list[dict],
                      before: list[dict], after: list[dict], windows: dict[str, Windows],
                      titles: dict[tuple, str], start_of) -> list[dict]:
    arts = {parts(u["provision"])[0] for u in units if parts(u["provision"])}
    shifts = renumbering_map(before, after, arts)
    out = []
    for f in findings:
        norms = []
        for i, n in enumerate(f.get("norms", [])):
            act = titles.get((jur_key(str(n.get("jurisdiction", ""))), str(n.get("act", "")).strip().lower()))
            norms.append((i, n, act))
        if not any(act == rel for _, _, act in norms):
            continue
        cites = []
        for i, n, act in norms:
            entry = {"norm": i, "act": act, "article": n.get("article", ""), "now": n.get("article", ""),
                     "notes": [], "affected_by": []}
            if act == rel:
                now, note = map_citation(entry["article"], shifts, before, after)
                entry["now"] = now
                if note:
                    entry["notes"].append(note)
                for u in units:
                    probe = entry["article"] if u["effect"] == "deleted" else now
                    if meets(u["provision"], probe) and u["effect"] != "title":
                        entry["affected_by"].append(f"{u['provision']} {u['effect']} by {u['by']}")
                        if u["effect"] in ("deleted", "replaced", "changed", "repealed"):
                            start, why = start_of(u["by"])
                            entry["notes"].append(f"the wording before {u['by']} applied until "
                                                  + (start if start else f"an unknown day ({why})"))
                        if u["effect"] in ("deleted", "repealed"):
                            entry["gone"] = {"by": u["by"], "date": start, "why": why}
                            entry["notes"] = [x for x in entry["notes"] if "not found word for word" not in x]
            cites.append(entry)
        hit = [c for c in cites if c["affected_by"] or any(x.startswith("renumbered") or "not found" in x
                                                           for x in c["notes"])]
        if not hit:
            continue
        pairs = []
        for x in range(len(cites)):
            for y in range(x + 1, len(cites)):
                a, b = cites[x], cites[y]
                if not (a["affected_by"] or b["affected_by"]) or not a["act"] or not b["act"]:
                    continue
                if a["act"] == b["act"] and a["now"] == b["now"]:
                    continue
                wa, wb = windows_for(a, windows), windows_for(b, windows)
                pairs.append({"left": f"{a['act']} {a['now']}", "right": f"{b['act']} {b['now']}",
                              **compare_windows(wa, wb)})
        unmatched = [c["article"] for c in cites if not c["act"]]
        verdicts = {p["verdict"] for p in pairs}
        summary = "overlap" if "overlap" in verdicts else "no common day" if verdicts == {"no common day"} else \
                  "unknown" if pairs else "no pair to compare"
        out.append({"id": f["id"], "status": f.get("status"), "kind": f.get("kind"), "citations": cites,
                    "pairs": pairs, "windows": summary, "norms_outside_corpus": unmatched,
                    "action": finding_action(f, cites, summary)})
    return out


def windows_for(cite: dict, windows: dict[str, Windows]) -> list[dict]:
    """The windows of a citation in the text now; for a deleted or repealed one, of its last wording, which ends
    when the deleting act applies from (unknown when that is unknown)."""
    w = windows.get(cite["act"])
    if not w:
        return [{"label": cite["act"], "start": None, "stop": None, "unknown": [f"{cite['act']}: not read"]}]
    gone = cite.get("gone")
    if not gone:
        return w.of(cite["now"])
    out = []
    for x in w.of(cite["article"]):
        x = dict(x, label=f"{x['label']}, until {gone['by']} applies", unknown=list(x["unknown"]))
        if gone["date"]:
            x["stop"] = min(x["stop"], gone["date"]) if x["stop"] else gone["date"]
        else:
            x["unknown"].append(f"when {gone['by']} applies from: {gone['why']}")
        out.append(x)
    return out


def finding_action(f: dict, cites: list[dict], windows: str) -> str:
    gone = any(any("deleted" in a or "repealed" in a for a in c["affected_by"]) for c in cites)
    changed = any(c["affected_by"] for c in cites)
    status = f.get("status")
    if not changed:
        return "update the citation (renumbering only; the text cited is unchanged)"
    base = "re-read on the text now"
    if gone:
        base += "; a cited provision is deleted or repealed: if that resolves it, `rejected` (\"resolved by …\")"
    elif status == "certified":
        base += "; certified on the wording before: keep it as of that wording, or file the changed pair for the " \
                "usual certify batch and blind cross-check"
    if windows == "no common day":
        base += "; no common day of application: `not_genuine_of_endsBefore` may reject it (read for carry-over)"
    elif windows == "unknown":
        base += "; a date is unknown: no window conclusion"
    return base


# ---------------------------------------------------------------- one act

def act_delta(rel: str, before: Tree, after: Tree, corpus: list, findings: list[dict], ledger_rows: list[dict],
              titles: dict[tuple, str], folder: Path) -> dict:
    b, a = before.act(rel), after.act(rel)
    if a is None:
        return {"act": rel, "mode": "removed", "actions": [{"kind": "read", "what": "the act was removed from corpus/"}]}
    am = amendment_edits(b, a)
    out = {"act": rel, "title": a["meta"].get("title", ""), "version_before": b["meta"].get("gazette", ""),
           "version_now": a["meta"].get("gazette", ""), "mode": am["mode"], "amending_acts": am["new_acts"],
           "gazette_new": am["gazette_new"], "problem": am["problem"], "edits": len(am["edits"]),
           "affected": [], "lint": None, "validity": {}, "findings": [], "norms": {}, "ledger": [], "actions": []}
    actions = out["actions"]
    if am["mode"] == "unsupported":
        actions.append({"kind": "read", "what": f"amendment comparison unsupported (record it so in the round's "
                                               f"amendment_regression entry): {am['problem']}"})
    if am["mode"] == "no text change":
        actions.append({"kind": "read", "what": "meta.json changed but not the text"})
    edits = am["edits"]
    units = affected_units(edits, b["articles"], a["articles"]) if edits else []
    out["affected"] = units
    # pre/post lint
    if edits:
        # 'repealed' as it was: an article the amendment repeals still has its text in the act before (MH-882)
        meta_b = {**a["meta"], "repealed": b["meta"].get("repealed", {})}
        hits_b = amendment.lint_snapshot(rel, meta_b, b["articles"], None, corpus)
        hits_a = amendment.lint_snapshot(rel, a["meta"], a["articles"], edits, corpus)
        dates = lint_dates(rel, a["meta"], am["new_acts"])
        _, data = amendment.report(rel, [], edits, (b["articles"], a["articles"]), hits_b, hits_a, None,
                                   {"title": out["title"], "amendment": ", ".join(am["new_acts"]), "dates": dates})
        out["lint"] = {k: data[k] for k in ("new", "persisting", "resolved", "unresolved", "renumbering",
                                            "unstated_shifts", "followed")}
        for d in data["new"]:
            todo = (f"probably meant {'item' if d.get('target_item') else 'st.'} {d['now']}; a review aid, not a lint entry" if d["category"] == "shifted_ref"
                    else "a transcription slip to correct, or an error of the amended text that "
                         "scripts/lint/run.py --issue records")
            actions.append({"kind": "read", "what": f"new {d['kind']} defect {d['category']} {d['act']} {d['article']} "
                                                   f"-> {d['target']}: {todo}"})
        for c in data["renumbering"]:
            if not c["agrees"]:
                actions.append({"kind": "read", "what": f"renumbering clause of {c['by']} on {c['article']} does not "
                                                       f"agree with the text: {'; '.join(c['problems'])}"})
    # dates
    out["validity"] = validity_section(rel, a, units, am["new_acts"], folder, actions)
    # findings
    win = Windows(rel, a["meta"])
    windows = {rel: win}
    for f in findings:
        cited = {titles.get((jur_key(str(n.get("jurisdiction", ""))), str(n.get("act", "")).strip().lower()))
                 for n in f.get("norms", [])}
        if rel not in cited:
            continue
        for other in sorted(x for x in cited if x and x not in windows):
            windows[other] = Windows(other, after.json(f"corpus/{other}/meta.json", {}))
    out["findings"] = affected_findings(rel, out["title"], a["meta"].get("jurisdiction", ""), findings, units,
                                        b["articles"], a["articles"], windows, titles, win.start_of)
    for f in out["findings"]:
        actions.append({"kind": "reanalyse", "what": f"{f['id']} ({f['status']}; windows: {f['windows']}): "
                                                    f"{f['action']}"})
    # norms
    arts = {parts(u["provision"])[0] for u in units if parts(u["provision"])}
    norms = a["norms"]
    if norms is None:
        out["norms"] = {"extracted": False}
    else:
        hit = [n.get("id") for n in norms if any(meets(u["provision"], n.get("article", "")) for u in units
                                                  if u["effect"] != "title")]
        new_arts = sorted({parts(u["provision"])[0] for u in units if u["effect"] == "inserted"
                           and parts(u["provision"])} - {n.get("article", "").split(" st.")[0] for n in norms})
        out["norms"] = {"extracted": True, "affected": hit, "articles_without_norms": new_arts}
        if hit or new_arts or any(u["effect"] == "inserted" for u in units):
            provs = sorted({u["provision"] for u in units if u["effect"] not in ("title", "deleted")})
            actions.append({"kind": "reanalyse", "what": f"re-extract the norms of {', '.join(provs) or 'the act'} "
                                                        f"({len(hit)} norms cite them now; deleted provisions' norms "
                                                        "go), then run scripts/corpus/coverage.py"})
    # ledger
    for row in ledger_rows:
        if row.get("act") != rel:
            continue
        for tech, t in sorted(row.get("techniques", {}).items()):
            for e in t.get("entries", []):
                if e.get("derived") or e.get("state") == "pending":
                    continue
                provs = e.get("provisions") or []
                hit = e.get("whole_act") or any(meets(p, u["provision"]) for p in provs for u in units)
                out["ledger"].append({"technique": tech, "issue": e.get("issue"), "state": e.get("state"),
                                      "provisions": provs, "whole_act": bool(e.get("whole_act")),
                                      "verdict": "recheck" if hit or not units else "untouched"})
    rechecks = [e for e in out["ledger"] if e["verdict"] == "recheck"]
    if rechecks:
        actions.append({"kind": "reanalyse", "what": "recheck in the round's applicable-analysis record: "
                        + ", ".join(f"{e['technique']} ({e['issue']})" for e in rechecks)})
    return out


def lint_dates(rel: str, meta: dict, new_acts: list[str]) -> dict:
    """amendment.py's `dates` from the validity records (known dates only; the rest is printed unknown)."""
    out = {}
    v = meta.get("validity") or {}
    pub = meta.get("published") or {}
    if pub.get("date"):
        out["base_published"] = {"date": pub["date"], "evidence": "gazette"}
    d, _ = bound(v.get("in_force"))
    if d:
        out["base_in_force"] = {"date": d, "evidence": v["in_force"].get("evidence", "")}
    group = next((g for g in v.get("provisions", []) if new_acts and g.get("by") == new_acts[-1]), None)
    if group:
        for key, name in (("published", "amendment_published"), ("in_force", "amendment_in_force"),
                          ("applies_from", "amendment_applied_from")):
            d, _ = bound(group.get(key))
            if d:
                out[name] = {"date": d, "evidence": group[key].get("evidence", "gazette")}
    return out


def validity_section(rel: str, a: dict, units: list[dict], new_acts: list[str], folder: Path,
                     actions: list[dict]) -> dict:
    v = a["meta"].get("validity")
    out = {"recorded": isinstance(v, dict), "problems": [], "unknown": [], "groups": {}, "lean": None}
    if not isinstance(v, dict):
        if new_acts:
            actions.append({"kind": "record", "what": "add meta.json `validity` (corpus/README.md 'Validity dates'): "
                            "the act's dates and one `provisions` group per new amending act ("
                            + ", ".join(new_acts) + "), each date known with evidence or `unknown` with `decided_by`"})
        return out
    problems, unknown, _ = validity.check_act(validity.Act(folder))
    out["problems"], out["unknown"] = problems, unknown
    for p in problems:
        actions.append({"kind": "record", "what": f"validity: {p}"})
    for by in new_acts:
        group = next((g for g in v.get("provisions", []) if g.get("by") == by), None)
        want = sorted({u["provision"] for u in units if u["by"] == by and u["effect"] in
                       ("changed", "inserted", "replaced")})
        if group is None:
            out["groups"][by] = {"recorded": False, "expected": want}
            actions.append({"kind": "record", "what": f"validity: no `provisions` group with by {by!r}; list "
                                                     f"{', '.join(want) or 'its provisions'} with its dates (known "
                                                     "with evidence, or unknown with decided_by)"})
            continue
        # An amending act may have several groups (provisions with different days of application, e.g. FBiH 1/26 on
        # the rulebook on space, equipment and staff, MH-516): what any of them lists is recorded.
        listed = [q for g in v.get("provisions", []) if g.get("by") == by for q in g.get("provisions", [])]
        missing = [p for p in want if not any(meets(q, p) for q in listed)]
        dates = {k: (bound(group.get(k))[0] or "unknown") for k in ("published", "in_force", "applies_from")}
        out["groups"][by] = {"recorded": True, "provisions": listed, "missing": missing, "dates": dates}
        if missing:
            actions.append({"kind": "record", "what": f"validity group {by}: add {', '.join(missing)}"})
    if folder.is_relative_to(ROOT / "corpus"):
        import validity_lean
        try:
            files = validity_lean.render([folder])
        except validity_lean.GenerationError as e:
            files, out["lean"] = {}, f"not generated: {e}"
        for path, text in files.items():
            if path.parent != validity_lean.OUT:
                continue
            current = path.exists() and path.read_text(encoding="utf8") == text
            out["lean"] = f"{path.relative_to(ROOT)}: " + ("current" if current else "stale")
            if not current:
                actions.append({"kind": "record", "what": "run python3 scripts/corpus/validity_lean.py and commit "
                                                         f"{path.relative_to(ROOT)}"})
    return out


# ---------------------------------------------------------------- the round

def act_titles(tree_root: Path) -> dict[tuple, str]:
    out = {}
    for meta in sorted((tree_root / "corpus").glob("*/*/meta.json")):
        m = json.loads(meta.read_text(encoding="utf8"))
        rel = meta.parent.relative_to(tree_root / "corpus").as_posix()
        out[(jur_key(m.get("jurisdiction", rel.split("/")[0])), m.get("title", "").strip().lower())] = rel
    return out


def build(issue: str, acts: list[str], before: Tree, after_root: Path, corpus: list, base: str) -> dict:
    after = Tree(after_root)
    findings = findings_store.load(after_root, [])
    ledger_rows = before.jsonl(LEDGER) or []
    titles = act_titles(after_root)
    deltas = [act_delta(rel, before, after, corpus, findings, ledger_rows, titles, after_root / "corpus" / rel)
              for rel in acts]
    return {"issue": issue, "base": base, "acts": deltas, "totals": totals(deltas)}


def totals(deltas: list[dict]) -> dict:
    t = {"acts": len(deltas), "amending_acts": sum(len(d.get("amending_acts", [])) for d in deltas),
         "unsupported": sum(d.get("mode") == "unsupported" for d in deltas),
         "affected_provisions": sum(len(d.get("affected", [])) for d in deltas),
         "defects_new": sum(len((d.get("lint") or {}).get("new", [])) for d in deltas),
         "defects_resolved": sum(len((d.get("lint") or {}).get("resolved", [])) for d in deltas),
         "findings_affected": sum(len(d.get("findings", [])) for d in deltas),
         "ledger_rechecks": sum(sum(e["verdict"] == "recheck" for e in d.get("ledger", [])) for d in deltas),
         "open_records": sum(sum(x["kind"] == "record" for x in d.get("actions", [])) for d in deltas)}
    return t


def markdown(report: dict) -> str:
    t = report["totals"]
    lines = [f"# Maintenance delta, {report['issue']}", "",
             f"Generated by `python3 scripts/maintenance/delta.py` against `{report['base']}`; mechanical, no legal "
             "conclusion (docs/method/maintenance.md, 'Maintenance: amendments').", "",
             f"Acts changed: {t['acts']}; new amending acts: {t['amending_acts']}; comparisons unsupported: "
             f"{t['unsupported']}; affected provisions: {t['affected_provisions']}; defects new {t['defects_new']}, "
             f"resolved {t['defects_resolved']}; findings affected: {t['findings_affected']}; ledger entries to "
             f"recheck: {t['ledger_rechecks']}; records still missing: {t['open_records']}.", ""]
    for d in report["acts"]:
        lines += [f"## {d['act']}", "", f"{d.get('title', '')}. Version {d.get('version_before', '')!r} → "
                  f"{d.get('version_now', '')!r}; amending acts {', '.join(d.get('amending_acts', [])) or 'none'}; "
                  f"edits: {d.get('edits', 0)} ({d['mode']})" + (f"; {d['problem']}" if d.get("problem") else "") + ".", ""]
        if d.get("affected"):
            lines.append("Affected provisions: " + "; ".join(f"{u['provision']} {u['effect']} ({u['by']})"
                                                             for u in d["affected"]) + ".")
            lines.append("")
        lt = d.get("lint")
        if lt:
            lines.append(f"Lint before/after: new {len(lt['new'])} (stale "
                         f"{sum(x['kind'] == 'stale' for x in lt['new'])}), persisting {len(lt['persisting'])}, "
                         f"resolved {len(lt['resolved'])}; renumbering clauses {len(lt['renumbering'])} "
                         f"({sum(c['agrees'] for c in lt['renumbering'])} agree); unstated shifts "
                         f"{len(lt['unstated_shifts'])}.")
            for x in lt["new"]:
                lines.append(f"- new ({x['kind']}): {x['category']} {x['article']} {x['quote']!r} → {x['target']}")
            for x in lt["resolved"]:
                lines.append(f"- resolved: {x['category']} {x['article']} {x['quote']!r} → {x['target']}")
            lines.append("")
        v = d.get("validity") or {}
        if v:
            groups = "; ".join(f"{by}: " + (", ".join(f"{k} {g['dates'][k]}" for k in g["dates"]) if g["recorded"]
                                            else "not recorded") for by, g in v.get("groups", {}).items())
            lines.append(f"Dates: validity {'recorded' if v.get('recorded') else 'not recorded'}"
                         + (f"; {groups}" if groups else "") + (f"; Lean {v['lean']}" if v.get("lean") else "")
                         + f"; unknown dates {len(v.get('unknown', []))}.")
            lines.append("")
        for f in d.get("findings", []):
            lines.append(f"- {f['id']} ({f['status']}): windows {f['windows']}")
            for c in f["citations"]:
                if c["affected_by"] or c["notes"]:
                    lines.append(f"  - {c['act']} {c['article']}" + (f" (now {c['now']})" if c["now"] != c["article"]
                                                                       else "")
                                 + (f": {'; '.join(c['affected_by'])}" if c["affected_by"] else "")
                                 + (f" [{'; '.join(c['notes'])}]" if c["notes"] else ""))
            for p in f["pairs"]:
                what = f"overlap from {p['from']}" if p["verdict"] == "overlap" else p["verdict"]
                if p["verdict"] == "unknown":
                    what += ": " + "; ".join(p["unknown"])
                lines.append(f"  - {p['left']} × {p['right']}: {what}")
        if d.get("findings"):
            lines.append("")
        if d.get("ledger"):
            lines.append("Ledger entries at the base: " + "; ".join(
                f"{e['technique']} {e['issue']} ({', '.join(e['provisions']) or 'whole act'}): {e['verdict']}"
                for e in d["ledger"]) + ".")
            lines.append("")
        lines.append("Actions:" + ("" if d["actions"] else " none"))
        lines += [f"- [{x['kind']}] {x['what']}" for x in d["actions"]]
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def lean_ident(s: str) -> str:
    out = re.sub(r"[^A-Za-z0-9]+", "_", s).strip("_")
    return out if out and not out[0].isdigit() else "x_" + out


def lean_date(iso: str) -> str:
    y, m, d = (int(x) for x in iso.split("-"))
    return f"⟨{y}, {m}, {d}⟩"


def lean_module(report: dict, name: str) -> str:
    """Each known window comparison as a theorem about `Window.overlaps`, checked by `decide`."""
    lines = ["import BihLaw.Temporal", "",
             f"/-! Maintenance delta {report['issue']} (generated by scripts/maintenance/delta.py; do not edit).",
             "", "Each theorem states what `Window.overlaps` gives for two applicability windows `[applies_from, ends)`",
             "of provisions a finding cites, as `meta.json` `validity` records them. A comparison with an unknown date",
             "is not stated: unknown dates stay open terms. -/", "",
             f"namespace BihLaw.Maintenance.{name}", "open BihLaw", ""]
    count = 0
    for d in report["acts"]:
        for f in d.get("findings", []):
            for pi, p in enumerate(f["pairs"], 1):
                for ki, k in enumerate(p["known"], 1):
                    base = lean_ident(f"{f['id']}_{pi}_{ki}").lower()
                    stop = lambda w: f"some {lean_date(w['stop'])}" if w["stop"] else "none"  # noqa: E731
                    lines += [f"/-- {f['id']}: {p['left']} ({k['left']['label']}) and {p['right']} "
                              f"({k['right']['label']}). -/",
                              f"def {base}_left : Window := ⟨{lean_date(k['left']['start'])}, {stop(k['left'])}⟩",
                              f"def {base}_right : Window := ⟨{lean_date(k['right']['start'])}, {stop(k['right'])}⟩",
                              f"theorem {base}_overlaps : {base}_left.overlaps {base}_right = "
                              f"{'true' if k['overlaps'] else 'false'} := by decide", ""]
                    count += 1
    if not count:
        lines += ["-- no comparison with known dates", ""]
    lines.append(f"end BihLaw.Maintenance.{name}")
    return "\n".join(lines) + "\n"


def lean_index() -> str:
    mods = sorted(p.stem for p in LEAN_DIR.glob("*.lean"))
    return "\n".join(f"import BihLaw.Maintenance.{m}" for m in mods) + "\n"


def merge_base() -> str:
    r = subprocess.run(["git", "merge-base", "HEAD", "origin/main"], cwd=ROOT, capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit("no merge-base with origin/main; give --since REV")
    return r.stdout.strip()


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="*", help="corpus paths (default: every act changed since REV)")
    ap.add_argument("--issue", required=True, help="the maintenance issue (MH-123)")
    ap.add_argument("--since", help="the revision before the round (default: merge-base of HEAD and origin/main)")
    ap.add_argument("--md", help="write the markdown report here (documentation/maintenance/<issue>.md)")
    ap.add_argument("--json", help="write the JSON report here")
    ap.add_argument("--lean", help="write the window comparisons as a Lean module (BihLaw/Maintenance/<Name>.lean)")
    ap.add_argument("--strict", action="store_true", help="exit 1 while a `record` action is open")
    args = ap.parse_args(argv)
    rev = args.since or merge_base()
    before = Tree(rev=rev)
    acts = [a.strip("/").removeprefix("corpus/") for a in args.acts] or changed_acts(before, rev)
    report = build(args.issue, acts, before, ROOT, lint.load_acts(), rev)
    text = markdown(report)
    sys.stdout.write(text)
    if args.md:
        Path(args.md).parent.mkdir(parents=True, exist_ok=True)
        Path(args.md).write_text(text, encoding="utf8")
    if args.json:
        Path(args.json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json).write_text(json.dumps(report, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    if args.lean:
        path = Path(args.lean)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(lean_module(report, path.stem), encoding="utf8")
        if path.resolve().parent == LEAN_DIR:
            LEAN_INDEX.write_text(lean_index(), encoding="utf8")
    return 1 if args.strict and report["totals"]["open_records"] else 0


if __name__ == "__main__":
    sys.exit(main())
