#!/usr/bin/env python3
"""Ingests the acts that set the federal base for police salaries, 2024 to 2026 (MH-1836).

  python3 scripts/corpus/fbih_police_pay_base.py [--offline] [--only SLUG]

  * the agreement on the base for 2024 with the Government's consent, Službene novine Federacije BiH 8/24;
  * the Government's consent to the agreement for 2025, 7/25 (the register's page does not print the agreement);
  * the laws on the execution of the federal budget for 2025 (7/25) and 2026 (6/26), whose articles on salaries give the base.

All are pages of the Government of FBiH's register, read from the Wayback Machine because the site answers the runner with
a page that asks for a browser. The laws are built by procurement.py (build_act). Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
REGISTER = "https://fbihvlada.gov.ba/bs/"
CONSENT = "odluka-o-davanju-saglasnosti-na-sporazum-o-osnovici-za-obracun-placa-policijskih-sluzbenika"
SOURCE_NOTE = (
    "Text: the Bosnian page of the Government of FBiH's register, its copy of the act as published, not a gazette page. The site answers "
    "the runner only with a page that asks for a browser (2026-12-25; not worked around), so the page was read from the Wayback Machine "
    "(snapshot of {day}).")
POINT = re.compile(r"(I|II|III|IV)\.")
ARTICLE = re.compile(r"Član (\d+)\.")


def wayback(stamp: str, url: str) -> str:
    return f"https://web.archive.org/web/{stamp}id_/{url}"


def blocks(lines: list[str], pattern: re.Pattern, stop: re.Pattern) -> list[tuple[str, str]]:
    """(number, text) of each numbered block; every block of these acts is one paragraph."""
    out = []
    for i, line in enumerate(lines):
        if match := pattern.fullmatch(line):
            body = []
            for text in lines[i + 1:]:
                if pattern.fullmatch(text) or stop.match(text):
                    break
                body.append(text)
            if len(body) != 1:
                raise SystemExit(f"{line}: {len(body)} lines where one paragraph was expected")
            out.append((match.group(1), body[0]))
    return out


def build_short(act: dict, offline: bool) -> None:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    start = lines.index("ODLUKU")
    points = blocks(lines[start:], POINT, re.compile(r"V\. broj"))
    if [n for n, _ in points] != ["I", "II", "III", "IV"]:
        raise SystemExit(f"{act['slug']}: points {points}")
    if act["agreement"]:
        found = blocks(lines[lines.index("SPORAZUM"):], ARTICLE, re.compile(r"Broj "))
        if [n for n, _ in found] != ["1", "2", "4"]:
            raise SystemExit(f"{act['slug']}: articles {found}")
        entries = [{"article": "odluka", "paragraphs": [f"{n}.\n{text}" for n, text in points]}]
        entries += [{"article": f"čl. {n}", "paragraphs": [text]} for n, text in found]
    else:
        if "SPORAZUM" in lines:
            raise SystemExit(f"{act['slug']}: the page prints an agreement now; ingest it")
        entries = [{"article": f"čl. {n}", "paragraphs": [text]} for n, text in points]
    base = procurement.folder(act)
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": act["gazette"],
        "source_urls": [act["url"]] + act["also"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": sum(e["article"] != "odluka" for e in entries), "notes": act["notes"],
        "published": act["published"],
    }
    (base / "articles.jsonl").write_text("".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries), encoding="utf8")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {len(entries)} entries")


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-1836)"}


LATER = ("Act lists of Službene novine FBiH 2022-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-25; issues 2022/004 and "
         "005 not conclusive): the consents to the agreements on the police base are in 33/22, 101/22, 8/24, 7/25 and 8/26; none after 8/26.")
SHORT = {
    "sporazum-o-osnovici-za-obracun-placa-policijskih-sluzbenika-2024": {
        "title": "Sporazum o osnovici za obračun plaća policijskih službenika",
        "gazette": "Službene novine Federacije BiH 8/24",
        "url": wayback("20240906085505", f"http://fbihvlada.gov.ba/bs/64-{CONSENT}"),
        "also": [f"{REGISTER}64-{CONSENT}"],
        "agreement": True,
        "published": published("8/24", "2024-01-31"),
        "notes": [
            "Agreement under čl. 8 of the Zakon o plaćama i naknadama policijskih službenika FBiH (45/10) between the Government of the Federation "
            "and the Sindikat službenika Federalnog ministarstva unutrašnjih poslova, signed on 26 January 2024 (Broj SS-17/24, 03-30-129-1/24). "
            "Recorded with rank 'bylaw', because the schema has none for an agreement.",
            "Published as part of the Government's Odluka o davanju saglasnosti of the same day (V. broj 68/2024, 54th urgent session), which says "
            "that the agreement 'čini njen sastavni dio': the entry 'odluka' holds its points I to IV, the agreement's articles follow. The "
            "agreement entered into force with the consent (čl. 4), on 26 January 2024, and applies from 1 January 2024 (čl. 2). It names no end.",
            SOURCE_NOTE.format(day="6. 9. 2024"),
            "Kept as published: the articles are numbered 1, 2 and 4; there is no čl. 3. The preamble cites čl. 8 st. (3) of the law, whose "
            "paragraphs carry no numbers. Enacting clauses and signatures left out.",
            "The agreement before it, for 2023 (101/22, 385 KM), is on the same register "
            "(848-odluka-o-davanju-saglasnosti-na-sporazum-o-osnovici-i-bodu-za-obracun-placa-policijskih-sluzbenika); not ingested.",
            LATER,
        ],
    },
    "odluka-o-davanju-saglasnosti-na-sporazum-o-osnovici-za-obracun-placa-policijskih-sluzbenika-2025": {
        "title": "Odluka o davanju saglasnosti na Sporazum o osnovici za obračun plaća policijskih službenika",
        "gazette": "Službene novine Federacije BiH 7/25",
        "url": wayback("20251124184708", f"{REGISTER}31-{CONSENT}"),
        "also": [f"{REGISTER}31-{CONSENT}"],
        "agreement": False,
        "published": published("7/25", "2025-01-31"),
        "notes": [
            "Decision of the Government of the Federation of 30 January 2025 (V. broj 45/2025, 167th urgent session) under čl. 8 of the Zakon o "
            "plaćama i naknadama policijskih službenika FBiH (45/10).",
            "THE AGREEMENT IS MISSING: point II makes it part of the decision, but the register prints it neither on the Bosnian nor on the Croatian "
            "page. The amount of the base is therefore not in this text. The law on the execution of the federal budget for 2025 (7/25, čl. 18 "
            "st. 2) sets the base for the budget's users at 480 KM.",
            SOURCE_NOTE.format(day="24. 11. 2025"),
            "Points I to IV are the entries 'čl. I' to 'čl. IV'. Enacting clause and signature left out.",
            LATER,
        ],
    },
}

PARTIAL = ("Ingested for the base of police salaries (MH-1836): only the article on the subject of the law, the article on salaries and the last "
           "two articles (conflict with other acts, entry into force) are extracted. The whole text was not read for norms.")


def budget_law(year: int, slug_verb: str, stamp: str, day: str, issue: str, date: str, page: str, articles: int, more: list[str]) -> dict:
    return {
        "jurisdiction": "fbih", "slug": f"zakon-o-izvrsavanju-budzeta-federacije-bosne-i-hercegovine-za-{year}-godinu",
        "title": f"Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za {year}. godinu",
        "gazette": f"Službene novine Federacije BiH {issue}",
        "url": wayback(stamp, REGISTER + page), "also": [REGISTER + page], "amendments": [],
        "start": "I. OPĆE ODREDBE", "end": "Predsjedavajući", "published": published(issue, date), "expected": articles,
        "notes": [
            f"Law of the Parliament of the Federation of BiH on the execution of the budget for {year}; in force the day after publication, "
            f"applied to the fiscal year {year}.",
            SOURCE_NOTE.format(day=day), *more],
    }


LAWS = {law["slug"]: law for law in (
    budget_law(2025, "izvrsenju", "20250612152238", "12. 6. 2025", "7/25", "2025-01-31",
               "3-zakon-o-izvrsenju-budzeta-federacije-bosne-i-hercegovine-za-2025-godinu", 51,
               ["The register's list and page title call it 'Zakon o izvršenju Budžeta'; the law and its promulgation say 'o izvršavanju'."]),
    budget_law(2026, "izvrsavanju", "20260309180352", "9. 3. 2026", "6/26", "2026-01-24",
               "2-zakon-o-izvrsavanju-budzeta-federacije-bosne-i-hercegovine-za-2026-godinu", 54, []),
)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the pages in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted([*SHORT, *LAWS]), help="build one act")
    args = parser.parse_args()
    for slug, act in SHORT.items():
        if args.only in (None, slug):
            build_short({**act, "slug": slug, "jurisdiction": "fbih"}, args.offline)
    for slug, act in LAWS.items():
        if args.only in (None, slug):
            procurement.build_act(act, args.offline)
            meta_path = procurement.folder(act) / "meta.json"
            meta = json.loads(meta_path.read_text(encoding="utf8"))
            if meta["articles"] != act["expected"]:
                raise SystemExit(f"{slug}: {meta['articles']} articles, expected {act['expected']}")
            meta["norms_partial"] = PARTIAL
            meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
