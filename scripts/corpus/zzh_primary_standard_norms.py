#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the pedagogical standard of primary schools of Županija Zapadnohercegovačka (1/09,
zzh_school_standards.py; MH-3500).

  python3 scripts/corpus/zzh_primary_standard_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
bpk_primary_standards_norms.py (cite | modality | addressee | action | c: | v: | q: | r:; a modality with '*' also writes a `covered`
record). Of its own: 'q: ALL' is the whole provision; '<cite> | + | note' writes a `covered` record naming every norm of that
provision; the key 'A' is the annex, 'Prilog', cited as a whole. LATER adds to the norms of a provision its later day of entry into
force (čl. 51) and its coefficient of the annex, COMMON to every norm the doubt on the act's force. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_primary_standards_norms as bpk  # noqa: E402
import check_norms  # noqa: E402

writer = bpk.writer
ISSUE = "MH-3500"
ACT = "canton-zapadnohercegovacki/pedagoski-standard-osnovnoskolskog-sustava-odgoja-i-obrazovanja"
COMMON = "applies under čl. 103 st. 3 of the primary school law 20/17 only so far as it is not contrary to that law"
SPACE = "in force since 1. 1. 2017 (čl. 51); annex: coefficient 0 for new schools and for extension and reconstruction, 4 (by the end of 2017) for all schools"
LATER = {
    "3.2": "in force since 1. 1. 2017 (čl. 51); annex: coefficient 0 for the network, 4 (by the end of 2017) for schools with a pool or a sports ground",
    "6.3": "in force since 1. 1. 2017 (čl. 51); annex: coefficient 4 (by the end of 2017)",
    "6.4": "in force since 1. 1. 2015 (čl. 51); annex: coefficient 3 (by the end of 2015)",
    "11.7": "in force since 1. 1. 2013 (čl. 51); annex: coefficient 0 (at once)", "11.8": "annex: coefficient 2 (by the end of 2012)",
    "14.2": "in force since 1. 1. 2013 (čl. 51); annex: coefficient 2 (by the end of 2012)",
    "14.3": "in force since 1. 1. 2013 (čl. 51); annex: coefficient 2 (by the end of 2012)",
    "20": "in force since 1. 1. 2011 (čl. 51); annex: coefficient 1 (by the end of 2010)",
    "29": "in force since 1. 1. 2011 (čl. 51); annex: coefficient 1 (by the end of 2010)",
    "34": "annex: coefficient 0*, must first be established by the network of schools", "43": "annex: coefficient 0*, must first be established by the network of schools",
    **{str(n): SPACE for n in range(21, 27)},
}
WHO = {
    "ST": "this Standard (Pedagoški standard)", "S": "school (primary; osnovna škola)", "SR": "school (primary; redovita osnovna škola)",
    "SP": "school (special; posebna odgojno-obrazovna ustanova)", "SH": "school with aggravated working conditions (škola s otežanim uvjetima rada)",
    "BS": "branch school (područna škola)", "BC": "branch class (područni odjel)", "TRS": "training school (škola vježbaonica)",
    "ART": "school (art; umjetnička škola)", "MUS": "school (music; glazbena škola)", "BAL": "school (ballet; škola za klasični balet)",
    "DAN": "school (contemporary dance; škola suvremenog plesa)", "DAN2": "school (dance; plesna škola)",
    "NET": "network of primary schools (mreža osnovnih škola)", "AREA": "enrolment area (upisno područje)",
    "CL": "class (razredni odjel)", "CS": "class with a special programme (posebni razredni odjel)", "CC": "combined class (kombinirani razredni odjel)",
    "GR": "educational group (odgojno-obrazovna skupina)", "ES": "extended stay (produženi boravak)",
    "EP": "extended professional procedure (produženi stručni postupak)", "TB": "textbook (udžbenik)", "LIBR": "school library (školska knjižnica)",
    "SPACE": "space of the primary school (prostorni uvjeti škole)", "KI": "coefficient of feasibility (koeficijent izvodljivosti)",
    "RES": "research institution, individual or state body that carries out research in a school",
    "P": "pupil", "PS": "pupil (with special educational needs; učenik s posebnim odgojno-obrazovnim potrebama)",
    "PD": "pupil (with difficulties; učenik s teškoćama)", "PG": "pupil (gifted; darovit učenik)", "NM1": "member of a national minority (pripadnik nacionalne manjine)",
    "T": "teacher (učitelj)", "TS": "teacher (special classes and groups; učitelj edukacijsko-rehabilitacijskog profila)", "TM": "teacher (mentor; učitelj-mentor)",
    "PA": "professional associate (stručni suradnik)", "TA": "teacher (učitelj) and professional associate (stručni suradnik)",
    "TPA": "school (director; ravnatelj), teacher (učitelj) and professional associate (stručni suradnik)", "TC": "school (teachers' council; učiteljsko vijeće)",
    "DIR": "school (director; ravnatelj)", "EMP": "school employee (zaposlenik škole)", "F": "founder (osnivač)",
    "MIN": "ministry (Ministarstvo obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke)", "MR": "minister",
    "MLG": "ministry and local self-government unit (ministarstvo nadležno za obrazovanje i zainteresirana lokalna samouprava)",
    "GOV": "government (Vlada Županije Zapadnohercegovačke)", "CB": "canton (Županija; its budget)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RULE": "as a rule (u pravilu)", "MQ": "'ministarstvo nadležno za obrazovanje'", "NM": "'nadležno ministarstvo'",
    "PUPILS5": "pupils of reduced intellectual abilities, with sensory and motor impairments of sight and hearing, voice, speech and language difficulties, motor impairments and chronic illness",
}


def listed(text: str) -> list[str]:
    return [re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], x.strip()) for x in text.split(";") if x.strip()]


def later(key: str) -> list[str]:
    return [x for k in (key.split(".")[0], ".".join(key.split(".")[:2])) if k in LATER for x in listed(LATER[k])][:2]


def quote(text: str, choice: str, where: str) -> str:
    lines, plain = text.strip().split("\n"), check_norms.norm_ws(text)
    first = re.sub(r"^\(\d+\) ", "", lines[0])
    if choice == "ALL":
        return re.sub(r"^\(\d+\) ", "", plain)
    return " … ".join(first if c == "^" else bpk.row(lines, c, where).removeprefix("- ") if c.startswith("=") else writer.pick(plain, c, where)
                      for c in choice.split(" … "))


def main() -> int:
    folder = writer.CORPUS / ACT
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen, whole = [], [], {}, []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        article = "Prilog" if key == "A" else writer.cite(key)
        if mod == "+":
            records.append({"provision": article, "status": "covered", "norms": [], "note": rest[0], "issue": ISSUE})
            whole.append(records[-1])
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        if key == "A":
            text = "\n".join(entries["Prilog"]["paragraphs"])
        else:
            text, problem = check_norms.provision(entries[article.split(" st. ")[0]]["paragraphs"], check_norms.ARTICLE.fullmatch(article))
            if problem:
                sys.exit(problem)
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{ACT}#{'prilog' if key == 'A' else writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": action,
            "conditions": listed(extra.get("c", "")) + later(key) + [COMMON],
            "values": {k: bpk.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")), "quote": quote(text, extra.get("q", "ALL"), line[:90])})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for record in whole:
        record["norms"] = [n["id"] for n in norms if n["article"] == record["provision"]]
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
