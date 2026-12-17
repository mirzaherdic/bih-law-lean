#!/usr/bin/env python3
"""Ingests the two FBiH framework laws for the cantonal internal affairs laws (MH-499, gap found in MH-153).

  python3 scripts/corpus/fbih_interior.py [--offline] [--only KEY]

  fbih-interior      Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (Službene novine FBiH 81/14), from the
                     Government of FBiH's old register of laws (fbih_register.py). It replaced the law 49/05 with 75/13
                     (čl. 102), which the issue named.
  fbih-appointments  Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine: the law as the
                     Parliament adopted it (34/03; the High Representative had enacted it first, 12/03), Government
                     register, with the Zakon o izmjenama i dopunama 65/13 applied by amend.py.

The build is procurement.py's (build_act): the page is cut between "start" and "end_line", split into articles, repaired
by the act's "fix", and each amending act's edits (scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied.
Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402
from property import rejoin  # noqa: E402

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

INTERIOR_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 81/14; in force on the eighth day "
    "after publication (čl. 103). On its entry into force the Zakon o unutrašnjim poslovima Federacije Bosne i "
    "Hercegovine, Službene novine Federacije BiH 49/05 and 75/13, stopped applying (čl. 102). It governs the internal "
    "affairs within the Federation's competence, the Federal Ministry of Internal Affairs and the Federal Police "
    "Administration, the Independent Board, their relations with the cantonal ministries of internal affairs, "
    "parliamentary oversight, and labour relations and disciplinary liability (čl. 1).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/44.htm, Bosnian; "
    "scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. Not consolidated: no "
    "amending act found (below).",
    "The act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match 'UNUTRASNJIM POSLOVIMA' --match MINISTARSKIM, read 2026-12-17, MH-499) list: the HR's Odluka kojom se donosi Zakon o ministarskim i vladinim imenovanjima FBiH (12/03, 28. 3. 2003); a Zakon o unutrašnjim poslovima FBiH (19/03, 13. 5. 2003) with its Ispravka (21/03); the law as the Parliament adopted it (34/03, 25. 7. 2003); the Zakon o unutrašnjim poslovima FBiH (49/05, 8. 8. 2005); the Ukaz proclaiming the Zakon o izmjenama i dopunama of the appointments law (65/13, 23. 8. 2013); the Ukaz proclaiming the Zakon o dopunama of the 49/05 law (75/13, 27. 9. 2013); the Ukaz proclaiming the Zakon o unutrašnjim poslovima FBiH (81/14, 3. 10. 2014); and two Government decisions on an Uputstvo o ministarskim konferencijama (54/17, 30/22), unrelated. No act amending 81/14 or the appointments law after 65/13. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The Government's newer registers (2019–2026) list neither law.",
    "Kept as published: čl. 13 'iz člana 3. stav tač. 3) i 4)' (no paragraph number; čl. 3 st. 1 lists the items); 'u dajnjem "
    "tekstu' (čl. 14 st. 1 tač. 11); 'strandarda' (čl. 12 st. 3); čl. 16 and čl. 32 number their only paragraph '(1)'; čl. 33 "
    "st. 4 cites the special fund 'iz stava (2)', which st. 1 sets up; 'kantonalnogm' (heading of čl. 38); 'Ovog zakona' and "
    "'Stav (2)' with capitals (čl. 50 st. 3, 53 st. 4, 57 st. 1, 98 st. 1 and 3); čl. 98 cites paragraphs with and without "
    "brackets ('člana 33. stav 2.', 'člana 66. stav 5.').",
]
APPOINTMENTS_NOTES = [
    "The High Representative enacted the Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i "
    "Hercegovine, Službene novine Federacije BiH 12/03 (not read: the 2003 register of the Government starts with issue "
    "19/03); the Parliament of the Federation adopted it as 34/03, whose text is the base here; čl. 20 sets its entry "
    "into force on 26 February 2003. The Zakon o izmjenama i dopunama Zakona o ministarskim, vladinim i drugim "
    "imenovanjima Federacije Bosne i Hercegovine, 65/13, cites the law as 'br. 12/03 i 34/03' and is applied here; it "
    "entered into force on the eighth day after publication (its čl. 16). The law sets the open procedure for final "
    "appointments to positions in regulated bodies at all levels of government in the Federation, cantons, cities and "
    "municipalities included (čl. 1).",
    "Text: the Government of FBiH's old register of laws, the Bosnian pages of 34/03 "
    "(fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/44bos.htm) and 65/13 (2013/zakoni/21bos.html); copies of the laws as "
    "published, not gazette pages. The Croatian pages (44hrv.htm, 21hrv.html) were not used. No official consolidated "
    "text was found.",
    "The act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match 'UNUTRASNJIM POSLOVIMA' --match MINISTARSKIM, read 2026-12-17, MH-499) list: the HR's Odluka kojom se donosi Zakon o ministarskim i vladinim imenovanjima FBiH (12/03, 28. 3. 2003); a Zakon o unutrašnjim poslovima FBiH (19/03, 13. 5. 2003) with its Ispravka (21/03); the law as the Parliament adopted it (34/03, 25. 7. 2003); the Zakon o unutrašnjim poslovima FBiH (49/05, 8. 8. 2005); the Ukaz proclaiming the Zakon o izmjenama i dopunama of the appointments law (65/13, 23. 8. 2013); the Ukaz proclaiming the Zakon o dopunama of the 49/05 law (75/13, 27. 9. 2013); the Ukaz proclaiming the Zakon o unutrašnjim poslovima FBiH (81/14, 3. 10. 2014); and two Government decisions on an Uputstvo o ministarskim konferencijama (54/17, 30/22), unrelated. No act amending 81/14 or the appointments law after 65/13. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The Government's newer registers (2019–2026) list neither law.",
    "How 65/13 was applied: čl. 1 adds three sentences at the end of čl. 2 st. 1 item 1.6 (the closing quotation mark is "
    "printed after 'ovog zakona' and the full stop after it; the stop is kept at the sentence's end). čl. 3 replaces čl. 4 "
    "('Član 4. mijenja se i glasi') with its title, so the article's title 'Izuzeća u primjeni' becomes 'Nominacije/imenovanja "
    "na kraći period' and its four paragraphs one unnumbered sentence. čl. 6 replaces 'st. 2. i 3.' in čl. 8 st. 2 item (c) "
    "with 'stav 2. ovog Zakona;' and in item (d) with 'stav 2. ovog zakona;': in (c) the words stood before the item's own "
    "semicolon, which is not doubled; in (d) they stand mid-item, so the semicolon is kept where the amendment puts it "
    "('člana 7., stav 2. ovog zakona; koji su obavezni …'). Articles deleted by 65/13 (čl. 14, čl. 19) read '(brisano)', their "
    "titles kept; deleted paragraphs are removed and the following ones renumbered as 65/13 states.",
    "Kept as published: 'u regularnim organima' (čl. 1 st. 1); item 1.6 of čl. 2 st. 1 opens a quotation ('') it does not "
    "close; 'druga lice' (čl. 2 st. 1 item 1.6); 'kojime' (čl. 1 st. 1); 'vršitii' (čl. 8 st. 3); 'Završene odredbe' (title "
    "of čl. 18); 'lice' for 'lica' (čl. 18 st. 1); čl. 10 st. 2 ends without a full stop; čl. 3 st. 2 still excepts what "
    "'člana 4.' exempts, though since 65/13 čl. 4 only defines short-term nominations/appointments; čl. 20 sets entry into "
    "force on 26 February 2003, the date of the HR's text (12/03), though the Parliament's text appeared in 34/03.",
]


def interior_fix(act: dict, articles: list[dict]) -> list[str]:
    """čl. 98 st. 4: the page breaks the line before "66. stav 5.", which reads as an item "66."; joined back."""
    a = next(a for a in articles if a["article"] == "čl. 98")
    old = "člana 43. tačka 13) i člana\n66. stav 5. ovog zakona."
    if a["paragraphs"][3].count(old) != 1:
        raise SystemExit(f"{act['slug']}: čl. 98 st. 4 does not end with {old!r}")
    a["paragraphs"][3] = a["paragraphs"][3].replace(old, old.replace("\n", " "))
    return rejoin(act, articles) + [
        "čl. 98 st. 4: the page breaks the line before '66. stav 5. ovog zakona.', which the splitter read as a list "
        "item '66.'; joined to the line above with a space."]


def appointments_fix(act: dict, articles: list[dict]) -> list[str]:
    """After the register's broken lines are joined (fbih_register.unwrap), every line left inside a paragraph is a
    list item ("1.1.", "(i)", "(A)", "a)", "(a)") or, in čl. 8 st. 2, the sentence after the list; kept as lines."""
    return ["Lines left inside a paragraph after the register's broken lines were joined are list items ('1.1.', '(i)', "
            "'(A)Zakonitosti', 'a)', '(a)') or the sentence after a list (čl. 8 st. 2 'Krajnji rok …'); kept as lines."]


ACTS = {
    "fbih-interior": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-unutrasnjim-poslovima-federacije-bosne-i-hercegovine",
        "title": "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 81/14",
        "url": FBIH_REGISTER + "2014/zakoni/44.htm",
        "published": {"issue": "81/14", "date": "2014-10-03",
                      "source": "act list of Službene novine FBiH 81/14 on sluzbenilist.ba (gazette_toc.py, MH-499)"},
        "reader": "fbih_register",
        "start": "I. OSNOVNE ODREDBE",
        "end_line": "Predsjedavajući",
        "fix": interior_fix,
        "amendments": [],
        "notes": INTERIOR_NOTES,
    },
    "fbih-appointments": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-federacije-bosne-i-hercegovine",
        "title": "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 12/03, 34/03, 65/13",
        "url": FBIH_REGISTER + "2003/zakoni/44bos.htm",
        "published": {"issue": "34/03", "date": "2003-07-25",
                      "source": "act list of Službene novine FBiH 34/03 on sluzbenilist.ba (gazette_toc.py, MH-499)"},
        "reader": "fbih_register",
        "start": "Član 1.",
        "end_line": "Predsjedavajući",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "fix": appointments_fix,
        "amendments": [
            {"act": "65/13", "file": "65-13.html", "url": FBIH_REGISTER + "2013/zakoni/21bos.html"},
        ],
        "also": [FBIH_REGISTER + "2003/zakoni/44hrv.htm", FBIH_REGISTER + "2013/zakoni/21hrv.html"],
        "notes": APPOINTMENTS_NOTES,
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
