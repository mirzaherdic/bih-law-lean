#!/usr/bin/env python3
"""Ingests the FBiH law on the establishment of the Institute for medical assessment of health, 70/07 to 25/22 (MH-1954).

  python3 scripts/corpus/fbih_medical_institute.py [--offline]

The base text and the amending laws 26/14 and 40/18 are read in the Government's old register of laws (the Internet
Archive's copies), 25/22 in the text the Parliament publishes as adopted. The amending laws are applied from the edit
list in amendments/, each checked against its own text. Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SLUG = "zakon-o-osnivanju-instituta-za-medicinsko-vjestacenje-zdravstvenog-stanja"
QUOTES = str.maketrans("„“”", '"""')
MARK = "¶"


def register(stamp: str, path: str) -> str:
    return f"https://web.archive.org/web/{stamp}id_/https://fbihvlada.gov.ba/bosanski/zakoni/{path}"


ACT = {
    "slug": SLUG, "jurisdiction": "fbih", "rank": "law",
    "title": "Zakon o osnivanju Instituta za medicinsko vještačenje zdravstvenog stanja",
    "gazette": "Službene novine Federacije BiH 70/07, 26/14, 40/18, 25/22",
    "url": "https://web.archive.org/web/20071018103042id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2007/zakoni/16bos.htm",
    "start": "I. OSNOVNE ODREDBE", "until": "Predsjedavajući", "reader": "fbih_register", "layout": {"line_paragraphs": True},
    "published": {"issue": "70/07", "date": "2007-10-01", "source": "act list of Službene novine FBiH (sluzbenilist.ba)"},
    "amendments": [
        {"act": "26/14", "file": "26-14.htm", "url": register("20220818084418", "2014/zakoni/6.html")},
        {"act": "40/18", "file": "40-18.htm", "url": register("20220817164240", "2018/zakoni/12.htm")},
        {"act": "25/22", "file": "25-22.pdf",
         "url": "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2022/Zakon%20o%20izmjenama%20o%20institutu%20bos.pdf"},
    ],
    "notes": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 70/07 (1. 10. 2007), in force on the eighth day after publication (čl. 35; by our count 9. 10. 2007), with the "
        "amending laws 26/14 (4. 4. 2014), 40/18 (25. 5. 2018) and 25/22 (31. 3. 2022), each in force on the eighth day after publication (by our count 12. 4. 2014, 2. 6. 2018 and 8. 4. 2022). MH-1954.",
        "Act lists of Službene novine FBiH 2007 to 100/26 read on 2026-12-25 (gazette_toc.py; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other act amends or repeals the law, and no judgment of the "
        "Constitutional Court of the Federation on it is listed by title.",
        "A bill to supplement the law (Parliament, no. 02-02-1946/26 of 23. 10. 2026) is in procedure and is not part of this text: it would add čl. 23a on personal data. Its čl. 1 cites the law as 70/07, 26/14, 40/18 and 25/22, the same acts.",
        "Sources: 70/07, 26/14 and 40/18 in the Government's old register of laws (Internet Archive), 25/22 in the text the Parliament publishes as adopted. 40/18 was read on its gazette page too (act 740, a scan "
        "the Federal Ministry of Labour and Social Policy posts, api.fmrsp.gov.ba/files/e0fdc5a5-d405-4ef6-b9a2-4010903e1b0e): the same words. The gazette pages of 70/07, 26/14 and 25/22 were not read: compare them before a finding quotes a provision. "
        "The Ministry's copy of the Croatian text of 70/07 (files/ae5b410d-2b42-4773-b537-f387bddce114) has the same words as the register's. Čl. 5 and 11 of 70/07 agree with the words the bills of 2014 and 2017 copy from the law, but for 'uvjek' and 'člana 8.' in the bill of 2014 (čl. 11 st. 2).",
        "The register prints the marks of the lists as a quotation mark (a symbol font); they are dashes here. The law cites them as 'alineja'.",
        "The law numbers no paragraph and cites them by position; only čl. 5 (25/22) and čl. 31a (40/18) print '(1)', '(2)', …. 40/18 names čl. 11 'stav (3)' and 'stav (5)', which are the third and fifth by position.",
        "Until 7. 4. 2022 čl. 2 spoke of the 'definitivno stanje organizma', čl. 5 had departments in ten towns (Goražde and Orašje since 26/14) and bound the Institute to keep rooms for functional diagnostics, and čl. 6 "
        "named the street. Replay the edit list up to 40/18 for earlier facts.",
        "The Croatian text of 70/07 (register, 16hrv.htm) differs in čl. 5 st. 3 of 2007: 'ima odjeljenja za drugostupanjski postupak' (plural) where the Bosnian text has 'ima odjeljenje'; replaced by 25/22.",
        "25/22 čl. 3 deletes the words 'ulica Branislava Đurđeva 12' from čl. 6; the comma before them is left out too.",
        "Kept as printed: 'zahtijev' (čl. 8 st. 2).",
    ],
}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [x.translate(QUOTES) for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    start = lines.index(act["start"])
    lines = lines[start:lines.index(act["until"])]
    out = []
    for line in lines:   # a list stays in the paragraph above it (undone in fix())
        if line.startswith('" '):
            out[-1] += MARK + "- " + line[2:]
        else:
            out.append(line)
    return out, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        a["paragraphs"] = [p.replace(MARK, "\n") for p in a["paragraphs"]]
    return []


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    args = parser.parse_args()
    folder = labour_bylaws.folder(ACT)
    if not args.offline:
        (folder / "raw").mkdir(parents=True, exist_ok=True)
    procurement.build_act({**ACT, "read": read, "fix": fix}, args.offline)
    path = folder / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
