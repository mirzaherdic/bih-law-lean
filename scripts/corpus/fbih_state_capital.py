#!/usr/bin/env python3
"""Ingests the FBiH decree on the Federation's powers in companies with state capital (MH-80).

  python3 scripts/corpus/fbih_state_capital.py [--offline]

Uredba o vršenju ovlaštenja u privrednim društvima sa učešćem državnog kapitala iz nadležnosti Federacije Bosne i
Hercegovine, 20/16, the decree Zakon o privrednim društvima čl. 247 st. 7 leaves the appointment and dismissal of supervisory
boards to. Text: the Bosnian pages of the Government of FBiH's register of decrees (its copies, not gazette pages).
Applied by amend.py: 69/17 (čl. 15 st. 1). 3/17, 9/17 and 96/17 change only the list of companies, which the register's page of
20/16 does not print; 101/22 replaces that list whole, and its text is the entry "Lista". The amending decrees 25/25 and 97/25
are NOT applied: the register gives only their titles. --offline reads the files in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
from fbih_register import text_lines  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles, download, split_articles  # noqa: E402

SLUG = "uredba-o-vrsenju-ovlastenja-u-privrednim-drustvima-sa-ucescem-drzavnog-kapitala-iz-nadleznosti-federacije-bosne-i-hercegovine"
TITLE = ("Uredba o vršenju ovlaštenja u privrednim društvima sa učešćem državnog kapitala iz nadležnosti Federacije "
         "Bosne i Hercegovine")
OLD = "https://fbihvlada.gov.ba/bosanski/zakoni/"
SOURCES = {
    "20-16.html": OLD + "2016/uredbe/10.html",
    "3-17.html": OLD + "2017/uredbe/1.html",
    "9-17.html": OLD + "2017/uredbe/2.html",
    "69-17.html": OLD + "2017/uredbe/11.html",
    "96-17.html": OLD + "2017/uredbe/17.html",
    "101-22.html": "https://fbihvlada.gov.ba/bs/30-uredba-o-izmjeni-uredbe-o-vrsenju-ovlastenja-u-privrednim-drustvima-"
                   "sa-ucescem-drzavnog-kapitala-iz-nadleznosti-federacije-bosne-i-hercegovine-14129",
}
REGISTER_2025 = ("https://fbihvlada.gov.ba/bs/hronoloski-registar-uredbi-objavljenih-u-sluzbenim-novinama-fbih-u-"
                 "2025-godini")
# Reading errors of the register's typed copy; the Croatian page (10h.html) prints each word right.
SLIPS = [
    ("evidenti\u00adranja", "evidentiranja"),
    ("dobijenirn", "dobijenim"),
    ("obavezuju će upute", "obavezujuće upute"),
    ("sagtasnosti", "saglasnosti"),
    ("okončanja, konkursne", "okončanja konkursne"),
    ("stava (I)", "stava (1)"),
    ("ili- je", "ili je"),
    ("osoba n privrednom", "osoba u privrednom"),
    ("kojern ovlaštenja", "kojem ovlaštenja"),
    ("učešća. državnog", "učešća državnog"),
    ("9., 10.. 11.,", "9., 10., 11.,"),
    ("Nadz0r", "Nadzor"),
]
EDITS = [{"op": "replace", "by": "69/17 čl. 1", "article": "čl. 15", "paragraph": 1, "old": "do šest mjeseci",
          "new": "do dvanaest mjeseci"}]
# Titles the splitter does not see: their start, the field they set, the first and the last article under them.
TITLES = [("II NEPOSREDNA OVLAŠTENJA", "part", 6, 16), ("1) Učešće u radu", "section", 6, 8),
          ("2) Izbor i nominiranje", "section", 9, 12), ("3) Davanje saglasnosti", "section", 13, 16)]
NOTES = [
    "INCOMPLETE: two amending decrees are missing, 25/25 (4. 4. 2025, 'o izmjenama i dopunama') and 97/25 (19. 12. 2025, 'o izmjenama'). "
    "The Government's register for 2025 (nos. 13 and 31) and the gazette's act lists give only their titles; the gazette's texts need a "
    "subscription. The text here is the decree as it stood after 101/22, until April 2025. Which articles they change is not known, so no "
    "provision here may be cited as in force after 4 April 2025 until they are read.",
    "Dependency of a Tier 1 act (MH-80): Zakon o privrednim društvima (81/15, 75/21) čl. 247 st. 7 leaves the appointment and "
    "dismissal of the supervisory board of companies with state capital to this decree. Without it čl. 247 st. 1 and 5 and čl. 249 "
    "read as if the general meeting decided freely; čl. 9 st. 3 here has it appoint and dismiss by the Government's prior consent.",
    "Text: the Government of FBiH's register of decrees (fbihvlada.gov.ba, 2016, no. 10), Bosnian page of 20/16 of 16. 3. 2016, a typed "
    "copy and not the gazette page; the signature after čl. 26 is left out.",
    "69/17 (13. 9. 2017) čl. 1 applied: in čl. 15 st. 1 'šest' became 'dvanaest'. 3/17 (18. 1. 2017), 9/17 (8. 2. 2017) and 96/17 "
    "(13. 12. 2017) change only the list of companies, which the register's page of 20/16 does not print; 101/22 (21. 12. 2022) čl. 1 "
    "replaced the whole list, and that text is the entry 'Lista' (one paragraph per Roman point, I to IV).",
    "Kept as published: čl. 18 and čl. 19 are the same text (the Croatian page too); čl. 13 st. 3 has a second sentence on its own "
    "line; čl. 25 has two paragraphs without numbers.",
    "An amendment on the age of members of the management that the Government announced on 31. 10. 2019 is in no act list of "
    "Službene novine FBiH and is not among the amendments 101/22 cites; issues 59 and 61 of 2019 list no act and were not conclusive.",
    "Amendment check: act lists of Službene novine FBiH 2005 to 100/26 (gazette_toc.py, 'DRŽAVNOG KAPITALA', 2026-12-26). Issues "
    "2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive. The decree ends when the law on managing state capital that "
    "čl. 25 names is adopted; none was looked for beyond these lists.",
]


def between(lines: list[str], start: str, end: str) -> list[str]:
    i = next(n for n, line in enumerate(lines) if line.startswith(start))
    return lines[i:next(n for n in range(i, len(lines)) if lines[n].startswith(end))]


def company_list(lines: list[str]) -> dict:
    """The list 101/22 puts in: its title, then one paragraph per Roman point."""
    title, *rest = between(lines, "LISTA PRIVREDNIH DRUŠTAVA", "Član 2.")
    points: list[list[str]] = []
    for line in rest:
        if re.fullmatch(r"(I|II|III|IV)\.?", line):
            points.append([])
        points[-1].append(line)
    if [p[0].rstrip(".") for p in points] != ["I", "II", "III", "IV"]:
        raise SystemExit("101/22: the list's points are not I to IV")
    return {"article": "Lista", "heading": title, "paragraphs": ["\n".join(p) for p in points]}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals from raw/")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    if not args.offline:
        for name, url in SOURCES.items():
            (folder / "raw" / name).write_bytes(download(url)[0])
    lines = text_lines((folder / "raw" / "20-16.html").read_bytes())
    lines = between(lines, "I OSNOVNE ODREDBE", "V broj 594/2016")
    text = "\n".join(lines)
    for old, new in SLIPS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r}: {text.count(old)} times, expected once")
        text = text.replace(old, new)
    text = text.replace('objavljivanja u\n"Službenim', 'objavljivanja u "Službenim')
    lines = text.split("\n")
    titles = [(next(line for line in lines if line.startswith(start)), field, first, last) for start, field, first, last in TITLES]
    articles = split_articles([line for line in lines if line not in [t[0] for t in titles]])
    if check_sequence(articles):
        raise SystemExit(check_sequence(articles))
    for title, field, first, last in titles:
        for article in articles[first - 1:last]:
            article[field] = title
    repeal = articles[24]
    repeal["paragraphs"] = "\n".join(repeal["paragraphs"]).split("\n")   # čl. 25: two paragraphs without numbers
    if len(repeal["paragraphs"]) != 2:
        raise SystemExit("čl. 25: expected two paragraphs")
    log = amend.apply(articles, EDITS)
    articles.append(company_list(text_lines((folder / "raw" / "101-22.html").read_bytes())))
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 20/16, 3/17, 9/17, 69/17, 96/17, 101/22 (25/25 and 97/25 missing)",
        "source_urls": [*SOURCES.values(), REGISTER_2025],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "published": {"issue": "20/16", "date": "2016-03-16", "source": "act lists of Službene novine FBiH, sluzbenilist.ba"},
        "notes": NOTES + ["Reading errors of the register's copy corrected, each checked against its Croatian page: "
                          + "; ".join(f"'{o}' to '{n}'".replace("\u00ad", "[soft hyphen]") for o, n in SLIPS) + ".",
                          "Amendments applied: " + "; ".join(log) + "."],
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        f.writelines(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(articles)} entries")
    return 0


if __name__ == "__main__":
    sys.exit(main())
