#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the four laws on the registration of business entities (company.py; MH-81).

  python3 scripts/corpus/registration_norms.py [state|fbih|brcko|rs ...] [--compare]

The norms are written by hand, after reading each article, in registration_norms/<legal order>.txt, one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: article.paragraph.item ('22.1.3'; '13..3' is čl. 13 tač. 3, an article without numbered paragraphs; '11' the whole article).
  Several norms on one provision are lines with the same cite. '*' before the cite: the norm names every item of the list, and a
  `covered` record says so. 'cite | - | note' is a `no_norm` record.
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: codes of WHO or words, joined by ';'.
- conditions, values ('k=v') and refs are separated by ';'. {T} is the territory of the act's legal order.
- quote: left out, the whole provision; 'a...b' from the words a to the words b, 'a' alone to the end of its line.
- 'cite.@ | …': a list; '$' in its action is replaced by each following line '- item | text | conditions | values', one norm per item, with
  the list's own conditions and refs. Items of a list with a letter such as đ or lj have no `tač.` form (check_norms.py): their norms
  stand on the paragraph, one per item, the quote being the item.
- Brčko only, '= 6 8': čl. 6 is worded as čl. 8 of the Federation's law, whose lines it takes (items by position); the lines that
  follow replace those with the same cite, 'cite | !' removes them. --compare prints the words that differ in every article taken over.

Provisions of the same act cited in the quote are added to `refs`. Both files are overwritten: run it again after a rebuild of the text.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
import insolvency_norms  # noqa: E402
import rs_insolvency_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
SOURCES = HERE / "registration_norms"
ISSUE = "MH-81"
ACTS = {
    "state": "okvirni-zakon-o-registraciji-poslovnih-subjekata-u-bosni-i-hercegovini",
    "fbih": "zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine",
    "brcko": "zakon-o-registraciji-poslovnih-subjekata-u-brcko-distriktu-bosne-i-hercegovine",
    "rs": "zakon-o-registraciji-poslovnih-subjekata-u-republici-srpskoj",
}
TERRITORY = {"state": "Bosnia and Herzegovina", "fbih": "the Federation", "brcko": "Brčko District", "rs": "Republika Srpska"}
WHO = {
    "LAW": "this Law", "RC": "competent registration court (nadležni registarski sud)", "C": "registration court (registarski sud)",
    "AP": "applicant (podnosilac prijave)", "E": "registered entity (subjekt upisa)", "F": "founder (osnivač)",
    "HC": "second-instance court (drugostepeni sud)", "TAX": "competent tax authority (nadležni porezni organ)",
    "CUS": "competent customs authority (nadležni carinski organ)", "REG": "Register (registar)",
    "BOOK": "main book of the Register (glavna knjiga registra)", "DOCS": "collection of documents of the Register (zbirka isprava registra)",
    "CLS": "authority classifying entities by activity (organ za razvrstavanje subjekata po djelatnostima)",
    "IP": "person with a legal interest (lice koje ima pravni interes)", "ANY": "any person", "PART": "participant in the procedure (učesnik u postupku)",
    "SPA": "special category of applicants for deletion (posebna kategorija podnosilaca zahtjeva)", "NOT": "notary (notar)",
    "AG": "Agency for Intermediary, IT and Financial Services (Agencija)", "ENT": "Entities and Brčko District (entiteti i Brčko Distrikt)",
    "JC": "Judicial Commission (Pravosudna komisija Brčko distrikta BiH)", "G": "government (Vlada)", "MR": "minister (ministar pravde)",
    "OFF": "responsible person in the court (odgovorno lice u sudu)", "DEC": "registration decision (rješenje o registraciji)",
    "JIS": "single information system for registration (JIS)", "AUTH": "competent authority",
}


def labels(unit: str) -> list[str]:
    return re.findall(r"(?m)^([a-zčćšđž]{1,2}|\d{1,2})\) ", unit)


def fields(line: str) -> list[str]:
    return ([x.strip() for x in line.split("|")] + [""] * 8)[:8]


def rows_of(path: Path) -> list[list[str]]:
    """The lines as fields, each list written out."""
    rows, head = [], None
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        if line.startswith("- "):
            text, conditions, values = ([x.strip() for x in line[2:].split("|")] + ["", ""])[:3]
            item, text = text.split(" ", 1)
            rows.append([head[0][:-1] + item, head[1], head[2], head[3].replace("$", text), "; ".join(x for x in (head[4], conditions) if x),
                         "; ".join(x for x in (head[5], values) if x), "", head[7]])
            continue
        f = fields(line)
        if f[0].endswith(".@"):
            head = f if f[0].count(".") == 2 else [f[0][:-1] + ".@", *f[1:]]   # '13.@' as '13..@'
        else:
            rows.append(f)
    return rows


def units_of(paragraphs: list[str], st: str) -> str:
    return check_norms.paragraph(paragraphs, st) if st else "\n".join(paragraphs)


