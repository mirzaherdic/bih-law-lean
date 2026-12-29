#!/usr/bin/env python3
"""Writes norms.jsonl of the Zenica-Doboj and Posavina laws on officials' property and of the Posavina decree on the register (MH-2979).

  python3 scripts/corpus/zdk_zp_officials_property_norms.py

The norms are written by hand, after reading each article and the form, in the .txt file next to this script. '@ zdk', '@ zplaw' and
'@ zpdecree' start an act. One line per norm: cite | modality | addressee | action, then in any order c: conditions | v: values |
q: quote | r: refs. `cite` is '4.1.a' (čl. 4 st. 1 tač. a), '4..a' (čl. 4 tač. a), 'P' (Prilog), 'Pt3.1' (its row) or 'Pn12@2' (its
note). Quotes as in misdemeanour_bylaws_norms.py. The Posavina acts apply only from 1. 1. 2027: every norm of theirs gets that
condition, except those of the final article, which say it. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ACTS = {
    "zdk": "canton-zenicko-dobojski/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosilaca-javnih-funkcija",
    "zplaw": "canton-posavski/zakon-o-prijavi-i-postupku-provjere-podataka-o-imovini-nositelja-javnih-funkcija-u-zupaniji-posavskoj",
    "zpdecree": "canton-posavski/uredba-o-uspostavljanju-i-vodjenju-registra-osobnih-podataka-o-imovini-nositelja-javnih-funkcija-u-zupaniji-posavskoj",
}
FINAL = {"zplaw": "27", "zpdecree": "25"}
WHO = {
    "LAW": "this Law", "DEC": "this Decree", "PO": "holder of public office (nosilac javne funkcije)",
    "OF": "Office for the Fight against Corruption (Ured)", "HO": "head of the Office (ravnatelj Ureda)",
    "AO": "authorised person of the Office (ovlaštena osoba Ureda)", "OP": "data entry operator of the Office (operater za unos podataka)",
    "AI": "authorised person of the institution (ovlaštena osoba za dostavu podataka)",
    "BO": "body or institution where the office is held (organ ili institucija)",
    "DB": "public bodies and legal persons holding relevant data (organi vlasti i pravna lica)",
    "REG": "Register of data on property (Registar)",
}
GOVERNMENT = {"zdk": "Government of Zeničko-dobojski kanton (Vlada)", "zplaw": "Government of Županija Posavska (Vlada)"}
SHORT = {"PASSIVE": "the text names no actor (passive)", "ZOP": "Zakon o prekršajima (FBiH)", "ZZLP": "Zakon o zaštiti ličnih podataka (BiH)",
         "KZF": "Krivični zakon Federacije Bosne i Hercegovine", "ZUP": "Zakon o upravnom postupku (FBiH)",
         "ZPI": "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj"}


def listed(text: str) -> list[str]:
    parts = (x.strip() for x in text.split(";"))
    return [re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], x) for x in parts if x]


def cite(key: str) -> tuple[str, str]:
    """The provision as cited and the id's last part."""
    if key[0] != "P":
        return writer.cite(key), writer.ident(key)
    name = "Prilog" + (" tač. " if key[1:2] == "t" else " napomena " if key[1:2] == "n" else "") + key[2:]
    return name, check_norms.annex_id(check_norms.ANNEX.fullmatch(name))


def quote(entry: dict, article: str, choice: str) -> str:
    if article.startswith("Prilog "):
        return check_norms.annex_provision(entry["paragraphs"], check_norms.ANNEX.fullmatch(article))[0]
    return writer.quote(entry, article, choice)


def main() -> int:
    code, norms, seen, entries = "", {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            code, seen = line[2:].strip(), {}
            rows = (writer.CORPUS / ACTS[code] / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e for e in map(json.loads, rows)}
            norms[code] = []
            continue
        if not line or line.startswith("#"):
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        article, ident = cite(key)
        seen[key] = count = seen.get(key, 0) + 1
        conditions = listed(extra.get("c", ""))
        if code in FINAL and key != FINAL[code]:
            conditions.append(f"applies from 1. 1. 2027 (čl. {FINAL[code]})")
        norms[code].append({
            "id": f"{ACTS[code]}#{ident}" + (f".{count}" if count > 1 else ""), "article": article, "modality": writer.MODALITY[mod],
            "addressee": GOVERNMENT[code] if who == "GOV" else WHO.get(who, who), "action": action, "conditions": conditions,
            "values": {k: writer.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")),
            "quote": quote(entries[re.split(r" (?:st\.|tač\.|napomena) ", article)[0]], article, extra.get("q", ""))})
    for name, lines in norms.items():
        (writer.CORPUS / ACTS[name] / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(ACTS[name], len(lines), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
