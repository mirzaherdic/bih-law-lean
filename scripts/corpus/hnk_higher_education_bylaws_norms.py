#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the seven HNK bylaws on higher education, scholarships and the inspectors' card of
hnk_higher_education_bylaws.py (MH-3508).

  python3 scripts/corpus/hnk_higher_education_bylaws_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script: '@ <act>' starts an act. One line
per norm: cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs. `cite` is '4.1.a' (čl. 4
st. 1 tač. a), '7' (čl. 7, an article of one paragraph), '7..a' (its tač. a), 'II.2' (point II of the decision), 'F:broj 1' (Obrazac broj 1),
'F:' (Obrazac), 'F:broj 4 napomena' (a unit of a form check_norms.py reads as a table). Conditions and refs are separated by ';'. The quote: none, the whole provision; '^', its first line; '=3', its third line
without the list mark; '#3-5', those paragraphs of a form; 'a...b', from the words a to the words b; pieces are joined by ' … '. A modality
with '*' also writes a `covered` record: the action names every item of the list (its quote is '^' unless given). Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3508"
CANTON = "canton-hercegovacko-neretvanski/"
WHO = {
    "RB": "this Rulebook", "DE": "this Decree", "DC": "this Decision",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)", "MR": "minister", "GOV": "government (Vlada Kantona)",
    "CAN": "canton (Kanton; its budget)", "FO": "founder (osnivač)",
    "HEI": "higher education institution (visokoškolska ustanova)", "HEA": "higher education institution (accredited)",
    "SEN": "higher education institution (senate; senat)", "UNI": "university (univerzitet)", "COL": "college (visoka škola)",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta, HEA)",
    "KO": "accreditation commission (Komisija stručnjaka)", "KOM": "accreditation commission member (Komisija stručnjaka)",
    "KOP": "accreditation commission (president; predsjednik Komisije stručnjaka)",
    "KOS": "accreditation commission (secretary; sekretar Komisije stručnjaka)", "ACC": "accreditation (akreditacija)",
    "RC": "registrar commission (komisija matičara)", "RCM": "registrar commission member (komisija matičara)",
    "REG": "Register of higher education institutions (Registar visokoškolskih ustanova)",
    "REO": "authorised official keeping the Register (ovlaštena osoba)",
    "ST": "student", "STF": "student (full-time; redovni student)", "SH": "student (scholarship holder; korisnik stipendije)",
    "CA": "candidate for a scholarship (kandidat)", "SC": "scholarship commission (komisija)",
    "INS": "educational inspector (prosvjetni inspektor and glavni prosvjetni inspektor)", "CARD": "inspector's card (iskaznica)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "HEL": "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
         "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini", "INL": "Zakon o prosvjetnoj inspekciji",
         "STD": "Uredba o kriterijima, standardima i normativima u visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
         "ADDED": "inserted by 8/24 (in force 2024-05-15)"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else int(text) if text.isdigit() else text


def cite(key: str) -> tuple[str, str]:
    """The provision and the last part of its id."""
    if key.startswith("F:"):
        article = f"Obrazac {key[2:]}".strip()
        return article, check_norms.annex_id(check_norms.ANNEX.fullmatch(article))
    return writer.cite(key), writer.ident(key)


def quote(entry: dict, article: str, choice: str) -> str:
    if choice != "^" and not choice.startswith("="):
        return writer.quote(entry, article, choice)
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    lines = text.strip("\n").split("\n")
    picked = [lines[int(c.strip("= ")) - 1] for c in ("=1" if choice == "^" else choice).split(" … ")]
    return " … ".join(re.sub(r"^(\(\d+\)|[a-z]\)|-|•|\d+\.(?:\d+\.)?) ?", "", line) for line in picked)


def main() -> int:
    norms, records, entries, seen, act = {}, {}, {}, {}, ""
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.startswith("@ "):
            act, seen = CANTON + line[2:].strip(), {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e for e in map(json.loads, rows)}
            norms[act], records[act] = [], []
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        article, ident = cite(key)
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{ident}" + (f".{count}" if count > 1 else "")
        choice = extra.get("q", "^" if mod.endswith("*") else "")
        entry = entries[check_norms.ANNEX.fullmatch(article)["name"] if key.startswith("F:") else article.split(" st. ")[0].split(" tač. ")[0]]
        norms[act].append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": listed(extra.get("c", "")),
            "values": {k: value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")), "quote": quote(entry, article, choice)})
        if mod.endswith("*"):
            records[act].append({"provision": article, "status": "covered", "norms": [ident],
                                 "note": f"Read in {ISSUE}: the action names every item of the list.", "issue": ISSUE})
    for name, lines in norms.items():
        for file, rows in (("norms", lines), ("coverage", records[name])):
            if rows:
                (writer.CORPUS / name / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
        print(name, len(lines), "norms,", len(records[name]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
