#!/usr/bin/env python3
"""Ingests the decree of the Government of Bosansko-podrinjski kanton Goražde on police pay (MH-1816).

  python3 scripts/corpus/bpk_police_pay.py [--offline] [--dump]

Uredba o plaćama, naknadama i platnoj listi policijskih službenika, Službene novine BPK Goražde 6/22 (item 522), with 16/23 (item
1376) applied by amend.py. Whole issues from bpkg.gov.ba with a text layer, read with bpk_education.py and split by canton_pay.py.
The table of čl. 8 and the chapter titles are typed here and must equal the lines they replace once spaces, hyphens and '|' are out.
--dump prints the articles before the amendment and writes nothing.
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
import bpk_civil_service as bpk  # noqa: E402
import bpk_education as edu  # noqa: E402
import canton_pay as pay  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

SLUG = "uredba-o-placama-naknadama-i-platnoj-listi-policijskih-sluzbenika"
TITLE = "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
FOLDER = ROOT / "corpus" / edu.JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{edu.JURISDICTION}-{SLUG}.json"
ISSUES = {
    "6/22": {"url": "https://www.bpkg.gov.ba/media/images/2011/07/novine-06-22.pdf", "date": "2022-07-15",
             "masthead": "Godina XXV–Broj 6, 15. jul/srpanj 2022.", "pages": range(57, 70), "title": "O PLAĆAMA, NAKNADAMA",
             "sha256": "53a7bb68506d3f2d3f1f3fd9153d9b2f25ec1e1a4b4338dc4943b858b0d8448a"},
    "16/23": {"url": "https://bpkg.gov.ba/media/images/2024/01/Broj-16.pdf", "date": "2023-12-29",
              "masthead": "Godina XXVI–Broj 16, 29. decembar/prosinac 2023.", "pages": range(259, 262),
              "title": "O IZMJENI UREDBE O PLAĆAMA,",
              "sha256": "25c2b694d10434e00e4f3e3a7a0be16e7757992a9c89421efc1d5515c43e17f3"},
}
TABLE = ["Platni razred | Čin | Koeficijent", "I | Generalni inspektor policije | 6,95", "II | Glavni inspektor | 5,90",
         "III | Samostalni inspektor | 4,90", "IV | Viši inspektor | 4,30", "V | Inspektor | 4,00", "VI | Mlađi inspektor | 3,60",
         "VII | Stariji narednik | 3,30", "VIII | Narednik | 3,10", "IX | Stariji policajac | 2,90", "X | Policajac | 2,70"]
MARK = "@TABLE@"
ACT = {
    "titles": [("part", "POGLAVLJE I (OPĆE ODREDBE)", 1),
               ("part", "POGLAVLJE II (OSNOVICA, OSNOVNA PLAĆA I VRIJEDNOST KOEFICIJENTA)", 3),
               ("part", "POGLAVLJE III (DODACI I UVEĆANJE OSNOVNE PLAĆE)", 3),
               ("part", "POGLAVLJE IV (PLAĆA I NAKNADA PLAĆE)", 2),
               ("part", "POGLAVLJE V (NAKNADE KOJE NEMAJU KARAKTER PLAĆE I DRUGA NOVČANA PRIMANJA)", 4),
               ("part", "POGLAVLJE V. (PRELAZNE I ZAVRŠNE ODREDBE)", 2)],
    "tables": {}, "after_table": None, "spaces": {"daljem t ekstu": "daljem tekstu"},
}
NOTES = [
    "No consolidated text: 6/22 (15. 7. 2022, item 522, pp. 1508-1518; the Government's 135th regular session, 9. 6. 2022, Broj: 03-11-1000/22) with the "
    "amending decree 16/23 (29. 12. 2023, item 1376, pp. 3368-3369; 56th regular session, 15. 12. 2023, Broj: 03-11-2646-1/23) applied by amend.py. "
    "6/22 is in force since 16. 7. 2022 (the day after publication) and applied from 1. 6. 2022 (čl. 32); 16/23 since 30. 12. 2023 (its čl. 2). 6/22 "
    "is printed in Bosnian only, 16/23 in Croatian only; it only deletes words, so the text stays Bosnian.",
    "Legal basis in the enacting clause (left out of articles.jsonl): čl. 23 and 24 of the canton's Zakon o Vladi (8/15, not in corpus/) and čl. 141 tač. f) of its "
    "Zakon o policijskim službenicima (13/19, 7/20, 11/21). Čl. 107 st. (1) of that law leaves the coefficients to a special law; none was found (MH-1485).",
    "Čl. 31 ends the earlier Uredba o plaćama i naknadama policijskih službenika (11/07, 15/10, 13/12, 5/14, 17/16, 12/17, 5/19; not in corpus/).",
    "The base and the point (osnovica, bod) of čl. 6 are set each year by the canton's law on the execution of the budget (corpus/ has those for 2024 to 2026, MH-1853).",
    "Source: the whole issues the Government posts on bpkg.gov.ba, text layer. Pages 1510, 1511 and 3369 were also read as images. The table of čl. 8 is "
    "lines of its paragraph, one per grade, the cells joined by ' | '; its header is printed in capitals.",
    "As printed: 'predhodno' (čl. 6), 'vrijedosti' (čl. 7), 'dodjeliti' (čl. 10), 'odustva', 'učinjenje' (čl. 14), 'mjestorada' (čl. 17), 'službeni' for 'službenik' (čl. 19), "
    "'toškove' (čl. 20), 'uspostavljana', 'od namjanje 60% ', 'podrazumjevaju', 'ovog član' (čl. 23), 'uvisini' (čl. 25), 'šest – mjesečnih' (čl. 28), "
    "'članaov' (čl. 29); 'daljem t ekstu' (čl. 7) is written 'daljem tekstu'. The last chapter is numbered V like the one before it.",
    "Amendment check (2026-12-25): the text of every issue to 15/26 in the Government's archive, in Latin letters, was searched for the decree's title: 16/23 only. "
    "2/24 cites it as '6/22', 8/25 as '6/22 i 16/23'. Not searchable: scanned pages. Not checked: issues after 15/26.",
]


def fetch(number: str, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(issue["url"], FOLDER / "raw" / issue["url"].rsplit("/", 1)[1], offline)
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{number}: not the file read in MH-1816")
    return raw


def lines_of(number: str, offline: bool) -> tuple[list[str], dict]:
    """The decree's lines, from its first chapter or article to its signature block."""
    issue = ISSUES[number]
    edu.ISSUES[number] = (issue["url"], issue["date"], issue["masthead"], issue["sha256"])
    lines, hyphens, _ = edu.issue_lines(bpk.some_pages(fetch(number, offline), issue["pages"]), number)
    start = next(i for i, line in enumerate(lines) if line.startswith(issue["title"]))
    end = next(i for i in range(start, len(lines)) if re.match(r"^Broj: ?03", lines[i]))
    first = next(i for i in range(start, end) if lines[i].startswith("POGLAVLJE") or pay.ARTICLE.match(lines[i]))
    words, compounds = edu.vocabulary(lines, hyphens)
    joined: list[str] = []
    for line in (x for x in lines[first:end] if not pay.RUNNING.match(x)):
        if joined and re.search(r"[a-zčćžšđ]-$", joined[-1]) and line[:1].islower():
            joined[-1] = usk.join(joined[-1], line, hyphens)
        else:
            joined.append(line)
    body, kept, divided = edu.decide_hyphens(joined, hyphens, words, compounds,
                                             {"title": number, "compounds": (), "divided": DIVIDED if number == "6/22" else ()})
    return body, {"kept": kept, "divided": divided}


