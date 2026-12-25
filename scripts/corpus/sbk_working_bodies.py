#!/usr/bin/env python3
"""Ingests the decree of the Government of Srednjobosanski kanton on working bodies and the fees for work in them (MH-2073).

  python3 scripts/corpus/sbk_working_bodies.py [--offline]

Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela …, Službene novine Srednjobosanskog kantona 4/26 (item 305, 16 articles): the
whole issue on the Government's site, Bosnian edition, only the decree's pages read. --offline uses the file in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "uredba-o-nacinu-osnivanja-i-utvrdjivanju-visine-naknade-za-rad-radnih-tijela"
TITLE = ("Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca "
         "kantonalnih organa državne službe")
URL = "https://www.sbk-ksb.gov.ba/media/documents/NOVINEE%204-26.pdf"
SHA256 = "b02b475aadd0ace4110dfbef6a3a2e2ecbaeae22702c12cef2f81dcd00d6eb23"
PAGES = (286, 290)   # 0-based; pp. 1537-1540 of the issue
HEADER = "Broj 4 Službene novine Srednjobosanskog kantona"

# A sentence the source breaks over two lines (a page or line end), read as one paragraph. '- Vladi' (čl. 8 tač. 2) is a dash inside the sentence.
JOINS = [
    ("(u daljnjem tekstu:\nVlada)", "(u daljnjem tekstu: Vlada)"),
    ("ili iz reda\nizabranih", "ili iz reda izabranih"),
    ("a godišnje\n- Vladi", "a godišnje - Vladi"),
    ("u koje je imenovan i\nda je toj", "u koje je imenovan i da je toj"),
]

NOTES = [
    "Published in 4/26 (18. 3. 2026, item 305, Bosnian text on pp. 1537-1540; adopted by the Government at its 117th session on 12. 3. 2026, Broj: 01-02-1908/26). In force on the day after its publication, 19. 3. 2026 (čl. 16).",
    "Legal basis printed above the title: 'člana 31. Zakona o Vladi Srednjobosanskog kantona' (5/03, consolidated text, and 14/03) and 'člana 38. stava (2) Zakona o platama i naknadama u organima vlasti "
    "Srednjobosanskog kantona' (12/2025). The first is not in the corpus; the second was ingested in MH-2078. A bylaw of the Government.",
    "It has no clause ending an earlier act: čl. 14 gives 30 days to bring founding acts into line, čl. 15 finishes work already begun under the earlier rules. The earlier decision (3/05, 12/05) was ended the same day by a separate decision, "
    "4/26 item 366 (p. 1606; Broj: 01-11.7-1909/2026, in force on the day of its adoption, 12. 3. 2026).",
    "Cited by later acts under other wordings of the title ('Uredba o načinu osnivanja radnih tijela, koje osniva Vlada … i o utvrđivanju visine naknade za rad radnih tijela'), always as 4/26.",
    "Printed as published: čl. 1 '(daljnjem tekstu'; čl. 11 st. (2) has a second, unnumbered paragraph, in which 'na prijedlog premijera Srednjobosanskog kantona na prijedlog rukovodioca' lacks an 'ili' (st. (1) b) prints it); "
    "čl. 15 'do stupanja ove Uredbe' lacks 'na snagu'.",
    "Amendment check (2026-12-25, MH-2073): the texts of 5/26 to 15/26 hold no act amending, correcting or ending it.",
    "Bosnian edition; the Croatian and Serbian ones were not compared. Preamble and signature left out.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / "sn-sbk-4-26.pdf", args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"4/26: SHA-256 {digest}, expected {SHA256}")
    lines, hyphens = usk.joined_lines(sbk.some_pages(raw, *PAGES), breaks=sbk.BREAKS)
    lines = [line for line in lines if not line.startswith(HEADER)]
    title = next(i for i, line in enumerate(lines) if "O NAČINU OSNIVANJA I UTVRĐIVANJU" in line)
    end = next(i for i in range(title, len(lines)) if usk.SIGNATURE.match(lines[i]))
    lines = usk.rejoin(lines[title:end], hyphens, breaks=sbk.BREAKS)[0]
    articles = usk.unmask(split_articles(usk.mask(lines)))
    if count_articles(articles) != 16 or check_sequence(articles):
        raise SystemExit(f"{count_articles(articles)} articles, expected 16; {check_sequence(articles)[:5]}")
    for a in articles:
        a["paragraphs"] = join(a["paragraphs"])
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Službene novine Srednjobosanskog kantona 4/26", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "4/26", "date": "2026-03-18", "source": "the issue's running header ('Broj 4 … 18. marta 2026. godine')"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


def join(paragraphs: list[str]) -> list[str]:
    text = "\x00".join(paragraphs)
    for broken, whole in JOINS:
        for form in (broken, broken.replace("\n", "\x00")):
            text = text.replace(form, whole)
    return text.split("\x00")


if __name__ == "__main__":
    sys.exit(main())
