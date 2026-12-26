#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS Krivični zakonik (rs_criminal_code.py; MH-2314).

  python3 scripts/corpus/rs_criminal_code_norms.py [--check FILE]

The norms are written by hand, after reading each article, in rs_criminal_code_norms/<first>-<last>.txt, one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: article.paragraph.item ('124.1', '125.1.3', '208a.2'; '42..1' is čl. 42 tač. 1, an article without numbered
  paragraphs; '15' the whole article). Several norms on one provision are lines with the same cite. '*' before the cite: the
  norm's action or conditions hold every item of the list, and a `covered` record says so. '~ cite | why': the unit states nothing
  to extract, a `no_norm` record (a lead-in whose items have their own norms).
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: a code of WHO, or words.
- conditions are separated by ';', so are values ('k=v') and refs.
- values: '=' reads the penalty from the quote (penalty()), for an item without its own from the paragraph; '=2' takes the penalty of paragraph 2 of the article ('kaznom iz stava 2'),
  '=2.1' the first of that paragraph's norms where they differ; further 'k=v' after ';'. A quote that lays down more than
  one penalty is refused: write one norm per penalty, each with its part of the text as quote.
- quote: left out, the whole provision (an item's own text for an item); 'a...b' from the words a to the words b, 'a' alone to the
  end of its line; ' + ' joins two such pieces (printed ' … ').

References to this code in the quote are added to `refs`. --check FILE checks one file alone and writes nothing: errors, and the
units of its articles that no norm or record covers. It is run again after a rebuild of the text.
"""
import argparse
import json
import re
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

FOLDER = HERE.parents[1] / "corpus" / "rs" / "krivicni-zakonik-republike-srpske"
NAME = "rs/krivicni-zakonik-republike-srpske"
ISSUE = "MH-2314"
WHO = {
    "A": "any person", "LAW": "this Law", "C": "court (sud)", "P": "prosecutor (tužilac)", "PERP": "perpetrator (učinilac)",
    "CON": "convicted person (osuđeni)", "INJ": "injured party (oštećeni)", "OFF": "official (službeno lice)",
    "OR": "official or responsible person (službeno ili odgovorno lice)", "RP": "responsible person (odgovorno lice)",
    "LEG": "legislator (organ ovlašten za propisivanje krivičnih djela)", "LP": "legal person (pravno lice)",
    "REC": "body keeping the criminal record (kaznena evidencija)", "AUTH": "any authority applying a conviction",
    "MINJ": "minister of justice (ministar pravde)", "PRIS": "prison administration (ustanova za izvršenje kazne zatvora)",
    "CRC": "Commission for Conditional Release (Komisija za uslovni otpust)", "POL": "police (policija)",
}
NUM = {w: n for n, ws in enumerate(["", "jedna jedan jednog jedne jednu", "dva dvije", "tri", "četiri", "pet", "šest", "sedam", "osam",
                                    "devet", "deset", "jedanaest", "dvanaest", "trinaest", "četrnaest", "petnaest"]) for w in ws.split()}
NUM |= {"dvadeset": 20, "dvadeset pet": 25, "trideset": 30}
N = "|".join(sorted(NUM, key=len, reverse=True))
UNIT = r"(godin|mjesec|dana?\b)\w*"
UNITS = {"godin": "years", "mjesec": "months", "dan": "days", "dana": "days"}
PRISON = re.compile(rf"\b(?:zatvor(?:a|om)|kaznom zatvora)\s+(?:u trajanju\s+)?(?:(najmanje)\s+({N})\s+{UNIT}"
                    rf"|do\s+({N})\s+{UNIT}(?:\s+do\s+({N})\s+{UNIT})?|(?:od\s+)?({N})(?:\s+{UNIT})?\s+do\s+({N})\s+{UNIT})")
FINE = re.compile(r"\bnovčanom kaznom(?: u iznosu)?(?: od ([\d.]+) KM do ([\d.]+) KM)?")


def penalty(text: str, where: str) -> dict:
    """The values of the one penalty the text lays down."""
    found, values = list(PRISON.finditer(text)), {}
    if len(found) > 1:
        raise SystemExit(f"{where}: {len(found)} penalties in the quote; write one norm for each")
    fines = list(FINE.finditer(text))
    if len(fines) > 1 or not (found or fines):
        raise SystemExit(f"{where}: {'several fines' if fines else 'no penalty read'} in the quote")
    if found:
        m = found[0]
        if m[1]:
            values[f"prison_min_{UNITS[m[3]]}"] = NUM[m[2]]
        elif m[4] and m[6]:   # 'do šest mjeseci do pet godina', printed for 'od'
            values |= {f"prison_min_{UNITS[m[5]]}": NUM[m[4]], f"prison_max_{UNITS[m[7]]}": NUM[m[6]]}
        elif m[4]:
            values[f"prison_max_{UNITS[m[5]]}"] = NUM[m[4]]
        else:
            values |= {f"prison_min_{UNITS[m[9] or m[11]]}": NUM[m[8]], f"prison_max_{UNITS[m[11]]}": NUM[m[10]]}
    if fines and found:
        between = re.search(r"novčanom kaznom ili|ili novčanom kaznom", text)
        values["fine"] = "alternative" if between else "cumulative"
    if fines and fines[0][1]:
        values |= {"fine_min_km": int(fines[0][1].replace(".", "")), "fine_max_km": int(fines[0][2].replace(".", ""))}
    elif fines and not found:
        values["fine"] = "only"
    if re.search(r"ili (?:kaznom )?doživotn\w+ zatvor", text):
        values["life_prison"] = "alternative"
    if "kaznom oduzimanja vozačke dozvole" in text:
        values["driving_licence_withdrawal"] = "cumulative"
    return values


LIST = r"\d+[a-zđ]?\.?(?:(?:, | i | ili | do | odnosno )\d+[a-zđ]?\.?)*"


def numbers(text: str) -> list[str]:
    out, prev, sep = [], None, ""
    for m in re.finditer(r"(, | i | ili | do | odnosno )?(\d+)([a-zđ]?)", text):
        if m[1] == " do " and prev and not m[3]:
            out += [str(k) for k in range(prev + 1, int(m[2]) + 1)]
        else:
            out.append(m[2] + m[3])
        prev = int(m[2])
    return out


def refs_of(quote: str, article: str) -> list[str]:
    """The provisions of this code the quote cites."""
    out = []
    tail = rf"(?:,? ?\(?(?:st\.|stav\w*) \(?({LIST}))?"
    for m in re.finditer(rf"\b(?:član\w*|čl\.) ({LIST}){tail}", quote):
        arts = numbers(m[1])
        out += [f"čl. {arts[0]} st. {s}" for s in numbers(m[2])] if m[2] and len(arts) == 1 else [f"čl. {a}" for a in arts]
    for m in re.finditer(rf"\b(?:st\.|stav\w*) \(?({LIST})\)?(?: (?:do|i|ili) \((\d+)\))? (?:(?:t\.|tač\w*) [\d), i]+)?(?:ovoga? član|t\. )", quote):
        got = numbers(m[1] + (f" do {m[2]}" if m[2] else ""))
        out += [f"{article} st. {s}" for s in got]
    return out


def read(paths: list[Path]) -> tuple[list[dict], list[dict]]:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    order = {a: i for i, a in enumerate(acts)}
    norms, records, seen, laid = [], [], {}, {}
    last = -1
    for path in paths:
        for number, line in enumerate(path.read_text(encoding="utf8").split("\n"), 1):
            if not line.strip() or line.startswith("#"):
                continue
            where = f"{path.name}:{number}"
            fields = [x.strip() for x in line.split("|")]
            none = fields[0].startswith("~")
            cite, covered = fields[0].lstrip("~* "), fields[0].startswith("*")
            n, st, item = (cite.split(".") + ["", ""])[:3]
            article = f"čl. {n}"
            if article not in acts:
                raise SystemExit(f"{where}: no {article}")
            if order[article] < last:
                raise SystemExit(f"{where}: {article} out of order")
            last, paragraphs = order[article], acts[article]
            if bool(st) != bool(re.match(r"\(1\)", paragraphs[0])) and not (st and len(paragraphs) > 1):
                raise SystemExit(f"{where}: {article} has {len(paragraphs)} paragraphs, first {paragraphs[0][:20]!r}")
            article += (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
            if none:
                records.append({"provision": article, "status": "no_norm", "note": f"Read in {ISSUE}: {fields[1]}", "issue": ISSUE})
                continue
            if len(fields) < 4 or len(fields) > 8:
                raise SystemExit(f"{where}: {len(fields)} fields")
            _, mod, who, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
            if mod not in MODALITY or not action or not who:
                raise SystemExit(f"{where}: modality {mod!r}, addressee {who!r}, action {action[:20]!r}")
            unit = check_norms.paragraph(paragraphs, st) if st else "\n".join(paragraphs)
            if unit is None:
                raise SystemExit(f"{where}: no {article}")
            if item:
                match = check_norms.list_item_match(unit, item)
                if not match:
                    raise SystemExit(f"{where}: no {article}")
                unit = match[1].strip()
            quote = " … ".join(re.sub(r"^\(\d+\) ", "", cut(unit, s.strip(), where)) for s in spec.split(" + "))
            vals = {}
            for x in (v.strip() for v in values.split(";") if v.strip()):
                if x == "=":
                    vals |= penalty(quote if not item or re.search("zatvor|kaznom", quote) else check_norms.paragraph(paragraphs, st), where)
                elif re.fullmatch(r"=\d+(\.\d+)?", x):
                    p, _, k = x[1:].partition(".")
                    earlier = laid.get((n, p), [])
                    if not earlier or (not k and any(e != earlier[0] for e in earlier)):
                        raise SystemExit(f"{where}: {len(earlier)} earlier norms with a penalty on st. {p}")
                    vals |= earlier[int(k or 1) - 1]
                elif "=" in x[1:]:
                    k, v = x.split("=", 1)
                    v = v.strip()
                    vals[k.strip()] = int(v) if re.fullmatch(r"\d+", v) else float(v) if re.fullmatch(r"\d+\.\d+", v) else v
                else:
                    raise SystemExit(f"{where}: value {x!r}")
            own = {k: v for k, v in vals.items() if k.startswith(("prison_m", "fine", "life", "driving"))}
            if own:
                laid.setdefault((n, st), []).append(own)
            base = f"{NAME}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
            seen[base] = seen.get(base, 0) + 1
            ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
            refs = [r for r in refs_of(quote, f"čl. {n}") + [r.strip() for r in more.split(";") if r.strip()] if r != article]
            norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                          "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in who.split(";")), "action": action,
                          "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                          "refs": list(dict.fromkeys(refs)), "quote": quote})
            if covered:
                records.append({"provision": article, "status": "covered", "norms": [ident],
                                "note": f"Read in {ISSUE}: the norm's action or conditions hold every item of the list", "issue": ISSUE})
    return norms, records


def write(folder: Path, norms: list[dict], records: list[dict]) -> None:
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", type=Path, metavar="FILE", help="check one file and write nothing")
    args = parser.parse_args()
    source = HERE / "rs_criminal_code_norms"
    files = [args.check] if args.check else sorted(source.glob("*.txt"), key=lambda p: int(re.match(r"\d+", p.name)[0]))
    norms, records = read(files)
    if not args.check:
        write(FOLDER, norms, records)
        problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
        print("\n".join(problems) or "check_norms: no problem")
        print(f"{len(norms)} norms, {len(records)} coverage records")
        return 1 if problems else 0
    first, last = map(int, re.match(r"(\d+)-(\d+)", args.check.name).groups())
    lines = [line for line in open(FOLDER / "articles.jsonl", encoding="utf8")
             if first <= int(re.search(r"\d+", json.loads(line)["article"])[0]) <= last]
    with tempfile.TemporaryDirectory() as tmp:   # the act cut to the file's articles, for the coverage report
        folder = Path(tmp) / "rs" / FOLDER.name
        folder.mkdir(parents=True)
        (folder / "articles.jsonl").write_text("".join(lines), encoding="utf8")
        (folder / "meta.json").write_text((FOLDER / "meta.json").read_text(encoding="utf8"), encoding="utf8")
        write(folder, norms, records)
        problems = check_norms.check(FOLDER, folder / "norms.jsonl", json.loads(lines[0])["article"], json.loads(lines[-1])["article"])
        coverage.CORPUS = Path(tmp)
        act = coverage.load(folder)
        problems += act.problems + [f"{u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units if u.cls in ("unread", "ambiguous")]
    print("\n".join(problems) or "no problem, every unit covered")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
