#!/usr/bin/env python3
"""Ingests the collective agreement of the employees of the BPK Goražde Ministry of Internal Affairs (MH-1825), 2/26.

  python3 scripts/corpus/bpk_police_agreement.py [--offline]

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde, Službene novine BPK Goražde
2/26 of 3. 2. 2026, item 154, pp. 450-468. The gazette prints the act as page images, so its text is
transcribed/bpk-kolektivni-ugovor-mup-2-26.txt, typed from the images. The recipe

  1. reads the whole issue from bpkg.gov.ba, checked by SHA-256, and checks the running head (page number and date) of the 19 pages;
  2. splits the transcription into the preamble, čl. 1-73 and the annex 'Kriteriji'.

--offline reads the file in the act's raw/ folder. Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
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

import bpk_civil_service as bpk  # noqa: E402
import bpk_education as edu  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

TITLE = "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
SLUG = "kolektivni-ugovor-za-uposlenike-u-ministarstvu-za-unutrasnje-poslove"
FOLDER = ROOT / "corpus" / edu.JURISDICTION / SLUG
TEXT = HERE / "transcribed" / "bpk-kolektivni-ugovor-mup-2-26.txt"
URL = "https://bpkg.gov.ba/media/images/2011/07/novine-2-26-1.pdf"
SHA256 = "232553ea930c6d1610b2a77edd3f24a6b8a7d6ab4677097ae5ca181d4927762e"
FIRST_PAGE, LAST_PAGE, OFFSET = 450, 468, 217   # printed page 450 is page 234 of the file, index 233

PAGE = re.compile(r"=== str\. (\d+)$")
ARTICLE = re.compile(r"Član (\d+)\.$")
CHAPTER = re.compile(r"[IVX]+ [-–] [A-ZČĆŽŠĐ ,]+$")
SECTION = re.compile(r"(?:Odjeljak|ODJELJAK) [A-C]\) ")
PARAGRAPH = re.compile(r"\((\d+)\) ")
ANNEX = "KRITERIJI ZA ISKAZIVANJE PREKOBROJNIH UPOSLENIKA"
CONTINUED = "+CONT+ "

NOTES = [
    "Collective agreement, not a law or a bylaw: rank 'bylaw' because the schema has none for it. It is concluded under čl. 137 and 138 of the FBiH Zakon o "
    "radu and must be in accordance with 'zakonom i drugim propisima' (its čl. 141 st. 1), so it stands below a law.",
    "Source: the whole issue Službene novine BPK Goražde 2/26 (3. 2. 2026, item 154, pp. 450-468) on the Government's site. The pages of the act are images "
    "without a text layer (only the running heads have one): the text was typed from them by eye (MH-1825). The provisions that "
    "findings cite (čl. 9-13, 22, 24, 26, 31, 32, 36, 52, 63, Kriteriji II) were read against the images a second time, the others once; no comparison with the earlier agreements.",
    "Signed on 30. 1. 2026 (Broj 03-30-180-1/26 for the Government; 14/26 and 22/26 for the two unions, written by hand), in force from 4. 2. 2026, the day after "
    "publication, applied from 1. 2. 2026 (čl. 73) to 31. 12. 2026 (čl. 71 st. (1)) and, without a new agreement, at most 90 days longer (čl. 71 st. (3)). Earlier "
    "agreements, not in corpus/: 4/22 (item 349), 6/25 (item 615).",
    "The annex, the criteria for the list of surplus employees (čl. 10), is printed after the signatures on p. 468 and is the entry 'Kriteriji'; its points stand "
    "after ' | '. The table of čl. 34 is lines of its paragraph, one per grade.",
    "Kept as printed: 'postavljena' (čl. 7), 'ima pravo plaćeno odsustvo' (čl. 24 st. (1)), 'propisma' (čl. 27), 'predhodno' (čl. 31), 'prema mjestu' (čl. 32 st. (4), "
    "an empty space before it, where 'radnom' may be missing), 'Kolektivnog ugovorima pravo' (čl. 38 st. (3)), a loose 'i' at the end of čl. 37 st. (1) e), 'na nivou Kantonu' (čl. 40), "
    "'a čija je mjesto' (čl. 41), 'plaće u isplaćene' (čl. 42), no full stop at the end of čl. 44, 'socijlnog' and 'iz stave (1)' (čl. 52), 'su se dužni' (čl. 57), 'Sindilkalni' (čl. 62), "
    "'čije je član' and 'odnodno' (čl. 63), 'lica … ostvaruje' (čl. 67), 'primjenjivaće' (čl. 73), 'utvrdenim' (Kriteriji V c).",
    "Amendment check (2026-12-25): the text of the issues 3/26 to 15/26, in Latin and Cyrillic letters, was searched for 'kolektivn': no amendment, correction or "
    "repeal. Not searchable: pages printed as images. Not checked: issues after 15/26.",
]


def check_pages(offline: bool) -> None:
    raw = usk.fetch(URL, FOLDER / "raw" / URL.rsplit("/", 1)[1], offline)
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit("2/26: not the file read in MH-1825")
    for number in range(FIRST_PAGE, LAST_PAGE + 1):
        head = " ".join(pdf_text.pdf_lines(bpk.some_pages(raw, range(number - OFFSET, number - OFFSET + 1))))
        if not re.search(rf"\b{number}\b", head) or "2026" not in head:
            raise SystemExit(f"p. {number}: running head not as expected: {head[:120]!r}")


def lines_of() -> list[str]:
    """The transcription's lines, a paragraph carried over a page joined; the page marks must be 450 to 468."""
    pages, lines = [], []
    for line in TEXT.read_text(encoding="utf8").splitlines():
        page = PAGE.match(line)
        if page:
            pages.append(int(page[1]))
        elif line.startswith(CONTINUED):
            lines[-1] += " " + line[len(CONTINUED):]
        elif line.strip():
            lines.append(line.strip())
    if pages != list(range(FIRST_PAGE, LAST_PAGE + 1)):
        raise SystemExit(f"pages of the transcription: {pages}")
    return lines


