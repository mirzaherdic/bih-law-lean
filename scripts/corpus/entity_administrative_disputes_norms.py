#!/usr/bin/env python3
"""Writes norms.jsonl of the RS (109/05, 63/11) and Brčko (4/00, 1/01) laws on administrative disputes (MH-2316).

  python3 scripts/corpus/entity_administrative_disputes_norms.py

The norms are written by hand, after reading each article, in entity_administrative_disputes_norms.txt, in the format of
entity_free_zones_norms.py. `cite` is article.paragraph.item ('9.1.3'; '10..1' is čl. 10 tač. 1, an article of one paragraph). The
RS law numbers no paragraph, so its paragraphs are counted by position; an article of several paragraphs always names one. Lists
printed "1." have no item form (corpus/README.md): their norms stay on the paragraph, one per item, in order. The script overwrites
the files: run it again after a rebuild of the text.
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

CORPUS = HERE.parents[1] / "corpus"
WHO = {
    "LAW": "this Law", "C": "court (sud)", "S": "single judge (sudija pojedinac)", "V": "panel of the court (vijeće)",
    "T": "claimant (tužilac)", "D": "defendant authority (tužena strana)", "A": "competent authority (nadležni organ)",
    "X": "authority competent for enforcement", "P": "party", "I": "interested person (zainteresovano lice)",
    "O": "district court (okružni sud)", "VS": "Supreme Court of Republika Srpska (Vrhovni sud Republike Srpske)",
    "L": "company, institution or other legal person exercising public powers",
    "B": "Basic Court of the Brčko District (Osnovni sud)", "AC": "Appellate Court of the Brčko District (Apelacioni sud)",
    "OMB": "Ombudsman of BiH (Ombudsmen BiH)", "GM": "mayor (gradonačelnik)",
    "IP": "institution with public powers (institucija koja ima javna ovlaštenja)",
}


def build(name: str, lines: list[str]) -> None:
    folder = CORPUS / name
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in lines:
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{name}: {len(fields)} fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{name} {cite}: the article has {len(paragraphs)} paragraphs")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st or 1) - 1]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, f"{name} {cite}"))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    print(f"{name}: {len(norms)} norms")


def main() -> int:
    acts: dict[str, list[str]] = {}
    name = ""
    for line in (HERE / "entity_administrative_disputes_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            name = line[2:]
            acts[name] = []
        elif line and not line.startswith("#"):
            acts[name].append(line)
    problems = []
    for name, lines in acts.items():
        build(name, lines)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
