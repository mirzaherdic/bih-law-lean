#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH and Hercegovačko-neretvanski kanton laws on catering (catering.py;
MH-2075).

  python3 scripts/corpus/catering_norms.py

The norms are written by hand, after reading each article, in catering_norms_fbih.txt and catering_norms_hnk.txt, one line
per norm: cite | modality | addressee | action | conditions (';') | values (';') | quote | further refs (';').
`cite` is '14.2' (čl. 14 st. 2), '10.1.a' (čl. 10 st. 1 tač. a), '26.a' (item a of an article of one paragraph) or '11.1#3':
the 3rd item of a list printed '1.' or '-', which stays on its paragraph (corpus/README.md) and whose words are the quote.
A quote left out is the whole provision; 'a...b' runs from the words a to the words b of it, 'a' alone is
those words. '*' marks a norm that names every item of its paragraph's list: a `covered` record is written. '= <id>' keeps, at
that place, a norm already in norms.jsonl that this file does not write (those of MH-2060). The script expands the addressee
codes and adds the fine of a penal provision and the articles the quote cites. Run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

SLUG = "zakon-o-ugostiteljskoj-djelatnosti"
ISSUE = "MH-2075"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
COMMON = {
    "LAW": "this Law", "U": "caterer (ugostitelj)", "NO": "competent municipal or city administrative body (nadležni organ)",
    "HH": "natural person in a household (fizičko lice u domaćinstvu)", "PL": "legal person (pravno lice)",
    "OL": "responsible person in the legal person (odgovorno lice)", "FL": "natural person (fizičko lice)",
    "RC": "ruling on the category of an establishment", "RH": "ruling approving services to a natural person in a household",
}
ACTS = {
    "fbih": ("catering_norms_fbih.txt", {
        "FM": "Federal Ministry of Environment and Tourism (Ministarstvo)", "MIN": "Federal Minister of Environment and Tourism (ministar)",
        "FUIP": "Federal Administration for Inspection Affairs (Federalna uprava za inspekcijske poslove)",
        "INS": "inspector (inspektor)", "RF": "ruling approving the founding of a catering shop",
        "RHM": "member of a rural household (član seoskog domaćinstva)"},
        {"63.1": (1500, 15000), "63.2": (1000, 3000), "63.3": (150, 1500), "64.1": (1000, 10000), "64.2": (200, 2000),
         "64.3": (150, 1500), "65.1": (500, 5000), "65.2": (200, 2000), "65.3": (150, 1500), "66.1": (500, 5000),
         "67": (150, 1500), "68": (100, 1000), "69.1": (50, 500)}),
    "canton-hercegovacko-neretvanski": ("catering_norms_hnk.txt", {
        "M": "cantonal Ministry of Trade, Tourism and Environmental Protection (Ministarstvo)", "CG": "cantonal government (Vlada)",
        "MIN": "cantonal Minister of Trade, Tourism and Environmental Protection (ministar)",
        "INS": "inspector (inspektor)", "RF": "ruling approving the founding of a catering establishment",
        "RO": "operating permit ruling (rješenje o odobrenju za rad)", "FARM": "holder or member of a family farm (porodično poljoprivredno gazdinstvo)"},
        {"62.1": (1500, 15000), "62.2": (1000, 3000), "62.3": (500, 1500), "63.1": (1500, 15000), "63.2": (1000, 3000),
         "63.3": (500, 1500), "64.1": (1000, 10000), "65.1": (500, 5000), "65.2": (200, 2000), "65.3": (150, 1500),
         "66": (500, 1500), "67": (100, 1000), "68.1": (100, 1000)}),
}
# 'stava 1.', 'st. 1., 2. i 3.', 'tač. od 2. do 8.', 'tačka c)', 'tačke a. i b.'
NUMBERS = r"\d+\.?(?:(?:, i |, | i | do )\d+\.?)*"
ITEMS = r"(?:\d+\.?|[a-z][.)]?(?![a-z]))(?:(?:, i |, | i | do )(?:\d+\.?|[a-z][.)]?(?![a-z])))*"
PLACE = rf"(?:,? ?(?:st\.|stav\w*)\.? ?(?P<sts>{NUMBERS})(?:,? ?i? ?(?:tač\.|tačk\w*|taka) (?:od )?(?P<tacs>{ITEMS}))?)?"
CITED = re.compile(rf"\b(?:čl\.|član\w*) (?:od )?(?P<arts>{NUMBERS})" + PLACE)
HERE_CITED = re.compile(rf"\b(?:st\.|stav\w*)\.? (?P<sts>{NUMBERS})(?: ?(?:tač\.|tačk\w*) (?P<tacs>{ITEMS}))? ?(?:[Oo]v\w+) član")


def spread(group: str | None) -> list[str]:
    """'2. do 8.' -> 2 … 8; '1., 2. i 3.' -> 1, 2, 3."""
    out: list[str] = []
    marks = re.findall(r"\d+|\bdo\b|\b[a-z]\b", group or "")
    for i, mark in enumerate(marks):
        if mark == "do" and out and marks[i + 1:]:
            out += [str(n) for n in range(int(out[-1]) + 1, int(marks[i + 1]))]
        elif mark != "do" and not (mark == "i" and re.search(r" i ", group or "") and not re.search(r"i[.)]", group or "")):
            out.append(mark)
    return out


