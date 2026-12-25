#!/usr/bin/env python3
"""Ingests two FBiH laws the veterans' laws cite: the law on the early retirement of veterans on more favourable terms,
41/13 to 6/26, and the law on the special rights of holders of war honours, 70/05 to 6/26 (MH-1655).

  python3 scripts/corpus/fbih_veterans_pensions_honours.py [--offline] [--only retirement|honours]

41/13 is read in the text the Parliament publishes as adopted. 70/05 is read in the Government's old register of laws,
corrected to the gazette page (old YU font), and compared with that page letter by letter on every run. The amending acts
are applied from the edit lists in amendments/, each checked against a text of the act; 60/24 is a scan, transcribed in
transcribed/. Files the Internet Archive keeps (fmbi.gov.ba, fbihvlada.gov.ba) are read there. Python 3 standard library
only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from fbih_veterans import archived  # noqa: E402

PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_"
RETIREMENT = "zakon-o-prijevremenom-povoljnijem-penzionisanju-branilaca-odbrambeno-oslobodilackog-rata"
HONOURS = "zakon-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-clanova-njihovih-porodica"
QUOTES = str.maketrans("«»„“”", '"""""')


def register(stamp: str, path: str) -> str:
    return f"https://web.archive.org/web/{stamp}id_/http://www.fbihvlada.gov.ba/bosanski/zakoni/{path}"


# Lines the Parliament's PDF breaks inside a sentence, a hyphen it loses at a line end, spaces it leaves out after an
# item's number: (old, new, count).
RETIREMENT_TEXT = [
    ("br.\n42/11", "br. 42/11", 1), ("br.\n70/05", "br. 70/05", 1), ("člana 126.\nZakona", "člana 126. Zakona", 1),
    ("boračkoinvalidske", "boračko-invalidske", 1), ("odbrambenooslobodilačkog", "odbrambeno-oslobodilačkog", 1),
    ("Herceg- Bosne", "Herceg-Bosne", 1),
    ("\n2.pripadnici", "\n2. pripadnici", 1), ("\n3.pripadnici", "\n3. pripadnici", 1), ("\n4.ratni", "\n4. ratni", 1), ("\n5.vojnici", "\n5. vojnici", 1),
]
# Words the register changed against the gazette page of 70/05.
HONOURS_TEXT = [
    ("18.09.1991.", "18.9.1991.", 1), ("ne utiče na korištenje", "ne utječe na korištenje", 1), ("koja utiče na korištenje", "koja utječe na korištenje", 1),
    ("Promjena utiče na pravo", "Promjena utječe na pravo", 1), ("koje utiču na korištenje", "koje utječu na korištenje", 1),
    ("osiguravaju se iz budžeta Federacije", "osiguravaju se iz Budžeta Federacije", 1), ("federalni ministar unutarnjih", "federalni ministar unutrašnjih", 1),
    ("od 01.01.2006. godine", "od 1. janurara 2006. godine", 1),
]
# The two columns in which the gazette prints the honours of čl. 2 and 5.
COLUMNS = re.compile(r"(?m)^((?:Značka|Orden) .*?) (Red (?:hrvatsk|bana|Nikole|kneza).*)$")
MARK = "¶"

