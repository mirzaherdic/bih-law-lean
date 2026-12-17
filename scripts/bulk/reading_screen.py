#!/usr/bin/env python3
"""MH-533: the provisions a session reads for the reading techniques of the retrospective sweep (`dead_rule`,
`impossible_duty`, `gap`, `temporal_scope`). Read-only: it lists leads, never a finding or a search.

    python3 scripts/bulk/reading_screen.py ACT_DIR …                 # one JSON line per act on stdout
    python3 scripts/bulk/reading_screen.py --text ACT_DIR …          # the same with the provisions quoted, to read
    python3 scripts/bulk/reading_screen.py --summary ACT_DIR …       # counts per act

ACT_DIR is `corpus/<jurisdiction>/<slug>` or `<jurisdiction>/<slug>`. Cyrillic is matched in Latin transliteration
and quoted as written. Per act:

- `domain` (gap): express domain clauses of the first articles ('ovim zakonom uređuje se', 'predmet', 'primjenjuje
  se na'), to set the matters the act names against the outcomes it gives;
- `transitional` (temporal_scope): the articles of a transitional or final part or heading, and every paragraph with
  'stupa na snagu', 'prestaje da važi', 'primjenjuje se od', 'do donošenja', 'započeti postupci', 'uskladiti';
- `deadlines` (impossible_duty): time limits counted from the act's entry into force or start of application, or to
  a calendar date; `amended` when the article was written or changed by an amending act (its edit list in
  `scripts/corpus/amendments/`), where 'ovaj zakon' may name the original act (the BIH-0409 shape);
- `exclusive` (dead_rule): conditions joined by 'i' that name two values of one exclusive feature ('fizičko i
  pravno lice'), and a lower bound above an upper bound in one paragraph ('najmanje 5 … najviše 3');
- `amended_refs` (dead_rule): references 'iz stava/tačke N' into an article whose paragraphs or items an amending act
  inserted, deleted or renumbered (the BIH-0407 shape: the reference may now point at other content).

The patterns over-match and miss. A record entry built on these lists covers the provisions it names and no more.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

_CYR = "абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ"
_LAT = ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p", "r", "s",
        "t", "ć", "u", "f", "h", "c", "č", "dž", "š", "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L",
        "Lj", "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]
CYR = dict(zip(_CYR, _LAT))


def lat(s: str) -> str:
    return "".join(CYR.get(c, c) for c in s)


THIS = r"(?:ovim|ovom|ovime)\s+(?:zakon(?:om)?|pravilnik(?:om)?|odluk(?:om)?|uredb(?:om)?|uputstv(?:om)?|statut(?:om)?|ustav(?:om)?|protokol(?:om)?|standardima|aktom)"
DOMAIN = re.compile(
    rf"{THIS}\s+(?:se\s+)?(?:\w+\s+){{0,3}}(?:ure[đd]uj|propisuj|utvr[đd]uj|reguli[šs]|regulira|odre[đd]uj|definiš|bli[žz]e)"
    r"|predmet\s+(?:ovog|ove|ovoga|ureivanja|uređivanja)"
    r"|(?:ovaj|ova|ovo)\s+\w+\s+(?:se\s+)?primjenjuje\s+(?:se\s+)?na"
    r"|(?:odredbe|odredbama)\s+(?:ovog|ove)\s+\w+\s+(?:se\s+)?primjenjuju", re.I)
TRANS_HEAD = re.compile(r"prijelazn|prelazn|završn|zavrsn|stupanj\w* na snagu|prestanak (?:va[žz]enja|primjene)", re.I)
TRANS_TEXT = re.compile(
    r"stupa(?:ju)? na snagu|presta(?:je|ju|nu|ti)\s+(?:da\s+)?(?:va[žz]|primjenj|primenj)|"
    r"primjenjuje se od|primjenjivat(?:i)? će se od|primjenjivaće se od|počinje (?:se )?primjenj|po[čc]et\w* primjen|"
    r"do dono[šs]enja|do po[čc]etka primjene|zapo[čc]et\w* (?:postup|predmet)|zate[čc]en|"
    r"uskladi(?:t)?\w*\s+(?:svoj|svoje|poslovanje|akt|organizaciju|op[ćc]e|statut|rad)", re.I)
FROM_EVENT = re.compile(
    r"(?:od\s+dana|danom|od|nakon|po)\s+(?:stupanja\s+na\s+snagu|po[čc]etka\s+primjene|primjene|objavljivanja)\s+"
    r"(?:ovog|ove|ovoga|ovih|izmjena|zakona|odluke|pravilnika)", re.I)
TIME_LIMIT = re.compile(r"u\s+roku\s+od|najkasnije|najdu[žz]e|u\s+roku|do\s+\d{1,2}\.\s?\d{1,2}\.\s?(?:19|20)\d\d", re.I)
DATE = re.compile(r"(?<![\d.,/])\d{1,2}\.\s?\d{1,2}\.\s?(?:19|20)\d\d\b"
                  r"|\b\d{1,2}\.\s?(?:januar|februar|mart|april|maj|jun|jul|august|avgust|septemb|oktob|novemb|decemb|"
                  r"siječ|veljač|ožuj|travanj|svib|lip|srp|kolov|rujan|listop|studen|prosin)\w*\s+(?:19|20)\d\d", re.I)
EXCLUSIVE = [("fizičk", "pravn"), ("domać", "stran"), ("maloljetn", "punoljetn"), ("javn", "privatn"),
             ("muš", "žensk"), ("rezident", "nerezident"), ("zaposlen", "nezaposlen"), ("redovn", "vanredn"),
             ("državljan", "stranac"), ("osnovn", "srednj"), ("prvostepen", "drugostepen")]
LOWER = re.compile(r"(?:najmanje|ne\s+manje\s+od|minimalno|najmanje\s+u\s+trajanju\s+od|ne\s+mla[đd]\w*\s+od)\s+(\d+)", re.I)
UPPER = re.compile(r"(?:najvi[šs]e|ne\s+vi[šs]e\s+od|maksimalno|najdu[žz]e|ne\s+star\w*\s+od)\s+(\d+)", re.I)
REF = re.compile(r"\b(?:iz|u|prema|po|od|na)\s+(?:st\.|stav\w*|ta[čc]\w*|to[čc]k\w*|alinej\w*)\s+(\d+)\.?"
                 r"(?:\s*(?:i|do|,|ili)\s*\d+\.?)*\s+(?:(?:ovog|ovoga)\s+[čc]lan\w*|[čc]lan\w*\s+(\d+\w?)\.?)", re.I)
STRUCT_OPS = {"insert_paragraph", "delete_paragraph", "renumber_paragraph", "renumber_paragraphs", "insert_item",
              "delete_item", "renumber_item", "renumber_items", "replace_article", "delete_article", "insert_article"}


def read_jsonl(p: Path) -> list[dict]:
    if not p.exists():
        return []
    return [json.loads(x) for x in p.read_text(encoding="utf8").splitlines() if x.strip()]


def act_name(arg: str) -> str:
    a = arg.rstrip("/")
    return a[len("corpus/"):] if a.startswith("corpus/") else a


def edits(act: str) -> list[dict]:
    p = ROOT / "scripts/corpus/amendments" / (act.replace("/", "-", 1) + ".json")
    if not p.exists():
        return []
    d = json.loads(p.read_text(encoding="utf8"))
    return d if isinstance(d, list) else d.get("edits", [])


def art_no(a: str) -> str:
    return re.sub(r"^(?:čl\.|član|članak|article)\s*", "", a, flags=re.I).strip().rstrip(".").lower()


def short(s: str, n: int = 320) -> str:
    return s if len(s) <= n else s[: n - 1] + "…"


def screen(act: str) -> dict:
    d = ROOT / "corpus" / act
    arts = read_jsonl(d / "articles.jsonl")
    ed = edits(act)
    amended: dict[str, set[str]] = {}
    structural: set[str] = set()
    for e in ed:
        a = art_no(str(e.get("article", "")))
        if not a:
            continue
        amended.setdefault(a, set()).add(str(e.get("by", "")).split(" čl")[0])
        if e.get("op") in STRUCT_OPS:
            structural.add(a)
    out = {"act": act, "articles": len(arts), "edits": len(ed),
           "domain": [], "transitional": [], "deadlines": [], "exclusive": [], "amended_refs": []}
    for i, a in enumerate(arts):
        no = art_no(a["article"])
        head = lat(" ".join(str(a.get(k, "")) for k in ("part", "section", "heading")))
        is_trans_art = bool(TRANS_HEAD.search(head))
        for j, p in enumerate(a["paragraphs"], 1):
            t = lat(p)
            loc = {"article": a["article"], "paragraph": j, "text": short(p)}
            if i < 8 and DOMAIN.search(t):
                out["domain"].append(loc | {"text": short(p, 700)})
            dates = DATE.findall(t)
            if is_trans_art or TRANS_TEXT.search(t):
                out["transitional"].append(loc | ({"dates": dates} if dates else {}))
            if TIME_LIMIT.search(t) and (FROM_EVENT.search(t) or dates):
                out["deadlines"].append(loc | ({"amended": sorted(amended[no])} if no in amended else {}))
            low = t.lower()
            for x, y in EXCLUSIVE:
                if re.search(rf"\b{x}\w*\s+i\s+{y}", low):
                    out["exclusive"].append(loc | {"pair": f"{x}… i {y}…"})
                    break
            lo = [int(m) for m in LOWER.findall(t)]
            hi = [int(m) for m in UPPER.findall(t)]
            if lo and hi and max(lo) > min(hi) and len(lo) == 1 and len(hi) == 1:
                out["exclusive"].append(loc | {"bounds": f"najmanje {lo[0]} > najviše {hi[0]}"})
            for m in REF.finditer(t):
                target = (m.group(2) or no).lower()
                if target in structural:
                    out["amended_refs"].append(loc | {"ref": m.group(0), "target": f"čl. {target}",
                                                      "by": sorted(amended.get(target, ()))})
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="+")
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--text", action="store_true")
    g.add_argument("--summary", action="store_true")
    a = ap.parse_args()
    keys = ("domain", "transitional", "deadlines", "exclusive", "amended_refs")
    for arg in a.acts:
        r = screen(act_name(arg))
        if a.summary:
            print(r["act"], r["articles"], " ".join(f"{k}={len(r[k])}" for k in keys))
        elif a.text:
            print(f"# {r['act']} ({r['articles']} articles, {r['edits']} edits)")
            for k in keys:
                for x in r[k]:
                    extra = {kk: v for kk, v in x.items() if kk not in ("article", "paragraph", "text")}
                    print(f"[{k}] {x['article']} st. {x['paragraph']} {json.dumps(extra, ensure_ascii=False) if extra else ''}")
                    print("    " + x["text"])
            print()
        else:
            print(json.dumps(r, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
