#!/usr/bin/env python3
"""The history of the USK Zakon o prostornom uređenju i građenju (MH-598): the 2011 law and the laws that amended it
before the consolidated text in corpus/ (8/25 – Novi prečišćeni tekst, with 8/26 applied, MH-154).

  python3 scripts/corpus/usk_spatial_history.py [--offline]

The consolidated text 8/25 keeps no final article of its own: the act's entry into force is that of the 2011 law
(10/11, čl. 195), and each amending law has its own final article, not written into the act. This script fetches the
whole issues of Službeni glasnik Unsko-sanskog kantona that hold them (www.sluzbeniglasnikusk.com,
'do.php?form=download&id=N'; the archive's issue lists need a login since December 2026, corpus/SOURCES.md), reads
each issue's text layer as usk_education.py does, checks that the masthead's date, the act's title and its final
article occur in it word for word (whitespace aside), and writes
corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/amending_acts.jsonl: one line per law, the 2011
law first (`role: enactment`, the meta.json `validity.enacted_by`), then the amending laws, for scripts/corpus/validity.py.
What each amending law changed is in documentation/leads/mh-598-usk-spatial-history.md. --offline re-reads the issues
already in the act's raw/history/ folder.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402

ROOT = HERE.parent.parent
ACT = ROOT / "corpus" / "canton-unsko-sanski" / "zakon-o-prostornom-uredjenju-i-gradjenju"
DOWNLOAD = usk.GAZETTE + "do.php?form=download&id={id}"
# Issues before 2023 draw č, Č, ž, đ in some fonts as 'ĉ', 'Ĉ', 'ţ', 'Ď'/'Ċ' (corpus/SOURCES.md).
OLD_FONTS = ("ĉĈţĎĊ", "čČžđđ")
TITLE = "Zakon o prostornom uređenju i građenju"

# number, archive id, file the id redirects to (read 2026-12-18), masthead date as printed and as a day, the law's
# title, its Assembly number, and its final article as printed.
LAWS = [
    ("10/11", 124, "sl_glasnik_2011/sl_gl_br_10.pdf", "27. juna 2011.", "2011-06-27",
     "Zakon o prostornom uređenju i građenju", "01-02-1-136/11", "čl. 195",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u ''Službenom glasniku Unsko-sanskog kantona''."),
    ("13/11", 127, "sl_glasnik_2011/sl_gl_br_13.pdf", "25. jula 2011.", "2011-07-25",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01-02-1-150/11", "čl. 12",
     'Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku Unsko-sanskog kantona".'),
    ("19/11", 133, "sl_glasnik_2011/sl_gl_br_19.pdf", "15. novembra 2011.", "2011-11-15",
     "Zakon o dopunama Zakona o prostornom uređenju i građenju", "01-02-1-221/11", "čl. 2",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Službenom glasniku Unsko-sanskog kantona’’."),
    ("8/13", 64, "sl_glasnik_2013/sl_gl_br_8.pdf", "Ponedjeljak, 20. maja 2013.", "2013-05-20",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01-02-1-527/13", "čl. 29",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Službenom glasniku Unsko - sanskog kantona’’."),
    ("3/16", 10, "sl_glasnik_2016/Sl.gl.3-16.pdf", "Srijeda, 10. februar 2016.", "2016-02-10",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01-02-1-263/16", "čl. 19",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Službenom glasniku Unsko - sanskog kantona.’’"),
    ("15/20", 509, "5edf65e5efda4_15.pdf", "Utorak, 9. juni 2020.", "2020-06-09",
     "Zakon o izmjeni Zakona o prostornom uređenju i građenju", "01-02-1-185/20", "čl. 2",
     "Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u „Službenom glasniku Unsko-sanskog kantona“."),
    ("10/22", 574, "625922f24446e_10.pdf", "Petak, 15. aprila 2022.", "2022-04-15",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01-02-1-413/22", "čl. 6",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Unsko - sanskog kantona“."),
    ("23/23", 631, "653dc09babd0a_23.pdf", "Petak, 27. oktobra 2023.", "2023-10-27",
     "Zakon o izmjeni Zakona o prostornom uređenju i građenju", "01/1-2-45-180/23", "čl. 3",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u Službenom glasniku Unsko-sanskog kantona."),
    ("7/24", 645, "65eb244704756_07.pdf", "Četvrtak, 7. marta 2024.", "2024-03-07",
     "Zakon o izmjenama Zakona o prostornom uređenju i građenju", "01/1-2-45-267/24", "čl. 6",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Službenom glasniku Unsko-sanskog kantona“."),
    ("13/24", 651, "662f479882721_13.pdf", "Petak, 26. aprila 2024.", "2024-04-26",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01/1-2-45-297/24", "čl. 9",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Unsko-sanskog kantona“."),
    ("1/25", 680, "677fb5aeb8d46_01.pdf", "četvrtak, 9. januara 2025.", "2025-01-09",
     "Zakon o izmjenama Zakona o prostornom uređenju i građenju", "01/1-2-45-407/24", "čl. 3",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Unsko-sanskog kantona'“."),
    ("8/26", 718, "69df34104e815_08.pdf", "Utorak, 14. aprila 2026.", "2026-04-14",
     "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "01/1-2-45-650/26", "čl. 5",
     "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Unsko-sanskog kantona“."),
]


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def caps(text: str) -> str:
    """Letters only, upper case: the title is printed in capitals, sometimes spaced ('Z A K O N')."""
    return re.sub(r"[^A-ZČĆŽŠĐ]", "", text.upper())


def read(number: str, ident: int, offline: bool) -> str:
    path = ACT / "raw" / "history" / (number.replace("/", "-") + ".pdf")
    raw = usk.fetch(DOWNLOAD.format(id=ident), path, offline)
    year = 2000 + int(number.split("/")[1])
    lines, _ = usk.joined_lines(raw, OLD_FONTS if year < 2023 else None)
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in the act's raw/history/ folder")
    args = parser.parse_args()
    rows, problems = [], []
    for number, ident, file, masthead, day, title, assembly, article, words in LAWS:
        text = read(number, ident, args.offline)
        flat = squeeze(text)
        if masthead not in flat:
            problems.append(f"{number}: masthead date {masthead!r} not in the issue")
        if caps(title) not in caps(text):
            problems.append(f"{number}: title {title!r} not in the issue")
        if squeeze(words) not in flat:
            problems.append(f"{number}: final article not in the issue: {words!r}")
        if assembly not in flat:
            problems.append(f"{number}: Assembly number {assembly!r} not in the issue")
        row = {"act": number, "title": title, "number": assembly, "article": article, "paragraphs": [words],
               "published": day,
               "source": (f"{usk.GAZETTE}files/{file} (Službeni glasnik Unsko-sanskog kantona {number}, archive id "
                          f"{ident}; masthead '{masthead}'; text layer, read 2026-12-18)"),
               "issue": "MH-598"}
        if number == "10/11":
            row["role"] = "enactment"
            row["note"] = ("the act's first publication; its final article, which the consolidated texts 12/13 and "
                           "8/25 do not keep, gives the act's entry into force (meta.json validity.enacted_by)")
        rows.append(row)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    with (ACT / "amending_acts.jsonl").open("w", encoding="utf8") as f:
        for row in rows:
            f.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{(ACT / 'amending_acts.jsonl').relative_to(ROOT)}: {len(rows)} laws")
    return 0


if __name__ == "__main__":
    sys.exit(main())
