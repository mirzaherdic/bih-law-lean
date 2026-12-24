#!/usr/bin/env python3
"""Ingests the FBiH Zakon o principima lokalne samouprave (Službene novine FBiH 49/06) with 51/09 applied (MH-1043).

  python3 scripts/corpus/fbih_local_self_government.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published, not a
gazette page. 51/09 is the law the High Representative enacted on 29. 7. 2009, from the Bosnian page of ohr.int, which
answers only a browser's User-Agent. The build is procurement.py's (build_act). Python 3 standard library only.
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

labour_bylaws.USER_AGENT = ("Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 "
                            "Safari/537.36")

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/"
OHR = ("https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-dopuni-zakona-o-principima-lokalne-samouprave-u-federaciji-"
       "bosne-i-hercegovine-2/")

# Hyphens of a line break the page keeps inside a word, and titles printed on two lines.
SLIPS = [
    ("usvojeni bu- džet", "usvojeni budžet"),
    ("kan- tonalnog", "kantonalnog"),
    ("I X. NEPOSREDNO UČESTVOVANJE GRAĐANA U ODLUČIVANJU\nU JEDINICAMA LOKALNE SAMOUPRAVE",
     "IX. NEPOSREDNO UČESTVOVANJE GRAĐANA U ODLUČIVANJU U JEDINICAMA LOKALNE SAMOUPRAVE"),
    ("FEDERALNIH I KANTONALNIH\nVLASTI I JEDINICA", "FEDERALNIH I KANTONALNIH VLASTI I JEDINICA"),
]

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 49/06 (30. 8. 2006), in force on the eighth "
    "day after publication (čl. 61), that is 7. 9. 2006. On its entry into force the Zakon o osnovama lokalne samouprave, "
    "Službene novine Federacije BiH 6/95, stopped applying, and so did provisions of cantonal laws on local self-government "
    "and of statutes contrary to it (čl. 58).",
    "Text: the Government of FBiH's old register of laws (Bosnian page), its copy of the law as published, not a gazette page. "
    "The copy posted by Općina Ilijaš has the same words (compared line by line); it divides čl. 44 into two paragraphs, the "
    "second from 'Odluka donesena na referendumu', where the register's page prints one. The Croatian page was not used.",
    "51/09 (5. 8. 2009): the law enacted by the High Representative's decision of 29. 7. 2009, which adds čl. 60a: čl. 18 st. 2 is "
    "not applied, only for the temporary financing of Grad Mostar and only from 1. 4. 2009 to 30. 9. 2009. It is spent; it "
    "changes nothing else. Text from the Bosnian page of ohr.int. The gazette's act list of 51/09 names it only as 'ODLUKA VISOKOG "
    "PREDSTAVNIKA'; the number 51/09 is the one the bill of 2020 on parlamentfbih.gov.ba cites.",
    "Not an official consolidated text. The act lists of Službene novine FBiH 2006-2026 on sluzbenilist.ba "
    "(gazette_toc.py --gazette fbih, read 2026-12-24, MH-1043) name no act of the Parliament amending or "
    "repealing the law. Issues whose page lists no act and whose PDF was not conclusive are not covered: "
    "2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The judgments of the Constitutional Court of FBiH were "
    "searched on the Court's pages in the Internet Archive's copies (MH-1152, 2026-12-24): many measure other "
    "acts by this law and none found reviews it; the opinion U-36/25 of 9. 6. 2026 (pid=1028) says that the units "
    "of local self-government must establish mjesne zajednice. No provision changed.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'). The second level of the list in čl. 8 is "
    "printed with 'o' for a bullet and kept so.",
    "Kept as published: 'samuoprave' (čl. 34 st. 1), 'jednicu' (čl. 21 st. 1), 'pogramskim' (čl. 40 st. 3).",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline)))
    for old, new in SLIPS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n"), ["Two words the page hyphenates inside a line ('bu- džet', 'kan- tonalnog') and two titles it "
                              "breaks over two lines (over čl. 43 and 52) joined."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 49/06, 51/09",
    "url": REGISTER + "34bos.htm",
    "published": {"issue": "49/06", "date": "2006-08-30",
                  "source": "act list of Službene novine FBiH 49/06 on sluzbenilist.ba (gazette_toc.py, MH-1043)"},
    "reader": "fbih_register",
    "read": read,
    "start": "I. OSNOVNA ODREDBA",
    "end_line": "PREDSJEDAVAJUĆI",
    "keep": ("o ",),
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"o ")},
    "amendments": [{"act": "51/09", "file": "51-09.html", "url": OHR}],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
