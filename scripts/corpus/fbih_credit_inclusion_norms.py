#!/usr/bin/env python3
"""Writes norms.jsonl of eight decisions of the FBiH Banking Agency: documenting credit activity, the credit
framework, the sale of placements, support measures, financial inclusion (91/26 and 85/23), insolvency and the declaration of
assets (ingested by banking_customers.py; norms MH-3417).

  python3 scripts/corpus/fbih_credit_inclusion_norms.py

The norms are written by hand, after reading each article, in fbih_credit_inclusion_norms.txt ('@ <slug>' starts an act), one per
line: cite | modality | addressee | action | conditions | values | quote | further refs, with the quote rules of
state_police_officers_norms.py. `cite` is '14.2' (čl. 14 st. 2), '14' (an article of one paragraph), '10.1.c' (st. 1 tač. c), '2.a'
(tač. a of an article of one paragraph), 'P3' (row 3 of Prilog 1) or 'F' (Obrazac).
Run it again after a rebuild of the text: it overwrites the files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

FBIH = HERE.parents[1] / "corpus" / "fbih"
WHO = {
    "DEC": "this Decision", "B": "bank", "AG": "banking agency (Agencija za bankarstvo FBiH)", "DIR": "Agency's director",
    "S": "bank (seller; banka prodavac)", "BUY": "buyer of placements (kupac plasmana)", "CL": "client (klijent)",
    "U": "client (korisnik finansijske usluge)", "IV": "independent valuer (nezavisni procjenitelj)",
    "M": "member of a bank's organ (supervisory board or management board)", "SUP": "bank (supervisory board)",
}
# an article of another act: 'člana 2. tačka u) i tačka v) Zakona', 'člana 57. Odluke o …', 'člana 2. Uputstva za …'
FOREIGN = re.compile(r"^[ ,]*(?:i tačka [a-z]\) |tačka \d+\) )?(?:Zakona\b|Odluke o\b|Uputstva za\b)")


def provision(acts: dict, cite: str) -> tuple[str, str, str]:
    """`article` value, id suffix and text of a cited provision."""
    if cite == "F":
        return "Obrazac", "obrazac", "\n".join(acts["Obrazac"])
    if cite.startswith("P"):
        row = next(p for p in acts["Prilog 1"] if p.startswith(f"{cite[1:]}. | "))
        return f"Prilog 1 tač. {cite[1:]}", f"prilog-1-t{cite[1:]}", row.split(" | ", 1)[1]
    number, *rest = cite.split(".")
    item = rest.pop() if rest and rest[-1].isalpha() else None
    st = rest[0] if rest else None
    paragraphs = acts[f"čl. {number}"]
    if (len(paragraphs) > 1) != bool(st) or int(st or 1) > len(paragraphs):
        raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
    text = re.sub(r"^\(\d+\) ", "", paragraphs[int(st or 1) - 1])
    if item:
        match = check_norms.list_item_match(text, item)
        if not match:
            raise SystemExit(f"{cite}: no such item")
        text = match[1].strip().rstrip(";,. ")
    return (f"čl. {number}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""),
            f"cl-{number}" + (f"-{st}" if st else "") + (f"-t{item}" if item else ""), text)


def value(text: str) -> int | float | str:
    return int(text) if re.fullmatch(r"\d+", text) else float(text) if re.fullmatch(r"\d+\.\d+", text) else text


def build(slug: str, lines: list[str]) -> None:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FBIH / slug / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in lines:
        fields = [f.strip() for f in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"too many fields: {line}")
        cite, modality, addressee, action, conditions, values, spec, more = fields + [""] * (8 - len(fields))
        article, suffix, text = provision(acts, cite)
        seen[suffix] = seen.get(suffix, 0) + 1
        quote = writer.cut(text, spec, f"{slug} {cite}")
        refs = [r for r in writer.refs_of(quote, article.split(" st. ")[0].split(" tač. ")[0]) if r != article]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": f"fbih/{slug}#{suffix}" + (f".{seen[suffix]}" if seen[suffix] > 1 else ""), "article": article,
                      "modality": writer.MODALITY[modality], "addressee": writer.who(addressee), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, _, v in (p.partition("=") for p in values.split(";") if p.strip())},
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
    (FBIH / slug / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    print(f"{slug}: {len(norms)} norms")


def main() -> int:
    writer.WHO, writer.FOREIGN = WHO, FOREIGN
    acts: dict[str, list[str]] = {}
    for line in (HERE / "fbih_credit_inclusion_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(FBIH / slug, FBIH / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
