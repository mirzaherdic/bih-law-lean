#!/usr/bin/env python3
"""Ingests the state bylaws on the price of travel documents and on their issue in a shorter time (86/14; MH-972).

  python3 scripts/corpus/state_travel_document_bylaws.py [--offline]

Two bylaws of the Zakon o putnim ispravama Bosne i Hercegovine, from the free act pages of sluzbenilist.ba, 6 articles each:

  - Pravilnik o cijeni putnih isprava (Council of Ministers of BiH, čl. 28 st. 4 of the law);
  - Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog (Ministry of
    Civil Affairs of BiH, čl. 19 st. 5 of the law).

Each article is compared, whitespace and dashes removed, with the free whole-issue PDF of 86/14. The page
prints the amounts of the price list (Pravilnik čl. 2) on lines of their own and breaks two of its rows; each row is put on one
line here. --offline re-splits the originals in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from state_travel_document_bylaws_notes import NOTES  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=86&NivoIzdavanja_FK=1&GodinaIzdanja=2014"
ACTS = {
    "pravilnik-o-cijeni-putnih-isprava": {
        "title": "Pravilnik o cijeni putnih isprava", "akt": "PY6Tj32FaEk=", "end": "VM broj 174/14"},
    "uputstvo-o-postupku-cijeni-i-nadleznosti-organa-za-izdavanje-putnih-isprava-u-roku-kracem-od-propisanog": {
        "title": "Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog",
        "akt": "pgztz5k76kjn45hAEtODLhSo=", "end": "Broj 06-2-30-4-121/14"},
}

INTRO = "Ovim Pravilnikom utvrđuje se cijena putnih isprava kao što slijedi:"


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–­]", "", text)


def price_rows(lines: list[str]) -> list[str]:
    """The price list with each row on one line: 'b) Službeni pasoš' + '40 KM'."""
    out: list[str] = []
    for line in lines:
        if out and (re.fullmatch(r"\d+ KM", line) or out[-1].endswith((" od", " rokom"))):
            out[-1] += " " + line
        else:
            out.append(line)
    if INTRO in out:   # the rows b) to j) would be read as titles: the list goes into its paragraph
        first = out.index(INTRO)
        last = next(i for i, line in enumerate(out) if i > first and line.startswith("Član "))
        out[first:last] = ["\n".join(out[first:last])]
    return out


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    page, pdf = folder / "raw" / "akt.html", folder / "raw" / "86-14.pdf"
    url = AKT + spec["akt"]
    if not offline:
        page.parent.mkdir(parents=True, exist_ok=True)
        page.write_bytes(fetch_act.download(url)[0])
        pdf.write_bytes(fetch_act.download(ISSUE)[0])
    lines = fetch_act.lines_of(page.read_bytes(), "akt.html", "text/html")
    last = next(i for i, line in enumerate(lines) if line.startswith(spec["end"]))
    articles = fetch_act.split_articles(price_rows(lines[:last]))
    if [a["article"] for a in articles if a["article"].startswith("čl.")] != [f"čl. {n}" for n in range(1, 7)]:
        raise SystemExit(f"{slug}: unexpected articles")
    printed = squeeze(" ".join(pdf_text.pdf_lines(pdf.read_bytes())))
    for a in articles:
        for line in "\n".join(a["paragraphs"]).split("\n"):
            if squeeze(line) not in printed:
                raise SystemExit(f"{slug} {a['article']}: not in the issue's PDF: {line!r}")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": "Službeni glasnik BiH 86/14",
        "source_urls": [url, ISSUE],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": "86/14", "date": "2014-11-04", "source": f"the masthead of the issue's PDF ({ISSUE})"},
        "notes": NOTES[slug],
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    for slug in ACTS:
        build(slug, offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
