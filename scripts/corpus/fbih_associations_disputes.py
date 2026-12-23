#!/usr/bin/env python3
"""Ingests the FBiH Zakon o udruženjima i fondacijama (45/02) and Zakon o upravnim sporovima (9/05) (MH-996).

  python3 scripts/corpus/fbih_associations_disputes.py [--offline] [--only SLUG]

Both texts are the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copies of the acts as
published, not gazette pages. Neither law was amended. The build is procurement.py's (build_act). Python 3 standard
library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_associations_disputes_notes import NOTES  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
CHAPTER = re.compile(r"^[IVX]+ - ")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines up to the signatures, a chapter title printed on two lines joined."""
    lines = [re.sub(r"\s+", " ", x).strip() for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    lines = labour_bylaws.cut({k: act[k] for k in ("slug", "start")}, [x for x in lines if x])
    end = next(i for i, x in enumerate(lines) if x.lower() == "predsjedavajući")
    out: list[str] = []
    joined = []
    for line in lines[:end]:
        if out and CHAPTER.match(out[-1]) and line.isupper() and not line.startswith("Član"):
            joined.append(line)
            out[-1] += " " + line
        else:
            out.append(line)
    return out, [f"Second lines of chapter titles joined to the first: {'; '.join(joined)}."]


ITEM = re.compile(r"^(\d{1,2}\)|•) ")


def fix(act: dict, articles: list[dict]) -> list[str]:
    """One entry per paragraph as the page prints it, the list items under the paragraph they belong to."""
    for entry in articles:
        paragraphs: list[str] = []
        for line in "\n".join(entry["paragraphs"]).split("\n"):
            if ITEM.match(line) and paragraphs:
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        entry["paragraphs"] = paragraphs
    return ["The law numbers no paragraph and cites them by position ('stav 2. ovog člana'): each entry of 'paragraphs' is one "
            "paragraph as the page prints it, its list items joined to it (paragraphs_by_position)."]


BULLETS = ("the register's page prints the items of čl. {} st. 1 as bullets, without the numbers this citation uses; the gazette page "
           "was not read (MH-996)")
# Citations of numbered points whose numbers the source lost: not mistakes of the law, so scripts/lint does not report them.
DRAFT_REFS = {"zakon-o-upravnim-sporovima": [
    {"article": "čl. 11", "quote": "tač. 2) i 3) stava 1. ovog člana", "note": BULLETS.format(11)},
    {"article": "čl. 47", "quote": "tač. 1) i 5). stav 1. ovog člana", "note": BULLETS.format(47)},
    {"article": "čl. 48", "quote": "članu 47. stav 1. tač. 2), 3) i 4) ovog Zakona", "note": BULLETS.format(47)},
]}


def act(slug: str, title: str, issue: str, date: str, page: str, also: list[str]) -> dict:
    return {
        "jurisdiction": "fbih", "slug": slug, "title": title,
        "gazette": f"Službene novine Federacije BiH {issue}",
        "url": REGISTER + page,
        "published": {"issue": issue, "date": date,
                      "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-996)"},
        "consolidated": False, "reader": "fbih_register", "read": read, "start": "I - OSNOVNE ODREDBE", "fix": fix,
        "amendments": [], "also": also, "notes": NOTES[slug],
    }


ACTS = [
    act("zakon-o-udruzenjima-i-fondacijama", "Zakon o udruženjima i fondacijama", "45/02", "2002-09-20", "2002/zakoni/47_bos.htm",
        [REGISTER + "2002/zakoni/47_hrv.htm", REGISTER + "2007/zakoni/21bos.htm",
         "https://fmks.gov.ba/wp-content/uploads/2013/06/67.pdf"]),
    act("zakon-o-upravnim-sporovima", "Zakon o upravnim sporovima", "9/05", "2005-02-16", "2005/zakoni/3bos.htm",
        [REGISTER + "2005/zakoni/3hrv.htm"]),
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for one in ACTS:
        if args.only in (None, one["slug"]):
            procurement.build_act(one, args.offline)
            path = procurement.folder(one) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            if one["slug"] in DRAFT_REFS:
                meta["draft_refs"] = DRAFT_REFS[one["slug"]]
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
