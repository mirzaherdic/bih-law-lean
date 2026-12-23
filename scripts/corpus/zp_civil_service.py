#!/usr/bin/env python3
"""Ingests the civil service law of Županija Posavska (MH-934) from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_civil_service.py [--dump]

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj, 9/13, with the amending
laws 11/13, 2/14 and 6/17 applied (scripts/corpus/amendments/canton-posavski-<slug>.json).

Source and lines as in zp_education.py, whose functions this recipe uses: whole issues from the Government's Proton Drive
share, only the pages of the law read (PAGES), lines joined into paragraphs where a line reaches its column's right edge,
wrong code points of the issues' fonts corrected. The act prints its article titles without brackets, so it is split here
(split_act): the line under 'Članak N' is the title unless the article is in UNTITLED (checked); a line '(1)' starts a
paragraph; list items and the lines under them stay with it. Every line of the text is kept.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_civil_service_notes import NOTES  # noqa: E402

SLUG = "zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj"
FOLDER = ROOT / "corpus" / zp.JURISDICTION / SLUG
TITLE = "o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"

ISSUES = {
    "9/13": {"file": "nn-zp-2013-09.pdf", "folder": "2010-2019/2013", "name": "Narodne Novine NN Broj 9-13.pdf",
             "date": "2013-11-20", "masthead": "Godina 18 Broj 9 Orašje, 20. studeni 2013. godine",
             "sha256": "afbb50794b55cf0f973658648131b92c2b5092b429bc7a78aa8db4f4b9bd44c7", "translate": zp.WRONG},
    "11/13": {"file": "nn-zp-2013-11.pdf", "folder": "2010-2019/2013", "name": "Narodne Novine NN Broj 11-13.pdf",
              "sha256": "0c5216fd36039dc55b4bca7209cfaa221ceac8f9f8f99e9d9de1556c9a40f74c", "translate": zp.WRONG},
    "2/14": {"file": "nn-zp-2014-02.pdf", "folder": "2010-2019/2014", "name": "Narodne Novine NN Broj 2-14.pdf",
             "sha256": "84d892aa8a39e500fa8c163ab673000491d19013c246a5083deea1ec04dca7a1", "translate": zp.WRONG},
    "6/17": {"file": "nn-zp-2017-06.pdf", "folder": "2010-2019/2017", "name": "Narodne novine ŽP broj 6_.pdf",
             "sha256": "00f70542f5c55dac78c108a5673db02b3b7bf0b7ea0b8f46dd626e66001084ee", "translate": zp.WRONG},
}
PAGES = {"9/13": (1, 20), "11/13": (1, 3), "2/14": (51, 54), "6/17": (22, 25)}   # first, last (1-based)
AMENDMENTS = ("11/13", "2/14", "6/17")
UNTITLED = tuple(f"čl. {n}" for n in (72, 78, 79, 80, 81, 82, 85, 86))
EXPECTED = 86          # before 2/14 inserts čl. 25a and 6/17 čl. 80a

# (line as the layout step gives it, the lines it is), each read on the page
SPLITS = (
    ("35. i 36. ovog Zakona. Članak 23", ("35. i 36. ovog Zakona.", "Članak 23")),
)
# titles printed over two lines: (end of the first, start of the second)
TITLE_LINES = (("stručne i druge službe koju osniva", "Vlada"), ("koji uz rad stekne VII.", "stupanj stručne spreme"))

ARTICLE = re.compile(r"^Članak (\d+)\.?$")
PART = re.compile(r"^(?:[IVX]+)\s?[.–-]?\s?[A-ZČĆŽŠĐ–-]")
SECTION = re.compile(r"^\d\.\s?[A-ZČĆŽŠĐ]{3}")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,.–-]+$")


def pages_of(raw: bytes, first: int, last: int) -> bytes:
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for page in reader.pages[first - 1:last]:
        writer.add_page(page)
    writer.write(out)
    return out.getvalue()


def read_issue(number: str) -> bytes:
    issue = ISSUES[number]
    path = FOLDER / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-934")
    return raw


def law_lines(number: str) -> tuple[list[str], list[str]]:
    """The lines of the law (base or amending) in its issue, from under its title to the signature block."""
    lines, hyphens, _ = zp.paragraph_lines(pages_of(read_issue(number), *PAGES[number]), ISSUES[number]["translate"])
    start = [i for i, line in enumerate(lines) if line == "ZAKON" and lines[i + 1].endswith(
        TITLE if number == "9/13" else "Zakona " + TITLE)]
    if len(start) != 1:
        raise SystemExit(f"{number}: the law's title found {len(start)} times")
    end = lines.index("Bosna i Hercegovina", start[0])
    body = lines[start[0] + 2:end]
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def split_act(lines: list[str]) -> list[dict]:
    lines = [part for line in lines for part in next(
        ((line[:-len(old)] + new[0], *new[1:]) for old, new in SPLITS if line.endswith(old)), (line,))]
    for a, b in TITLE_LINES:
        i = next(i for i, line in enumerate(lines) if line.endswith(a) and lines[i + 1].startswith(b))
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
    articles: list[dict] = []
    titles = {"part": "", "section": ""}
    open_title = ""
    fresh = False
    untitled = []
    for line in lines:
        heading = ARTICLE.match(line)
        if heading:
            a = {"article": f"čl. {heading[1]}", **{k: v for k, v in titles.items() if v}, "paragraphs": []}
            articles.append(a)
            fresh, open_title = True, ""
        elif SECTION.match(line):
            titles["section"], open_title = line, "section"
        elif PART.match(line) and not ARTICLE.match(line) and CAPS.match(line):
            titles, open_title = {"part": line, "section": ""}, "part"
        elif open_title:
            if not CAPS.match(line):
                raise SystemExit(f"a line under a title is not in capitals: {line[:80]!r}")
            titles[open_title] += " " + line
        elif fresh and a["article"] not in UNTITLED:
            if re.search(r"[:;]$|\w{4}\.$", line) or line.startswith("("):
                raise SystemExit(f"{a['article']}: {line[:80]!r} is no title")
            a["heading"] = line
            a["paragraphs"] = a.pop("paragraphs")   # the title stands before the paragraphs in the entry
            fresh = False
        elif re.match(r"^\(\d+\) ", line) or not a["paragraphs"] or (a["article"], line) in UNNUMBERED:
            a["paragraphs"].append(line)
            fresh = False
        else:
            a["paragraphs"][-1] += "\n" + line
    return articles


# a paragraph printed without its number between numbered ones
UNNUMBERED = {("čl. 74", "Povjerenstvo za državnu službu obavlja slijedeće poslove:")}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments, write nothing")
    args = parser.parse_args()
    lines, hyphens = law_lines("9/13")
    articles = split_act(lines)
    if args.dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False, indent=1))
        return 0
    if check_sequence(articles) or count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    texts = {}
    for number in AMENDMENTS:
        # 2/14 types the letter l for the digit 1 in '7.(l)a)l)' and '25.a(l)'; 6/17 sets the full stop that ends a new
        # paragraph after its closing quotation mark
        text = " ".join(" ".join(law_lines(number)[0]).split())
        texts[number] = text.replace("(l)", "(1)").replace("a)l)", "a)1)").replace("“.", ".“")
    edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    issue = ISSUES["9/13"]
    meta = {
        "title": "Zakon " + TITLE,
        "jurisdiction": zp.JURISDICTION,
        "rank": "law",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(ISSUES),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": "9/13", "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {k: ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in ISSUES},
        "notes": NOTES + ([
            "Hyphens at line ends were kept (the gazette divides no word at a line end): " + ", ".join(hyphens) + "."]
            if hyphens else []) + [
            "Edits applied: " + "; ".join(log) + "."],
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
