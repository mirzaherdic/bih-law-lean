#!/usr/bin/env python3
"""Writes norms.jsonl of four Kanton Sarajevo rulebooks on pupils: discipline, records of behaviour, discrimination and
inclusive education (ks_school_bylaws.py; MH-3177).

  python3 scripts/corpus/ks_pupils_rulebooks_norms.py

The norms are written by hand, after reading each article, annex and form, in ks_pupils_rulebooks_norms/<act>.txt. One line per norm:
cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs, each split at ';'.
`cite` is '7/3' (čl. 7 st. 3), '7/3/b' (čl. 7 st. 3 tač. b), '5//a' (čl. 5 tač. a), or an annex by its name ('Prilog 1', 'Obrazac 3a').
'%N | text' is the N-th paragraph of Prilog 2, a described indicator; '=3d' writes the norms of Obrazac 3d, whose rows and lines each need
one. Quotes as in recognition_treaties_norms.py: empty, the
whole provision without its number; '^', its first line; '#2', a sentence; 'a...b', from the words a to the words b; else those words.
A provision an amending rulebook changed gets a last condition that says so (AMENDED). Run it again after a rebuild of the texts.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from recognition_treaties_norms import MODALITY, SENTENCE, cite, split, value  # noqa: E402

ORDER = "canton-sarajevo"
ACTS = {
    "discipline": "pravilnik-o-izricanju-odgojno-disciplinskih-mjera-u-osnovnim-i-srednjim-skolama",
    "records": "pravilnik-o-vodjenju-evidencije-o-neprihvatljivim-oblicima-ponasanja-i-ili-drugim-faktorima-koji-mogu-ugroziti-najbolji-"
               "interes-ucenika-i-zastiti-ucenika",
    "discrimination": "pravilnik-o-prepoznavanju-prevenciji-i-zastiti-od-diskriminacije-u-osnovnim-i-srednjim-skolama",
    "inclusion": "pravilnik-o-inkluzivnom-obrazovanju",
}
OF_15_25 = "as amended by 15/25 (in force 18. 4. 2025)"
AMENDED = {
    "discipline": {**dict.fromkeys(["6/3", "6/4", "6/8", "6/10", "6/11", "7/4", "9/2"], OF_15_25),
                   **{f"11/{n}": "as replaced by 51/24 (in force 27. 12. 2024)" for n in range(1, 7)}},
    "records": dict.fromkeys(["Prilog 1", "Prilog 2"], "as replaced by 3/25"),
    "inclusion": dict.fromkeys(["31/2", "31/3"], "as replaced by 14/26 (in force 10. 4. 2026)"),
}
MST = "Mobile Professional Team (Mobilni stručni tim)"
WHO = {
    "RB": "this rulebook", "S": "school", "PRI": "school (primary; osnovna škola)", "SEC": "school (secondary; srednja škola)",
    "IN": "institution (odgojno-obrazovna ustanova)", "PRE": "preschool institution", "DIR": "school (director; direktor)",
    "SB": "school (school board; školski odbor)", "TC": "school (teachers' council; nastavničko vijeće)",
    "CC": "school (class council; odjeljensko vijeće)", "PS": "school (professional service; stručna služba škole)",
    "STI": "school (Professional Team for Inclusion; Stručni tim za inkluziju)",
    "KO": "school (coordinator of the Professional Team for Inclusion; koordinator Stručnog tima za inkluziju)",
    "WB": "school (working body for a case of discrimination; radno tijelo)", "CT": "teacher (class teacher; razrednik)",
    "T": "teacher (nastavnik)", "PA": "professional associate (stručni saradnik)",
    "PSY": "professional associate (pedagogue or psychologist; pedagog ili psiholog)", "AST": "teaching assistant (asistent u nastavi)",
    "ASTB": "assistant in the hospital school (asistent u školi u bolnici)", "SE": "school employee (radnik škole)", "P": "pupil",
    "PD": "pupil (with difficulties in development; učenik sa teškoćama)", "PAR": "parent", "P0": "any person",
    "PART": "participant in education (učesnik u procesu odgoja i obrazovanja)",
    "VIC": "person or group of persons exposed to discrimination", "OMB": "Ombudsman of BiH (Ombudsmen za ljudska prava BiH)",
    "MIN": "ministry (Ministarstvo za odgoj i obrazovanje Kantona Sarajevo)",
    "INS": "pedagogical institute (Institut za razvoj preduniverzitetskog obrazovanja Kantona Sarajevo)",
    "INSP": "Cantonal Administration for Inspection Affairs (Kantonalna uprava za inspekcijske poslove)",
    "CEN": "centre (Centar: public institution for pupils with difficulties in development and pupils with disabilities)",
    "CDIR": "centre (director; direktor)", "MST": MST, "MPSY": f"{MST}: psychologist (psiholog)",
    "MDEF": f"{MST}: educator-rehabilitator (edukator-rehabilitator/defektolog)", "MLOG": f"{MST}: speech therapist (logoped)",
    "MSTC": "Mobile Professional Team of the centres (Mobilni stručni tim centara)",
    "KOC": "coordinator of the Mobile Professional Team of the centres (koordinator Mobilnog stručnog tima centara)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "GROUND": "because of a personal characteristic or affiliation (lično svojstvo ili pripadnost)",
    "REPRISAL": "because the person seeks or intends to seek protection from discrimination, or offers or intends to offer evidence of it",
    "ZOO": "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo", "ZZD": "Zakon o zabrani diskriminacije",
    "ZZLP": "Zakon o zaštiti ličnih podataka (49/06, 76/11, 89/11)",
    "PEV": "Pravilnik o vođenju evidencije o neprihvatljivim oblicima ponašanja i/ili drugim faktorima koji mogu ugroziti najbolji interes "
           "učenika i zaštiti učenika",
    "PPM": "Pravilnik o provođenju mjera odgojno-obrazovne podrške i stručnog tretmana učenika",
    "PIM": "Pravilnik o izricanju odgojno-disciplinskih mjera u osnovnim i srednjim školama",
    "PSN": "Pedagoški standardi i normativi za odgoj i obrazovanje u osnovnoj i srednjoj školi (3/25, 29/25)",
    "POC": "Pravilnik o praćenju, vrednovanju i ocjenjivanju učenika osnovnih i srednjih škola u Kantonu Sarajevo (24/18, 13/20)",
    "PPD": "Pravilnik o vođenju pedagoške dokumentacije i evidencije u osnovnoj školi (46/18, 3/20, 25/21, 34/23, 33/24)",
}
ITP_FORM = "form (Obrazac 3d, Individualni tranzicijski program)"
ITP = {   # the lines and rows of Obrazac 3d: provision, modality, addressee, action, paragraph
    "napomena": ("d", ITP_FORM, "names the school; the rows after it the pupil, grade and class, age, address, and the parents' names, telephone and address"),
    "napomena@2": ("d", ITP_FORM, "part I, pedagogical profile: abilities, characteristics, interests and needs, and recognised positive characteristics"),
    "napomena@3": ("d", ITP_FORM, "part II, evaluation: evaluation of achievement and the support given"),
    "napomena@4": ("d", ITP_FORM, "part III: career guidance and counselling of the pupil"),
    "napomena@5": ("d", ITP_FORM, "gives recommendations for further schooling on the basis of the pedagogical profile, each with a school and an occupation or elective area"),
    "tač. 1": ("d", ITP_FORM, "first recommendation: school and occupation or elective area"),
    "tač. 2": ("d", ITP_FORM, "second recommendation: school and occupation or elective area"),
    "tač. 3": ("d", ITP_FORM, "third recommendation: school and occupation or elective area"),
    "napomena@6": ("o", "KO", "fills in the recommendations for further schooling only for the final grade of primary school"),
    "napomena@7": ("d", ITP_FORM, "part IV, recommendations for the transition: adaptations and strategies needed"),
    "napomena@8": ("o", "T; CT", "signs the form (teacher or class teacher)"),
    "napomena@9": ("o", "KO", "signs the form"),
    "napomena@10": ("o", "DIR", "signs the form"),
}


def words(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [words(x.strip()) for x in text.split(";") if x.strip()]


def name_of(key: str) -> str:
    return cite(key) if key[0].isdigit() else key


def quote(entry: dict, key: str, choice: str) -> str:
    pars = entry["paragraphs"]
    if not key[0].isdigit():
        text = "\n".join(pars)
    else:
        _, st, item = split(key)
        if not st and len(pars) > 1:
            sys.exit(f"{key}: cite the paragraph")
        text = check_norms.paragraph(pars, st) if st else pars[0]
        text = check_norms.list_item(text, item) if item and text else text
        if not text:
            sys.exit(f"{key}: no such provision")
        text = re.sub(r"^(\(\d+\)|[a-z]\)) ", "", text.strip())
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if re.fullmatch(r"#\d", choice):
        return SENTENCE.split(text)[int(choice[1:]) - 1]
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def record(slug: str, article: str, ident: str, mod: str, who: str, action: str, conditions: list[str], values: dict, refs: list[str], text: str) -> dict:
    return {"id": f"{ORDER}/{slug}#{ident}", "article": article, "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action, "conditions": conditions,
            "values": values, "refs": refs, "quote": text}


def ident_of(key: str) -> str:
    if not key[0].isdigit():
        return check_norms.annex_id(check_norms.ANNEX.fullmatch(key))
    art, st, item = split(key)
    return f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")


def transition_form(slug: str, entry: dict) -> list[dict]:
    out = []
    units = dict(check_norms.annex_units(entry["paragraphs"]))
    if set(units) != set(ITP):
        sys.exit(f"Obrazac 3d: {sorted(set(units) ^ set(ITP))}")
    for unit in units:
        mod, who, action = ITP[unit]
        name = f"Obrazac 3d {unit}"
        out.append(record(slug, name, ident_of(name), mod, who, action, [], {}, ["čl. 18"], entry["paragraphs"][units[unit]]))
    return out


def build(act: str, slug: str) -> list[dict]:
    folder = HERE.parents[1] / "corpus" / ORDER / slug
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, seen = [], {}
    for line in (HERE / "ks_pupils_rulebooks_norms" / f"{act}.txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line == "=3d":
            norms += transition_form(slug, entries["Obrazac 3d"])
            continue
        key, *rest = [x.strip() for x in line.split(" | ")]
        if key[0] == "%":
            number, text = int(key[1:]), entries["Prilog 2"]["paragraphs"][int(key[1:]) - 1]
            key, rest = "Prilog 2", ["d", "observed behaviour (primijećeno ponašanje)", f"(indicator {number - 2}) {rest[0]}", "r: Prilog 1"]
        else:
            text = None
        mod, who, action, *marked = rest
        extra = dict(x.split(": ", 1) for x in marked)
        if set(extra) - set("cvqr"):
            sys.exit(f"{act} {key}: unknown field in {line}")
        seen[key] = seen.get(key, 0) + 1
        entry = entries[name_of(key.split("/")[0])]
        conditions = listed(extra.get("c", ""))
        if key in AMENDED.get(act, {}):
            conditions.append(AMENDED[act][key])
        values = {k: value(v) for k, _, v in (p.strip().partition("=") for p in extra.get("v", "").split(";") if p.strip())}
        refs = [cite(r) if r[0].isdigit() else r for r in listed(extra.get("r", ""))]
        ident = ident_of(key) + (f".{seen[key]}" if seen[key] > 1 else "")
        norms.append(record(slug, name_of(key), ident, mod, who, action, conditions, values, refs, text or quote(entry, key, extra.get("q", ""))))
    return norms


def main() -> int:
    for act, slug in ACTS.items():
        norms = build(act, slug)
        path = HERE.parents[1] / "corpus" / ORDER / slug / "norms.jsonl"
        path.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in norms), encoding="utf-8")
        print(act, len(norms), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
