#!/usr/bin/env python3
"""Ingests the spatial planning law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-786) from a transcribed scan.

  python3 scripts/corpus/hnk_spatial_planning.py [--offline]

Zakon o prostornom uređenju, Narodne novine HNŽ 4/04 (item 386), with 4/14 (čl. 45 st. 3 deleted) and 16/25 (a new čl. 50
st. (3)) applied (corpus/sources/canton-hercegovacko-neretvanski.md, "HNK: spatial planning and construction (MH-208)").
The Ministry of Construction and Spatial Planning posts 4/04 only as a scan with no text layer. The recipe

  1. checks the three files (SHA-256: the transcription was made from this copy of 4/04);
  2. reads the hand transcription (scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-prostornom-uredjenju-4-04.txt;
     its header explains the markers) and splits it: division titles to `part`, the titles printed above the article
     headings to `section`;
  3. applies the edit list scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-prostornom-uredjenju.json; the
     operative words of both amending laws and the inserted text are checked against the text layers of 4/14 and 16/25.

--offline uses the files already in the act's raw/ folder. The canton's construction law: hnk_spatial.py.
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

JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "zakon-o-prostornom-uredjenju"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
TRANSCRIPTION = HERE / "transcribed" / f"{JURISDICTION}-{SLUG}-4-04.txt"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
UPLOADS = "https://www.mgpu-hnk.gov.ba/wp-content/uploads/2026/04/"
REGISTER = "https://www.mgpu-hnk.gov.ba/hr/propisi-hr/"
PAGES = range(19, 39)
ARTICLES = 94

# Each file read (2026-12-22): its URL on the Ministry's site and the SHA-256 of the copy read.
FILES = {
    "nn-hnz-04-2004.pdf": (UPLOADS + "2004-broj-4-Narodne-novine-19-38.pdf",
                           "0b4a482717ed7f5d61088471bddee3578742ba67bf7310f0353ffd5bc6dba8ad"),
    "nn-hnz-04-2014.pdf": (UPLOADS + "2014-broj-4-Narodne-novine-26.pdf",
                           "75f30731548a1bec32414c0fa5a12d5a2f10ae9dfb03ac13fcad22365b342842"),
    "nn-hnz-16-2025.pdf": (UPLOADS + "2025-broj-16-Narodne-novine-3.pdf",
                           "f937ed03321e6d9273ac3d4d411a0999f988b8de125ab4b4fdd890c7f53972eb"),
}

# The amending laws: file, the second line of the title (the pages hold other acts too), the number under the signature,
# and the operative words the edits carry out.
AMENDING = {
    "4/14": ("nn-hnz-04-2014.pdf", "O IZMJENI ZAKONA O PROSTORNOM", "Broj: 02-01-XXXII-014/14",
             "U Zakonu o prostornom uređenju („Narodne novine HNŽ“, broj: 4/04), u članku 45. stavak 3. briše se."),
    "16/25": ("nn-hnz-16-2025.pdf", "O DOPUNI ZAKONA O PROSTORNOM", "Broj: 01-02-893/25",
              "broj: 4/04 i 4/14) u članku 50. iza stavka (2) dodaje se novi stavak (3) koji glasi:"),
}

PAGE = re.compile(r"^=== str\. (\d+)$")
ARTICLE = re.compile(r"^Članak (\d+)\.$")
DIVISION = re.compile(r"^[IVX]+\. [A-ZČĆĐŠŽ ]+$")
TITLE = re.compile(r"^\+TITLE(?:-PLAIN)?\+ (.+)$")
ITEM = re.compile(r"^(- |[a-d]\) |\d\. )")


def fetch(name: str, offline: bool) -> bytes:
    url, sha256 = FILES[name]
    raw = usk.fetch(url, FOLDER / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha256:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {sha256}")
    return raw


def lines_of(path: Path) -> list[str]:
    """The transcription's lines without its header and page markers, '+CONT+' lines joined to the paragraph they continue."""
    lines: list[str] = []
    pages: list[int] = []
    for line in path.read_text(encoding="utf8").splitlines():
        if line.startswith("#"):
            continue
        if page := PAGE.match(line):
            pages.append(int(page[1]))
        elif line.startswith("+CONT+ "):
            lines[-1] += " " + line.removeprefix("+CONT+ ")
        else:
            lines.append(line)
    if pages != list(PAGES):
        raise SystemExit(f"{path.name}: pages {pages}")
    return lines


