#!/usr/bin/env python3
"""Ingests the Council of Ministers' decisions on pay in the institutions of Bosnia and Herzegovina (MH-1879).

  python3 scripts/corpus/state_pay_bylaws.py [--offline]

Eight decisions under the Zakon o plaćama i naknadama u institucijama BiH: severance pay for surplus (66/09) and on
retirement (58/09), sick pay (58/09), allowances for boards and working bodies (19/09 with 10/12), and the pay base for
2024 to 2027 (52/24, 89/24, 48/25, 86/26). The 2009 texts are the Ministry of Finance and Treasury's copies, read from the
Wayback Machine (the ministry's site does not answer the runner; the gazette's own pages of 2009 need a subscription);
the bases are act pages of sluzbenilist.ba. The text of 10/12 in the ministry's consolidation of 19/09 is compared with the
gazette page. The build is labour_bylaws.py's. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import yu_font  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
MINISTRY = "https://web.archive.org/web/{}id_/http://www.mft.gov.ba/bos/images/stories/odluke/{}"
BIH = "u institucijama Bosne i Hercegovine"
UNCHECKED = ("Issues whose list names no act and whose PDF was not conclusive are not covered: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; "
             "2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; "
             "2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; "
             "2025: 19, 27, 55, 61, 80; 2026: 1, 5.")
CHECK = ("Amendment check (2026-12-25): act lists of Službeni glasnik BiH 2008 to 2026 (gazette_toc.py --gazette bih): {} " + UNCHECKED)
COPY = ("Text: the Ministry of Finance and Treasury's copy of the decision as adopted, read from the Wayback Machine. The act lists of "
        "Službeni glasnik BiH give the issue; its text needs a subscription and was not compared.")
CHANGED = "10/12"   # the only amending act of 19/09
AMENDMENT_URL = GAZETTE + "6SxlmeAUpbI="


def decision(slug: str, title: str, issue: str, date: str, url: str, law: str, notes: list[str], **extra) -> dict:
    return {"jurisdiction": "state", "slug": slug, "title": title, "gazette": f"Službeni glasnik BiH {issue}", "law": law, "url": url,
            "start": "Na osnovu", "end": "VM broj", "reader": read, "notes": notes,
            "published": {"issue": issue.split(",")[0], "date": date,
                          "source": f"act list of Službeni glasnik BiH {issue.split(',')[0]} on sluzbenilist.ba (gazette_toc.py, MH-1879)"}, **extra}


def base(year: int, issue: str, date: str, key: str, amount: str, vm: str, adopted: str, more: list[str]) -> dict:
    return decision(
        f"odluka-o-visini-osnovice-za-obracun-place-zaposlenim-u-institucijama-bosne-i-hercegovine-za-{year}-godinu",
        f"Odluka o visini osnovice za obračun plaće zaposlenim {BIH} za {year}. godinu", issue, date, GAZETTE + key,
        "Zakon o plaćama i naknadama čl. 7 st. 1",
        [f"Decision of the Council of Ministers under čl. 7 st. 1 of the Zakon o plaćama i naknadama {BIH}, {adopted} (VM broj {vm}): the pay base "
         f"for {year} is {amount} KM. Text: the act page of sluzbenilist.ba, which says the act 'was not entered in Bosnian'; the Latin text "
         "on the page is the one taken.", *more, CHECK.format(f"no decision amends or replaces the base for {year}.")])


def read(raw: bytes) -> list[str]:
    """The decision's lines: YU font decoded, the recital joined to one line, headings set apart, the title's lines left out."""
    lines = labour_bylaws.text_lines({}, raw)
    if any("^lan" in line for line in lines):
        lines = [yu_font.decode(line) for line in lines]
    lines = [line.replace("Ď", "đ").replace("Član l.", "Član 1.").replace("(l) ", "(1) ") for line in lines]
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    title = next(i for i in range(first, len(lines)) if lines[i] == "ODLUKU")
    start = lines.index("Član 1.", title)   # the title's own lines, and the consolidation's label, are in meta.json
    out = [" ".join(lines[first:title])]
    for line in lines[start:]:
        heading = re.match(r"(\([A-ZŽŠČĆĐ][^()]+\)) (?=[A-ZŽŠČĆĐ])", line)
        out += [heading[1], line[heading.end():]] if heading else [line]
    return out


RIGHT = "Odluka o načinu i postupku ostvarivanja prava na "
RIGHT_SLUG = "odluka-o-nacinu-i-postupku-ostvarivanja-prava-na-"
SURPLUS = decision(
    RIGHT_SLUG + "naknadu-za-prekobrojnost-u-institucijama-bosne-i-hercegovine", f"{RIGHT}naknadu za prekobrojnost {BIH}", "66/09", "2009-08-24",
    MINISTRY.format("20200905060718", "naknada%20za%20prekobrojnost%20BS.pdf"), "Zakon o plaćama i naknadama čl. 30 st. 2, 47",
    ["Decision of the Council of Ministers, 2 July 2009 (VM broj 178/09), on severance pay of surplus civil servants and pay of employees made "
     "available; in force on the day after publication (čl. 5).", COPY + " The copy's text layer prints 'Ď' for 'đ', put right here.",
     CHECK.format("no amending act.")])
RETIREMENT = decision(
    RIGHT_SLUG + "otpremninu-prilikom-odlaska-u-penziju-u-institucijama-bosne-i-hercegovine", f"{RIGHT}otpremninu prilikom odlaska u penziju {BIH}",
    "58/09", "2009-07-27", MINISTRY.format("20200905060827", "05.%20otpremnina%20za%20odlazak%20u%20penziju.pdf"),
    "Zakon o plaćama i naknadama čl. 30 st. 2, 46",
    ["Decision of the Council of Ministers, 17 June 2009 (VM broj 173/09), on severance pay on retirement; in force on the day after publication "
     "(čl. 6).", COPY + " Latin YU font, decoded with yu_font.py; 'Član l.' (letter l) read as 'Član 1.'.",
     "Kept as printed: 'člana 46. … i članu 50.' (čl. 1), 'rukovodioc' (čl. 3), 'prilikom odlasku' (čl. 4).", CHECK.format("no amending act.")])
SICK = decision(
    RIGHT_SLUG + "naknadu-za-bolovanje-u-institucijama-bosne-i-hercegovine", f"{RIGHT}naknadu za bolovanje {BIH}", "58/09", "2009-07-27",
    MINISTRY.format("20200905062626", "08.%20naknada%20za%20bolovanje.pdf"), "Zakon o plaćama i naknadama čl. 30 st. 2, 34",
    ["Decision of the Council of Ministers, 17 June 2009 (VM broj 171/09), on sick pay; in force on the day after publication (čl. 6).",
     COPY + " Latin YU font, decoded with yu_font.py.",
     "No longer in force: the decision on sick pay of 6/26 (VM broj 185/25) ended it when it started to apply, on 1 October 2025 (its čl. 6, 7; MH-1890).",
     CHECK.format("no amending act.")])
BODIES = decision(
    "odluka-o-kriterijima-za-utvrdjivanje-novcane-naknade-za-rad-u-upravnim-odborima-nadzornim-i-drugim-odborima-i-drugim-radnim-tijelima-iz-"
    "nadleznosti-institucija-bosne-i-hercegovine",
    "Odluka o kriterijima za utvrđivanje novčane naknade za rad u upravnim odborima, nadzornim i drugim odborima i drugim radnim tijelima iz "
    "nadležnosti institucija Bosne i Hercegovine", "19/09, 10/12", "2009-03-10",
    "https://web.archive.org/web/20240831105437id_/https://mft.gov.ba/Content/OpenAttachment?id=4e137562-ef9c-411f-8b4e-fe233591e28b&lang=bs",
    "Zakon o plaćama i naknadama čl. 39 st. 1",
    ["Decision of the Council of Ministers, 5 February 2009 (VM broj 12/09), on allowances for work in boards and working bodies; in force on "
     "adoption, applied from 1 January 2009 (čl. 8, 12).",
     "Text: 'Neslužbeni prečišćeni tekst (\"Službeni glasnik BiH\", br. 19/09 i 10/12)' of the Ministry of Finance and Treasury, posted on "
     "17 December 2021 and read from the Wayback Machine. 10/12 (9 November 2011, VM broj 244/11) replaced čl. 7; the recipe finds its text, word "
     "for word, on the act page of sluzbenilist.ba. The text of 19/09 itself needs a subscription and was not compared.",
     "Kept as printed: 'stav (1)' cited of čl. 1, which numbers no paragraph; 'nadzornog i drugim odborima' (čl. 4); 'drugi odborima' (čl. 6). "
     "'(l)' (letter l) before čl. 4 st. 1 is read as '(1)'.",
     CHECK.format("10/12 is the only amending act; none followed 88/15, which added st. 3 to 5 to čl. 39 of the law.")],
    consolidated=True)
ACTS = [
    SURPLUS, RETIREMENT, SICK, BODIES,
    base(2024, "52/24", "2024-07-30", "rSe8vqegSQo=", "600,00", "127/24", "4 July 2024",
         ["In force on adoption, applied from the month after the adoption of the budget for 2024 (čl. 4)."]),
    base(2025, "89/24", "2024-12-24", "jlZ5LzvGiYI=", "631,50", "227/24", "27 November 2024", ["In force on adoption, applied in 2025 (čl. 4)."]),
    base(2026, "48/25", "2025-08-08", "n2oIzmVDHOg=", "690,86", "103/25", "24 July 2025",
         ["In force on adoption, applied in 2026 (čl. 4). Its čl. 4 st. 2 repeats čl. 7 st. 6 of the law as it stood before 41/26."]),
    base(2027, "86/26", "2026-12-01", "hSgztz5k76kjn45hhjidGo8Y=", "785,50", "192/26", "28 October 2026", ["In force on adoption, applied in 2027 (čl. 4)."]),
]


def check_bodies(offline: bool) -> None:
    """10/12's čl. 7 must stand in the consolidation as the gazette prints it; meta.json gets the consolidation's status."""
    folder = labour_bylaws.folder(BODIES)
    path = folder / "raw" / "10-12.html"
    if not offline:
        path.write_bytes(labour_bylaws.fetch(AMENDMENT_URL))
    page = labour_bylaws.squeeze("".join(labour_bylaws.text_lines(BODIES, path.read_bytes())))
    articles = [json.loads(line) for line in (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    seven = next(a for a in articles if a["article"] == "čl. 7")
    for text in (seven["heading"], seven["paragraphs"][0].rstrip(".")):
        if labour_bylaws.squeeze(text) not in page:
            raise SystemExit(f"čl. 7 differs from {CHANGED}: {text!r}")
    meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"].append(AMENDMENT_URL)
    meta["consolidation"] = {"status": "unofficial", "by": "Ministry of Finance and Treasury of BiH", "by_bs": "Ministarstvo finansija i trezora BiH",
                             "label": "Neslužbeni prečišćeni tekst", "evidence": "Text: 'Neslužbeni prečišćeni tekst"}
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    offline = parser.parse_args().offline
    for act in ACTS:
        labour_bylaws.build(act, offline)
    check_bodies(offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
