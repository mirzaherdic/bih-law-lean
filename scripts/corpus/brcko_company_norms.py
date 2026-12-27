#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Brčko Zakon o preduzećima (49/11 with 11/20 applied; MH-2574).

  python3 scripts/corpus/brcko_company_norms.py [--until N]     (--until: a partial check while the lines are being written)

The norms are written by hand, after reading each article, in company_norms/brcko-*.txt, one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: '13.2' is čl. 13 st. 2, '8' an article of one unnumbered paragraph. '13.2#1' is the item '1.' of the paragraph's list: the act
  prints its items '1.', which have no `tač.` form (corpus/README.md), so the norm stands on the paragraph and quotes the item.
  '*' before the cite: the norm names every item of the list, and a `covered` record says so. 'cite | - | note' is a `no_norm` record.
- '13.2#@ | …': a list; '$' in its action is replaced by each following line '- item text | conditions | values'.
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: codes of WHO or words, joined by ';'.
- conditions, values ('k=v') and refs are separated by ';'.
- quote: left out, the whole provision; 's2' its second sentence, 's2-3' the second and third; 'a...b' from the words a to the words b.

Provisions of the act the quote cites are added to `refs`; 'prethodni stav' and 'prethodni član' are read as the paragraph and the article before. Beside check_norms.py and
coverage.py it reports every sentence and list item no norm quotes. Both files are overwritten: run it again after a rebuild of the text.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
from insolvency_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

SLUG = "zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine"
FOLDER = HERE.parents[1] / "corpus" / "brcko" / SLUG
SOURCES = HERE / "company_norms"
ISSUE = "MH-2574"
WHO = {
    "LAW": "this Law", "ANY": "any person", "CT": "Court (Osnovni sud Distrikta)", "GOV": "Government of the District (Vlada)",
    "REG": "Register (Registar)", "CO": "company (preduzeće, društvo)", "ENT": "entrepreneur (preduzetnik)",
    "FA": "founding act (osnivački akt)", "STA": "statute (statut)", "F": "founder (osnivač)", "BR": "branch (podružnica)",
    "PRO": "procurator (prokurist)", "NAME": "company name (naziv preduzeća)",
    "UP": "unlimited-liability partnership (društvo sa neograničenom odgovornošću, d.n.o.)", "PA": "partner of an unlimited-liability partnership (član d.n.o.)",
    "LPS": "limited partnership (komanditno društvo, k.d.)", "GP": "general partner (komplementar)", "LP": "limited partner (komanditor)",
    "JSC": "joint-stock company (dioničko društvo, d.d.)", "SH": "shareholder (dioničar)", "SHARE": "share (dionica)",
    "LLC": "limited liability company (društvo sa ograničenom odgovornošću, d.o.o.)", "MEM": "member of a limited liability company (član d.o.o.)",
    "GA": "assembly (skupština)", "SB": "supervisory board (nadzorni odbor)", "MB": "management (uprava)", "DIR": "director (direktor)",
    "AUD": "auditor (revizor)", "AB": "audit board (odbor za reviziju)", "CRED": "creditor (povjerilac)", "LIQ": "liquidator (likvidator)",
    "SC": "Securities Commission (Komisija za papire od vrijednosti)", "SR": "Register of Securities (Registar papira od vrijednosti)",
}


def fields(line: str) -> list[str]:
    return ([x.strip() for x in line.split("|")] + [""] * 8)[:8]


def rows_of(path: Path) -> list[list[str]]:
    """The lines as fields, each list written out."""
    rows, head = [], None
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("# "):
            continue
        if line.startswith("- "):
            text, conditions, values = ([x.strip() for x in line[2:].split("|")] + ["", ""])[:3]
            item, text = text.split(" ", 1)
            rows.append([head[0][:-1] + item, head[1], head[2], head[3].replace("$", text), "; ".join(x for x in (head[4], conditions) if x),
                         "; ".join(x for x in (head[5], values) if x), "", head[7]])
        elif (f := fields(line))[0].endswith("#@"):
            head = f
        else:
            rows.append(f)
    return rows


def body(unit: str) -> str:
    return re.sub(r"^\(\d+\)\s+", "", unit)


def sentences(unit: str) -> list[str]:
    """The sentences of a paragraph; a lead-in and its list items are one."""
    return [s for s in re.split(r"(?<=[^\d\s][.“])\s+(?=[A-ZČĆŠŽĐ«])|\n(?!\d+\. )", body(unit)) if s.strip()]


