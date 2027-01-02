#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Tuzla Canton laws on social protection and on veterans' supplementary rights (MH-3280).

  python3 scripts/corpus/tk_social_protection_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script. '@ social' and '@ veterans' start a law.
One line per norm: cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs. `cite` is '4.1'
(čl. 4 st. 1) or '5..a' (čl. 5 tač. a). q: '@3' is the third line after the lead-in of a list; otherwise as in misdemeanour_bylaws_norms.py.
'= cite | note' records that all the norms on that provision together carry its list (coverage.jsonl). Codes: WHO, SHORT and FINES below.
Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3280"
ACTS = {"social": "canton-tuzlanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom",
        "veterans": "canton-tuzlanski/zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica"}
WHO = {
    "LAW": "this Law", "CSW": "centre for social work (centar za socijalni rad)",
    "MIN": "Ministry (Ministarstvo za rad, socijalnu politiku i povratak)", "MR": "Minister (ministar)",
    "GOV": "Government of the Canton (Vlada Kantona)", "ASM": "Assembly of the Canton (Skupština Kantona)",
    "MUN": "municipality or city (općina/grad)", "BEN": "beneficiary (korisnik prava)",
    "INST": "social protection institution (ustanova socijalne zaštite)", "FOU": "founder of the institution (osnivač ustanove)",
    "PLP": "legal and natural persons of čl. 3 and 4 of the federal law (providers of social protection)",
    "HOM": "home for persons in a state of social need (Dom)",
    "HCH": "homes and other forms of accommodation for children and youth (domovi i drugi oblici smještaja za djecu i omladinu)",
    "CVW": "civilian victim of war (civilna žrtva rata)", "CP": "compensation instead of pay (naknada plaće)", "EMP": "employer (poslodavac)",
    "EMR": "employed mother, father of the child, adoptive parent or guardian (žena-majka, otac, usvojitelj ili staratelj u radnom odnosu)",
    "UMO": "unemployed mother after childbirth (nezaposlena porodilja)",
    "CHP": "child without parental care; child with disability (sa onesposobljenjem); child from a family receiving permanent cash aid",
    "OOC": "one-off cash aid for parents with three or more children", "INS": "competent inspection (nadležna inspekcija)",
    "INC": "competent cantonal inspector (nadležni kantonalni inspektor)",
    "MVA": "Ministry for Veterans' Affairs (Ministarstvo za boračka pitanja)", "MIR": "Minister for Veterans' Affairs (ministar)",
    "SER": "competent city or municipal service (nadležna gradska, odnosno općinska služba)",
    "SUB": "administration bodies, organisations and services, other bodies and institutions of the Canton, cities and municipalities, public institutions and "
           "other legal persons they founded, and companies and public enterprises in which they hold the majority share",
    "RES": "responsible person in a body of the Canton, a city or a municipality or in a legal person of čl. 14 st. 5",
}
FAM = "member of the family of a šehid or of a killed, deceased or missing veteran"
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "A724": "wording of 7/24, applied from 1. 1. 2024 (7/24 čl. 7), in force from 10. 5. 2024",
    "BUDG": "in accordance with this Law and the budget funds available",
    "FZ": "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FBiH)",
    "ZMP": "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    "ZCZ": "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine", "ZHR": "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
    "ZOU": "Zakon o ustanovama", "ZUP": "Zakon o upravnom postupku (FBiH)", "PZ": "Porodični zakon Federacije Bosne i Hercegovine",
    "FZB": "Zakon o pravima branilaca i članova njihovih porodica (FBiH)",
    "ZPP": "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (FBiH)",
    "ZDB": "Zakon o pravima demobilisanih branilaca i članova njihovih porodica (FBiH)",
    "ZVI": "Zakon o osnovnim pravima vojnih invalida i porodica palih boraca (RBiH)", "ZNR": "Zakon o zaštiti boraca narodnooslobodilačkog rata (SRBiH) 35/90",
    "OPS": "Odluka o posebnim pravima nosilaca „Partizanske spomenice 1941“ i članova njihovih porodica (FBiH) 6/06",
    "ZLP": "Zakon o zaštiti ličnih podataka (BiH) 49/06, 76/11",
    "RVI": "war military invalid (ratni vojni invalid)", "MVI": "peacetime military invalid (mirnodopski vojni invalid)",
    "DRP": "holder of a war recognition or honour (dobitnik ratnog priznanja i odlikovanja)", "PS41": "'Partizanska spomenica 1941'",
    "FAM": FAM, "FAMS": "member of the family of a šehid or killed veteran (šehida - poginulog branioca)",
    "P12": "person of čl. 1 st. 1 and 2", "P13": "person of čl. 1 st. 1, 2 and 3",
    "SCH": "child of a killed, deceased or missing veteran; war military invalid; holder of a war recognition or honour; demobilised veteran; "
           "child of a war military invalid, of a holder of a war recognition or honour or of a demobilised veteran",
}
FINES = {"FL": "fine_min_km=500, fine_max_km=1000", "FN": "fine_min_km=100, fine_max_km=400", "FR": "fine_min_km=3000, fine_max_km=5000"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def quote(entry: dict, article: str, choice: str) -> str:
    """The quote of a norm: '@3' is the third line after the lead-in of the provision's list."""
    if not choice.startswith("@"):
        return writer.quote(entry, article, choice)
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(problem)
    return re.sub(r"^(–|\d+\.|\w\))\s*", "", text.split("\n")[int(choice[1:])].strip())


def norm(line: str, act: str, entries: dict, seen: dict) -> dict:
    """The norm of one line; `seen` counts the norms already written on each provision."""
    key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
    extra = dict(x.split(": ", 1) for x in rest)
    if len(extra) != len(rest) or set(extra) - set("cvqr"):
        sys.exit(f"wrong fields: {line}")
    article, seen[key] = writer.cite(key), seen.get(key, 0) + 1
    entry = entries[re.split(r" (?:st|tač)\. ", article)[0]]
    values = re.sub(r"\b(F[LNR])\b", lambda m: FINES[m[1]], extra.get("v", ""))
    return {
        "id": f"{act}#{writer.ident(key)}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article,
        "modality": writer.MODALITY[mod], "addressee": WHO.get(who) or expand(re.sub(r"^ASM\b", WHO["ASM"], who)), "action": expand(action),
        "conditions": listed(extra.get("c", "")),
        "values": {k: writer.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", values) if x)},
        "refs": listed(extra.get("r", "")), "quote": quote(entry, article, extra.get("q", ""))}


def main() -> int:
    act, norms, records, seen, entries = "", {}, {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, seen = ACTS[line[2:].strip()], {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries, norms[act], records[act] = {e["article"]: e for e in map(json.loads, rows)}, [], []
        elif line.startswith("= "):
            key, note = line[2:].split(" | ")
            article = writer.cite(key)
            records[act].append({"provision": article, "status": "covered", "norms": [n["id"] for n in norms[act] if n["article"] == article],
                                 "note": f"Read in {ISSUE}: {note}.", "issue": ISSUE})
        elif line and not line.startswith("#"):
            norms[act].append(norm(line, act, entries, seen))
    for name in norms:
        for file, lines in (("norms.jsonl", norms[name]), ("coverage.jsonl", records[name])):
            (writer.CORPUS / name / file).write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(name, len(norms[name]), "norms,", len(records[name]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