def split(lines: list[str]) -> list[dict]:
    articles, chapter, section = [], "", ""
    for line in lines:
        found = ARTICLE.match(line)
        if found:
            articles.append({"article": f"čl. {found[1]}", "part": " / ".join(x for x in (chapter, section) if x), "heading": "", "paragraphs": []})
        elif CHAPTER.match(line):
            chapter, section = line, ""
        elif SECTION.match(line):
            section = line
        elif not articles[-1]["heading"]:
            if not (line.startswith("(") and line.endswith(")")) or PARAGRAPH.match(line):
                raise SystemExit(f"{articles[-1]['article']}: no title: {line[:80]!r}")
            articles[-1]["heading"] = line
        else:
            paragraphs, number = articles[-1]["paragraphs"], PARAGRAPH.match(line)
            if number and int(number[1]) != len(paragraphs) + 1:
                raise SystemExit(f"{articles[-1]['article']}: paragraph {number[1]} after {len(paragraphs)}")
            if number or not paragraphs:
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line   # an item or a row of the table
    return articles


def annex(lines: list[str]) -> dict:
    """The criteria, one paragraph per numbered section I to V."""
    paragraphs: list[str] = []
    for line in lines[1:]:
        if re.match(r"[IVX]+-[A-ZČĆŽŠĐ]", line):
            paragraphs.append(line)
        else:
            paragraphs[-1] += "\n" + line
    if len(paragraphs) != 5:
        raise SystemExit(f"Kriteriji: {len(paragraphs)} sections")
    return {"article": "Kriteriji", "heading": lines[0], "paragraphs": paragraphs}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the file already in raw/")
    check_pages(parser.parse_args().offline)
    lines = lines_of()
    at = next(i for i, line in enumerate(lines) if line.startswith(ANNEX))
    articles = split(lines[1:at])
    if check_sequence(articles) or count_articles(articles) != 73:
        raise SystemExit(f"{count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    articles = [{"article": "preambula", "paragraphs": [lines[0]]}, *articles, annex(lines[at:])]
    meta = {
        "title": TITLE, "jurisdiction": edu.JURISDICTION, "rank": "bylaw", "gazette": f"{edu.GAZETTE_NAME} 2/26", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 73,
        "published": {"issue": "2/26", "date": "2026-02-03", "source": "the running head of the pages ('Broj 2 – strana 450 … 3. februar/veljača 2026.')"},
        "source_files": {"2/26": {"sha256": SHA256}}, "notes": NOTES,
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {count_articles(articles)} articles and the annex")
    return 0


if __name__ == "__main__":
    sys.exit(main())
