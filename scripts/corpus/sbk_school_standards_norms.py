#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three acts of Srednjobosanski kanton: the textbook standard, the criteria on redundant
teachers and the preschool standards (the texts: sbk_school_standards.py) (MH-3506).

  python3 scripts/corpus/sbk_school_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script: '@ <act>' starts an act, '+ <condition>'
gives the act's following norms that last condition ('+' alone ends it). One line per norm: cite | modality | addressee | action, then in
any order c: conditions | v: values | q: quote | r: refs. `cite` is '4.1.a' (čl. 4 st. 1 tač. a) or '2..a' (čl. 2 tač. a). The quote:
empty, the whole provision without its number (up to 600 characters); '^', its first line; '~word', its line that starts with the word
(after '- '); 'a...b', from a to b; pieces are joined by ' … '. A modality with '*' also writes a `covered` record: the action names every
item of the list (its quote is '^' unless given). '= cite | note' records a provision as covered by all its norms, '! cite | note' as
holding no norm. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3506"
WHO = {
    "ANY": "any person", "TB": "textbook (udžbenik)", "ETB": "textbook (electronic textbook or electronic part; elektronski udžbenik / elektronski dio)",
    "PTB": "textbook (printed; štampani udžbenik)", "MR": "minister (ministar)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, mladih, kulture i sporta)",
    "EC": "expert commission (stručna komisija)", "ECM": "expert commission (member; član stručne komisije)",
    "PAR": "educational partners (obrazovni partneri)", "COU": "council (zajedničko vijeće)", "SUB": "applicant for textbook assessment (podnosilac prijave)",
    "S": "school", "SD": "school (director; direktor)", "SB": "school (governing board; upravni odbor)",
    "SC": "school (commission on redundancy; komisija škole)", "T": "teacher (nastavnik)",
    "TR": "teacher (redundant; tehnološki višak)", "TS": "teacher (short of part of the full teaching norm; bez dijela nastavne norme)",
    "TP": "teacher (with a right of priority; s pravom prioriteta)", "TA": "teacher (applicant in a competition; podnosilac prijave)",
    "RL": "ranking list (rang-lista)", "PI": "preschool institution (predškolska ustanova)",
    "PD": "preschool institution (director; direktor)", "PS": "these Pedagogical Standards (Pedagoški standardi)",
    "CR": "these Criteria and Procedures (Kriteriji i procedure)", "RB": "this Rulebook (Pravilnik)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "R26": "as replaced by 4/26 (in force on adoption, 17. 2. 2026)",
    "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi", "ZPO": "Zakon o predškolskom odgoju i obrazovanju (11/01)",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else writer.value(text)


def quote(text: str, choice: str, where: str) -> str:
    lines, flat, out = text.strip().split("\n"), check_norms.norm_ws(text), []
    if not choice:
        if len(flat) > 600:
            sys.exit(f"{where}: long provision, choose the quote")
        return re.sub(r"^(\(\d+\)|[a-z]\)) ", "", flat)
    for piece in choice.split(" … "):
        if piece == "^":
            out.append(re.sub(r"^(\(\d+\)|[a-z]\)) ", "", lines[0]))
        elif piece.startswith("~"):
            found = [x for x in (re.sub(r"^- ", "", line) for line in lines) if x.startswith(piece[1:])]
            if len(found) != 1:
                sys.exit(f"{where}: {len(found)} lines start with {piece[1:]}")
            out.append(found[0])
        else:
            out.append(writer.pick(flat, piece, where))
    return " … ".join(out)


def read(source: Path) -> dict[str, tuple[list, list]]:
    acts, act, entries, seen, always = {}, "", {}, {}, ""
    for line in source.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.startswith("@ "):
            act, seen, always = line[2:].strip(), {}, ""
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e["paragraphs"] for e in map(json.loads, rows)}
            norms, records = acts[act] = ([], [])
            continue
        if line.startswith("+"):
            always = line[1:].strip()
            continue
        if line[0] in "=!":
            key, note = line[1:].strip().split(" | ")
            article = writer.cite(key)
            record = {"provision": article, "status": "covered" if line[0] == "=" else "no_norm"}
            if line[0] == "=":
                record["norms"] = [n["id"] for n in norms if n["article"] == article or n["article"].startswith(article + " tač.")]
            records.append({**record, "note": "Read: " + note, "issue": ISSUE})
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        article = writer.cite(key)
        text, problem = check_norms.provision(entries[" ".join(article.split()[:2])], check_norms.ARTICLE.fullmatch(article))
        if problem:
            sys.exit(f"{article}: {problem}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": listed(extra.get("c", "")) + listed(always),
            "values": {k: value(v) for k, v in (x.split("=", 1) for x in extra.get("v", "").split(", ") if x)},
            "refs": listed(extra.get("r", "")), "quote": quote(text, extra.get("q", "^" if mod.endswith("*") else ""), f"{article}: {action[:40]}")})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident], "note": "Read: the action names every item of the list.", "issue": ISSUE})
    return acts


def main(source: Path = Path(__file__).with_suffix(".txt")) -> int:
    for act, written in read(source).items():
        for file, rows in zip(("norms", "coverage"), written):
            path = writer.CORPUS / act / f"{file}.jsonl"
            if rows:
                path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
            else:
                path.unlink(missing_ok=True)
        print(act, len(written[0]), "norms,", len(written[1]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
