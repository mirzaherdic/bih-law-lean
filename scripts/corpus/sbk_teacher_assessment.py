#!/usr/bin/env python3
"""Ingests the rulebook of Srednjobosanski kanton on assessing and advancing teachers and professional associates in
primary and secondary schools (MH-1222) from Službene novine Srednjobosanskog kantona.

  python3 scripts/corpus/sbk_teacher_assessment.py [--offline]

The base text is 7/21 (item 441); the amending rulebooks 4/22 (item 429), 6/23 (item 566) and 2/25 (item 226) are applied
by amend.py from scripts/corpus/amendments/canton-srednjobosanski-<slug>.json, and every word the edits insert is checked
to be in the amending act's text. Source: the whole issues on the Government's site, the Bosnian edition of each (`pages`
are those of the Bosnian text). The reading is sbk_education_acts.py's. The forms printed after the signature (Obrazac
1 – NP to 4 – O4) are left out; the notes say what they print beside the articles.

--offline uses the issues already in the act's raw/ folder.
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

import amend  # noqa: E402
import sbk_education_acts as acts  # noqa: E402
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

READ = "2026-12-23"
SLUG = ("pravilnik-o-ocjenjivanju-napredovanju-i-stjecanju-statusa-ucitelja-nastavnika-profesora-i-strucnih-saradnika-"
        "u-osnovnim-i-srednjim-skolama-u-srednjobosanskom-kantonu")
START = "P R A V I L N I K"

# Each issue: path on the site, file in raw/, SHA-256 of the file read, date (masthead), pages of the act (0-based first,
# end) and the line the act is cut after (its item number; 2/25 prints none before the Bosnian text, so the signature date
# of the rulebook before it).
ISSUES = {
    "7/21": {"path": "/media/documents/7-21%20sbk%20slubene%20novine%20sbk.pdf", "file": "sn-sbk-07-2021.pdf",
             "sha256": "e9ab37ca707cbe4b7f82b78a20eb2cffe85f56142d514befda165f4bd7d41744", "date": "2021-07-29",
             "pages": (319, 328), "after": "441"},
    "4/22": {"path": "/media/documents/sluzbene/2022/Slubene%20novine%20SBK%20br.%2004-2022.pdf",
             "file": "sn-sbk-04-2022.pdf",
             "sha256": "6d46f7868290d70ef5fc11e487bc938d9d35c087f402c6be6469ae8eef860dde", "date": "2022-05-10",
             "pages": (237, 240), "after": "429"},
    "6/23": {"path": "/media/documents/sluzbene/2023/Slubene%20novine%20SBK%20br.%2006-2023.pdf",
             "file": "sn-sbk-06-2023.pdf",
             "sha256": "0dda4ac0e0b178e1bdfbc85cfafcc92f168a88c608fb10233b67b7e27522d661", "date": "2023-05-22",
             "pages": (145, 148), "after": "566"},
    "2/25": {"path": "/media/documents/novine%202-25.pdf", "file": "sn-sbk-02-2025.pdf",
             "sha256": "9d9ae02f00631561c3d8d6a78c44a4a751b80a11c49a101aaf661959b13baf12", "date": "2025-01-31",
             "pages": (402, 405), "after": "22. novembra 2024."},
}

ACT = {
    "title": "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih "
             "saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
    "issue": "7/21", "pages": ISSUES["7/21"]["pages"], "after": "441", "start": START, "expected": 41,
    "compounds": ["odgojno-obrazovne", "odgojno-obrazovnim", "odgojno-obrazovnih", "odgojno-obrazovnog",
                  "odgojno-obrazovnoj", "odgojno-obrazovnom", "stručno-pedagoškog", "stručno-pedagoškom"],
    # the act's title, whose line 'I STJECANJU …' the splitter would read as a Part I, and the second line of the title
    # of Part II, divided inside a word ('NASTAVNI-' / 'KA')
    "drop": ["O OCJENJIVANJU, NAPREDOVANJU", "I STJECANJU STATUSA UČITELJA, NASTAVNIKA,",
             "PROFESORA I STRUČNIH SARADNIKA", "U OSNOVNIM I SREDNJIM ŠKOLAMA", "U SREDNJOBOSANSKOM KANTONU",
             "KA I STRUČNIH SARADNIKA"],
    "continues": (),
    "fixes": [("II. OCJENJIVANJE I VREDNOVANJE RADA NASTAVNI-",
               ["II. OCJENJIVANJE I VREDNOVANJE RADA NASTAVNIKA I STRUČNIH SARADNIKA"])],
}

NOTES = json.loads((HERE / "sbk_teacher_assessment_notes.json").read_text(encoding="utf8"))


def issue_url(number: str) -> str:
    return spatial.SITE + ISSUES[number]["path"]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def amending_text(number: str, folder: Path, offline: bool) -> str:
    lines, _ = usk.joined_lines(spatial.some_pages(fetch(number, folder, offline), *ISSUES[number]["pages"]))
    return " ".join(" ".join(spatial.cut(lines, ISSUES[number]["after"], START)).split())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in the act's raw/ folder")
    offline = parser.parse_args().offline
    folder = ROOT / "corpus" / spatial.JURISDICTION / SLUG
    articles, report = acts.act_articles(fetch(ACT["issue"], folder, offline), ACT)
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{count_articles(articles)} articles, expected {ACT['expected']}")
    edits = json.loads((HERE / "amendments" / f"{spatial.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {n: amending_text(n, folder, offline) for n in ISSUES if n != ACT["issue"]})
    log = amend.apply(articles, edits)
    meta = {
        "title": ACT["title"],
        "jurisdiction": spatial.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{spatial.GAZETTE_NAME} {', '.join(ISSUES)}",
        "published": {"issue": ACT["issue"], "date": ISSUES[ACT["issue"]]["date"],
                      "source": f"the masthead of the issue, {issue_url(ACT['issue'])}"},
        "source_urls": [issue_url(n) for n in ISSUES],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            f"Source: the whole issues of {spatial.GAZETTE_NAME} on the Government's site "
            f"({spatial.SITE}/index.php/dokumenti), the Bosnian edition: "
            + "; ".join(f"{n}, SHA-256 {ISSUES[n]['sha256']}" for n in ISSUES) + f". Read {READ}.",
            "Text as extracted (scripts/corpus/sbk_teacher_assessment.py): lines joined into paragraphs, the enacting "
            "clause above the title and the signature left out. Lines rejoined where the layout step broke a paragraph: "
            + "; ".join(report["joined"]) + ". Line-end hyphens, each a compound's, kept: " + ", ".join(report["kept"])
            + "; the title of Part II, divided 'NASTAVNI-' / 'KA', joined.",
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("consolidation", "norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
