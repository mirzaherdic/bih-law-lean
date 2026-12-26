#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS bankruptcy and liquidation laws (rs_insolvency.py; MH-2322).

  python3 scripts/corpus/rs_insolvency_norms.py [--check FILE]

The norms are written by hand, after reading each article, in rs_insolvency_norms/<act>-<first>-<last>.txt, one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: article.paragraph.item ('30.1.2'; '12..1' is čl. 12 tač. 1, an article without numbered paragraphs; '7' the whole article).
  Several norms on one provision are lines with the same cite. '*' before the cite: the norm names every item of the list, and a
  `covered` record says so. 'cite | - | note' is a `no_norm` record.
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: codes of WHO or words, joined by ';'.
- conditions, values ('k=v') and refs are separated by ';'.
- quote: left out, the whole provision; 'a...b' from the words a to the words b, 'a' alone to the end of its line.

Provisions of the same act cited in the quote are added to `refs`. Both files are overwritten: run it again after a rebuild of the text.
--check FILE reads one file alone and writes nothing: its errors, and the units of its articles that no norm or record covers.
"""
import argparse
import json
import re
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus" / "rs"
SOURCES = HERE / "rs_insolvency_norms"
ACTS = {"stecaj": "zakon-o-stecaju", "likvidacija": "zakon-o-likvidacionom-postupku"}
ISSUE = "MH-2322"
WHO = {
    "LAW": "this Law", "C": "court (sud)", "J": "bankruptcy judge (stečajni sudija)", "T": "bankruptcy trustee (stečajni upravnik)",
    "PT": "temporary bankruptcy trustee (privremeni stečajni upravnik)", "CM": "commissioner (povjerenik)", "D": "debtor (dužnik)",
    "BD": "bankruptcy debtor (stečajni dužnik)", "CR": "creditor (povjerilac)", "CRS": "creditors (povjerioci)",
    "BC": "bankruptcy creditor (stečajni povjerilac)", "SC": "creditor with a right of separate satisfaction (razlučni povjerilac)",
    "EC": "creditor with a right of exclusion (izlučni povjerilac)", "MC": "creditor of the bankruptcy estate (povjerilac stečajne mase)",
    "ASM": "creditors' assembly (skupština povjerilaca)", "COM": "creditors' committee (odbor povjerilaca)",
    "P": "proposer (predlagač)", "REP": "body authorised to represent the debtor (organ ovlašćen za zastupanje)",
    "LJ": "liquidation judge (likvidacioni sudija)", "LT": "liquidation trustee (likvidacioni upravnik)",
    "LD": "liquidation debtor (likvidacioni dužnik)", "OWN": "owners of capital of the business entity (vlasnici kapitala poslovnog subjekta)",
    "FT": "foreign bankruptcy trustee (strani stečajni upravnik)", "W": "workers (radnici)", "BANK": "commercial bank (poslovna banka)",
    "AG": "Agency for Intermediary, IT and Financial Services (Agencija)", "REG": "registration court (registarski sud)",
    "MR": "minister (ministar pravde)", "MJ": "ministry (Ministarstvo pravde)", "HC": "second-instance court (drugostepeni sud)",
    "G": "government (Vlada Republike Srpske)", "PARTY": "parties (stranke)",
}
NUMBER = r"\d+[a-z]?\)?\.?"
SERIES = rf"{NUMBER}(?:(?:\s*,\s*|\s+i\s+|\s+ili\s+|\s+do\s+){NUMBER}(?![\d)]))*"


def numbers(text: str) -> list[str]:
    found = re.findall(r"\d+[a-z]?", text)
    span = re.fullmatch(rf"{NUMBER}\s+do\s+{NUMBER}", text.strip())
    if span and found[0].isdigit() and found[1].isdigit() and int(found[1]) - int(found[0]) < 6:
        return [str(n) for n in range(int(found[0]), int(found[1]) + 1)]
    return found


def refs_of(quote: str, article: str) -> list[str]:
    """The provisions of this act the quote cites: 'člana 9. stav 1.', 'st. 1. i 4. ovog člana', 'čl. 63. i 64.'."""
    out, here = [], r"\bst(?:av\w*|\.)\s+(?:od\s+)?(?P<st>" + SERIES + ")"
    for m in re.finditer(r"\bčl(?:an\w*|\.)\s*(?:od\s+)?(?P<art>" + SERIES + rf")(?:\s*{here})?", quote):
        tail = quote[m.end():m.end() + 60]
        if re.match(r"[^.;)]{0,25}\b(Zakona o|Ustava)\b", tail) and not re.match(r"\s*ovoga? zakona", tail):
            continue
        arts = numbers(m["art"])
        out += [f"čl. {n}" for n in arts[:-1]] + ([f"čl. {arts[-1]} st. {s}" for s in numbers(m["st"])] if m["st"] else [f"čl. {arts[-1]}"])
    for m in re.finditer(here + r"[^.;]{0,25}?(?:\bt\.|)[^.;]{0,20}?\s*ovoga? član", quote):
        out += [f"{article} st. {s}" for s in numbers(m["st"])]
    return out


def build(slug: str, lines: list[str]) -> tuple[list[dict], list[dict]]:
    name = f"rs/{slug}"
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(CORPUS / slug / "articles.jsonl", encoding="utf8"))}
    norms, records, seen, last = [], [], {}, 0
    for line in lines:
        cite, mod, addressee, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        if int(n) < last:
            raise SystemExit(f"{name} {cite}: after čl. {last}")
        last = int(n)
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1)") or (st and int(st) > len(paragraphs)):
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs")
        unit = paragraphs[int(st) - 1] if st else "\n".join(paragraphs)
        parent = f"čl. {n}" + (f" st. {st}" if st else "")
        article = parent + (f" tač. {item}" if item else "")
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": ISSUE})
            continue
        if mod not in MODALITY or not action:
            raise SystemExit(f"{name} {cite}: modality {mod!r}, action {action!r}")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        if item:
            found = check_norms.list_item_match(unit, item)
            if not found:
                raise SystemExit(f"{name} {cite}: no such item")
            unit = found[1].strip()
        quote = re.sub(r"^\(\d+\)\s*", "", cut(unit, spec, f"{name} {cite}"))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    return norms, records


def write(folder: Path, norms: list[dict], records: list[dict]) -> None:
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")


def read(path: Path) -> list[str]:
    return [line for line in path.read_text(encoding="utf8").split("\n") if line.strip() and not line.startswith("#")]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", type=Path, metavar="FILE")
    args = parser.parse_args()
    files = [args.check] if args.check else sorted(SOURCES.glob("*.txt"), key=lambda p: int(p.stem.split("-")[1]))
    problems = []
    for key, slug in ACTS.items():
        mine = [p for p in files if p.stem.startswith(key + "-")]
        if not mine:
            continue
        lines = [line for p in mine for line in read(p)]
        norms, records = build(slug, lines)
        folder = CORPUS / slug
        print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")
        if not args.check:
            write(folder, norms, records)
            problems += check_norms.check(folder, folder / "norms.jsonl")
            continue
        first, final = map(int, args.check.stem.split("-")[1:])
        rows = [line for line in open(folder / "articles.jsonl", encoding="utf8")
                if first <= int(re.search(r"\d+", json.loads(line)["article"])[0]) <= final]
        with tempfile.TemporaryDirectory() as tmp:   # the act cut to the file's articles, for the coverage report
            part = Path(tmp) / "rs" / slug
            part.mkdir(parents=True)
            (part / "articles.jsonl").write_text("".join(rows), encoding="utf8")
            (part / "meta.json").write_text((folder / "meta.json").read_text(encoding="utf8"), encoding="utf8")
            write(part, norms, records)
            problems += check_norms.check(folder, part / "norms.jsonl", json.loads(rows[0])["article"], json.loads(rows[-1])["article"])
            coverage.CORPUS = Path(tmp)
            act = coverage.load(part)
            problems += act.problems + [f"{u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units
                                        if u.cls in ("unread", "ambiguous")]
    print("\n".join(problems[:60]) or ("no problem, every unit read" if args.check else "check_norms: no problem"))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