def split(lines: list[str]) -> list[dict]:
    if lines[:2] != ["ZAKON", "O PROSTORNOM UREĐENJU"]:
        raise SystemExit(f"unexpected title {lines[:2]}")
    articles: list[dict] = []
    titles: dict[str, str] = {}
    open_article = False   # whether text may follow: not between a title and the next article heading
    for line in lines[2:]:
        if DIVISION.match(line):
            titles, open_article = {"part": line}, False
        elif title := TITLE.match(line):
            titles, open_article = {**titles, "section": title[1]}, False
        elif heading := ARTICLE.match(line):
            articles.append({"article": f"čl. {heading[1]}", **titles, "paragraphs": []})
            open_article = True
        elif not open_article:
            raise SystemExit(f"text outside an article: {line[:60]!r}")
        elif line.startswith("+LINE+ ") or ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line.removeprefix("+LINE+ ")
        elif line[0].isupper():
            articles[-1]["paragraphs"].append(line)
        else:
            raise SystemExit(f"{articles[-1]['article']}: unexpected line {line[:60]!r}")
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, ARTICLES + 1)]:
        raise SystemExit(f"the articles are not čl. 1 to {ARTICLES}")
    return articles


def amending_text(issue: str, offline: bool) -> str:
    """The amending law's text layer from its title to its number, whitespace collapsed."""
    name, title, number, operative = AMENDING[issue]
    lines, _ = usk.joined_lines(fetch(name, offline))
    start = lines.index(title)
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(number))
    text = " ".join(" ".join(lines[start:end]).split())
    if operative not in text:
        raise SystemExit(f"{issue}: {operative!r} not in the text")
    return text


