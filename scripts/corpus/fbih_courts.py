#!/usr/bin/env python3
"""Ingests the FBiH Zakon o sudovima u Federaciji BiH (38/05) with 22/06, 63/10, 72/10, 7/13, 52/14 and 85/21 applied (MH-1368).

  python3 scripts/corpus/fbih_courts.py [--offline]

The texts are the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copies of the acts as published, not
gazette pages; 85/21 is the Parliament's PDF of the law as adopted. The build is procurement.py's (build_act). Python 3
standard library only.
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

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon_sudovi_FBiH_Sarac_bos.pdf"

# Lines the page breaks inside a sentence, an item or a title, where the next line opens with a capital letter.
JOINS = [
    ("kantonu je\nOpćinski sud u Orašju", "kantonu je Općinski sud u Orašju"),
    ("Sanski Most i\nKljuč;", "Sanski Most i Ključ;"),
    ("Doboj-\nIstok;", "Doboj-Istok;"),
    ("i Srebrenik.\nOpćinski sud u Gradačcu", "i Srebrenik. Općinski sud u Gradačcu"),
    ("i Maglaj.\nOpćinski sud u Zavidovićima", "i Maglaj. Općinski sud u Zavidovićima"),
    ("sjedišta suda u\nMaglaju", "sjedišta suda u Maglaju"),
    ("Prozor-\nRama;", "Prozor-Rama;"),
    ("Neum i\nRavno.", "Neum i Ravno."),
    ("Široki Brijeg i\nPosušje;", "Široki Brijeg i Posušje;"),
    ("Federacije\nBosne i Hercegovine\nDok Centar", "Federacije Bosne i Hercegovine\nDok Centar"),
]

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 38/05 (4. 7. 2005), in force on the eighth day after "
    "publication (čl. 81), that is 12. 7. 2005. It repealed the Zakon o Vrhovnom sudu Federacije BiH (2/95, 4/95, 9/96, 20/01, 44/01) and "
    "prevails over other laws in the Federation that are contrary to it (čl. 80 st. 1 and 2).",
    "Text: the Government of FBiH's old register of laws (Bosnian pages), its copies of the acts as published, not gazette pages. A copy "
    "of the 2005 text on the judiciary's portal (portalfo1.pravosudje.ba) has the same words. The Croatian page was not used.",
    "22/06 (8. 5. 2006), in force the day after publication, applied from the appointment of judges to the misdemeanour departments (its "
    "čl. 7): čl. 19, 23a, 27, 28, 36, 78a. The day of the appointments was not read.",
    "63/10 (29. 9. 2010), in force the day after publication, applied from the start of the term of the judges of the new courts (its čl. "
    "3): čl. 22, courts in Lukavac, Banovići, Jajce and Čitluk; they begin work when the High Judicial and Prosecutorial Council finds "
    "the conditions met (its čl. 2). Whether each court has begun work was not read. 63/10 čl. 1 as corrected by 72/10 (4. 11. 2010).",
    "7/13 (25. 1. 2013), in force on the eighth day after publication: čl. 22 (new court in Srebrenik, departments in Ključ, Vitez, Novi "
    "Travnik and Prozor-Rama) and čl. 46a. 52/14 (2. 7. 2014), in force the day after publication: čl. 80 st. 3.",
    "85/21 (22. 10. 2021), in force on the eighth day after publication: čl. 22 st. 10 and 11, new court in Tomislavgrad. Text: the "
    "Parliament's PDF of the law as adopted; the Government's register of 2021 lists the law without a link, and the gazette page was not read.",
    "Places where an amending act does not say every word: 63/10 deletes 'Lukavac', 'Banovići', and (72/10) 'Jajce i Dobretići', and says nothing "
    "of the commas and the 'i' beside them, which are removed or put here so that the lists read on ('Tuzla i Čelić', 'Živinice i "
    "Kladanj', 'Gornji Vakuf-Uskoplje, Donji Vakuf'). 63/10 deletes 'i područje općine Čitluk' and puts a full stop after 'Mostara'; "
    "kept. 22/06 čl. 3 deletes subitem f) of čl. 27 (economic offences) and does not reletter g). The integral text of 2013 on the "
    "judiciary's portal, for internal use only, has the same consolidation up to 7/13 in čl. 19 to 36 and 46a.",
    "22/06 čl. 3 makes item 4) of čl. 27 item 5), but čl. 76 st. 1 still cites 'tačka 4. podtačka g)' for the entry in registers of legal "
    "persons, which is now čl. 27 tač. 5 g). Kept as published: 'sporovie', 'prienošenju', 'tužlačkom', 'Sredstava za rad' (čl. "
    "68 st. 2), 'Konjici' (čl. 22 st. 7 tač. 2, from 7/13).",
    "Not an official consolidated text. The act lists of Službene novine FBiH 2005-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, "
    "read 2026-12-24, MH-1368) name no other act amending the law. Issues whose page lists no act and whose PDF was not conclusive are not "
    "covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'): each entry of 'paragraphs' is one paragraph, its list "
    "items joined to it (paragraphs_by_position).",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline)))
    for old, new in JOINS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    text = re.sub(r"(?m)^(GLAVA [IVX]+)\n", r"\1 ", text)
    return text.split("\n"), ["The number and the title of each chapter, printed on two lines, joined.", f"Lines the page breaks before a capital letter joined ({len(JOINS)}×), in čl. 22 and the title of čl. 77."]


def amendment(issue: str, page: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + (".pdf" if page.endswith(".pdf") else ".html"),
            "url": page if page.startswith("http") else REGISTER + page}


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-sudovima-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21",
    "url": REGISTER + "2005/zakoni/28bos.htm",
    "published": {"issue": "38/05", "date": "2005-07-04",
                  "source": "act list of Službene novine FBiH 38/05 on sluzbenilist.ba (gazette_toc.py, MH-1368)"},
    "reader": "fbih_register",
    "read": read,
    "start": "GLAVA I OPĆE",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "layout": {"line_paragraphs": True, "title_below": True, "list_item": re.compile(r"(\d{1,2}\)|[a-z]\)|-) ")},
    "amendments": [amendment("22/06", "2006/zakoni/18bos.htm"), amendment("63/10", "2010/zakoni/44bos.html"),
                   amendment("72/10", "2010/zakoni/44b.html"), amendment("7/13", "2013/zakoni/4.html"),
                   amendment("52/14", "2014/zakoni/17.html"), amendment("85/21", PARLIAMENT)],
    "also": ["https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/125453",
             "https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/2685"],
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
