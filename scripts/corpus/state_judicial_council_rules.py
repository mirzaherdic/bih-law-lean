#!/usr/bin/env python3
"""Ingests the rules on the members of the High Judicial and Prosecutorial Council of BiH: Odjeljak J and K (čl. 32i to 32z)
of its rules of procedure, Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine (MH-1790).

  python3 scripts/corpus/state_judicial_council_rules.py [--offline]        --offline: split the originals in raw/

35/21 čl. 50 inserted both sections; 68/21 and 27/24 changed them (applied by amend.py). All three are act pages of
sluzbenilist.ba. The result is compared line by line with the consolidated text the Council posts on its own site
(raw/precisceni-tekst.doc); every line that differs must be listed in CONSOLIDATED_DIFFERS. Python 3 standard library.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from doc_text import doc_paragraphs  # noqa: E402
from fetch_act import split_articles  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
COUNCIL = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/171229"
FIRST = "Odjeljak J. Prava, dužnosti i odgovornost članova Vijeća"
LETTERS = "ijklmnoprstuvz"   # čl. 32i … 32z: the gazette has no čl. 32q, 32w, 32x, 32y or article with a diacritic
# Lines (article, start of the line) where the Council's consolidated text has other words than the gazette.
# All are single words, commas or line breaks ('sa' for 's', 'uposlenima' for 'zaposlenima', 'nepristrano' for 'nepristrasno').
CONSOLIDATED_DIFFERS: set[tuple[str, str]] = {
    ("čl. 32i", "(2) Član Vij"), ("čl. 32j", "(1) Član Vij"), ("čl. 32j", "b) redovno p"), ("čl. 32j", "g) postupati"),
    ("čl. 32j", "l) pružiti s"), ("čl. 32n", "Član Vijeća "), ("čl. 32p", "U skladu s č"), ("čl. 32r", 'Pod "privatn'),
    ("čl. 32u", "(4) U slučaj"), ("čl. 32v", "(2) Zahtjev "), ("čl. 32v", "(5) Nije dop"), ("čl. 32z", "(1) Predsjed"),
    ("čl. 32z", "(5) Član Vij")}

ACT = {
    "jurisdiction": "state",
    "slug": "poslovnik-visokog-sudskog-i-tuzilackog-vijeca-bosne-i-hercegovine",
    "title": "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, "
               "26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    "url": GAZETTE + "XO21E1tq96Y=",
    "published": {"issue": "55/13", "date": "2013-07-15",
                  "source": "act list of Službeni glasnik BiH 55/13 on sluzbenilist.ba (gazette_toc.py, MH-1790)"},
    "start": FIRST,
    "end": "Član 51.",
    "layout": {"allow_irregular": True},   # the excerpt starts at čl. 32i; the letters are checked by numbering_gaps
    "numbering_gaps": ["čl. 32i does not follow čl. 0"] + [f"čl. 32{b} does not follow čl. 32{a}" for a, b in zip(LETTERS, LETTERS[1:])],
    "amendments": [
        {"act": "68/21", "file": "68-21.html", "url": GAZETTE + "Ot5uMVggztz5k76kjn45hKSw="},
        {"act": "27/24", "file": "27-24.html", "url": GAZETTE + "T1oquRXW7ps="}],
    "also": [COUNCIL],
    "notes": [
        "Rules of procedure of the High Judicial and Prosecutorial Council under čl. 16 of the law on the Council. Excerpt: only Odjeljak J "
        "(Prava, dužnosti i odgovornost članova Vijeća, čl. 32i to 32o) and Odjeljak K (Sprečavanje sukoba interesa i izuzeće, čl. 32p to "
        "32z) of Poglavlje I (MH-1790).",
        "These sections took the place of the Pravilnik o sukobu interesa članova Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine "
        "(Službeni glasnik BiH 61/14, act page bz2B4QZtvrs= of sluzbenilist.ba), which 35/21 čl. 53 ended when 35/21 entered into force, "
        "eight days after its publication on 11. 6. 2021 (čl. 54).",
        "Text: 35/21 čl. 50, which inserted čl. 32a to 32z, with 68/21 (9. 11. 2021) and 27/24 (19. 4. 2024) applied; all three from their act "
        "pages. sluzbenilist.ba says of them that the act 'nije unešen na bosanskom jeziku'; the Latin text it shows is the one taken "
        "(its wording is Bosnian).",
        "68/21 čl. 4 and 5 (čl. 32r, 32s) are not in the edit list: 27/24 čl. 15 and 16 replaced both articles as a whole. 27/24 čl. 14 "
        "deleted the čl. 32o of 35/21 (the definition of a conflict of interest, now čl. 10a of the law) and čl. 13 put another čl. 32o in "
        "Odjeljak J. There is no čl. 32q.",
        "Compared with the consolidated text the Council posts on its site ('Prečišćeni tekst', September 2026, 55/13 to 66/26, the last of "
        "source_urls, an old Word file): same articles, paragraphs and items; it has other words in a few lines (CONSOLIDATED_DIFFERS in the "
        "recipe), none of which changes the meaning. The gazette's words are kept. By that text and the act pages read, no act after 27/24 "
        "changed these articles.",
        "Kept as printed: 'iz stava (1) tačka d) ovog člana' (čl. 32j st. 5; the duties are listed in st. 2); 'razlozima za izuzeće' (čl. 32l "
        "st. 2, where the other paragraphs say 'razrješenje'); 'Odluke iz st. (4) i (5)' (čl. 32o st. 7; the decision changing a suspension is "
        "in st. 6).",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2013 to 2026 (gazette_toc.py --gazette bih, body VISOKO, "
        "2026-12-25). Issues whose list was not conclusive: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, "
        "65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, "
        "34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. The Council's "
        "consolidated text lists the same acts as found here.",
    ],
}
CHAPTER = "POGLAVLJE I – ORGANIZACIJA I NAČIN RADA VIJEĆA"   # 35/21 čl. 50 names it; its title as the consolidated text prints it


def chapter(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        a["part"] = f"{CHAPTER} / {a['part']}"
    return ["The title of Poglavlje I in 'part' is taken from the Council's consolidated text; 35/21 čl. 50 names the chapter by number."]


ACT["fix"] = chapter


def norm(line: str) -> str:
    return re.sub(r"\s+", " ", line.translate(str.maketrans("„“”", '"""'))).strip()


