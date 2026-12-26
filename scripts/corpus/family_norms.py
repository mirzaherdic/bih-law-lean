#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the family codes of RS and Brčko (rs_family.py, brcko_family.py; MH-2319).

  python3 scripts/corpus/family_norms.py [brcko] [rs]

The norms are written by hand, after reading each article, in family_norms_<legal order>.txt: '@ <act dir>' starts an act, then
one line per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '14.2:1' (čl. 14
st. 2 tač. 1), '47:a' (an item of an article of one paragraph) or '7'. A quote left out is the whole provision; 'a...b' runs from
the words a to the words b of it, 'a' alone to the end of its line. The script expands the addressee codes, adds the articles of
this Law the quote cites, and writes a `covered` record for a norm marked '*', whose action names every item. A line '- cite |
note' is a `no_norm` record. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
ISSUE = "MH-2319"
WHO = {
    "LAW": "this Law", "GA": "guardianship authority (organ starateljstva)", "C": "court", "R": "registrar (matičar)", "P": "parents",
    "CH": "child", "SP": "spouses (bračni partneri / supružnici)", "FS": "future spouses (budući bračni partneri / supružnici)",
    "EP": "extramarital partners", "AP": "adoptive parents", "AD": "adoptee (usvojenik)", "G": "guardian (staratelj)", "W": "ward (štićenik)",
    "MD": "maintenance debtor (obveznik izdržavanja)", "POL": "Police of the Brčko District (Policija Brčko distrikta BiH)",
    "INS": "legal person or institution (pravno lice, odnosno ustanova)", "N": "notary (notar)",
    "RSP": "Republika Srpska", "MAY": "mayor (gradonačelnik, odnosno načelnik opštine) or delegated councillor (delegirani odbornik)",
    "MIN": "Ministry of Health and Social Welfare (Ministarstvo zdravlja i socijalne zaštite)",
    "MZ": "Minister of Health and Social Welfare (ministar zdravlja i socijalne zaštite)",
}
NUMS = r"\d+[a-z]?\.?(?:(?:, | i | do | ili |, i )\d+[a-z]?\.?)*"
# 'člana 128. stav 3.', 'stava 1 člana 198', 'članova od 19 do 26', 'čl. 317. do 326.'
CITED = re.compile(rf"(?:\bst(?:av\w*|\.) (?:od )?(?P<before>{NUMS}) )?\b(?:čl\.|član(?:a|u|om|ovi|ova|ovima)?|članove) (?:od )?(?P<arts>{NUMS})"
                   rf"(?:,? \(?st(?:av\w*|\.) (?:od )?(?P<sts>{NUMS})(?! ?član))?")
OWN = re.compile(rf"\bst(?:av\w*|\.) (?:od )?(?P<sts>{NUMS}) ovog\s?član")
FOREIGN = re.compile(r"^[ ,]*(?:Zakona? o|Ustava|Porodičnog)")


def expand(text: str) -> list[str]:
    """'19 do 26' → 19 … 26."""
    out: list[str] = []
    for a, b in re.findall(r"(\d+[a-z]?)\.?(?: do (\d+))?", text):
        out += [str(n) for n in range(int(a), int(b) + 1)] if b else [a]
    return out


def refs_of(text: str, article: str) -> list[str]:
    out = []
    for m in CITED.finditer(text):
        if FOREIGN.match(text[m.end():]):
            continue
        arts, sts = expand(m["arts"]), m["sts"] or m["before"]
        out += [f"čl. {n}" for n in arts] if len(arts) > 1 or not sts else [f"čl. {arts[0]} st. {s}" for s in expand(sts)]
    for m in OWN.finditer(text):
        out += [f"{article} st. {s}" for s in expand(m["sts"])]
    return list(dict.fromkeys(out))


def who(text: str) -> str:
    return "; ".join(WHO.get(p.strip(), p.strip()) for p in text.split(";"))


def number(v: str):
    return int(v) if re.fullmatch(r"\d+", v) else float(v) if re.fullmatch(r"\d+\.\d+", v) else v


def build(act_dir: str, lines: list[str]) -> None:
    folder = CORPUS / act_dir
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        f = [x.strip() for x in line.split("|")]
        if len(f) > 8:
            raise SystemExit(f"{f[0]}: {len(f)} fields")
        cite, mod, addr, action, conds, values, spec, more = (f + [""] * 8)[:8]
        mark, cite = cite[0] if cite[0] in "*-" else "", cite.lstrip("*- ")
        place, _, item = cite.partition(":")
        num, _, st = place.partition(".")
        article = f"čl. {num}"
        if article not in acts:
            raise SystemExit(f"{cite}: no such article")
        paragraphs = acts[article]
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        if mark == "-":
            records.append({"provision": key, "status": "no_norm", "note": f"Read in {ISSUE}: {mod}", "issue": ISSUE})
            continue
        if len(paragraphs) > 1 and not st:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if unit is None:
            raise SystemExit(f"{cite}: no such paragraph")
        if item:
            m = check_norms.list_item_match(unit, item)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^(?:[a-zčćžšđ]{1,2}|\d+)\) ", "", m.group(0).lstrip("\n")).rstrip(";,. ")
        base = f"{act_dir}#cl-{num}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        val = {k.strip(): number(v.strip()) for k, _, v in (x.partition("=") for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, article) if r != key]
        refs += [r.strip() for r in more.split(";") if r.strip() and r.strip() not in refs]
        for r in refs:
            if r.startswith("čl. ") and r.split(" st.")[0] not in acts:
                print(f"{cite}: cites {r}, which the act does not have")
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": who(addr), "action": action,
                      "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val, "refs": refs, "quote": quote})
        if mark == "*":
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{act_dir}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    for order in sys.argv[1:] or ["brcko", "rs"]:
        text = (HERE / f"family_norms_{order}.txt").read_text(encoding="utf8")
        head, _, body = text.partition("\n@ ")
        act_dir, *lines = body.splitlines()
        build(act_dir.strip(), [x for x in lines if x.strip() and not x.startswith("#")])
    return 0


if __name__ == "__main__":
    sys.exit(main())
