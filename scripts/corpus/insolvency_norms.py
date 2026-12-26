#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the bankruptcy and liquidation laws of FBiH and Brčko District (insolvency.py; MH-2321).

  python3 scripts/corpus/insolvency_norms.py

The norms are written by hand, after reading each article, in insolvency_norms_*.txt: '@ <act> [<act>]' starts an act, or the two
parallel bankruptcy laws; then one line per norm: cite | modality | addressee | action | conditions | values | quote | further refs.
`cite` is article.paragraph.item ('30.1.b'; '28..a' is čl. 28 tač. a, an article without numbered paragraphs). A quote left out is the
whole provision, 'a...b' runs from the words a to the words b, 'a' alone to the end of its line. '*' before the cite: the norm's action
names every item, and a `covered` record says so. 'cite | - | note' is a `no_norm` record.

The two bankruptcy laws have the same articles and mostly the same words. A line holds for both, 'F ' before it for the Federation's
law alone, 'B ' for Brčko's alone; insolvency.py --differences prints every difference of the texts, and each was read. Items of a common line carry the
Federation's letters; Brčko's list, lettered without č, ć, dž, đ, is cited by position. Items of a list with such a letter have no
`tač.` form (check_norms.py): their norms stand on the paragraph, one per item, the quote being the item. {PUB} is replaced by the places of publication
the provision itself names, {OF} and {IN} by the territory.
The script overwrites both files: run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
ISSUE = "MH-2321"
WHO = {
    "LAW": "this Law", "C": "court (sud)", "J": "bankruptcy judge (stečajni sudija)", "T": "bankruptcy trustee (stečajni upravnik)",
    "PT": "temporary bankruptcy trustee (privremeni stečajni upravnik)", "CM": "commissioner (povjerenik)", "D": "debtor (dužnik)",
    "BD": "bankruptcy debtor (stečajni dužnik)", "CR": "creditor (povjerilac)", "CRS": "creditors (povjerioci)",
    "BC": "bankruptcy creditor (stečajni povjerilac)", "SC": "creditor with a right of separate satisfaction (razlučni povjerilac)",
    "EC": "creditor with a right of exclusion (izlučni povjerilac)", "MC": "creditor of the bankruptcy estate (povjerilac stečajne mase)",
    "ASM": "creditors' assembly (skupština povjerilaca)", "COM": "creditors' committee (odbor povjerilaca)",
    "P": "proposer (predlagač)", "REP": "body authorised to represent the debtor (organ ovlašten za zastupanje)",
    "FIA": "FIA (Finansijsko-informatička agencija)", "L": "liquidator (likvidator)", "LT": "liquidation trustee (likvidacioni upravnik)",
    "LD": "liquidation debtor (likvidacioni dužnik)", "FT": "foreign bankruptcy trustee (strani stečajni upravnik)",
    "W": "workers (radnici)", "BANK": "commercial bank (poslovna banka)",
}
OF_ACT = {
    "fbih": {"MR": "minister (federalni ministar pravde)", "MJ": "ministry (Federalno ministarstvo pravde)",
             "HC": "second-instance court (drugostepeni sud)", "G": "government (Vlada Federacije BiH)"},
    "brcko": {"MR": "Judicial Commission (Pravosudna komisija Brčko distrikta BiH)", "MJ": "Judicial Commission (Pravosudna komisija Brčko distrikta BiH)",
              "HC": "Appellate Court (Apelacioni sud Brčko distrikta BiH)", "G": "government (Vlada Brčko distrikta BiH)"},
}
PLACES = {"fbih": {"OF": "of the Federation", "IN": "in the Federation"}, "brcko": {"OF": "of Brčko District", "IN": "in Brčko District"}}
CHANNELS = [(r"oglasn\w+ (?:tabl|ploč)\w+ dužnika", None), (r"oglasn\w+ (?:tabl|ploč)", "the court's notice board"),
            (r"(?:web|internet) stranic\w+ suda|stranic\w+[ -–]+elektronsk|na web stranici", "the court's website"),
            (r"elektronsk\w+ tabl", "its electronic board"), (r"Službe\w+ novin\w+ Federacije", "Službene novine Federacije BiH"),
            (r"Služben\w+ glasnik\w* Brčko", "Službeni glasnik Brčko distrikta BiH"), (r"Služben\w+ glasnik\w* BiH", "Službeni glasnik BiH"),
            (r"stranici FIA", "the FIA website")]
NUMBER = r"\(?\d+[a-z]?\)?\.?"
SERIES = rf"{NUMBER}(?:(?:\s*,\s*|\s+i\s+|\s+ili\s+|\s+do\s+|\s+i/ili\s+){NUMBER}(?![\d)]))*"


