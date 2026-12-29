#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS laws on elections, referendum, immunity and party financing (MH-2937).

  python3 scripts/corpus/rs_elections_norms.py

The norms are written by hand, after reading each article, in rs_elections_norms/<file>.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article.paragraph.item ('22.2.1', '41..1' in an
article of one unnumbered paragraph); '#4' ('6.1#4') is the item printed "4." or "г)", which has no `tač.` form: the norm stays on the paragraph and
only the quote is taken from the item. A quote left out is the whole provision; 'a...b' runs from the words a to the words b of it. The articles the
quote cites become refs, those of the state Election Law with its title. A line '@čl. 63 st. 1 | status | note' is a coverage record; a 'covered'
one names every norm on its provision. It overwrites both files, so run it again after a rebuild of a text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_hunting_norms import value  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ACTS = {
    "election_law": "rs/izborni-zakon-republike-srpske",
    "referendum": "rs/zakon-o-referendumu-i-gradjanskoj-inicijativi",
    "immunity": "rs/zakon-o-imunitetu-republike-srpske",
    "party_financing": "rs/zakon-o-finansiranju-politickih-stranaka-iz-budzeta-republike-grada-i-opstine",
}
STATE_LAW = "Izborni zakon Bosne i Hercegovine"
WHO = {
    "LAW": "this Law", "ANY": "any person", "CIK": "Central Election Commission of BiH",
    "RIK": "Republic Election Commission (Republička izborna komisija)", "GIK": "city election commission (gradska izborna komisija)",
    "OIK": "municipal election commission", "BO": "polling station committee", "BOP": "president of a polling station committee",
    "BOM": "member of a polling station committee", "NS": "National Assembly of Republika Srpska",
    "VN": "Council of Peoples of Republika Srpska (Vijeće naroda)", "SO": "municipal assembly (skupština opštine)",
    "SOG": "municipal or city assembly (skupština opštine, odnosno grada)", "GS": "city assembly (gradska skupština)",
    "MAY": "head of municipality (načelnik opštine)", "CMAY": "mayor of a city (gradonačelnik)",
    "REC": "recall commission (Komisija za sprovođenje postupka opoziva)", "PS": "political subject",
    "PP": "political party", "PI": "political party or independent candidate", "LIST": "certified political party, coalition or list of independent candidates",
    "CAND": "candidate", "EM": "elected member of a body of government", "AUTH": "competent authority", "MUN": "competent municipal bodies",
    "STAFF": "candidates, supporters and election administration staff", "SMZ": "council of a local community (Savjet mjesne zajednice)",
    "PRES": "President and Vice-Presidents of Republika Srpska", "V": "voter", "CIT": "citizen with the right to vote in a referendum",
    "CITIZEN": "citizen", "COM": "competent commission (Republic Election Commission or municipal election commission)",
    "MUP": "Ministry of the Interior of RS (Ministarstvo unutrašnjih poslova)", "SC": "Supreme Court of Republika Srpska (Vrhovni sud)",
    "IO": "initiative committee (inicijativni odbor)", "CB": "body competent to adopt the act or decide on the matter (nadležni organ)",
    "MEDIA": "media", "CALL": "body that called the referendum",
    "OFF": "member of a referendum body or employee of a body or institution",
    "MF": "Ministry of Finance of RS or competent service of the unit of local self-government", "RSLSU": "Republika Srpska; unit of local self-government",
}
VALUES = {
    "F1": "fine_min_km=500; fine_max_km=1500", "F2": "fine_min_km=1000; fine_max_km=3000",
    "M6": "deadline_months=6; deadline_from=entry into force of this Law",
}
STRUCK = "that provision was put out of force by the Constitutional Court of BiH, U-13/24"
LETTERS = dict(zip("абвгде", "abvgde"))
NUM = r"\d+[а-д]?"
NUMS = rf"{NUM}(?:\.?(?:, | и ){NUM})*"
STS = rf"(?:став\w*|ст\.) (?P<s>{NUMS})\.?"
TS = r"(?:тачк\w*|тачка|т\.) (?P<t>\d+|[а-д](?=\)))"
CITED = re.compile(rf"\b(?:[Чч]лан\w*|чл\.) (?P<a>{NUMS})(?![\d.]*\d)\.?(?: {STS})?(?: {TS})?(?!\.?,? (?:Изборног закона|Закона|и \d|\d))")
OWN = re.compile(rf"(?:\b{STS}(?: {TS})?|\b{TS.replace('<t>', '<t2>')}\.?) (?:ов(?:ог|им|ом) члан|изврш)")
OF_STATE = re.compile(r"члан\w* ((?:\d+\.\d+)(?: и \d+\.\d+)*) Изборног закона")
NAMES_STATE = re.compile(r"Изборн\w+ закон\w* (?:БиХ|Босне и Херцеговине)")
ITEM = re.compile(r"^(\d+а?\.|[а-д]\)) ", re.M)


def latin(n: str) -> str:
    return "".join(LETTERS.get(c, c) for c in n)


def refs_of(text: str, article: str) -> list[str]:
    out = []
    for m in [*CITED.finditer(text), *OWN.finditer(text)]:
        g = m.groupdict()
        for a in re.findall(NUM, g["a"]) if g.get("a") else [article.removeprefix("čl. ")]:
            for s in re.findall(r"\d+", g["s"] or "") or [""]:
                t = g.get("t") or g.get("t2")
                out.append(f"čl. {latin(a)}" + (f" st. {s}" if s else "") + (f" tač. {latin(t)}" if t else ""))
    cited = [n for m in OF_STATE.finditer(text) for n in re.findall(r"\d+\.\d+", m[1])]
    out += [f"{STATE_LAW} čl. {n}" for n in cited] or ([STATE_LAW] if NAMES_STATE.search(text) else [])
    return list(dict.fromkeys(out))


def item_text(unit: str, label: str, cite: str) -> str:
    """The item printed 'label.' or 'label)', with every line of it, without its label."""
    marks = list(ITEM.finditer(unit))
    for i, m in enumerate(marks):
        if m[1][:-1] == label:
            return unit[m.end():marks[i + 1].start() if i + 1 < len(marks) else len(unit)].strip()
    raise SystemExit(f"{cite}: no item {label}")


def build(name: str, act: str) -> int:
    folder = HERE.parents[1] / "corpus" / act
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in (HERE / "rs_elections_norms" / f"{name}.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("# "):
            continue
        f = [x.strip() for x in line.split("|")]
        if line.startswith("@"):
            records.append(f)
            continue
        cite, mod, who, action, conditions, values, spec, more = (f + [""] * 8)[:8]
        where, _, label = cite.partition("#")
        n, st, item = (where.split(".") + ["", ""])[:3]
        article, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
        if len(f) > 8 or bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(f)} fields, {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        if label:
            unit = item_text(unit, label, cite)
        base = f"{act}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        refs = refs_of(quote, article) + [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
                      "conditions": [c.strip().replace("STRUCK", STRUCK) for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, v in
                                 (p.split("=", 1) for p in VALUES.get(values, values).split(";") if p.strip())},
                      "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
    out = []
    for provision, status, note in records:
        r = {"provision": provision[1:], "status": status}
        if status == "covered":
            r["norms"] = [n["id"] for n in norms if n["article"] == r["provision"]]
        out.append({**r, "note": note, "issue": "MH-2937"})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", out)):
        (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or f"{act}: {len(norms)} norms; check_norms: no problem")
    return len(problems)


if __name__ == "__main__":
    sys.exit(1 if sum(build(name, act) for name, act in ACTS.items()) else 0)
