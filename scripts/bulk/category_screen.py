#!/usr/bin/env python3
"""MH-538: a bulk screen of the triage's category leads (`finite_case`) and composition leads (`joint_compliance`)
of a batch, to cut the reading to the leads where two rules of one act may sort one case differently. Read-only:
it writes leads and reason classes, never a finding, a schedule or a search.

    python3 scripts/bulk/category_screen.py documentation/bulk/mh-509            # writes steps/category-screen.jsonl
    python3 scripts/bulk/category_screen.py documentation/bulk/mh-509 --summary  # counts per class
    python3 scripts/bulk/category_screen.py documentation/bulk/mh-509 --text pair  # the leads of one class, quoted
    python3 scripts/bulk/category_screen.py corpus/rs/ACT … [--summary|--text pair]  # acts triaged now, on stdout only

Each lead (one provision the triage marked, `steps/triage.jsonl`) gets one class, the first that holds:

- `sanction`: a penal provision (a fine or a misdemeanour by kind of offender): the category sorts who is fined
  and how much, which no other rule of the act answers differently;
- `delegated`: the provision leaves the sorting to another act or body ('propisuje', 'pravilnikom', 'bliže
  uređuje', 'standardima i normativima'): the cases and their outcomes are not in this act;
- `open`: the sorting is by an open criterion with no values in the act ('u zavisnosti od vrste i stepena
  smetnji', 'zavisno od složenosti'): an open term, no finite type to search;
- `pair`: another deontic provision of the same article (or one the lead refers to by number) names the same
  category value and has another modality (a permission against a prohibition or a duty) or another count: two
  rules that may sort one case differently, to be read;
- `single`: none of the above: a category word in one rule that nothing in its article sets against.

Composition leads (the number or share of members of one body) are classed the same way, with `pair` when another
provision of the article (or a referred one) fixes a number or share for the same body.

Cyrillic text and headings are read in Latin letters (`scripts/cyrillic.py`), as the triage reads them (MH-1446).

The patterns over-match and miss: a class is a reason to read or not, never a search. A record entry built on these
classes covers the provisions it names, as `unsupported` with the class's reason, or as read.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/bulk"))
sys.path.insert(0, str(ROOT / "scripts/ledger"))
sys.path.append(str(ROOT / "scripts"))  # last: scripts/queue.py must not hide the standard module

from cyrillic import read  # noqa: E402
from triage import act_id, units, CATEGORY, COMPOSITION, read_jsonl, triage  # noqa: E402

VERSION = 1
SANCTION = re.compile(r"kazn[aeiou]m?\b|kazniće se|kaznit će se|kaznice se|prekršaj|novčan\w* kazn", re.I)
DELEGATE = re.compile(r"\bpropis(?:uje|uju|ati|at će|aće|ano)\b|pravilnik\w*|bliže\s+(?:uređ|propis|utvrđ|odre)|"
                      r"standard\w* i normativ\w*|\bodlukom\b|\baktom\b|\bstatutom\b|uputstv\w*|\butvrđuje\b|"
                      r"\butvrdi(?:t)?\b|\buređuje\b|kolektivn\w* ugovor\w*", re.I)
OPEN = re.compile(r"(?:u zavisnosti od|zavisno od|ovisno o|prema)\s+(?:vrst\w*|stepen\w*|složenost\w*|okolnost\w*|"
                  r"potreb\w*|težin\w*|prirod\w*|obim\w*|karakter\w*|specifičnost\w*|mogućnost\w*|uslov\w*|uvjet\w*)", re.I)
VALUE = re.compile(r"(?:kategorij\w*|vrst\w*|razred\w*)\s+([A-ZČĆŠĐŽa-zčćšđž0-9]+(?:\s+[a-zčćšđž]+)?)", re.I)
COUNT = re.compile(r"\b(\d+)\s*(%|član|predstavnik|mjest|sudij|učenik|dan|mjesec|godin)", re.I)
REF = re.compile(r"(?:iz|u|prema)\s+(?:stava|st\.)\s*\(?(\d+)\)?", re.I)
DEONTIC = {"obligation", "prohibition", "permission"}


def art_of(cite: str) -> str:
    m = re.match(r"čl\. [0-9IVXLC]+[a-z]?", cite)
    return m.group(0) if m else cite


def para_of(cite: str) -> str | None:
    m = re.match(r"čl\. [0-9IVXLC]+[a-z]? st\. (\d+)", cite)
    return m.group(1) if m else None


def screen_act(act: str, leads: dict, root: Path = ROOT) -> list[dict]:
    d = root / "corpus" / act
    arts = read_jsonl(d / "articles.jsonl")
    norms = read_jsonl(d / "norms.jsonl")
    heading = {a["article"]: read(f"{a.get('part', '')} {a.get('section', '')} {a.get('heading', '')}") for a in arts}
    modality: dict[str, set] = defaultdict(set)
    for n in norms:
        modality[n["article"]].add(n["modality"])
    text, by_art = {}, defaultdict(list)
    for art, cite, t, lead in units(arts):
        text[cite] = f"{lead} {t}" if lead else t
        by_art[art].append(cite)

    def mods(cite: str) -> set:
        return modality.get(cite) or modality.get(re.sub(r" tač\. .*$", "", cite)) or set()

    out = []
    for tech, pattern in (("finite_case", CATEGORY), ("joint_compliance", COMPOSITION)):
        for cite in leads.get(tech, []):
            t = text.get(cite, "")
            art = art_of(cite)
            m = pattern.search(t)
            row = {"act": act, "technique": tech, "provision": cite, "words": m.group(0) if m else "",
                   "modality": sorted(mods(cite)), "with": []}
            refs = {f"{art} st. {r}" for r in REF.findall(t)}
            sibs = [c for c in by_art[art] if c != cite] + sorted(c for c in text if para_of(c) and
                                                                     f"{art} st. {para_of(c)}" in refs and art_of(c) == art)
            sibs = list(dict.fromkeys(sibs))
            if SANCTION.search(t) or SANCTION.search(heading.get(art, "")):
                row["class"] = "sanction"
            elif DELEGATE.search(t):
                row["class"] = "delegated"
            elif tech == "finite_case" and OPEN.search(t) and not VALUE.search(OPEN.sub(" ", t)):
                row["class"] = "open"
            else:
                if tech == "finite_case":
                    vals = {v.lower() for v in VALUE.findall(t)}
                    for c in sibs:
                        u = text[c]
                        if not (mods(c) & DEONTIC):
                            continue
                        same = vals & {v.lower() for v in VALUE.findall(u)}
                        if same and (mods(c) != mods(cite) or set(COUNT.findall(u)) != set(COUNT.findall(t))):
                            row["with"].append(c)
                else:
                    for c in sibs:
                        if COMPOSITION.search(text[c]) and mods(c) & (DEONTIC | {"definition", "competence"}):
                            row["with"].append(c)
                row["class"] = "pair" if row["with"] else "single"
            out.append(row)
    return out


def screen(directory: Path, root: Path = ROOT) -> list[dict]:
    rows = []
    for r in read_jsonl(directory / "steps/triage.jsonl"):
        if (root / "corpus" / r["act"] / "articles.jsonl").exists():
            rows += screen_act(r["act"], r.get("leads", {}), root)
    return rows


def screen_acts(acts: list[str], root: Path = ROOT) -> list[dict]:
    """The leads of acts triaged now, for work that has no batch."""
    rows = []
    for a in acts:
        act = act_id(a, root)
        rows += screen_act(act, triage(act, root, sched={})["leads"], root)
    return rows


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("paths", nargs="+", metavar="BATCH|ACT_DIR", help="one batch directory, or act directories")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--text", metavar="CLASS")
    args = ap.parse_args(argv)
    first = Path(args.paths[0])
    directory = first if first.is_absolute() else ROOT / first
    batch = (directory / "steps/triage.jsonl").exists()
    if batch and len(args.paths) > 1:
        ap.error("one batch, or act directories, not both")
    rows = screen(directory) if batch else screen_acts(args.paths)
    if args.summary:
        c = Counter((r["technique"], r["class"]) for r in rows)
        for k in sorted(c):
            print(f"{k[0]:17} {k[1]:10} {c[k]}")
        return 0
    if args.text:
        for r in rows:
            if r["class"] == args.text:
                print(json.dumps(r, ensure_ascii=False))
        return 0
    if not batch:
        for r in rows:
            print(json.dumps(r, ensure_ascii=False, sort_keys=True))
        return 0
    out = directory / "steps/category-screen.jsonl"
    body = "".join(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n" for r in rows)
    if not out.exists() or out.read_text(encoding="utf8") != body:
        out.write_text(body, encoding="utf8")
        print(f"category screen: {len(rows)} leads written to {out.relative_to(ROOT)}")
    else:
        print("category screen: unchanged")
    return 0


if __name__ == "__main__":
    sys.exit(main())
