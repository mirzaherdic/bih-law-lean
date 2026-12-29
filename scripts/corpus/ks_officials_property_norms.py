#!/usr/bin/env python3
"""Writes norms.jsonl of the Kanton Sarajevo law and decree on the register of officials' property, two versions of each (MH-2974).

  python3 scripts/corpus/ks_officials_property_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script. '@ law' and '@ decree' start an
instrument. One line per norm: [N:|O:]cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs.
A line without a mark is written for both versions (its quote is taken from, and must be in, each text); 'N:' only for the text as amended,
'O:' only for the text as first published. `cite` is '4.1.a' (čl. 4 st. 1 tač. a), '4..a' (čl. 4 tač. a), 'P' (Prilog), 'Pt3.1' (its row) or
'Pn12@2' (its note). Quotes as in misdemeanour_bylaws_norms.py. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

LAW = "canton-sarajevo/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-kantonu-sarajevo"
DECREE = ("canton-sarajevo/uredba-o-uspostavljanju-i-vodjenju-registra-licnih-podataka-o-imovini-i-postupku-provjere-imovine-"
          "nosioca-javnih-funkcija-u-kantonu-sarajevo")
VERSIONS = {"law": {"N": LAW, "O": LAW + "-18-19"}, "decree": {"N": DECREE, "O": DECREE + "-25-19"}}
OFFICE = "Office for the Fight against Corruption and Quality Management (Ured)"
WHO = {
    "LAW": "this Law", "DEC": "this Decree", "PO": "holder of public office (nosilac javne funkcije)", "OF": OFFICE,
    "HO": "head of the Office (šef Ureda)", "EM": "head and employees of the Office (rukovodilac i zaposlenici Ureda)",
    "AO": "authorised person of the Office (ovlašteno lice Ureda)", "OP": "data entry operator of the Office (operater za unos podataka)",
    "AS": "Assembly of Kanton Sarajevo (Skupština)", "GOV": "Government of Kanton Sarajevo (Vlada)",
    "BO": "body or institution where the office is held (organ ili institucija)",
    "DB": "public bodies and legal persons holding relevant data (organi vlasti i pravna lica)",
    "MO": "misdemeanour order (prekršajni nalog)", "REG": "Register of data on property (Registar)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "ZOP": "Zakon o prekršajima 63/14", "ZZLP": "Zakon o zaštiti ličnih podataka (BiH)",
         "KZF": "Krivični zakon Federacije Bosne i Hercegovine", "ZUP": "Zakon o upravnom postupku (FBiH)",
         "ZPI": "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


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


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else writer.value(text)


def main() -> int:
    acts, norms, seen, entries = {}, {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts = VERSIONS[line[2:].strip()]
            for act in acts.values():
                rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
                entries[act] = {e["article"]: e for e in map(json.loads, rows)}
                norms[act], seen[act] = [], {}
            continue
        if not line or line.startswith("#"):
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        mark, _, key = key.rpartition(":")
        for act in [acts[mark]] if mark else acts.values():
            article, ident = cite(key)
            seen[act][key] = count = seen[act].get(key, 0) + 1
            entry = entries[act][re.split(r" (?:st\.|tač\.|napomena) ", article)[0]]
            norms[act].append({
                "id": f"{act}#{ident}" + (f".{count}" if count > 1 else ""), "article": article, "modality": writer.MODALITY[mod],
                "addressee": WHO.get(who, who), "action": expand(action), "conditions": listed(extra.get("c", "")),
                "values": {k: value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_]+=)", extra.get("v", "")) if x)},
                "refs": listed(extra.get("r", "")), "quote": quote(entry, article, extra.get("q", ""))})
    for act, lines in norms.items():
        (writer.CORPUS / act / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(act, len(lines), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
