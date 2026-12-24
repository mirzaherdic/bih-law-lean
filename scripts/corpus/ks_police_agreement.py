#!/usr/bin/env python3
"""Ingests the collective agreement of the Kanton Sarajevo Government and the police union (MH-1053), KS 13/26.

  python3 scripts/corpus/ks_police_agreement.py [--offline]

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo, Službene novine Kantona Sarajevo 13/26, pp.
28-38, čl. 1-82 with a 37a. The recipe

  1. reads the gazette pages 27-38 that the union, a party to the agreement, posts (text layer), checked by SHA-256;
  2. splits them into articles: '(1)' paragraphs, 'a)' items, the title in brackets under each 'Član N.', the table of čl. 29 in rows;
  3. compares čl. 76-82 word for word with page 38 of the same issue on the site of the Ministry for labour (mrsri.ks.gov.ba).

--offline reads the files in the act's raw/ folder. Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

AGENT = "Mozilla/5.0 (X11; Linux x86_64) corpus-fetcher"
JURISDICTION = "canton-sarajevo"
SLUG = "kolektivni-ugovor-izmedju-vlade-kantona-sarajevo-i-sindikata-policije-kantona-sarajevo"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
UNION = ("sindikat-policije-ks-13-26.pdf",
         "https://sindikatpolicijeks.co.ba/v3/wp-content/uploads/2026/05/Kolektivni-ugovor-policija-2026.pdf",
         "2844c8991c4004d26904b791f10c08ecf0e1aca7320c01fabd7ed51995f22f31")
MINISTRY = ("mrsri-ks-13-26-str-38.pdf",
            "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/13_26-Pravilnik-o-internim-kontrolama.pdf",
            "b84bf88106d2caa9bfbda061d1df6f1bcdc86018ea95fe2d415cf2d785cbd3aa")
ARTICLE = re.compile(r"Član (\d+a?)\.$")
PART = re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ ,]+$")
CAPITALS = re.compile(r"[A-ZČĆŽŠĐ ,]+$")
PARAGRAPH = re.compile(r"\((\d+)\) ")
ITEM = re.compile(r"[a-z]\) ")
ROW = re.compile(r" ?\b([IVX]+) (\D+?) (\d,\d\d)")
TABLE = ("PLATNI RAZRED ČIN", "KOEFICIJENT")
# Printed at a line end as 'prebivališta-' / 'boravišta' (pp. 33 and 34): the hyphen joins two words and is not a word division.
HYPHEN = ("prebivalištaboravišta", "prebivališta-boravišta", 2)

NOTES = [
    "Collective agreement, not a law or a bylaw: recorded with rank 'bylaw' because the schema has no rank for it. It is concluded under čl. 137 "
    "and 138 of the FBiH Zakon o radu by the Government of the Canton, as employer, and the police union, and must be in accordance with 'zakonom i "
    "drugim propisima' (Zakon o radu čl. 141 st. 1), so it stands below a law. Its own čl. 3 st. (3) applies the most favourable right where a "
    "right is regulated differently by the Zakon o radu, other regulations on employment or the agreement.",
    "Source: the pages 27–38 of Službene novine Kantona Sarajevo 13/26 of 2. 4. 2026 (text layer, running heads of the gazette) as the "
    "Sindikat policije Kantona Sarajevo, a party to the agreement, posts them on its site; not an official site, but a copy of the gazette's own "
    "pages. Čl. 76–82 were compared word for word with page 38 of the issue on the site of the canton's Ministry for labour, social policy, "
    "displaced persons and refugees (mrsri.ks.gov.ba): no difference. The other pages were not found on an official site. The act list on "
    "sluzbenilist.ba has the agreement and the Government's decision consenting to its text in 13/26.",
    "Signed on 25. 3. 2026 (Broj SPKS-61/26 and 02/01-30-10073-1/26), in force from that day, applied from 1. 1. 2026 to 31. 12. 2027 (čl. 81) and, without a "
    "new agreement, at most three months longer (čl. 74 st. (2)). It replaced the agreement 4/24 (čl. 82), which replaced 6/22 with 20/22; 4/24, 6/22 "
    "and the two before them are in corpus/ (MH-1580).",
    "Amendment check (2026-12-23): the act lists of Službene novine KS 2026 to 50/26 (scripts/corpus/gazette_toc.py --gazette ks --match POLICIJ) "
    "name no amendment.",
    "Kept as printed: čl. 37a between čl. 37 and 38; 'ovog ovog' (čl. 68 st. (1)), 'prekovremni' (čl. 15 st. (4)), 'incijativu' (čl. 73, 76), 'šrajka' and "
    "'najksanije' (čl. 57) and 'Kolektivim' (čl. 70). The rows of the table of čl. 29 are written one per line, cells "
    "joined by ' | '. 'prebivališta-boravišta' (čl. 42), printed over two lines, keeps its hyphen.",
    "References that no longer have their object: čl. 53 and 54 send conciliation and arbitration to the Zakon o radu, whose articles on them ceased with the "
    "Zakon o mirnom rješavanju radnih sporova 49/21 (corpus/notes/canton-sarajevo.md).",
]


def fetch(source: tuple[str, str, str], offline: bool) -> bytes:
    name, url, digest = source
    path = FOLDER / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": AGENT}), timeout=50) as response:
            path.write_bytes(response.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != digest:
        raise SystemExit(f"{name}: not the file this recipe was written for")
    return raw


def heading(line: str) -> tuple[str, str]:
    """The article's title in brackets, and the text the line goes on with."""
    if not line.startswith("(") or PARAGRAPH.match(line):
        raise SystemExit(f"no title: {line[:80]!r}")
    end = line.index(")") + 1
    return line[:end], line[end:].strip()


