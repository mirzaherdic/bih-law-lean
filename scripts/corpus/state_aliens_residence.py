#!/usr/bin/env python3
"""Ingests the state Pravilnik o ulasku i boravku stranaca, 25/16 with 83/22 and 57/24 (MH-1722).

  python3 scripts/corpus/state_aliens_residence.py [--offline]

The three texts are the free act pages of sluzbenilist.ba. Every line is looked up, whitespace, dashes and quotation
marks removed, in the free PDF of the whole issue; a line that is not there fails the run (PAGE_FAULTS puts the page's own
slips right from the PDF). The amending acts are applied by amend.py from
scripts/corpus/amendments/state-pravilnik-o-ulasku-i-boravku-stranaca.json; each text an edit puts in is looked up in
the amending act. The forms (Obrazac 1 to 25) are left out. --offline re-splits the originals in raw/ (git-ignored).
Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
import unicodedata
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
from state_identity_bylaws import AKT, CYRILLIC, ISSUE, body, compare, split, squeeze, texts_of  # noqa: E402

SLUG = "pravilnik-o-ulasku-i-boravku-stranaca"
FOLDER = HERE.parent.parent / "corpus" / "state" / SLUG
AKTS = {"25/16": "CzpjWXFhAes=", "83/22": "gtFZgztz5k76kjn45hjWtguQ=", "57/24": "qDfTYFSXSjE="}
INSERTED = ["28a", "29a", "49a", "71a", "71b"]
# Faults of an act page put right from the issue's PDF: (issue, text on the page, text in the PDF).
PAGE_FAULTS: list[tuple[str, str, str]] = [
    ("57/24", "i ne obavlja poslove ili pruža\n", "i ne obavlja poslove ili pruža usluge poslodavcima na teritoriji BiH)\n"),
    ("57/24", "visoko\x1f školska", "visoko školska"),
    ("25/16", "Osnov za odobrenjeprivremenog boravka i", "Osnov za odobrenje privremenog boravka i"),
    ("25/16", "Odjeljak C. Privremeni boravka po", "Odjeljak C. Privremeni boravak po"),
    ("25/16", "ODOBRENJE ILI PRODUŽENJE BORAVKA U BIH\n", "ODOBRENJE ILI PRODUŽENJE BORAVKA U BiH\n"),
]
NOTES = [
    "Issued by the Ministry of Security of BiH under čl. 142 st. 1 tač. a, b, c, čl. 40 st. 6 and čl. 104 st. 1 of the Zakon o strancima "
    "(corpus/state/zakon-o-strancima); 30. 3. 2016 (Broj 06-02-1-7800/15). In force on the eighth day after publication (čl. 97). It "
    "replaces the rulebook of the same title of 27/13 (čl. 96). Amended by 83/22 (Broj 06-02-2-7016/22) and 57/24 (Broj 06-02-1-7707-18/23), "
    "each in force on the eighth day after publication: not an official consolidated text, the amendments are applied by "
    "scripts/corpus/state_aliens_residence.py from scripts/corpus/amendments/. (MH-1722)",
    "Source: the act pages of sluzbenilist.ba (free HTML), whose header says 'Ovaj akt nije unešen na bosanskom jeziku' though the text is the "
    "Bosnian one. Every line was looked up, whitespace, dashes and quotation marks removed, in the free PDF of the whole issue. The page of "
    "57/24 cuts the title of čl. 71b, that of 25/16 misprints three division titles: taken from the PDF. The forms (Obrazac 1 to 25, replaced by 57/24 čl. 37) are left out.",
    "How amendments were read: 83/22 changed čl. 73, which 57/24 čl. 27 then replaced whole. 57/24 čl. 15 replaces the words 'Efektivna veza … "
    "uže porodice' by words that end with a colon, which takes the place of the printed one (čl. 35 st. 2). 57/24 čl. 18 adds a paragraph (2) "
    "to čl. 40, whose first paragraph carries no number. 57/24 čl. 19 and 24 delete čl. 41 tač. f and čl. 63 tač. e without relettering, so "
    "čl. 63 goes from d) to f). 57/24 čl. 31 closes no quotation mark after the text it adds to čl. 79 st. 2; the words are taken to the end.",
    "Kept as printed: čl. 20 st. 9 cites čl. 17 for the way a visa "
    "sticker is entered (it is in čl. 16); čl. 75 st. 4 and čl. 77 st. 3 cite 'člana (5)' and 'članom (4)'; čl. 62 st. 2 'stave (1)'.",
    "Amendments: the act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py --gazette bih, 2026-12-25) list no other act that amends or "
    "repeals this one; issues whose page lists no act and whose PDF was not conclusive are not covered (corpus/sources/state--registers-and-travel.md, MH-1722).",
]


def page_lines(raw: bytes, issue: str) -> list[str]:
    # part of 57/24 (čl. 18) is typed with combining marks: composed here
    text = "\n".join(unicodedata.normalize("NFC", line).translate(CYRILLIC)
                     for line in fetch_act.lines_of(raw, "akt.html", "text/html"))
    for number, old, new in PAGE_FAULTS:
        if number == issue:
            if text.count(old) != 1:
                raise SystemExit(f"{issue}: page fault found {text.count(old)} times: {old!r}")
            text = text.replace(old, new)
    return text.split("\n")


def divided(lines: list[str], before: list[str]) -> list[dict]:
    """The articles, each under its chapter (POGLAVLJE) and section (Odjeljak) titles."""
    chapter, section, parts, kept = "", "", [], []
    for line in before + lines:
        if line.startswith("POGLAVLJE "):
            chapter, section = line, ""
        elif line.startswith("Odjeljak "):
            section = line
        elif re.match(r"Član\.? \d+\.$", line):
            parts.append(" / ".join(t for t in (chapter, section) if t))
            kept.append(line.replace("Član. ", "Član "))
        elif kept:
            kept.append(line)
    return [{"article": a["article"], "part": part, **{k: v for k, v in a.items() if k != "article"}}
            for a, part in zip(split(kept), parts, strict=True)]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    (FOLDER / "raw").mkdir(parents=True, exist_ok=True)
    urls = {}
    for issue, akt in AKTS.items():
        number, year = issue.split("/")
        urls[f"akt-{number}-{year}.html"] = AKT + akt
        urls[f"{number}-{year}.pdf"] = ISSUE.format(number, year)
    if not offline:
        with ThreadPoolExecutor(3) as pool:
            for name, data in zip(urls, pool.map(lambda url: fetch_act.download(url)[0], urls.values())):
                (FOLDER / "raw" / name).write_bytes(data)
    problems, texts, before = [], {}, []
    for issue in AKTS:
        name = issue.replace("/", "-")
        lines = page_lines((FOLDER / "raw" / f"akt-{name}.html").read_bytes(), issue)
        texts[issue], _ = body(lines)
        problems += compare(SLUG, issue, texts[issue], (FOLDER / "raw" / f"{name}.pdf").read_bytes())
        if issue == "25/16":
            before = [line for line in lines[:lines.index("Član 1.")] if line.startswith("POGLAVLJE ")]
    articles = divided(texts["25/16"], before)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 98)]:
        problems.append(f"unexpected articles {[a['article'] for a in articles]}")
    edits = json.loads((HERE / "amendments" / f"state-{SLUG}.json").read_text(encoding="utf8"))
    for edit in edits:
        source = squeeze(" ".join(texts[edit["by"].split(" ")[0]]))
        put_in = texts_of(edit) + edit.get("paragraphs", []) + ([edit["article"]["heading"]] if edit["op"] == "insert_article" else [])
        problems += [f"{edit['by']}: not in the amending act: {t!r}" for t in put_in if squeeze(t) not in source]
    amend.apply(articles, edits)
    meta_file = FOLDER / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": "Pravilnik o ulasku i boravku stranaca", "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join(AKTS), "source_urls": list(urls.values()),
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": "25/16", "date": "2016-04-08",
                      "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py)"},
        "notes": NOTES,
    }
    if meta["articles"] != 97 + len(INSERTED):
        problems.append(f"{meta['articles']} articles")
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{SLUG}: {meta['articles']} articles")
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
