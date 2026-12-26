#!/usr/bin/env python3
"""Ingests the rulebook of Srednjobosanski kanton on evaluating and assessing pupils in secondary school (MH-2137) from
Službene novine Srednjobosanskog kantona 4/13 (item 145).

  python3 scripts/corpus/sbk_pupil_assessment.py [--offline]

Source: the whole issue on the Government's site (sbk_education.py's file: a Word-made PDF of one column, no masthead,
the Bosnian edition only). The reading is sbk_education_acts.py's. No amending act was found, so no edit is applied.

--offline uses the issue already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import sbk_education as education  # noqa: E402
import sbk_education_acts as acts  # noqa: E402
from fetch_act import count_articles  # noqa: E402

SLUG = "pravilnik-o-vrednovanju-i-ocjenjivanju-ucenika-u-srednjoj-skoli"
ISSUE = "4/13"
MINISTRY = ("https://mozks-ksb.ba/wp-content/uploads/2019/11/Pravilnik-o-vrednovanju-i-ocjenjivanju-u%C4%8Denika-u-"
            "srednjoj-%C5%A1koli.pdf")
ACT = {
    "title": "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    "pages": (77, 90), "after": "145", "start": "P R A V I L N I K", "expected": 36,
    "compounds": ["odgojno-obrazovnih", "odgojno-obrazovnom"],
    # the act's title and the second line of the title of Part II
    "drop": ["O VREDNOVANJU I OCJENJIVANJU UČENIKA", "U SREDNJOJ ŠKOLI",
             "DIREKTORA ŠKOLE U PROCESU VREDNOVANJA I OCJENJIVANJA UČENIKA"],
    "continues": (),
    "fixes": [("II. PRAVA I OBAVEZE UČENIKA, RODITELJA, RAZREDNIKA, NASTAVNIKA I",
               ["II. PRAVA I OBAVEZE UČENIKA, RODITELJA, RAZREDNIKA, NASTAVNIKA I DIREKTORA ŠKOLE U PROCESU VREDNOVANJA "
                "I OCJENJIVANJA UČENIKA"])],
}
NOTES = [
    "Original text, the current version: Službene novine Srednjobosanskog kantona 4/13 (item 145; adopted by the Ministry "
    "of Education, Science, Culture and Sport on 31. 12. 2012, Broj: 02-02-1909/12, signed by the minister). In force on "
    "the eighth day after its publication (čl. 36). The file read prints no masthead, so the issue's date is not given "
    "(`published` is left out); the issue also holds acts of 8. 2. 2013, so it appeared on or after that day.",
    "Legal basis as the rulebook states it: 'Na osnovu stava 2. člana 64. Zakona o srednjoj školi (… broj: 11/01, 17/04 i "
    "15/12)', in the Croatian edition 'Na temelju stavka 2. članka 64.'. Čl. 64 st. 2 of the law, as 15/12 wrote it, says "
    "only 'Ocjene su brojčane.'; the power is in čl. 1 st. (2) of the amending law 15/12 ('Bliži propis o napredovanju, "
    "vrednovanju i ocjenjivanju učenika donosi Ministarstvo … najkasnije u roku od 60 dana …'), which this project reads as "
    "a provision of 15/12 alone (meta.json of zakon-o-srednjoj-skoli). The Ministry reads it as st. (2) of čl. 64. The "
    "power exists on both readings; the rulebook was adopted within the 60 days.",
    "Language edition: the file of 4/13 holds the Bosnian edition only, read here. The Ministry posts a Word-made copy of the "
    "Croatian text (the second source URL, SHA-256 3cfa307df5b1232db0f8cb7273dda749a3bee71e1941e23215d9c450e94e823b; its "
    "footnote says 'Objavljen u Službenim novinama Kantona Središnja Bosna, broj 4/13'). Compared article by article in "
    "MH-2137: the same articles, paragraphs and numbers, and no difference of rule. In čl. 2 the Bosnian text adds the "
    "references 'iz člana 1.' and 'iz stava 1.'. Both editions say 'razredno vijeće' in čl. 11 st. (6), (7) and čl. 28 st. (5), "
    "and 'odjeljensko' (Croatian 'odjelno') 'vijeće' elsewhere.",
    "The highest conduct grade is 'uzorno' here (čl. 20, 21, 27) and 'primjerno' in the Bosnian edition of the law (čl. 69 "
    "st. 2, čl. 75); the law's Croatian edition prints 'uzorno' in čl. 69 (11/01, page 494, read on the scan): one grade.",
    "Kept as printed: '1)' for '(1)' at the first paragraph of čl. 27, 'ma pravo' for 'ima pravo' (čl. 27 st. (3)), 'izuzeće "
    "… u komisiju' (čl. 29 st. (2)), 'u postupcima provjeravanja i ocjenjivanju' (čl. 24). Čl. 19, 24 and 35 have no title.",
    "Amendment check (MH-2137, 2026-12-26): the text of the 225 issue files of 2013 to 13/26 and of 14/26 (extracted in "
    "MH-199 and MH-1365) and of 15/26 (24. 12. 2026) was searched for the title: no amending or repealing act; the collective "
    "agreement for secondary education in 8/26 cites the rulebook as '4/13' alone. Not posted and not read: 3/13 and 6/13 "
    "to the end of 2013. The Ministry's page 'Srednje obrazovanje' lists it as '4/13' without an amendment.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issue in the act's raw/ folder")
    offline = parser.parse_args().offline
    folder = ROOT / "corpus" / education.JURISDICTION / SLUG
    articles, report = acts.act_articles(education.fetch(ISSUE, folder, offline), ACT)
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{count_articles(articles)} articles, expected {ACT['expected']}")
    meta = {
        "title": ACT["title"],
        "jurisdiction": education.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{education.GAZETTE_NAME} {ISSUE}",
        "source_urls": [education.issue_url(ISSUE), MINISTRY],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/sbk_pupil_assessment.py): lines joined into paragraphs, the enacting clause "
            "above the title and the signature left out; the title of Part II, printed over two lines, joined. "
            + ("Lines rejoined where the layout step broke a paragraph: " + "; ".join(report["joined"]) + "."
               if report["joined"] else "No line had to be rejoined."),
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
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles; joined {report['joined']}; kept {report['kept']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
