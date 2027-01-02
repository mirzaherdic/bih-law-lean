#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH law on voluntary pension funds, 104/16 (MH-3244).

  python3 scripts/corpus/fbih_pension_funds_norms.py [--refs]

The norms are written by hand, after reading each article, in fbih_pension_funds_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. Cites ('8.2.ta' is čl. 8 st. 2 tač. a), codes,
quotes, '%' lists with their '+' item lines and '*' (a `covered` record) work as in brcko_foreign_exchange_norms.py. '85#4' is the
fourth paragraph of čl. 85, which repeats the number (3) and has no st. form: the norm sits on the article. An item with two
letters ('3.taa') has no tač. form: the norm sits on the paragraph. '=' before the further refs replaces those read from the
quote. --refs prints the refs for review. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402
from brcko_foreign_exchange_norms import rows_of  # noqa: E402

SLUG = "zakon-o-dobrovoljnim-penzijskim-fondovima"
FOLDER = HERE.parents[1] / "corpus" / "fbih" / SLUG
ISSUE = "MH-3244"
WHO = {
    "LAW": "this Law", "ANY": "any person", "MC": "management company (društvo za upravljanje)",
    "COM": "Securities Commission of FBiH (Komisija za vrijednosne papire)",
    "AGN": "Insurance Supervision Agency of FBiH (Agencija za nadzor osiguranja)",
    "DB": "depositary bank (banka depozitar)", "FUND": "voluntary pension fund (dobrovoljni penzijski fond)",
    "OF": "open voluntary pension fund (otvoreni fond)", "CF": "closed voluntary pension fund (zatvoreni fond)",
    "MEM": "fund member (član fonda)", "ORG": "organiser of the pension programme (organizator penzijskog programa)",
    "EMP": "employer (poslodavac)", "INS": "insurance company (društvo za osiguranje)", "AUD": "external auditor (eksterni revizor)",
    "ACQ": "intended acquirer (namjeravani stjecalac)", "QH": "holder of a qualifying holding (imalac kvalifikovanog udjela)",
    "SH": "shareholder of the management company (dioničar)", "FOU": "founder of the management company (osnivač)",
    "MB": "management board member (član uprave društva za upravljanje)", "SB": "supervisory board member (član nadzornog odbora)",
    "BRD": "management board of the management company (uprava)", "INT": "intermediary (posrednik)",
    "PAY": "contribution payer (obveznik uplate)", "BEN": "pension beneficiary (korisnik penzije)",
    "SUP": "authorised person of the Commission (ovlašteno lice)", "RESP": "responsible person",
}
NUM = r"\(\d+\)\.?(?:(?:, | i | do )\(\d+\)\.?)*"
LET = r"[a-z]\)(?:(?:, | i | do )[a-z]\))*"
CITED = re.compile(rf"\b(?:čl\.|član\w*) (\d+\.?(?:(?:, | i | do )\d+\.?)*)(?: (?:st\.|stav\w*) ({NUM}))?(?: (?:tač\.|tačk\w*) ({LET}))?")
OWN = re.compile(rf"\b(?:[Ss]t\.|[Ss]tav\w*) ({NUM})(?: (?:tač\.|tačk\w*) ({LET}))? ov(?:og|im) član")
SAME = re.compile(rf"\b(?:tač\.|tačk\w*) ({LET}) ovog stava")


def spread(text: str | None) -> list[str]:
    """'(1) do (3)' -> 1, 2, 3; 'e) do g)' -> e, f, g; '47. do 53.' -> 47 … 53."""
    out: list[str] = []
    for sep, x in re.findall(r"( do )?\(?(\d+|[a-z](?=\)))", text or ""):
        if sep and x.isdigit():
            out += [str(n) for n in range(int(out[-1]) + 1, int(x))]
        elif sep:
            out += [chr(n) for n in range(ord(out[-1]) + 1, ord(x))]
        out.append(x)
    return out


def refs_of(text: str, article: str, st: str | None) -> list[str]:
    found = []
    for m in CITED.finditer(text):
        arts, sts, tacs = (spread(g) for g in m.groups())
        heads = [f"čl. {a}" for a in arts]
        if sts:
            heads = [f"{heads[-1]} st. {s}" for s in sts]
        found += [f"{h} tač. {t}" for h in heads for t in tacs] or heads
    for m in OWN.finditer(text):
        heads = [f"{article} st. {s}" for s in spread(m[1])]
        found += [f"{h} tač. {t}" for h in heads for t in spread(m[2])] or heads
    for m in SAME.finditer(text):
        found += [article + (f" st. {st}" if st else "") + f" tač. {t}" for t in spread(m[1])]
    return found


def main() -> int:
    writer.WHO = WHO
    lines = [x for x in (HERE / "fbih_pension_funds_norms.txt").read_text(encoding="utf8").split("\n") if x and not x.startswith("#")]
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for f in rows_of(lines):
        cite = f[0].lstrip("*")
        m = re.fullmatch(r"(\d+)(?:\.(\d+)|#(\d+))?(?:\.t([a-z]{1,2}|\d+))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, position, tac = m.groups()
        article, paragraphs = f"čl. {art}", acts[f"čl. {art}"]
        if position:
            unit = paragraphs[int(position) - 1]
        else:
            if paragraphs[0].startswith("(1) ") != bool(st):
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
            if len(tac) > 1 and tac.isalpha():
                tac = None
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"fbih/{SLUG}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", writer.cut(unit, f[6], cite)).strip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else v
        more = [r.strip() for r in f[7].lstrip("=").split(";") if r.strip()]
        refs = more if f[7].startswith("=") else refs_of(quote, article, st) + more
        for ref in refs:
            r = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. ([a-z]|\d+))?", ref)
            if not ref.startswith("čl."):
                continue
            body = acts.get(r[1]) if r else None
            if body and r[2]:
                i = check_norms.paragraph_index(body, r[2])
                body = None if i is None else [body[i]]
            if not body or r[3] and not check_norms.list_item("\n".join(body), r[3]):
                raise SystemExit(f"{cite}: the reference {ref} does not exist")
        refs = [r for r in dict.fromkeys(refs) if r != key]
        if f[1] not in writer.MODALITY or not f[3]:
            raise SystemExit(f"{cite}: modality or action missing")
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()],
                      "values": values, "refs": refs, "quote": quote})
        if "--refs" in sys.argv and (refs or re.search(r"\bčlan(?:a|om|u)? \d|\bčl\.|\bstav|\btač", quote)):
            print(f"  {key}: {refs} <- {re.findall(r'.{0,12}(?:član[a-z]* [0-9]|čl[.]|stav|tač)[^;]{0,45}', quote)}")
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    order = {a: i for i, a in enumerate(acts)}
    places = [order[re.match(r"čl\. \d+", n["article"])[0]] for n in norms]
    if places != sorted(places):
        raise SystemExit("the norms are not in the order of the articles")
    for name, out in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
    print(f"{SLUG}: {len(norms)} norms, {len(records)} coverage records")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
