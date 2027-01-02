#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Statute and five bylaws of the RS Agency for Higher Education and of the rulebook on the
List of titles (MH-3468).

  python3 scripts/corpus/rs_higher_education_agency_norms.py

The norms are written by hand, after reading each article, in rs_higher_education_agency_norms.txt, one line per norm, in the format of
rs_school_bylaws_norms.py, whose `build` writes them. Two additions: an act's header may end with a condition every norm of the act carries
('== <act> | <law> | <condition>'), and a word of SHORT ('$DISM') in the conditions stands for the sentence there. The norms of Prilog 1 of
the List of titles are made here from its rows: one for each field of education, cycle and number of credits, its titles in the quote.
Running it again overwrites the files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import rs_school_bylaws_norms as school  # noqa: E402

AGENCY = "accreditation agency (Agencija za visoko obrazovanje Republike Srpske"
UB, AC = AGENCY + "; governing board; upravni odbor)", AGENCY + "; Accreditation Council; Akreditacijsko vijeće)"
AP, DIR = AGENCY + "; Appeals and Complaints Committee; Odbor za žalbe i prigovore)", AGENCY + "; director; direktor)"
WHO = {
    "A": AGENCY + ")", "UB": UB, "UBM": UB + " member", "UBP": AGENCY + "; governing board; president; predsjednik upravnog odbora)",
    "DIR": DIR, "AC": AC, "ACM": AC + " member", "AP": AP, "APM": AP + " member", "EMP": "employee of the Agency (zaposleni / radnik Agencije)",
    "EC": "expert commission (Komisija stručnjaka)", "RC": "review commission (Komisija recenzenata)",
    "RCT": "review commission (Komisija recenzenata za tematsko vrednovanje)",
    "RCTM": "review commission (Komisija recenzenata za tematsko vrednovanje) member",
    "RCEC": "member of a review commission or an expert commission (Komisija recenzenata, odnosno Komisija stručnjaka)",
    "RV": "reviewer (recenzent)", "COR": AGENCY + "; coordinator of the thematic evaluation; koordinator tematskog vrednovanja)",
    "COP": AGENCY + "; coordinator of the procedure; koordinator postupka)",
    "HEI": "higher education institution", "GOV": "government (Vlada Republike Srpske)", "NA": "Assembly (Narodna skupština Republike Srpske)",
    "CAB": "candidate for appointment (governing board member from the academic community)",
    "CBB": "candidate for appointment (governing board member from business and practice)",
    "CSB": "candidate for appointment (student member of the governing board)", "CDI": "candidate for appointment (director of the Agency)",
    "CAC": "candidate for appointment (Accreditation Council member from the academic community)",
    "CSC": "candidate for appointment (student member of the Accreditation Council)",
    "RG": "Register of accredited higher education institutions and study programmes (Registar)", "IN": "this Uputstvo",
}
SHORT = {
    "$DISM": "the provision names no body; the appointing body is the Government (čl. 17 st. 2 and 3)",
    "$DISD": "the provision names no body; the appointing body is the National Assembly (čl. 26 st. 1)",
    "$F21": "inserted by the amendment 01/6.5.276-3/21, in force on 2 July 2021",
    "$F23": "inserted by the amendment 1-02-1-92-4/23, in force on 7 April 2023",
    "$QA": "inserted by the amendment 1-02-2-33/26 of 3 February 2026, in force on the day after adoption; its text leaves the day of adoption open",
}
LIST = "pravilnik-o-listi-strukovnih-akademskih-i-naucnih-zvanja"
CYCLES = {
    "ПРВИ ЦИКЛУС СТРУКОВНИХ СТУДИЈА": ("professional titles of the first cycle of professional studies", {"180": "čl. 5 st. 1", "240": "čl. 5 st. 2"}),
    "ПРВИ ЦИКЛУС АКАДЕМСКИХ СТУДИЈА": ("academic titles of the first cycle of academic studies", {"180": "čl. 6 st. 1", "240": "čl. 6 st. 1"}),
    "ДРУГИ ЦИКЛУС АКАДЕМСКИХ СТУДИЈА (МАСТЕР СТУДИЈЕ)": ("academic titles of the second cycle of academic studies (master)", {"300": "čl. 7 st. 1"}),
    "ИНТЕГРИСАНЕ СТУДИЈЕ (ПРВИ И ДРУГИ ЦИКЛУС)": ("academic titles of integrated studies of the first and second cycle",
                                                  {"300": "čl. 8", "360": "čl. 10 st. 1"}),
    "ТРЕЋИ ЦИКЛУС АКАДЕМСКИХ СТУДИЈА (ДОКТОРСКЕ СТУДИЈЕ)": ("scientific titles of the third cycle of academic studies (doctoral)",
                                                             {"480": "čl. 11 st. 1", "540": "čl. 11 st. 1"}),
}
KINDS = ("СТРУКОВНА ЗВАЊА", "АКАДЕМСКА ЗВАЊА", "НАУЧНА ЗВАЊА")
# What a reader of the rows must know, by field, cycle and credits.
REMARKS = {
    ("3.1", "ПРВИ ЦИКЛУС СТРУКОВНИХ СТУДИЈА", "180"): "the List prints this cycle under the title 'AKADEMSKA ZVANJA'",
    ("3.4", "ПРВИ ЦИКЛУС АКАДЕМСКИХ СТУДИЈА", "240"): "one title in this group is printed with 180 ECTS ('дипломирани правник – 180 ECTS – Право Eвропске уније'), "
                                                     "as in the group of 180 ECTS",
}


