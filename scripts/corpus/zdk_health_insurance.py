#!/usr/bin/env python3
"""Ingests the founding law of the health insurance institute of Zeničko-dobojski kanton (roadmap phase 5; MH-746).

  python3 scripts/corpus/zdk_health_insurance.py [--offline]

Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje, Službene novine Zeničko-dobojskog kantona
11/97 (18 August 1997, item 74), with the two Zakoni o izmjenama i dopunama 2/98 (20 February 1998, item 12) and
11/98 (7 August 1998, item 237) applied by amend.py (scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json).

Source: the whole issues in the gazette archive on the Government's site (zdk.ba), as zdk_health.py. The issues of
1997-1998 are scans (one JBIG2 image per page, no text layer; each prints the Bosnian text and then the Croatian one).
jbig2.py renders the pages; the Bosnian texts were transcribed by hand from the renderings (scripts/corpus/transcribed/)
and compared with the Croatian ones. This script checks that the downloaded issues are the files that were
transcribed (SHA-256), splits the transcription into articles and applies the edits, each inserted text checked word
for word against the transcribed amending law.

--offline uses the issues already in the act's raw/ folder.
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
from fetch_act import count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-zenicko-dobojski"
SLUG = "zakon-o-osnivanju-javne-ustanove-kantonalni-zavod-za-zdravstveno-osiguranje"
TITLE = "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje"
SITE = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
EXPECTED = 27

ISSUES = {
    "11/97": {"id": 6866, "file": "slzdk-11-1997-bs-hr.pdf",
              "sha256": "c4119dfd0b2cc90cbff90cefcb9140549aa2ad1cc8eaa79b1c925558bd54297f"},
    "2/98": {"id": 6874, "file": "slzdk-02-1998-bs-hr.pdf",
             "sha256": "d4834596ec64d3084c5a3879bc156d0f3683c82a4d61e6b535ad43d720aa4b06"},
    "11/98": {"id": 6883, "file": "slzdk-11-1998-bs-hr.pdf",
              "sha256": "3d8b0c341190f78373bb3088174d12ef26d59c57523900bcc2a53934b1663171"},
}
MASTHEAD = "Godina II - Broj 11 ZENICA, Ponedjeljak, 18. 08. 1997. g."

NOTES = [
    "Original text: Službene novine ZDK 11/97 (18 August 1997, item 74, pp. 908-910; adopted by the Assembly at its "
    "11th session on 30. 7. 1997 under čl. 37 tač. h of the Constitution of the canton; Broj: 01-317/97); in force on "
    "the eighth day after publication (čl. 27). No official consolidated text: the amending laws 2/98 (item 12, pp. "
    "32-33; 18. 2. 1998, Broj 01-20/98; in force on its publication, 20. 2. 1998, its čl. 11) and 11/98 (item 237, p. "
    "379; 30. 6. 1998, Broj: 01-170/98; in force on its publication, 7. 8. 1998, its čl. 4) are applied here.",
    "The act numbers no paragraph and cites them by position ('U članu 9. … Iza stava 1. dodaje se novi stav 2.'); its "
    "lists are printed with dashes and cited as 'alineja' (paragraphs_by_position).",
    "Applying 2/98: čl. 1 (čl. 1 replaced; replaced again by 11/98), čl. 2 (čl. 6 alineja 5: the comma after 'zaštite' "
    "deleted and 'i naknadu za pogrebne troškove' added, so that item ends without punctuation; alineja 6: 'i najviši "
    "iznos naknade plaće' added after the word 'plaće', which the item has twice: read as the first, 'visinu naknade "
    "plaće', as only there does the sentence hold), čl. 3 (čl. 9: 'u trećem redu, iza riječi \"Zenici\"' is the third "
    "printed line of the Bosnian text in 11/97, 'dio Republičkog fonda Jedinica Zenica u Zenici i pos-'; new st. 2), "
    "čl. 4 (čl. 13 st. 2: nine members), čl. 5 (čl. 14 st. 2 replaced), čl. 6 (čl. 17 replaced), čl. 7 (čl. 18 st. 1), "
    "čl. 8 ('Pravila' becomes 'Statut' in the case each sentence needs: čl. 14 st. 4, čl. 15 st. 1 alineja 2, čl. 23 "
    "st. 1 to 3, čl. 25; the verb of čl. 23 st. 1, 'Osnovni opći akt Zavoda su', is not changed by 2/98 and is kept), "
    "čl. 9 (čl. 25: 60 days). Applying 11/98: čl. 1 (čl. 1 replaced), čl. 2 (čl. 2 st. 2 replaced, new st. 3), čl. 3 "
    "(čl. 23 st. 3: 'Vlada' becomes 'Skupština Kantona'). Where the quoted new text ends before the closing quotation "
    "mark without a full stop, none is added.",
    "Not changed by the amending laws, and kept: čl. 15 st. 1 alineja 11 (the governing board appoints and dismisses "
    "the director, on the minister's proposal and with the Government's consent) beside čl. 17 as replaced by 2/98 (the "
    "Government appoints and dismisses the director on the minister's proposal), and čl. 15 st. 1 alineja 2 (the Statute "
    "with the Government's consent) beside čl. 23 st. 3 as amended by 11/98 (the Assembly gives consent to the Statute).",
    "2/98 čl. 10 is a provision of its own, not an edit of this text: 'Ovaj zakon predstavlja akt na osnovu kojeg će se "
    "izvršiti upis javne ustanove Kantonalni zavod za zdravstveno osiguranje u sudski registar.'",
    "The title keeps the institute's first name, as later acts cite the law; since 11/98 the institute is 'Zavod "
    "zdravstvenog osiguranja Zeničko-dobojskog kantona' (čl. 1, čl. 2 st. 2).",
    "Printed as in the gazette (not corrected): 'zdravstveno osiguravanje' and the quotation mark after 'broj' (čl. 26), "
    "'jednog člana' after 'čine' (čl. 14 st. 2 as adopted), 'za ostvarivanja prava' (čl. 6 alineja 12), 'jedinica Zenica' "
    "in lower case (čl. 9 st. 2), 'iz reda poslodavca' (čl. 14 st. 2), the name in quotation "
    "marks, whose closing mark also ends 11/98's quotation (čl. 2 st. 2). The heading printed 'Član. 18.' is read as 'Član 18.'.",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-22, MH-746): the gazette's chronological registers of 1998-2005 (scans, rendered by "
    "jbig2.py; the lists of the Assembly's laws read) list the two amending laws of 1998 and no later one; the text of "
    "the registers of 2007-2012 and 2015-2025 and of the issues with a text layer from 2007 to 29/26 was searched "
    "for a law amending or repealing it: none; the registers of 2013 and 2014 are scans whose issues have a text "
    "layer. There is no register for 2006 and the issues of 2006 are scans (not read). Later acts cite the law as "
    "'11/97, 2/98 i 11/98' (2008, 2016, 2019, 2022, 2024, 2026). The Ministry of Justice's register of regulations "
    "(1996-2015, 1996-2017) prints '11/07, 2/98 i 11/09' and '11/97, 2/98 i 11/09', misprints for 11/97 and 11/98. "
    "Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not searched.")


def issue_url(number: str) -> str:
    return SITE + str(ISSUES[number]["id"])


def transcription(number: str) -> list[str]:
    """The transcribed law's lines, page markers and comments left out, paragraphs broken at a page end joined."""
    path = HERE / "transcribed" / f"{JURISDICTION}-{SLUG}-{number.replace('/', '-')}.txt"
    lines: list[str] = []
    for line in path.read_text(encoding="utf8").splitlines():
        if line.startswith("#") or line.startswith("=== str. ") or not line.strip():
            continue
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line.removeprefix("+CONT+ ")
        else:
            lines.append(line)
    return lines


