#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on hunting (63/24, MH-2903).

  python3 scripts/corpus/rs_hunting_norms.py

The norms are written by hand, after reading each article, in rs_hunting_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article.paragraph.item ('17.1.2'; '61..1' in an
article of one unnumbered paragraph). A quote left out is the whole provision; 'a...b' runs from the words a to the words b of it. The articles
and paragraphs the quote cites become refs. F1 to F3 are the ranges of the penal articles, Y the time limit of čl. 87, OLD the earlier law.
It overwrites the file, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ACT = "rs/zakon-o-lovstvu"
FOLDER = HERE.parents[1] / "corpus" / ACT
WHO = {
    "LAW": "this Law", "ANY": "any person", "RS": "Republika Srpska", "GOV": "Government of RS (Vlada Republike Srpske)",
    "M": "Minister of Agriculture, Forestry and Water Management (ministar)",
    "MIN": "Ministry of Agriculture, Forestry and Water Management (Ministarstvo)",
    "IN": "Republic Administration for Inspection Affairs (Inspektorat)", "SAV": "hunting association union (Lovački savez)",
    "U": "hunting ground user (korisnik lovišta)", "HA": "hunting association (lovačko udruženje)", "HU": "hunter (lovac)",
    "GK": "gamekeeper (lovočuvar)", "MUN": "competent municipal or city body (nadležni opštinski ili gradski organ)",
    "COM": "commission for establishing and assessing the damage (komisija)", "IP": "injured party (oštećeni)",
    "LO": "owners of land and livestock and users of land in the hunting ground", "MAN": "manager of public roads and other public goods",
    "ROAD": "manager of public roads (upravljač javnih puteva)", "LP": "legal person or hunting ground user (pravno lice, odnosno korisnik lovišta)",
    "RP": "responsible person (odgovorno lice)", "NP": "natural person (fizičko lice)",
}
VALUES = {"F1": "fine_min_km=5000; fine_max_km=15000", "F2": "fine_min_km=3000; fine_max_km=9000", "F3": "fine_min_km=1000; fine_max_km=3000",
          "Y": "deadline_years=1; deadline_from=entry into force of this Law"}
MORE = {"OLD": "Zakon o lovstvu (60/09 i 50/13)"}
NUMS, ITEMS = r"\d+(?:\.?(?:, | и )\d+)*", r"\d+\)(?:(?:, | и )\d+\))*"
STS, TS = rf"(?:став\w*|ст\.) (?P<s>{NUMS})\.?", rf"(?:тачк\w*|т\.) (?P<t>{ITEMS})"
CITED = re.compile(rf"\b(?:члан\w*|чл\.) (?P<a>{NUMS})\.?(?: {STS})?(?: {TS})?(?! Закона)")
OWN = re.compile(rf"\b{STS}(?: {TS})? ов(?:ог|им|ом) члан")


def refs_of(text: str, article: str) -> list[str]:
    """The provisions of this Law the quote cites; no other act is cited by article in it."""
    out = []
    for m in [*CITED.finditer(text), *OWN.finditer(text)]:
        for a in re.findall(r"\d+", m.groupdict().get("a") or article):
            for s in re.findall(r"\d+", m["s"] or "") or [""]:
                for t in re.findall(r"\d+", m["t"] or "") or [""]:
                    out.append(f"čl. {a}" + (f" st. {s}" if s else "") + (f" tač. {t}" if t else ""))
    return list(dict.fromkeys(out))


def value(v: str) -> int | float | str:
    return int(v) if v.isdigit() else float(v) if re.fullmatch(r"\d+\.\d+", v) else v


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in (HERE / "rs_hunting_norms.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        cite, mod, who, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        base = f"{ACT}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        refs = refs_of(quote, article) + [r.strip() for r in MORE.get(more, more).split(";") if r.strip()]
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, v in
                                 (p.split("=", 1) for p in VALUES.get(values, values).split(";") if p.strip())},
                      "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
    (FOLDER / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or f"{len(norms)} norms; check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
