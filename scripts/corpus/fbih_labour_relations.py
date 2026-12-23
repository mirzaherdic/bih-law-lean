#!/usr/bin/env python3
"""Ingests FBiH labour laws adopted as one act each: the two that ended parts of the Zakon o radu (MH-1000), on the
representativeness of trade unions and employers' associations (Službene novine FBiH 103/21) and on the peaceful settlement
of labour disputes (49/21), and the Zakon o zaštiti na radu (79/20, MH-1078).

  python3 scripts/corpus/fbih_labour_relations.py [--offline] [--only SLUG] [--compare SLUG FILE]

The texts are the Parliament of FBiH's PDFs of the laws as adopted, not gazette pages; no amending act was found, so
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
def split_articles_paragraphs(act: dict, articles: list[dict]) -> list[str]:
    """Separates the unnumbered paragraphs the splitter joined ('paragraph_starts': article and first words of the second)."""
    notes = []
    for name, start in act["paragraph_starts"]:
        article = next(a for a in articles if a["article"] == name)
        first, second = article["paragraphs"][0].split("\n", 1)
        if len(article["paragraphs"]) != 1 or not second.startswith(start):
            raise SystemExit(f"{act['slug']}: {name}: no second paragraph {start!r}")
        article["paragraphs"] = [first, second]
        notes.append(f"{name}: its two unnumbered paragraphs are kept as two entries.")
    return notes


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
    "zakon-o-zastiti-na-radu": {
        "title": "Zakon o zaštiti na radu",
        "gazette": "Službene novine Federacije BiH 79/20",
        "url": "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2020/"
               "Zakon%20o%20zastiti%20na%20radu%20%20-%20bosanski%20jezik.pdf",
        "published": {"issue": "79/20", "date": "2020-10-30",
                      "source": "act list of Službene novine FBiH 79/20 on sluzbenilist.ba (gazette_toc.py, MH-1078)"},
        "join": [
            "h) da sarađuje sa poslodavcem i/ili radnikom za zaštitu na radu u provođenju",
            "DIO ŠESTI - EVIDENCIJE, IZVJEŠTAVANJE I OBAVJEŠTAVANJE O",
            "(3) Privredno društvo ili ustanova kojem je izdata dozvola iz stava (1) ovog člana, dužno je federalnom ministru na "
            "kraju svake kalendarske godine, najkasnije do",
            "16. ako postupi protivno odredbi člana 70. i dozvoli rad osobama iz st. (1), (2) i",
            "19. ako ne postupi po rješenju inspektora rada u skladu sa članom 78. st. (1) i",
        ],
        "dashes": "\uf02d",   # the PDF's list bullets, a private-use character; the Government's page prints '-'
        "paragraph_starts": [("čl. 59", "Ukoliko takvo mjesto ne postoji")],
        "fix": split_articles_paragraphs,
        "hyphens": [("tehničkotehnološke", "tehničko-tehnološke"), ("tehničkotehnoloških", "tehničko-tehnoloških"),
                    ("stambenokomunalnim", "stambeno-komunalnim"), ("staklastaklarama", "stakla-staklarama"),
                    ("zdravstveno- tehničkim", "zdravstveno-tehničkim")],
        "also": [GOVERNMENT + "bosanski/zakoni/2020/Zakoni/17.htm",
                 GOVERNMENT + "bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-u-2020-godini"],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 79/20 (30. 10. 2020), in force on the "
            "eighth day after publication (čl. 93), that is 7. 11. 2020.",
            "Text: the Parliament of FBiH's PDF of the law as adopted (parlamentfbih.gov.ba, 'Usvojeni materijali_2020', Bosnian), "
            "not a gazette page; the signatures after čl. 93 are left out. Compared word by word (--compare) with the Government of "
            "FBiH's 2020 register copy (17.htm): the same words, except for that page's slips ('random' for 'radnom' in čl. 3, "
            "'standard' for 'standarda' in čl. 19, 'stave' for 'stava' in čl. 33 and 91, 'minister', 'inspector'), hyphens in compound "
            "words, 'broj:' in čl. 92 (there 'broj'), and čl. 93, where it prints 'Federacije BiH' for 'Federacije Bosne i "
            "Hercegovine'. The gazette page needs a subscription and was not read.",
            "Amendments: the act lists of Službene novine FBiH 2020-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read "
            "2026-12-23, MH-1078) list the Ukaz proclaiming this law and no act amending or repealing it; issues whose page lists no "
            "act and whose PDF was not conclusive are not covered: 2022/004, 005. Other entries under this law are rulebooks "
            "(23/21 two, 34/21, 83/21 two, 78/23 two, 42/25) and decisions on the examination commissions.",
            "What it ends: the Zakon o zaštiti na radu of SR BiH (Službeni list SR BiH 22/90, čl. 92). Six SR BiH rulebooks apply until "
            "the bylaws of čl. 89 are made (čl. 90) and 29 older Yugoslav and SR BiH rulebooks until new ones are, where they do "
            "not conflict with this law (čl. 91). None of them is in the corpus.",
            "Kept as published: čl. 59 has two paragraphs without numbers; 'tač. a), b), d), f), i h)' "
            "in čl. 5 st. 2; no full stop at the end of čl. 74 st. 1; commas closing the last items of čl. 84 st. 1 and čl. 86 "
            "st. 1; 'obvezan' (čl. 25), 'izveštaje' (čl. 55), 'u daljem tekstu' (čl. 74 st. 2), 'bezbjedonosno-tehničkim' (čl. 85), "
            "'Federalni ministar' in the middle of a sentence (čl. 34 st. 5).",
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
    notes = []
    if act.get("dashes"):
        lines = [re.sub(rf"^{act['dashes']}\s*", "- ", line) for line in lines]
        notes.append("List bullets the PDF draws with a private-use character are written '- ', as on the Government's page.")
    for old, new in act.get("hyphens", []):
        if not any(old in line for line in lines):
            raise SystemExit(f"{act['slug']}: {old!r} not found")
        lines = [line.replace(old, new) for line in lines]
        notes.append(f"Hyphen at a line end of the PDF restored: {new!r}, as on the Government's page.")
    for first in act["join"]:
        i = lines.index(first)
        lines[i:i + 2] = [first + " " + lines[i + 1]]
    return lines, notes + [f"Line broken in the PDF joined to the next: {first[-30:]!r}." for first in act["join"]]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    parser.add_argument("--compare", nargs=2, metavar=("SLUG", "FILE"), help="compare one act with another copy")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        act.update(jurisdiction="fbih", slug=slug, start="DIO PRVI", end="PREDSJEDAVAJUĆI", read=read, amendments=[])
    if args.compare:
        compare(ACTS[args.compare[0]], Path(args.compare[1]))
        return 0
    for slug, act in ACTS.items():
        if args.only in (None, slug):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
