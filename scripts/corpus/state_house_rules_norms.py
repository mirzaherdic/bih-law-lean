#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state house rules for prison and detention, 15/20 with 65/20, 19/21 and 50/25 (MH-2956).

  python3 scripts/corpus/state_house_rules_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
state_criminal_sanctions_norms.py: cite | modality | addressee | action | conditions | values | quote | further refs. A cite without a
paragraph in an article with numbered ones ('30', '74', '85') is its first paragraph, which the act prints without a number; '46.9' is
the paragraph printed '(9)'. The script adds from the quote, so that they are the same everywhere: the conditions 'in accordance with
the Law (Zakon)', 'in accordance with the law' and 'as a rule', and the articles of the Law the quote cites (never read as articles of
this act). It overwrites both files: run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from entity_free_zones_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

NAME = "state/pravilnik-o-kucnom-redu-zavoda-za-izvrsenje-krivicnih-sankcija-pritvora-i-drugih-mjera"
FOLDER = HERE.parents[1] / "corpus" / NAME
LAW = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
WHO = {
    "RB": "this Rulebook", "Z": "prison administration (zavod / uprava zavoda)", "U": "prison director (upravnik zavoda)",
    "O": "authorised prison officer (ovlašteni zavodski službenik)", "S": "prison staff (službenici zavoda)",
    "L": "prison doctor (ljekar zavoda)", "HW": "health worker (zdravstveni radnik)", "MT": "medical technician (medicinski tehničar)",
    "HSV": "health service of the prison (zdravstvena služba)", "HH": "head of the health service (načelnik zdravstvene službe)",
    "HS": "head of the security service (načelnik službe za osiguranje)",
    "SC": "shift commander (zapovjednik / komandir / komandant smjene)", "SH": "shift leader (vođa smjene)",
    "HP": "head of the pavilion (vođa paviljona)", "FT": "sanitary and food technician; prison doctor (ljekar zavoda)",
    "DP": "detainee (pritvorenik); convicted person (zatvorenik)", "D": "detainee (pritvorenik)", "P": "convicted person (zatvorenik)",
    "MP": "Ministry of Justice of BiH (Ministarstvo pravde BiH)", "M": "Minister of Justice of BiH (ministar pravde BiH)",
    "C": "court (Sud BiH)", "JPP": "preliminary proceedings judge (sudija za prethodni postupak)",
    "BP": "body conducting the proceedings (organ koji vodi postupak)", "PB": "police body (policijski organ)",
    "DC": "disciplinary commission (Komisija koju imenuje upravnik zavoda)", "I": "prison inspector (inspektor)",
}
SHORT = {"BREACH": "a disciplinary breach (čl. 79b st. 2)",
         "PERMIT": "extended rights and privileges of going out and absence from the prison are used"}
OF_LAW = r"(?:stava \((\d+)\) )?član\w* (\d+)\. Zakona"


def law_refs(quote: str) -> list[str]:
    out = [f"{LAW} čl. {n}" + (f" st. {st}" if st else "") for st, n in re.findall(OF_LAW, quote)]
    return out or ([LAW] if re.search(r"\bsa Zakonom\b(?! koji)", quote) else [])


def standing(quote: str) -> list[str]:
    """The conditions the quote states in fixed words."""
    out = []
    if re.search(r"\bsa Zakonom\b(?! koji)", quote):
        out.append("in accordance with the Law (Zakon)")
    if re.search(r"\bsa zakonom\b", quote):
        out.append("in accordance with the law")
    if re.search(r"\b[pu]o? pravilu\b", quote, re.I):
        out.append("as a rule (po pravilu)")
    return out


def build() -> None:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in (HERE / "state_house_rules_norms.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if not 4 <= len(fields) <= 8:
            raise SystemExit(f"{len(fields)} fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        own = f"čl. {n}"
        found = [p for p in acts[own] if (p.startswith(f"({st}) ") if st else not re.match(r"\(\d+\) ", p))]
        if len(found) != 1:
            raise SystemExit(f"{cite}: {len(found)} paragraphs")
        article = own + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{NAME}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        unit = found[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = refs_of(re.sub(OF_LAW, "", quote), own) + [re.sub(r"^LAW\b", LAW, r.strip()) for r in more.split(";") if r.strip()]
        refs = [r for r in refs if r != article and not (r == f"{own} st. 1" and own in refs) and not any(x.startswith(f"{r} st. ") for x in refs)] + law_refs(quote)
        given = [SHORT.get(c.strip(), c.strip()) for c in conditions.split(";") if c.strip()]
        norms.append({"id": nid, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": given + standing(quote), "values": vals, "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [nid],
                            "note": "Read: the norm's action lists every item.", "issue": "MH-2956"})
    for name, rows in (("norms", norms), ("coverage", records)):
        (FOLDER / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{NAME}: {len(norms)} norms, {len(records)} records")


if __name__ == "__main__":
    build()
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    sys.exit(1 if problems else 0)