NOTES = [
    "Original text: Narodne novine Hercegovačko-neretvanske županije 4/04 of 8. 6. 2004 (item 386, pages 19–38; adopted by the "
    "Assembly on 24. 5. 2004, Broj: 02-01-X-094/04), the Croatian edition. It enters into force on the eighth day after its "
    "publication (čl. 94): 16. 6. 2004. It names no earlier law it repeals.",
    "Amended by the Zakon o izmjeni Zakona o prostornom uređenju, 4/14 of 28. 4. 2014 (item 132, p. 24; Assembly, 7. 4. 2014, Broj: "
    "02-01-XXXII-014/14): 'u članku 45. stavak 3. briše se' (the paragraph that made the adoption of a municipality's planning "
    "document follow the procedure for its statute); in force on the eighth day after publication, 6. 5. 2014.",
    "Amended by the Zakon o dopuni Zakona o prostornom uređenju, 16/25 of 5. 11. 2025 (p. 1, after item 730; Assembly, 28. 10. 2025, "
    "Broj: 01-02-893/25): a new čl. 50 st. (3), works the law does not apply to (roof solar panels for own needs, dismountable "
    "charging points for at most two vehicles, low-voltage, PTT and utility connections); in force on the eighth day after "
    "publication, 13. 11. 2025. It cites the law as '4/04 i 4/14'.",
    "Source and reading: the Ministry's file of 4/04 is a scan of the gazette pages (20 pages, one JPEG of 1240 × 1752 pixels each, "
    "upside down) with no text layer. The text is transcribed by hand from the page images "
    "(scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-prostornom-uredjenju-4-04.txt), each page read twice, the "
    "second time enlarged; no word was illegible. There is no other copy to compare it with (searched in MH-208: the Ministry, the "
    "Assembly, the Government, the Wayback Machine, a web search). The words that occur fewer than three times in the rest of the "
    "corpus were listed before the second reading and checked in it. Both amending laws have a text layer, and the operative words are checked against it.",
    "The law numbers no paragraph and cites them by position ('stavka 1. ovoga članka'): each entry of 'paragraphs' is one printed "
    "paragraph with its list items (dashes, 'a)', '1.'). An indented line in small letters that ends the sentence of a list ('te drugi "
    "elementi …', čl. 19, 21, 23, 25, 38, 55, 71) is a line of that paragraph, not a paragraph: the references 'stavka 2.' (čl. 25 st. 3), "
    "'stavka 3.' (čl. 25 st. 4) and 'alineje od 2. do 9.' (čl. 55 st. 2, which counts it as the ninth indent) count so. Only the paragraph "
    "16/25 added to čl. 50 prints a number, '(3)'.",
    "The titles printed above the article headings are in `section`, up to the next title or division. Two are printed in ordinary type "
    "like a paragraph and read as titles: 'Prostorni plan područja posebnih obilježja od važnosti za jedinicu lokalne samouprave', under "
    "the last paragraph of čl. 15 and with no full stop, is the title of čl. 16; 'Odluka o pristupanju izradi ili izmjeni dokumenta "
    "prostornog uređenja', under the title of division IV, that of čl. 23.",
    "Čl. 9 prints 'prostorni planovi općina' as an indent of its own; it is the end of the indent before it ('za područja općina "
    "Županije, izuzev područja Grada - prostorni planovi općina'). Kept as printed. The references 'članka 9., stavka 1., alineja 5.' and "
    "'alineja 6.' (čl. 20 st. 2 and 3) count the two as one: alineja 5 is the urban area with the canton's seat, alineja 6 the "
    "settlements of urban type. Čl. 52 likewise prints the parts of the preliminary design as indents of the same level.",
    "Printed so and kept: 'vodoospkrbe' (čl. 14), 'energitika' (čl. 13), 'aktivosti' (čl. 17), 'korišćenje' (čl. 19), 'slučajevim' (čl. 21, "
    "22), 'urđenja', 'stvak' (čl. 22), 'a skladu sa člankom 26.' (čl. 38, for 'u skladu'), 'prostornog prostornog uređenja' (čl. 39), "
    "'previđeno' (čl. 47), 'zahtjevati' (čl. 52), 'mišljenju tijela' (čl. 53), 'propisom doneseni', 'u donosu na' (čl. 55), 'uvjeti "
    "zaštitu' (čl. 56), 'Izdavaje' (the title of čl. 57), 'u sukladu' (čl. 63), 'nakadno', 'uoženih', 'osobađanje' (čl. 65), 'koriste s "
    "namjenski' (čl. 66), 'prostorni-informacijski', 'prijedog' (čl. 70), 'zbog kalvarije' (čl. 71), 'inspekora' (the title of čl. 81), "
    "'samoprave' (čl. 85), 'kaznit će i odgovorna osoba' (čl. 86 st. 2), 'donosno' (čl. 89), 'donešeni', 'odrebama' (čl. 91), 'upravi "
    "postupak' (čl. 93). 'donošeja' (čl. 45) was in the paragraph 4/14 deleted.",
    "Čl. 85 prescribes criminal offences and čl. 86 economic offences; the text is left as published, whatever the canton's competence.",
    "Amendment check (2026-12-22, MH-786): the Ministry's register 'Propisi' (" + REGISTER + ") lists 'ZAKON O PROSTORNOM UREĐENJU "
    "(Narodne novine HNŽ/K, broj: 4/04, 4/14 i 16/25)'; the Assembly's yearly lists of adopted acts 1998–2024 show no other amending act "
    "(read in MH-208). Not checked: issues of 2025 and 2026 other than 16/25 (no free archive, no list posted); decisions of the "
    "Constitutional Court of the Federation published only in Službene novine FBiH.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-21/18 of 24. 9. 2019 (pid=625) refused the request of Jablanica on čl. 51 st. 1; no provision changed.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-16/11 of 8. 11. 2011 (86/11; Narodne novine HNK "
    "8/11) decided on Čitluk's right to local self-government in connection with the adoption of the spatial "
    "planning law; what it says of single articles is not known. The judgment itself was not read; it is known "
    "from the Court's own list of judgments not carried out (letter S-16-1/20 of 25. 2. 2020, "
    "parlamentfbih.gov.ba, 'odg_aner_5_sjednica.pdf').",
]


def write(articles: list[dict], log: list[str]) -> None:
    meta = {
        "title": "Zakon o prostornom uređenju",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25",
        "published": {"issue": "4/04", "date": "2004-06-08",
                      "source": "the running header of the issue's pages: 'utorak, 8. lipnja 2004. … Broj 4 - Strana 19'"},
        "source_urls": [url for url, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "paragraphs_by_position": True,
        "notes": NOTES + ["Files read (SHA-256): " + "; ".join(f"{url.rsplit('/', 1)[1]} {sha}" for url, sha in FILES.values()) + ".",
                          "Edits applied: " + "; ".join(log) + "."],
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = FOLDER / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")


def build(offline: bool) -> None:
    fetch("nn-hnz-04-2004.pdf", offline)
    articles = split(lines_of(TRANSCRIPTION))
    texts = {issue: amending_text(issue, offline) for issue in AMENDING}
    # the text layer prints ',,' after the number of the inserted paragraph; the edit leaves it out
    texts["16/25"] = texts["16/25"].replace("(3) ,, Odredbe", "(3) Odredbe")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    write(articles, amend.apply(articles, edits))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    build(parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
