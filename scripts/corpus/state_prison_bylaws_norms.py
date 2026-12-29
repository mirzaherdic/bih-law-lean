#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three state prison bylaws: discipline (22/23, 50/23), classification (28/21), security service and force (28/21, 85/26) (MH-2957).

  python3 scripts/corpus/state_prison_bylaws_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script, in the format of
state_criminal_sanctions_norms.py: '@ <act>' starts an act, then cite | modality | addressee | action | conditions | values | quote |
further refs. `cite` is '9.1.a' (čl. 9 st. 1 tač. a), '2..a' (čl. 2 tač. a) or 'F7' (Obrazac broj 7), 'F9.t3' (its row 3.),
'F9.n@2' (its second line over the table's width; form 9 is read as a table annex, so every row and line needs a norm); a leading '*' says that the norm
carries every list item of the unit and writes a `covered` record. Conditions, values, addressees and refs are separated by ';'. The
quote: empty, the whole provision; 'start', to the end of the line; 'start...end'; '#8-12', those paragraphs of a form; pieces are
joined by ' … '. The script adds from the quote the articles it cites, those of the Law ('člana 42. Zakona') with the Law's title.
It overwrites both files: run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from entity_free_zones_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
LAW = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
WHO = {
    "RB": "this Rulebook", "Z": "prison administration (zavod / uprava zavoda)", "U": "prison director (upravnik zavoda)",
    "O": "authorised prison officer (ovlašteni zavodski službenik)", "S": "prison staff (službenici zavoda)", "L": "prison doctor (ljekar zavoda)",
    "DP": "detainee (pritvorenik); convicted person (zatvorenik)", "D": "detainee (pritvorenik)", "P": "convicted person (zatvorenik)",
    "M": "Minister of Justice of BiH (ministar pravde BiH)", "MP": "Ministry of Justice of BiH (Ministarstvo pravde BiH)",
    "DC": "disciplinary commission (Komisija koju imenuje upravnik zavoda)", "PDC": "president of the disciplinary commission (predsjednik Komisije)",
    "E": "educator (vaspitač / odgajatelj)", "GE": "group educator (grupni odgajatelj)", "RS": "service keeping the prisoner register (služba za vođenje matične evidencije)",
    "PRO": "person submitting the proposal (podnosilac prijedloga)", "CO": "counsel (branilac / pravni zastupnik - advokat)",
    "JM": "convicted minor (osuđeni maloljetnik); person serving juvenile imprisonment (lice koje izdržava kaznu maloljetničkog zatvora)",
    "OP": "official conducting the action of the procedure (službeno lice koje rukovodi radnjom postupka)",
    "AT": "team of experts of the admission department (tim stručnjaka prijemnog odjeljenja)", "RT": "team for reclassification (tim za reklasifikaciju)",
    "TS": "treatment service (služba tretmana)", "AS": "assessor of the indicators of radicalisation (procjenitelj)",
    "HS": "head of the security service (načelnik službe osiguranja)", "SEC": "security service of the prison (služba osiguranja)",
    "SUP": "superior of the officer (nadređeni)", "SC": "shift commander (komandir smjene)", "ESC": "authorised prison officer escorting a person (ovlašteni zavodski službenik koji vrši sprovođenje)",
}


def law_refs(quote: str) -> list[str]:
    """The articles of the Law on execution the quote cites, with the Law's title."""
    out = []
    for m in re.finditer(r"(?:stava? \((\d+)\)[^.]{0,30}? )?(?:član\w*|čl\.) (\d+)\.?(?: i (\d+)\.?)? Zakona\b", quote):
        out += [f"{LAW} čl. {m[2]}" + (f" st. {m[1]}" if m[1] else "")] + ([f"{LAW} čl. {m[3]}"] if m[3] else [])
    return out or ([LAW] if re.search(r"\bZakonom\b(?! (?:Bosne|o))", quote) else [])


def own_refs(quote: str, own: str) -> list[str]:
    text = re.sub(r"(?:član\w*|čl\.) \d+\.?(?: i \d+\.?)? Zakona\b", "", quote)
    text = re.sub(r"\btač\w*\.? [\d., i]+stava \(\d+\)", "", text)
    return refs_of(text, own)


def number(text: str):
    return int(text) if text.isdigit() else float(text) if re.fullmatch(r"\d+\.\d+", text) else text


def form_quote(paragraphs: list[str], spec: str) -> str:
    if not spec:
        return " … ".join(paragraphs)
    spans = [x.strip("# ").partition("-") for x in spec.split(" … ")]
    return " … ".join(p for a, _, b in spans for p in paragraphs[int(a) - 1:int(b or a)])


def norm(name: str, acts: dict, line: str, seen: dict) -> tuple[dict, bool]:
    fields = [x.strip() for x in line.split("|")]
    if not 4 <= len(fields) <= 8:
        raise SystemExit(f"{len(fields)} fields: {line[:80]}")
    cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
    covered, cite = cite.startswith("*"), cite.lstrip("*")
    if cite.startswith("F"):
        form, _, unit = cite[1:].partition(".")
        entry = f"Obrazac broj {form}"
        article = entry + ("" if not unit else f" tač. {unit[1:]}" if unit[0] == "t" else f" napomena{unit[1:]}")
        match = check_norms.ANNEX.fullmatch(article)
        text, _, problem = check_norms.annex_provision(acts[entry], match)
        if problem:
            raise SystemExit(f"{cite}: {problem}")
        base, refs = f"{name}#{check_norms.annex_id(match)}", []
        quote = text if unit else form_quote(acts[entry], spec)
    else:
        n, st, item = (cite.split(".") + ["", ""])[:3]
        own, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1) ") or (st and not paragraphs[int(st) - 1].startswith(f"({st}) ")):
            raise SystemExit(f"{cite}: wrong paragraph")
        article = own + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        unit = paragraphs[int(st or 1) - 1]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\) ", "", " … ".join(cut(unit, s.strip(), cite) for s in spec.split(" … ")))
        refs = own_refs(quote, own)
        refs = [r for r in refs if r != article] + law_refs(quote)
    refs += [re.sub(r"^LAW\b", LAW, r.strip()) for r in more.split(";") if r.strip()]
    refs = list(dict.fromkeys(r for r in refs if not any(x.startswith(f"{r} st. ") or x.startswith((f"{r} čl. ", f"{r} tač. ")) for x in refs)))
    seen[base] = seen.get(base, 0) + 1
    return {"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": article, "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
            "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
            "values": {k: number(v) for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())},
            "refs": refs, "quote": quote}, covered


def main() -> int:
    rows, records, name, acts, seen = {}, {}, "", {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            name, seen = line[2:].strip(), {}
            acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(CORPUS / name / "articles.jsonl", encoding="utf8"))}
            rows[name], records[name] = [], []
        elif line and not line.startswith("#"):
            row, covered = norm(name, acts, line, seen)
            rows[name].append(row)
            if covered:
                records[name].append({"provision": row["article"], "status": "covered", "norms": [row["id"]],
                                      "note": "Read: the norm's action or conditions list every item.", "issue": "MH-2957"})
    failed = 0
    for name in rows:
        for kind, content in (("norms", rows[name]), ("coverage", records[name])):
            if content or kind == "norms":
                (CORPUS / name / f"{kind}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in content), encoding="utf8")
        problems = check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
        print(f"{name}: {len(rows[name])} norms, {len(records[name])} records", *(problems or ["check_norms: no problem"]), sep="\n")
        failed += bool(problems)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