ACTS = {
    "retirement": {
        "slug": RETIREMENT, "jurisdiction": "fbih", "rank": "law",
        "title": "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata",
        "gazette": "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26",
        "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20povoljnijem%20penzionisanju.pdf",
        "also": [register("20171221203118", "2013/zakoni/11bos.html"),
                 archived("20220104111453", "2017/11/Zakon-o-izmjenama-i-dopunama-zakona-o-prijevremenom-povoljnijem-penzionisanju-branilaca-odbrambeno-oslobodilackog-rata2-2.pdf")],
        "start": "I. OPĆE ODREDBE", "until": "PREDSJEDAVAJUĆI",
        "published": {"issue": "41/13", "date": "2013-05-29", "source": "act list of Službene novine FBiH (sluzbenilist.ba)"},
        "amendments": [
            {"act": "90/17", "file": "90-17.pdf", "url": PARLIAMENT + "2017/ZAKON%20O%20IZM_%20I%20DOP_ZAKONA%20O%20POV-PENZIJAMA_bos.pdf"},
            {"act": "29/22", "file": "29-22.pdf",
             "url": archived("20240714104715", "2024/02/Zakon-o-izmjenama-i-dopuni-Zakona-o-prijevremenom-povoljnijem-penzionisanju-branilaca-odbrambeno-oslobodilackog-rata-Sl.-nov.-29-22.pdf")},
            {"act": "6/26", "file": "6-26.pdf", "url": PARLIAMENT + "2026/Zakon%20POVOLJNIJE%20PENZIONISANJE%20OSLOB_RATA-%20BOS.pdf"},
        ],
        "repealed": {"čl. 8": {"by": "6/26 čl. 4", "kind": "act", "footnote": "Član 8. briše se."}},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 41/13 (29. 5. 2013), in force on 30. 5. 2013 (čl. 28), with the amending laws 90/17 "
            "(22. 11. 2017), 29/22 (14. 4. 2022) and 6/26 (24. 1. 2026, applied from 1. 1. 2026). It ended the law confirming the right to an early old-age pension on more favourable terms, 42/11 "
            "and 37/12 (čl. 27). MH-1655.",
            "Act lists of Službene novine FBiH 2005 to 100/26 read on 2026-12-25 (gazette_toc.py; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other act amends or repeals "
            "the law, and no judgment of the Constitutional Court of the Federation on it is listed by title.",
            "Base text: the text the Parliament publishes as adopted. The gazette page was not read: the federal veterans' ministry's file of 41/13 is listed by the Internet Archive but answers 404. "
            "Compared word for word with the Government's old register of laws, which differs in: 'odbrani' for 'obrani' (čl. 4 item 3), 'obrane' for 'odbrane' (item 5), 'NK NŠS', 'NK radnik' and 'Zanatlije' for 'NK NŠS radnici', "
            "'NK radnik – lica' and 'Zanatlije – KV' (tables of čl. 6 st. 4), 'Službene' for 'Sužbene' (st. 5), 'uvetima' for 'uslovima' (čl. 15 st. 2), 'isplaćuje' for 'ispaćuje' (čl. 16 st. 1), "
            "'Bosne i Hercegovine' for 'Bosni i Hercegovini' (st. 7), and leaves out 'kontrole zakonitosti u skladu sa' in čl. 12 st. 1, without which the sentence makes no sense. The Parliament's words are kept: compare the gazette page "
            "before a finding quotes one of these places.",
            "90/17 and 6/26 were read in the texts the Parliament publishes as adopted (90/17 also in the ministry's copy, the same words), 29/22 on its gazette page (p. 2, text layer).",
            "The tables of čl. 6 st. 2 to 4 are lines with ' | ' between cells. 6/26 čl. 3 changes the coefficient 'u devetom redu tabele' of st. 3: the ninth row is Kapetan, 1,5, now 1,8.",
            "Changes whose directive does not fit the text to the letter: 90/17 čl. 1 and 6 print a full stop after words put inside a sentence (čl. 3 st. 1, čl. 19 st. 1); it is left out where the text has its own. "
            "29/22 čl. 2 adds 'stav (2)' to čl. 23, whose first paragraph carries no number; it is kept unnumbered. 6/26 čl. 1 names 'stav (1)' of čl. 4, which has one unnumbered paragraph; its new item 4 ends with a full stop inside the list.",
            "Until 31. 12. 2025 čl. 4 items 3 and 4 gave the lowest pension 'isplaćene za taj mjesec', item 3 asked for 12 months of registration as unemployed before the claim, item 4 for a finding of military incapacity from a wound in a combat task, and čl. 8 stopped "
            "the pension during work. Replay the edit list up to 29/22 for earlier facts.",
            "References the amendments left behind or that miss as printed: čl. 10 st. 2 and 3 name 'člana 1. stav (1)' and 'člana 1. stav (2)' (čl. 1 has one paragraph; the beneficiaries are in čl. 3); čl. 11 st. 5 and 6 name "
            "'člana 2. ovog zakona' for the restored amount, which is čl. 2 of 90/17 (here čl. 10); čl. 6 st. 5 names čl. 5 st. 3 of the law on holders of war honours, st. 6 since 29/22, and gives that law a short title.",
            "Kept as printed: 'Sužbene' (čl. 6), 'učestovanju' (čl. 4 item 3, 6/26), 'ispaćuje' (čl. 16), 'Bosni i Hercegovini' (čl. 16 st. 7), 'poduvjetima' (čl. 24), the repeated title of the decree on police ranks (čl. 15 st. 2).",
            "Constitutional Court of FBiH (the Court's pages in the Internet Archive's copies; MH-1152, "
            "MH-1480): U-29/13 of 29. 1. 2014 (23/14, pid=313) found čl. 1 to 7, 11, 12, 16, 23 and 27 of 41/13 "
            "in conformity and čl. 15 st. 1 not; 90/17 has since changed čl. 15. U-2/22 of 14. 2. 2023 (pid=799) "
            "found čl. 8 in conformity; 6/26 has since deleted it. No provision changed.",
        ],
    },
    "honours": {
        "slug": HONOURS, "jurisdiction": "fbih", "rank": "law",
        "title": "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica",
        "gazette": "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26",
        "url": register("20171216045620", "2005/zakoni/40bos.htm"),
        "page": archived("20240714202630", "2024/02/Zakon-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-clanova-njihovih-porodica-Sl.-nov.-70-05.pdf"),
        "start": "I. OSNOVNE ODREDBE", "until": "PREDSJEDAVAJUĆI", "reader": "fbih_register", "layout": {"line_paragraphs": True},
        "published": {"issue": "70/05", "date": "2005-12-15", "source": "the gazette page itself (Broj 70 - Strana 6172, 15.12.2005.) and the act list"},
        "amendments": [
            {"act": "61/06", "file": "61-06.htm", "url": register("20150326172523", "2006/zakoni/40bos.htm")},
            {"act": "9/10", "file": "9-10.htm", "url": register("20230620193435", "2010/zakoni/12bos.htm")},
            {"act": "90/17", "file": "90-17.pdf",
             "url": archived("20240715184343", "2024/02/Zakon-o-izmjeni-Zakona-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-clanova-njihovih-porodica-Sl.-nov.-90-17.pdf")},
            {"act": "29/22", "file": "29-22.pdf",
             "url": archived("20240715004757", "2024/02/Zakon-o-izmjenama-i-dopunama-Zakona-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-clanova-njihovih-porodica-Sl.-nov.-29-22.pdf")},
            {"act": "60/24", "file": "60-24.pdf", "scan": True,
             "url": archived("20250403103207", "2024/09/Zakon-o-izmjeni-Zakona-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-cl.-njihovih-porodica-60-24.pdf")},
            {"act": "6/26", "file": "6-26.pdf", "url": PARLIAMENT + "2026/Zakon%20PRIZNANJA%20DOBITNIKA%20RATA%20-%20BOS.pdf"},
        ],
        "repealed": {"čl. 5a": {"by": "90/17 čl. 1", "kind": "act", "footnote": "član 5a. briše se."}},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 70/05 (15. 12. 2005, Bosnian text), in force on the eighth day after publication, applied from 1. 1. 2006 (čl. 23), with the amending "
            "laws 61/06 (16. 10. 2006), 9/10 (26. 2. 2010), 90/17 (22. 11. 2017), 29/22 (14. 4. 2022, act 610), 60/24 (2. 8. 2024, act 1292, applied from 1. 7. 2024) and 6/26 (24. 1. 2026, applied from 1. 1. 2026). MH-1655.",
            "Act lists of Službene novine FBiH 2005 to 100/26 read on 2026-12-25 (gazette_toc.py; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other act amends or repeals the law, and no judgment of the "
            "Constitutional Court of the Federation on it is listed by title.",
            "Base text: the Government's old register of laws (Internet Archive), corrected to the gazette page (the federal veterans' ministry's file, text layer in a YU font), which has the whole Bosnian text. The recipe compares the two "
            "letter by letter on every run. The honours of čl. 2 and čl. 5 stand in two columns in part of the list; the columns are divided here by ' | '.",
            "61/06 and 9/10 were read in the old register, not on their gazette pages: the ministry's file named 9/10 for this law holds the pages with the change of the law 33/04. 90/17 and 29/22 were read on their gazette pages; "
            "60/24 is transcribed from the gazette scan (pp. 3-4); 6/26 was read in the text the Parliament publishes as adopted.",
            "Paragraphs are not numbered in the law and are cited by position. 29/22 and 60/24 print '(2)' to '(5)' before the new paragraphs of čl. 5, whose others carry no number; those labels are left out. Čl. 13, replaced by 29/22, keeps its "
            "numbers; 6/26 prints the new st. 1 without '(1)', which is kept.",
            "9/10 čl. 2, 'U članu 6. briše se stav 1.', deleted the paragraph that gave the families of killed, dead and missing holders, and of holders who die later, the monthly supplement. Only the rules on single members are left (st. 1 to 5). "
            "61/06 st. 5, now st. 4, still names 'lica iz stava 2. ovog člana' for the spouse, who is in st. 1.",
            "9/10 čl. 1 inserted čl. 5a, the income census; 90/17 deleted it. It is kept empty.",
            "Until 31. 12. 2025 čl. 13 st. 1 gave a 'puna starosna penzija' and no lowest amount (29/22). The base of čl. 5 st. 2 (730,00 KM) is adjusted by decisions of the Government (čl. 5 st. 3 and 4), and čl. 14a applies a "
            "coefficient: the amounts in force are in those decisions, not here.",
            "Kept as printed: 'janurara' (čl. 23), 'ostvarivanjm' (čl. 18), 'Fedracije' was in čl. 13 before 29/22, 'Medalja pobjeda' (čl. 5; čl. 2 has 'pobjede'), 'hrvatskoga trolista', 'oslobodilačkoga rata' (čl. 5).",
            "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-11/12 of 7. 11. 2012 (14/13) reviewed "
            "čl. 1 of an amending law, by its date 9/10 čl. 1, which inserted čl. 5a (the income census); 90/17 "
            "has since deleted čl. 5a, so no provision changed. The judgment itself was not read; it is known "
            "from the Court's own list of judgments not carried out (letter S-16-1/20 of 25. 2. 2020, "
            "parlamentfbih.gov.ba, 'odg_aner_5_sjednica.pdf').",
        ],
    },
}


