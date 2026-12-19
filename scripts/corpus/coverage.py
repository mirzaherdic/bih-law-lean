#!/usr/bin/env python3
"""Subdivision-level norm extraction coverage (MH-345). Read-only: it never changes norms.jsonl.

  coverage.py [ACT_DIR ...]            Markdown report (default: every act with a norms.jsonl)
  coverage.py --json [ACT_DIR ...]     the same as JSON
  coverage.py --summary [ACT_DIR ...]  the metrics table only
  coverage.py --check [ACT_DIR ...]    validate coverage.jsonl review records only; exit 1 if one is invalid

`check_norms.py` asks for one norm per article. That says nothing about the article's other paragraphs and
list items: an article whose st. 1 has a norm and whose st. 2 was never read passes. This report goes one level
down. Each numbered article of an act is split into provision units, keyed as norms cite them:

- article `čl. 12`; a second entry printed with the same number `čl. 12@2` (RS Zakon o srednjem obrazovanju
  čl. 173a, FBiH Odluka 90/17 čl. 10);
- paragraph `čl. 12 st. 2`: the paragraph check_norms.paragraph_index finds for "st. 2" ("(2)", "2. Title", or the
  second paragraph of an article that numbers none); `čl. 12` for an article of one paragraph printed without a
  number; `čl. 12 ¶3` (third entry of `paragraphs`) for a paragraph no "st. P" reaches: an unnumbered paragraph
  among numbered ones, or one that repeats the printed number of an earlier one (FBiH Odluka o superviziji čl. 24);
- list item `čl. 12 st. 2 tač. b` (`čl. 12 tač. b` in an article of one paragraph): the top-level items of a
  paragraph's list (scripts/lint/run.py items_of: regularly labelled, nested lists by their top level), only when
  every top-level item is printed "1)", "a)", "(1)" or "(a)" with a Latin letter or a number and
  check_norms.list_item finds it at that line. Lists printed "1.", with dashes, in Cyrillic letters, with irregular
  labels or two-letter labels have no `tač.` form (corpus/README.md; two-letter labels: corpus/conventions/banking.md):
  their paragraph is the smallest unit.
  A line that starts with "(N)" and continues a sentence (the line before ends without ":", ";" or "." and N is
  neither 1 nor the next "(N)" label: "u roku od trideset\\n(30) dana") is no item; a number printed with no space
  before its word ("18.trudnici") is an item "18." (MH-360).

A norm is linked to the unit its `article` names exactly (a paragraph or item; an article only when it has a single
paragraph), and to every unit a piece of its verbatim `quote` shares at least 12 characters with (a quote that copies
items a) to e) links each of them; a piece found more than once links only the smallest unit holding every
occurrence; a piece shorter than 12 characters links nothing). A unit holding a linked unit is linked too. Linking never
flows down: a norm on `čl. 12` or `čl. 12 st. 2` alone says nothing about the items it does not quote.

Each paragraph and item unit gets one class:

- `linked`: a norm is linked to it (or to a unit inside it);
- `reviewed`: a review record in the act's `coverage.jsonl` covers it (or a unit around it): `covered` names the
  norms that carry it (a norm on the paragraph that summarises a list), `no_norm` says why it has none;
- `unread`: neither it nor any unit around it has a norm or record: the text was not extracted (in an act whose
  meta.json has `norms_partial`, the class is still `unread`, reported as partial);
- `ambiguous`: only a unit around it has a norm (`parent only`: the norm may summarise it, or it may have been
  skipped), or it is a paragraph whose list has no `tač.` form and fewer norms are linked to it than it has items.

The classes are exclusive, in this order: a unit with a linked norm is `linked` even when a review record covers it
too (MH-360: intended, a norm is the stronger evidence), so `reviewed` counts only units a record alone reads. A record
on a linked paragraph still counts: it settles a list with no `tač.` form that has fewer norms than items, which is
otherwise `ambiguous`.

Deleted provisions ("(brisano)", meta.json `repealed`) and entries that are not numbered articles ("preambula",
"Aneks I", "Prilog 1") are left out; norms on an annex (`Prilog 1 tač. 5.2.3`) are not counted as unresolved, as
check_norms asks for a norm on each row and note of a table annex (MH-462). Nothing here is verified coverage except `linked` and `reviewed`; the report never fails on
missing coverage (legacy acts first need remediation), only `--check` fails, on an invalid review record.

Review records, one JSON object per line of `corpus/<jurisdiction>/<act>/coverage.jsonl`:

  {"provision": "čl. 12 st. 2", "status": "covered", "norms": ["state/…#cl-12-1"], "note": "…", "issue": "MH-345"}
  {"provision": "čl. 12 st. 3", "status": "no_norm", "note": "…", "issue": "MH-345"}

`provision` is a unit key printed by this report; `norms` (status `covered` only) are ids in the act's norms.jsonl on
the same article; `note` says what was read and why; `issue` is the session's issue. A record covers the unit and the
units inside it. A `no_norm` record on a unit a norm is linked to is invalid, as is a record whose key no longer
names a unit (re-run the report after re-ingesting an act).
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_norms  # noqa: E402

ROOT = check_norms.ROOT
CORPUS = check_norms.CORPUS
_spec = importlib.util.spec_from_file_location("lint_run", ROOT / "scripts" / "lint" / "run.py")
lint = importlib.util.module_from_spec(_spec)
sys.modules["lint_run"] = lint
_spec.loader.exec_module(lint)

CLASSES = ["linked", "reviewed", "unread", "ambiguous"]
ADDRESSABLE_STYLES = {"num)", "let)", "(num)", "(let)"}
RECORD_FIELDS = {"provision", "status", "norms", "note", "issue"}
STATUSES = {"covered", "no_norm"}
MIN_PIECE = 12   # a quote piece shorter than this ("Ugovorni organ", "dužan je") places a norm nowhere


@dataclass
class Unit:
    key: str
    level: str               # "article", "paragraph", "item"
    start: int               # span in the article's text ("\n".join(paragraphs))
    end: int
    parent: "Unit | None" = None
    children: list["Unit"] = field(default_factory=list)
    deleted: bool = False
    note: str = ""           # why it has no st./tač. form, or what list it holds
    unaddressed_items: int = 0   # top-level list items with no tač. form (paragraphs only)
    direct: set[str] = field(default_factory=set)   # ids of norms whose `article` names it
    quoted: set[str] = field(default_factory=set)   # ids of norms a quote piece places in it
    record: dict | None = None
    cited: bool = False      # articles: a norm was resolved to this article (on any of its provisions)
    whole: set[str] = field(default_factory=set)    # articles: ids of norms whose `article` is "čl. N" alone
    cls: str = ""
    why: str = ""

    def ancestors(self):
        u = self.parent
        while u is not None:
            yield u
            u = u.parent

    def descendants(self):
        for c in self.children:
            yield c
            yield from c.descendants()

    @property
    def norms(self) -> set[str]:
        return self.direct | self.quoted


@dataclass
class Entry:
    key: str          # "čl. 12" or "čl. 12@2"
    name: str         # "čl. 12"
    index: int        # position in articles.jsonl
    paragraphs: list[str]
    text: str
    unit: Unit
    units: list[Unit]  # article, then paragraphs and their items in text order


def norm_map(text: str) -> tuple[str, list[int]]:
    """Whitespace-normalised text (as check_norms.norm_ws) and, per character, its offset in `text`."""
    out, idx = [], []
    space = True
    for i, ch in enumerate(text):
        if ch.isspace():
            if not space:
                out.append(" ")
                idx.append(i)
            space = True
        else:
            out.append(ch)
            idx.append(i)
            space = False
    while out and out[-1] == " ":
        out.pop()
        idx.pop()
    return "".join(out), idx


def deleted_text(text: str) -> bool:
    text = re.sub(r"^\s*[„“\"]?\(\d+\)\s*", "", text)
    return bool(check_norms.REPEALED.match(check_norms.strip_quotes(check_norms.norm_ws(text))))


def build_entry(e: dict, index: int, key: str, repealed: set[str]) -> Entry:
    paras = e["paragraphs"]
    text = "\n".join(paras)
    art = Unit(key, "article", 0, len(text))
    art.deleted = e["article"] in repealed or (bool(paras) and deleted_text(" ".join(paras)))
    units = [art]
    # paragraph keys: the smallest P whose "st. P" check_norms resolves to that paragraph
    printed = [int(m.group(1)) for p in paras if (m := re.match(r"[„“\"]?\((\d+)\)", p))]
    top = max([len(paras)] + printed)
    number: dict[int, int] = {}
    for st in range(1, top + 1):
        i = check_norms.paragraph_index(paras, str(st))
        if i is not None and i not in number:
            number[i] = st
    facts = lint.article_facts({"article": e["article"], "paragraphs": paras})
    pos = 0
    for i, p in enumerate(paras):
        start, end = pos, pos + len(p)
        pos = end + 1
        if len(paras) == 1 and not re.match(r"[„“\"]?\(1\)", p):
            pkey, note = key, ""
        elif i in number:
            pkey, note = f"{key} st. {number[i]}", ""
        else:
            pkey = f"{key} ¶{i + 1}"
            m = re.match(r"[„“\"]?\((\d+)\)", p)
            note = (f"repeats the printed number ({m.group(1)}) of an earlier paragraph" if m
                    else "unnumbered paragraph among numbered ones") + ": no st. form, norms cite it on the article"
        unit = Unit(pkey, "paragraph", start, end, parent=art, note=note)
        unit.deleted = art.deleted or deleted_text(p)
        art.children.append(unit)
        units.append(unit)
        add_items(unit, p, start, facts.items[i] if i < len(facts.items) else None, units)
    return Entry(key, e["article"], index, paras, text, art, units)


UNSPACED_NUM = re.compile(r"(\d+)\.(?=[a-zčćžšđ]{2})")


def item_style(line: str) -> tuple[str, str, str] | None:
    """lint.item_style, and a number label printed with no space before its word ("18.trudnici", FBiH Zakon o radu
    čl. 171 st. 1; MH-360) read as a "num." item, as lint reads "k.otkaznom" as "let."."""
    st = lint.item_style(line)
    if st is None and (m := UNSPACED_NUM.match(lint.latin(line.strip()))):
        return "num.", m.group(1), line.strip()[m.start(1):m.end(1)]
    return st


def list_lines(lines: list[tuple[int, str]]) -> list[tuple[int, tuple[str, str, str]]]:
    """(offset, item_style) of a paragraph's item lines after its first. A line that starts with "(N)" and continues
    a sentence is no item (MH-360: "u roku od trideset\\n(30) dana", a line break of the source): the line before it
    ends without ":", ";" or "." and N is neither 1 nor the label after the last "(N)" item."""
    found, last, prev = [], 0, lines[0][1] if lines else ""
    for at, ln in lines[1:]:
        if not ln.strip():
            continue
        st = item_style(ln)
        if st and st[0] == "(num)":
            n = int(st[1])
            if not prev.rstrip().endswith((":", ";", ".")) and n not in (1, last + 1):
                st = None
            else:
                last = n
        if st:
            found.append((at, st))
        prev = ln
    return found


def add_items(par: Unit, p: str, offset: int, items, units: list[Unit]) -> None:
    """Item units of a paragraph whose top-level list has a tač. form; otherwise a note on the paragraph."""
    if items is None or not items.raw:
        return
    lines, pos = [], 0
    for ln in p.split("\n"):
        lines.append((pos, ln))
        pos += len(ln) + 1
    found = list_lines(lines)
    if not found:
        return
    if items.kind is None:
        par.note = f"list not read ({items.why}): no tač. form"
        first = item_style(lines[0][1])
        par.unaddressed_items = sum(1 for _, st in found if st[0] == found[0][1][0]) + (
            1 if first and first[0] == found[0][1][0] else 0)   # a paragraph that is itself an item (RS acts)
        return
    style = found[0][1][0]
    top = [(at, st) for at, st in found if st[0] == style]
    printed = [st[2] for _, st in top]
    spans = []
    # a doubled letter ("aa)") past the last single letter (lint.consecutive, MH-377)
    if style in ADDRESSABLE_STYLES and all(re.fullmatch(r"([a-z])\1?|\d+", lab) for lab in printed):
        for (at, _), lab in zip(top, printed):
            m = check_norms.list_item_match(p, lab)
            s = m.start() + (1 if m and p[m.start()] == "\n" else 0) if m else -1
            if s != at:
                spans = []
                break
            spans.append((lab, s, m.end()))
    if not spans:
        why = {"num.": "items printed '1.'", "let.": "items printed 'a.'", "dash": "indents (alineje)"}.get(style)
        if why is None:
            why = "item labels in Cyrillic or with no single-letter form" if style in ADDRESSABLE_STYLES else "items with no tač. form"
        par.note = f"{why}: no tač. form, norms sit on the paragraph"
        par.unaddressed_items = len(top)
        return
    for lab, s, e in spans:
        unit = Unit(f"{par.key} tač. {lab}", "item", offset + s, offset + e, parent=par, deleted=par.deleted or deleted_text(p[s:e]))
        par.children.append(unit)
        units.append(unit)


class ActCoverage:
    def __init__(self, act_dir: Path):
        self.dir = act_dir
        self.rel = act_dir.resolve().relative_to(CORPUS.resolve()).as_posix()
        meta_path = act_dir / "meta.json"
        self.meta = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
        self.partial = bool(self.meta.get("norms_partial"))
        rows = [json.loads(ln) for ln in (act_dir / "articles.jsonl").read_text(encoding="utf8").splitlines() if ln.strip()]
        repealed = set(self.meta.get("repealed", {}))
        self.entries: list[Entry] = []
        self.no_id = 0
        seen: dict[str, int] = {}
        for i, e in enumerate(rows):
            if not e["article"].startswith("čl. "):
                self.no_id += 1
                continue
            seen[e["article"]] = seen.get(e["article"], 0) + 1
            key = e["article"] if seen[e["article"]] == 1 else f"{e['article']}@{seen[e['article']]}"
            self.entries.append(build_entry(e, i, key, repealed))
        self.by_key = {u.key: u for en in self.entries for u in en.units}
        self.norm_entry: dict[str, Entry] = {}   # norm id -> the entry it was resolved to
        self.unresolved: list[str] = []
        self.problems: list[str] = []            # invalid review records
        norms_path = act_dir / "norms.jsonl"
        self.norms = [json.loads(ln) for ln in norms_path.read_text(encoding="utf8").splitlines() if ln.strip()] \
            if norms_path.exists() else []
        for n in self.norms:
            self.link(n)
        self.records = self.load_records()

    # --- linking -------------------------------------------------------------------------------------------
    def link(self, n: dict) -> None:
        nid, article, quote = n.get("id", "?"), n.get("article"), n.get("quote")
        if isinstance(article, str) and check_norms.ANNEX.fullmatch(article):
            return   # an annex entry is no unit here; check_norms asks for a norm on each row and note of a table annex
        match = check_norms.ARTICLE.fullmatch(article) if isinstance(article, str) else None
        if not match:
            self.unresolved.append(nid)
            return
        name = f"čl. {match['art']}"
        chosen = None
        for en in (en for en in self.entries if en.name == name):
            text, failure = check_norms.provision(en.paragraphs, match)
            if failure is None and (not isinstance(quote, str) or check_norms.quote_in(quote, text)):
                chosen = en
                break
        if chosen is None:
            self.unresolved.append(nid)
            return
        self.norm_entry[nid] = chosen
        chosen.unit.cited = True
        cited = self.cited_unit(chosen, match)
        if cited is None:
            self.unresolved.append(nid)
            return
        if cited.level != "article":
            cited.direct.add(nid)
        else:
            cited.whole.add(nid)
            if len(cited.children) == 1:
                cited.children[0].direct.add(nid)
        if isinstance(quote, str):
            for unit in self.quote_units(chosen, cited, quote):
                unit.quoted.add(nid)

    @staticmethod
    def cited_unit(en: Entry, match: re.Match) -> Unit | None:
        unit = en.unit
        if match["st"]:
            i = check_norms.paragraph_index(en.paragraphs, match["st"])
            if i is None:
                return None
            unit = en.unit.children[i]
        if match["t"]:
            for c in unit.children if unit.level == "paragraph" else [g for p in unit.children for g in p.children]:
                if c.key.endswith(f" tač. {match['t']}"):
                    return c
            # an item with no tač. unit (a paragraph that is itself an item, RS acts): the paragraph that holds it
            m = check_norms.list_item_match(en.text[unit.start:unit.end], match["t"])
            if m is None:
                return None
            at = unit.start + m.start() + (1 if en.text[unit.start + m.start()] == "\n" else 0)
            return deepest(unit, at, at + 1) if unit.level == "article" else unit
        return unit

    @staticmethod
    def quote_units(en: Entry, cited: Unit, quote: str) -> list[Unit]:
        """The units inside `cited` a piece of the quote holds verbatim: each unit the piece shares at least
        MIN_PIECE characters with (or all of a shorter unit). A piece found more than once places the norm only in
        the smallest unit that holds every occurrence."""
        norm, idx = norm_map(en.text[cited.start:cited.end])
        out = []
        for piece in check_norms.norm_ws(quote).split(check_norms.norm_ws(check_norms.ELLIPSIS)):
            piece = piece.strip()
            if len(piece) < MIN_PIECE:
                continue
            spans, at = [], norm.find(piece)
            while at >= 0:
                spans.append((cited.start + idx[at], cited.start + idx[at + len(piece) - 1] + 1))
                at = norm.find(piece, at + len(piece))
            if not spans:
                continue
            if len(spans) > 1:
                unit = deepest(cited, min(s for s, _ in spans), max(e for _, e in spans))
                if unit.level != "article":
                    out.append(unit)
                continue
            lo, hi = spans[0]
            for unit in [cited, *cited.descendants()]:
                if unit.level != "article" and min(unit.end, hi) - max(unit.start, lo) >= min(MIN_PIECE, unit.end - unit.start):
                    out.append(unit)
        return out

    # --- review records ------------------------------------------------------------------------------------
    def load_records(self) -> list[dict]:
        path = self.dir / "coverage.jsonl"
        if not path.exists():
            return []
        ids = {n.get("id") for n in self.norms}
        records, seen = [], set()
        for k, line in enumerate(path.read_text(encoding="utf8").splitlines(), 1):
            if not line.strip():
                continue
            where = f"{self.rel}/coverage.jsonl:{k}"
            try:
                r = json.loads(line)
            except json.JSONDecodeError as error:
                self.problems.append(f"{where}: not JSON ({error})")
                continue
            if not isinstance(r, dict):
                self.problems.append(f"{where}: not a JSON object")
                continue
            bad = []
            if set(r) - RECORD_FIELDS:
                bad.append(f"unknown fields {sorted(set(r) - RECORD_FIELDS)}")
            for key in ("provision", "note", "issue"):
                if not isinstance(r.get(key), str) or not r[key].strip():
                    bad.append(f"{key} must be a non-empty string")
            if isinstance(r.get("issue"), str) and not re.fullmatch(r"MH-\d+", r["issue"]):
                bad.append("issue must read 'MH-<n>'")
            status = r.get("status")
            if status not in STATUSES:
                bad.append(f"status must be one of {sorted(STATUSES)}")
            unit = self.by_key.get(r.get("provision")) if isinstance(r.get("provision"), str) else None
            if isinstance(r.get("provision"), str) and unit is None:
                bad.append(f"{r['provision']!r} names no provision unit of the act (see coverage.py's report)")
            if unit is not None and r["provision"] in seen:
                bad.append(f"second record for {r['provision']}")
            if unit is not None and unit.deleted:
                bad.append(f"{r['provision']} is deleted")
            norms = r.get("norms")
            if status == "covered":
                if not isinstance(norms, list) or not norms or not all(isinstance(x, str) for x in norms):
                    bad.append("a 'covered' record needs 'norms', a non-empty list of norm ids")
                else:
                    for nid in norms:
                        if nid not in ids:
                            bad.append(f"norm {nid} is not in norms.jsonl")
                        elif unit is not None and self.norm_entry.get(nid) is not self.entry_of(unit):
                            bad.append(f"norm {nid} is not on the article of {r['provision']}")
            elif status == "no_norm":
                if norms:
                    bad.append("a 'no_norm' record names no norms")
                if unit is not None and (unit.norms or any(d.norms for d in unit.descendants())):
                    linked = sorted(unit.norms | {x for d in unit.descendants() for x in d.norms})
                    bad.append(f"{r['provision']} has linked norms ({', '.join(linked)})")
            if bad:
                self.problems.extend(f"{where}: {b}" for b in bad)
                continue
            seen.add(r["provision"])
            unit.record = r
            records.append(r)
        return records

    def entry_of(self, unit: Unit) -> Entry | None:
        while unit.parent is not None:
            unit = unit.parent
        return next((en for en in self.entries if en.unit is unit), None)

    # --- metrics -------------------------------------------------------------------------------------------
    def units(self, level: str) -> list[Unit]:
        return [u for en in self.entries for u in en.units if u.level == level and not u.deleted]

    def metrics(self) -> dict:
        out = {"act": self.rel, "partial": self.partial, "norms": len(self.norms), "unresolved_norms": len(self.unresolved),
               "records": len(self.records), "no_id_entries": self.no_id,
               "deleted": sum(1 for en in self.entries for u in en.units if u.level != "article" and u.deleted)}
        arts = [en.unit for en in self.entries if not en.unit.deleted]
        out["articles"] = {"total": len(arts),
                           "with_norm": sum(1 for a in arts if a.cited)}
        for level in ("paragraph", "item"):
            us = self.units(level)
            out[level + "s"] = {"total": len(us), **{c: sum(1 for u in us if u.cls == c) for c in CLASSES}}
        return out

    def flagged(self) -> list[Unit]:
        return [u for en in self.entries for u in en.units
                if u.level != "article" and not u.deleted and u.cls in ("unread", "ambiguous")]


def deepest(unit: Unit, lo: int, hi: int) -> Unit:
    for c in unit.children:
        if c.start <= lo and hi <= c.end:
            return deepest(c, lo, hi)
    return unit


def classify(u: Unit, partial: bool) -> None:
    if u.level == "article" or u.deleted:
        return
    inside = [d for d in u.descendants() if d.norms]
    record = u.record or next((a.record for a in u.ancestors() if a.record), None)
    if u.norms or inside:
        n = len(u.norms)
        if u.unaddressed_items and n < u.unaddressed_items and not record:
            u.cls, u.why = "ambiguous", f"{u.unaddressed_items} list items with no tač. form, {n} norm(s) linked"
        else:
            u.cls, u.why = "linked", ""
        return
    if record:
        u.cls, u.why = "reviewed", record["status"]
        return
    around = sorted({x for a in u.ancestors() for x in a.norms | a.whole})
    if around:
        u.cls, u.why = "ambiguous", "parent only: " + ", ".join(around)
        return
    u.cls, u.why = "unread", "not extracted (norms_partial)" if partial else "no norm on it or around it"


def load(act_dir: Path) -> ActCoverage:
    act = ActCoverage(act_dir)
    for en in act.entries:
        for u in en.units:
            classify(u, act.partial)
    return act


# --- output ----------------------------------------------------------------------------------------------------
def pct(n: int, d: int) -> str:
    return f"{100 * n // d}%" if d else "–"   # floored: 100% only when complete


def summary_table(acts: list[ActCoverage]) -> list[str]:
    lines = ["| Act | Norms | Articles with a norm | Paragraphs: linked / reviewed / unread / ambiguous | "
             "Items: linked / reviewed / unread / ambiguous |", "|---|---|---|---|---|"]
    for act in acts:
        m = act.metrics()
        cells = []
        for level in ("paragraphs", "items"):
            x = m[level]
            cells.append(f"{x['total']}: " + " / ".join(str(x[c]) for c in CLASSES) + f" ({pct(x['linked'] + x['reviewed'], x['total'])} read)")
        name = act.rel + (" (norms_partial)" if act.partial else "")
        lines.append(f"| {name} | {m['norms']} | {m['articles']['with_norm']}/{m['articles']['total']} | {cells[0]} | {cells[1]} |")
    return lines


def markdown(acts: list[ActCoverage], limit: int | None) -> str:
    out = ["# Norm extraction coverage by paragraph and list item", "",
           "Generated by `python3 scripts/corpus/coverage.py` (MH-345). `read` counts `linked` and `reviewed` units; "
           "see the script's docstring for the classes.", ""]
    out += summary_table(acts)
    for act in acts:
        flagged = act.flagged()
        problems = act.problems
        if not flagged and not act.unresolved and not problems:
            continue
        out += ["", f"## {act.rel}", ""]
        if act.unresolved:
            out.append(f"Norms whose `article` resolves to no provision: {', '.join(act.unresolved)}")
            out.append("")
        for p in problems:
            out.append(f"- invalid review record: {p}")
        for cls in ("unread", "ambiguous"):
            us = [u for u in flagged if u.cls == cls]
            if not us:
                continue
            out.append(f"{cls.capitalize()} ({len(us)}):")
            out.append("")
            for u in us[:limit] if limit else us:
                note = f"; {u.note}" if u.note else ""
                out.append(f"- `{u.key}`: {u.why}{note}")
            if limit and len(us) > limit:
                out.append(f"- … {len(us) - limit} more")
            out.append("")
    return "\n".join(out).rstrip() + "\n"


def as_json(acts: list[ActCoverage]) -> str:
    data = []
    for act in acts:
        m = act.metrics()
        m["units"] = [{"provision": u.key, "level": u.level, "class": u.cls, "why": u.why, "note": u.note,
                       "norms": sorted(u.norms)}
                      for en in act.entries for u in en.units if u.level != "article" and not u.deleted]
        m["unresolved"] = act.unresolved
        m["invalid_records"] = act.problems
        data.append(m)
    return json.dumps(data, ensure_ascii=False, indent=1) + "\n"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", type=Path, help="act directories (default: every act with norms.jsonl)")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--json", action="store_true", help="JSON instead of Markdown")
    group.add_argument("--summary", action="store_true", help="the metrics table only")
    group.add_argument("--check", action="store_true", help="validate coverage.jsonl review records; exit 1 if one is invalid")
    parser.add_argument("--limit", type=int, default=None, help="list at most this many units per class and act")
    args = parser.parse_args(argv)
    dirs = args.acts or sorted(p.parent for p in CORPUS.glob("*/*/norms.jsonl"))
    if args.check and not args.acts:
        dirs = sorted({p.parent for p in CORPUS.glob("*/*/coverage.jsonl")})
    acts = [load(d) for d in dirs]
    if args.check:
        problems = [p for a in acts for p in a.problems]
        for p in problems:
            print(p)
        return 1 if problems else 0
    if args.json:
        sys.stdout.write(as_json(acts))
    elif args.summary:
        sys.stdout.write("\n".join(summary_table(acts)) + "\n")
    else:
        sys.stdout.write(markdown(acts, args.limit))
    return 0


if __name__ == "__main__":
    sys.exit(main())
