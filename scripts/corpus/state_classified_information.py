#!/usr/bin/env python3
"""Ingests the state law on the protection of classified information (MH-899).

  python3 scripts/corpus/state_classified_information.py [--offline]        --offline: split the original in raw/

Zakon o zaštiti tajnih podataka, Službeni glasnik BiH 54/05 and 12/09, from the Parliamentary Assembly's unofficial
consolidated text. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import state_border_residence  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
PROSECUTOR = "https://www.tuzilastvobih.gov.ba/files/docs/"
MINISTRY_KS = "https://ms.ks.gov.ba/sites/ms.ks.gov.ba/files/2024-12/"

FOOTNOTE_1 = re.compile(r"1Neslužbeni prečišćeni tekst sadrži: |Neslužbeni prečišćeni tekst služi za internu upotrebu ")
# (text as the PDF's lines give it, text meant); each must occur, checked against 54/05 and 12/09
REPAIRS = [
    ("Član 83a3.", "Član 83a."),   # the footnote mark
    ('3Članom 34. Zakona o izmjenama i dopunama Zakona o zaštiti tajnih podataka ("Službeni glasnik BiH", broj 12/09) dodaje '
     "se novi član 83a., koji nema naziv. usaglašen", "usaglašen"),
    ("Član 30 a.", "Član 30a."),
    ("Obavještajnosigurnosn", "Obavještajno-sigurnosn"),   # hyphens lost at line ends
    ("Sigurnosnoobavještajnoj", "Sigurnosno-obavještajnoj"),
    ("2) Postupak ponovne provjere", "(2) Postupak ponovne provjere"),
    ("Komisiju iz člana l. odnosno", "Komisiju iz člana 14. odnosno"),   # 12/09: 'člana l4.', the letter l for 1
]
# sentences that begin a line only because the page ends above them; 54/05 prints them inside the paragraph
BROKEN = ("Zakona.", "INTERNO.", "TAJNO)", "TAJNO,", "POVJERLJIVO i TAJNO i", "PODACIMA", "13. i 14.),", "Ta osoba, kao i šef",
          "Nadležni organ za donošenje odluke o prekobrojnosti", "Komisija o žalbi raspravlja i donosi odluku koju dostavlja "
          "nadležnoj osobi", "Prekobrojna osoba raspoređuje se")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    lines = [x for x in labour_bylaws.text_lines(act, path.read_bytes()) if not FOOTNOTE_1.match(x)]
    used: set[str] = set()
    out: list[str] = []
    for line in lines:
        for printed, meant in REPAIRS:
            if printed in line and not (printed.startswith("2)") and not line.startswith(printed)):
                line = line.replace(printed, meant)
                used.add(printed)
        start = next((b for b in BROKEN if line.startswith(b)), None)
        if start:
            out[-1] += " " + line
            used.add(start)
        else:
            out.append(line)
    unused = ({p for p, _ in REPAIRS} | set(BROKEN)) - used
    if unused:
        raise SystemExit(f"{act['slug']}: not found in the source: {sorted(unused)}")
    return out, []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-zastiti-tajnih-podataka",
    "title": "Zakon o zaštiti tajnih podataka",
    "gazette": "Službeni glasnik BiH 54/05, 12/09",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=fbacc872-428b-4f32-9bfb-b07f033cd18c&langTag=bs",
    "published": {"issue": "54/05", "date": "2005-08-09",
                  "source": "act list of Službeni glasnik BiH 54/05 on sluzbenilist.ba (gazette_toc.py, MH-899)"},
    "consolidated": True,
    "read": read,
    "start": "POGLAVLJE I - OPĆE ODREDBE",
    "end_line": "***",
    "fix": state_border_residence.join_lines,
    "amendments": [],
    "also": [PARLIAMENT + "LawDetails?lawId=1127",
             PROSECUTOR + "zakon_o_zastiti_tajnih_podataka_-_54_05_-_bos.pdf",
             PROSECUTOR + "zakon_o_zastiti_tajnih_podataka_-_izmjena_12_09_-_bos.pdf",
             MINISTRY_KS + "zakon_o_zastiti_tajnih_podataka_12-09.pdf"],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 54/05 (9. 8. 2005), amended by 12/09 (10. 2. 2009); each in "
        "force on the eighth day after publication (54/05 čl. 88, 12/09 čl. 37).",
        "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (novembar 2016., parlament.ba, law 1127), an "
        "unofficial text for internal use. It was compared word by word with 54/05 and, amendment by amendment, with 12/09 in the "
        "copies of the Prosecutor's Office of BiH (tuzilastvobih.gov.ba; not gazette pages): it differs from 54/05 only by 12/09, "
        "save for the points in the next note.",
        "Repaired against those copies: hyphens lost at line ends ('Obavještajnosigurnosne', 'Sigurnosnoobavještajnoj'); the "
        "paragraph number '2)' of čl. 58 st. 2, '(2)' in 54/05; čl. 87b 'iz člana l.', where 12/09 prints 'iz člana l4.' (the letter "
        "l for the digit 1), read as 'člana 14.'; sentences set on a new line only because the page ends above them (čl. 28 st. 5, 32 "
        "st. 4, 45 st. 1, 61 st. 1). In čl. 6 st. 1 tač. b the items are numbered 1) to 4), as čl. 6 st. 2 cites them; 54/05 prints a) "
        "to d). The editor's footnotes are left out.",
        "The act lists of Službeni glasnik BiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match TAJN --match "
        "POVJERLJIV, read 2026-12-22, MH-899) list no later amending act. Issues whose page lists no act and whose PDF was not "
        "conclusive are not covered: 2007/017, 025, 2013/016, 2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, "
        "061, 063, 065, 2018/073, 2019/018, 031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, "
        "2021/037, 055, 072, 2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, 2024/001, 030, 045, 076, "
        "2025/019, 027, 055, 061, 080, 2026/001, 005.",
        "References that do not fit, kept as printed: the appeals commission is 'Komisija iz člana 14. ovog zakona' in čl. 15e st. 1 "
        "and 'iz člana 14. odnosno člana 21. ovog zakona' in čl. 87b and 87c st. 2, but these are articles 14 and 21 of the amending law "
        "12/09, which put the commission into čl. 31 st. 2 and čl. 45 st. 1; čl. 14 of the law itself is on the persons who may set "
        "the level VRLO TAJNO and čl. 21 on the lowest level. čl. 51 cites 'člana 49. stav (1) tačka g)', an article of one "
        "unnumbered paragraph.",
        "Left behind by 12/09, kept as printed: čl. 30 st. 4, 36 st. 1 and 2 and 59 st. 2 take opinions of the bodies 'iz člana 30. stav (5)', "
        "in 54/05 the authority's own competent structures, which 12/09 čl. 11 moved to st. 7; čl. 73 st. 2 still names the 'Državna granična služba' (now the Granična policija); "
        "čl. 55 st. 2 lays data before the parliamentary commission 'u žalbenom postupku', although since 12/09 the appeal goes to a "
        "commission the Council of Ministers appoints; 'Komisija' is defined three ways (čl. 15e the appeals commission, čl. 36 st. 4 "
        "'Zajednička komisija', čl. 77 the parliamentary commission).",
        "čl. 83a, 87a, 87b and 87c are transitional provisions of 12/09: 'ovaj zakon' in them is 12/09, and their time limits run from "
        "its entry into force.",
        "Kept as printed: 'sigurnose' (čl. 49 tačka s), 'stranih pravnim licima' (čl. 30a st. 1), 'tajnih podatka' (čl. 87a st. 2).",
    ],
}
CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
    "label": "Neslužbeni prečišćeni tekst",
    "evidence": "unofficial text for internal use",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