DIVIDED: tuple[str, ...] = ("utvr-di",)


def mark_table(lines: list[str]) -> list[str]:
    start = lines.index("PLATNI")
    want, text, end = pay.squeeze("".join(TABLE)).lower(), "", start
    while len(text) < len(want):
        text += pay.squeeze(lines[end]).lower()
        end += 1
    if text != want:
        raise SystemExit(f"čl. 8: the table differs from the page:\n{text}\n{want}")
    return lines[:start] + [MARK] + lines[end:]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendment, write nothing")
    args = parser.parse_args()
    lines, report = lines_of("6/22", args.offline)
    articles = pay.split(ACT, mark_table(lines))
    for a in articles:
        a["paragraphs"] = [p.replace(" " + MARK, "\n" + "\n".join(TABLE)) for p in a["paragraphs"]]
    if args.dump:
        for a in articles:
            print("==", a["article"], a.get("part"), a["heading"], *a["paragraphs"], sep="\n")
        print(json.dumps(report, ensure_ascii=False))
        print("\n".join(lines_of("16/23", args.offline)[0]))
        return 0
    if check_sequence(articles) or count_articles(articles) != 32:
        raise SystemExit(f"{count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    amending = " ".join(lines_of("16/23", args.offline)[0])
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    for edit in edits:
        if edit["words"] not in amending:
            raise SystemExit(f"{edit['by']}: {edit['words']!r} not in the amending decree")
    log = amend.apply(articles, [{k: v for k, v in e.items() if k != "words"} for e in edits])
    meta = {
        "title": TITLE, "jurisdiction": edu.JURISDICTION, "rank": "bylaw",
        "gazette": f"{edu.GAZETTE_NAME} " + ", ".join(ISSUES),
        "source_urls": [i["url"] for i in ISSUES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "published": {"issue": "6/22", "date": ISSUES["6/22"]["date"],
                      "source": f"the issue's masthead ('{ISSUES['6/22']['masthead']}')"},
        "source_files": {n: {"sha256": i["sha256"]} for n, i in ISSUES.items()},
        "notes": NOTES + [f"Words divided at line ends and joined ({len(report['divided'])}): " + ", ".join(report["divided"])
                          + ". Hyphens kept: " + (", ".join(report["kept"]) or "none") + ".",
                          "Edits applied: " + "; ".join(log) + "."],
    }
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
