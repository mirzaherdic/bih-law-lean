#!/usr/bin/env python3
"""Writes norms.jsonl of the Una-Sana law and decree on the register of officials' property, in force (MH-2975).

  python3 scripts/corpus/usk_officials_property_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script. '@ law' and '@ decree' start an instrument.
One line per norm: cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs. `cite` is '4.1.a'
(čl. 4 st. 1 tač. a) or '4..a' (čl. 4 tač. a). Codes: WHO and SHORT below. Quotes as in misdemeanour_bylaws_norms.py. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import misdemeanour_bylaws_norms as writer  # noqa: E402
import usk_officials_property as ingest  # noqa: E402

ACTS = {"law": f"canton-unsko-sanski/{ingest.LAW_SLUG}", "decree": f"canton-unsko-sanski/{ingest.DECREE_SLUG}"}
PO = "holder of public office (nosilac javne funkcije)"
WHO = {
    "LAW": "this Law", "DEC": "this Decree", "PO": PO, "PM": PO + " or managing civil servant (rukovodeći državni službenik)",
    "P1": "person of čl. 1 (holder of public office, managing civil servant or other person the Law covers)",
    "OF": "Office for the Fight against Corruption (Ured)", "SE": "secretary of the Office (sekretar Ureda)",
    "AO": "authorised person of the Office (ovlašteno lice Ureda)", "OP": "data entry operator of the Office (operater za unos podataka)",
    "AS": "Assembly of Unsko-sanski kanton (Skupština)", "GOV": "Government of Unsko-sanski kanton (Vlada)",
    "BO": "body or institution where the office is held (organ ili institucija)", "CR": "close relative (bliski srodnik)",
    "DB": "public bodies and legal persons holding relevant data (organi vlasti i pravna lica)",
    "MO": "misdemeanour order (prekršajni nalog)", "REG": "Register of data on property (Registar)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "ZOP": "Zakon o prekršajima 63/14", "ZZLP": "Zakon o zaštiti ličnih podataka (BiH)",
         "KZF": "Krivični zakon Federacije Bosne i Hercegovine", "ZUP": "Zakon o upravnom postupku (FBiH)",
         "ZDS": "Zakon o državnoj službi u Unsko-sanskom kantonu 14/17", "ZPI": ingest.LAW}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def norm(line: str, act: str, entries: dict, seen: dict) -> dict:
    """The norm of one line; `seen` counts the norms already written on each provision."""
    key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
    extra = dict(x.split(": ", 1) for x in rest)
    if len(extra) != len(rest) or set(extra) - set("cvqr"):
        sys.exit(f"wrong fields: {line}")
    article, seen[key] = writer.cite(key), seen.get(key, 0) + 1
    entry = entries[re.split(r" (?:st|tač)\. ", article)[0]]
    return {
        "id": f"{act}#{writer.ident(key)}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article,
        "modality": writer.MODALITY[mod], "addressee": WHO.get(who, who), "action": expand(action), "conditions": listed(extra.get("c", "")),
        "values": {k: writer.value(v) for k, v in (x.split("=") for x in re.split(r", (?=[a-z_]+=)", extra.get("v", "")) if x)},
        "refs": listed(extra.get("r", "")), "quote": writer.quote(entry, article, extra.get("q", ""))}


def main() -> int:
    act, norms, seen, entries = "", {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, seen = ACTS[line[2:].strip()], {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries, norms[act] = {e["article"]: e for e in map(json.loads, rows)}, []
            continue
        if not line or line.startswith("#"):
            continue
        norms[act].append(norm(line, act, entries, seen))
    for name, lines in norms.items():
        (writer.CORPUS / name / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(name, len(lines), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