def twin_rows(rows: list[list[str]], base: list[list[str]], mine: dict, theirs: dict) -> list[list[str]]:
    """Brčko's rows with every '= n m' written out from the Federation's."""
    out, block, taken = [], None, []

    def close() -> None:
        nonlocal block, taken
        if block is None:
            return
        n, copied = block
        order = list(dict.fromkeys(r[0].lstrip("*") for r in copied))
        by = {c: [r for r in copied if r[0].lstrip("*") == c] for c in order}
        for c in dict.fromkeys(r[0].lstrip("*") for r in taken):
            by[c] = [r for r in taken if r[0].lstrip("*") == c and r[1] != "!"]
        items = {st: labels(units_of(mine[f"čl. {n}"], st) or "") for st in {(c + "..").split(".")[1] for c in by}}

        def place(cite: str) -> tuple:
            _, st, item = (cite.split(".") + ["", ""])[:3]
            return int(st or 0), items[st].index(item) + 1 if item else 0
        for c in sorted(by, key=place):
            out.extend(by[c])
        block, taken = None, []

    for r in rows:
        if r[0].startswith("= "):
            close()
            n, m = r[0][2:].split()
            copied = []
            for b in base:
                star, cite = ("*", b[0][1:]) if b[0].startswith("*") else ("", b[0])
                art, st, item = (cite.split(".") + ["", ""])[:3]
                if art != m:
                    continue
                if item:
                    a, z = labels(units_of(theirs[f"čl. {m}"], st)), labels(units_of(mine[f"čl. {n}"], st))
                    if a.index(item) >= len(z):
                        continue
                    item = z[a.index(item)]
                copied.append([star + n + (f".{st}" if st or item else "") + (f".{item}" if item else ""), *b[1:]])
            block = (n, copied)
        elif block and r[0].lstrip("*").split(".")[0] == block[0]:
            taken.append(r)
        else:
            close()
            out.append(r)
    close()
    return out


def build(order: str, rows: list[list[str]], acts: dict) -> tuple[list[dict], list[dict]]:
    name, names = f"{order}/{ACTS[order]}", list(acts)
    norms, records, seen, last = [], [], {}, 0
    for cite, mod, addressee, action, conditions, values, spec, more in rows:
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        where = f"{name} {cite}"
        if f"čl. {n}" not in acts or names.index(f"čl. {n}") < last:
            raise SystemExit(f"{where}: no such article, or out of order")
        last = names.index(f"čl. {n}")
        paragraphs = acts[f"čl. {n}"]
        numbered = bool(re.match(r"\(1\)|1\. ", paragraphs[0]))
        unit = units_of(paragraphs, st)
        if (st and not numbered) or unit is None:
            raise SystemExit(f"{where}: {len(paragraphs)} paragraphs")
        if numbered and not st and not spec:
            raise SystemExit(f"{where}: numbered paragraphs, and no quote")
        parent = f"čl. {n}" + (f" st. {st}" if st else "")
        if item and any(not re.fullmatch(r"[a-z]|\d+", x) for x in labels(unit)):   # a list with đ), lj): no `tač.` form
            line = next((x for x in unit.split("\n") if x.startswith(item + ") ")), None)
            if line is None:
                raise SystemExit(f"{where}: no such item")
            unit, item = line.split(") ", 1)[1], ""
        article = parent + (f" tač. {item}" if item else "")
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": ISSUE})
            continue
        if mod not in MODALITY or not action:
            raise SystemExit(f"{where}: modality {mod!r}, action {action!r}")
        if item:
            found = check_norms.list_item_match(unit, item)
            if not found:
                raise SystemExit(f"{where}: no such item")
            unit = found[1].strip()
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^(\(\d+\)|\d+\.)\s+", "", cut(unit, spec, where))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        cited = (insolvency_norms if order in ("fbih", "brcko") else rs_insolvency_norms).refs_of   # 'stava (1)' and 'stava 1', 'st. 1. t. a)'
        refs = [r for r in cited(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        place = TERRITORY[order]
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")).replace("{T}", place),
                      "action": action.replace("{T}", place), "conditions": [c.strip().replace("{T}", place) for c in conditions.split(";") if c.strip()],
                      "values": vals, "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    return norms, records


def compare(rows: list[list[str]], mine: dict, theirs: dict) -> None:
    def words(paragraphs: list[str]) -> list[str]:
        return re.findall(r"\w+|[()]", "\n".join(paragraphs))
    for r in rows:
        if r[0].startswith("= "):
            n, m = r[0][2:].split()
            a, b = words(theirs[f"čl. {m}"]), words(mine[f"čl. {n}"])
            diff = [f"{' '.join(a[i:j])} -> {' '.join(b[k:l])}" for tag, i, j, k, l in difflib.SequenceMatcher(None, a, b, False).get_opcodes() if tag != "equal"]
            print(f"čl. {n} (FBiH čl. {m}): " + "; ".join(diff))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("orders", nargs="*", metavar="ORDER", help="state, fbih, brcko, rs; none: all")
    parser.add_argument("--compare", action="store_true")
    args = parser.parse_args()
    if unknown := set(args.orders) - set(ACTS):
        parser.error(f"unknown legal order: {', '.join(sorted(unknown))}")
    texts = {o: {a["article"]: a["paragraphs"] for a in map(json.loads, open(CORPUS / o / s / "articles.jsonl", encoding="utf8"))} for o, s in ACTS.items()}
    if args.compare:
        compare(rows_of(SOURCES / "brcko.txt"), texts["brcko"], texts["fbih"])
        return 0
    problems = []
    for order in args.orders or ACTS:
        rows = rows_of(SOURCES / f"{order}.txt")
        if order == "brcko":
            rows = twin_rows(rows, rows_of(SOURCES / "fbih.txt"), texts["brcko"], texts["fbih"])
        norms, records = build(order, rows, texts[order])
        folder = CORPUS / order / ACTS[order]
        for file, lines in (("norms.jsonl", norms), ("coverage.jsonl", records)):
            (folder / file).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf8")
        print(f"{order}: {len(norms)} norms, {len(records)} coverage records")
        problems += check_norms.check(folder, folder / "norms.jsonl")
        act = coverage.load(folder)
        problems += act.problems + [f"{order} {u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units if u.cls in ("unread", "ambiguous")]
    print("\n".join(problems) or "no problem, every unit read")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
