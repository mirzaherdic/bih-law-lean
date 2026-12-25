#!/usr/bin/env python3
"""Ingests the FBiH Zakon o imunitetu Federacije Bosne i Hercegovine (Službene novine FBiH 19/03) (MH-1706).

  python3 scripts/corpus/fbih_immunity.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published, not a
gazette page, read in the Internet Archive's copy: on 2026-12-25 the Government's site answered scripts with a waiting page.
The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PAGE = "http://www.fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/5bos.htm"
OHR = "https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-imunitetu-federacije-bosne-i-hercegovine/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 19/03 (13. 5. 2003). čl. 9: in force 'odmah'; "
    "the text does not say from which day, so no date of entry into force is given here.",
    "Before it the High Representative had enacted a law of the same title by Decision 39/02 of 6. 10. 2002, Službene novine "
    "Federacije BiH 52/02 (28. 10. 2002), in force provisionally until the Parliament adopts it 'u istom obliku, bez izmjena i dopuna "
    "i bez dodatnih uvjeta'. The Parliament's law replaced it. The two texts (52/02 read on ohr.int, the Internet Archive's copy) have "
    "the same provisions; they differ in 'Zastupničkog' (52/02) and 'Predstavničkog doma' (19/03, čl. 3), 'biće' and 'bit će' "
    "(čl. 9), 'zakonu o krivičnom i zakonu o parničnom postupku' in small letters (52/02, čl. 5), the name of the gazette (čl. 9) and "
    "misprints. 52/02 is not ingested as an act of its own.",
    "Text: the Government of FBiH's old register of laws (Bosnian page), its copy of the law as published, not a gazette page, in the "
    "Internet Archive's copy of 25. 6. 2023. The Croatian page (5hrv.htm) was read and has the same provisions.",
    "Constitutional Court of BiH, U 24/03 of 22. 9. 2004 (Službeni glasnik BiH 5/05): čl. 6 st. 3, čl. 7 st. 2 and čl. 8 are in conformity "
    "with the Constitution of BiH. Read on the Court's site (ustavnisud.ba, U-24-03-25275.pdf). Nothing changed in the text.",
    "Amendment check: the act lists of Službene novine FBiH 2002-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match IMUNITET, "
    "read 2026-12-25) name 52/02, 19/03 and the Pravilnik of the Federal Ministry of Justice of 1/03 (čl. 6 st. 2, 7 st. 1), "
    "no amending or repealing act. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were not conclusive. "
    "Judgments of the Constitutional Court of FBiH on this law were not searched.",
    "Paragraphs are not numbered and are cited by position ('stava 1. člana 3.').",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline)))
    old, new = "Fede- racije", "Federacije"
    if text.count(old) != 1:
        raise SystemExit(f"{old!r} found {text.count(old)} times")
    return text.replace(old, new).split("\n"), ["One word the page hyphenates inside a line ('Fede- racije', čl. 4 st. 2) joined."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-imunitetu-federacije-bosne-i-hercegovine",
    "title": "Zakon o imunitetu Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 19/03",
    "url": "https://web.archive.org/web/20230625195043id_/" + PAGE,
    "urls": [PAGE, "https://web.archive.org/web/20230625195043/" + PAGE, OHR],
    "published": {"issue": "19/03", "date": "2003-05-13",
                  "source": "act list of Službene novine FBiH 19/03 on sluzbenilist.ba (gazette_toc.py, MH-1706)"},
    "reader": "fbih_register",
    "read": read,
    "start": "Član 1.",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "layout": {"line_paragraphs": True},
    "amendments": [],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
