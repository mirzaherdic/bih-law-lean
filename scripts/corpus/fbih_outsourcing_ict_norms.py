#!/usr/bin/env python3
"""Writes norms.jsonl of the FBiH Banking Agency's decisions on outsourcing and on ICT systems and ICT risk (MH-3421).

  python3 scripts/corpus/fbih_outsourcing_ict_norms.py [--refs]

The norms are written by hand, after reading each article, in fbih_outsourcing_ict_norms.txt, in the format of
fbih_bank_decisions_norms.py, which builds them. An item with two or three letters ('aa)') has no cite of its own: it is a further
norm on the article with the item as quote. Short conditions, written out here: T (the words 'treba', 'trebaju', … the provision
uses), PJ ('potrebno je'), and those of SHORT. Run it again after a rebuild of the text: it overwrites the files.
"""
import json
import re
import sys

import fbih_bank_decisions_norms as base
import check_norms
import state_police_officers_norms as writer

base.WHO.update({
    "SP": "service provider (pružalac usluga)", "TP": "third-party ICT service provider (treća strana pružalac IKT usluga)",
    "INS": "bank, banking agency (Agencija za bankarstvo FBiH) or third party appointed by either",
    "ICTF": "bank (ICT risk management function; funkcija upravljanja IKT rizicima)",
    "BE": "bank employee (ICT risk management function)", "BAU": "bank employee (internal auditor of the ICT system)",
    "MBM": "member of a bank's organ (management board member responsible for the ICT system and ICT risk)",
})
base.OTHER.insert(0, (r"Odluke o upravljanju eksternalizacijom", "Odluka o upravljanju eksternalizacijom u banci"))
SHORT = {
    "SM": ["outsourcing contract; by st. 4 also for material activities", "T"],
    "MC": ["contract on outsourcing material activities", "T"],
    "SUB": ["the sub-outsourced part is a material part of the outsourcing (st. 2)"],
    "C6": ["as part of the risk management control function under the Agency's rules on it"],
    "OUT": ["the whole ICT system or a part of it is outsourced outside BiH"],
    "PC": ["contracts on ICT services supporting priority functions", "T"],
}
SHOULD = re.compile(r"\btreba(?:ju|la|le|li|lo|ti|)\b", re.I)
read_refs = base.refs_of
# '15. - 19.' and '25. – 27.' are ranges, as '10. do 14.'
base.refs_of = lambda text, article: read_refs(re.sub(r"(\d+\.) ?[-–] ?(?=\d+\.)", r"\1 do ", text), article)


def write_out(slug: str) -> None:
    """Replaces the short conditions; the words of T are looked for in the quote, then in the article."""
    path = base.FBIH / slug / "norms.jsonl"
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, (path.parent / "articles.jsonl").read_text(encoding="utf8").splitlines())}
    norms = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    for n in norms:
        out = []
        for c in [x for c in n["conditions"] for x in SHORT.get(c, [c])]:
            if c == "T":
                m = re.match(r"(čl\. \d+)(?: st\. (\d+))?", n["article"])
                whole = check_norms.paragraph(acts[m[1]], m[2]) if m[2] else "\n".join(acts[m[1]])
                word = SHOULD.search(n["quote"]) or SHOULD.search(whole)
                if not word:
                    raise SystemExit(f"{n['id']}: no 'treba' in the provision")
                c = f"the text says '{word[0].lower()}': should"
            elif c == "PJ":
                if not re.search(r"(?i)potrebno", n["quote"] + " ".join(acts[re.match(r"čl\. \d+", n["article"])[0]])):
                    raise SystemExit(f"{n['id']}: no 'potrebno' in the provision")
                c = "phrased as 'potrebno je': it is necessary"
            out.append(c)
        n["conditions"] = out
        if "--refs" in sys.argv and n["modality"] == "obligation" and SHOULD.search(n["quote"]) and not any("should" in c for c in out):
            print(f"  {n['id']}: 'treba' in the quote, no condition")
    path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")


def main() -> int:
    writer.WHO = base.WHO
    acts: dict[str, list[str]] = {}
    for line in (base.HERE / "fbih_outsourcing_ict_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        base.build(slug, lines, "--refs" in sys.argv)
        write_out(slug)
        problems += check_norms.check(base.FBIH / slug, base.FBIH / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
