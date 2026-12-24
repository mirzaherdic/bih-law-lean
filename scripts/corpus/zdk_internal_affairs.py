#!/usr/bin/env python3
"""Ingests the internal affairs laws of Zeničko-dobojski kanton (roadmap phase 5; MH-179) from Službene novine
Zeničko-dobojskog kantona.

  python3 scripts/corpus/zdk_internal_affairs.py [--offline] [--only SLUG]

The canton's laws on internal affairs and police officials, each in its current version:

  * Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona, 13/18, with the amending laws 6/19, 22/19, 21/20, 10/21
    and 8/23 applied by amend.py (the bylaws of 2026 cite it as "broj: 13/18, 6/19, 22/19, 21/20, 10/21 i 8/23");
  * Zakon o policijskim službenicima Zeničko-dobojskog kantona – Prečišćeni tekst, 4/14 (the consolidated text the
    Assembly's Legislative Commission established on 7. 7. 2014 of 8/06, 20/07, 9/09, 9/09 and 14/13), with the
    amending laws 2/18, 1/25 and 16/25 applied by amend.py (cited in 2026 as "broj: 4/14, 2/18, 1/25 i 16/25");
  * Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona, 13/17, with the amending laws 4/22,
    4/24 and 16/25 applied by amend.py (cited in 2026 as "broj: 13/17, 4/22, 4/24 i 16/25"; MH-750).

Edit lists: scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json.

Source and layout: the whole issues the Government posts on zdk.ba, read as scripts/corpus/zdk_education.py reads
them (its functions: running header dropped, lines rejoined, hyphens at line ends decided from the act's own text
or from lists read on the page, the act cut from its title to its signature, split into articles and checked word
for word against the cut text). Issues before 2019 (4/14, 2/18, 13/18) draw č, Č, ž, Ž, đ in some fonts on wrong
code points ('ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'), corrected; 4/14 and 2/18 also draw 'đ' as 'Ď' in bold type.

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zed  # noqa: E402
import fetch_act  # noqa: E402
from fetch_act import count_articles  # noqa: E402

JURISDICTION = zed.JURISDICTION

# file id on zdk.ba, file name, date and masthead (as printed, wrong code points corrected) of each issue read here
zed.ISSUES.update({
    "14/13": (7335, "slzdk-14-2013-bs.pdf", "2013-12-30", "Godina XVIII - Broj 14 ZENICA, ponedjeljak, 30.12.2013."),
    "4/14": (7347, "slzdk-04-2014-bs.pdf", "2014-08-28", "Godina XIX - Broj 4 ZENICA, četvrtak, 28.08.2014."),
    "13/17": (7443, "slzdk-13-2017-bs.pdf", "2017-11-30", "Godina XXII - Broj 13 ZENICA, četvrtak, 30.11.2017.god."),
    "2/18": (7451, "slzdk-02-2018-bs.pdf", "2018-02-28", "Godina XXIII - Broj 2 ZENICA, srijeda, 28.02.2018.god."),
    "13/18": (7475, "slzdk-13-2018-bs.pdf", "2018-09-27", "Godina XXIII - Broj 13 ZENICA, četvrtak, 27.09.2018.god."),
    "6/19": (7499, "slzdk-06-2019-bs.pdf", "2019-05-20", "Godina XXIV - Broj 6 ZENICA, ponedeljak, 20.05.2019.god."),
    "22/19": (7535, "slzdk-22-2019-bs.pdf", "2019-12-16", "Godina XXIV - Broj 22 ZENICA, ponedeljak, 16.12.2019.god."),
    "21/20": (7583, "slzdk-21-2020-bs.pdf", "2020-12-17", "GodinaXXV - Broj 21 ZENICA, četvrtak, 17.12.2020.god."),
    "10/21": (7607, "slzdk-10-2021-bs.pdf", "2021-07-05", "Godina XXVI - Broj 10 ZENICA, ponedeljak, 05.07.2021.god."),
    "4/22": (7635, "slzdk-04-2022-bs.pdf", "2022-02-04", "Godina XXVII - Broj 4 ZENICA, petak, 04.02.2022.god."),
    "8/23": (7697, "slzdk-08-2023-bs.pdf", "2023-05-23", "Godina XXVIII - Broj 8 ZENICA, utorak, 23.05.2023.god."),
    "4/24": (7731, "slzdk-04-2024-bs.pdf", "2024-02-23", "Godina XXIX - Broj 4 ZENICA, petak,23.02.2024.god."),
    "1/25": (7779, "slzdk-01-2025-bs.pdf", "2025-01-20", "Godina XXX - Broj 1 ZENICA, ponedjeljak, 20.01.2025.god."),
    "16/25": (7812, "slzdk-16-2025-bs.pdf", "2025-10-13", "Godina XXX - Broj 16 ZENICA, ponedjeljak, 13.10.2025.god."),
})

# 4/14 prints its title letter-spaced ("Z A K O N")
zed.TITLES = zed.TITLES + ("Z A K O N",)

WRONG = ("ĉĈţŢĊĎ", "čČžŽđđ")

# 4/14 prints the paragraph numbers of čl. 48 and čl. 135 as pictures (a 2 × 2 pixel image drawn 17.1 × 13.6 pt
# whose 142 × 113 soft mask is the number in a circle), like 12/22 (zdk_education.PictureReader): SHA-256 (first 16
# hex digits) of each picture's pixels and mask, and the number its mask shows, read on the masks printed as text
# (MH-179). The other paragraph numbers of 4/14 are text.
PICTURES_4_14 = {
    "116d8ee6ffefa9ee": 1, "006e66c41c76a0d9": 2, "f9fb6d7f8a8c03ee": 3, "4e100c128c008e6c": 4,
    "5d98aa36c48e6e02": 5, "f061cd1d30208d83": 6,
}

ACTS = {
    "zakon-o-unutrasnjim-poslovima-zenicko-dobojskog-kantona": {
        "title": "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
        "issue": "13/18", "item": "344.", "expected": 91, "translate": WRONG,
        # layout breaks inside a paragraph (article, end of the line, start of the next; read on the page)
        "rejoin": (("čl. 33", "člana IX stav 1.", "Ustava Bosne i Hercegovine;"),),
        "compounds": ("Zeničko-dobojskog",),
        "divided": ("bezbje-dnosnih", "informa-cijskog", "prihva-ćenim", "proto-kolima"),
        "check": "interior",
        "amendments": [("6/19", "18."), ("22/19", "544."), ("21/20", "537."), ("10/21", "251."), ("8/23", "174.")],
    },
    "zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona": {
        "title": "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
        "issue": "4/14", "item": "320.", "expected": 151, "translate": WRONG, "pictures": True,
        "rejoin": (("čl. 33a", "15.", "Zakona o zaštiti ličnih podataka;"), ("čl. 129", "najmanje deset", "(10) godina"),
                   ("čl. 130", "u skladu sa stavom", "(1) i stavom (4)")),
        "split_unnumbered": True,   # applied after the rejoins (zdk_education applies unnumbered_lines before them)
        "compounds": ("Zeničko-dobojskog", "radno-pravni"),
        # misprints kept as divided words: 'nepritojnim' (čl. 106), 'zebranjeno' (čl. 125)
        "divided": ("Herce-govina", "dogo-voru", "doku-menta", "identifi-cirati", "izvo-rima", "koefi-cijente",
                    "kole-gama", "kre-tanje", "mjese-čnih", "neizvrša-vanju", "nepo-duzimanjem", "nepo-trebno",
                    "nepri-tojnim", "nesvrsisho-dno", "odob-rava", "opred-jeljenje", "optu-žbi", "osigu-ravanje",
                    "osposo-bljavati", "ostvari-vanju", "ovla-štenjima", "ovlašte-njima", "pohra-nit",
                    "pojedi-načnog", "pokazi-vanjem", "posti-zanje", "pov-ršina", "pravo-snažna", "pred-vidjeti",
                    "preko-vremeno", "prisustvo-vanja", "profe-sionalno", "razdu-žiti", "razum-nom", "redo-vnom",
                    "ruko-vodit", "saglas-nosti", "samopo-vređivanje", "stan-darde", "standar-dima",
                    "transpare-ntan", "tuži-ocu", "ugroža-vanje", "uklju-čivati", "unapre-đenjima",
                    "uspo-stavljanje", "utica-jem", "vjerodo-stojnost", "zabilje-šku", "zadovolja-vajućeg",
                    "zah-tjevima", "zako-nitosti", "zatvo-renih", "zebra-njeno", "zna-čenja", "škol-skoj",
                    "služ-benik"),
        # word divisions printed inside a line (a hyphen of the source file kept where the gazette set the line
        # anew): each found once, joined as the act prints the word elsewhere (read on the page)
        "fixes": (("mjes-tima", "mjestima"), ("obra-zovanja", "obrazovanja"), ("osno-vne", "osnovne"),
                  ("pose-bnim", "posebnim"), ("služ-benike", "službenike"), ("unaprije-đen", "unaprijeđen"),
                  ("vanred-nom", "vanrednom"), ("viso-kog", "visokog")),
        "check": "police",
        "amendments": [("2/18", "26."), ("1/25", "1."), ("16/25", "880.")],
    },
    "zakon-o-placama-i-naknadama-policijskih-sluzbenika-zenicko-dobojskog-kantona": {
        "title": "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
        "issue": "13/17", "item": "449.", "expected": 38, "translate": WRONG, "adopted": "29.11.2017",
        "compounds": ("Zeničko-dobojskog", "kantona-Prečišćeni"),
        "divided": ("osiguravaj-ućom",),
        "rejoin": (("čl. 9", "PLATNI", "RAZRED ČINOVI KOEFICIJENTI"),),   # the table's header, printed on two lines
        # the rows of the table of čl. 9, the two items of čl. 18 st. (1) (printed indented, with no label) and the
        # items '(b)' to '(e)' of čl. 21, each printed on a line of its own, that the layout step joined
        "breaks": tuple(("čl. 9", a, b) for a, b in (
            ("policije 6,95", "II glavni"), ("5,90", "III samostalni"), ("4,90", "IV viši"), ("4,30", "V inspektor"),
            ("4,00", "VI mlađi"), ("3,60", "VII stariji"), ("3,30", "VIII narednik"), ("3,10", "IX stariji"),
            ("2,90", "X policajac"))) + (
            ("čl. 18", "koja se sastoji od:", "naknade troškova"), ("čl. 18", "odvojeni život i", "naknade za"),
            ("čl. 21", "policijskim službenikom,", "(b) dijete"), ("čl. 21", "starosnu dob),", "(c) roditelji"),
            ("čl. 21", "policijskim službenikom,", "(d) braća"), ("čl. 21", "domaćinstvu, i", "(e) unučad")),
        "check": "salaries",
        "amendments": [("4/22", "90."), ("4/24", "163."), ("16/25", "881.")],
    },
}


# Articles an earlier amending law deleted that the consolidated text 4/14 leaves out (it goes from "Član 90." to
# "Član 92."): 14/13 čl. 39, "Član 91. se briše." They are written as empty entries after the article before them and
# recorded under meta.json "repealed", their footnote checked in the text of 14/13 (MH-179).
GAPS = {"čl. 91": {"after": "čl. 90", "by": "14/13 čl. 39", "footnote": "Član 91. se briše.", "item": "501."}}

_check_sequence = zed.check_sequence


def check_sequence(articles: list[dict]) -> list[str]:
    """fetch_act.check_sequence, reading a gap of GAPS as the empty entry the recipe writes there."""
    ids = [a["article"] for a in articles]
    filled = []
    for a in articles:
        filled.append(a)
        for gap, record in GAPS.items():
            if a["article"] == record["after"] and gap not in ids:
                filled.append({"article": gap, "paragraphs": ["(gap)"]})
    return _check_sequence(filled)


zed.check_sequence = check_sequence
# split_articles checks the sequence with fetch_act.check_sequence, which does not know GAPS; the check above runs
# after it (zdk_education.act_articles), so the splitter is told to let the sequence through
zed.split_articles = lambda lines, **options: fetch_act.split_articles(lines, allow_irregular=True, **options)


SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Zeničko-dobojskog kantona that the Government of the canton posts on "
    "zdk.ba ('Preuzimanja → Službene novine', " + zed.LISTING + ": one PDF per issue and language edition, Bosnian and "
    "Croatian; the files under /component/advlisting/?view=download&format=raw&fileId=N). The Bosnian edition is "
    "read. The Ministry of Internal Affairs' own site was not used: the issues are the official text.")

_CHECK = (
    "Amendment check (2026-12-20): the Assembly's yearly chronological registers in Službene novine ZDK "
    "('Hronološki registar', on zdk.ba for 1997–2025; those of 2002–2005, 2013 and 2014 have no text layer, 2006 is not "
    "posted) were searched for 'unutrašnj', 'unutarnj' and 'policijsk' in the titles of laws (also with the words run "
    "together across line breaks), and the text of every issue of 2017–2026 on the site (to 29/26, mid-December 2026) "
    "for the laws' titles and for the gazette numbers that later acts cite them with. {found} Not checked: issues "
    "after 29/26.")
COURT_NOTES = {
    "interior": [
        "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read "
        "2026-12-24): U-23/23 of 27. 3. 2024 (pid=897) found čl. 3 of 8/23 in conformity with the Constitution; "
        "no provision changed."],
}
CHECKS = {
    "interior": _CHECK.format(found=(
        "The registers list the law (13/18, item 344) and the amending laws 6/19 (dopune), 22/19, 21/20, 10/21 and "
        "8/23 (the issues hold them as items 18, 544, 537, 251 and 174), and none after 8/23 in 2023–2025; bylaws and "
        "decisions cite the law as 'broj: 13/18, 6/19, 22/19, 21/20, 10/21 i 8/23' through 2024–2026 (e.g. 3/24, "
        "12/24, 17/25, 18/26). Its čl. 89 repealed the earlier Zakon o unutrašnjim poslovima ZDK – Prečišćeni tekst "
        "(15/04, 11/05, 9/09 i 2/18).")),
    "police": _CHECK.format(found=(
        "The registers list the consolidated text's sources (the amending laws 20/07 and the two of 9/09; 8/06 and "
        "14/13 are in registers without a text layer, named by the consolidated text itself) and the later amending "
        "laws 2/18 (item 26), 1/25 (item 1) and 16/25 (item 880). 2/18 cites the law as 'broj: 4/14' alone, as do "
        "the decisions of 2017 (6/17, 13/17), so no amending law came between 4/14 and 2/18 (the register of 2014 "
        "has no text layer); bylaws cite the law as '4/14 i 2/18' until 2024, "
        "'4/14, 2/18 i 1/25' in 2025 and '4/14, 2/18, 1/25 i 16/25' in 2026 (18/26).")),
    "salaries": (
        "Amendment check (2026-12-22, MH-750): the Assembly's yearly chronological registers in Službene novine ZDK "
        "('Hronološki registar', on zdk.ba) of 2017–2025 were searched for laws on the pay of police officers and for "
        "authentic interpretations, and the text of every issue of 2017–2026 on the site (to 29/26, the last one posted) "
        "for the law's title and its citations. The registers list the law (13/17, page 1853) and the amending laws 4/22 "
        "(page 255), 4/24 (page 336) and 16/25 (page 2192), and no other act or interpretation; the acts cite the law as "
        "'broj: 13/17' to early 2022, '13/17 i 4/22' in 2022–2023, '13/17, 4/22 i 4/24' in 2024–2025 and '13/17, 4/22, "
        "4/24 i 16/25' from 24/25 (17/26). Not checked: issues after 29/26."),
}

NOTES = {
    "zakon-o-unutrasnjim-poslovima-zenicko-dobojskog-kantona": [
        "Čl. 90 (entry into force): the law entered into force on the eighth day after its publication and applies "
        "from 01.01.2019; 6/19 čl. 2 made čl. 7, 8, 22 st. (1) tač. h), i), j), čl. 60 st. (4), 61 st. (2), 63 st. "
        "(2), 64 st. (3), 75 st. (1) and čl. 84 st. (2) tač. a) apply from 01.01.2020, and 22/19 and 21/20 moved that "
        "day to 01.01.2021 and then 01.01.2022. Čl. 6a (inserted by 6/19: the funds of the Police Administration in "
        "the Ministry's budget) speaks of the period '01.01.2021. - 01.01.2022.' after 21/20. 6/19 entered into force "
        "on the day after its publication and applies from 01.01.2019; 22/19 the day after, applying from "
        "01.01.2020; 21/20 on the eighth day, applying from 01.01.2021; 10/21 and 8/23 on the eighth day.",
        "10/21 čl. 1 replaced čl. 33 tač. d) and 8/23 čl. 1 replaced it again, deleted tač. i) and relettered j) to "
        "l) as i) to k); 8/23 čl. 2 inserted čl. 39 st. (4) (the former (4), as 10/21 čl. 2 changed it, is st. (5)); "
        "10/21 čl. 3 added čl. 42 st. (1) tač. g), which 8/23 čl. 3 replaced (item f) keeps its full stop). Čl. 85 "
        "is deleted by 8/23 čl. 4 ('Član 85. briše se.') without renumbering: kept empty under 'repealed'.",
        "The law still names the head of the Police Administration 'policijski komesar'.",
        "Kept as printed: čl. 50 numbers its paragraphs (1), (3), (4) (no (2)); čl. 41 st. (5) cites 'odluku iz člana (4) "
        "ovog člana' (for 'stava (4)'); čl. 75 st. (2) 'Ministartvo'.",
    ],
    "zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona": [
        "Čl. 91 is not printed in the consolidated text (it goes from 'Član 90.' to 'Član 92.'): 14/13 čl. 39 deleted "
        "it ('Član 91. se briše.'), and the consolidation kept the numbers. Written as an empty entry and recorded "
        "under 'repealed' (the words checked in the text of 14/13, item 501).",
        "Paragraph numbers as pictures: 4/14 prints the paragraph numbers of čl. 48 ((1) to (3)) and čl. 135 ((1) to "
        "(6)) as pictures (a 2 × 2 pixel image drawn 17.1 × 13.6 pt, whose 142 × 113 soft mask is the number in a "
        "circle), not as text; the recipe reads each as a marker where the page draws it and numbers the markers in "
        "each article in order (zdk_education.PictureReader); the six distinct masks, printed as text, show those "
        "numbers (zdk_internal_affairs.PICTURES_4_14). The other paragraph numbers are text.",
        "Paragraphs printed with no number after numbered ones (each starting a line of its own after a line that "
        "ends a sentence) are paragraphs of their own: čl. 24, 38, 63, 68, 105, 114 (e.g. 'Žalba ne odlaže izvršenje "
        "odluke o suspenziji.' after the former st. (6)) and čl. 135 ('Navedena činjenica iznosi se:' after st. (6)); "
        "čl. 50 has two unnumbered paragraphs.",
        "Kept as printed: 'decemra' (čl. 130 st. (1)), 'zebranjeno' (čl. 123 st. (2)), 'nepritojnim' (čl. 107), "
        "'ceritifikaciju' (čl. 135), the heading '( Eksterni premještaj)' with a space (replaced by 1/25), and čl. "
        "130a, the transitional article of 14/13, which speaks of 'Zakona o policijskim službenicima Zeničko-dobojskog "
        "kantona' and 'ovog zakona' as that amending law did.",
        "2/18 čl. 1 replaced čl. 122 st. (2) tač. b) (the item as quoted, with no closing semicolon), and čl. 2 "
        "added the chapter 'POGLAVLJE Xa. -PENZIONISANJE POLICIJSKIH SLUŽBENIKA' with čl. 123a and 123b; 2/18 prints "
        "the two conditions of čl. 123a st. (1) with a picture bullet (an image before each line, no character in "
        "the text layer), written '•'.",
        "1/25: čl. 65 renamed, čl. 65a inserted, čl. 75 st. (2) tač. b), čl. 76 st. (1) tač. a) and b), čl. 106 "
        "tač. i) (h) keeps its full stop), čl. 108 (st. (4); new st. (5); 'U stavu (5)' read as the former st. (5), "
        "now (6), which alone holds the words 'dva' and 'slučaja'), čl. 111 st. (1), čl. 114 (new st. (6), the former "
        "(6) is (7), new (8) and (9) after it and after the unnumbered paragraph that closes it), čl. 116 st. (1) and "
        "(3), čl. 117 replaced. Its čl. 11 (the Government to align its bylaw within six months) is a provision of "
        "the amending law only, not applied. 16/25 changed čl. 101 st. (1) and replaced st. (2) (its items run k), "
        "m), with no l), as printed).",
    ],
    "zakon-o-placama-i-naknadama-policijskih-sluzbenika-zenicko-dobojskog-kantona": [
        "Dates: the law (Assembly, 50th session, 29. 11. 2017, Broj: 01-02-16347/17) entered into force on the eighth day "
        "after its publication and applies from 01.01.2018 (čl. 38); 4/22 (Zakon o izmjenama, Broj: 01-02-1724/22) "
        "entered into force on the day after its publication; 4/24 (Zakon o izmjeni, Broj: 01-02-3367/24) on the day "
        "after its publication, applying from 01.01.2024 (retroactive); 16/25 (Zakon o izmjeni, Broj: 01-02-17525/25) "
        "on the eighth day after its publication.",
        "4/22 čl. 1 replaces 'Ministarstvo' by 'Uprava policije' 'u odgovarajućem padežu' in the provisions it lists; "
        "applied word for word, so čl. 14 st. (2) and čl. 15 read 'Uprava policije u kojem se policijski službenik "
        "nalazi u radnom odnosu' (the pronoun is not changed). 4/22 čl. 3 replaces 'ministar' by 'policijski komesar' "
        "in čl. 12 st. (2), čl. 31 st. (2) and čl. 33; čl. 10 st. (3) and (4), which it does not list, keep the "
        "minister.",
        "Layout: the table of čl. 9 (pay grades I–X, ranks, coefficients) is one header line and one line per grade; the "
        "two items of čl. 18 st. (1) are printed indented on lines of their own with no label (the text layer has only a "
        "space there) and are kept so; the only paragraph of čl. 16 is numbered '(1)'. The items of čl. 17, 20 and 21 "
        "are labelled '(a)', '(b)', …; those of čl. 17 st. (1) (a) are dashes.",
        "Kept as printed: 'prodiljskog dopusta' (čl. 15), 'plaća će se odredit' (čl. 6 st. (5)), 'uobičajne' (čl. 20 st. "
        "(1) (d)), 'kantona-Prečišćeni tekst' (čl. 2 h)), the opening quotation mark of čl. 2 f) as two apostrophes, "
        "spaces inside the brackets of čl. 2 b) and of the title of čl. 15, and the full stop that ends čl. 4 b) before "
        "item c).",
    ],
}


def amending_texts(act: dict, folder: Path, offline: bool) -> dict:
    """The text of each amending act, from its item number to its signature. Each text is given twice, joined by
    ' ||| ': with the hyphens at line ends kept, and with them dropped, so that an inserted text is found word for
    word whether the amending act divides a word at a line end or breaks a compound after its hyphen."""
    texts = {}
    for number, item in act["amendments"]:
        raw = zed.fetch(number, folder, offline)
        lines, hyphens = usk.joined_lines(zed.page_lines(raw, None, act.get("translate")))
        start = lines.index(item)
        end = next(i for i in range(start, len(lines)) if zed.SIGNATURE.match(lines[i]))
        body, _, _ = usk.rejoin(lines[start:end], hyphens)
        kept = " ".join(" ".join(body).split())
        dropped = kept
        for a, b in hyphens:
            dropped = dropped.replace(f"{a}-{b}", a + b)
        texts[number] = kept + " ||| " + dropped
    return texts


def check_inserted(edits: list[dict], texts: dict) -> None:
    """usk_education.check_inserted, with the picture bullets ('•', not in the text layer) left out of the words."""
    plain = json.loads(json.dumps(edits).replace("\\n\\u2022 ", "\\n"))
    usk.check_inserted(plain, texts)


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = zed.fetch(act["issue"], folder, offline)
    articles, report = zed.act_articles(raw, act)
    if act.get("split_unnumbered"):
        report["unnumbered"] = zed.split_unnumbered(articles)
    if act.get("pictures") and report["pictures"] != PICTURES_4_14:
        raise SystemExit(f"{slug}: the paragraph-number pictures differ from PICTURES_4_14 (read the masks again)")
    repealed = {}
    for gap, record in GAPS.items():
        if act["issue"] != "4/14":
            continue
        number = record["by"].split()[0]
        text = " ".join(" ".join(usk.joined_lines(zed.page_lines(zed.fetch(number, folder, offline), None,
                                                                 WRONG))[0]).split())
        if f"{record['item']} " not in text or record["footnote"] not in text:
            raise SystemExit(f"{slug}: {record['footnote']!r} not in the text of {number}")
        at = next(i for i, a in enumerate(articles) if a["article"] == record["after"])
        part = articles[at].get("part")
        articles.insert(at + 1, {"article": gap, **({"part": part} if part else {}), "paragraphs": []})
        repealed[gap] = {"by": record["by"], "footnote": record["footnote"]}
    texts = amending_texts(act, folder, offline)
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    for edit in edits:
        if edit["op"] == "repeal":
            number = edit["by"].split()[0]
            footnote = f"Član {edit['article'].split()[1]}. briše se."
            if footnote not in texts[number]:
                raise SystemExit(f"{slug}: {footnote!r} not in the text of {number}")
            repealed[edit["article"]] = {"by": edit["by"], "footnote": footnote}
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    problems = check_sequence([a if a["paragraphs"] or a["article"] not in repealed else {**a, "paragraphs": ["-"]}
                               for a in articles])
    if problems:
        raise SystemExit(f"{slug}: {problems[:5]}")
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"hyphens {[(k, len(v)) for k, v in report['hyphens'].items()]}; pictures {len(report['pictures'])}; "
          f"{len(log)} edits")
    numbers = [act["issue"] + (" – prečišćeni tekst" if act["issue"] == "4/14" else "")] + [n for n, _ in act["amendments"]]
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    dropped = sorted(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]))
    issue = zed.ISSUES[act["issue"]]
    base = (
        "Not an official consolidated text as a whole: the base is the consolidated text (Prečišćeni tekst) the "
        "Legislative Commission (Zakonodavno-pravna komisija) of the Assembly of Zeničko-dobojski kanton established "
        "on 07.07.2014 under čl. 52 of the amending law 14/13, of the Zakon o policijskim službenicima ZDK 8/06 and "
        "the amending laws 20/07, 9/09 (two laws) and 14/13, published in 4/14 (" + issue[3] + "), item 320; the "
        "amending laws 2/18, 1/25 and 16/25 were applied by scripts/corpus/amend.py from "
        f"scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit checked against the amending act's text in "
        "its issue (every inserted text found word for word)."
        if act["issue"] == "4/14" else
        f"No consolidated text: the base is the law as the Assembly of Zeničko-dobojski kanton adopted it ({act.get('adopted', '17.09.2018')}) "
        f"and published it in {act['issue']} ({issue[3]}), item {act['item'].rstrip('.')}; the amending laws were "
        f"applied by scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit "
        "checked against the amending act's text in its issue (every inserted text found word for word).")
    fixes = [f"{w!r} as {r!r}" for w, r in act.get("fixes", ())]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{zed.GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [zed.issue_url(act["issue"])] + [zed.issue_url(n) for n, _ in act["amendments"]]
        + ([zed.issue_url("14/13")] if act["issue"] == "4/14" else []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [base, SOURCE_NOTE] + NOTES[slug] + [
            "Text as extracted (scripts/corpus/zdk_internal_affairs.py, with the functions of zdk_education.py): the "
            "issue's text layer; running headers and page numbers dropped; the enacting clause above the title (and, "
            "in 4/14, the Commission's decision and the list of the consolidated acts) and the signature after the "
            "last article are left out. The issue draws č, Č, ž, Ž and đ in some fonts as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' "
            "and, in bold type, đ as 'Ď'; corrected.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end: {len(report['joined'])}"
            + (": " + "; ".join(report["joined"]) if report["joined"] else "") + ".",
            f"Hyphens at line ends: the gazette divides words at a line end and also breaks compounds after their "
            f"hyphen. Kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept) + f"; dropped as a word "
            f"division ({len(dropped)}): " + ", ".join(dropped) + ". A hyphen is kept where the act prints the "
            "compound with its hyphen inside a line too, dropped where it prints the joined word inside a line; the "
            "others were read on the page (lists in the recipe)."
            + (" Word divisions printed inside a line (a hyphen of the source file kept where the gazette set the "
               "line anew), joined: " + ", ".join(fixes) + "." if fixes else ""),
            CHECKS[act["check"]], *COURT_NOTES.get(act["check"], []),
            "Edits applied: " + "; ".join(log) + ".",
        ],
        "published": {"issue": act["issue"], "date": issue[2], "source": f"the issue's masthead ('{issue[3]}')"},
    }
    if repealed:
        meta["repealed"] = repealed
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    args = parser.parse_args()
    for slug in ACTS:
        if not args.only or slug == args.only:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