def act_articles() -> list[dict]:
    """The articles of 11/97 as adopted."""
    lines = transcription("11/97")
    start = next(i for i, line in enumerate(lines) if line.startswith("I. "))
    end = next(i for i, line in enumerate(lines) if line.startswith("Broj: "))
    lines = [re.sub(r"^Član\. (\d+)\.$", r"Član \1.", line) for line in lines[start:end]]
    return split_articles(lines, line_paragraphs=True)


def consolidated() -> tuple[list[dict], list[str]]:
    articles = act_articles()
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {n: " ".join(" ".join(transcription(n)).split()) for n in ("2/98", "11/98")})
    return articles, amend.apply(articles, edits)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in the act's raw/ folder")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    for number, issue in ISSUES.items():
        raw = usk.fetch(issue_url(number), folder / "raw" / issue["file"], args.offline)
        if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
            raise SystemExit(f"{number}: not the file that was transcribed; compare the transcription with it again")
    articles, log = consolidated()
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles, expected {EXPECTED}")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Zeničko-dobojskog kantona " + ", ".join(ISSUES),
        "source_urls": [issue_url(n) for n in ISSUES],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "published": {"issue": "11/97", "date": "1997-08-18", "source": f"the issue's masthead ('{MASTHEAD}')"},
        "notes": NOTES + [
            "Source: the whole issues of Službene novine Zeničko-dobojskog kantona in the gazette archive on the "
            "Government's site, zdk.ba (https://zdk.ba/preuzimanja/sluzbene-novine): "
            + "; ".join(f"{n}: fileId={i['id']}, '{i['file'][:-4]}'" for n, i in ISSUES.items())
            + ". Scans with one JBIG2 image per page and no text layer (about 147 dpi), rendered by "
            "scripts/corpus/jbig2.py and transcribed by hand (scripts/corpus/transcribed/" + f"{JURISDICTION}-{SLUG}"
            "-11-97.txt, -2-98.txt, -11-98.txt): the Bosnian text, compared with the Croatian text of the same issues, "
            "which says the same in every article. The bar of 'đ' is lost at the scan's resolution ('utvrduju') and is "
            "restored; words divided at a line end are joined.",
            AMENDMENT_CHECK,
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for article in articles:
            f.write(json.dumps(article, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
