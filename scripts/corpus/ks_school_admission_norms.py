#!/usr/bin/env python3
"""Writes norms.jsonl of four Kanton Sarajevo acts on schools: admission of workers, enrolment in the first grade of primary
and of secondary school, recognition of foreign certificates (ks_school_bylaws.py; MH-3178).

  python3 scripts/corpus/ks_school_admission_norms.py

The norms are written by hand in ks_school_admission_norms.txt, in the format of human_rights_treaties_norms.py, whose parser
this uses. Of its own: 'F 1a' cites a printed form (Obrazac 1a); an item runs to the next lettered one, so that the points
'1)' in it can be quoted with '@1)'; '¦' in a quote stands for the '|' between the cells of a table; values may be decimals.
A norm on a provision an amending act wrote gets a last condition that names it (AMENDED).
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import human_rights_treaties_norms as treaties  # noqa: E402

CANTON = HERE.parents[1] / "corpus" / "canton-sarajevo"
MEDICAL = "European Medical College"
treaties.WHO.update({
    "RB": "this rulebook", "APP": "job applicant (aplikant/kandidat)",
    "APT": "job applicant (for a post of teacher, professional associate or associate)", "AP1": "job applicant (for a post of teacher; nastavnik)",
    "AP2": "job applicant (for a post of professional associate; stručni saradnik)",
    "AP3": "job applicant (for a post of support staff; osoblje za podršku i funkcioniranje rada škole)",
    "AP0": "job applicant (first-ranked; prvorangirani)", "APR": "job applicant (in the field 'Angažman iz penzije'; engagement from retirement)",
    "CHS": "school (founded by a church or religious community)", "SCH": "school (public; ustanova)", "SCP": "school (primary; osnovna škola)",
    "SCS": "school (secondary; srednja škola)", "DIR": "school (director; direktor)", "DIA": "school (director or a person the director authorises)",
    "BOA": "school (school board; školski odbor)", "SEC": "school (secretary; sekretar)", "TC": "school (teachers' council; nastavničko vijeće)",
    "SEL": "selection committee (Komisija)", "CMM": "selection committee member (član Komisije)", "MOD": "EMIS module (Modul)",
    "MOA": "administrator of the EMIS module (administrator sistema)",
    "MIN": "ministry (Ministarstvo za odgoj i obrazovanje Kantona Sarajevo)", "GOV": "government (Vlada Kantona Sarajevo)",
    "INS": "Cantonal Administration for Inspection Affairs (Kantonalna uprava za inspekcijske poslove)", "FOU": "founder (osnivač)",
    "PAR": "parent (roditelj/staratelj/usvojitelj)", "PPS": "school (professional service; stručna služba škole)",
    "ENC": "enrolment committee (Komisija za upis učenika u prvi razred)", "PUP": "pupil",
    "PIN": "pedagogical institute (Institut za razvoj preduniverzitetskog obrazovanja Kantona Sarajevo)", "CAN": "candidate for enrolment",
    "CAS": "candidate for enrolment (art schools, or gimnazija with the sports elective area)", "CAG": "candidate for enrolment (private gimnazija)",
    "CKS": "candidate for enrolment (Katolički školski centar)", "CMH": "candidate for enrolment (Školski centar 'Mehmed Handžić')",
    "CEM": f"candidate for enrolment ({MEDICAL})", "CMU": "candidate for enrolment (completed primary music or ballet school)",
    "CSP": "candidate for enrolment (promising athlete; perspektivni sportista)", "SCE": "school (secondary, where the entrance examination is taken)",
    "SPG": "school (private gimnazija)", "SKC": "school (Katolički školski centar)", "EMC": f"school ({MEDICAL})",
    "VER": "committee for verifying diplomas and certificates from competitions", "REQ": "applicant for recognition (podnosilac zahtjeva)",
})
# slug: (the provision with what is under it, or with '=' it alone; the condition)
P37, P16 = "37/25 (published 18 September 2025)", "16/26 (published 23 April 2026)"
AMENDED = {
    "pravilnik-za-prijem-radnika": [
        ("4.4", "as replaced by " + P37), ("7.1", "as replaced by " + P37), ("10.2.c", "as amended by " + P37), ("10.3.c", "as amended by " + P37),
        ("10.6", "as replaced by " + P16), ("11.3", "as replaced by " + P37), ("14.3", "as replaced by " + P16), ("14.4", "as replaced by " + P16),
        ("14.5", "as replaced by " + P16), ("14.6", "as replaced by " + P16), ("17.1=", "as amended by " + P16),
        ("18.4", "as amended by " + P37), ("18.6", "as amended by " + P37), ("F 1", "as replaced by " + P16), ("F 1a", "as replaced by " + P16)],
    "odluka-o-kriterijima": [("21", "as replaced by " + P37)],
    "pravilnik-o-nostrifikaciji": [("6.6", "inserted by 29/26 (published 23 July 2026)"), ("6.7", "inserted by 29/26 (published 23 July 2026)"),
                                   ("7.3", "as replaced by 29/26 (published 23 July 2026)")],
}


def item(lines: list[str], letter: str, key: str) -> str:
    """Item 'a)' without its letter, to the next lettered item."""
    at = [i for i, x in enumerate(lines) if x.startswith(f"{letter}) ")]
    if len(at) != 1:
        sys.exit(f"{key}: item not found once")
    end = next((i for i in range(at[0] + 1, len(lines)) if re.match(r"[a-z]\) ", lines[i])), len(lines))
    return "\n".join(lines[at[0]:end])[3:]


def value(text: str):
    return int(text) if text.isdigit() else float(text) if re.fullmatch(r"\d+\.\d+", text) else text


treaties.item, treaties.value = item, value


def amended(slug: str, key: str) -> list[str]:
    for act, rows in AMENDED.items():
        if slug.startswith(act):
            return [text for at, text in rows if key == at.rstrip("=") or key.startswith(at + ".")]
    return []


def norm(slug: str, entries: dict, f: list[str], n: int) -> dict:
    form = f[0].startswith("F ")
    f[6] = f[6].replace("¦", "|")
    if form:  # read as an article of one paragraph, then given the form's name
        name = "Obrazac " + f[0][2:]
        entry = {"article": name, "paragraphs": ["\n".join(entries[name]["paragraphs"])]}
        out = treaties.norm(slug, entry, ["1", *f[1:]], n)
        out["article"], out["id"] = name, out["id"].replace("#cl-1", "#obrazac-" + f[0][2:].replace(" ", "-").replace("/", "-"), 1)
    else:
        out = treaties.norm(slug, entries[treaties.cite(f[0].split(".")[0])], f, n)
    out["id"] = out["id"].replace("state/", "canton-sarajevo/", 1)
    out["conditions"] += amended(slug, f[0])
    return out


def main() -> int:
    slug, norms = "", {}
    for line in (HERE / "ks_school_admission_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, seen = line[2:].strip(), {}
            norms[slug] = []
            entries = {e["article"]: e for e in map(json.loads, (CANTON / slug / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
            for e in entries.values():
                e["paragraphs"] = [re.sub(r"^\(\d+\) ", "", p) for p in e["paragraphs"]]
        elif line and not line.startswith("#"):
            f = [x.strip() for x in line.split("|")]
            if len(f) > 8:
                sys.exit(f"too many fields: {line}")
            seen[f[0]] = seen.get(f[0], 0) + 1
            norms[slug].append(json.dumps(norm(slug, entries, f + [""] * (8 - len(f)), seen[f[0]]), ensure_ascii=False))
    for slug, rows in norms.items():
        (CANTON / slug / "norms.jsonl").write_text("\n".join(rows) + "\n", encoding="utf-8")
        print(slug, len(rows), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
