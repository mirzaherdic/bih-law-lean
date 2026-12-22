#!/usr/bin/env python3
"""Ingests the FBiH civil service law and the law on employees (namještenici) in civil service bodies (MH-792).

  python3 scripts/corpus/fbih_civil_service.py [--offline] [--only KEY]

  civil-service  Zakon o državnoj službi u Federaciji Bosne i Hercegovine (Službene novine FBiH 29/03), with 39/04,
                 54/04 (the text the High Representative had enacted as 23/04), 67/05, 8/06 and 4/12 applied. The
                 amending law 99/15 is not applied: the Constitutional Court of FBiH found it as a whole not in
                 conformity with the Constitution (U-13/16, 9/17).
  employees      Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine (49/05), with 103/21
                 applied (the Parliament's PDF of the law as adopted; the register has no page of it).

Texts: the Government of FBiH's old register of laws (fbih_register.py), Bosnian pages. The build is procurement.py's
(build_act); the edits are in scripts/corpus/amendments/fbih-<slug>.json. Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"

ACT_LISTS = (
    "Amendment check: the act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py, 22 December 2026) "
    "show no other amending act; six issues list no act and stay unchecked (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). The "
    "Government's registers of laws 2003–2026 name none either.")
JUDGMENT = (
    "The Constitutional Court of FBiH (U-31/18, 26 March 2019, 22/19 of 5 April 2019) found the provisions on "
    "corresponding application (čl. 74 of the Zakon o državnoj službi, čl. 73 of the Zakon o namještenicima) not in "
    "conformity with the Constitution as regards the Constitutional Court of the Federation; the text is unchanged")

SERVICE_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 29/03, in force on the day after "
    "publication (čl. 77; čl. 67 st. 1, as 8/06 replaced it, names 1 July 2003). It governs the status of civil servants "
    "in the administrative bodies of the Federation. As first enacted it also covered the cantons, cities and "
    "municipalities (čl. 1 st. 1).",
    "Cantons: the Constitutional Court of FBiH found the words 'kantona, grada i općine' in čl. 1 st. 1 not in conformity "
    "with the Constitution (U-27/09, 20 April 2010, 34/10; its decision of 22 February 2011 says the judgment had not been "
    "executed), and 4/12 removed the cantons, cities and municipalities from čl. 1, 2, 7, 9, 11, 72 and 74 and added čl. "
    "74a: 'Odredbe ovog zakona mogu se primjenjivati u kantonima u skladu sa zakonima kantona.' So the law binds a "
    "cantonal body only where a law of the canton applies it. Mentions of the cantonal, city and municipal level that 4/12 "
    "did not touch stay in the text (čl. 5 st. 2 to 4, čl. 11 st. 2 and its title, čl. 61, čl. 64 st. 6).",
    "Text: the Government of FBiH's old register of laws, Bosnian pages (fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/"
    "34bos.htm and the pages of the amending laws below), its copies of the laws as published, not gazette pages. "
    "Consolidated by this project (scripts/corpus/fbih_civil_service.py); no official consolidated text was found.",
    "How the amendments were read: 23/04 is the High Representative's decision of 20 April 2004 enacting čl. 35a, which the "
    "Parliament adopted as 54/04; čl. 35a has 54/04's Bosnian wording (the decision's text on ohr.int numbers its "
    "paragraphs 1 to 3 and is in Croatian; same content). 8/06 čl. 8 replaces čl. 67 whole. 4/12 deletes čl. 31 st. 2 "
    "without renumbering the paragraphs after it, so čl. 31 has st. 1, 3, 4, 5 and 6; it deletes čl. 38 to 46 (pay), "
    "whose titles are kept over '(brisano)'; in čl. 1 st. 1 and čl. 2 st. 2 the comma before the deleted words is taken out "
    "too. 4/12 čl. 6 deletes 'i glavni kantonalni' in st. 1 of čl. 11, not in its title.",
    "Not applied: the Zakon o izmjenama i dopunama 99/15. The Constitutional Court of FBiH (U-13/16, 7 December 2016, "
    "9/17 of 8 February 2017) found that law as a whole 'nije suglasan sa Ustavom Federacije Bosne i Hercegovine'. The "
    "text here is the one before 99/15. The judgment's operative part does not itself say that the earlier wording "
    "applies again; that reading is this project's.",
    "The Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10, čl. 69) ended the "
    "application of this law's provisions on pay and allowances before 4/12 deleted them. The Constitutional Court of FBiH "
    "also found the exception for divided municipalities in čl. 2 st. 2 not in conformity with the Constitution (U-16/06, "
    "77/06); 4/12 čl. 2 deleted it.",
    JUDGMENT + ". It cites this law as '29/03, 23/04, 39/04, 54/04, 67/05, 8/06 i 4/12', without 99/15, which agrees with "
    "the reading above.",
    ACT_LISTS,
    "Kept as published: 'V. poglavlju ovog zakona' in čl. 18 st. 1 tač. c) and d), a chapter 4/12 deleted; čl. 36 st. 3 "
    "tač. d) cites čl. 45, deleted by 4/12; čl. 22a st. 3 cites the rulebook of 'stava 2. član 46.', deleted too; čl. 52 st. "
    "2 cites 'st. 1., 2., i 3. ovog člana', of which 4/12 left one; čl. 65 st. 2 and čl. 24 as before 8/06; 'pianu' (čl. 17 "
    "st. 2), 'držane službe' (čl. 21, 37), 'Odbora za prizive' (čl. 65 st. 9), 'Ravnatelj' (čl. 64 st. 4), 'sankcija sankcija' (čl. 74), 'POGLAVJE', "
    "'POGLACLJE'.",
]
EMPLOYEE_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 49/05, in force on the eighth day after "
    "publication (čl. 81). It governs the status of employees (namještenici) in the administrative bodies of the "
    "Federation, the cantons, cities and municipalities (čl. 1) and told the cantons to repeal their own laws on them "
    "(čl. 79). The judgment U-27/09 (34/10) of the Constitutional Court of FBiH concerns only čl. 1 st. 1 of the Zakon o "
    "državnoj službi; neither it nor 4/12 changed this law's scope.",
    "Pay: the Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10, čl. 69) ended the "
    "application of 'odredbi Zakona o namještenicima … koje se odnose na plaće i naknade namještenika', without naming the "
    "articles (chapter VI, čl. 40 to 47, is on pay and allowances). The text is kept as it stands; the norms of čl. 40 to "
    "47, čl. 74 tač. 10 and čl. 77 carry the condition. 45/10 is not in corpus/.",
    "Text: the Government of FBiH's old register of laws, Bosnian page (fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/"
    "32bos.htm), compared word by word with the copy the Ministry of the Interior of Bosansko-podrinjski kanton posts "
    "(mup.bpkg.gov.ba/media/uploads_mup/2017/08/namjestenici.pdf): no difference but punctuation, one capital and slips of "
    "the PDF. 103/21 is applied from the Parliament's PDF of the law as adopted, not from a gazette page; consolidated by "
    "this project (scripts/corpus/fbih_civil_service.py).",
    JUDGMENT + ".",
    ACT_LISTS,
    "Paragraphs are not numbered; the act cites them by position ('stava 1. ovog člana'), so 'st. P' is the P-th "
    "paragraph.",
    "Kept as published: 'tesktu' (čl. 15 st. 1); čl. 39 st. 4 cites čl. 47 for the severance pay čl. 46 sets; čl. 32 st. 2 "
    "speaks of employees with 'srednje školske spreme' whose service runs from acquiring 'više školske spreme'; čl. 6 cites "
    "the Zakon o državnoj službi to 54/04; čl. 70 st. 1 tač. 4) and tač. 9) as 103/21 worded them (tač. 4 holds two "
    "sentences and ends with a comma); čl. 81 ends without a full stop.",
]

NO_TITLE = "(bez naslova)"


def read_service(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines. čl. 73 and 74 have no title: a placeholder keeps the splitter from reading their text as one."""
    lines = procurement.reader(act)(labour_bylaws.source(act, offline))
    for number in ("73", "74"):
        i = lines.index(f"Član {number}.")
        lines.insert(i + 1, NO_TITLE)
    return lines, []


