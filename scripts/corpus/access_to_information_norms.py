#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the acts of access_to_information.py (MH-2331).

  python3 scripts/corpus/access_to_information_norms.py

The norms are written by hand, after reading each article, in access_to_information_norms_<legal order>.txt, in the format of
entity_free_zones_norms.py (cite | modality | addressee | action | conditions | values | quote | further refs); a line
"- <provision> | <why>" records a unit that was read and has no norm. It overwrites both files: run it again after a rebuild
of the text.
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
ISSUE = "MH-2331"
ENTITY = {
    "LAW": "this Law", "PB": "public body (javni organ)", "CPB": "competent public body (nadležni javni organ)",
    "APP": "applicant (podnosilac zahtjeva)",
}
WHO = {
    "fbih": ENTITY | {"OMB": "Ombudsman of BiH (Ombudsmen za ljudska prava BiH)", "MJ": "minister (federalni ministar pravde)"},
    "rs": ENTITY | {"OMB": "Ombudsman of RS (Ombudsman Republike Srpske)", "MJ": "ministry (Ministarstvo pravde Republike Srpske)"},
    "brcko": {
        "LAW": "this Law", "INST": "institution of the District (institucija Distrikta)", "USER": "user (korisnik)",
        "APP": "applicant (podnosilac zahtjeva)", "OWNER": "owner of the information (vlasnik informacije)",
        "OFF": "information officer (službenik za informisanje)", "HEAD": "head of the institution (rukovodilac institucije Distrikta)",
        "SEC": "second-instance authority (drugostepeni organ)", "SUP": "supervisory authority (nadzorni organ)",
        "GOV": "government (Vlada Brčko distrikta BiH)", "MAYOR": "mayor (gradonačelnik Brčko distrikta BiH)",
        "PORTAL": "Central portal of public information (Centralni portal javnih informacija)",
    },
    "state": {
        "LAW": "this Law", "AUTH": "competent authorities (nadležni organi vlasti)", "ED": "educational institution (obrazovna institucija)",
        "BODIES": "state bodies at all levels, bodies of local self-government, political parties, legal persons with public powers or owned, controlled or supervised by public authorities",
        "DUTY": "authorities at state, entity, cantonal and local level; legal persons with public powers; legal persons in majority state ownership",
        "MHRR": "ministry (Ministarstvo za ljudska prava i izbjeglice BiH)", "CM": "Council of Ministers (Vijeće ministara BiH)",
        "AG": "Agency for equality of the sexes (Agencija za ravnopravnost spolova BiH)",
        "GC": "Gender Centre of FBiH; Gender Centre of RS", "LP": "legal person (pravna osoba)",
    },
}


def value(text: str) -> int | str:
    return int(text) if text.isdigit() else text


def build(name: str, lines: list[str]) -> None:
    folder, codes = CORPUS / name, WHO[name.split("/")[0]]
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        cells = [cell.strip() for cell in line.split("|")]
        if line.startswith("- "):
            records.append({"provision": cells[0][2:], "status": "no_norm", "note": f"Read: {cells[1]}", "issue": ISSUE})
            continue
        if not 4 <= len(cells) <= 8:
            raise SystemExit(f"{name}: {len(cells)} cells: {line}")
        cite, mod, addressee, action, conditions, values, spec, more = (cells + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        numbered = any(re.match(r"\(?1[.)] ", p) for p in paragraphs)
        if bool(st) != numbered:
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs, numbered: {numbered}")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        unit = check_norms.paragraph(paragraphs, st) if st else "\n".join(paragraphs)
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^(\(\d+\)|\d\.) ", "", cut(unit, spec, cite))
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article and r.split(" st.")[0] in acts]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        refs = [r for r in dict.fromkeys(refs) if not any(o.startswith(r + " ") for o in refs)]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(codes.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k: value(v) for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())},
                      "refs": refs, "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{name}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    problems = []
    for order in WHO:
        name, lines = "", []
        for line in (HERE / f"access_to_information_norms_{order}.txt").read_text(encoding="utf8").split("\n"):
            if line.startswith("@ "):
                name = line[2:]
            elif line and not line.startswith("#"):
                lines.append(line)
        build(name, lines)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
