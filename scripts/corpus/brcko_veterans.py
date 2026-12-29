#!/usr/bin/env python3
"""Ingests three Brčko District laws on civilian war victims, demobilised soldiers, families of the fallen and war invalids (MH-3044).

  python3 scripts/corpus/brcko_veterans.py [--offline] [--only SLUG]

The Assembly's register of laws (skupstinabd.ba) holds the texts as PDFs, no consolidated version. The Bosnian PDFs are split by
procurement.build_act.

  zakon-o-civilnim-zrtvama-rata-…              24/22, no later act in the register.
  zakon-o-dopunskim-pravima-demobilisanih-…    13/26, no later act in the register.
  zakon-o-dopunskim-pravima-porodica-…         26/04 with the amending law 3/15 (the register writes its number '000 00-00')
      and the judgment of the Appellate Court 6/15, which ended čl. 3, 4 and 7 of 3/15. Edits: scripts/corpus/amendments/brcko-<slug>.json.

--offline re-splits the originals already in the acts' raw/ folders.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

TITLED = re.compile(r"(\((?!\d+\))[^)]{3,}\)) (\S.*)")        # "(Predmet) Ovim zakonom …": title and text on one line
SECTION = re.compile(r"\(\d{1,2}\) [A-ZČĆŽŠĐ]{4,}")           # 26/04: "(1) ZDRAVSTVENA ZAŠTITA" above an article
NOT_READ = ("The gazette page was not read, so the day of publication is not known; the District's gazette has no free act lists "
            "to check the register against (read 2026-12-29).")
CIVILIANS = "Zakon o civilnim z--rtvama rata Brc--ko distrikta BiH"
SOLDIERS = "Zakon o dopunskim pravima demobilisanih boraca i c--lanova porodica demobilisanih boraca"
FAMILIES = "Zakon o dopunskim prav. porodica poginulih boraca"
JUDGMENT = ("UTVRĐUJE SE da odredbe članova 3., 4. i 7. Zakona o izmjenama i dopunama Zakona o dopunskim pravima porodica "
            "poginulih boraca i ratnih vojnih invalida („Službeni glasnik Brčko distrikta Bosne i Hercegovine\", broj 3/15) nisu u "
            "skladu sa odredbom člana 8. stav 3. Statuta Brčko distrikta Bosne i Hercegovine i prestaju da važe od dana "
            "objavljivanja ove presude u Službenom glasniku Brčko distrikta Bosne i Hercegovine.")
ENDED = {"by": "6/15 (Apelacioni sud Brčko distrikta BiH, 23. 4. 2015)", "footnote": JUDGMENT, "kind": "act"}


def titled(count: int):
    """Reads the PDF; `count` article titles stand on the line of the text and get a line of their own."""
    def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
        lines, found = [], 0
        for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
            match = TITLED.fullmatch(line)
            found += bool(match)
            lines += match.groups() if match else [line]
        if found != count:
            raise SystemExit(f"{act['slug']}: {found} titles on the line of the text, expected {count}")
        return lines, []
    return read


def read_families(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """26/04: joins the titles of two lines and takes the numbered titles '(1) …' out; fix_families puts them in 'section'."""
    lines, sections, waiting = [], {}, ""
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        if SECTION.match(line):
            waiting = line
        elif waiting and line.isupper():
            waiting += " " + line
        elif line == "I RATNIH VOJNIH INVALIDA" and lines[-1].startswith("III. "):
            lines[-1] += " " + line
        else:
            if waiting:
                sections["čl. " + re.fullmatch(r"Član (\d+)", line)[1]] = waiting
                waiting = ""
            lines.append(line)
    if len(sections) != 12:
        raise SystemExit(f"{act['slug']}: {len(sections)} numbered titles, expected 12")
    act["sections"] = sections
    return lines, []


def fix_families(act: dict, articles: list[dict]) -> list[str]:
    section, part = "", None
    for a in articles:
        if a["part"] != part:
            section, part = "", a["part"]
        section = act["sections"].get(a["article"], section)
        if section:
            a["section"] = section
    old = {a["article"]: " / ".join(a["paragraphs"]) for a in articles}
    return ["Wording of 26/04 that 3/15 replaced and the judgment did not say to be valid again, verbatim. "
            f"Čl. 9: '{old['čl. 9']}' Čl. 13: '{old['čl. 13']}'"]


ACTS = [
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-civilnim-zrtvama-rata-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o civilnim žrtvama rata Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 24/22",
        "url": brcko_url(CIVILIANS, "01B24-22 Zakon o civilnim z--rtvama rata Brc--ko distrikta BiH.pdf"),
        "also": [brcko_page(CIVILIANS)],
        "read": titled(6),
        "start": "O CIVILNIM ŽRTVAMA RATA",
        "end": "Broj: 01-02-3314/22",
        "layout": {"title_below": True},
        "amendments": [],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 14 July 2022 (Broj: 01-02-3314/22), Službeni glasnik Brčko distrikta "
            "BiH 24/22, Bosnian edition of the Assembly's register (skupstinabd.ba); the register's folder holds this one text, no amending "
            "law. In force on the eighth day after publication (čl. 25). It repealed the Odluka o zaštiti civilnih žrtava rata "
            "33/12 (čl. 24), not ingested. " + NOT_READ,
            "Layout: the titles of čl. 1, 8, 9, 15, 17 and 24 stand on the line of the text; they are the articles' headings, as in the "
            "other articles. The letterhead, the enacting clause and the signature are left out.",
            "As published: the paragraph of čl. 2 has no number, but the law cites it both as 'član 2 stav 1' and as 'član 2'; čl. 2 tač. f "
            "leaves out item c); čl. 10 st. 1 'tački a), b), c) d) i e)'; čl. 5 st. 2 'I. grupu' to 'VI. grupu' with full stops; "
            "'osoba' and 'lice' are both used.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-dopunskim-pravima-demobilisanih-boraca-i-clanova-porodica-demobilisanih-boraca-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o dopunskim pravima demobilisanih boraca i članova porodica demobilisanih boraca Brčko distrikta Bosne i "
                 "Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 13/26",
        "url": brcko_url(SOLDIERS, "01B13-26 Zakon o dopunskim pravima demobilisanih boraca i c--lanova porodica demobilisanih "
                                   "boraca.pdf"),
        "also": [brcko_page(SOLDIERS)],
        "read": titled(1),
        "start": "O DOPUNSKIM PRAVIMA DEMOBILISANIH BORACA",
        "end": "Broj: 01.1-02-406-K/26",
        "layout": {"title_below": True},
        "amendments": [],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 22 April 2026 (Broj: 01.1-02-406-K/26), Službeni glasnik Brčko distrikta "
            "BiH 13/26, Bosnian edition of the Assembly's register (skupstinabd.ba); the register's folder holds this one text, no amending "
            "law. In force on the eighth day after publication (čl. 20). It repeals no earlier act. " + NOT_READ,
            "Layout: the title of čl. 1 stands on the line of the text; it is the article's heading. The letterhead, the enacting clause "
            "and the signature are left out.",
            "As published: čl. 3 st. 2 gives the rights of st. 1 a), c) and d) to the demobilised soldier alone, while čl. 7 st. 1 and čl. 8 "
            "st. 1 give c) and d) to the 'korisnik prava', who by čl. 2 tač. b may be a member of the family; čl. 2 tač. a names the entity "
            "laws by title, without gazette numbers.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-dopunskim-pravima-porodica-poginulih-boraca-i-ratnih-vojnih-invalida",
        "title": "Zakon o dopunskim pravima porodica poginulih boraca i ratnih vojnih invalida",
        "gazette": "Službeni glasnik Brčko distrikta BiH 26/04, 3/15, 6/15",
        "url": brcko_url(FAMILIES, "000 26-04 Zakon o dopunskim pravima porodica poginulih boraca i ratnih vojnih invalida.pdf"),
        "also": [brcko_page(FAMILIES)],
        "read": read_families,
        "start": "I. OSNOVNE ODREDBE",
        "end": "Б о с н а",
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. ")},
        "fix": fix_families,
        "amendments": [
            {"act": "3/15", "file": "3-15.pdf",
             "url": brcko_url(FAMILIES, "000 00-00 ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O DOPUNSKIM PRAVIMA PORODICA POGINULIH BORACA "
                                        "I RATNIH VOJNIH INVALIDA.pdf")},
            {"act": "6/15", "file": "6-15.pdf",
             "url": brcko_url(FAMILIES, "01P6-15 Presuda Apelacionog suda o stavljanju van snage odredbi Zakona.pdf")},
        ],
        "repealed": {"čl. 9": ENDED, "čl. 13": ENDED, "čl. 24a": ENDED},
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 22 July 2004 (Broj: 0-02-022-234/04), Službeni glasnik Brčko distrikta "
            "BiH 26/04. In force on the eighth day after publication (čl. 29).",
            "Not an official consolidated text: the Assembly's register (skupstinabd.ba) holds the original, an amending law and a "
            "judgment, no consolidated version. The text is the Bosnian edition of 26/04 with both applied. " + NOT_READ,
            "The amending law, adopted on 25 February 2015 (Broj: 01-02-427/15), has the number '000 00-00' in the register's file name. It is "
            "Službeni glasnik Brčko distrikta BiH 3/15: the judgment names its title and quotes its čl. 3, 4 and 7 with that number.",
            "Judgment of the Appellate Court of Brčko District of 23 April 2015, Službeni glasnik Brčko distrikta BiH 6/15 of 5 May 2015, item "
            "150: čl. 3, 4 and 7 of 3/15 are not in accordance with čl. 8 st. 3 of the Statute and cease to be valid on the day the "
            "judgment is published. They had replaced čl. 9 and 13 and inserted čl. 24a. The judgment does not say that the "
            "wording of 26/04 is valid again, so čl. 9, 13 and 24a are kept without text (meta.json 'repealed'). Whether the old "
            "čl. 9 and 13 revived is a legal question this text leaves open. Čl. 6 of 3/15 was not challenged: čl. 21 st. 1 still excepts "
            "'poslova iz člana 9 i člana 13'.",
            "Layout: the act numbers no paragraph; each printed paragraph is one entry. The titles '(1) …' to '(12) …' above čl. 5 to "
            "19 are the articles' 'section', not paragraphs; čl. 20 is under the last. Paragraphs 3/15 inserted keep the number it prints ('(2)').",
        ],
    },
]


def check_judgment(act: dict) -> None:
    raw = (procurement.folder(act) / "raw" / "6-15.pdf").read_bytes()
    text = labour_bylaws.squeeze("\n".join(labour_bylaws.text_lines(act, raw)))
    if labour_bylaws.squeeze(JUDGMENT) not in text:
        raise SystemExit("the judgment's operative sentence is not in 6/15 as quoted")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", metavar="SLUG", help="only the act with this folder name")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
            if act.get("repealed"):
                check_judgment(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
