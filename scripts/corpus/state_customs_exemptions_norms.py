#!/usr/bin/env python3
"""Writes the norms of čl. 49 to 104 of the state decision on exemption from import and export duties, 24/18 and 79/26 (MH-2244).

  python3 scripts/corpus/state_customs_exemptions_norms.py

The norms are written by hand, after reading each article, in state_customs_exemptions_norms_49_104.txt, in the form of
state_customs_policy_norms.py, which reads it (here only the act, the addressee codes and the references differ). The norms
of čl. 1 to 48 (MH-2243) were written straight into norms.jsonl and are kept as they are: the script replaces only the
lines of its own articles. While an article has no norm, meta.json keeps `norms_partial`; when all have one, the script
removes it. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import state_customs_policy_norms as form  # noqa: E402

SLUG = "odluka-o-uvjetima-i-postupku-ostvarivanja-prava-na-oslobadjanje-od-placanja-uvoznih-i-izvoznih-dazbina"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
SOURCE = HERE / "state_customs_exemptions_norms_49_104.txt"
FIRST, LAST = 49, 104
LAW = re.compile(r"član\w* 207\. tačka ([ab])\)(?: alineja (\d+)\))? Zakona")
BOTH = re.compile(r"(član\w* \d+\.) (stav \(\d+\)) (tačka [a-z]\)) i (?=(stav|tačka) [^,;]*?ov\w odluk)")   # 'člana 54. stav (1) tačka b) i stav (2) ove odluke'
ALINEJA = re.compile(r" alineja \d+\)")
WHO = {
    "DEC": "this Decision", "BEN": "beneficiary of the exemption (korisnik oslobađanja)",
    "CA": "customs authority (carinski organ)", "EN": "customs office of entry (ulazni carinski ured)",
    "IM": "customs office of import (uvozni carinski ured)",
    "CM": "Council of Ministers (Vijeće ministara BiH)", "GB": "Governing Board (Upravni odbor UIO)",
    "MOFTER": "Ministry of Foreign Trade and Economic Relations of BiH (Ministarstvo vanjske trgovine i ekonomskih odnosa BiH)",
    "HO": "humanitarian organisation (humanitarna organizacija)", "ADM": "administrative authority (organ uprave)",
    "BL": "blind person (slijepo lice)",
    "IB": "institution, organisation or association of blind persons (ustanova, organizacija ili udruženje slijepih lica)",
    "HP": "disabled person (hendikepirano lice)",
    "IH": "institution, organisation or association for disabled persons (ustanova, organizacija ili udruženje koji se bave obrazovanjem hendikepiranih lica ili pružanjem pomoći)",
    "INV": "disabled person importing a passenger car (invalidno lice)",
    "FA": "agency from another state providing help in a natural disaster (agencija iz druge države)",
}
cited_in = form.refs_of


def refs_of(text: str, number: str, st: str | None) -> list[str]:
    """The provisions of the decision the quoted words cite, then the point of the customs policy law, if they cite it."""
    if number == "102":   # cites only acts of the European Union, named by hand
        return []
    law = [f"Zakon o carinskoj politici u BiH čl. 207 tač. {m[1]}" + (f", {m[2]}" if m[2] else "") for m in LAW.finditer(text)]
    plain = ALINEJA.sub("", LAW.sub("", text)).replace("St. (", "st. (")
    plain = BOTH.sub(lambda m: f"{m[1]} {m[2]} {m[3]} i {m[1]} " + (f"{m[2]} " if m[4] == "tačka" else ""), plain)
    return cited_in(plain, number, st) + law


def number_of(provision: str) -> int:
    return int(re.match(r"čl\. (\d+)", provision)[1])


def main() -> int:
    acts = {}
    for line in open(FOLDER / "articles.jsonl", encoding="utf8"):
        a = json.loads(line)
        acts[a["article"]] = a["paragraphs"]
    form.SLUG, form.WHO, form.refs_of = SLUG, WHO, refs_of
    norms, records = form.read(SOURCE, acts)
    for name, key, rows in (("norms.jsonl", "article", norms), ("coverage.jsonl", "provision", records)):
        path = FOLDER / name
        old = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines()] if path.exists() else []
        rows += [r for r in old if not FIRST <= number_of(r[key]) <= LAST]
        rows.sort(key=lambda r: number_of(r[key]))   # stable: the order within an article stays
        if rows:
            path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
        elif path.exists():
            path.unlink()
    meta = json.loads((FOLDER / "meta.json").read_text(encoding="utf-8"))
    missing = {number_of(a) for a in acts if a.startswith("čl. ")} - {number_of(n["article"]) for n in norms}
    if missing:
        meta["norms_partial"] = "Norms extracted for čl. 49 to 104 (MH-2244), every paragraph and list item; čl. 1 to 48 are left to MH-2243."
    else:
        meta.pop("norms_partial", None)
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
