#!/usr/bin/env python3
"""Ingests, as acts of their own, the two rulebooks of Srednjobosanski kanton that amend the rulebook on the assessment of
primary school pupils: Službene novine SBK 7/16 (item 399) and 7/20 (item 569) (MH-2148).

  python3 scripts/corpus/sbk_primary_assessment_amendments.py [--offline]

Their changes are applied in the text of the amended rulebook (sbk_primary_pupil_assessment.py, whose FILES hold the
addresses, pages and checksums used here). The acts are needed for what that text cannot hold: their final articles
('stupa na snagu danom donošenja') and the transitional clause of 7/16. The Croatian edition, as in the amended rulebook.

--offline uses the files already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import sbk_primary_pupil_assessment as base  # noqa: E402
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

TITLE = "Pravilnik o dopunama Pravilnika o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
TITLE_LINES = ["O DOPUNAMA PRAVILNIKA", "O PRAĆENJU NAPREDOVANJA,", "PROVJERAVANJU I OCJENJIVANJU", "UČENIKA U OSNOVNOJ ŠKOLI"]
SLUG = "pravilnik-o-dopunama-pravilnika-o-pracenju-napredovanja-provjeravanju-i-ocjenjivanju-ucenika-u-osnovnoj-skoli"
# "paragraphs": the start of each paragraph of čl. 1; a line of the quoted text stays in the
# paragraph that introduces it. "splits" and "glued": line ends the layout step reads otherwise than the page.
ACTS = {
    "7/16": {"published": "2016-06-27", "glued": [],
             "splits": ["Odredbe stavaka 1. i 2. ovoga članka"],
             "paragraphs": ["U članku 14.", "Odredbe stavaka 1. i 2.", "Dosadašnji stavak (3)"]},
    "7/20": {"published": "2020-07-03", "glued": ["(1) dodaju se stavci (2) i (3) koji glase:"], "splits": [],
             "paragraphs": ["U članku 7."]},
}
NOTES = json.loads((HERE / "sbk_primary_assessment_amendments_notes.json").read_text(encoding="utf8"))


def act_articles(number: str, raw: bytes) -> list[dict]:
    act = ACTS[number]
    lines, _ = usk.joined_lines(spatial.some_pages(raw, *base.FILES[number]["pages"]))
    first = lines.index(base.START)
    end = next(i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i]) or lines[i].startswith("Ur. broj:"))
    lines = lines[first + 1:end]
    if lines[:len(TITLE_LINES)] != TITLE_LINES:
        raise SystemExit(f"{number}: title lines {lines[:len(TITLE_LINES)]}")
    text = "\n".join(lines[len(TITLE_LINES):])
    for start, old, new in [(s, " ", "\n") for s in act["splits"]] + [(s, "\n", " ") for s in act["glued"]]:
        if text.count(old + start) != 1:
            raise SystemExit(f"{number}: {start!r} not found once")
        text = text.replace(old + start, new + start)
    # the quoted "(2)" and "(3)" are not the paragraphs of čl. 1, so fetch_act.split_articles is not used
    articles, starts = [], tuple(act["paragraphs"])
    for line in text.split("\n"):
        if line in ("Članak 1.", "Članak 2."):
            articles.append({"article": "čl. " + line.split()[1].rstrip("."), "paragraphs": []})
        elif articles[-1]["article"] == "čl. 2" or line.startswith(starts):
            articles[-1]["paragraphs"].append(line)
        else:
            articles[-1]["paragraphs"][-1] += "\n" + line
    if [len(a["paragraphs"]) for a in articles] != [len(starts), 1] or check_sequence(articles):
        raise SystemExit(f"{number}: {articles}")
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    offline = parser.parse_args().offline
    for number, act in ACTS.items():
        folder = ROOT / "corpus" / spatial.JURISDICTION / f"{SLUG}-{number.replace('/', '-')}"
        articles = act_articles(number, base.fetch(number, folder, offline))
        source = base.FILES[number]
        meta = {
            "title": TITLE,
            "jurisdiction": spatial.JURISDICTION,
            "rank": "bylaw",
            "gazette": f"{spatial.GAZETTE_NAME} {number}",
            "published": {"issue": number, "date": act["published"],
                          "source": f"the masthead of the issue, {source['url']}"},
            "source_urls": [source["url"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False,
            "articles": count_articles(articles),
            "paragraphs_by_position": True,
            "notes": NOTES[number] + NOTES["both"] + [f"File read on 2026-12-26: SHA-256 {source['sha256']}."],
        }
        folder.mkdir(parents=True, exist_ok=True)
        with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
            for a in articles:
                f.write(json.dumps(a, ensure_ascii=False) + "\n")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
