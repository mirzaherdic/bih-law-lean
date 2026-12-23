#!/usr/bin/env python3
"""Ingests the two FBiH laws that ended parts of the Zakon o radu (MH-1000): on the representativeness of trade unions and
employers' associations (Službene novine FBiH 103/21) and on the peaceful settlement of labour disputes (49/21).

  python3 scripts/corpus/fbih_labour_relations.py [--offline] [--compare SLUG FILE]

Both texts are the Parliament of FBiH's PDFs of the laws as adopted, not gazette pages; no amending act was found, so
amend.py has nothing to apply. The build is procurement.py's (build_act). --compare prints every difference in words and
punctuation (quotation marks and dash lengths ignored) between the text in raw/ and another copy of the law: a PDF, or a
page of the Government of FBiH's register. Python 3 standard library, plus the vendored pypdf.
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ADOPTED = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/"
GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-u-2021-godini"
INSPECTORATE = "https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_reprezentativnosti_sindikata_i_udruzenja_poslodavaca_sl_novine_fbih_br_103_21"
CHECK = (
    "Amendments: the act lists of Službene novine FBiH 2021-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read "
    "2026-12-23, MH-1000) list the Ukaz proclaiming this law and no act amending or repealing it; issues whose page lists no "
    "act and whose PDF was not conclusive are not covered: 2022/004, 005. ")

ACTS = {
    "zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca": {
        "title": "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
        "gazette": "Službene novine Federacije BiH 103/21",
        "url": ADOPTED + "Zakon%20o%20repre_%20sindi%20i%20udruz_%20poslod-%20bos.pdf",
        "published": {"issue": "103/21", "date": "2021-12-22",
                      "source": "act list of Službene novine FBiH 103/21 on sluzbenilist.ba (gazette_toc.py, MH-1000)"},
        "join": ["(1) Danom stupanja na snagu ovog zakona prestaje primjena odredbi čl. 122. do 136."],
        "also": [INSPECTORATE + "-2.pdf", INSPECTORATE + ".pdf", REGISTER],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 103/21 (22. 12. 2021), in force on the "
            "eighth day after publication (čl. 36), that is 30. 12. 2021.",
            "Text: the Parliament of FBiH's PDF of the law as adopted (parlamentfbih.gov.ba, 'Usvojeni materijali_2021'), not a "
            "gazette page; the signatures after čl. 36 are left out. Compared word by word (--compare) with the two copies marked "
            "103/2021 posted by the Federal Administration for Inspection Affairs (fuzip.gov.ba), which have the same words: they "
            "differ from this text only in čl. 11 st. 1 tač. i ('ocijeni', here 'ocjeni') and čl. 25 st. 2 ('zahtijeva', here "
            "'zahtjeva'), and print article numbers without a full stop. The Government's 2021 register lists the law without a "
            "link to its text. The gazette page needs a subscription and was not read.",
            CHECK + "Later entries under this law are decisions establishing the representativeness of single trade unions "
            "(19/22, 86/22, 31/23, 57/23, 18/25, 13/26).",
            "What it ends in the FBiH Zakon o radu (26/16, 89/18): from its entry into force čl. 122-136 stop applying ('prestaje "
            "primjena odredbi', čl. 34 st. 1); proceedings begun under them are finished under that law (čl. 34 st. 2), and trade "
            "unions and employers' associations whose representativeness was established before keep it (čl. 35). It does not "
            "delete the articles; the Zakon o radu čl. 175 had said they cease with a special regulation. It names no cantonal "
            "law and says nothing on cantonal provisions about representativeness.",
            "What it says about the cantons: it sets itself the conditions for the area of a canton and for an activity in a canton "
            "(čl. 7 st. 2, 8, 14 st. 2, 15) and gives no power to regulate them by a cantonal act. The cantonal ministry of labour "
            "decides on representativeness there (čl. 21 st. 2) and, on a trade union's request, at employers outside the federal "
            "list (čl. 20 st. 7), hears appeals and reviews (čl. 24 st. 5, 25), keeps the registers for the canton (čl. 28, 29), sends "
            "copies of its decisions to the federal ministry (čl. 28 st. 2, 29 st. 2) and supervises (čl. 31); the cantonal labour "
            "inspectorate inspects (čl. 32); decisions for a canton are published in its gazette (čl. 27).",
            "Kept as published: 'psolodavaca' (čl. 30 st. 1); 'c) koji djeluje' as an item of čl. 9; 'na druga prava' in čl. 22 "
            "st. 1 tač. f; the mixed infinitives and 'da' clauses in the items of čl. 22 st. 1.",
        ],
    },
    "zakon-o-mirnom-rjesavanju-radnih-sporova": {
        "title": "Zakon o mirnom rješavanju radnih sporova",
        "gazette": "Službene novine Federacije BiH 49/21",
        "url": ADOPTED + "Zakon%20o%20mirnom%20rjesavanju%20radnih%20sporova%20bos.pdf",
        "published": {"issue": "49/21", "date": "2021-06-23",
                      "source": "act list of Službene novine FBiH 49/21 on sluzbenilist.ba (gazette_toc.py, MH-1000)"},
        "join": ["(1) Danom stupanja na snagu ovog zakona prestaje primjena odredbi čl. od 150. do"],
        "also": [GOVERNMENT + "bosanski/zakoni/2021/Zakoni/14BOS.htm", REGISTER],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 49/21 (23. 6. 2021), in force on the "
            "eighth day after publication (čl. 34), that is 1. 7. 2021.",
            "Text: the Parliament of FBiH's PDF of the law as adopted (parlamentfbih.gov.ba, 'Usvojeni materijali_2021'), not a "
            "gazette page; the signatures after čl. 34 are left out. Compared word by word (--compare) with the Government of "
            "FBiH's register copy (14BOS.htm; the register links it on the server 80.65.161.138): the same words, except for "
            "slips of that page, which looks read by OCR ('(2)' for čl. 8 st. 3, '(70)' for čl. 9 st. 7, '3)' for čl. 11 st. 3, "
            "a missing 'i' in čl. 11 st. 5, 'daje' for 'da je' in čl. 19 st. 1, 'BiH11' in čl. 29 st. 4). The gazette page "
            "needs a subscription and was not read.",
            CHECK + "Later entries under this law are the Lists of conciliators and arbitrators for the territory of the "
            "Federation (76/21, 75/25).",
            "What it ends in the FBiH Zakon o radu (26/16): from its entry into force čl. 150-155 stop applying ('prestaje primjena "
            "odredbi', čl. 32 st. 1); conciliation proceedings begun under them are finished under that law (čl. 32 st. 2). It does "
            "not delete the articles; the Zakon o radu čl. 175 had said they cease with a special regulation. Čl. 156 st. 3 of the "
            "Zakon o radu (no strike before the conciliation 'predviđenog ovim zakonom' ends) is not touched. It names no "
            "cantonal law and says nothing on cantonal provisions about conciliation.",
            "What it says about the cantons: the forming, composition and work of the conciliation council and of the arbitration "
            "council for the area of a canton are governed by a cantonal regulation ('propisom kantona', čl. 10, čl. 18 st. 10); until "
            "it is made, this law applies to them (čl. 33). A canton's council is competent for collective disputes from agreements "
            "for that canton alone and for disputes with an employer seated there (čl. 8 st. 3). The cantonal ministry and minister "
            "act where parties in activities of public interest do not start conciliation (čl. 15 st. 2 and 3); the cantonal labour "
            "inspectorate inspects (čl. 30 st. 2). Proposals go to the Federal Ministry (čl. 11 st. 1) with no word on a canton's.",
            "Kept as published: 'snadbijevanje', 'vodosnadbijevanje' (čl. 15 st. 1); 'člana 24.ovog' (čl. 29 st. 1 tač. a); "
            "'čl. od 150. do 155.' (čl. 32).",
        ],
    },
}


def tokens(lines: list[str]) -> list[str]:
    text = re.sub(r"[„“”\"]", '"', " ".join(lines)).replace("–", "-")
    return re.findall(r"\w+|[^\w\s]", text)


def compare(act: dict, path: Path) -> None:
    raw = path.read_bytes()
    other = tokens(labour_bylaws.text_lines(act, raw) if raw[:4] == b"%PDF" else fbih_register.text_lines(raw))
    text = tokens(labour_bylaws.text_lines(act, labour_bylaws.source(act, True)))
    for op, i, j, k, m in difflib.SequenceMatcher(None, text, other, autojunk=False).get_opcodes():
        if op != "equal":
            print(f"{op}: text {' '.join(text[max(0, i - 4):j + 2])!r} | copy {' '.join(other[max(0, k - 4):m + 2])!r}")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's lines, each line of 'join' (a sentence the extraction breaks) put together with the next."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    for first in act["join"]:
        i = lines.index(first)
        lines[i:i + 2] = [first + " " + lines[i + 1]]
    return lines, [f"Line broken in the PDF joined to the next: {first[-30:]!r}." for first in act["join"]]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", nargs=2, metavar=("SLUG", "FILE"), help="compare one act with another copy")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        act.update(jurisdiction="fbih", slug=slug, start="DIO PRVI", end="PREDSJEDAVAJUĆI", read=read, amendments=[])
    if args.compare:
        compare(ACTS[args.compare[0]], Path(args.compare[1]))
        return 0
    for act in ACTS.values():
        procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
