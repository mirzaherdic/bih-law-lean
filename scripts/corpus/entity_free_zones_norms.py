#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH (25/22) and RS (15/21) laws on free zones (entity_free_zones.py; MH-2256).

  python3 scripts/corpus/entity_free_zones_norms.py

The norms are written by hand, after reading each article, in entity_free_zones_norms.txt: '@ <jurisdiction>/<slug>' starts an act,
then one line per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is
article.paragraph.item ('9.2.a', '9.1.3'; '31..1' is čl. 31 tač. 1, an article without numbered paragraphs). A quote left out is the
whole provision, 'a...b' runs from the words a to the words b, 'a' alone to the end of its line. '*' before the cite: the norm's
action names every item, and a `covered` record says so. The script expands the addressee codes and adds the articles of the act
the quote cites (read in Latin letters). It overwrites both files: run it again after a rebuild of the text.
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
ISSUE = "MH-2256"
WHO = {
    "LAW": "this Law", "F": "founder of the free zone (osnivač slobodne zone)", "U": "user of the free zone (korisnik slobodne zone)",
    "Z": "free zone (slobodna zona)", "MC": "company managing the free zone (privredno društvo za upravljanje slobodnom zonom)",
    "R": "responsible person of the founder (odgovorno lice osnivača)",
    "MIN": "minister (ministar privrede i preduzetništva Republike Srpske)",
}
OF_ACT = {
    "fbih": {"G": "government (Vlada Federacije BiH)", "M": "ministry (Federalno ministarstvo trgovine)"},
    "rs": {"G": "government (Vlada Republike Srpske)", "M": "ministry (Ministarstvo privrede i preduzetništva Republike Srpske)"},
}
LATIN = str.maketrans(dict(zip("абвгдђежзијклљмнњопрстћуфхцчџш", "a b v g d đ e ž z i j k l lj m n nj o p r s t ć u f h c č dž š".split())))
STS = r"(?:st\.|stav\w*) \(?(\d+)\)?\.?(?: i \(?(\d+)\)?\.?)?"


def refs_of(quote: str, article: str) -> list[str]:
    """The provisions of this act the quote cites: 'člana 9. stav (1)', 'st. (1) i (4) ovog člana'."""
    text, out = quote.lower().translate(LATIN), []
    for m in re.finditer(rf"\bčlan\w* (\d+)\.?(?: {STS})?", text):
        out += [f"čl. {m[1]} st. {s}" for s in m.groups()[1:] if s] or [f"čl. {m[1]}"]
    for m in re.finditer(rf"\b{STS} ovoga? član", text):
        out += [f"{article} st. {s}" for s in m.groups() if s]
    return out


def build(name: str, lines: list[str]) -> None:
    folder, codes = CORPUS / name, WHO | OF_ACT[name.split("/")[0]]
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        cite, mod, addressee, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1) "):
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st) - 1] if st else "\n".join(paragraphs)
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(codes.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{name}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "entity_free_zones_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            name = line[2:]
            acts[name] = []
        elif line and not line.startswith("#"):
            acts[name].append(line)
    problems = []
    for name, lines in acts.items():
        build(name, lines)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
