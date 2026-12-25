#!/usr/bin/env python3
"""Ingests the collective agreement of the employees of the ŽZH Ministry of the Interior (Narodne novine ŽZH 20/24, item 586; MH-1871).

  python3 scripts/corpus/zzh_police_agreement.py [--issues DIR]

The whole issue comes from the Assembly's archive as in zzh_pay_base.py (`archive`, `issue`, SHA-256 checked) and is kept in raw/.
The text is read from the text layer (zzh_gazette.rows): bold lines are chapters, article numbers and titles; '(N)' starts a
paragraph; 'a)' and '1)' start a list item (a number at the column's edge continues the sentence above it). The run stops if the articles are not 1 to 67 or a paragraph number is out of order.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import zzh_gazette  # noqa: E402
import zzh_pay_base as base  # noqa: E402

ISSUE = "20/24"
PAGES = range(14, 26)
FIRST, LAST = "KOLEKTIVNI UGOVOR ZA DJELATNIKE", "Broj: 02-1-495/24-9"
SLUG = "kolektivni-ugovor-za-djelatnike-u-ministarstvu-unutarnjih-poslova-zupanije-zapadnohercegovacke"
TITLE = "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"
ARTICLES = 67
COMPOUNDS = ("socijalno-zdravstvene", "radno-pravni")   # hyphens at a line end that belong to the word
NOTES = [
    f"Source: {base.GAZETTE} 20/24 of 10. 9. 2024, item 586, pp. 1074-1085, whole issue from the Assembly's archive, open to guests for issues older than 365 days; text layer. "
    "Signed 6. 9. 2024 by the minister of the interior for the Government (Broj: 02-1-495/24-9) and the president of the Sindikat djelatnika MUP-a ŽZH (Broj: 01-10-79/24). The Government's consent: item 564 of the same issue, 45th session, 6. 9. 2024.",
    "**A collective agreement, below the law** (rank 'bylaw', as the schema has none for it): it is made under čl. 137 of the canton's Zakon o radu (11/17, not in corpus/).",
    "**Time.** In force on 11. 9. 2024 (čl. 67: the day after publication). It is valid for 24 months from the start of its validity, so to September 2026, and applied at most 90 days longer (čl. 62), so to December 2026. "
    "Whether it was extended, changed or replaced in 2026 is not known: the issues after 27/25 are open to subscribers only.",
    "Amendment check (2026-12-25, MH-1871): every issue from 21/24 to 27/25 was searched for the agreement; none amends it. 4/25 (item 277) names the Government's members of its interpretation commission (čl. 61). Later issues are open to subscribers only until 365 days old; a change of May 2026 is known from the press alone",
    "**Pay law of 2026**: the police pay law 14/26 applies from 1. 6. 2026, while the agreement still ran; čl. 64 st. (3) only obliges the parties to start negotiations when such a law enters into force.",
    "The list labels and paragraph numbers hang in the margin and the text layer gives them after the first line of their item; put back in front. A line break inside a sentence is a space.",
    "Printed so: 'članaka 137.' (preamble), 'diskriminaciji BiH' (čl. 7), 'stavak (1) djelatnika' (čl. 11 st. (2), 48 st. (4)), 'prekinuli' (čl. 19 st. (2)), 'unosio' (čl. 20 st. (3)), 'odobrili' (čl. 22 st. (4)), "
    "'organizaciji radna' (čl. 38 st. (2)), 'lxI.smjena' for '1xI.smjena' (čl. 34 st. (8)), 'l sat' for '1 sat' (čl. 35 st. (2)), "
    "'Naknadna' (čl. 42 item c)), 'Jubilarne naknada' (title of čl. 46), an opening quotation mark without its pair (čl. 46 st. (1), (2)), 'daje Sindikat' for 'da je' (čl. 49 st. (6)).",
]


def read(raw: bytes) -> list[dict]:
    rows = [r for r in zzh_gazette.rows(raw) if r.page in PAGES]
    edges = zzh_gazette.column_edges(rows)
    start = next(i for i, r in enumerate(rows) if r.text == FIRST)
    end = next(i for i, r in enumerate(rows) if r.text.startswith(LAST))
    articles, part, joins = [], "", []
    state = "title"
    for r in rows[start:end]:
        text = r.text.strip()
        number = re.fullmatch(r"Članak (\d+)\.", text) if r.bold else None
        if number:
            articles.append({"article": f"čl. {number[1]}", "part": part, "heading": "", "paragraphs": []})
            state = "heading"
        elif r.bold and state == "heading":
            articles[-1]["heading"] = f"{articles[-1]['heading']} {text}".strip()
        elif r.bold:
            part = f"{part} {text}" if state == "part" else text
            state = "part" if text.startswith("POGLAVLJE") or state == "part" else "title"
        else:
            paragraphs = articles[-1]["paragraphs"]
            left = edges[r.page, 0 if (r.label_x or r.x0) < 290 else 1][0]
            hangs = r.label_x > left + 5      # at the edge a '(8)' is the end of 'iz stavka' in the line above
            if state == "heading" or (hangs and re.fullmatch(r"\(\d+\)", r.label)):
                paragraphs.append(r.full.strip())
            elif r.label and hangs:
                paragraphs[-1] += "\n" + r.full.strip()
            else:
                paragraphs[-1] = zzh_gazette.join_text(paragraphs[-1], r.full.strip(), COMPOUNDS, joins)
            state = "body"
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, ARTICLES + 1)]:
        raise SystemExit("the articles are not 1 to 67")
    for a in articles:
        labels = [re.match(r"\((\d+)\) ", p) for p in a["paragraphs"]]
        if not (labels == [None] or [int(m[1]) if m else 0 for m in labels] == list(range(1, len(labels) + 1))):
            raise SystemExit(f"{a['article']}: paragraph numbers {[m and m[1] for m in labels]}")
    if joins:
        print("line-end hyphens:", "; ".join(joins))
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the issue already downloaded (zzh-2024-20.pdf)")
    args = parser.parse_args()
    folder = base.ROOT / "corpus" / base.JURISDICTION / SLUG
    folder.mkdir(parents=True, exist_ok=True)
    articles = read(base.issue(ISSUE, folder, args.issues))
    date, _, sha = base.ISSUES[ISSUE]
    meta = {
        "title": TITLE, "jurisdiction": base.JURISDICTION, "rank": "bylaw", "gazette": f"{base.GAZETTE} {ISSUE}",
        "source_urls": [base.ARCHIVE], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "published": {"issue": ISSUE, "date": date, "source": "the issue's masthead"},
        "source_files": {ISSUE: {"date": date, "pages": [PAGES[0], PAGES[-1]], "sha256": sha}},
        "notes": NOTES,
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(base.ROOT)}: {len(articles)} articles, {sum(len(a['paragraphs']) for a in articles)} paragraphs")
    return 0


if __name__ == "__main__":
    sys.exit(main())
