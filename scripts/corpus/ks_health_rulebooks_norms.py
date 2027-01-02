#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six health insurance bylaws of Kanton Sarajevo (MH-3392).

  python3 scripts/corpus/ks_health_rulebooks_norms.py

The norms are written by hand, after reading each article, in ks_health_rulebooks_norms.txt: '@ <slug>' starts an act, '! <condition>'
after it gives a condition every norm of the act carries; then one line per norm: cite | modality | addressee | action | conditions |
values | quote | refs. Lists are separated by ';'. Cite: '25.1.ta' is čl. 25 st. 1 tač. a, '25.ta' an item of an article without
numbered paragraphs, 'P1.4/3' the third time limit (a line and its dash items) of point 1.4 of Prilog 1, 'P4' its point 4. Modality: o
obligation, x prohibition, p permission, d definition, c competence. Addressee codes: WHO. Quote: empty for the whole provision, 'a...b'
from a to b, 'a' from a to the end of its line. Refs: '3.1' is čl. 3 st. 1, anything else is written as it stands. '*' before a cite
writes a `covered` record (the norm names every item). Run it again after a rebuild of the texts: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

CANTON = HERE.parents[1] / "corpus" / "canton-sarajevo"
ISSUE = "MH-3392"
ZAVOD = "cantonal health insurance institute (Zavod zdravstvenog osiguranja Kantona Sarajevo"
WHO = {
    "RB": "this Rulebook (Pravilnik)", "DEC": "this Decision (Odluka)", "Z": f"{ZAVOD})", "ZD": f"{ZAVOD}; director, direktor)",
    "ZM": f"{ZAVOD}; Medical Affairs Department, Odjel za medicinske poslove)", "ZC": f"{ZAVOD}; Commission, Komisija)",
    "ZI": f"{ZAVOD}; controllers, kontrolori)", "ZA": f"{ZAVOD}; second-instance commission, komisija za rješavanje u drugom stepenu)",
    "INS": "insured person (osiguranik / osigurana osoba)", "EMP": "employer (poslodavac / obveznik uplate doprinosa)",
    "SELF": "insured person (self-employed; samostalni obveznik)", "BT": "bankruptcy administrator (stečajni upravnik)",
    "DOC": "authorised doctor (ovlašteni ljekar / ovlašteni doktor)", "CON": "council of specialist doctors (konzilij / konzilijum doktora)",
    "HI": "health care institution (zdravstvena ustanova)", "HC": "contracted health care institution (ugovorna zdravstvena ustanova)",
    "HH": "head of health care institution (direktor)", "CH": "head of the competent clinic or department (šef nadležne klinike odnosno odjeljenja)",
    "MIN": "cantonal ministry of health (Ministarstvo zdravstva Kantona Sarajevo)", "MR": "cantonal minister of health (ministar)",
    "COM": "cantonal ministry of health (Commission for control; Komisija)", "SUP": "supplier of medical devices (ugovorni isporučilac)",
    "INSP": "health inspector (Inspektorat zdravstvene, sanitarne, farmaceutske i inspekcije za hranu)",
    "RVI": "disabled war veteran (RVI / RVI paraplegičar)",
    "PH": "pharmacies, hospital pharmacies, private pharmacies, specialised shops and specialised shops with approved production (ugovorni isporučioci)",
}


def annex(paragraphs: list[str], point: str, block: str | None, cite: str) -> tuple[str, str]:
    """The text of a point of Prilog 1, or of its n-th time limit: a line followed by dash items."""
    found = [p for p in paragraphs if re.match(rf"{re.escape(point)}\.?\s", p)]
    if len(found) != 1:
        raise SystemExit(f"{cite}: no such point")
    if not block:
        return found[0], ""
    blocks: list[list[str]] = []
    for line in found[0].split("\n"):
        if not line.startswith("- "):
            blocks.append([line])
        else:
            blocks[-1].append(line)
    blocks = [b for b in blocks if len(b) > 1]
    return "\n".join(blocks[int(block) - 1]), str(len(blocks))


def reference(ref: str, acts: dict, cite: str) -> str:
    m = re.fullmatch(r"(\d+)(?:\.(\d+))?(?:\.t([a-z]))?", ref)
    if not m:
        return ref
    article = f"čl. {m[1]}"
    text = check_norms.paragraph(acts.get(article, []), m[2]) if m[2] else "\n".join(acts.get(article, []))
    if not text or m[3] and not check_norms.list_item(text, m[3]):
        raise SystemExit(f"{cite}: the reference {ref} does not exist")
    return article + (f" st. {m[2]}" if m[2] else "") + (f" tač. {m[3]}" if m[3] else "")


def build(slug: str, lines: list[str]) -> None:
    folder = CANTON / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    always = [line[2:] for line in lines if line.startswith("! ")]
    blocks_cited: dict[str, set] = {}
    for line in (x for x in lines if not x.startswith("! ")):
        f = [x.strip() for x in line.split("|")]
        if len(f) > 8:
            raise SystemExit(f"{f[0]}: more than 8 fields")
        f += [""] * (8 - len(f))
        cite = f[0].lstrip("*")
        if m := re.fullmatch(r"P([\d.]+)(?:/(\d+))?", cite):
            unit, count = annex(acts["Prilog 1"], m[1], m[2], cite)
            if count:
                blocks_cited.setdefault(f"{m[1]} of {count}", set()).add(m[2])
            key = "Prilog 1" + (f" tač. {m[1]}" if "." in m[1] else "")
            base = "prilog-1" + (f"-t{m[1].replace('.', '-')}" if "." in m[1] else "")
        elif m := re.fullmatch(r"(\d+)(?:\.(\d+))?(?:\.t([a-z]))?", cite):
            art, st, tac = m.groups()
            paragraphs = acts[f"čl. {art}"]
            if (len(paragraphs) > 1 or paragraphs[0].startswith("(1)")) != bool(st):
                raise SystemExit(f"{cite}: wrong paragraph")
            unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
            if unit and tac:
                unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such provision")
            key = f"čl. {art}" + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
            base = f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        else:
            raise SystemExit(f"{cite}: not a cite")
        seen[base] = seen.get(base, 0) + 1
        nid = f"canton-sarajevo/{slug}#{base}" + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = writer.cut(unit.strip(), f[6], cite)
        quote = check_norms.norm_ws(re.sub(r"^(?:\(\d+\)|\d+\)|[a-z]\)) ", "", quote.strip())).rstrip(",;")
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k.strip()] = int(v) if re.fullmatch(r"\d+", v) else v.strip()
        conditions = [re.sub("^PASS", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        refs = [reference(r.strip(), acts, cite) for r in f[7].split(";") if r.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": conditions + always, "values": values, "refs": refs, "quote": quote})
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for point, done in blocks_cited.items():
        if len(done) != int(point.split(" of ")[1]):
            raise SystemExit(f"Prilog 1 point {point}: norms only for {sorted(done)}")
    for name, out in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if out:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "ks_health_rulebooks_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(CANTON / slug, CANTON / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