def table(lines: list[str]) -> list[str]:
    """The table of čl. 29: header and rows, which the text layer runs together."""
    at = lines.index(TABLE[0])
    if lines[at + 1] != TABLE[1]:
        raise SystemExit("čl. 29: header not as expected")
    rows = ROW.findall(lines[at + 2])
    if len(rows) != 10 or " ".join(" ".join(r) for r in rows) != lines[at + 2]:
        raise SystemExit(f"čl. 29: {len(rows)} rows read, or text left over")
    return lines[:at] + ["PLATNI RAZRED | ČIN | KOEFICIJENT"] + [" | ".join(r) for r in rows] + lines[at + 3:]


def split(lines: list[str], part: str = "") -> list[dict]:
    articles: list[dict] = []
    rows = False
    for line in lines:
        found = ARTICLE.match(line)
        if found:
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": "", "paragraphs": []})
            rows = False
            continue
        if PART.match(line):
            part, rows = line, False
            continue
        if CAPITALS.match(line) and articles and articles[-1]["part"] != part:   # the second line of a chapter's title
            part += " " + line
            continue
        a = articles[-1]
        if not a["heading"]:
            a["heading"], line = heading(line)
            if not line:
                continue
        paragraphs = a["paragraphs"]
        rows = rows or line.startswith("PLATNI RAZRED |")
        number = PARAGRAPH.match(line)
        if number and int(number[1]) == len(paragraphs) + 1:
            paragraphs.append(line)
        elif not paragraphs:
            paragraphs.append(line)
        elif ITEM.match(line) or rows:
            paragraphs[-1] += "\n" + line
        else:
            paragraphs[-1] += " " + line   # the rest of a sentence after a column, a page or a colon
    return articles


def words(articles: list[dict]) -> list[str]:
    return " ".join(" ".join([a["article"], a["heading"], *a["paragraphs"]]) for a in articles).split()


def build(offline: bool) -> None:
    lines = pdf_text.pdf_lines(fetch(UNION, offline))
    start = next(i for i, line in enumerate(lines) if line == "I - OPĆE ODREDBE")
    if lines[start - 3:start] != ["KOLEKTIVNI UGOVOR", "IZMEĐU VLADE KANTONA SARAJEVO I SINDIKATA", "POLICIJE KANTONA SARAJEVO"]:
        raise SystemExit("title not as expected")
    end = lines.index("Broj SPKS-61/26")
    preamble = lines[start - 4]
    if not preamble.startswith("Na osnovu člana 137. i 138. Zakona o radu"):
        raise SystemExit("preamble not as expected")
    text = "\n".join(table(lines[start:end]))
    if text.count(HYPHEN[0]) != HYPHEN[2]:
        raise SystemExit("prebivališta-boravišta: not as expected")
    articles = split(text.replace(HYPHEN[0], HYPHEN[1]).split("\n"))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 83:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    page = pdf_text.pdf_lines(fetch(MINISTRY, offline))
    official = split(page[:page.index("Broj SPKS-61/26")], "VIII")
    last = [a for a in articles if a["article"] in {f"čl. {n}" for n in range(76, 83)}]
    if len(official) != 7 or words(official) != words(last):
        raise SystemExit("čl. 76-82 differ from the Ministry's copy of page 38")
    articles.insert(0, {"article": "preambula", "paragraphs": [preamble]})
    meta = {
        "title": "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
        "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": "Službene novine Kantona Sarajevo 13/26",
        "source_urls": [UNION[1], MINISTRY[1]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "13/26", "date": "2026-04-02",
                      "source": "the running head of the pages ('Četvrtak, 2. 4. 2026.') and the act list on sluzbenilist.ba (2.4.2026)"},
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    build(parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
