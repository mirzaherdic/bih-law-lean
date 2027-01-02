#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of two Bosansko-podrinjski kanton standards of bpk_standards.py (MH-3183): secondary education
(10/23 with 7/25, 10/25, 4/26, 14/26) and higher education (13/26).

  python3 scripts/corpus/bpk_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script: '@ <act>' starts an act, '+ <condition>' gives
the act's following norms that last condition ('+' alone ends it). One line per norm: cite | modality | addressee | action, then in any order
c: conditions | v: values | q: quote | r: refs. `cite` as in misdemeanour_bylaws_norms.py ('15.1', '27.1.a', 'XI.1'). The quote: empty, the
whole provision without its number; else pieces joined by ' … ', each 'a...b' (from the words a to the words b), plain words, or '=a', the
source line (a table row) that begins with a; the cells' ' | ' is written ' ~ '. A modality with '*' also writes a `covered` record. '= cite |
note' writes a `covered` record with all norms of that provision (rows, items); '- cite | note' a `no_norm` record. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3183"
WHO = {
    "ST": "Standards and norms (Standardi i normativi)", "MIN": "ministry (Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport BPK)",
    "GOV": "government (Vlada Kantona)", "INS": "educational inspector (inspektor za obrazovanje)",
    "S": "school (secondary; srednja škola)", "SF": "secondary education institution (ustanova) or founder (osnivač)",
    "GYM": "school (gimnazija, mixed secondary or religious school)", "TEC": "school (technical and related; tehnička i srodna škola)",
    "VOC": "school (vocational; stručna škola)", "DIR": "school (director; direktor)",
    "ADR": "school (assistant director; pomoćnik direktora)", "SEC": "school (secretary; sekretar)",
    "CLK": "school employee (administrative, financial and accounting clerk; referent za administrativno-finansijske i računovodstvene poslove)",
    "CAR": "school employee (caretaker-stoker; domar-ložač)", "CLE": "school employee (cleaner; radnik na održavanju higijene)",
    "POR": "school employee (porter; portir)", "DRV": "school employee (driver; vozač)",
    "T": "teacher (nastavnik)", "TP": "teacher (practical teaching; nastavnik praktične nastave)", "TC": "teacher (class teacher; razrednik)",
    "TT": "trainee teacher (nastavnik-pripravnik)", "AST": "associate (practical teaching; saradnik)",
    "PED": "professional associate (pedagogue; pedagog)", "PSY": "professional associate (psychologist; psiholog)",
    "PP": "professional associate (pedagogue-psychologist; pedagog-psiholog)", "LIB": "professional associate (librarian; bibliotekar)",
    "HLB": "professional associate (senior library clerk; viši knjižničar)",
    "LH": "professional associate (librarian or senior library clerk; bibliotekar i/ili viši knjižničar)",
    "SOC": "professional associate (social worker; socijalni radnik)",
    "DEF": "professional associate (special educator and rehabilitator; defektolog)",
    "CO": "professional associate (coordinator of practical training; koordinator-voditelj praktične nastave)",
    "LAB": "associate (laboratory assistant; laborant)", "TA": "teaching assistant (asistent u nastavi)",
    "EMI": "school employee (operator of teaching technology and EMIS officer; rukovalac nastavnom tehnikom i EMIS odgovorna osoba)",
    "H": "higher education institution (visokoškolska ustanova)", "HU": "university (univerzitet)", "HC": "college (visoka škola)",
    "HF": "higher education institution (visokoškolska ustanova) or founder (osnivač)",
    "HO": "higher education institution or its organisational unit (visokoškolska ustanova/organizaciona jedinica)",
    "HN": "higher education institution (not financed from the cantonal budget)",
    "OU": "organisational unit (organizaciona jedinica)", "REC": "university (rector; rektor)", "VR": "university (vice-rector; prorektor)",
    "DEA": "organisational unit (dean) or college (director) (dekan / direktor)", "VD": "organisational unit (vice-dean; prodekan)",
    "HD": "organisational unit (head of department; šef odsjeka)",
    "TA2": "academic staff member (teachers and associates; nastavnici i saradnici)", "AT": "academic staff member (teacher; nastavnik)",
    "AA": "academic staff member (assistant; asistent)", "AL": "academic staff member (lector; lektor)",
    "AAL": "academic staff member (assistant or lector; asistent / lektor)", "AB": "laboratory assistant (laborant)",
    "STU": "student", "LBY": "library (biblioteka visokoškolske ustanove/organizacione jedinice)",
    "DL": "distance study programme (studijski program na daljinu)", "LIC": "licence (dozvola za rad – licenca)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "LAWS": "Zakon o srednjem obrazovanju i odgoju (BPK)",
         "LAWH": "Zakon o visokom obrazovanju (BPK, 3/26)", "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
         "W40": "within the 40-hour working week"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else int(text) if text.isdigit() else text


def provision(entry: dict, article: str) -> str:
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    return text


def piece(text: str, choice: str, article: str) -> str:
    choice = choice.strip().replace(" ~", " |")
    if choice.startswith("="):
        found = [x for x in text.split("\n") if x.startswith(choice[1:])]
        if len(found) != 1:
            sys.exit(f"{article}: {len(found)} lines begin with {choice[1:]}")
        return found[0]
    return writer.pick(check_norms.norm_ws(text), choice, article)


def quote(entry: dict, article: str, choice: str) -> str:
    text = provision(entry, article)
    if choice:
        return " … ".join(piece(text, c, article) for c in choice.split(" … "))
    return re.sub(r"^(\(\d+\)|[a-z]\)|\d+\)) ", "", check_norms.norm_ws(text))


def main(source: Path = Path(__file__).with_suffix(".txt"), issue: str = ISSUE) -> int:
    norms, records, entries, seen, act, always = {}, {}, {}, {}, "", ""
    for line in source.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.startswith("@ "):
            act, always, seen = line[2:].strip(), "", {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e for e in map(json.loads, rows)}
            norms[act], records[act] = [], []
            continue
        if line.startswith("+"):
            always = line[1:].strip()
            continue
        if line[:2] in ("= ", "- "):
            unit, note = line[2:].split(" | ", 1)
            named = unit if unit.startswith("čl.") else writer.cite(unit)
            base = re.sub(r" ¶\d+$", "", named)
            record = {"provision": named, "status": "covered" if line[0] == "=" else "no_norm", "note": "Read: " + note, "issue": issue}
            if line[0] == "=":
                record["norms"] = [n["id"] for n in norms[act] if n["article"] == base or n["article"].startswith(base + " ")]
            records[act].append(record)
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        article = writer.cite(key)
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms[act].append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": listed(extra.get("c", "")) + ([always] if always else []),
            "values": {k: value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")),
            "quote": quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, extra.get("q", ""))})
        if mod.endswith("*"):
            records[act].append({"provision": article, "status": "covered", "norms": [ident],
                                 "note": "Read: the action names every item of the list.", "issue": issue})
    for name, lines in norms.items():
        for file, rows in (("norms", lines), ("coverage", records[name])):
            if not rows:
                continue
            (writer.CORPUS / name / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
        print(name, len(lines), "norms,", len(records[name]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