def compare(articles: list[dict], offline: bool) -> None:
    """Stops when a line of čl. 32i-32z differs from the Council's consolidated text and is not listed."""
    path = labour_bylaws.folder(ACT) / "raw" / "precisceni-tekst.doc"
    if not offline:
        path.write_bytes(labour_bylaws.fetch(COUNCIL))
    paragraphs = [line for p in doc_paragraphs(path.read_bytes()) for line in p.split("\n")]
    lines = [norm(p) for p in paragraphs if p.strip()]
    lines = lines[max(i for i, x in enumerate(lines) if x == norm(FIRST)):]
    lines = lines[:next(i for i, x in enumerate(lines) if x.startswith("POGLAVLJE II"))]
    theirs = {a["article"]: a for a in split_articles(lines, allow_irregular=True)}
    if list(theirs) != [a["article"] for a in articles]:
        raise SystemExit(f"the consolidated text has other articles: {list(theirs)}")
    found = set()
    for a in articles:
        flat = [[norm(x) for p in t["paragraphs"] for x in p.split("\n")] for t in (a, theirs[a["article"]])]
        if norm(a["heading"]) != norm(theirs[a["article"]]["heading"]):
            raise SystemExit(f"{a['article']}: other title in the consolidated text")
        for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, *flat, autojunk=False).get_opcodes():
            if op == "equal":
                continue
            found.add((a["article"], flat[0][i1][:12]))
            if (a["article"], flat[0][i1][:12]) not in CONSOLIDATED_DIFFERS:
                print("DIFFERS", a["article"], "\n  gazette:", "\n    ".join(flat[0][i1:i2]), "\n  council:", "\n    ".join(flat[1][j1:j2]))
    if found != CONSOLIDATED_DIFFERS:
        raise SystemExit(f"CONSOLIDATED_DIFFERS is wrong: {sorted(found ^ CONSOLIDATED_DIFFERS)}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    offline = parser.parse_args().offline
    procurement.build_act(ACT, offline)
    base = labour_bylaws.folder(ACT)
    articles = [json.loads(x) for x in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["excerpt"] = {
        "chapters": sorted({a["part"] for a in articles}),
        "left_out": [[1, 121]],
        "note": "Only Odjeljak J and K of Poglavlje I (čl. 32i to 32z) are ingested, the rules on the duties, removal, conflict of "
                "interest and recusal of members of the Council. The other articles, čl. 1 to 32h and 33 to 121 (with any lettered "
                "article), are not."}
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    compare(articles, offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
