#!/usr/bin/env python3
"""MH-532: list the provisions a session reads for the reading techniques (`dead_rule`, `impossible_duty`, `gap`,
`temporal_scope`) of the retrospective sweep. Read-only; leads only, never a finding or a search.

    python3 scripts/bulk/reading_leads.py ACT_DIR …              # one JSON line per act, on stdout
    python3 scripts/bulk/reading_leads.py --text ACT_DIR …       # the same, as text with the provisions quoted
    python3 scripts/bulk/reading_leads.py --summary ACT_DIR …    # counts per act

For each act (`corpus/<act>/articles.jsonl`, Cyrillic read in Latin transliteration) it lists:

- `domain`: the express domain clauses ('ovim zakonom se uređuje', 'propisuje', 'utvrđuje', 'predmet …', 'primjenjuje
  se na') of the first articles, with the act's part and article headings, to compare the matters the act names with
  the matters it gives outcomes for (`gap`);
- `temporal`: transitional and final provisions (a part or heading 'prijelazn…', 'završn…'; 'stupa na snagu',
  'prestaje da važi', 'primjenjuje se od', 'do donošenja', 'započeti postupci', 'danom stupanja'), and every calendar
  date in the text (`temporal_scope`);
- `event_deadlines`: time limits counted from an event that may lie before the duty existed ('od dana stupanja na
  snagu', 'od dana početka primjene', a fixed date 'do 31.12.2020'), marked `amended` when the provision was written
  by an amending act (`scripts/corpus/amendments/<jur>-<slug>.json`: the BIH-0409 shape, 'ovaj zakon' in inserted
  text) (`impossible_duty`);
- `bound_order`: triage's bound-order leads (`scripts/bulk/triage.py`), and conditions joined by 'i' that name two
  values of one exclusive feature ('fizičko i pravno lice', 'domaće i strano') (`dead_rule`);
- `amended_refs`: references 'iz stava/tačke N' of the act into an article whose paragraphs or points an amendment
  inserted, deleted or renumbered (`dead_rule`, the BIH-0407 shape).

The heuristics over-match and miss: an entry that cites these lists covers the provisions it names and no more.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/bulk"))

CYR = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
               ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p", "r",
                "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š", "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I",
                "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž",
                "Š"]))


def lat(s: str) -> str:
    return "".join(CYR.get(c, c) for c in s)


ACT_WORD = r"(?:ovim|ovom|ovime)\s+(?:zakonom|pravilnikom|odlukom|uredbom|uputstvom|naredbom|propisom|kodeksom|statutom|kolektivnim ugovorom|zakonikom|odlukama)"
DOMAIN = re.compile(rf"{ACT_WORD}\s+(?:se\s+)?(?:\w+\s+){{0,2}}(?:uređuj|ureduj|propisuj|utvrđuj|regulišu|reguliše|regulira|određuj|definiš|bliže)"
                    r"|predmet\s+(?:ovog|ove)|(?:ovaj|ova|ovo)\s+(?:zakon|pravilnik|odluka|uredba|uputstvo)\s+(?:se\s+)?primjenjuje\s+se\s+na"
                    r"|(?:odredbe|odredbama)\s+(?:ovog|ove)\s+\w+\s+(?:se\s+)?primjenjuju", re.I)
TRANS_PART = re.compile(r"prijelazn|prelazn|završn|zavrsn|stupanje na snagu|stupanja na snagu", re.I)
TRANS_TEXT = re.compile(r"stupa(?:ju)? na snagu|presta(?:je|ju|nu)\s+(?:da\s+)?(?:važ|vaz|važe|primjenj|primenj)|"
                        r"primjenjuje se od|primjenjivat će se od|primjenjivaće se od|počinje (?:se )?primjenj|"
                        r"do donošenja|do početka primjene|započet\w* (?:postup|predmet)|okončat\w* (?:će )?se po|"
                        r"danom stupanja|danom početka primjene|zatečen|uskladi\w* (?:svoj|svoje|poslovanje|akt|organizaciju|opće)",
                        re.I)
EVENT = re.compile(r"(?:od dana|danom|od)\s+(?:stupanja|stupanjа|početka primjene|primjene)\s+(?:na snagu\s+)?(?:ovog|ove|ovih|ovoga)"
                   r"|od dana stupanja na snagu|od stupanja na snagu", re.I)
DEADLINE = re.compile(r"u roku od|najkasnije|u roku|do (?:\d{1,2}\.\s?\d{1,2}\.\s?(?:19|20)\d\d|kraja)|dužn\w|obavez\w|mora\w*|treba", re.I)
DATE = re.compile(r"(?<![\d.,/])\d{1,2}\.\s?\d{1,2}\.\s?(?:19|20)\d\d\b|\b\d{1,2}\.\s?(?:januar|februar|mart|april|maj|juni|jun|juli|jul|august|avgust|septemb|oktob|novemb|decemb|siječ|veljač|ožuj|travanj|svib|lip|srp|kolov|rujan|listop|studen|prosin)\w*\s+(?:19|20)\d\d", re.I)
EXCLUSIVE = [("fizičk", "pravn"), ("domać", "stran"), ("maloljetn", "punoljetn"), ("javn", "privatn"),
             ("muš", "žensk"), ("rezident", "nerezident"), ("zaposlen", "nezaposlen")]
REF = re.compile(r"(?:iz|u|prema|po|od)\s+(?:st\.|stav(?:a|u|om|ka|ku|cima|ovima|ova)?|tač\w*|tačk\w*|točk\w*|alineje?)\s+(\d+)\.?"
                 r"(?:\s+(?:i|do|,)\s+\d+\.?)*\s+(?:(?:ovog|ovoga)\s+člana|člana\s+(\d+\w?)\.?)", re.I)
# edits that move or remove the paragraphs and points a reference counts (a replaced paragraph keeps its number)
STRUCT_OPS = {"insert_paragraph", "delete_paragraph", "renumber_paragraph", "insert_item", "delete_item",
              "renumber_item", "renumber_paragraphs", "renumber_items", "replace_article", "delete_article"}


def read_jsonl(p: Path) -> list[dict]:
    if not p.exists():
        return []
    return [json.loads(x) for x in p.read_text(encoding="utf8").splitlines() if x.strip()]


def amend_edits(act: str, root: Path) -> list[dict]:
    p = root / "scripts/corpus/amendments" / (act.replace("/", "-", 1) + ".json")
    if not p.exists():
        return []
    d = json.loads(p.read_text(encoding="utf8"))
    return d if isinstance(d, list) else d.get("edits", [])


def norm(s: str) -> str:
    return re.sub(r"\s+", " ", s)


def _texts(e: dict) -> list[str]:
    out = [e[k] for k in ("new", "text") if isinstance(e.get(k), str)]
    if isinstance(e.get("article"), dict):
        out += [p for p in e["article"].get("paragraphs", []) if isinstance(p, str)]
    return out


def artnum(a: str) -> str:
    if isinstance(a, dict):
        a = a.get("article") or a.get("number") or ""
    m = re.search(r"(\d+\w?)", str(a or ""))
    return m.group(1).lower() if m else ""


def leads(act: str, root: Path = ROOT) -> dict:
    d = root / "corpus" / act
    arts = read_jsonl(d / "articles.jsonl")
    edits = amend_edits(act, root)
    written = {}  # article number -> amending acts that wrote text into it
    struct = {}   # article number -> structural ops
    for e in edits:
        n = artnum(e.get("article", ""))
        written.setdefault(n, set()).add(str(e.get("by", "")).split(" čl")[0])
        if e.get("op") in STRUCT_OPS:
            struct.setdefault(n, set()).add(e["op"])
    edit_texts = [norm(lat(t)) for e in edits for t in _texts(e)]
    out = {"act": act, "articles": len(arts), "domain": [], "headings": [], "temporal": [], "dates": [],
           "event_deadlines": [], "bound_order": [], "exclusive_and": [], "amended_refs": []}
    try:
        import triage  # noqa: E402
        tri = triage.triage(act, root)
        out["bound_order"] = tri["leads"].get("dead_rule", [])
    except Exception as ex:  # triage is a helper; its failure leaves the list empty and says so
        out["bound_order_error"] = str(ex)
    lastpart = None
    for i, a in enumerate(arts):
        art = a["article"]
        part = lat(a.get("part") or "")
        head = lat(a.get("heading") or "")
        if part != lastpart:
            out["headings"].append(f"[{part}]")
            lastpart = part
        out["headings"].append(f"{art} {head}".strip())
        text = lat("\n".join(a.get("paragraphs", [])))
        n = artnum(art)
        if i < 6 and DOMAIN.search(text):
            out["domain"].append({"article": art, "text": text[:900]})
        if TRANS_PART.search(part) or TRANS_PART.search(head) or TRANS_TEXT.search(text):
            out["temporal"].append({"article": art, "heading": head, "text": text[:700],
                                    "amended_by": sorted(written.get(n, []))})
        for m in DATE.finditer(text):
            out["dates"].append({"article": art, "words": text[max(0, m.start() - 80):m.end() + 40].replace("\n", " ")})
        for para in text.split("\n"):
            for s in re.split(r"(?<=[.;:])\s+(?=[A-ZČĆŽŠĐ(])", para):
                if EVENT.search(s) and DEADLINE.search(s):
                    out["event_deadlines"].append({"article": art, "amended": bool(written.get(n)),
                                                   "amended_by": sorted(written.get(n, [])), "words": s[:400]})
                low = s.lower()
                for x, y in EXCLUSIVE:
                    if re.search(rf"\b{x}\w*\s+i\s+{y}\w*", low) and re.search(r"\bako\b|\bkoj\w+\b|uslov|uvjet", low):
                        out["exclusive_and"].append({"article": art, "words": s[:300]})
                        break
        for m in REF.finditer(text):
            target = artnum(m.group(2)) if m.group(2) else n
            if not struct.get(target):
                continue
            num = int(m.group(1))
            # the reference is base text (no edit wrote the words around it) and an edit moved the paragraphs up to
            # the one it counts: an insert after an earlier paragraph, a deletion of an earlier one, a new article
            around = norm(text[max(0, m.start() - 40):m.end()])
            if any(around in t for t in edit_texts):
                continue
            moved = [f"{e['op']} {e.get('by')}" for e in edits if artnum(e.get("article", "")) == target and (
                (e["op"] == "insert_paragraph" and isinstance(e.get("after"), int) and e["after"] < num) or
                (e["op"] == "delete_paragraph" and isinstance(e.get("paragraph"), int) and e["paragraph"] < num) or
                e["op"] in ("replace_article", "delete_article"))]
            if moved:
                out["amended_refs"].append({"article": art, "ref": m.group(0)[:90], "target": f"čl. {target}",
                                            "moved_by": sorted(set(moved))})
    return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("acts", nargs="+")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--text", action="store_true")
    a = ap.parse_args(argv)
    for act in a.acts:
        act = act.removeprefix("corpus/").rstrip("/")
        r = leads(act)
        if a.summary:
            print(f"{act}\tart {r['articles']}\tdomain {len(r['domain'])}\ttemporal {len(r['temporal'])}\tdates {len(r['dates'])}"
                  f"\tevent {len(r['event_deadlines'])} (amended {sum(x['amended'] for x in r['event_deadlines'])})"
                  f"\tbound {len(r['bound_order'])}\texcl {len(r['exclusive_and'])}\tarefs {len(r['amended_refs'])}")
        elif a.text:
            print(f"# {act} ({r['articles']} articles)")
            for k in ("domain", "temporal", "event_deadlines", "dates", "bound_order", "exclusive_and", "amended_refs"):
                if r[k]:
                    print(f"## {k}")
                    for x in r[k]:
                        print("-", json.dumps(x, ensure_ascii=False))
            print("## headings:", " | ".join(r["headings"]))
            print()
        else:
            print(json.dumps(r, ensure_ascii=False, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
