#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Županija Zapadnohercegovačka pedagogical standard of secondary schools
(Narodne novine ŽZH 1/09, zzh_school_standards.py; MH-3501).

  python3 scripts/corpus/zzh_secondary_standard_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
bpk_primary_standards_norms.py (cite | modality | addressee | action | c: | v: | q: | r:; a modality with '*' also writes a
`covered` record; '<cite> | - | note' a `no_norm` record). Of its own: 'q: ALL' is the whole provision; the key 'A' is the annex,
'Prilog', cited as a whole. Added to the conditions by `dates`: the later days of entry into force (čl. 66), the coefficient the
annex gives the provision and, for space and equipment, what čl. 61 says of existing buildings; to every norm, the basis on which
the Standard still applies. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_primary_standards_norms as bpk  # noqa: E402

writer = bpk.writer
ISSUE = "MH-3501"
ANNEX = "Prilog"
ACT = "canton-zapadnohercegovacki/pedagoski-standard-srednjoskolskog-sustava-odgoja-i-obrazovanja"
COMMON = "applies under čl. 112 st. 3 of the secondary school law 20/17 until a new standard is made, unless contrary to that law"
WHO = {
    "ST": "this Standard (Pedagoški standard srednjoškolskog sustava)", "S": "school (secondary; srednja škola)",
    "SG": "school (gymnasium; gimnazija)", "SV": "school (vocational; strukovna škola)", "SA": "school (art; umjetnička škola)",
    "SM": "school (music; glazbena škola)", "SB": "school (classical ballet; škola za klasični balet)",
    "SD": "school (contemporary dance; škola suvremenog plesa)", "D": "pupils' residence (učenički dom)",
    "DB": "pupils' residence (board; domski odbor)", "DC": "pupils' residence (three-member commission on meals; domsko Povjerenstvo)",
    "GOV": "government (Vlada Županije Zapadnohercegovačke)",
    "MIN": "ministry (Ministarstvo prosvjete, znanosti, kulture i športa Županije Zapadnohercegovačke)",
    "MR": "minister (competent for education; ministar nadležan za obrazovanje)", "MH": "minister of health (ministar za poslove zdravstva)",
    "T": "teacher (nastavnik)", "P": "pupil", "RES": "researcher (istraživač)", "HI": "health institution (zdravstvena ustanova)",
    "ED": "educator (pupils' residence; nastavnik-odgajatelj)", "DOC": "school physician (nadležni školski liječnik)",
    "WF": "workshop or company giving practical training (radionica, poduzeće)",
    "FUND": "canton, founder, local communities (their budgets) and donors",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RULE": "as a rule (u pravilu)", "TREBA": "'treba'",
    "K0": "annex: Ki = 0, from the adoption of the Standard", "K1": "annex: Ki = 1, to be reached by the end of 2010",
    "K3": "annex: Ki = 3, to be reached by the end of 2015", "K4": "annex: Ki = 4, to be reached by the end of 2017",
}
FROM_2017 = "in force from 1. 1. 2017 (čl. 66)"
KI = {"4.3": "K0", "4.4": "K0", "5": "K0", "8.2": "K0", "11": "K0", "15": "K0", "17": "K0", "42": "K1", "43": "K0", "44": "K0",
      "45": "K0", "48": "K0", "49": "K0", "51": "K0", "13.1": "K3"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def dates(key: str) -> list[str]:
    """What čl. 66, the annex and čl. 61 say of the provision; the coefficients of čl. 4 st. 1 are in the .txt (two rows)."""
    if key == "A":
        return []
    art, st = (key.split(".") + [""])[:2]
    n, out = int(art), []
    space = 18 <= n <= 41 or 54 <= n <= 58
    if space or key == "4.1":
        out.append(FROM_2017)
    if n == 45:
        out.append("in force from 1. 1. 2010 (čl. 66)")
    if key == "13.1":
        out.append("in force from 1. 1. 2015 (čl. 66)")
    if space:
        out.append(f"annex: Ki = 0 for new {'schools' if n <= 41 else 'residences'}, Ki = 4 (by the end of 2017) for extending and rebuilding existing ones")
        if n != 40:
            out.append("for institutions built and equipped from the entry into force (čl. 61 st. 1), existing ones are aligned as the Government decides (st. 2)")
    ki = KI.get(f"{art}.{st}", KI.get(art))
    return out + ([SHORT[ki]] if ki else [])


def quote(entry: dict, article: str, choice: str) -> str:
    if article == ANNEX:
        lines = "\n".join(entry["paragraphs"]).split("\n")
        return " … ".join(bpk.row(lines, c, article) for c in choice.split(" … "))
    return writer.quote(entry, article, "") if choice == "ALL" else bpk.quote(entry, article, choice)


def main() -> int:
    folder = writer.CORPUS / ACT
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen = [], [], {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        article = ANNEX if key == "A" else writer.cite(key)
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": rest[0], "issue": ISSUE})
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr") or who not in WHO:
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{ACT}#{'prilog' if key == 'A' else writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO[who], "action": expand(action),
            "conditions": listed(extra.get("c", "")) + dates(key) + [COMMON],
            "values": {k: bpk.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")),
            "quote": quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, extra.get("q", "^" if mod.endswith("*") else ""))})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
