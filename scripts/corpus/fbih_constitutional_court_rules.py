#!/usr/bin/env python3
"""Ingests the rules of procedure of the Constitutional Court of FBiH (Poslovnik, Službene novine FBiH 40/10, 18/16) (MH-1735).

  python3 scripts/corpus/fbih_constitutional_court_rules.py [--offline]    build corpus/fbih/<slug>/
  python3 scripts/corpus/fbih_constitutional_court_rules.py --compare      differences of 40/10 from the Court's Bosnian copy

Both texts are the Court's own copies in Serbian (Cyrillic), read in the Internet Archive. 18/16 is a scan with no text layer,
transcribed from a rendering (g4.py) in scripts/corpus/transcribed/; no copy of it in another language was found. The later decisions
(26/23, 37/24, 98/25) were not found: see NOTES. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import cyrillic  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SITE = "http://www.ustavnisudfbih.ba"
BASE = f"https://web.archive.org/web/20181123111530id_/{SITE}:80/sr/dokumenti/poslovnik.pdf"
AMENDING = f"https://web.archive.org/web/20181123123336id_/{SITE}:80/sr/dokumenti/odluka%20o%20izmjenama%20poslovnika%20srp.pdf"
BOSNIAN = f"https://web.archive.org/web/20160328042727id_/{SITE}:80/bs/dokumenti/poslovnik.pdf"
TRANSCRIBED = Path(__file__).resolve().parent / "transcribed" / "fbih-odluka-o-izmjenama-i-dopunama-poslovnika-ustavnog-suda-18-16.txt"

BREAKS = [
    ("ОДЛУКА НАДЛЕЖНОГ СУДА О\nИМУНИТЕТУ", "ОДЛУКА НАДЛЕЖНОГ СУДА О ИМУНИТЕТУ"),   # a chapter title on two lines
    ("\nЧланак 50.\n", "\nЧлан 50.\n"),   # the Croatian word in the Serbian copy
    ("\nПисмено изјашњење прочитат", " Писмено изјашњење прочитат"),   # čl. 18 st. 3
    (" Уколико се јавни ред", "\nУколико се јавни ред"),   # čl. 33 st. 2
    (" Савјетник Суда задужен", "\nСавјетник Суда задужен"),   # čl. 36 st. 6
    ("снази, –да се ради", "снази,\n– да се ради"),   # čl. 41 st. 2, third indent
    ("\nВијеће ће наставити", " Вијеће ће наставити"),   # čl. 49 st. 6
]

NOTES = [
    "NOT CONSOLIDATED TO DATE. Rules of the Constitutional Court of FBiH of 24. 6. 2010 (No. P-134/10), Službene novine Federacije BiH 40/10 (14. 7. 2010), in "
    "force the day after publication (čl. 65), with the decision of 23. 2. 2016 (No. P-52/16), 18/16 (9. 3. 2016), applied. Three later decisions of the "
    "Court were NOT found and are NOT applied: 'Odluka o izmjeni Poslovnika' 26/23 (12. 4. 2023), 'Odluka o izmjeni Poslovnika' 37/24 (22. 5. 2024) and "
    "'Odluka o preciziranju Poslovnika' 98/25 (24. 12. 2025). Which articles they change is not known.",
    "Search for the three decisions (2026-12-25): the Court's site does not answer from the runner; the Internet Archive's list of the domain has "
    "only the texts of 2010 and 18/16 (the Bosnian file was still the text of 2010 on 11. 5. 2024), and the site's page 'Poslovnik' was never archived; web searches "
    "found no copy; the gazette's texts need a subscription.",
    "What the Court's later judgments quote as the text in force (their section on the relevant law, the Court's site in the Internet Archive, read 2026-12-25), word for word as in "
    "40/10. Citing the rules as '40/10, 18/16, 26/23, 37/24 i 98/25': čl. 39 st. 1 (U-35/25, 6. 5. 2026), čl. 41 st. 1 (U-14/26, 9. 6. 2026), čl. 44 (U-27/26, 20. 8. 2026), "
    "čl. 49 st. 2 (U-24/26, 27. 7. 2026) and st. 5 to 9 (U-27/26). Up to 37/24: also čl. 42 st. 1 item 4 (U-56/23, 27. 5. 2024), čl. 49 as a whole (U-4/25, 4. 3. 2025). "
    "Up to 26/23: also čl. 39 st. 3, čl. 40 st. 8 and 9, čl. 53 st. 1, čl. 57, čl. 58 st. 2 and čl. 59 (U-20/23, 20. 6. 2023; U-32/23, 1. 11. 2023), čl. 41 st. 2 (U-12/23, 22. 11. 2023), čl. 60 and čl. 61 st. 1 and 2 (U-25/22, 18. 4. 2023). "
    "U-18/24 (2. 10. 2024) relies on čl. 13 st. 1 and čl. 25 for a session without a hearing."
    " One quotation raises a question: U-3/25 (17. 9. 2025, with 37/24) quotes the paragraph on opinions, st. 4 of čl. 39 here, under 'Član 39. stav 3.', run together with st. 1; a slip, or a sign that 37/24 changed the paragraphs of čl. 39. No other quotation read differs from the text here in substance; the other articles are unconfirmed after 18/16.",
    "Text: the Constitutional Court's own copies in Serbian (Cyrillic), Internet Archive's copies of 23. 11. 2018; not gazette pages. 18/16 is a scan, transcribed "
    "(scripts/corpus/transcribed/); it was found in Serbian only, so the whole act is kept in Cyrillic, as the law on the proceedings before the Court is. 40/10 was compared word "
    "by word with the Court's Bosnian copy: the same provisions; the differences are of language only ('stav' for 'stajalište', 'izuzetno' for 'iznimno', 'mijenja' for 'preinačava' "
    "in čl. 40). Its title here is the gazette's Latin one.",
    "18/16 čl. 3 changes 'став 1. тачка 6.' of čl. 17; the only item 6 stands in st. 2, and it is changed there. 18/16 čl. 7 adds 'a new čl. 64' after čl. 63 without renumbering "
    "čl. 64 and 65, so two articles bear the number 64: the first is that of 18/16 (its words 'Ова Одлука' mean the decision 18/16), the second that of 40/10.",
    "Kept as printed: 'донесене одлуку' (čl. 21 st. 3), 'Босне И Херцеговине' (čl. 61 st. 8). The heading 'Чланак 50.' (the Croatian word) is read as 'Члан 50.'. "
    "Čl. 59 cites 'поглавље VI', but the appeals on immunity it speaks of are in chapter VIII. Čl. 49 st. 1 cites čl. IV.A.18a and Amendment XL of the Constitution, deleted by "
    "Amendment CXIX (79/22), their content now in čl. IV.A.18.",
    "Amendment check: act lists of Službene novine FBiH 2010-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, 'POSLOVNIK', body 'USTAVN', read 2026-12-25). "
    "Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were not conclusive. One ruling of 2026 (U-27/26) writes '38/25' for '98/25' once; 38/25 lists no such act.",
    "Line breaks: the Serbian copy breaks čl. 18 st. 3 and čl. 49 st. 6 in two and runs together čl. 33 st. 1 and 2, čl. 36 st. 5 and 6 and the last two indents of čl. 41 st. 2; the paragraphs here "
    "are those of the Bosnian copy, whose numbering of čl. 49 the Court cites (U-27/26: 'st. 5., 6., 7., 8. i 9.').",
    "Paragraphs are not numbered and are cited by position ('става 1. овог члана').",
]


def clean(lines: list[str]) -> list[str]:
    """Reads the Serbian copy with the line breaks of the Bosnian one, whose numbering of čl. 49 the Court itself cites."""
    text = "\n".join(lines) + "\n"
    for old, new in BREAKS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.splitlines()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return clean(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Čl. 25, 39 and 50 have no title: the line read as one is their first paragraph."""
    for a in articles:
        if a["article"] in ("čl. 25", "čl. 39", "čl. 50"):
            a["paragraphs"].insert(0, a.pop("heading"))
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": "poslovnik-ustavnog-suda-federacije-bosne-i-hercegovine",
    "title": "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    "rank": "bylaw",
    "gazette": "Službene novine Federacije BiH 40/10, 18/16",
    "url": BASE,
    "urls": [f"{SITE}/sr/dokumenti/poslovnik.pdf", BASE],
    "also": [BOSNIAN],
    "read": read,
    "start": "I. - ОПШТЕ ОДРЕДБЕ",
    "end": "Број: П-134/10",
    "layout": {"line_paragraphs": True, "title_below": True, "list_item": re.compile(r"(\d{1,2}\.|–) ")},
    "fix": fix,
    "amendments": [{"act": "18/16", "url": AMENDING, "file": "18-16.pdf", "transcription": TRANSCRIBED.read_text(encoding="utf8")}],
    "published": {"issue": "40/10", "date": "2010-07-14", "source": "act list of Službene novine FBiH 40/10 on sluzbenilist.ba (gazette_toc.py --gazette fbih, MH-1735)"},
    "notes": NOTES,
}


def compare() -> None:
    """Prints where 40/10 in Serbian, in Latin letters, and the Court's Bosnian copy differ (a reader judges the list)."""
    left = " ".join(cyrillic.read(line) for line in labour_bylaws.text_lines(ACT, labour_bylaws.fetch(BASE))).split()
    right = " ".join(labour_bylaws.text_lines(ACT, labour_bylaws.fetch(BOSNIAN))).split()
    for tag, a, b, c, d in difflib.SequenceMatcher(None, left, right, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(left[a:b]), "|", " ".join(right[c:d]))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="only list the differences from the Court's Bosnian copy")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
