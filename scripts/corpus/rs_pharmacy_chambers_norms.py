#!/usr/bin/env python3
"""Writes norms.jsonl of the RS laws on pharmacy (119/08 to 90/23) and on health chambers (35/03) (MH-3362).

  python3 scripts/corpus/rs_pharmacy_chambers_norms.py

The norms are written by hand, after reading each article, in rs_pharmacy_chambers_norms.txt, one line per norm, under '== <act>':
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article or article.paragraph; '@а' names a
lettered list item and '@3' the third dash item: the quote is then the item, and the action opens with "(item а)"; '@+а' puts the
paragraph's opening words before it. A quote left out is the whole provision; 'a...b' runs from the words a to the words b of it. The
provisions the quote cites become refs; further refs that open with '=' replace them. AMENDED marks a provision an amending law wrote: its
condition and `applies_from`. Running it again overwrites the files: do so after a rebuild of the texts.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_hunting_norms import refs_of, value  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

WHO = {
    "LAW": "this Law", "ANY": "any person", "M": "Minister of Health and Social Welfare of RS (ministar zdravlja i socijalne zaštite)",
    "MIN": "Ministry of Health and Social Welfare of RS (Ministarstvo)", "PH": "health care institution (apoteka)",
    "HI": "health care institution (zdravstvena ustanova)", "HOSP": "health care institution providing hospital treatment",
    "DZ": "health care institution (dom zdravlja)", "MF": "health worker (pharmacist; magistar farmacije)",
    "FT": "health worker (pharmacy technician; farmaceutski tehničar)", "AR": "health worker (pharmacy worker; apotekarski radnik)",
    "FK": "chamber (Farmaceutska komora)", "LSG": "local self-government unit (jedinica lokalne samouprave)", "FO": "founder (osnivač) of the pharmacy",
    "SH": "specialised shop (specijalizovana prodavnica)", "GL": "galenic laboratory (galenska laboratorija)",
    "INS": "pharmaceutical inspector (farmaceutski inspektor)", "HEAD": "head of the pharmacy or its organisational unit (rukovodilac)",
    "LP": "legal person (pravno lice)", "RP": "responsible person in the legal person (odgovorno lice)",
    "K": "chamber (each of the three health chambers; Komore)", "KP": "chamber (president; predsjednik Komore)",
    "KA": "chamber (assembly; skupština Komore)", "KE": "chamber (executive board; izvršni odbor)",
    "KS": "chamber (supervisory board; nadzorni odbor)", "KC": "chamber (court of honour; sud časti)", "KM": "chamber member (član Komore)",
    "DOC": "health worker (doctor of medicine, doctor of dentistry, graduate pharmacist)",
}
AMENDED = {"A1": ("1/12", "2012-01-13"), "A2": ("33/14", "2014-05-08"), "A3": ("90/23", "2023-10-17")}
VALUES = {"F49": "fine_min_km=5000; fine_max_km=20000", "F50": "fine_min_km=2000; fine_max_km=5000",
          "D6": "deadline_months=6; deadline_from=entry into force of this Law",
          "F51": "fine_min_km=1000; fine_max_km=3000", "F52": "fine_min_km=3000; fine_max_km=10000"}


def item_text(unit: str, item: str) -> tuple[str, str]:
    """The opening words of the paragraph, and the text of its list item without the label."""
    lead, *lines = unit.split("\n")
    labels = [(re.match(r"(\w+\)|-) ", x) or [""])[0].strip() for x in lines]
    at = int(item) - 1 if labels[0] == "-" else labels.index(item + ")")
    return lead, lines[at][len(labels[at]):].strip()


def build(act: str, lines: list[str]) -> list[str]:
    folder = HERE.parents[1] / "corpus" / act
    texts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in lines:
        cite, mod, who, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        place, _, item = cite.partition("@")
        n, _, st = place.partition(".")
        article, paragraphs = f"čl. {n}", texts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "")
        unit = re.sub(r"^\(\d+\) ", "", check_norms.paragraph(paragraphs, st) if st else paragraphs[0])
        tac = ""  # a point printed "1)" has a tač. form, Cyrillic letters and dashes have none
        if item:
            lead, text = item_text(unit, item.lstrip("+"))
            quote = (lead + " … " if item.startswith("+") else "") + cut(text, spec, cite)
            if re.search(rf"\n{item.lstrip('+')}\)", unit) and item.lstrip("+").isdigit():
                tac = item.lstrip("+")
            else:
                action = f"(item {item.lstrip('+')}) {action}"
        else:
            quote = cut(unit, spec, cite)
        key += f" tač. {tac}" if tac else ""
        conds = [c.strip() for c in conditions.split(";") if c.strip()]
        vals = {k.strip(): value(v.strip()) for k, v in (p.split("=", 1) for p in VALUES.get(values, values).split(";") if p.strip())}
        if conds and conds[0] in AMENDED:
            by, day = AMENDED[conds[0]]
            conds = conds[1:] + [f"as written by the amending law {by} (in force {day})"]
            vals["applies_from"] = day
        refs = [] if more.startswith("=") else refs_of(quote, n)
        if not n.isdigit():  # refs_of reads "ovog člana" of čl. 47a as čl. 47
            refs = [re.sub(rf"^čl\. {re.match(r'[0-9]+', n)[0]}(?= st\.)", article, r) for r in refs]
        refs += [r.strip() for r in more.lstrip("=").split(";") if r.strip()]
        base = f"{act}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
                      "conditions": conds, "values": vals, "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or f"{act}: {len(norms)} norms; check_norms: no problem")
    return problems


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "rs_pharmacy_chambers_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("== "):
            acts[line[3:].strip()] = lines = []
        elif line and not line.startswith("#"):
            lines.append(line)
    return 1 if [p for act, lines in acts.items() for p in build(act, lines)] else 0


if __name__ == "__main__":
    sys.exit(main())
