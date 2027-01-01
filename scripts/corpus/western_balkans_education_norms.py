#!/usr/bin/env python3
"""Writes norms.jsonl of the two Western Balkans agreements on higher education (recognition_treaties.py; MH-3170).

  python3 scripts/corpus/western_balkans_education_norms.py

The norms are written by hand in western_balkans_education_norms.txt, in the format of human_rights_treaties_norms.py, whose
parser this uses. The paragraph label '(I)' is left out of the quotes. Every norm but those of the final clauses, which work before the
entry into force, gets a last condition that says since when the agreement binds BiH.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import human_rights_treaties_norms as treaties  # noqa: E402

treaties.WHO.update({
    "SP": "state party (strana)", "HEI": "higher education institution", "PUB": "higher education institution (public)",
    "CEN": "recognition centre (ENIC/NARIC centar; in BiH CIP)", "AUT": "recognition authority (nadležni organ)",
    "CAN": "candidate for enrolment (podnosilac from another party)",
    "JCR": "Joint Commission for the Recognition of Higher Education Qualifications (Zajednička komisija)",
    "JCA": "Joint Commission for Access to Higher Education and Admission to Study (Zajednička komisija)",
})
# act: (the articles of the final clauses, the condition of all other norms)
FORCE = {
    "sporazum-o-priznavanju-visokoskolskih-kvalifikacija-na-zapadnom-balkanu": (
        {"14"}, "in force for BiH since 21 February 2024 (notice of CIP; čl. 14 st. 3)"),
    "sporazum-o-pristupu-visokom-obrazovanju-i-prijemu-na-studije-na-zapadnom-balkanu": (
        {"9"}, "the day of entry into force for BiH was not found (čl. 9); in force in four parties by 16 October 2025, BiH among them by inference (meta.json notes)"),
}


def main() -> int:
    slug, out = "", {}
    for line in (HERE / "western_balkans_education_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, seen = line[2:].strip(), {}
            out[slug] = []
            entries = {e["article"]: e for e in map(json.loads, (treaties.STATE / slug / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
            for e in entries.values():
                e["paragraphs"] = [re.sub(r"^\([IVX]+\) ", "", p) for p in e["paragraphs"]]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            key = fields[0]
            seen[key] = seen.get(key, 0) + 1
            n = treaties.norm(slug, entries[treaties.cite(key.split(".")[0])], fields + [""] * (8 - len(fields)), seen[key])
            final, condition = FORCE[slug]
            if key.split(".")[0] not in final:
                n["conditions"].append(condition)
            out[slug].append(json.dumps(n, ensure_ascii=False))
    for slug, rows in out.items():
        (treaties.STATE / slug / "norms.jsonl").write_text("\n".join(rows) + "\n", encoding="utf-8")
        print(slug, len(rows), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
