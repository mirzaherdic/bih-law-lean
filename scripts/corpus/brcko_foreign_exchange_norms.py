#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Brčko laws on foreign exchange and on payment transactions (MH-3430).

  python3 scripts/corpus/brcko_foreign_exchange_norms.py [--refs]

The norms are written by hand, after reading each article, in brcko_foreign_exchange_norms.txt ('@ <slug>' starts an act), one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. Cites ('8.2.ta' is čl. 8 st. 2 tač. a,
'2.t5' čl. 2 tač. 5), codes, quotes, '%' lists and PASS work as in brcko_public_health_norms.py; an item line is '+ a | item |
conditions | quote | further refs | values'. '47#4' is the fourth paragraph of čl. 47, which repeats the number (3) and has no st.
form: the norm sits on the article. '*' before a cite writes a `covered` record (the norm names every item). '=' before the refs
replaces those read from the quote. --refs prints every norm's refs for review. Run it again after a rebuild of the text: it
overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

BRCKO = HERE.parents[1] / "corpus" / "brcko"
ISSUE = "MH-3430"
RLE = "resident legal person or entrepreneur (rezident – pravno lice i preduzetnik)"
WHO = {
    "LAW": "this Law", "ANY": "any person", "DB": "Brčko District (Distrikt)", "R": "resident (rezident)", "N": "non-resident (nerezident)",
    "RN": "resident or non-resident", "RLP": "resident legal person (rezident – pravno lice)", "RLE": RLE,
    "RNP": "resident natural person (rezident – fizičko lice)", "NLP": "non-resident legal person (nerezident – pravno lice)",
    "RNE": "resident or non-resident entrepreneur", "RNN": "resident or non-resident natural person",
    "BLN": "bank, resident legal person or non-resident legal person", "B": "bank (banka)",
    "BP": "bank (receiving the payment order; banka primalac)", "INI": "bank (initial; inicijalna banka)",
    "DEST": "bank (destination; odredišna banka)", "CB": "Central Bank of BiH", "GOV": "government (Vlada Brčko distrikta BiH)",
    "DIR": "Finance Directorate of the District (Direkcija za finansije)", "INS": "insurance company (resident; osiguravajuće društvo)",
    "EO": "exchange office (resident legal person or entrepreneur carrying out exchange operations)",
    "CTRL": "control body (organ kontrole)", "SUPB": "supervisory body (nadzorni organ under čl. 48)", "CA": "competent authority",
    "RESP": "responsible person", "COURT": "court", "NP": "natural person (fizičko lice)", "EE": "enterprise or entrepreneur (preduzeće, preduzetnik)",
    "CL": "client (klijent)", "SEN": "sender (pošiljalac)", "ORIG": "originator (nalogodavac)", "BEN": "beneficiary (primalac)",
    "TPP": "third-party processor (procesor treća strana)",
}
# 'člana 7 stavu 2', 'člana 8 stavova 2, 3, 4 i 5', 'članom 36b', 'članu 7, stav 3', 'članova 36a, 36b'; 'stava 1 ovog člana'
NUMS = r"\d+(?:(?:, | i )\d+)*"
CITED = re.compile(rf"\bčlan(?:a|u|om|ova)? (\d+[a-z]?)(?:,? stav(?:a|u|ova)? ({NUMS})(?! ?član))?")
OWN = re.compile(rf"\b[Ss]tav(?:a|u|ova)? ({NUMS}) ov(?:og|im) član")


def refs_of(text: str, article: str) -> list[str]:
    found = []
    for m in CITED.finditer(text):
        found += [f"čl. {m[1]} st. {s}" for s in re.findall(r"\d+", m[2])] if m[2] else [f"čl. {m[1]}"]
    for m in OWN.finditer(text):
        found += [f"{article} st. {s}" for s in re.findall(r"\d+", m[1])]
    return found


def rows_of(lines: list[str]) -> list[list[str]]:
    rows, shared = [], []
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        if f[0].startswith("%"):
            shared = [f[0][1:]] + f[1:8]
        elif f[0].startswith("+ "):
            cite, mod, addr, action, conds, values, _, refs = shared
            rows.append([f"{cite}.t{f[0][2:]}", mod, addr, action.replace("{}", f[1]), "; ".join(c for c in (conds, f[2]) if c),
                         "; ".join(v for v in (values, f[5]) if v), f[3], "; ".join(r for r in (refs, f[4]) if r)])
        else:
            rows.append(f[:8])
    return rows


def build(slug: str, lines: list[str], show: bool) -> None:
    folder = BRCKO / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for f in rows_of(lines):
        cite = f[0].lstrip("*")
        m = re.fullmatch(r"(\d+[a-z]?)(?:\.(\d+)|#(\d+))?(?:\.t([a-z]|\d+))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, position, tac = m.groups()
        article = f"čl. {art}"
        paragraphs = acts[article]
        if position:
            unit = paragraphs[int(position) - 1]
        else:
            if paragraphs[0].startswith("(1) ") != bool(st) or not st and len(paragraphs) != 1:
                raise SystemExit(f"{cite}: the article's paragraphs are {'not ' if st else ''}numbered")
            at = check_norms.paragraph_index(paragraphs, st) if st else 0
            if at is None:
                raise SystemExit(f"{cite}: no such paragraph")
            unit = paragraphs[at]
        if tac:
            unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^\w+\)\s*", "", unit.strip()).rstrip(",;")
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"brcko/{slug}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", writer.cut(unit, f[6], cite)).strip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else v
        more = [r.strip() for r in f[7].lstrip("=").split(";") if r.strip()]
        refs = more if f[7].startswith("=") else refs_of(quote, article) + more
        for ref in refs:
            r = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?(?: tač\. ([a-z]))?", ref)
            if ref.startswith("čl.") and (not r or r[1] not in acts or r[2] and check_norms.paragraph_index(acts[r[1]], r[2]) is None):
                raise SystemExit(f"{cite}: the reference {ref} does not exist")
        refs = [r for r in dict.fromkeys(refs) if r != key]
        conditions = [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": conditions, "values": values, "refs": refs, "quote": quote})
        if show and (refs or re.search(r"\bčlan|\bstav", quote)):
            print(f"  {key}: {refs} <- {re.findall(r'.{0,12}(?:član|stav)[^;.]{0,40}', quote)}")
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, out in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if out:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "brcko_foreign_exchange_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines, "--refs" in sys.argv)
        problems += check_norms.check(BRCKO / slug, BRCKO / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