def rows(line: str) -> list[str]:
    found = re.findall(r"(\S.*?) (\d,\d+)(?= |$)", line)
    if " ".join(" ".join(r) for r in found) != line:
        raise SystemExit(f"table row not as read: {line!r}")
    return [" | ".join(r) for r in found]


def correct(text: str, changes: list[tuple[str, str, int]]) -> str:
    for old, new, count in changes:
        if text.count(old) != count:
            raise SystemExit(f"{old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    return text


def read_retirement(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [x.translate(QUOTES) for x in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))]
    lines = lines[lines.index(act["start"]):lines.index(act["until"])]
    lines = correct("\n".join(lines), RETIREMENT_TEXT).split("\n")
    out, tables, i = [], [], 0
    while i < len(lines):
        if not lines[i].endswith(" Pripadajući koeficijent"):
            out.append(lines[i])
            i += 1
            continue
        table = [lines[i].replace(" Pripadajući", " | Pripadajući")]
        i += 1
        while re.search(r" \d,\d+$", lines[i]):
            table += rows(lines[i])
            i += 1
        out[-1] += f" @{len(tables)}@"   # set in fix(): the splitter would read the rows as titles
        tables.append(table)
    if [len(t) for t in tables] != [18, 14, 25, 5]:
        raise SystemExit(f"tables of čl. 6: {[len(t) for t in tables]}")
    act["tables"] = tables
    return out, []


