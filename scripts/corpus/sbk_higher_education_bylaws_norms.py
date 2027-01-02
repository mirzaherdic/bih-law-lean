#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of four Srednjobosanski kanton rulebooks of sbk_higher_education.py (MH-3515): the register of
higher education institutions (5/26), the diploma and its supplement (5/25, 6/26), academic titles (8/25) and scientific fields (5/25).

  python3 scripts/corpus/sbk_higher_education_bylaws_norms.py

The norms are in the .txt file next to this script, in the format of sbk_school_standards_norms.py, whose reader it uses with its own codes.
The fields of Prilog 1 of the last act are in sbk_scientific_fields.txt: one norm per field, its quote the row as printed. It stops unless
every field has as many branches there as the row prints. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import sbk_school_standards_norms as standards  # noqa: E402

LAW = "Zakon o visokom obrazovanju (SBK, 4/13)"
FIELDS_ACT = "canton-srednjobosanski/pravilnik-o-naucnim-podrucjima-poljima-i-granama"
AREAS = ["natural sciences", "technical and technological sciences", "medical and health sciences", "agricultural sciences", "social sciences",
         "humanities"]
standards.ISSUE = "MH-3515"
standards.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo obrazovanja, nauke, mladih, kulture i sporta)", "MR": "minister",
    "OFF": "ministry (official authorised to keep the Register; ovlašteno službeno lice)",
    "HEI": "higher education institution (visokoškolska ustanova)", "HEA": "higher education institution (accredited)",
    "HEN": "higher education institution (newly founded, or with a new study programme; novoosnovana)",
    "HEP": "higher education institution (entered in the previous register; upisana u prethodni Registar)",
    "HEX": "higher education institution (founded outside the canton)",
    "HER": "higher education institution (rector or director)", "RD": "higher education institution (rector or director)",
    "SEN": "higher education institution (senate; senat)", "DEAN": "organisational unit (dean; dekan)",
    "UNI": "university (univerzitet)", "COL": "college (visoka škola)",
    "REG": "Register of higher education institutions (Registar visokoškolskih ustanova)",
    "EREG": "electronic Register (elektronski registar)", "DIP": "diploma", "SUP": "diploma supplement (dodatak diplomi)",
    "JSP": "joint study programme (studijski program za sticanje zajedničke diplome)",
    "CIP": "recognition centre (Centar za informisanje i priznavanje dokumenata iz oblasti visokog obrazovanja)",
    "TTL": "academic degrees and titles (akademske titule, naučna i stručna zvanja)", "GRAD": "person who completed an integrated study (lice)",
    "HOLD": "holder of a title (lice koje je steklo zvanje)", "LIST": "List of academic titles (Spisak)",
}
standards.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAW": LAW, "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    "TIT": "Pravilnik o sticanju i korištenju akademskih titula, naučnih i stručnih zvanja",
    "TWO": "institutions of st. (2), already in the previous register", "NOREQ": "the request for entry was not submitted in the time prescribed",
    "ENC": "with the request for entry in the Register",
    "PREV": "institutions of čl. 6 st. (1) and čl. 16, entered in the previous register ('člana 6. stava 1)' as printed)",
    "FORM": "the form is not in the corpus text, its contents were not read", "NOLIST": "the List is not in the corpus text",
    "A26": "as amended by 6/26 (in force on adoption, 2026-04-14), which deleted the student's status",
}


def fields() -> list[dict]:
    rows = (standards.writer.CORPUS / FIELDS_ACT / "articles.jsonl").read_text(encoding="utf-8").splitlines()
    annex = next(e for e in map(json.loads, rows) if e["article"] == "Prilog 1")
    printed = {m[1]: line for p in annex["paragraphs"] for line in p.split("\n") if (m := re.match(r"(\d\.\d+)\. .* \| ", line))}
    norms = []
    for line in (HERE / "sbk_scientific_fields.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("#"):
            continue
        code, name, branches = [x.strip() for x in f"{line} ".split(" | ")]
        row = printed.pop(code)
        given = [b for b in row.split(" | ")[1].split("; ") if b != "-"]
        listed = [b for b in branches.split("; ") if b]
        if len(given) != len(listed):
            sys.exit(f"field {code}: {len(given)} branches printed, {len(listed)} translated")
        area = int(code[0])
        norms.append({
            "id": f"{FIELDS_ACT}#prilog-1" + (f".{len(norms) + 1}" if norms else ""), "article": "Prilog 1", "modality": "definition",
            "addressee": f"scientific field {code}", "action": f"{name}; " + (f"branches: {'; '.join(listed)}" if listed else "the text prints no branch"),
            "conditions": [f"scientific area {area}, {AREAS[area - 1]}"], "values": {"branches_count": len(listed)}, "refs": ["čl. 4"], "quote": row})
    if printed:
        sys.exit(f"fields without a norm: {sorted(printed)}")
    return norms


def main() -> int:
    acts = standards.read(Path(__file__).with_suffix(".txt"))
    acts[FIELDS_ACT][0].extend(fields())
    for act, written in acts.items():
        for norm in written[0]:
            norm["refs"] = [standards.expand(r) for r in norm["refs"]]
        for file, rows in zip(("norms", "coverage"), written):
            path = standards.writer.CORPUS / act / f"{file}.jsonl"
            if rows:
                path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
            else:
                path.unlink(missing_ok=True)
        print(act, len(written[0]), "norms,", len(written[1]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
