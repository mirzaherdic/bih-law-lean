#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the five acts of assembly_defamation.py (MH-2332).

  python3 scripts/corpus/assembly_defamation_norms.py

The norms are written by hand, after reading each article, in assembly_defamation_norms.txt, in the format of
entity_free_zones_norms.py: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is
article.paragraph.item ('10.1.a'; '12..a' is čl. 12 tač. a, an article of one paragraph without a number). '*' before the cite: the action
names every item of the list, and a `covered` record says so. '!čl. 10' in the further refs takes out an article the quote cites
from another act. Items with no `tač.` form (đ, ž, Cyrillic letters, '(c)') stay on the paragraph, '(item đ)' in the action. The
script overwrites both files: run it again after a rebuild of the text.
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
ISSUE = "MH-2332"
WHO = {
    "LAW": "this Law", "C": "court (sud)", "TF": "tortfeasor (štetnik)", "INJ": "injured person (oštećeni)", "CL": "claimant (tužilac)",
    "J": "journalist or other person regularly or professionally engaged in journalism (novinar)",
    "O": "organizer of the gathering (organizator mirnog okupljanja)", "R": "steward (redar)",
    "PA": "participant of the gathering (učesnik mirnog okupljanja)", "OB": "observer (posmatrač)",
    "MD": "media representative (predstavnik medija)", "EO": "organizer of the event (organizator javne priredbe)",
    "OG": "organizer of another public gathering (organizator drugog javnog skupa)", "PB": "person banned from public appearance",
    "PU": "competent police unit (nadležni organ)", "P": "Police of the Brčko District (Policija Brčko distrikta)",
    "MIN": "Minister of the Interior of Republika Srpska (ministar unutrašnjih poslova)", "LP": "legal person (pravno lice)",
    "RP": "responsible person in the legal person (odgovorno lice u pravnom licu)",
    "RES": "resident of the Brčko District (stanovnik Distrikta)", "DEP": "Department for the Public Register (Odjeljenje za javni registar)",
}
OF_ACT = {
    "rs": {"L": "leader of the gathering (rukovodilac mirnog okupljanja)", "OFF": "authorized official of the competent police unit (ovlašćeno službeno lice)"},
    "brcko": {"L": "leader of the gathering (voditelj)", "OFF": "police officer (policijski službenik)"},
}


def build(name: str, lines: list[str]) -> None:
    folder, codes = CORPUS / name, WHO | OF_ACT[name.split("/")[0]]
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{name}: {len(fields)} fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1 or paragraphs[0].startswith("(1) ")):
            raise SystemExit(f"{name} {cite}: the article has {len(paragraphs)} paragraphs")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st or 1) - 1]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
            unit = re.split(r"\n(?:[đž]|\(c)\) ", unit)[0]   # an item with no `tač.` form follows
        quote = re.sub(r"^(\(\d+\)|\d+\.) ", "", cut(unit, spec, f"{name} {cite}"))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        extra = [r.strip() for r in more.split(";") if r.strip()]
        out = {r[1:] for r in extra if r.startswith("!")}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article and r not in out] + [r for r in extra if not r.startswith("!")]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(codes.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{name}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    name = ""
    for line in (HERE / "assembly_defamation_norms.txt").read_text(encoding="utf8").split("\n"):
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
