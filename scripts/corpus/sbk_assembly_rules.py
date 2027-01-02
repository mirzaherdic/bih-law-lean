#!/usr/bin/env python3
"""Ingests the rules of procedure of the Assembly of Srednjobosanski kanton (MH-2132).

  python3 scripts/corpus/sbk_assembly_rules.py [--offline]

Poslovnik Skupštine Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 3/04, with the decisions 6/13 and 16/20: the Assembly's own file
(Bosnian edition, November 2026), which prints the three texts one after the other. The rules are split by fetch_act, and the two decisions are applied by
amend.py (scripts/corpus/amendments/canton-srednjobosanski-poslovnik-skupstine-srednjobosanskog-kantona.json); every inserted text must stand in the
decisions' own pages. --offline uses the file in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, lines_of, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "poslovnik-skupstine-srednjobosanskog-kantona"
URL = "https://skupstina.sabor.sbk-ksb.gov.ba/images/Poslovnici/bosanski_jezik_poslovnik_skupstine_final.pdf"
SHA256 = "906cc3de6bcd3de8d6ba49acfc45b8c333a8ee75c42acb828b2f18cd2efafb4b"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
MASK = "\x01"   # before a list item the splitter would read as a lettered sub-title

# Paragraphs the splitter breaks or runs together at a line end: (article, joined by '\n\n' as split, as printed).
FIXES = [
    ("čl. 1", "(u daljnjem tekstu:\n\nUstav Kantona)", "(u daljnjem tekstu: Ustav Kantona)"),
    ("čl. 2", "(u daljnjem tekstu:\n\nVlada)", "(u daljnjem tekstu: Vlada)"),
    ("čl. 9", "Srba Ako u Skupštini", "Srba\n\nAko u Skupštini"),
    ("čl. 8", "izjave koja glasi:\n\n\"Svečano", "izjave koja glasi:\n\"Svečano"),
    ("čl. 8", "Bosne i Hercegovine.'' Procedura", "Bosne i Hercegovine.''\n\nProcedura"),
    ("čl. 80", "sjednici Skupštine Za povredu", "sjednici Skupštine\n\nZa povredu"),
    ("čl. 34", " Prijedlozi Zakonodavno-pravne komisije koji", "\n\nPrijedlozi Zakonodavno-pravne komisije koji"),
    ("čl. 105", " Izuzetno, ako se ukaže", "\n\nIzuzetno, ako se ukaže"),
]

NOTES = [
    "Rules of 16. 2. 2004 (Broj: 01-02-106/04), published in 3/04 (15. 3. 2004), in force 23. 3. 2004 (the file's footnote 1; čl. 236), with two decisions applied here by amend.py: 6/13 (25. 4. 2013; čl. 86) "
    "and 16/20 (31. 12. 2020; čl. 33, 45a, 84).",
    "Text: the Assembly's own file ('Travnik, novembra 2026. godine'), which prints the rules of 2004 and the two decisions one after the other, not consolidated; not the gazette's pages. The Assembly's site names the same three "
    "issues (page 'Javnost rada').",
    "Amendment check: the file of November 2026 names no later decision; the gazette's issues were not searched for one.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovoga člana').",
    "Bosnian edition; the Croatian and Serbian ones were not compared. Preamble and signature left out.",
]


def read(raw: bytes) -> tuple[list[dict], str]:
    """The articles of 3/04 and the text of the two decisions after them."""
    lines = lines_of(raw, "x.pdf", "")
    end = next(i for i, line in enumerate(lines) if line.startswith("Broj: 01-02-106/04"))
    start = next(i for i, line in enumerate(lines) if line.startswith("I. OPĆE ODREDBE"))
    body, listing = [], False
    for line in lines[start:end]:
        if re.fullmatch(r"(Stalna|Povremena) radna tijela Skupštine su:", line):
            listing = True
        elif not re.match(r"[a-z]{1,2}\) ", line):
            listing = False
        body.append(MASK + line if listing and re.match(r"[a-z]{1,2}\) ", line) else line)
    articles = split_articles(body, line_paragraphs=True)
    for a in articles:
        a["paragraphs"] = "\n\n".join(a["paragraphs"]).replace("\n\n" + MASK, "\n").split("\n\n")
    return articles, " ".join(lines[end:])


def fix(articles: list[dict]) -> None:
    for name, broken, whole in FIXES:
        a = next(a for a in articles if a["article"] == name)
        text = "\n\n".join(a["paragraphs"])
        if text.count(broken) != 1:
            raise SystemExit(f"{name}: {broken!r} found {text.count(broken)} times: {text!r}")
        a["paragraphs"] = text.replace(broken, whole).split("\n\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / URL.rsplit("/", 1)[1], args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"SHA-256 {digest}, expected {SHA256}")
    articles, decisions = read(raw)
    if count_articles(articles) != 236 or check_sequence(articles):
        raise SystemExit(f"{count_articles(articles)} articles, expected 236; {check_sequence(articles)[:5]}")
    fix(articles)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    squeeze = lambda text: re.sub(r"\s+", "", text)  # noqa: E731
    for edit in edits:
        for text in edit["inserts"]:
            if squeeze(text) not in squeeze(decisions):
                raise SystemExit(f"{edit['by']}: not in the decisions' text: {text!r}")
    amend.apply(articles, edits)
    meta = {
        "title": "Poslovnik Skupštine Srednjobosanskog kantona", "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Službene novine Srednjobosanskog kantona 3/04, 6/13, 16/20", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "3/04", "date": "2004-03-15", "source": "footnote 1 of the Assembly's file ('broj 3/04 od 15. marta 2004. godine')"},
        "paragraphs_by_position": True,
    }
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