def annex_norms(folder: Path, law: str) -> list[dict]:
    """One definition norm per field of education, cycle and number of credits of Prilog 1."""
    entries = map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))
    paragraphs = next(a["paragraphs"] for a in entries if a["article"] == "Prilog 1")
    norms = []
    for key, i in check_norms.annex_points(paragraphs):
        title, *rows = paragraphs[i].split("\n")
        point = key.removeprefix("tač. ")
        groups: list[tuple[str, str, list[str]]] = []
        for row in rows:
            if " | " in row:
                cycle, credits = row.split(" | ")
                groups.append((cycle, credits.removesuffix(" ECTS"), [row]))
            elif row not in KINDS:
                if not row.startswith("- "):
                    raise SystemExit(f"Prilog 1 {key}: unread row {row!r}")
                groups[-1][2].append(row)
        for n, (cycle, credits, lines) in enumerate(groups, 1):
            what, basis = CYCLES[cycle]
            remark = REMARKS.get((point, cycle, credits))
            norms.append({
                "id": f"rs/{LIST}#prilog-1-t{point.replace('.', '-')}" + (f".{n}" if n > 1 else ""), "article": f"Prilog 1 {key}",
                "modality": "definition", "addressee": "List of professional, academic and scientific titles",
                "action": f"lists the {what} worth {credits} ECTS in the field of education {point} ({title.split(': ', 1)[1]}): "
                          f"the {len(lines) - 1} rows of the quote" if len(lines) > 2 else
                          f"lists the {what} worth {credits} ECTS in the field of education {point} ({title.split(': ', 1)[1]}): the row of the quote",
                "conditions": ["as replaced by 120/18, in force on 4 January 2019", "the study programme is licensed"] + ([remark] if remark else []),
                "values": {"ects_credits": int(credits), "count": len(lines) - 1},
                "refs": ["čl. 1", "čl. 3", f"{law} {basis[credits]}"], "quote": "\n".join(lines)})
    return norms


def main() -> int:
    school.PREFIX, school.ISSUE, school.WHO = "", "MH-3468", {**WHO, "PR": "this Pravilnik"}
    acts: dict[tuple[str, str], list[str]] = {}
    common = ""
    for line in (HERE / "rs_higher_education_agency_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("== "):
            act, law, common = ([x.strip() for x in line[3:].split("|")] + [""])[:3]
            acts[act, law] = lines = []
        elif line and not line.startswith("#"):
            cells = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
            cells[4] = re.sub(r"\$[A-Z0-9]+", lambda m: SHORT[m[0]], "; ".join(c for c in (cells[4], common) if c))
            lines.append(" | ".join(cells))
    problems = []
    for (act, law), lines in acts.items():
        school.WHO["PR"] = "this Statute" if act.startswith("statut") else "this Pravilnik"
        found = school.build(act, law, lines, False)
        if act == LIST:
            folder = HERE.parents[1] / "corpus" / "rs" / act
            with open(folder / "norms.jsonl", "a", encoding="utf8") as out:
                out.writelines(json.dumps(n, ensure_ascii=False) + "\n" for n in annex_norms(folder, law))
            found = check_norms.check(folder, folder / "norms.jsonl")
            print("\n".join(found) or "  with the norms of Prilog 1: no problem")
        problems += found
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
