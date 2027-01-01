#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Bosansko-podrinjski kanton pedagogical standards for preschool education
(9/10, 12/14, 4/18, 1/22; the text: bpk_standards.py) (MH-3184).

  python3 scripts/corpus/bpk_preschool_standards_norms.py

The norms are written by hand, after reading each part, in the .txt file next to this script: '+ <condition>' gives the following norms
that last condition ('+' alone ends it). One line per norm: cite | modality | addressee | action, then in any order c: conditions |
v: values | q: quote | r: refs | p: paragraph. `cite` is 'XII.5' (čl. XII st. 5) or 'V.4.a'; p: names, for a paragraph no `st.` reaches
(čl. V, whose headings are numbered too), its position, and the norm is then on the article. The quote: empty, the whole provision
(up to 400 characters); '^', its first line; '~word', its line that starts with the word; 'a...b', from a to b; pieces are joined by
' … '. A modality with '*' also writes a `covered` record: the action names every item of the list (its quote is '^' unless given).
'= cite | note' records a provision as covered by all its norms, '! cite | note' as holding no norm. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3184"
ACT = "canton-bosansko-podrinjski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje"
WHO = {
    "PI": "preschool institution", "ANY": "any person", "CH": "child", "PA": "parent", "MR": "minister",
    "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport BPK)",
    "FO": "founder (osnivač) of a preschool institution", "ED": "educator (odgajatelj)",
    "MED": "preschool institution employee (medical worker; medicinski radnik)",
    "AS": "professional associate (stručni saradnik)", "PED": "professional associate (pedagogue; pedagog)",
    "PSY": "professional associate (psychologist; psiholog)", "SOC": "professional associate (social worker; socijalni radnik)",
    "DEF": "professional associate (defectologist/rehabilitator; defektolog/rehabilitator)",
    "ASI": "professional associate (assistant in the educational process; asistent u odgojno-obrazovnom radu)",
    "CO": "preschool institution (coordinator; koordinator)", "SEC": "preschool institution (secretary; tajnik)",
    "GEN": "preschool institution (associate for general affairs and the Compulsory Programme; suradnik za opće poslove i provedbu Obveznog programa)",
    "CLE": "preschool institution employee (cleaner; radnik na održavanju čistoće i higijene)",
    "PC": "preschool institution (parents' council; vijeće roditelja)",
}
SHORT = {
    "R12": "as replaced by 12/14 (in force on adoption, 28. 8. 2014)", "M12": "as amended by 12/14 (in force on adoption, 28. 8. 2014)",
    "I12": "inserted by 12/14 (in force on adoption, 28. 8. 2014)", "R18": "as replaced by 4/18 (in force on adoption, 20. 3. 2018)",
    "M22": "as amended by 1/22 (in force on adoption, 31. 12. 2021)", "I22": "inserted by 1/22 (in force on adoption, 31. 12. 2021)",
    "R22": "as replaced by 1/22 (in force on adoption, 31. 12. 2021)", "PASSIVE": "the text names no actor (passive)",
    "ZPO": "Zakon o predškolskom odgoju i obrazovanju (BPK)",
    "OZPO": "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def placed(position: str) -> str:
    return f"paragraph {position} of the part by position, which no printed number names"


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else writer.value(text)


def quote(text: str, choice: str, where: str) -> str:
    lines, flat, out = text.strip().split("\n"), check_norms.norm_ws(text), []
    if not choice:
        if len(flat) > 400:
            sys.exit(f"{where}: long provision, choose the quote")
        return flat
    for piece in choice.split(" … "):
        if piece == "^":
            out.append(lines[0])
        elif piece.startswith("~"):
            found = [x for x in (line.lstrip("| ") for line in lines) if x.startswith(piece[1:])]
            if len(found) != 1:
                sys.exit(f"{where}: {len(found)} lines start with {piece[1:]}")
            out.append(re.sub(r"( \| [123 ]+)+$", "", found[0]))
        else:
            out.append(writer.pick(flat, piece, where))
    return " … ".join(out)


def main() -> int:
    folder = writer.CORPUS / ACT
    entries = {e["article"]: e["paragraphs"] for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen, always = [], [], {}, ""
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.startswith("+"):
            always = line[1:].strip()
            continue
        if line[0] in "=!":
            key, note = line[1:].strip().split(" | ")
            head, _, position = key.partition(" ¶")
            article = writer.cite(head) + (f" ¶{position}" if position else "")
            record = {"provision": article, "status": "covered" if line[0] == "=" else "no_norm"}
            if line[0] == "=":
                record["norms"] = [n["id"] for n in norms if n["article"] == article or n["article"].startswith(article + " tač.")
                                   or position and n["article"] == writer.cite(head) and n["conditions"][-1] == placed(position)]
            records.append({**record, "note": "Read: " + note, "issue": ISSUE})
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqrp"):
            sys.exit(f"wrong fields: {line}")
        article = writer.cite(key)
        paragraphs = entries[" ".join(article.split()[:2])]
        conditions = listed(extra.get("c", "")) + ([expand(always)] if always else [])
        if "p" in extra:
            text = paragraphs[int(extra["p"]) - 1]
            conditions.append(placed(extra["p"]))
        else:
            text, problem = check_norms.provision(paragraphs, check_norms.ARTICLE.fullmatch(article))
            if problem:
                sys.exit(f"{article}: {problem}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{ACT}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": conditions,
            "values": {k: value(v) for k, v in (x.split("=", 1) for x in extra.get("v", "").split(", ") if x)},
            "refs": listed(extra.get("r", "")), "quote": quote(text, extra.get("q", "^" if mod.endswith("*") else ""), f"{article}: {action[:40]}")})
        if mod.endswith("*"):
            records.append({"provision": article + (f" ¶{extra['p']}" if "p" in extra else ""), "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
