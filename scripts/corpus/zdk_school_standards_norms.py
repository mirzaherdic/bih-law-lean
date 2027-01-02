#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Zeničko-dobojski kanton pedagogical standards of primary and secondary schools
and of the criteria for hiring school staff (zdk_school_standards.py; MH-3571).

  python3 scripts/corpus/zdk_school_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script: '@ <act>' starts an act, then the
format of bpk_primary_standards_norms.py (cite | modality | addressee | action | c: | v: | q: | r:). Of its own: a modality with '*' also writes a `covered` record and quotes the whole provision unless 'q:' says otherwise;
'<cite> | + | note' is a `covered` record naming every norm on that provision. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_primary_standards_norms as bpk  # noqa: E402

writer = bpk.writer
ISSUE = "MH-3571"
ORDER = "canton-zenicko-dobojski/"
WHO = {
    "ST": "these Standards (Pedagoški standardi)", "KR": "these Criteria (Kriteriji)",
    "S": "school (primary; osnovna škola)", "SD": "school (primary, for pupils with developmental difficulties; škola za učenike s teškoćama u razvoju)",
    "SM": "school (parallel primary, music or ballet; paralelna osnovna škola)",
    "Z": "school (secondary; srednja škola)", "ZD": "school (secondary, for pupils with developmental difficulties; srednja škola za učenike sa teškoćama u razvoju)",
    "ZM": "school (secondary music; srednja muzička škola)", "ZB": "school (secondary, with a school swimming pool; škola sa školskim bazenom)",
    "D": "pupils' residence (dom učenika)", "ZDR": "school (secondary; srednja škola) and pupils' residence (dom učenika)",
    "SJ": "school (public, primary or secondary; javna obrazovna ustanova)",
    "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)", "FO": "founder (osnivač)",
    "INS": "inspection (Inspekcija za obrazovanje i nauku ZDK)", "COMM": "social community (društvena zajednica)",
    "DIR": "school (director; direktor)", "AD": "school (assistant director; pomoćnik direktora)",
    "ADB": "school (assistant director of a school with a swimming pool; pomoćnik direktora škole sa školskim bazenom)",
    "SB": "school (school board; školski odbor)", "COM": "school (commission for scoring candidates; Komisija za bodovanje)",
    "SEC": "school (secretary)", "ADM": "school employee (administrative and financial employee; administrativno-finansijski radnik)",
    "T": "teacher (nastavnik)", "TE": "teacher (extended stay; nastavnik u produženom boravku)",
    "STAFF": "teacher, professional associate or associate (nastavnik, stručni saradnik, saradnik)",
    "PED": "professional associate (pedagogue; pedagog)", "PSY": "professional associate (psychologist; psiholog)",
    "LIB": "professional associate (librarian; bibliotekar)", "LI2": "professional associate (senior library clerk or library clerk; viši knjižničar/knjižničar)",
    "SP": "professional associate (social pedagogue; socijalni pedagog)", "DEF": "professional associate (defectologist; defektolog)",
    "SW": "professional associate (social worker; socijalni radnik)", "PA": "professional associate (other; ostali stručni saradnici)",
    "PC": "professional associate (coordinator of practical teaching; koordinator praktične nastave)",
    "AT": "teaching assistant (asistent u nastavi)", "AS": "associate (saradnik)",
    "ED": "educator (pupils' residence; odgajatelj u domu učenika)", "HW": "health worker (pupils' residence; zdravstveni radnik u domu učenika)",
    "RC": "associate for sports and recreation (pupils' residence; saradnik sportskih i rekreativnih aktivnosti)",
    "CT": "school employee (caretaker; domar)", "CL": "school employee (cleaner; higijeničar)",
    "CL2": "school employee (cleaner; radnik na održavanju higijene)", "ST2": "school employee (stoker; ložač)",
    "PT": "school employee (pool technician; radnik na održavanju bazenske tehnike)", "LG": "school employee (lifeguard; spasilac)",
    "CO": "school employee (access controller of the pool; kontrolor)",
    "CTB": "school employee (caretaker of the pool and boiler room; domar za školski bazen i kotlovnicu)",
    "CLB": "school employee (cleaner of the pool; radnik na održavanju higijene školskog bazena)",
    "CAN": "candidate for employment (kandidat)", "CRD": "candidate for employment (declared redundant; tehnološki višak)",
    "CVE": "candidate for employment (veteran or family member of čl. 16 of the veterans' law; boračka populacija)",
}
V = "Zakon o dopunskim pravima branilaca i članova njihovih porodica 15/24 čl. 16"
SHORT = {
    "R2224": "as replaced by 22/24 (in force 27. 11. 2024)", "I2224": "inserted by 22/24 (in force 27. 11. 2024)",
    "A2224": "as amended by 22/24 (in force 27. 11. 2024)", "C2224": "as corrected in 22/24 (Ispravka, published 26. 11. 2024)",
    "R2226": "as replaced by 22/26 (in force 27. 10. 2026)", "I2226": "inserted by 22/26 (in force 27. 10. 2026)",
    "PASSIVE": "the text names no actor (passive)", "SUM40": "the table prints no total, its hours add up to 40",
    "YEARLY": "with the prior consent of the Ministry for the post, given for each school year",
    "GROWING": "applied grade by grade from the school year 2024/2025, beginning with the first grade",
    "TIMETABLE": "within the 40-hour working week", "HEALTHDOC": "pupils who hold documentation of the competent health and/or social institutions",
    "EXPERT": "pupils who hold a finding and opinion of the Expert Body/Commission (Stručno tijelo/Stručna komisija)",
    "BOLOGNA": "also persons who completed at least the first cycle of the corresponding Bologna study programme of four years (240 ECTS)",
    "VLAW": V, "ZOS": "Zakon o osnovnoj školi (ZDK 3/18)", "ZSS": "Zakon o srednjoj školi (ZDK 9/17)",
    "HIRING": "Kriteriji o načinu bodovanja kandidata prilikom zasnivanja radnog odnosa (ZDK)",
    "SUMMER": "summer competitions only, for a contract that has run out",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def values(text: str) -> dict:
    return {k: bpk.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", text) if x)}


def write(act: str, lines: list[str]) -> None:
    folder = writer.CORPUS / (ORDER + act)
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen, later = [], [], {}, []
    for line in lines:
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        article = writer.cite(key)
        if mod == "+":
            later.append((article, rest[0]))
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr") or who not in WHO:
            sys.exit(f"{act}: wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{ORDER}{act}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO[who], "action": expand(action),
            "conditions": listed(extra.get("c", "")), "values": values(extra.get("v", "")), "refs": listed(extra.get("r", "")),
            "quote": bpk.quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, extra.get("q", ""))})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for article, note in later:
        records.append({"provision": article, "status": "covered", "norms": [n["id"] for n in norms if n["article"] == article],
                        "note": note, "issue": ISSUE})
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(act, len(norms), "norms,", len(records), "records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts[act := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[act].append(line)
    for act, lines in acts.items():
        write(act, lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
