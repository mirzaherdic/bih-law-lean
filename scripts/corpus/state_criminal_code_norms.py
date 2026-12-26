#!/usr/bin/env python3
"""Writes norms.jsonl of the state criminal code (state_criminal_code.py; MH-2313).

  python3 scripts/corpus/state_criminal_code_norms.py

The norms are written by hand, after reading each article, in state_criminal_code_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '14.2.a' (čl. 14 st. 2 tač. a; in an
article of one paragraph '13.a' is the item), by the printed number of the paragraph. A quote left out is the whole provision;
'a...b' runs from the words a to the words b of it, 'a' alone to the end of its line. This script expands the addressee codes,
adds the provisions the quote cites, and reads the penalty and the amount ('prelazi 10.000 KM') from the text itself: for every
prohibition of the special part (čl. 145 on) whose addressee is not the court or the prosecutor, and for a norm with '@' among its
values. 'Kaznom iz stava (1)' takes the penalty of that paragraph. Run it again after a rebuild of the text: it overwrites the file.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

SLUG = "krivicni-zakon-bosne-i-hercegovine"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "LAW": "this Law", "ANY": "any person", "C": "court (sud)", "P": "prosecutor (tužitelj)",
    "JU": "juvenile judge (sudija za maloljetnike)", "JJ": "prosecutor (tužitelj) or juvenile judge (sudija za maloljetnike)",
    "LEG": "legislator (organ ovlašten za propisivanje krivičnih djela)", "PA": "prison administration (ustanova za izdržavanje kazne)",
    "CP": "convicted person (osuđeni)", "CM": "convicted minor (osuđeni maloljetnik)", "IP": "injured party (oštećeni)",
    "REC": "body keeping the criminal record (kaznena evidencija)", "AUTH": "any authority applying a conviction",
    "ACC": "accused (optuženi)", "CRED": "creditors (povjerioci)", "EXE": "authority executing the sanction",
    "M": "Ministry of Justice of BiH (Ministarstvo pravde BiH)", "PSBIH": "Parliamentary Assembly of BiH (Parlamentarna skupština BiH)",
    "PBIH": "Presidency of BiH (Predsjedništvo BiH)", "DC": "disciplinary centre for minors (disciplinski centar za maloljetnike)",
    "SW": "social welfare body (nadležni organ socijalne zaštite)", "CIT": "citizen of BiH (građanin BiH)",
    "OFF": "official or responsible person in the institutions of BiH (službena ili odgovorna osoba)",
    "OFFF": "official or responsible person in the institutions of BiH, a foreign official, international official, arbitrator or lay judge "
            "included (službena ili odgovorna osoba)",
    "OFFM": "official or responsible person in the institutions of BiH or military person (službeno, odgovorno ili vojno lice)",
    "OFS": "official in the institutions of BiH (službena osoba)", "OFO": "official (službeno lice)",
    "OFSX": "official in the institutions of BiH, or another person acting in that capacity or at the order, instigation or with the consent "
            "of such an official (službeno lice)",
    "OFALL": "official in an institution of BiH, an entity, Brčko District, a canton, city, municipality or body of local self-government, or "
             "responsible person (službena ili odgovorna osoba)",
    "AUS": "person authorised by the Law on Protection of Secret Data to classify the data or access data of that degree",
    "MIL": "military person (vojno lice)", "MCO": "military commander (vojni starješina)",
    "STORE": "person in charge of a store of combat means, weapons or military equipment", "WIT": "witness, expert witness, translator or interpreter",
}
# printed slips: 'člana 1. ovog zakona' for st. 1; čl. 246b has one paragraph without a number
WRONG_REFS = {("193.4", "čl. 1"), ("246p.3", "čl. 246b st. 1")}
SEP = r"(?:, i |, |,| i | ili | do )"
NUMS = rf"\(?\d+[a-z]?\)?\.?(?:{SEP}(?:od )?\(?\d+[a-z]?\)?\.?)*"
LETTERS = rf"[a-z]\)(?:{SEP}[a-z]\))*"
CITED = re.compile(rf"\b(?:čl\.|član\w*):? (?:od )?(?P<art>{NUMS})(?:(?: [A-ZČĆŠĐŽ][^,;()]*)?,? (?:st\.|stav\w*) (?P<sts>{NUMS}))?(?:,? (?:tač\.|tačk\w*) (?P<tacs>{LETTERS}))?"
                   rf"|\b(?:st\.|stav\w*) (?:od )?(?P<own>{NUMS})(?:,? (?:tač\.|tačk\w*) (?P<otacs>{LETTERS}))?")
FOREIGN = re.compile(r"^[ ,]*(?:Zakon|Ustav|Konvencij)")
NUMBER = {"jedne": 1, "jednu": 1, "dvije": 2, "tri": 3, "pet": 5, "šest": 6, "osam": 8, "deset": 10, "dvanaest": 12, "petnaest": 15}
PENALTY = re.compile(r"kazn(?:om|u) zatvora (?:u trajanju )?(?:od (?P<lo>\w+)(?: (?P<lu>godin|mjesec)\w*)? do (?P<hi>\w+) (?P<hu>godin|mjesec)"
                     r"|(?:od )?najmanje (?P<min>\w+) (?P<mu>godin|mjesec)|do (?P<max>\w+) (?P<xu>godin|mjesec)|od (?P<fix>\w+) godin)", re.I)
UNIT = {"godin": "years", "mjesec": "months"}


def expand(text: str) -> list[str]:
    """'1. do 3.' -> 1, 2, 3; '171., 172. i 194a' -> each."""
    out: list[str] = []
    for join, n in re.findall(r"( do )?(?:od )?\(?(\d+[a-z]?|[a-z](?=\)))", text):
        if join and out:
            a, b = out[-1], n
            out += [str(i) for i in range(int(a) + 1, int(b))] if a.isdigit() else [chr(i) for i in range(ord(a) + 1, ord(b))]
        out.append(n)
    return out


def refs_of(text: str, article: str) -> list[str]:
    text = re.sub(r"\s*\((?!\d+\)|[a-z]\)|član)[^()]*\)", "", text)              # titles: 'člana 53. (Sticaj krivičnih djela)'
    text = re.sub(r"\b(\d+)(?:\.| )([a-z])\b(?!\))(?=[. ,;(]|$)(?! \d)", lambda m: m[1] + m[2] if m[1] in ("194", "202", "246") else m[0], text)
    text = re.sub(r"(\d[a-z]?\.?)(,?) ovog zakona(?=,| ili)", r"\1\2", text)
    out = []
    for m in CITED.finditer(text):
        if FOREIGN.match(text[m.end():]):
            continue
        if m["own"]:
            arts, sts, tacs = [article[4:]], expand(m["own"]), expand(m["otacs"] or "")
        else:
            arts, sts, tacs = expand(m["art"]), expand(m["sts"] or ""), expand(m["tacs"] or "")
        if len(arts) > 1 or not sts:
            out += [f"čl. {n}" for n in arts[:-1]] + ([f"čl. {arts[-1]} st. {s}" for s in sts] or [f"čl. {arts[-1]}"] if not tacs or sts
                                                      else [f"čl. {arts[-1]} tač. {t}" for t in tacs])
        elif len(sts) > 1 or not tacs:
            out += [f"čl. {arts[0]} st. {s}" for s in sts]
        else:
            out += [f"čl. {arts[0]} st. {sts[0]} tač. {t}" for t in tacs]
    return list(dict.fromkeys(out))


def cut(unit: str, spec: str, where: str) -> str:
    if not spec:
        return unit
    a, b = (re.split(r"\.\.\.(?!\.)", spec, maxsplit=1) + [""])[:2]
    if a not in unit:
        raise SystemExit(f"{where}: {a!r} not in the provision")
    start = unit.index(a)
    if not b:
        return unit[start:].split("\n")[0]
    end = unit.find(b, start + len(a))
    if end < 0:
        raise SystemExit(f"{where}: {b!r} not after {a!r}")
    return unit[start:end + len(b)]


def penalty(text: str, paragraphs: dict[str, str], where: str) -> dict:
    ref = re.search(r"kaznom iz stava \(?(\d+)\)?", text, re.I)
    if ref:
        return penalty(paragraphs[ref[1]], paragraphs, where)
    found = list(PENALTY.finditer(text))
    if not found:
        raise SystemExit(f"{where}: no penalty read")
    if len({m[0].lower() for m in found}) > 1:
        raise SystemExit(f"{where}: several penalties: {[m[0] for m in found]}")
    m, val = found[0], {}
    if m["lo"]:
        val[f"prison_min_{UNIT[m['lu'] or m['hu']]}"] = NUMBER[m["lo"]]
        val[f"prison_max_{UNIT[m['hu']]}"] = NUMBER[m["hi"]]
    elif m["min"]:
        val[f"prison_min_{UNIT[m['mu']]}"] = NUMBER[m["min"]]
    elif m["max"]:
        val[f"prison_max_{UNIT[m['xu']]}"] = NUMBER[m["max"]]
    else:
        val["prison_years"] = NUMBER[m["fix"]]
    if re.search(r"ili (?:kaznom )?dugotrajn\w+ zatvor", text):
        val["long_term_prison"] = "alternative"
    if re.search(r"novčanom kaznom ili", text, re.I):
        val["fine"] = "alternative"
    elif re.search(r"i novčanom kaznom|novčanom kaznom i ", text, re.I):
        val["fine"] = "cumulative"
    return val


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in (HERE / "state_criminal_code_norms.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        cite, mod, addr, action, conds, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        parts = cite.split(".")
        article = f"čl. {parts[0]}"
        numbered = {m[1]: p for p in acts[article] if (m := re.match(r"\((\d+)\) ", p))}
        st = parts[1] if len(parts) > 1 and parts[1].isdigit() else None
        tac = parts[-1] if len(parts) > 1 and not parts[-1].isdigit() else None
        if numbered and not st or st and st not in numbered:
            raise SystemExit(f"{cite}: no such paragraph")
        unit = paragraph = numbered[st] if st else acts[article][0]
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"state/{SLUG}#cl-{parts[0]}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        if tac:
            m = check_norms.list_item_match(paragraph, tac)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            unit = re.split(r"\n(?=[a-z]\) )", paragraph[m.start():].lstrip("\n"))[0]
            unit = re.sub(r"^[a-z]\) ", "", unit)
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        val: dict = {}
        offence = mod == "x" and int(re.match(r"\d+", parts[0])[0]) >= 145 and addr not in ("C", "P")
        pairs = [v.strip() for v in values.split(";") if v.strip()]
        if offence or "@" in pairs:
            val |= penalty(unit if PENALTY.search(unit) else paragraph, numbered, cite)
            amounts = set(re.findall(r"prelazi(?: iznos od)? (\d+(?:\.\d{3})*) KM", unit))
            if len(amounts) == 1:
                val["threshold_km"] = int(amounts.pop().replace(".", ""))
        for pair in pairs:
            if pair != "@":
                k, _, v = pair.partition("=")
                val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        refs = [r for r in refs_of(quote, article) if r != key and (cite, r) not in WRONG_REFS]
        refs += [r.strip() for r in more.split(";") if r.strip() and r.strip() not in refs]
        for r in refs:
            m = re.match(r"(čl\. \w+)(?: st\. (\d+))?", r)
            if m[1] not in acts or m[2] and not any(p.startswith(f"({m[2]}) ") for p in acts[m[1]]):
                raise SystemExit(f"{cite}: ref {r} is no provision of the act")
        who = "; ".join(WHO.get(p.strip(), p.strip()) for p in addr.split(";"))
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod], "addressee": who,
                      "action": action, "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val, "refs": refs, "quote": quote})
    with open(FOLDER / "norms.jsonl", "w", encoding="utf8") as out:
        for row in norms:
            out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{SLUG}: {len(norms)} norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
