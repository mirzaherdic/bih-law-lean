#!/usr/bin/env python3
"""Ingests further education acts of Županija Posavska (MH-3197) from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_education_other.py [--only SLUG] [--dump]

  * Zakon o prosvjetnoj inspekciji, 5/01, as published;
  * Zakon o priznavanju inozemnih obrazovnih kvalifikacija, 8/17, as published;
  * Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Posavskoj, 1/10, with 7/24 applied;
  * Zakon o znanstvenoistraživačkoj djelatnosti, 17/25, as published;
  * Udžbenički standard, 9/24, with 7/25 and 3/26 applied (a bylaw of the Ministry).

Edit lists: scripts/corpus/amendments/canton-posavski-<slug>.json. Source as in zp_education.py, whose functions this
recipe uses: whole issues from the Government's Proton Drive share. 5/01 is a Word 97 file, the others are PDFs with a text
layer, of which only the pages of the act are read. Places where the layout runs two list items together or breaks one
apart are listed in FIXES; every line of the text is kept, and a line of no known shape stops the run.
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
import doc_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_education_other_notes import NOTES  # noqa: E402

ISSUES = {
    "5/01": {"file": "nn-zp-2001-05.doc", "folder": "2000-2009/2001", "name": "Broj 5-01.DOC", "date": "2001-06-06",
             "masthead": "Godina 6 Broj 5 Orašje, 06. lipnja 2001. godine",
             "sha256": "5b06a102786fb58341927245db19b9c6a4383fdcbe3b389346b62576b3be9f24"},
    "1/10": {"file": "nn-zp-2010-01.pdf", "folder": "2010-2019/2010", "name": "Godina 15 NN ŽP 1-10.pdf", "date": "2010-02-18",
             "masthead": "Godina 15 Broj 1 Orašje, 18. veljače 2010. godine",
             "sha256": "b936abdef237d45d9640c5f544ce065f36eecd424056115791d96d8d0864624e"},
    "8/17": {"file": "nn-zp-2017-08.pdf", "folder": "2010-2019/2017", "name": "Narodne novine ŽP broj 8_.pdf", "date": "2017-10-04",
             "masthead": "Godina 22 Broj 8 Orašje, 04. listopad 2017. godine",
             "sha256": "06623fcb0bdb79c2237c2d58f6351732142456632bdb8c9e02ba4c213999ba90"},
    "7/24": {"file": "nn-zp-2024-07.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 7.pdf",
             "sha256": "5e4e9046a2394c6c43af703d74aef1db15cd2077da6a8a4ec46df02ee9cb1e37"},
    "9/24": {"file": "nn-zp-2024-09.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 9.pdf", "date": "2024-07-10",
             "masthead": "Godina 29 Broj 9 Orašje, 10. srpnja 2024. godine",
             "sha256": "4183552eff720df5228f7f3eb839fff733770c2de449ee5a59f4fc22a2c4431b"},
    "7/25": {"file": "nn-zp-2025-07.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 7.pdf",
             "sha256": "bd4a0d91b1deee234ad8e35a257ba66ae2fa370619e6abd0541f58e24e536c6f"},
    "17/25": {"file": "nn-zp-2025-17.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 17.pdf", "date": "2025-12-20",
              "masthead": "Godina 30 Broj 17 Orašje, 20. prosinca 2025. godine",
              "sha256": "10edb8a441c964db33a3349ff578f184fb297322331fa5ffe701fadd6aa9edac"},
    "3/26": {"file": "nn-zp-2026-03.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 3.pdf",
             "sha256": "0dc4864de80a46fb807440cbf6b68d268e6aab5199b5d69461fd5b1d8db86684"},
}

INSPECTION = "zakon-o-prosvjetnoj-inspekciji"
RECOGNITION = "zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija"
TEXTBOOKS = "zakon-o-udzbenicima-i-drugim-nastavnim-sredstvima-za-osnovne-i-srednje-skole-u-zupaniji-posavskoj"
RESEARCH = "zakon-o-znanstvenoistrazivackoj-djelatnosti"
STANDARD = "udzbenicki-standard"

# "titles": the title lines of the act in each issue, in the issue's own lines; "pages": the PDF pages read
ACTS = {
    INSPECTION: {
        "title": "Zakon o prosvjetnoj inspekciji", "rank": "law", "expected": 39,
        "issues": {"5/01": {"titles": ["ZAKON", "o prosvjetnoj inspekciji"]}}},
    RECOGNITION: {
        "title": "Zakon o priznavanju inozemnih obrazovnih kvalifikacija", "rank": "law", "expected": 40,
        "issues": {"8/17": {"pages": (1, 9), "titles": ["ZAKON", "o priznavanju inozemnih obrazovnih kvalifikacija"]}}},
    TEXTBOOKS: {
        "title": "Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Posavskoj",
        "rank": "law", "expected": 33,
        "issues": {
            "1/10": {"pages": (29, 34), "titles": ["ZAKON", "O UDŽBENICIMA I DRUGIM NASTAVNIM", "SREDSTVIMA ZA OSNOVNE I SREDNJE",
                                                   "ŠKOLE U ŽUPANIJI POSAVSKOJ"]},
            "7/24": {"pages": (14, 15), "titles": ["ZAKON", "O IZMJENAMA I DOPUNAMAZAKONA O", "UDŽBENICIMA I DRUGIM NASTAVNIM",
                                                   "SREDSTVIMA ZA OSNOVNE I SREDNJE", "ŠKOLE U ŽUPANIJI POSAVSKOJ"]}}},
    RESEARCH: {
        "title": "Zakon o znanstvenoistraživačkoj djelatnosti", "rank": "law", "expected": 40,
        "issues": {"17/25": {"pages": (1, 12), "titles": ["Zakon o znanstvenoistraživačkoj djelatnosti"]}}},
    STANDARD: {
        "title": "Udžbenički standard", "rank": "bylaw", "expected": 16,
        "issues": {
            "9/24": {"pages": (50, 54), "titles": ["UDŽBENIČKI STANDARD"]},
            "7/25": {"pages": (29, 29), "titles": ["UDŽBENIČKI STANDARD o dopuni", "UDŽBENIČKOG STANDARDA"]},
            "3/26": {"pages": (23, 23), "titles": ["UDŽBENIČKI STANDARD", "o izmjeni i dopuni UDŽBENIČKOG", "STANDARDA"]}}},
}

# ("split", a, b): one line holds "a b"; b starts a line of its own. ("join", a): the line starting with a continues
# the line above it. Each place was read in its sentence.
FIXES = {
    RECOGNITION: [
        ("split", "države koja je izdala ispravu", "c) formalno obrazovanje"),
        ("join", "(uključujući i obrazovanje na daljinu)"), ("join", "gdje se studenti ne nalaze"),
        ("join", "(neformalno obrazovanje i informalno učenje)"), ("join", "zadovoljili (neke ili sve)")],
    RESEARCH: [
        ("split", "znanstvenih programa i projekata", "c) primjeni međunarodnih"),
        ("join", "Županije)"),
        ("split", "informacijskom sustavu Županije.", "Članka 11."),
        ("split", "obavlja dužnost i", "f) ako svojim ponašanjem"),
        ("split", "priznaju se prava docenta", "e) višem znanstvenom"),
        ("split", "znanstvenoistraživačke sposobnosti", "b) viši stručni suradnik: znanstveni stupanj"),
        ("split", "suprotno Zakonu", "e) izvršava aktivnosti"),
        ("split", "nije zakonom ovlašten", "f) izvrši izbor")],
}
# A line that is neither numbered nor a list item but a paragraph's further line, as printed
LOOSE = {RESEARCH: ["Ukoliko u ponovljenom glasovanju dva ili više kandidata"], STANDARD: ["m – najveća dopuštena masa"]}

# 17/25 prints 'Članka 11.' for the heading of čl. 11
ARTICLE = re.compile(r"^Član(?:ak|ka) (\d+)\.?$")
DIVISION = re.compile(r"^(?:DIO [A-ZČĆŽŠĐ]+ – |POGLAVLJE [IVX]+\. |[IVX]+\.? [A-ZČĆŽŠĐ]{3})")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ]+$")
HEADING = re.compile(r"^\(\D.*\)$")
PARAGRAPH = re.compile(r"^\(\d+\) ")
ITEM = re.compile(r"^(?:- |[a-z]\) |a\. prekogranično )")
SIGNATURE = re.compile(r"^Bosna i Hercegovina(?: Federacija|$)")


def read_issue(slug: str, number: str) -> bytes:
    issue = ISSUES[number]
    path = ROOT / "corpus" / zp.JURISDICTION / slug / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-3197")
    return raw


def act_lines(slug: str, number: str) -> tuple[list[str], list[str]]:
    """The lines of the act (base or amending) in its issue, from under its title to the signature block."""
    raw, act = read_issue(slug, number), ACTS[slug]["issues"][number]
    hyphens: list[str] = []
    if ISSUES[number]["file"].endswith(".doc"):
        pairs = [(label, " ".join(text.split())) for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
        lines = [f"{label} {text}" if label else text for label, text in pairs if text]
    else:
        lines, hyphens, _ = zp.paragraph_lines(zps.pages_of(raw, *act["pages"]), zp.WRONG)
    titles = act["titles"]
    starts = [i for i in range(len(lines)) if lines[i:i + len(titles)] == titles]
    if len(starts) != 1:
        # the title of 3/26 follows a table on the same line
        ends = [i for i in range(len(lines)) if lines[i].endswith(titles[0]) and lines[i + 1:i + len(titles)] == titles[1:]]
        if len(ends) != 1:
            raise SystemExit(f"{number}: the act's title found {len(starts)} times")
        starts = ends
    end = next(i for i in range(starts[0], len(lines)) if SIGNATURE.match(lines[i]))
    body = lines[starts[0] + len(titles):end]
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def fixed(slug: str, lines: list[str]) -> list[str]:
    for kind, a, *b in FIXES.get(slug, []):
        if kind == "split":
            i, = [i for i, line in enumerate(lines) if f"{a} {b[0]}" in line]
            k = lines[i].index(f"{a} {b[0]}") + len(a)
            lines[i:i + 1] = [lines[i][:k], lines[i][k + 1:]]
        else:
            i, = [i for i, line in enumerate(lines) if line.startswith(a)]
            lines[i - 1:i + 1] = [f"{lines[i - 1]} {lines[i]}"]
    return lines


def split_act(slug: str, lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part, open_title = "", False
    by_position = slug == INSPECTION   # numbers no paragraph; '(1)' and '- ' are list items
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1]}", **({"part": part} if part else {}), "paragraphs": []})
            open_title = False
            continue
        if DIVISION.match(line):
            part, open_title = line, True
            continue
        if open_title and CAPS.match(line):
            part += " " + line
            continue
        article = articles[-1]
        paragraphs = article["paragraphs"]
        if open_title:
            raise SystemExit(f"{line[:80]!r}: text under a division title")
        if not paragraphs and "heading" not in article and HEADING.match(line):
            article["heading"] = line
            paragraphs = article["paragraphs"] = article.pop("paragraphs")   # titles before the text
        elif ITEM.match(line) or (by_position and PARAGRAPH.match(line)) or line.startswith(tuple(LOOSE.get(slug, ["\0"]))):
            paragraphs[-1] += "\n" + line
        elif not paragraphs or by_position or PARAGRAPH.match(line):
            paragraphs.append(line)
        else:
            raise SystemExit(f"{article['article']}: a line of no known shape: {line[:80]!r}")
    return articles


def build(slug: str, dump: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / zp.JURISDICTION / slug
    first, *amending = act["issues"]
    lines, hyphens = act_lines(slug, first)
    articles = split_act(slug, fixed(slug, lines))
    if dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    log: list[str] = []
    if amending:
        edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(act_lines(slug, n)[0]).split()) for n in amending})
        log = amend.apply(articles, edits)
    issue = ISSUES[first]
    meta = {
        "title": act["title"],
        "jurisdiction": zp.JURISDICTION,
        "rank": act["rank"],
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(act["issues"]),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if slug == INSPECTION else {}),
        "published": {"issue": first, "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {k: ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in act["issues"]},
        "notes": NOTES[slug] + ([f"Hyphens at line ends were kept (compounds): {', '.join(hyphens)}."] if hyphens else [])
        + ([f"Edits applied: {len(log)}."] if log else []),
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments, write nothing")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