def letters(text: str) -> str:
    return re.sub(r"[\s|\-–]", "", text.translate(QUOTES))


def read_honours(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [x.translate(QUOTES) for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    start = lines.index(act["start"])
    lines = lines[start:next(i for i, x in enumerate(lines) if i > start and x.startswith(act["until"]))]
    text = correct("\n".join(lines), HONOURS_TEXT)
    text = COLUMNS.sub(r"\1 | \2", text)
    for first, last, label in (("njegu i pomoć drugog lica", "povoljnije uvjete penzionisanja.", "{}. "), ("nadležna služba Predsjedništva", "Federalno ministarstvo unutrašnjih poslova za", "- ")):
        a = text.index("\n" + first) + 1
        b = text.index("\n", text.index("\n" + last) + 1)
        text = text[:a] + "\n".join(label.format(n) + x for n, x in enumerate(text[a:b].split("\n"), 1)) + text[b:]
    path = labour_bylaws.folder(act) / "raw" / "gazette.pdf"
    if not offline:
        path.write_bytes(labour_bylaws.fetch(act["page"]))
    page = yu_font.decode("\n".join(labour_bylaws.text_lines(act, path.read_bytes())))
    page = page[page.index("I. OSNOVNE ODREDBE"):]
    page = page[:page.index("Predsjedavajući Doma naroda")]
    page = re.sub(r"Broj 70 – Strana 6172 .*?15\.12\.2005\. ", "", page)
    mine, theirs = letters(text), letters(page)
    if mine != theirs:
        k = next(i for i, (x, y) in enumerate(zip(mine, theirs)) if x != y)
        raise SystemExit(f"70/05 differs from the gazette page: {mine[k - 40:k + 40]!r} / {theirs[k - 40:k + 40]!r}")
    # A list stays in the paragraph above it; line_paragraphs would make a paragraph of each item (undone in fix()).
    text = re.sub(r"\n(?=(?:Značka|Orden|Medalja|Policijska medalja|Zlatna policijska|Srebrena policijska|Srebreni štit|Red hrvatskog pletera|\d+\. (?!januar)|- )\S*)", MARK, text)
    return text.split("\n"), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        a["paragraphs"] = [re.sub(r" @(\d)@", lambda m: "\n" + "\n".join(act["tables"][int(m[1])]), p) for p in a["paragraphs"]]
        a["paragraphs"] = [p.replace(MARK, "\n") for p in a["paragraphs"]]
    return []


READ = {"retirement": read_retirement, "honours": read_honours}


def build(name: str, offline: bool) -> None:
    act = dict(ACTS[name])
    folder = labour_bylaws.folder(act)
    if not offline:
        (folder / "raw").mkdir(parents=True, exist_ok=True)
    amendments = [dict(a) for a in act["amendments"]]
    for a in amendments:
        if a.get("scan"):
            a["transcription"] = (HERE / "transcribed" / f"fbih-{act['slug']}-{a['act'].replace('/', '-')}.txt").read_text(encoding="utf8")
    act["also"] = act.get("also", []) + ([act["page"]] if act.get("page") else [])
    procurement.build_act({**act, "amendments": amendments, "read": lambda a, o: READ[name](act, o), 
                           "fix": lambda a, articles: fix(act, articles)}, offline)
    if name == "honours":
        path = folder / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["paragraphs_by_position"] = True
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for name in ACTS:
        if args.only in (None, name):
            build(name, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
