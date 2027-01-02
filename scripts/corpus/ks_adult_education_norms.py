#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the two Kanton Sarajevo rulebooks on adult education of ks_adult_education_bylaws.py
(12/26, MH-3491): the public documents, and the documentation and records.

  python3 scripts/corpus/ks_adult_education_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script, in the format of
ks_higher_education_rulebooks_norms.py ('@ <act>', '+ <last condition of the following norms>', cite | modality | addressee | action, then c:, v:, q:,
r:; '*' after the modality also writes a `covered` record). Of its own: 'F:<name>' cites a printed form by its entry's name, and '¦' in a quote
stands for the '|' between the cells of a row; a quote from a form is always given. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3491"
PROV = "adult education provider (organizator obrazovanja odraslih)"
WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo za odgoj i obrazovanje Kantona Sarajevo)", "MR": "minister (ministar za odgoj i obrazovanje)",
    "ADM": "administrator of the information system (administrator; zaposlenik Ministarstva)", "IS": "information system (informacioni sistem)",
    "P": PROV, **{k: PROV[:-1] + f"; {v})" for k, v in {
        "PA": "authorised person; ovlašteno lice", "PD": "director; direktor", "PG": "leader of the educational group; voditelj obrazovne grupe",
        "PB": "professional body under the statute; stručno tijelo", "PM": "managing body; organ upravljanja"}.items()},
    "EX": "examination committee (ispitna komisija)", "AW": "andragogical staff member (andragoški radnik)",
    "PT": "teacher (practical teaching; nastavnik praktične nastave)", "L": "adult learner (polaznik)", "AD": "applicant for a duplicate (podnosilac zahtjeva)",
    "ANY": "any person", "DOC": "public document (javna isprava)", "CERT": "public document (svjedodžba)", "UVJ": "public document (uvjerenje)",
    "FORM": "form of a public document (obrazac javne isprave)", "DUP": "duplicate of a public document (duplikat)",
    "MB": "register book (matična knjiga)", "REG": "register of learners (registar polaznika)", "LOG": "work log (dnevnik rada)",
    "LOGP": "work log of practical teaching (dnevnik rada praktične nastave)", "APP": "application for enrolment (prijava za upis)",
    "EXAM": "application and record of an examination (prijava i zapisnik)", "PROG": "adult education programme (program obrazovanja odraslih)",
    "CON": "education contract (ugovor o obrazovanju)", "PLAN": "plan of teaching and examinations (plan izvođenja nastavnog procesa i polaganja ispita)",
    "REC": "record (evidencija)",
}
rulebooks.SHORT.update({"LAW": "Zakon o obrazovanju odraslih (KS, 40/15)", "DPL": "the law on the protection of personal data"})


def place(key: str) -> tuple[str, str, str]:
    """The `article` of a cite, the end of its id, and the entry that holds it."""
    if key.startswith("F:"):
        name = key[2:]
        return name, check_norms.annex_id(check_norms.ANNEX.fullmatch(name)), name
    article = writer.cite(key)
    return article, writer.ident(key), article.split(" st. ")[0].split(" tač. ")[0]


def main() -> int:
    norms, records, entries, seen, act, always = {}, {}, {}, {}, "", ""
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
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
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        article, end, entry = place(key)
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr") or who not in WHO or key.startswith("F:") and "q" not in extra:
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{end}" + (f".{count}" if count > 1 else "")
        choice = extra.get("q", "^" if mod.endswith("*") else "").replace("¦", "|")
        norms[act].append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO[who], "action": rulebooks.expand(action),
            "conditions": rulebooks.listed(extra.get("c", "")) + ([always] if always else []),
            "values": {k: writer.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", extra.get("v", "")) if x)},
            "refs": rulebooks.listed(extra.get("r", "")), "quote": rulebooks.quote(entries[entry], article, choice)})
        if mod.endswith("*"):
            records[act].append({"provision": article, "status": "covered", "norms": [ident],
                                 "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for name, lines in norms.items():
        for file, rows in (("norms", lines), ("coverage", records[name])):
            (writer.CORPUS / name / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
        print(name, len(lines), "norms,", len(records[name]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