def numbers(text: str) -> list[str]:
    span = re.fullmatch(rf"({NUMBER})\s+do\s+({NUMBER})", text.strip())
    found = re.findall(r"\d+[a-z]?", text)
    if span and found[0].isdigit() and found[1].isdigit() and int(found[1]) - int(found[0]) < 6:
        return [str(n) for n in range(int(found[0]), int(found[1]) + 1)]
    return found


def refs_of(quote: str, article: str) -> list[str]:
    """The provisions of this act the quote cites: 'člana 9. stav (1)', 'st. (1) i (4) ovog člana', 'čl. 63. i 64.'."""
    out, here = [], r"\bst(?:av\w*|\.)\s+(?P<st>" + SERIES + ")"
    for m in re.finditer(r"\bčl(?:an\w*|\.)\s*(?:od\s+)?(?P<art>" + SERIES + rf")(?:\s*{here})?", quote):
        tail = quote[m.end():m.end() + 60]
        if re.match(r"[^.;]{0,25}\b(Zakona o|Krivičnog zakona|Ustava)\b", tail) and not re.match(r"\s*ovoga? zakona", tail):
            continue
        arts = numbers(m["art"])
        out += [f"čl. {n}" for n in arts[:-1]] + ([f"čl. {arts[-1]} st. {s}" for s in numbers(m["st"])] if m["st"] else [f"čl. {arts[-1]}"])
    for m in re.finditer(here + r"[^.;]{0,20}?\s*ovoga? (?:ovog )?član", quote):
        out += [f"{article} st. {s}" for s in numbers(m["st"])]
    return out


def labels(unit: str) -> list[str]:
    return re.findall(r"(?m)^([a-zčćšđž]{1,2}|\d{1,2})\) ", re.sub(r"^\(\d+\) ", "", unit))


def fill(text: str, quote: str, order: str) -> str:
    places = [name for pattern, name in CHANNELS if name and re.search(pattern, quote)]
    if "{PUB}" in text and not places:
        raise SystemExit(f"no place of publication in {quote[:80]!r}")
    for key, value in (PLACES[order] | {"PUB": ", ".join(places)}).items():
        text = text.replace("{" + key + "}", value)
    return text


def build(name: str, lines: list[str], twin: dict | None) -> None:
    """twin: the articles of the Federation's law, whose item letters the common lines carry."""
    folder, order = CORPUS / name, name.split("/")[0]
    codes = WHO | OF_ACT[order]
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        own = line[:2] in ("F ", "B ")
        line = line[2:] if own else line
        cite, mod, addressee, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1)") or (st and int(st) > len(paragraphs)):
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs")
        unit = paragraphs[int(st) - 1] if st else "\n".join(paragraphs)
        whole = unit
        if item and twin and not own:
            other = twin[f"čl. {n}"]
            theirs, ours = labels(other[int(st) - 1] if st else "\n".join(other)), labels(unit)
            i = theirs.index(item)
            if len(theirs) != len(ours) and theirs[:i + 1] != ours[:i + 1]:
                raise SystemExit(f"{name} {cite}: items {theirs} / {ours}")
            item = ours[i]
        parent = f"čl. {n}" + (f" st. {st}" if st else "")
        if item and any(not re.fullmatch(r"[a-z]|\d+", x) for x in labels(whole)):   # a list with č), dž): no `tač.` form
            unit, item = next(x for x in unit.split("\n") if x.startswith(item + ") ")).split(") ", 1)[1], ""
        article = parent + (f" tač. {item}" if item else "")
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": ISSUE})
            continue
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\)\s*", "", cut(unit, spec, f"{name} {cite}"))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(codes.get(x.strip(), x.strip()) for x in addressee.split(";")),
                      "action": fill(action, quote, order),
                      "conditions": [fill(c.strip(), whole, order) for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{name}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    pairs: list[tuple[str, str]] = []
    for path in sorted(HERE.glob("insolvency_norms_*.txt")):
        names: list[str] = []
        for line in path.read_text(encoding="utf8").split("\n"):
            if line.startswith("@ "):
                names = line[2:].split()
                pairs += [(names[0], names[1])] if len(names) == 2 else []
                for name in names:
                    acts.setdefault(name, [])
            elif line and not line.startswith("#"):
                for name in names:
                    if line[:2] not in ("F ", "B ") or (line[0] == "F") == name.startswith("fbih"):
                        acts[name].append(line)
    problems = []
    for name, lines in acts.items():
        first = next((a for a, b in pairs if b == name), None)
        twin = {a["article"]: a["paragraphs"] for a in map(json.loads, open(CORPUS / first / "articles.jsonl", encoding="utf8"))} if first else None
        build(name, lines, twin)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