def refs_of(text: str, article: str) -> list[str]:
    """The provisions of the same act the words cite; points printed '1.' have no tač. form in norms, but one in refs."""
    out: list[str] = []
    for m in CITED.finditer(text):
        arts, sts, tacs = spread(m["arts"]), spread(m["sts"]), spread(m["tacs"])
        out += places(arts, sts, tacs)
    for m in HERE_CITED.finditer(text):
        out += places([article.removeprefix("čl. ")], spread(m["sts"]), spread(m["tacs"]))
    return list(dict.fromkeys(out))


def places(arts: list[str], sts: list[str], tacs: list[str]) -> list[str]:
    if len(arts) > 1 or not sts:
        return [f"čl. {n}" for n in arts]
    if len(sts) > 1 or not tacs:
        return [f"čl. {arts[0]} st. {s}" for s in sts]
    return [f"čl. {arts[0]} st. {sts[0]} tač. {t}" for t in tacs]


def cut(unit: str, spec: str, where: str) -> str:
    if not spec:
        return unit
    a, b = (spec.split("...", 1) + [""])[:2]
    if a not in unit:
        raise SystemExit(f"{where}: {a!r} not in the provision")
    start = unit.index(a)
    if not b:
        return a
    end = unit.find(b, start + len(a))
    if end < 0:
        raise SystemExit(f"{where}: {b!r} not after {a!r}")
    return unit[start:end + len(b)]


def unit_of(paragraphs: list[str], st: str | None, item: str | None, number: str | None, where: str) -> str:
    if len(paragraphs) > 1 and not st:
        raise SystemExit(f"{where}: the article has {len(paragraphs)} paragraphs")
    if st:
        i = check_norms.paragraph_index(paragraphs, st)
        if i is None:
            raise SystemExit(f"{where}: no such paragraph")
        text = paragraphs[i]
    else:
        text = paragraphs[0]
    if item:
        m = check_norms.list_item_match(text, item)
        if not m:
            raise SystemExit(f"{where}: no such item")
        return m.group(1).strip().rstrip(";,.:")
    if number:
        items = re.findall(r"^(?:\d+\.|-) (.*)$", text, re.M)
        return items[int(number) - 1].strip().rstrip(";,.")
    return re.sub(r"^\(\d+ ?\) ", "", text)


def build(place: str, source: str, who: dict, fines: dict) -> None:
    folder = HERE.parents[1] / "corpus" / place / SLUG
    articles = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    before = {n["id"]: n for n in map(json.loads, open(folder / "norms.jsonl", encoding="utf8"))}
    lines = [x for x in (HERE / source).read_text(encoding="utf8").splitlines() if x and not x.startswith("#")]
    kept = {x[2:].strip() for x in lines if x.startswith("= ")}
    norms, records = [], []
    taken = {i: before[i] for i in kept}
    for line in lines:
        if line.startswith("= "):
            norms.append(before[line[2:].strip()])
            continue
        f = [x.strip() for x in line.split("|")] + [""] * 8
        if len(f) > 16:
            raise SystemExit(f"{line[:40]}: too many fields")
        cite, mod, addressee, action, conds, values, spec, more = f[:8]
        covered, where = cite.startswith("*"), cite.lstrip("*")
        body, _, number = where.partition("#")
        art, *rest = body.split(".")
        item = rest.pop() if rest and rest[-1].isalpha() else None
        st = rest[0] if rest else None
        article = f"čl. {art}"
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{place}/{SLUG}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        nid, n = base, 1
        while nid in taken:
            n += 1
            nid = f"{base}.{n}"
        unit = unit_of(articles[article], st, item, number, where)
        quote = cut(unit, spec, where)
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        fine = fines.get(art + (f".{st}" if st else ""))
        if fine:
            val.update({"fine_min_km": fine[0], "fine_max_km": fine[1]})
        refs = [r for r in refs_of(quote, article) if r != key]
        for i, r in enumerate(refs):   # 'član 43. stav 1. tačka c' of an article that numbers no paragraph
            m = re.match(r"(čl\. \w+) st\. 1\b", r)
            if m and len(articles[m[1]]) == 1 and not articles[m[1]][0].startswith("("):
                refs[i] = m[1] + r[m.end():]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        norm = {"id": nid, "article": key, "modality": MODALITY[mod],
                "addressee": "; ".join(who.get(p.strip(), p.strip()) for p in addressee.split(";")), "action": action,
                "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val,
                "refs": list(dict.fromkeys(refs)), "quote": quote}
        if re.search(r"(?:^|; )[A-Z]{1,5}(?:$|;)", norm["addressee"]) or not action:
            raise SystemExit(f"{where}: addressee code or action missing: {norm['addressee']}")
        taken[nid] = norm
        norms.append(norm)
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(folder / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{place}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    for place, (source, who, fines) in ACTS.items():
        build(place, source, COMMON | who, fines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
