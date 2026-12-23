#!/usr/bin/env python3
"""Ingests the FBiH Zakon o prekršajima (Službene novine FBiH 63/14) as amended by 19/25 (MH-939).

  python3 scripts/corpus/fbih_misdemeanours.py [--offline]

No official consolidated text was found. Both texts are the Government of FBiH's registers of laws (fbih_register.py), its
Bosnian copies of the acts as published, not gazette pages; amend.py applies the edits in
scripts/corpus/amendments/fbih-<slug>.json and labour_bylaws checks every inserted text against the amending act. The
build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bosanski/zakoni/2014/zakoni/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 63/14 (6. 8. 2014), in force on the eighth "
    "day after publication (čl. 114), as amended by 19/25 (14. 3. 2025), in force on the eighth day after publication. On its "
    "entry into force the Zakon o prekršajima Federacije Bosne i Hercegovine, 31/06 and 37/10, stopped applying (čl. 113 st. 1).",
    "Text: the Government of FBiH's registers of laws (fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/27.htm and "
    "/bs/10-zakon-o-izmjenama-i-dopuni-zakona-o-prekrsajima, Bosnian), its copies of the acts as published, not gazette pages. "
    "Consolidated here: 19/25 applied by amend.py from scripts/corpus/amendments/fbih-zakon-o-prekrsajima.json. The Croatian "
    "page of 63/14 (27h.htm) prints the same numbers in every one of the 114 articles. The Bosnian text of 19/25 was read "
    "against a copy of the gazette pages (issue 19/25 pp. 2-3, posted by the FBiH employers' association): the same words.",
    "The act lists of Službene novine FBiH 2006-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-22, "
    "MH-939) list the Ukaz proclaiming this law (63/14) and the one proclaiming the amendments (19/25) and no other amending "
    "law. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, "
    "2022/004, 005.",
    "Decisions of the Constitutional Court of BiH, read on ustavnisud.ba and sluzbenilist.ba: U-12/21 (Službeni glasnik BiH "
    "23/22): čl. 105 is in conformity; U-16/21 (41/22): the second sentence of čl. 75 (delivery by post presumed after five "
    "working days) is not in conformity, čl. 21 st. 2 tač. 4 is; U-18/22 (68/22): the second and third sentences of čl. 56 st. "
    "3 (the same presumption, and the day an order is left on a vehicle) are not in conformity, čl. 56 st. 2 tač. 3 and čl. 94 "
    "are. Both decisions ordered the Parliament to amend the law; 19/25 replaced čl. 56 and 75 as a whole, without those "
    "sentences.",
    "19/25 čl. 2 replaces čl. 56 with two paragraphs, but čl. 55 st. 1 tač. 5 still cites čl. 56 st. 3 and čl. 58 st. 3 still "
    "cites čl. 56 st. 2 tač. 3 (an order left on a vehicle), neither of which exists any more. Kept as published.",
    "19/25 prints the titles of the new čl. 56 and 75 in parentheses; they are the titles the articles had, kept without them.",
    "Kept as published: 'Ovog', 'Pod', 'Koji' with a capital inside sentences (čl. 18, 26, 40), 'primjenjenim' (čl. 44), "
    "'okrivljeni i ovlašteni organ' (čl. 95 st. 1), 'ponavljana' (čl. 92), 'dugostupenom' (čl. 105 st. 4). In čl. 62 st. 4 and čl. "
    "105 st. 7 the last sentence stands on a line of its own.",
]

START = re.compile(r"^(\(\d+\) |\d{1,2}\) |[a-z]\) |Član \d+\.$|DIO |[IVX]+\. )")
TITLE_LIMIT = 100


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines, joining those it breaks inside a sentence."""
    lines = labour_bylaws.cut({k: act[k] for k in ("slug", "start")},
                              fbih_register.text_lines(labour_bylaws.source(act, offline)))
    lines = lines[:lines.index("Predsjedavajući")]   # the signatures
    out: list[str] = []
    joins = []
    titles = act["titles"] = {}
    article = ""
    for index, line in enumerate(lines):
        line = re.sub(r"\s+", " ", line).strip()
        if not line:
            continue
        above = out[-1] if out else ""
        if above.startswith("Član ") and re.fullmatch(r"Član \d+\.", above):
            article = "čl. " + above[5:-1]
            if len(line) <= TITLE_LIMIT and not START.match(line) and line[-1] not in ".,:;":
                titles[article] = line
            out.append(line)
            continue
        ended = above[-1:] in (".", ":", ";", '"') or START.fullmatch(above) or above == titles.get(article)
        chapter = re.match(r"^(DIO |[IVX]+\. )", above)
        broken = article and above and not START.match(line) and not chapter and (
            not ended or line.startswith("Glava ") or line[0].islower())
        if broken:
            joins.append(f"{above[-20:]!r} / {line[:20]!r}")
            out[-1] = above + " " + line
        else:
            out.append(line)
    return out, [f"Lines the register's page breaks inside a sentence joined ({len(joins)}×)."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Takes each article's title, printed under its number without parentheses, out of its first paragraph."""
    for entry in articles:
        title = act["titles"].get(entry["article"])
        if not title:
            continue
        first, _, rest = entry["paragraphs"][0].partition("\n")
        if first != title:
            raise SystemExit(f"{entry['article']}: {first[:60]!r} is not the title {title!r}")
        paragraphs = ([rest] if rest else []) + entry["paragraphs"][1:]
        entry.pop("paragraphs")
        entry.update(heading=title, paragraphs=paragraphs)
    without = [a["article"] for a in articles if not a.get("heading")]
    return ["Titles are printed under the article's number, without parentheses. No title: " + ", ".join(without) + "."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-prekrsajima",
    "title": "Zakon o prekršajima",
    "gazette": "Službene novine Federacije BiH 63/14, 19/25",
    "url": REGISTER + "27.htm",
    "published": {"issue": "63/14", "date": "2014-08-06",
                  "source": "act list of Službene novine FBiH 63/14 on sluzbenilist.ba (gazette_toc.py, MH-939)"},
    "consolidated": False,
    "reader": "fbih_register",
    "read": read,
    "start": "DIO PRVI",
    "fix": fix,
    "amendments": [
        {"act": "19/25", "file": "19-25.html",
         "url": GOVERNMENT + "bs/10-zakon-o-izmjenama-i-dopuni-zakona-o-prekrsajima"},
    ],
    "also": [REGISTER + "27h.htm", "https://www.ustavnisud.ba/uploads/odluke/_bs/U-12-21-1312973.pdf",
             "https://www.ustavnisud.ba/uploads/odluke/_bs/U-16-21-1327575.pdf",
             "https://www.ustavnisud.ba/uploads/odluke/U-18-22-1340780.pdf"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