def fix_service(act: dict, articles: list[dict]) -> list[str]:
    """Takes the placeholder titles out again."""
    if sum(a.get("heading") == NO_TITLE for a in articles) != 2:
        raise SystemExit(f"{act['slug']}: the placeholder titles of čl. 73 and 74 are not where expected")
    for a in articles:
        if a.get("heading") == NO_TITLE:
            del a["heading"]
    return []


ACTS = {
    "civil-service": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o državnoj službi u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12",
        "url": REGISTER + "2003/zakoni/34bos.htm",
        "published": {"issue": "29/03", "date": "2003-06-30",
                      "source": "act list of Službene novine FBiH 29/03 on sluzbenilist.ba (gazette_toc.py, MH-792)"},
        "reader": "fbih_register",
        "read": read_service,
        "fix": fix_service,
        "start": "POGLAVLJE I. - OSNOVNE ODREDBE",
        "end_line": "Predsjedavajući",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "amendments": [
            {"act": "54/04", "file": "54-04.html", "url": REGISTER + "2004/zakoni/38bos.htm"},
            {"act": "39/04", "file": "39-04.html", "url": REGISTER + "2004/zakoni/28bos.htm"},
            {"act": "67/05", "file": "67-05.html", "url": REGISTER + "2005/zakoni/35bos.htm"},
            {"act": "8/06", "file": "8-06.html", "url": REGISTER + "2006/zakoni/8bos.htm"},
            {"act": "4/12", "file": "4-12.html", "url": REGISTER + "2012/zakoni/3.html"},
        ],
        "also": [
            "https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine-2/",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=135",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=95",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=419",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=588",
            REGISTER + "2015/zakoni/27.html",
            REGISTER + "2010/zakoni/35bos.html",
        ],
        "notes": SERVICE_NOTES,
    },
    "employees": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 49/05, 103/21",
        "url": REGISTER + "2005/zakoni/32bos.htm",
        "published": {"issue": "49/05", "date": "2005-08-08",
                      "source": "act list of Službene novine FBiH 49/05 on sluzbenilist.ba (gazette_toc.py, MH-792)"},
        "reader": "fbih_register",
        "start": "I. OSNOVNE ODREDBE",
        "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
        "layout": {"line_paragraphs": True},
        "amendments": [
            {"act": "103/21", "file": "103-21.pdf",
             "url": PARLIAMENT + "Usvojeni%20materijali_2021/Zakon%20o%20izmjenama%20i%20dopuni%20Zakona%20o%20namjestenicima-bos.pdf"},
        ],
        "also": ["https://www.mup.bpkg.gov.ba/media/uploads_mup/2017/08/namjestenici.pdf",
                 "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=588",
                 REGISTER + "2010/zakoni/35bos.html"],
        "notes": EMPLOYEE_NOTES,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
