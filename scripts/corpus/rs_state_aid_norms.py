#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS decree on the purpose, criteria and conditions of state aid,
Službeni glasnik Republike Srpske 111/20 (Cyrillic; rs_state_aid.py; MH-2222).

  python3 scripts/corpus/rs_state_aid_norms.py

The norms are written by hand, after reading each article, in rs_state_aid_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article.paragraph.item:
'9.1.2' is čl. 9 st. 1 tač. 2, '11..1' čl. 11 tač. 1 (an article without numbered paragraphs), and '#3' after it the third
line under the unit's first line (sub-items '1.' and dashes, which have no citation form of their own). A quote left out is
the unit's own line, 'a...b' runs from the words a to the words b, 'a' alone to the end of the line. '*' before the cite: the
norm carries every item of the unit, and a `covered` record says so. '!cite | note' writes a `no_norm` record. The script
expands the addressee codes and adds the articles the quote cites. It overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

SLUG = "uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj"
FOLDER = HERE.parents[1] / "corpus" / "rs" / SLUG
ISSUE = "MH-2222"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "D": "this Decree",
    "G": "grantor of state aid (davalac državne pomoći)",
    "B": "beneficiary of state aid (korisnik državne pomoći)",
    "SAC": "State Aid Council (Vijeće za državnu pomoć BiH)",
    "UDF": "urban development fund (fond za urbani razvoj)",
    "UM": "manager of the urban development fund (rukovodilac fonda za urbani razvoj)",
    "FI": "financial intermediary (finansijski posrednik)",
    "EF": "energy efficiency fund (fond za energetsku efikasnost)",
    "RI": "operator of research infrastructure",
    "CL": "operator of the innovation cluster (inovativni klaster)",
    "PSO": "provider of services of general economic interest",
    "NET": "network operator (mrežni operater)",
    "AIR": "airport (aerodrom)",
    "CAR": "air carrier (avio-prevoznik)",
    "RAIL": "railway undertaking (privredni subjekt u željezničkom saobraćaju)",
    "POST": "designated postal operator",
    "RTV": "broadcaster (emiter)",
    "COAL": "undertaking in the coal sector",
}
NUMBER = r"\d+[а-я]?"


def refs_of(quote: str, article: str) -> list[str]:
    """The articles of this decree the quote cites; a reference to another act (Споразума, Закона, Уговора) is left out."""
    found = []
    item = rf"(?:\s*(?:тачка|тачке|тачком|тачки|тач\.)\s*(?P<t>\d+)\))?"
    par = r"(?:\s*(?:став|става|ставом|ставу)\s*(?P<p>\d+)\.)?"
    for m in re.finditer(rf"члан(?:а|ом|у)?\s*(?P<a>{NUMBER})\.{par}{item}", quote):
        if re.match(r"[^,;]{0,12}(?:Споразума|Закона|Уговора)", quote[m.end():]):
            continue
        found.append(f"čl. {m['a']}" + (f" st. {m['p']}" if m["p"] else "") + (f" tač. {m['t']}" if m["t"] else ""))
    for m in re.finditer(r"чл\.\s*(\d+)\.?\s*(до|и|,)\s*(\d+)\.", quote):
        a, b = int(m[1]), int(m[3])
        found += [f"čl. {n}" for n in (range(a, b + 1) if m[2] == "до" else (a, b))]
    for m in re.finditer(r"(?<!члана )(?<!\d\. )\bстав(?:а|ом|у)?\s*(?P<p>\d+)\.(?:\s*(?:тачка|тачке|тачком|тачки)\s*(?P<t>\d+)\))?"
                         r"(?:\s*подтачка\s*\d+\.)?\s*ов(?:ог члана|е уредбе)", quote):
        found.append(f"{article} st. {m['p']}" + (f" tač. {m['t']}" if m["t"] else ""))
    for m in re.finditer(r"\bст\.\s*(\d+)\.\s*(до|и)\s*(\d+)\.\s*овог члана", quote):
        a, b = int(m[1]), int(m[3])
        found += [f"{article} st. {n}" for n in (range(a, b + 1) if m[2] == "до" else (a, b))]
    return list(dict.fromkeys(found))


def cut(line: str, spec: str, cite: str) -> str:
    if not spec:
        return line
    first, dots, last = (s.strip() for s in spec.partition("..."))
    i = line.find(first)
    j = line.find(last, i) + len(last) if dots else len(line)
    if i < 0 or (dots and j < i + len(last)):
        raise SystemExit(f"{cite}: quote {spec!r} not in {line!r}")
    return line[i:j]


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for raw in open(HERE / "rs_state_aid_norms.txt", encoding="utf8"):
        if not raw.strip() or raw.startswith("# "):
            continue
        f = [x.strip() for x in raw.rstrip("\n").split("|")] + [""] * 8
        flag = raw[0] if raw[0] in "*!" else ""
        cite, _, sub = f[0].lstrip("*!").partition("#")
        number, st, tac = (cite.split(".") + ["", ""])[:3]
        article = f"čl. {number}"
        paragraphs = acts[article]
        if not st and len(paragraphs) > 1:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"rs/{SLUG}#cl-{number}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        unit = paragraphs[int(st) - 1 if st else 0]
        if st and not unit.startswith(f"({st})"):
            raise SystemExit(f"{cite}: paragraph {st} starts {unit[:20]!r}")
        if tac:
            lines = unit.split("\n")
            at = [i for i, line in enumerate(lines) if line.startswith(f"{tac})")]
            if len(at) != 1:
                raise SystemExit(f"{cite}: {len(at)} such items")
            end = next((i for i in range(at[0] + 1, len(lines)) if re.match(r"\d+\)", lines[i])), len(lines))
            lines = lines[at[0]:end]
        else:
            lines = unit.split("\n")
        if flag == "!":
            records.append({"provision": key, "status": "no_norm", "note": f"Read: {f[1]}", "issue": ISSUE})
            continue
        line = re.sub(r"^(?:\(\d+\)|\d+\)|\d+\.|-)\s*", "", lines[int(sub) if sub else 0]).rstrip(";,.: ")
        quote = cut(line, f[6], f[0])
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, eq, v = pair.partition("=")
            if not eq:
                raise SystemExit(f"{cite}: value {pair!r}")
            values[k] = int(v) if re.fullmatch(r"-?\d+", v) else float(v) if re.fullmatch(r"-?\d+\.\d+", v) else v
        refs = [r for r in refs_of(quote, article) if r != key]
        refs += [r for r in (x.strip() for x in f[7].split(";")) if r and r not in refs]
        refs = [r for r in refs if not any(x.startswith(r + " ") for x in refs)]  # 'čl. 89' beside 'čl. 89 st. 5'
        seen[base] = seen.get(base, 0) + 1
        if f[1] not in MODALITY or not f[2] or not f[3]:
            raise SystemExit(f"{cite}: incomplete line")
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[f[1]],
                      "addressee": "; ".join(WHO.get(a.strip(), a.strip()) for a in f[2].split(";")), "action": f[3],
                      "conditions": [c.strip() for c in f[4].split(";") if c.strip()], "values": values, "refs": refs,
                      "quote": quote})
        if flag == "*":
            records.append({"provision": key, "status": "covered", "norms": [norms[-1]["id"]],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
