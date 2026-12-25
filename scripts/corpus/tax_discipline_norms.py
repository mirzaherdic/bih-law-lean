#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Indirect Taxation Authority's rulebook on disciplinary and material
liability, Službeni glasnik BiH 6/20 (tax_bylaws.py; MH-1848).

  python3 scripts/corpus/tax_discipline_norms.py

The norms are written by hand, after reading each article, in tax_discipline_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. In `cite` a number after the article is
its paragraph and a letter its item: '36.2.a' is čl. 36 st. 2 tač. a, '19.l' čl. 19 tač. l. A quote left out is the whole
provision, '^' its first line (a list's lead-in), 'a...b' runs from the words a to the words b, 'a' alone to the end of its
line. The script expands the addressee codes, adds the articles the quote cites, and writes a `covered` record for a norm
marked '*', whose action names every item. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from fbih_fire_protection_norms import MODALITY, cut, refs_of  # noqa: E402

SLUG = "pravilnik-o-disciplinskoj-i-materijalnoj-odgovornosti-zaposlenih-u-upravi-za-indirektno-oporezivanje"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
ISSUE = "MH-1848"
WHO = {
    "RB": "this Rulebook",
    "E": "worker (zaposleni)", "ANYS": "worker (zaposleni) who files a disciplinary report",
    "D": "director (direktor UIO)",
    "H": "head of the worker (rukovodilac)", "S": "direct superior (neposredni rukovodilac)",
    "HS": "head of a section in a regional centre (šef odsjeka u regionalnom centru)",
    "HB": "head of a basic organisational unit (rukovodilac osnovne organizacione jedinice)",
    "COND": "person competent to conduct the procedure for a light breach (lice nadležno za provođenje postupka)",
    "BODY": "tax authority (Uprava za indirektno oporezivanje)",
    "C": "first-instance disciplinary commission (prvostepena disciplinska komisija)",
    "C2": "second-instance disciplinary commission (Drugostepena disciplinska komisija)",
    "P": "president of the disciplinary commission (predsjednik komisije)",
    "M": "president or member of the disciplinary commission (predsjednik ili član komisije)",
    "INIT": "initiator of the procedure (pokretač postupka)", "W": "witness and other persons heard (svjedoci i druga lica)",
    "HR": "human resources section (Odsjek za upravljanje ljudskim potencijalima)",
    "BS": "business services sector or section (Sektor za poslovne usluge, odsjek za poslovne usluge)",
    "DC": "damages commission (Komisija za štete)", "DC2": "second-instance damages commission (Drugostepena komisija za štete)",
}


def main() -> int:
    acts = {}
    for line in open(FOLDER / "articles.jsonl", encoding="utf8"):
        a = json.loads(line)
        acts[a["article"]] = a["paragraphs"]
    norms, records, seen = [], [], {}
    for line in open(HERE / "tax_discipline_norms.txt", encoding="utf8"):
        if not line.strip() or line.startswith("#"):
            continue
        f = [x.strip() for x in line.rstrip("\n").split("|")] + [""] * 8
        cite, mod, addressee, action, conds, values, spec, more = f[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        number, *rest = cite.split(".")
        st = next((r for r in rest if r.isdigit()), None)
        tac = next((r for r in rest if not r.isdigit()), None)
        article = f"čl. {number}"
        paragraphs = acts[article]
        if not st and len(paragraphs) > 1:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"state/{SLUG}#cl-{number}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st) - 1 if st else 0]
        if tac:
            m = check_norms.list_item_match(unit, tac)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^[a-z]\) ", "", unit[m.start():].lstrip("\n").split("\n")[0]).rstrip(";,. ")
        quote = unit.split("\n")[0] if spec == "^" else cut(unit, spec, cite)
        quote = re.sub(r"^\(\d\) ", "", quote)
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        refs = [r for r in refs_of(quote, article) if r != key] if "Zakon" not in quote else []
        refs += [r for r in (x.strip() for x in more.split(";")) if r and r not in refs]
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(a.strip(), a.strip()) for a in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val, "refs": refs,
                      "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [norms[-1]["id"]],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