def items(unit: str) -> dict[str, str]:
    """The items '1.' of a paragraph's list, each to the end of its line."""
    return {m[1]: m[2].strip() for m in re.finditer(r"(?m)^(\d+)\. (.*)$", body(unit))}


def quote_of(unit: str, item: str, spec: str, where: str) -> str:
    if item:
        if item not in items(unit):
            raise SystemExit(f"{where}: no such item")
        unit = items(unit)[item]
    if m := re.fullmatch(r"s(\d+)(?:-(\d+))?", spec):
        parts, a, b = sentences(unit), int(m[1]), int(m[2] or m[1])
        if b > len(parts):
            raise SystemExit(f"{where}: {len(parts)} sentences")
        start = unit.index(parts[a - 1])
        return unit[start:unit.index(parts[b - 1], start) + len(parts[b - 1])]
    return body(cut(unit, spec, where))


def build(rows: list[list[str]], acts: dict[str, list[str]]) -> tuple[list[dict], list[dict], list[str]]:
    norms, records, gaps, seen, last, quoted = [], [], [], {}, -1, {}
    names = list(acts)
    for cite, mod, addressee, action, conditions, values, spec, more in rows:
        covered, where = cite.startswith("*"), f"čl. {cite}"
        cite, _, item = cite.lstrip("*").partition("#")
        n, _, st = cite.partition(".")
        if f"čl. {n}" not in acts or names.index(f"čl. {n}") < last:
            raise SystemExit(f"{where}: no such article, or out of order")
        last = names.index(f"čl. {n}")
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("("):
            raise SystemExit(f"{where}: paragraphs are {'' if st else 'un'}numbered in the line only")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if unit is None:
            raise SystemExit(f"{where}: no such paragraph")
        article = f"čl. {n}" + (f" st. {st}" if st else "")
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": ISSUE})
            quoted.setdefault(article, []).append(body(unit))
            continue
        if mod not in MODALITY or not action or not addressee:
            raise SystemExit(f"{where}: modality {mod!r}, action {action!r}")
        quote = quote_of(unit, item, spec, where)
        quoted.setdefault(article, []).append(quote)
        base = f"brcko/{SLUG}#cl-{n}" + (f"-{st}" if st else "")
        seen[base] = seen.get(base, 0) + 1
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        vals = {k: int(v) if v.isdigit() else float(v) if re.fullmatch(r"\d+\.\d+", v) else v
                for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article]
        if re.search(r"\b(?:prethodnog|prethodnom|prethodni) stav", quote) and st and int(st) > 1:
            refs.append(f"čl. {n} st. {int(st) - 1}")
        if re.search(r"\bprethodn(?:og|im|om) član(?:a|om|u)\b", quote):
            refs.append(f"čl. {int(n) - 1}")
        refs += [r.strip() for r in more.split(";") if r.strip()]
        who = "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";"))
        if re.search(r"\b[A-Z]{2,4}\b", re.sub(r"\([^)]*\)", "", who)):
            raise SystemExit(f"{where}: unknown addressee code in {who!r}")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod], "addressee": who, "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name in names[:last + 1]:
        for i, p in enumerate(acts[name]):
            m = re.match(r"\((\d+)\)", p)
            key = name + (f" st. {m[1]}" if m else "")
            if check_norms.REPEALED.match(body(p)):
                continue
            texts = quoted.get(key, [])
            pieces = [x for s in sentences(p) for x in (s.split("\n")[1:] or [s])]
            gaps += [f"{key}: not quoted: {x[:80]}" for x in pieces if not any(re.sub(r"^\d+\. ", "", x).strip() in q for q in texts)
                     and not any(q in x for q in texts)]
    return norms, records, gaps


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--until", metavar="N", help="last article to check")
    until = parser.parse_args().until
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    rows = [r for path in sorted(SOURCES.glob("brcko-*.txt")) for r in rows_of(path)]
    norms, records, problems = build(rows, acts)
    for file, lines in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / file).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf8")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    problems += check_norms.check(FOLDER, FOLDER / "norms.jsonl", *(("čl. 1", f"čl. {until}") if until else ()))
    act = coverage.load(FOLDER)
    names = list(acts)
    end = names.index(f"čl. {until}") if until else len(names)
    problems += act.problems + [f"{u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units if u.cls in ("unread", "ambiguous")
                                and names.index(re.match(r"čl\. \d+[a-z]?", u.key)[0]) <= end]
    print("\n".join(problems) or "no problem, every unit read")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
