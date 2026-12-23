#!/usr/bin/env python3
"""Ingests the law on the attorney's office of Županija Posavska (MH-1059) from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_attorney.py [--dump]

Zakon o pravobraniteljstvu, 4/21, with the amending law 11/25 applied
(scripts/corpus/amendments/canton-posavski-zakon-o-pravobraniteljstvu.json).

Source and lines as in zp_education.py, whose functions this recipe uses: whole issues from the Government's Proton Drive
share, only the pages of the law read, lines joined into paragraphs where a line reaches its column's right edge, wrong
code points of the 2021 fonts corrected. Under 'Članak N.' stands the title in brackets; a line '(1)' starts a paragraph;
list items stay with the paragraph above them. Every line of the text is kept.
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
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

SLUG = "zakon-o-pravobraniteljstvu"
FOLDER = ROOT / "corpus" / zp.JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{zp.JURISDICTION}-{SLUG}.json"
EXPECTED = 42
ISSUES = {
    "4/21": {"file": "nn-zp-2021-04.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 4_ .pdf", "date": "2021-03-19",
             "masthead": "Godina 26 Broj 4 Orašje, 19. ožujka 2021. godine", "pages": (1, 8), "title": "O PRAVOBRANITELJSTVU",
             "sha256": "7ea643956aa22dbdaee2ef214291453962330812f5abcd2d8523a26ae37c47bb"},
    "11/25": {"file": "nn-zp-2025-11.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 11.pdf", "date": "2025-09-05",
              "masthead": "Godina 30 Broj 11 Orašje, 5. rujna 2025. godine", "pages": (1, 2),
              "title": "o izmjenama i dopunama Zakona o pravobraniteljstvu",
              "sha256": "92b4ea164531355f60f65ab6691bff0afbe9b62ec50f42b25b6b84d295c6138d"},
}

ARTICLE = re.compile(r"^Članak (\d+)\.?$")
PART = re.compile(r"^[IVX]+\. [A-ZČĆŽŠĐ]")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ]+$")
SECTION = re.compile(r"^\d\. (?:Imenovanje|Prestanak službe|Prava i dužnosti) pravobranitelj")
ITEM = re.compile(r"^(?:\d\. |– )")

NOTES = [
    "Not an official consolidated text: the law as published in 4/21 (19. 3. 2021, pp. 111-118; adopted 16. 3. 2021, Broj "
    "01-02-17/21; in force on the eighth day after publication, 27. 3. 2021, čl. 42) with the amending law 11/25 (5. 9. 2025, pp. 671-672; adopted "
    "27. 8. 2025, Broj 01-02-69/25; in force on the eighth day after publication, 13. 9. 2025, its čl. 9) applied from "
    "scripts/corpus/amendments/canton-posavski-zakon-o-pravobraniteljstvu.json.",
    "Amendment check (2026-12-23): the text of the issues of Narodne novine Županije Posavske from 4/21 to 15/26 in the Government's "
    "share (the letters the 2021 to 2023 fonts draw wrong mapped back) and the yearly registers of 2021 to 2025 were searched for "
    "'pravobran': amending laws, corrections, consolidated texts, repeals. Found: 11/25, applied here. Later acts cite the law as "
    "'4/21' (1/22, 11/22, 8/24, 13/24). Not checked: issues after 15/26.",
    "11/25 čl. 1 lists the paragraphs in which 'općina', 'općinsko vijeće', 'općinsko pravobraniteljstvo', 'općinski pravobranitelj', "
    "'općinski načelnik' and 'općinsko tijelo' become 'grad/općina', 'gradsko/općinsko vijeće' and so on 'u odgovarajućem padežu': "
    "the case forms are ours. Čl. 1 and čl. 2 (the word 'grada' after 'Županije') both reach the word 'općina' in čl. 13 st. (1) and "
    "15 st. (1); they are read as one change and only the words of čl. 2 are put in. Čl. 2 orders no comma, so none is added "
    "('Županije grada odnosno općina').",
    "Paragraphs 11/25 čl. 1 does not list still name only the municipality: čl. 3 st. (1), 7 st. (4) ('zamjenika općinskog pravobranitelja'), 19 st. (3), 25 st. (2) (a commission named "
    "by 'općinsko vijeće') and 34 st. (2). Čl. 14 st. (5) and (7) are listed and changed.",
    "Čl. 7 st. (3) as replaced by 11/25 lets two municipal councils, or a municipal and the city council, found a joint office; čl. 31 "
    "st. (3) and čl. 14 st. (4) are adapted only by the words of čl. 1.",
    "References and words as printed: čl. 22 st. (3) 'iz stavka (2) ovog Zakona' (of this article); čl. 3 st. (2) 'stavka 1.'; čl. 21 "
    "st. (4) speaks of 'nadležno tijelo iz članka 20.'; čl. 16 st. (4) 'iz stavka (1) i (2)'; 'Članak 42' without a full stop; "
    "'jesu :', '( u daljnjem tekstu'.",
    "Čl. 41 repealed the Zakon o pravobraniteljstvu 9/08, 8/13 (which had replaced the Zakon o javnom pravobraniteljstvu 1/97, 5/97, "
    "4/01); neither is ingested.",
]


def read_issue(number: str) -> bytes:
    issue = ISSUES[number]
    path = FOLDER / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find([issue["folder"], issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-1059")
    return raw


def law_lines(number: str) -> tuple[list[str], list[str]]:
    """The lines of the law (base or amending) in its issue, from under its title to the signature block."""
    issue = ISSUES[number]
    lines, hyphens, _ = zp.paragraph_lines(zps.pages_of(read_issue(number), *issue["pages"]), zp.WRONG)
    start = next(i for i, line in enumerate(lines) if line == "ZAKON" and lines[i + 1] == issue["title"])
    body = lines[start + 2:lines.index("Bosna i Hercegovina", start)]
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def split_act(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    title = False                   # the line before was a division title, which may go on
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}),
                             "heading": "", "paragraphs": []})
            title = False
        elif PART.match(line):
            part, section, title = line, "", True
        elif SECTION.match(line):
            section, title = line, False
        elif title:
            if not CAPS.match(line):
                raise SystemExit(f"a line under a division title is not in capitals: {line[:80]!r}")
            part += " " + line
        elif not articles[-1]["heading"]:
            if not re.match(r"^\([^\d].*\)$", line):
                raise SystemExit(f"{articles[-1]['article']}: {line[:80]!r} is no title")
            articles[-1]["heading"] = line
        elif re.match(r"^\(\d+\) ", line) or not articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"].append(line)
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            raise SystemExit(f"{articles[-1]['article']}: a line of no known shape: {line[:80]!r}")
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendment, write nothing")
    args = parser.parse_args()
    lines, hyphens = law_lines("4/21")
    articles = split_act(lines)
    if args.dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return 0
    if check_sequence(articles) or count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    # 11/25 sets the full stop that ends a new paragraph after its closing quotation mark
    law = " ".join(" ".join(law_lines("11/25")[0]).split()).replace("“.", ".“")
    usk.check_inserted(edits, {"11/25": law})
    log = amend.apply(articles, edits)
    meta = {
        "title": "Zakon o pravobraniteljstvu",
        "jurisdiction": zp.JURISDICTION,
        "rank": "law",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(ISSUES),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": "4/21", "date": ISSUES["4/21"]["date"],
                      "source": f"the issue's masthead ('{ISSUES['4/21']['masthead']}')"},
        "source_files": {n: {k: i[k] for k in ("folder", "name", "sha256")} for n, i in ISSUES.items()},
        "notes": NOTES + ([f"Hyphens at line ends were kept (compounds): {', '.join(hyphens)}."] if hyphens else [])
        + [f"Edits applied: {len(log)}."],
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
