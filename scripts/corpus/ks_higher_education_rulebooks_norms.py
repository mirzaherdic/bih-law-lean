#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the three Kanton Sarajevo rulebooks on higher education of ks_higher_education.py (MH-3175):
the registers (46/23), accreditation (48/23) and academic titles (46/23, 3/24, 41/24).

  python3 scripts/corpus/ks_higher_education_rulebooks_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script: '@ <act>' starts an act, '+ <condition>' gives
the act's following norms that last condition. One line per norm: cite | modality | addressee | action, then in any order c: conditions |
v: values | q: quote | r: refs. `cite` and quotes as in misdemeanour_bylaws_norms.py, and the quote '^' is the provision's first line. A modality
with '*' also writes a `covered` record: the action names every item of the list (its quote is '^' unless given). The norm of an item that holds
a numbered list of its own (registers čl. 21 to 23 st. 3 c)) is on the paragraph. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3175"
WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo za nauku, visoko obrazovanje i mlade Kantona Sarajevo)", "MR": "minister",
    "GOV": "government (Vlada Kantona Sarajevo)", "ASM": "Assembly (Skupština Kantona Sarajevo)",
    "COU": "council (Savjet ministarstva za visoko obrazovanje Kantona Sarajevo)", "FO": "founder (osnivač)",
    "HEI": "higher education institution (visokoškolska ustanova)", "HEM": "higher education institution or member unit (visokoškolska ustanova/članica)",
    "SEN": "higher education institution (senate; senat)", "EC": "expert commission (ekspertna komisija)",
    "ECM": "expert commission member (ekspertna komisija)", "RC": "registrar commission (Komisija matičara)",
    "PC": "professional commission (stručna komisija)", "REG": "Register of higher education institutions (Registar visokoškolskih ustanova)",
    "RSP": "Register of study programmes (Registar studijskih programa)",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta, HEA)",
    "KO": "accreditation commission (Komisija stručnjaka)", "KOM": "accreditation commission member (Komisija stručnjaka)",
    "REV": "reviewer (recenzent)", "LIST": "List of academic titles (Spisak)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "HEL": "Zakon o visokom obrazovanju (KS, 36/22)",
         "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def quote(entry: dict, article: str, choice: str) -> str:
    if choice != "^":
        return writer.quote(entry, article, choice)
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    return re.sub(r"^(\(\d+\)|[a-z]\)|\d+\)) ", "", text.split("\n")[0])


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
        key, mod, who, *rest = [x.strip() for x in line.split(" | ")]
        article = writer.cite(key)
        action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        choice = extra.get("q", "^" if mod.endswith("*") else "")
        norms[act].append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, expand(who)), "action": expand(action),
            "conditions": listed(extra.get("c", "")) + ([always] if always else []),
            "values": {k: writer.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")), "quote": quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, choice)})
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
