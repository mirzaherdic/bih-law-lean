#!/usr/bin/env python3
"""Ingests the education laws of Zeničko-dobojski kanton (roadmap phase 5; MH-175) from Službene novine
Zeničko-dobojskog kantona.

  python3 scripts/corpus/zdk_education.py [--offline] [--only SLUG]

The canton's laws on primary, secondary and higher education, each in its current version:

  * Zakon o osnovnoj školi, 3/18 (no amending act; the 2026 bylaws still cite it as "broj: 3/18");
  * Zakon o srednjoj školi, 9/17 (no amending act; cited as "broj: 9/17");
  * Zakon o visokom obrazovanju, 12/22, with the Assembly's authentic interpretation 15/24 (of čl. 54 tač. b and
    čl. 56 st. (2) tač. d), and the amending laws 5/25, 12/26 and 19/26 applied by amend.py
    (scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-visokom-obrazovanju.json).

Source: the whole issues the Government posts on zdk.ba ('Preuzimanja → Službene novine', one PDF per issue and
language edition, `/component/advlisting/?view=download&format=raw&fileId=N`); the Bosnian edition is read. The
recipe

  1. reads the issue's text layer (pdf_text.page_lines, white glyphs dropped). Issues before 2019 (3/18) draw č, Č,
     ž, Ž, đ in some fonts on wrong code points ('ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'), corrected before lines are joined. The
     issue 12/22 prints the paragraph numbers of the higher education law, "(1)", "(2)", …, as small pictures
     (31 × 26 pixels, a picture bullet of the Word file the issue was made from), not as text: each picture is read
     as a marker where the page draws it, and the markers are numbered in each article by their order
     (number_pictures), checking that every distinct picture always stands for the same number;
  2. drops the running header ("Broj 12 – strana 750 „SLUŽBENE NOVINE ZENIČKO-DOBOJSKOG KANTONA“ četvrtak
     07.07.2022." and its mirror on the even pages), joins lines into paragraphs (usk_education.joined_lines and
     rejoin);
  3. resolves each hyphen at a line end: the gazette divides words at line ends ('kompe-' / 'tencija') and also
     breaks compounds after their hyphen ('Zeničko-' / 'dobojskog'). A hyphen is kept where the act prints the same
     compound with its hyphen inside a line, dropped where it prints the joined word inside a line, and otherwise
     decided by the act's lists "compounds" and "divided" (read on the page); any hyphen left undecided stops the run;
  4. cuts the act from its title to the signature ('Broj:'), splits it with fetch_act.split_articles, applies the
     edit list, checking that every text an edit inserts is in the amending act it names, and writes
     corpus/canton-zenicko-dobojski/<slug>/{meta.json,articles.jsonl}.

MH-744 added the preschool, adult education and research laws; MH-745 the Zakon o Javnoj ustanovi Univerzitet u Zenici
(the official consolidated text 1/18 with 10/18, 13/21 and 12/26 applied).

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from pypdf.generic import ByteStringObject, FloatObject, NameObject  # noqa: E402

JURISDICTION = "canton-zenicko-dobojski"
GAZETTE_NAME = "Službene novine Zeničko-dobojskog kantona"
SITE = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
LISTING = "https://zdk.ba/preuzimanja/sluzbene-novine"

# Each issue: the file id of its Bosnian edition on zdk.ba, its file name there and its date (the masthead).
ISSUES = {
    "5/14": (7349, "slzdk-05-2014-bs.pdf", "2014-10-31", "Godina XIX - Broj 5 ZENICA, petak, 31.10.2014."),
    "9/17": (7435, "slzdk-09-2017-bs.pdf", "2017-08-07", "Godina XXII - Broj 9 ZENICA, ponedjeljak, 07.08.2017.god."),
    "11/17": (7439, "slzdk-11-2017-bs.pdf", "2017-09-29", "Godina XXII - Broj 11 ZENICA, petak, 29.09.2017.god."),
    "1/18": (7449, "slzdk-01-2018-bs.pdf", "2018-02-02", "Godina XXIII - Broj 1 ZENICA, petak,02.02.2018.god."),
    "10/18": (7469, "slzdk-10-2018-bs.pdf", "2018-07-13", "Godina XXIII - Broj 10 ZENICA, petak, 13.07.2018.god."),
    "13/21": (7613, "slzdk-13-2021-bs.pdf", "2021-08-18", "Godina XXVI - Broj 13 ZENICA, srijeda, 18.08.2021.god."),
    "3/18": (7453, "slzdk-03-2018-bs.pdf", "2018-03-02", "Godina XXIII - Broj 3 ZENICA, petak, 02.03.2018.god."),
    "13/18": (7475, "slzdk-13-2018-bs.pdf", "2018-09-27", "Godina XXIII - Broj 13 ZENICA, četvrtak, 27.09.2018.god."),
    "12/22": (7651, "slzdk-12-2022-bs.pdf", "2022-07-07", "Godina XXVII - Broj 12 ZENICA, četvrtak, 07.07.2022.god."),
    "16/22": (7659, "slzdk-16-2022-bs.pdf", "2022-08-26", "Godina XXVII - Broj 16 ZENICA, petak, 26.08.2022.god."),
    "15/24": (7755, "slzdk-15-2024-bs.pdf", "2024-08-08", "Godina XXIX - Broj 15 ZENICA, četvrtak, 08.08.2024.god."),
    "5/25": (7787, "slzdk-05-2025-bs.pdf", "2025-04-07", "Godina XXX - Broj 5 ZENICA, ponedjeljak, 07.04.2025.god."),
    "12/26": (7856, "slzdk-12-2026-bs.pdf", "2026-05-29", "Godina XXXI - Broj 12 ZENICA, petak, 29.05.2026.god."),
    "19/26": (7872, "slzdk-19-2026-bs.pdf", "2026-09-04", "Godina XXXI - Broj 19 ZENICA, petak, 04.09.2026.god."),
}

# Issues before 2019 draw č, Č, ž, Ž and đ in some fonts on other code points (as USK's issues before 2023,
# usk_education.WRONG_CODE_POINTS; here also the capital 'Ž' as 'Ţ': 'VAŢEĆIM', 'Ţalba').
WRONG_CODE_POINTS = ("ĉĈţŢĊ", "čČžŽđ")

# The running header of every page: "Broj 12 – strana 750 „SLUŽBENE NOVINE ZENIČKO-DOBOJSKOG KANTONA“ četvrtak
# 07.07.2022." (even pages) and "četvrtak 07.07.2022. „SLUŽBENE NOVINE …“ Broj 12 – strana 751" (odd pages); the
# masthead of the issue's first page ("Godina XXVII - Broj 12 ZENICA, četvrtak, 07.07.2022.god.").
HEADER = re.compile(r"SLU(Ž|Ţ)BENE\s+NOVINE\s+ZENI(Č|Ĉ)KO\s*[-–]?\s*DOBOJSKOG\s+KANTONA|^Godina [XVIL]+\s*[-–]\s*Broj \d+"
                    r"|^Broj \d+\s*[-–]\s*[Ss]trana \d+$")

# The paragraph-number pictures of 12/22 (PictureReader): SHA-256 (first 16 hex digits) of each picture's pixels and
# mask, and the number it shows. Each was read on a sheet of the pictures grouped by the number their order in the
# article gives (MH-175): all 96 show that number. A re-run checks that the issue still gives exactly these.
PICTURES = {
    "0c1899e572149d48": 1, "0d53523c8fe3416f": 1, "4051c67b6bc4712d": 1, "415e033642c12207": 1,
    "43c9615072b037d1": 1, "4d605bfd3f4ea38e": 1, "5a77ec8b290842c1": 1, "6e52a1705160ac53": 1,
    "6e7e7252c89695bf": 1, "6f2fda9a94a69c13": 1, "760ee6400da22efc": 1, "801c2943637ad90b": 1,
    "884ed4f5c305a40b": 1, "8fabc311c959821f": 1, "945e1c0361512d4f": 1, "b7bed4875de802cd": 1,
    "d31ddccf8ec6379f": 1, "f0273176064d9f1a": 1, "f24e8408c88d369f": 1, "fff115e98b677f2a": 1,
    "0b985f8d140a26d4": 2, "146694cae7b70d7d": 2, "146fd83e691f9440": 2, "1cba7fbe043475c1": 2,
    "351f74898bb997f1": 2, "35c694aed2d9fa2a": 2, "360f7af5dbac3258": 2, "3c94fb8048531719": 2,
    "50f29246c66ccec3": 2, "9381475b2b567e70": 2, "cb7c8b821bfb9801": 2, "d6e55e6193a11a72": 2,
    "db77d6bcf5e7f954": 2, "dd636c0ac11d0aec": 2, "f37c973e60b9e848": 2, "f45176bbe4cdc8ba": 2,
    "f8d20e8ff626166b": 2, "feab0501a6552933": 2,
    "05cd9fc251f8a7f0": 3, "14b168197504dcf4": 3, "188242546e08ad84": 3, "1c2c04429a517b35": 3,
    "43e4c225d2e45641": 3, "5931f761a80a54a8": 3, "66a0fefcc1ea9b58": 3, "674b359d035decb1": 3,
    "752cf79df48fc5dd": 3, "9575440a39089413": 3, "9eb2ac58f8676f0a": 3, "a36cd8b8398f226c": 3,
    "d41c4e97be132cf3": 3, "e8d5a9340112ffb9": 3,
    "19fd0729225edf50": 4, "20a1f01dbaa12396": 4, "23bbab77713a81fa": 4, "244cc8cf64f36db6": 4,
    "347b41307f6ace1d": 4, "363b7047aaf3bddf": 4, "39c6e27f3a79b6ea": 4, "3f6c1c1e028728fa": 4,
    "46bac199ca2f2f19": 4, "794548f10b02fa30": 4, "85e2823669b49a31": 4, "9d9d18e59befb759": 4,
    "abe81c0f7b5ad84f": 4, "b6339dc8fb5399c9": 4,
    "23381275c689caae": 5, "57686643986f4b62": 5, "6767f7f77d7ffdff": 5, "91ce687e6b79647d": 5,
    "b63229d8e9fc5cb0": 5, "d1efef913a145f20": 5, "dc201eab3b3e0594": 5, "df76b12638fb2dc3": 5,
    "ed93c9a1bcefbb60": 5,
    "2e253f9d80d62e31": 6, "46c28f78d630fed0": 6, "5e30b50986e8d022": 6, "68e5f3459770414a": 6,
    "a21f524a275a9fa2": 6, "a26c2671f86e2d65": 6, "b70c15d96ae2ef2b": 6, "ca49d52dce7a541e": 6,
    "d4a608547403d864": 6, "d93b6336c5c25e95": 6,
    "69461b58200e97ce": 7, "6b190e923fc21c93": 7, "85ebe277048fca04": 7, "970ac68eca1caf44": 7,
    "9f43d4cf3565b996": 7,
    "09d30a79e0c90186": 8, "12356c0d6f72dcb4": 8, "15ac30ec75e73f8c": 8, "8ead32e4d5be841c": 8,
    "cf1288990743b9c2": 8,
    "f115e6e1a4130108": 9,
}

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Zeničko-dobojskog kantona that the Government of the canton posts on "
    "zdk.ba ('Preuzimanja → Službene novine', " + LISTING + ": one PDF per issue and language edition, Bosnian and "
    "Croatian, from 1996; the files under /component/advlisting/?view=download&format=raw&fileId=N). The Bosnian edition "
    "is read; the Croatian edition of each issue used here carries the same text of the act. The Government's list "
    "of laws on zdk.ba ('Propisi → Zakoni i drugi propisi', and the Ministry of Education's 'Zakoni') posts only "
    "older versions (Zakon o visokom obrazovanju 6/09, Zakon o osnovnoj školi of 2004) and the secondary law 9/17.")

NOTES = {
    "zakon-o-osnovnoj-skoli": [
        "Čl. 120 repeals the earlier Zakon o osnovnoj školi ('broj: 5/04, 20/07, 9/11 i 4/14'); the law enters into "
        "force on the eighth day after its publication (čl. 121).",
        "Kept as printed: the two-letter items of čl. 3 st. (1) run 'ah)', 'aj)' (no 'ai)'); čl. 42 st. (1) and čl. 52 "
        "st. (4) end in '(CIPS).' and '(1).' printed on a line of their own (rejoined).",
        "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-65/14 of 24. 2. 2015 (26/15; Službene novine "
        "Zeničko-dobojskog kantona 3/15) found that the canton breached Usora's right to local self-government "
        "by not transferring to it powers in primary and secondary education, and gave three months to do so. It "
        "was given under the law this one replaced (5/04, 20/07) and strikes no provision.",
    ],
    "zakon-o-srednjoj-skoli": [
        "The law enters into force on the eighth day after its publication (čl. 177).",
        "Kept as printed: 'navede-nog' with a hyphen inside a line (čl. 167 st. (2), page 137 of the issue), and the "
        "last clause of čl. 141 st. (2) printed again as st. (3). The issue's text layer gives every printed line as a "
        "line of its own; items 'ab)' … and 'a.' … each on its line, and lines that start with a number continuing a "
        "citation ('člana' / '140. stav (2)'), are rejoined as printed (zdk_education.broken).",
        "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-65/14 of 24. 2. 2015 (26/15; Službene novine "
        "Zeničko-dobojskog kantona 3/15) found that the canton breached Usora's right to local self-government "
        "by not transferring to it powers in primary and secondary education, and gave three months to do so. It "
        "was given under the law this one replaced (5/04, 20/07) and strikes no provision.",
    ],
    "zakon-o-visokom-obrazovanju": [
        "Paragraph numbers: 12/22 prints the paragraph numbers of the law, '(1)' to '(9)', as small pictures (a "
        "picture bullet of the Word file the issue was made from: 96 distinct images of 31 × 26 pixels, drawn 415 "
        "times), not as text. The recipe reads each picture as a marker where the page draws it and numbers the "
        "markers in each article in order; every distinct picture always got the same number, and a sheet of the "
        "pictures grouped by that number showed each to print it (zdk_education.PICTURES). The amending laws print "
        "their paragraph numbers as text.",
        "Paragraphs printed with no number among numbered ones, or in an article of unnumbered paragraphs (each "
        "starting a line of its own after a line that ends a sentence), are paragraphs of their own: čl. 57 "
        "('Za direktora javne visoke škole …' after '(2)', so 'čl. 57 ¶3'), čl. 138 (two paragraphs).",
        "15/24 is the Assembly's authentic interpretation of čl. 54 tač. b) and čl. 56 st. (2) tač. d) (the "
        "rulebook on work, 'pravilnik o radu', is adopted by the governing board, not by the senate), effective "
        "from the day those provisions apply; it changes no text. 5/25 then added 'pravilnik o radu' to čl. 54 "
        "tač. b) and limited čl. 56 st. (2) tač. d) to the academic domain.",
        "5/25 čl. 9 st. 6 deletes words 'u stavu (3)' of čl. 62 and st. 7 words 'u stavu (5)', while st. 5 has "
        "already inserted new paragraphs (3) to (5) and st. 8 renumbers the former (3) to (5) only afterwards: read as "
        "the former paragraphs (3) and (5), which alone hold those words. St. 7 deletes 'rektora,' and 'direktora "
        "visoke škole' from 'Postupak razrješenja rektora, prorektora i direktora visoke škole uređuje se statutom': "
        "applied as written, the paragraph reads 'Postupak razrješenja prorektora i uređuje se statutom …' (now "
        "čl. 62 st. (6)).",
        "12/26 čl. 2 deletes čl. 62 st. (3) and (4) as 5/25 inserted them and renumbers (5) to (9) as (3) to (7); "
        "its čl. 1 replaces 'u članu 54. stav (1) tačka m)', čl. 54 having one unnumbered paragraph: item m) as "
        "5/25 inserted it. Čl. 63 is deleted by 12/26 čl. 4 ('Član 63. se briše.') without renumbering: kept empty "
        "under 'repealed'. 19/26 deletes čl. 60 st. (4) (as renumbered by 5/25: 'Prorektor može učestvovati u radu "
        "senata bez prava glasa') and renumbers (5) as (4).",
        "Čl. 158 repeals the earlier Zakon o visokom obrazovanju ('broj: 6/09, 9/13, 13/13, 4/15, 5/18, 04/19, 19/20 "
        "i 15/21'). 12/22, 5/25, 12/26 and 19/26 each enter into force on the eighth day after publication.",
    ],
}

_CHECK = (
    "Amendment check (2026-12-20): the Assembly's yearly chronological registers in Službene novine ZDK "
    "('Hronološki registar', on zdk.ba for 2004–2025; those of 2004, 2005, 2013 and 2014 have no text layer) were "
    "searched for every act on primary, secondary and higher education ('osnovn… škol', 'srednj… škol', 'visok… "
    "obrazovanj', 'odgoj', 'obrazovanj', also with the words run together across line breaks), and the text of every "
    "issue of 2026 on the site (1/26 to 29/26, mid-December 2026) for the laws' titles; the text of every issue of "
    "2017–2025 (195 issues) was searched for amending laws, authentic interpretations and judgments naming the three "
    "laws, which found only the acts applied here, amendments of the laws these replaced, and items of the "
    "Government's and Assembly's work programmes (4/19, 10/19, 4/20, 4/25). {found} Not checked: issues after 29/26.")
CHECKS = {
    "primary": _CHECK.format(found=(
        "The registers list this law (3/18, item 30, 'Z A K O N O OSNOVNOJ ŠKOLI') and no act amending it; the "
        "bylaws and decisions of 2026 cite it as 'broj: 3/18' (e.g. 1/26, 7/26, 14/26, 16/26, 17/26).")),
    "secondary": _CHECK.format(found=(
        "The registers list this law (9/17, item 268) and no act amending it; the bylaws and decisions of 2026 cite "
        "it as 'broj: 9/17' (e.g. 1/26, 7/26, 11/26, 14/26, 22/26).")),
    "higher": _CHECK.format(found=(
        "The registers list this law (12/22, item 316), the authentic interpretation 15/24 (item 667 in the issue; "
        "'Autentično tumačenje odredbi člana 54. tačka b) i člana 56. stav (2) tačka d)') and the amending law 5/25 "
        "(item 202); the issues of 2026 hold the amending laws 12/26 (item 471) and 19/26 (item 765). Bylaws of 2026 "
        "cite the law as '12/22, 15/24 - Autentično tumačenje, 5/25 i 12/26' and, after September, '…, 12/26 i "
        "19/26' (e.g. 15/26, 20/26, 22/26).")),
}

ACTS = {
    "zakon-o-osnovnoj-skoli": {
        "title": "Zakon o osnovnoj školi",
        "issue": "3/18", "item": "30.", "expected": 121,
        "translate": WRONG_CODE_POINTS,
        # line-end hyphens the act prints nowhere else inside a line (read on the page)
        "compounds": ("Zeničko-dobojskog", "administrativno-finansijskog", "didaktičko-metodičku", "normativno-pravne",
                      "odgojno-obrazovnih", "odgojno-obrazovnim", "pomoćno-tehničko"),
        # layout breaks inside a paragraph that rejoin keeps (article, end of the line, start of the next; read on
        # the page)
        "rejoin": (("čl. 42", "potvrdu o prebivalištu", "(CIPS)."), ("čl. 52", "opći uspjeh nedovoljan", "(1).")),
        "divided": ("aritme-tičke", "disciple-nskog", "dostoja-nstva", "izraža-vanja", "kompe-tencija",
                    "multikonfesio-nalna", "nekompe-tentnosti", "nepravilno-stima", "nepristra-snost", "obrazo-vana",
                    "prila-gođeni", "prilago-đenom", "progra-miranju", "savjeto-davno", "udru-živati", "zaposle-nih"),
        "amendments": [], "check": "primary",
    },
    "zakon-o-srednjoj-skoli": {
        "title": "Zakon o srednjoj školi",
        "issue": "9/17", "item": "268.", "expected": None,
        "compounds": ("Zeničko-dobojskog", "administrativno-finansijskog", "naučno-nastavne", "normativno-pravne",
                      "obrazovno-odgojnih", "pedagoško-psihološkim", "pomoćno-tehničko", "psihološko-pedagoškim"),
        "divided": ("defekto-lozi", "discipli-nskog", "djelo-kruga", "konku-rencije", "metodi-čku", "nadpro-sječne",
                    "nekompete-ntnosti", "neotklonje-nim", "nepristra-snost", "obilježa-vanje", "programi-ranju",
                    "prosvje-tnog", "sindika-tom", "skupo-vima", "sniža-vanje", "vaninsti-tucionalni"),
        "fixes": (("40- časovne", "40-časovne"),),   # čl. 112 st. (6) tač. b), '40-' at a line end (page 120)
        "amendments": [], "check": "secondary",
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "issue": "12/22", "item": "316.", "expected": 159, "pictures": True, "unnumbered_lines": True,
        "rejoin": (("čl. 28", "u tački a),", "b) i e)"),),
        "compounds": ("Zeničko-dobojskog", "ekspertsko-konsultantsku", "naučno-tehnološki", "radno-pravni"),
        # (issue, item number of the act in the issue)
        "amendments": [("15/24", "667."), ("5/25", "202."), ("12/26", "471."), ("19/26", "765.")],
        "interpretations": ("15/24",),
        "repealed": {"čl. 63": {"by": "12/26 čl. 4", "footnote": "Član 63. se briše."}},
        "check": "higher",
    },
}


NOTES.update({
    "zakon-o-predskolskom-odgoju-i-obrazovanju": [
        "The new law of 12/26 (Assembly, 51st session, 20. 5. 2026, Broj: 01-02-10262/26); čl. 86 repeals the earlier "
        "Zakon o predškolskom odgoju i obrazovanju ('broj: 7/10 i 8/12'); it enters into force on the eighth day after "
        "its publication (čl. 87).",
        "Kept as printed: čl. 3 lists its definitions a) to z), then aa) to an); item 'ab)' is printed with no space "
        "after its label ('ab)Vijeće roditelja'), on a line of its own. The layout step had joined it to item 'aa)', "
        "and item 'ae)', which begins page 1282, to item 'ad)': both split again (MH-744).",
    ],
    "zakon-o-obrazovanju-odraslih": [
        "The law of 5/14 (Assembly, 60th session, 13. 8. 2014, Broj: 01-02-16113/14); it enters into force on the "
        "eighth day after its publication and applies from 1. 4. 2015 (čl. 54).",
        "The issue prints no 'Član 1.': between the part title 'DIO I. OPĆE ODREDBE' and the article title '(Predmet "
        "Zakona)' its two lines are left blank (only spaces in the text layer); the first article is read as čl. 1, "
        "as čl. 2 follows it.",
        "13/18 (Zakon o izmjenama i dopunama, Assembly, 66th session, 17. 9. 2018, Broj: 01-02-14164/18; in force on "
        "the eighth day after publication, čl. 17) applied as written: čl. 1 deletes '(za javnu ustanovu);' with its "
        "semicolon from čl. 11 st. (2) tač. b); čl. 4 st. (2) deletes the full stop of čl. 16 st. (5) and adds words "
        "without one, and čl. 7 st. (1) quotes the new čl. 21 st. (1) without one; čl. 5 st. (1) puts "
        "'reprezentativna' after 'Komore' in the title of čl. 18 ('(Komore reprezentativna i udruženja "
        "poslodavaca)'), and čl. 13 after 'Obrtničke Komore Kantona' in čl. 39 tač. a) ('Obrtničke komore Kantona "
        "reprezentativna, udruženja poslodavaca'), where st. (1) and (2) of čl. 18 read 'reprezentativna udruženja "
        "poslodavaca'. Čl. 6 inserts 'Član 20.a' (čl. 20a); čl. 15 adds the part 'VIII.a OBUKA ODRASLIH S CILJEM "
        "ODGOVORA NA HITNE POTREBE TRŽIŠTA RADA' with čl. 42a to 42e.",
    ],
    "zakon-o-naucnoistrazivackoj-djelatnosti": [
        "The law of 11/17 (Assembly, 47th session, 20. 9. 2017, Broj: 01-02-12948/17); it enters into force on the "
        "eighth day after its publication. 16/22 (Zakon o izmjenama, Assembly, 48th session, 24. 8. 2022, Broj: "
        "01-02-12799/22; in force on the eighth day after publication, čl. 2) deletes from čl. 14 st. (1) the words "
        "on choosing the members among distinguished scientists under the FBiH Zakon o ministarskim, vladinim i drugim "
        "imenovanjima (the act prints 'broj 12/03' where 16/22 quotes 'broj: 12/03') and replaces čl. 14 st. (3) tač. "
        "b) (one member representing the Ministry instead of an innovator).",
        "The issue prints many word divisions inside a line ('dje-latnosti', 'tehnološ-kog', 'naučnoistraži-vačke'; a "
        "hyphen of the source file kept where the gazette set the line anew): joined (the list "
        "'inline_divided' in the recipe, each read on the page); the compounds it prints with a hyphen "
        "('naučno-istraživački', beside 'naučnoistraživački' in the title, 'istraživačko-razvojni', "
        "'društveno-ekonomski') are kept.",
    ],
})
_CHECK2 = (
    "Amendment check (2026-12-21, MH-744): the Assembly's yearly chronological registers on zdk.ba ('Hronološki "
    "registar', 2007–2025 with a text layer except 2013 and 2014) were searched for every law whose title names "
    "preschool education, adult education or scientific research ('predškol', 'odrasl', 'naučnoistraž', "
    "'istraživačk', the words also run together across line breaks), and the text of every issue of 2013, 2014 and "
    "2026 (to 29/26) for those titles and for citations of the laws. {found} Not checked: issues after 29/26.")
CHECKS.update({
    "preschool": _CHECK2.format(found=(
        "The registers list the earlier law (7/10, item 7) and its Zakon o izmjenama i dopuni (8/12, item 9) and no "
        "other act; issue 12/26 holds this law (item 473), whose čl. 86 repeals the earlier one, and no later issue "
        "to 29/26 amends it (the Government's work programme 5/26 lists it as planned; 6/26 still cites '7/10 i "
        "8/12').")),
    "adult": _CHECK2.format(found=(
        "The law is in issue 5/14 (item 376; the work programmes 2/13 and 2/14 list it as planned), the register "
        "2018 lists the Zakon o izmjenama i dopunama 13/18 (item 346), and no other register or issue an act amending "
        "it; the issues of 2015–2025 were also searched for citations of the law.")),
    "research": _CHECK2.format(found=(
        "The registers list this law (11/17, item 336) and the Zakon o izmjenama 16/22 (item 458) and no other act; "
        "the decisions of 2026 cite the law as 'broj: 11/17 i 16/22' (19/26, 22/26).")),
})


ACTS.update({
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Zakon o predškolskom odgoju i obrazovanju",
        "issue": "12/26", "item": "473.", "expected": 87,
        "compounds": ("Zeničko-dobojskog", "Zeničko-dobojskom", "administrativno-finansijsko", "odgojno-obrazovnim",
                      "pedagoško-metodičke", "socio-emocionalnog"),
        "divided": (),
        "breaks": (("čl. 3", "u predškolskoj ustanovi.", "ab)Vijeće roditelja"), ("čl. 3", "radne sedmice.", "ae) Godišnji")),
        "amendments": [], "check": "preschool",
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "issue": "5/14", "item": "376.", "expected": None,
        "translate": WRONG_CODE_POINTS,
        # 5/14 prints no 'Član 1.': the two lines between the part title and the article title are left blank
        # (spaces only); the article heading is supplied before its title
        "insert": (("DIO I. OPĆE ODREDBE", "Član 1."),), "signature_above": ("ZAMJENIK",),
        "compounds": ("Zeničko-dobojskog", "dopisno-konsultativnom", "savjetodavno-instruktivnu"),
        "divided": ("Jedin-stvenog", "dokvali-fikaciji", "informal-nom", "isprav-ama", "komuni-kacionih",
                    "konti-nuiranog", "obezbje-đenje", "organi-zirane", "potvrđi-vanje", "pretho-dnih",
                    "profesiona-lne", "raspisi-vanja", "razumije-vanjem", "ugovo-rom", "utvrđi-vanje", "zapo-slene",
                    "završe-tkom"),
        "amendments": [("13/18", "346.")], "divides": ("13/18",), "check": "adult",
    },
    "zakon-o-naucnoistrazivackoj-djelatnosti": {
        "title": "Zakon o naučnoistraživačkoj djelatnosti",
        "issue": "11/17", "item": "336.", "expected": None,
        "translate": WRONG_CODE_POINTS,
        "compounds": ("Zeničko-dobojskog",),
        "divided": ("inova-cionog", "medi-cinskih", "obave-zan", "objavlji-vanjem", "obezbje-đivanje", "obezbje-đuje",
                    "poten-cijala"),
        # word divisions the issue prints inside a line (read on the page; the act prints each word joined elsewhere
        # or it is no compound); the compounds printed so (naučno-istraživački, istraživačko-razvojni,
        # društveno-ekonomski, odgojno-obrazovni, Zeničko-dobojski) are kept
        "inline_divided": (
            "Pravilni-kom", "Strate-gijom", "aka-ta", "dje-latnosti", "falsifika-ta", "ime-novanja", "insti-tuta",
            "interdisci-plinarnih", "ispunje-nosti", "istraži-vačkih", "izbo-rom", "izvo-đenjem", "kandi-data",
            "međuna-rodnog", "nad-zorne", "naj-manje", "nau-ke", "naučnoistra-živačke", "naučnoistra-živački",
            "naučnoistra-živačkoj", "naučnoistraži-vačke", "naučnoistraži-vačkim", "naučnoistraživač-kog",
            "obrazova-nja", "odgojno-obrazov-nim", "odgovara-juću", "odgovaraju-ću", "općeprih-vaćeni", "ostva-renih",
            "paten-tnom", "podrža-vati", "postu-pak", "prepo-ruke", "pro-vedu", "registro-vane", "sjed-nici",
            "spozna-jama", "sta-tutom", "teh-nološkog", "tehnolo-gije", "tehnološ-kog", "univerzi-teta",
            "usklađi-vanja", "usta-nove", "ustano-va", "usva-janje", "visoko-školske", "zako-nom", "zani-manja"),
        "amendments": [("16/22", "458.")], "check": "research",
    },
})



NOTES.update({
    "zakon-o-javnoj-ustanovi-univerzitet-u-zenici": [
        "The base is the consolidated text (Prečišćeni tekst) that the Legislative Commission (Zakonodavno-pravna "
        "komisija) of the Assembly established at its 51st session on 16. 1. 2018 (Broj: 01-02-494-1/18) under čl. 2 of "
        "the amending law 13/17, of the Zakon o Javnoj ustanovi Univerzitet u Zenici 6/05 and the amending laws 11/06, "
        "6/09, 10/11, 16/11, 15/12, 13/13, 6/16, 9/17 and 13/17 ('u kojima su označeni dani stupanja na snagu tih "
        "zakona': the consolidation names no date of its own); it keeps the original's numbering with the inserted "
        "articles 17a, 19a, 19b and 21a to 21i, and its čl. 31 is the original's entry into force ('osmog dana od dana "
        "objavljivanja'). The consolidated provisions keep the wording of the law that wrote them: čl. 21b, 21e ('od "
        "dana stupanja na snagu ovog zakona') and čl. 27 to 30 speak of 'ovaj zakon' without saying which law's entry "
        "into force is meant.",
        "10/18 (Zakon o dopuni, Assembly, 61st session, 28. 6. 2018, Broj: 01-02-10665/18; published 13. 7. 2018, in force "
        "on the eighth day after publication, its čl. 2) inserts čl. 6a (the public health institutions that are the "
        "Medical Faculty's teaching base); its paragraphs are unnumbered, and st. 2 and 3 cite 'stava (1)'. 13/21 (Zakon "
        "o izmjeni i dopuni, Assembly, 36th session, 30. 7. 2021, Broj: 01-02-10709/21; published 18. 8. 2021, in force "
        "on the eighth day after publication, its čl. 3) replaces čl. 11 (associated members and members with special "
        "status) and inserts čl. 11a (the Islamski pedagoški fakultet as a member with special status); the titles "
        "'(Izmjena člana 11.)' and '(Novi član 11a.)' are the amending articles' own, not the law's.",
        "12/26 (Zakon o izmjenama i dopuni, item 472, Assembly, 51st session, 20. 5. 2026, Broj: 01-02-10261/26; published "
        "29. 5. 2026, in force on the eighth day after publication, its čl. 12) replaces the first item of čl. 6, adds čl. "
        "17 st. 5, replaces čl. 17a, 19 st. 2, 19a, 19b, 20 and 24, and deletes čl. 18 ('Član 18. se briše.') without "
        "renumbering: kept empty under 'repealed'. Its čl. 10 (the University must align its Statute and other general "
        "acts within three months of 12/26's entry into force) and čl. 11 (a new consolidated text) are provisions of the "
        "amending law only, not applied; no new consolidated text was found to 29/26. It prints its list bullets as a "
        "Symbol glyph (U+F0B7), written '•'.",
        "List items: 1/18 prints every list item after a picture bullet (a Word picture bullet: a 2 × 2 pixel image "
        "whose 76 × 102 soft mask is a round dot, drawn 162 times on the act's pages), with no character in the text "
        "layer; the recipe reads each as a marker (zdk_education.PictureReader) and writes it '•' (as the 2/18 bullets "
        "of the police law, MH-179). 15/12 cites such an item as 'alineja' ('u članu 6., stav 1. alineja 3.').",
        "Paragraphs: the law numbers no paragraph and cites them by position ('iz stava 1. ovog člana', čl. 9, 27); "
        "each entry is one paragraph as the issue prints it (a first line indented), the list items joined to the "
        "paragraph that introduces them. Čl. 2 and 9 print the quoted name and the seal's text as paragraphs of their "
        "own ('„Javna ustanova Univerzitet u Zenici -Universitas studiorum Zenicaensis“.'), so the seal's text that čl. 9 "
        "st. 5 cites as 'stava 1.' is in st. 2. Articles the amending laws inserted are printed 'Član 17.a', 'Član "
        "19.b', 'Član 21.c' …: read as čl. 17a, 19b, 21c.",
        "Kept as printed: čl. 12 'Ostalo obrazovanje i podučavanje;d.n.;'; čl. 21d 'izabaran'; čl. 21e the item ending 'u zemlji i inostranstvu:' with a "
        "colon; čl. 21g '(redovni profesor vanredni profesor, docent)'; čl. 21h 'za svoj rad odgovora rektoru'; "
        "čl. 11a (13/21) 'sa ostalim organizacionim jedinicima'; čl. 5 'Javna ustanova Pedagoški fakultet' (the "
        "former faculty, which 15/12 renamed 'Filozofski' in čl. 6) and its registration dates.",
    ],
})
CHECKS.update({
    "university": (
        "Amendment check (2026-12-21, MH-745): the Assembly's yearly chronological registers on zdk.ba ('Hronološki "
        "registar', 2007–2025 with a text layer except 2013 and 2014; those of 2004 and 2005 are scans, 2006 is not "
        "posted) were searched for every law whose title names the University ('UNIVERZITET', 'JU Univerzitet', the "
        "words also run together across line breaks), and the text of every issue of 2017–2026 (to 29/26) for the "
        "law's title and for the gazette numbers later acts cite it with. {found} Not checked: issues after 29/26.").format(found=(
            "The registers list the amending laws 6/09, 10/11, 16/11, 15/12, 6/16, 9/17 and 13/17, the consolidated text "
            "1/18 (item 4), and after it 10/18 (item 206) and 13/21 (item 372), and none in 2022–2025; issue 12/26 holds the "
            "amending law of 2026 (item 472). Later acts cite the law as '1/18 i 10/18' (18/19 to 23/20) and '1/18 - "
            "Prečišćeni tekst, 10/18, 13/21 i 12/26' (17/26, 21/26).")),
})


# MH-745: the University of Zenica's founding law, in the official consolidated text 1/18 with the two later amending
# laws applied
ACTS.update({
    "zakon-o-javnoj-ustanovi-univerzitet-u-zenici": {
        "title": "Zakon o Javnoj ustanovi Univerzitet u Zenici",
        "issue": "1/18", "item": "4.", "expected": None, "issue_label": " – prečišćeni tekst",
        "translate": WRONG_CODE_POINTS,
        # the list bullet of 1/18 (PictureReader): SHA-256 prefix of the picture's pixels and soft mask (a round dot,
        # read on the mask printed as text, MH-745)
        "bullets": {"947956fa64d3f518": "•"},
        "unnumbered_lines": True, "letter_after_dot": True,
        "starts": ("I OPĆE ODREDBE",),
        # line-end hyphens of compounds the act prints nowhere else inside a line ('naučno-nastavno', '-nastavnom' are
        # printed with their hyphen inside lines)
        "compounds": ("Zeničko-dobojskog", "naučno-nastavna", "naučno-nastavnog"),
        "divided": (),
        "amendments": [("10/18", "206."), ("13/21", "372."), ("12/26", "472.")],
        "repealed": {"čl. 18": {"by": "12/26 čl. 4", "footnote": "Član 18. se briše."}},
        "hyphen_forms": ("10/18",),
        "source_note": SOURCE_NOTE.split(" The Bosnian edition is read;")[0].rstrip() + (
            " The Bosnian edition is read; the Croatian edition of each issue, in Croatian wording, was not compared."),
        "check": "university", "meta": {"paragraphs_by_position": True},
        "base": (
            "Not an official consolidated text as a whole: the base is the consolidated text (Prečišćeni tekst) the "
            "Legislative Commission (Zakonodavno-pravna komisija) of the Assembly of Zeničko-dobojski kanton established "
            "on 16.01.2018 under čl. 2 of the amending law 13/17, of the law 6/05 and the amending laws 11/06, 6/09, "
            "10/11, 16/11, 15/12, 13/13, 6/16, 9/17 and 13/17, published in 1/18 (" + ISSUES["1/18"][3] + "), item 4; "
            "the amending laws 10/18, 13/21 and 12/26 were applied by scripts/corpus/amend.py from "
            "scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-javnoj-ustanovi-univerzitet-u-zenici.json, each "
            "edit checked against the amending act's text in its issue (every inserted text found word for word)."),
    },
})


def picture_hash(xobject) -> str:
    data = xobject.get_data()
    if "/SMask" in xobject:
        data += xobject["/SMask"].get_object().get_data()
    return hashlib.sha256(data).hexdigest()[:16]


class PictureReader(pdf_text.PageReader):
    """pdf_text.PageReader that reads each small picture (a paragraph number drawn as an image, 12/22) as the text
    '#k#', k the picture's index in `pictures` (by the SHA-256 of its pixels and mask), placed where the page draws
    it, in the font of the text that follows it."""

    def __init__(self, reader, pictures: dict):
        super().__init__(reader, None, True)
        self.pictures = pictures

    def page(self, page):
        self.pieces = []
        contents = page.get_contents()
        if contents is None:
            return self.pieces
        resources = page.get("/Resources").get_object()
        xobjects = (resources.get("/XObject") or {})
        operations = list(contents.operations)
        out, stack, ctm = [], [], pdf_text.IDENTITY
        for i, (operands, op) in enumerate(operations):
            if op == b"q":
                stack.append(ctm)
            elif op == b"Q":
                ctm = stack.pop() if stack else ctm
            elif op == b"cm":
                ctm = pdf_text.mult(tuple(float(x) for x in operands), ctm)
            elif op == b"Do" and operands[0] in xobjects:
                xobject = xobjects[operands[0]].get_object()
                if (xobject.get("/Subtype") == "/Image" and xobject.get("/Width", 999) < 80
                        and xobject.get("/Height", 999) < 60):
                    k = self.pictures.setdefault(picture_hash(xobject), len(self.pictures))
                    font = next((operations[j][0][0] for j in range(i + 1, len(operations))
                                 if operations[j][1] == b"Tf"), None)
                    e, f, d = ctm[4], ctm[5], ctm[3]
                    out += [([], b"BT"), ([NameObject(font), FloatObject(9.96)], b"Tf"),
                            ([FloatObject(1), FloatObject(0), FloatObject(0), FloatObject(1), FloatObject(e),
                              FloatObject(f + 0.25 * d)], b"Tm"),
                            ([ByteStringObject(b"#%d#" % k)], b"Tj"), ([], b"ET")]
                    continue
            out.append((operands, op))
        self.run(out, resources, pdf_text.IDENTITY, 0)
        return self.pieces


def page_lines(raw: bytes, pictures: dict | None, translate) -> list:
    """The issue's pages as pdf_text.page_lines gives them (with picture markers where `pictures` is a dict), the
    wrong code points corrected and the running header dropped."""
    if pictures is None:
        pages = pdf_text.page_lines(raw, skip_white=True)
    else:
        reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
        interpreter = PictureReader(reader, pictures)
        pages = []
        for page in reader.pages:
            box = page.mediabox
            pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(interpreter.page(page))))
    pages = usk.translated(pages, translate)
    out = []
    for bottom, top, lines in pages:
        # 9/17 also draws the page's number once more on a line of its own, low on the page ('1305' at y = 158 on
        # strana 1305), read before the text: dropped with the header
        number = next((m.group(1) for line in lines for m in [re.search(r"[Ss]trana (\d+)", line.text)]
                       if m and HEADER.search(line.text)), None)
        out.append((bottom, top, [line for line in lines if not HEADER.search(line.text) and line.text != number]))
    return out


def raw_name(number: str) -> str:
    return ISSUES[number][1]


def issue_url(number: str) -> str:
    return SITE + str(ISSUES[number][0])


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    return usk.fetch(issue_url(number), folder / "raw" / raw_name(number), offline)


def issue_text(raw: bytes, act: dict, pictures: dict | None):
    pages = page_lines(raw, pictures, act.get("translate"))
    return usk.joined_lines(pages)


# usk_education.broken, which rejoin uses, joins a line that starts in lower case to the line before unless it is a
# list item "a)" or "aa)"; these acts also print items with two different letters ("ab)", "ac)", primary čl. 3 and 117,
# secondary čl. 3 and 173) and items "a.", "b." (secondary čl. 150), each on a line of its own. And it leaves apart a
# line that starts with a number and a full stop ("140. ovog Zakona", "17. godine života") as a list item, where the
# line before ends inside a citation or a phrase: such a line continues it.
_usk_broken = usk.broken
CONTINUED_NUMBER = re.compile(r"(\bčlan(a|om|u|ovima|ova)|\bčl\.|\bstav(a|om|u)?|\btačk[aeiu]|\bod|\bdo|\bi|\bsa|"
                              r"\bnavršene|,)$")


def broken(a: str, b: str) -> bool:
    if re.match(r"^[a-zčćđšž]{2}\)\s", b) or re.match(r"^[a-h]\.\s", b):
        return False
    if re.match(r"^\d+\.\s", b) and CONTINUED_NUMBER.search(a):
        return True
    return _usk_broken(a, b)


usk.broken = broken

TITLES = ("ZAKON", "Z A K O N", "ZAKON O SREDNJOJ ŠKOLI", "ZAKON O VISOKOM OBRAZOVANJU", "ZAKON O PREDŠKOLSKOM ODGOJU I",
          "ZAKON O OBRAZOVANJU ODRASLIH")
SIGNATURE = re.compile(r"^Broj:")


def cut(lines: list[str], act: dict) -> list[str]:
    """The act from its title (the first title line after its item number) to the line before its signature."""
    item = lines.index(act["item"])
    start = next(i for i in range(item, len(lines)) if lines[i] in TITLES)
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
    # 5/14 prints the signatory's title 'ZAMJENIK' (of 'ZAMJENIK PREDSJEDAVAJUĆEG') on the line above 'Broj:'
    if lines[end - 1] in act.get("signature_above", ()):
        end -= 1
    return lines[start:end]


WORD = r"[^\W\d_]+"


def resolve_hyphens(lines: list[str], hyphens: list[tuple[str, str]], act: dict) -> tuple[list[str], dict]:
    """Decides each hyphen at a line end that join() kept (usk_education.join keeps them all): a compound the act
    also prints with its hyphen inside a line (more often than it breaks it at a line end) keeps it; a word the act
    also prints joined inside a line loses it; the rest must be in the act's "compounds" (kept) or "divided"
    (dropped) lists, read on the page. Returns the lines and the decisions."""
    text = "\n".join(lines)
    breaks: dict[tuple[str, str], int] = {}
    for a, b in hyphens:
        if a.startswith("REPEATED "):
            raise SystemExit(f"{act['title']}: a hyphen repeated at the start of a line: {a[9:]}-{b}")
        head, tail = re.search(WORD + "$", a), re.match(WORD, b)
        if head and tail and re.search(r"(?<!\S)" + re.escape(f"{a}-{b}"), text):   # the fragment as a whole token (MH-179)
            breaks[(head.group(0), tail.group(0))] = breaks.get((head.group(0), tail.group(0)), 0) + 1
    decided = {"compound (printed inside a line)": [], "divided (joined word inside a line)": [],
               "compound (listed)": [], "divided (listed)": []}
    compounds, divided = set(act.get("compounds", ())), set(act.get("divided", ()))
    unused = compounds | divided
    for (a, b), n in sorted(breaks.items()):
        word = f"{a}-{b}"
        unused.discard(word)
        printed = len(re.findall(r"(?<![^\W\d_])" + re.escape(word) + r"(?![^\W\d_])", text))
        joined = len(re.findall(r"(?<![^\W\d_])" + re.escape(a + b) + r"(?![^\W\d_])", text))
        if word in compounds:
            decided["compound (listed)"].append(word)
        elif word in divided:
            decided["divided (listed)"].append(word)
        elif printed > n:
            decided["compound (printed inside a line)"].append(word)
        elif joined:
            decided["divided (joined word inside a line)"].append(word)
        else:
            raise SystemExit(f"{act['title']}: undecided line-end hyphen {word!r}: add it to compounds or divided")
        if word in compounds and word in divided:
            raise SystemExit(f"{act['title']}: {word!r} listed as compound and as divided")
    if unused:
        raise SystemExit(f"{act['title']}: listed hyphens not found at a line end: {sorted(unused)}")
    drop = {tuple(w.split("-", 1)) for k, words in decided.items() if k.startswith("divided") for w in words}
    out = []
    for line in lines:
        for a, b in drop:
            line = re.sub(r"(?<![^\W\d_])" + re.escape(f"{a}-{b}") + r"(?![^\W\d_])", a + b, line)
        out.append(line)
    return out, decided


MARKER = re.compile(r"#(\d+)#")


def number_pictures(articles: list[dict]) -> dict:
    """The picture markers ('#k#', PictureReader) at the start of paragraphs become the paragraph numbers "(1)",
    "(2)", … of each article in their order. Every distinct picture must stand for one number only, and a marker
    must start a paragraph. Returns {picture index: number}."""
    meaning: dict[int, int] = {}
    for a in articles:
        n = 0
        paragraphs = []
        pieces = []   # split_articles leaves a line that starts with a marker inside the paragraph before
        for p in a["paragraphs"]:
            pieces += [q.lstrip("\n") for q in re.split(r"\n(?=#\d+#)", p)]
        for p in pieces:
            m = MARKER.match(p)
            if m:
                n += 1
                k = int(m.group(1))
                if meaning.setdefault(k, n) != n:
                    raise SystemExit(f"{a['article']}: picture {k} read as ({meaning[k]}) and as ({n})")
                p = f"({n}) " + p[m.end():].lstrip()
            if MARKER.search(p):
                raise SystemExit(f"{a['article']}: a picture inside a paragraph: {p[:80]!r}")
            paragraphs.append(p)
        a["paragraphs"] = paragraphs
    return meaning


def split_markers(lines: list[str]) -> list[str]:
    """A picture marker that rejoin left at the end of the line before, or on a line of its own, starts the line of
    its paragraph."""
    out: list[str] = []
    for line in lines:
        parts = [p.strip() for p in re.split(r"(?=#\d+#)", line) if p.strip()]
        for part in parts:
            if out and MARKER.fullmatch(out[-1]):
                out[-1] += " " + part
            else:
                out.append(part)
    return out


def split_headings(articles: list[dict]) -> list[str]:
    """An article title printed over two lines ('(Obaveze nakon prestanka rada visokoškolske' / 'ustanove)', 12/22
    čl. 29 and 87) that rejoin joined to the article's text becomes the article's heading."""
    moved = []
    for a in articles:
        if "heading" in a or not a["paragraphs"]:
            continue
        m = re.match(r"^(\([^()]+\)) (?=[A-ZČĆŽŠĐ])", a["paragraphs"][0])
        if m:
            a["heading"] = m.group(1)
            a["paragraphs"][0] = a["paragraphs"][0][m.end():]
            moved.append(a["article"])
    # the heading goes before the paragraphs, as split_articles writes it
    for a in articles:
        if a["article"] in moved:
            paragraphs = a.pop("paragraphs")
            a["paragraphs"] = paragraphs
    return moved


ITEM_LINE = re.compile(r"^([a-zčćđšž]{1,2}\)|\d+\)|\d+\.|[a-z]\.|[-–•])\s")


def split_unnumbered(articles: list[dict]) -> list[str]:
    """12/22 prints some paragraphs with no number (no picture) after numbered ones (čl. 57: 'Za direktora javne
    visoke škole …' after "(2)") or in an article of unnumbered paragraphs (čl. 138): each starts a line of its own,
    the line before ending a sentence, and is a paragraph of its own (coverage: 'čl. 57 ¶3'). split_articles leaves
    such a line in the paragraph before, like a list item; here every line that is not a list item becomes an entry
    of its own. Returns the articles changed."""
    changed = []
    for a in articles:
        paragraphs = []
        for p in a["paragraphs"]:
            lines = p.split("\n")
            current = [lines[0]]
            for line in lines[1:]:
                if ITEM_LINE.match(line):
                    current.append(line)
                else:
                    paragraphs.append("\n".join(current))
                    current = [line]
            paragraphs.append("\n".join(current))
        if paragraphs != a["paragraphs"]:
            changed.append(a["article"])
        a["paragraphs"] = paragraphs
    return changed


def check_words(lines: list[str], articles: list[dict], act: dict) -> None:
    """Every word of the cut text is in the articles, in order (ids, titles, headings and paragraphs)."""
    def words(text):
        return re.findall(r"[^\W_]+", text.replace("Član", " ").replace("Ĉlan", " "))
    starts = ("DIO ", "Član ", "Ĉlan ") + tuple(act.get("starts", ()))
    first = next(i for i, line in enumerate(lines) if line.startswith(starts))   # after the title
    expected = [w for w in words(" ".join(lines[first:])) if not MARKER.fullmatch(f"#{w}#")]
    got = []
    seen_parts: list[str] = []
    for a in articles:
        part = a.get("part", "")
        for title in part.split(" / "):
            if title and title not in seen_parts:
                seen_parts.append(title)
                got += words(title)
        if a.get("section"):
            got += words(a["section"])
        got += words(a["article"].replace("čl.", ""))
        got += words(a.get("heading", ""))
        for p in a["paragraphs"]:
            got += words(p)
    if [w for w in expected if not w.isdigit()] != [w for w in got if not w.isdigit()]:
        import difflib
        exp = [w for w in expected if not w.isdigit()]
        gt = [w for w in got if not w.isdigit()]
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(a=exp, b=gt, autojunk=False).get_opcodes():
            if tag != "equal":
                print(tag, exp[max(0, i1 - 3):i2 + 3], gt[max(0, j1 - 3):j2 + 3], file=sys.stderr)
        raise SystemExit(f"{act['title']}: the articles do not hold the cut text word for word")


# 1/18 prints the articles the amending laws inserted as 'Član 17.a', 'Član 19.b', 'Član 21.c' (fetch_act.ARTICLE
# reads 'Član 17a.'): the heading line is read as 'Član 17a.' (the article's id is ours, the words are the same)
LETTER_AFTER_DOT = re.compile(r"^(Član )(\d+)\.([a-z])$")


def bullet_lines(lines: list[str], pictures: dict, bullets: dict) -> list[str]:
    """1/18 prints its list items after a picture bullet (a Word picture bullet: a 2 × 2 pixel image whose soft mask is
    a round dot), with no character in the text layer; PictureReader reads it as a marker line '#k#' before the item.
    Each such marker of a picture in `bullets` ({SHA-256 prefix: character}) becomes that character and a space at
    the start of the next line."""
    marks = {f"#{k}#": bullets[h] for h, k in pictures.items() if h in bullets}
    if len(marks) != len(bullets):
        raise SystemExit(f"bullet pictures not found in the issue: {sorted(set(bullets) - set(pictures))}")
    out: list[str] = []
    pending = None
    for line in lines:
        if line in marks:
            if pending:
                raise SystemExit("two bullets with no item between them")
            pending = marks[line]
            continue
        out.append(f"{pending} {line}" if pending else line)
        pending = None
    return out


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    pictures = {} if act.get("pictures") or act.get("bullets") else None
    lines, hyphens = issue_text(raw, act, pictures)
    if act.get("bullets"):
        lines = bullet_lines(lines, pictures, act["bullets"])
        pictures = None
    lines = cut(lines, act)
    if act.get("bullets") and any(MARKER.search(line) for line in lines):
        raise SystemExit(f"{act['title']}: a picture other than the list bullet in the act")
    if act.get("letter_after_dot"):
        lines = [LETTER_AFTER_DOT.sub(r"\1\2\3.", line) for line in lines]
    for after, line in act.get("insert", ()):
        if lines.count(after) != 1:
            raise SystemExit(f"{act['title']}: {after!r} not found once")
        k = lines.index(after)
        lines.insert(k + 1, line)
    lines, dropped, joined = usk.rejoin(lines, hyphens)
    lines, decided = resolve_hyphens(lines, hyphens, act)
    # a compound broken after its hyphen behind a digit ('40-' / 'časovne'), which join() takes for two words:
    # (as joined, as printed), each found once
    for wrong, right in act.get("fixes", ()):
        if sum(line.count(wrong) for line in lines) != 1:
            raise SystemExit(f"{act['title']}: {wrong!r} not found once")
        lines = [line.replace(wrong, right) for line in lines]
        joined.append(f"{wrong!r} read as {right!r}")
    # word divisions printed inside a line (a hyphen of the source file kept where the gazette set the line anew,
    # 11/17): each joined wherever it occurs as a whole token, and each must occur (read on the page)
    for word in act.get("inline_divided", ()):
        pattern = re.compile(r"(?<![^\W\d_])" + re.escape(word) + r"(?![^\W\d_])")
        if not any(pattern.search(line) for line in lines):
            raise SystemExit(f"{act['title']}: inline division {word!r} not found")
        lines = [pattern.sub(word.replace("-", "", 1) if word.count("-") == 1 else word.rsplit("-", 1)[0]
                             + word.rsplit("-", 1)[1], line) for line in lines]
        joined.append(f"{word!r} read as one word")
        # a line-end break of the same word was decided before the inline join: it is a division too
        for kind in ("compound (printed inside a line)", "compound (listed)"):
            if word in decided[kind]:
                decided[kind].remove(word)
                decided["divided (joined word inside a line)"].append(word)
    if pictures is not None:
        lines = split_markers(lines)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    meaning = number_pictures(articles) if pictures is not None else {}
    meaning = {h: meaning[k] for h, k in (pictures or {}).items() if k in meaning}
    headings = split_headings(articles)
    unnumbered = split_unnumbered(articles) if act.get("unnumbered_lines") else []
    for article, a_end, b_start in act.get("rejoin", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{a_end}\n{b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r} in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{a_end}\n{b_start}", f"{a_end} {b_start}")
        joined.append(f"{article}: {a_end!r} / {b_start!r}")
    # the reverse: a list item the layout step joined to the item before across a page break (12/26 čl. 3 'ae)',
    # first line of page 1282): (article, end of the item before, start of the item)
    for article, a_end, b_start in act.get("breaks", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{a_end} {b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no {a_end!r} {b_start!r} in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{a_end} {b_start}", f"{a_end}\n{b_start}")
        joined.append(f"{article}: {a_end!r} / {b_start!r} split again (a new item)")
    check_words(lines, articles, act)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"joined": joined, "hyphens": decided, "pictures": meaning, "headings": headings,
                      "unnumbered": unnumbered}


def amending_text(raw: bytes, item: str, number: str = "", divides: bool = False) -> str:
    """The amending act (or authentic interpretation) in its issue, from its item number to its signature
    ('Broj:'), whitespace collapsed. Issues before 2019 (13/18) get their wrong code points corrected."""
    translate = WRONG_CODE_POINTS if number and int(number.split("/")[1]) < 19 else None
    lines, hyphens = usk.joined_lines(page_lines(raw, None, translate))
    start = lines.index(item)
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
    body, _, _ = usk.rejoin(lines[start:end], hyphens)
    text = " ".join(" ".join(body).split())
    # 13/18 divides words at line ends ('pro-' / 'grami'; the act's "divides"): a line-end hyphen is kept only where
    # the issue prints the same compound with its hyphen inside a line too, otherwise the word is joined (a wrong join
    # makes an edit's check fail, it cannot pass one wrongly)
    for a, b in set(hyphens) if divides else ():
        head, tail = re.search(WORD + "$", a), re.match(WORD, b)
        if not (head and tail):
            continue
        word = f"{head.group(0)}-{tail.group(0)}"
        pattern = re.compile(r"(?<![^\W\d_])" + re.escape(word) + r"(?![^\W\d_])")
        if len(pattern.findall(text)) <= sum(1 for x, y in hyphens if (x, y) == (a, b)):
            text = pattern.sub(head.group(0) + tail.group(0), text)
    return text


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    if act.get("pictures") and report["pictures"] != PICTURES:
        raise SystemExit(f"{slug}: the paragraph-number pictures differ from PICTURES (read the sheet again)")
    texts = {number: amending_text(fetch(number, folder, offline), item, number, number in act.get("divides", ()))
             for number, item in act["amendments"]}
    # an amending act that divides one word at a line end and breaks compounds after their hyphen at others (10/18:
    # 'naučno-' / 'istraživačke', 'Zeničko-' / 'dobojskog'): its text with the line-end hyphens kept and with the
    # divisions joined, so that each inserted paragraph is found word for word in one of them (MH-745)
    if act.get("bullets"):   # 12/26 prints its list bullets as a Symbol glyph (U+F0B7)
        texts = {number: text.replace("\uf0b7", "•") for number, text in texts.items()}
    for number, item in act["amendments"]:
        if number in act.get("hyphen_forms", ()):
            raw_number = fetch(number, folder, offline)
            texts[number] = (amending_text(raw_number, item, number) + " ||| "
                             + amending_text(raw_number, item, number, True))
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    for article, record in act.get("repealed", {}).items():
        a = next(a for a in articles if a["article"] == article)
        if a["paragraphs"]:
            raise SystemExit(f"{slug}: {article} is recorded as repealed but has text")
        number = record["by"].split()[0]
        if record["footnote"] not in texts[number]:
            raise SystemExit(f"{slug}: the footnote of {article} is not in the text of {number}")
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"hyphens {[(k, len(v)) for k, v in report['hyphens'].items()]}; pictures {len(report['pictures'])}; "
          f"{len(log)} edits")
    numbers = [act["issue"] + act.get("issue_label", "")] + [n + (" – autentično tumačenje" if n in act.get("interpretations", ()) else "")
                                for n, _ in act["amendments"]]
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    dropped = sorted(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]))
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [issue_url(act["issue"])] + [issue_url(n) for n, _ in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            act.get("base") or (f"No consolidated text: the base is the law as the Assembly of Zeničko-dobojski kanton adopted it and "
             f"published it in {act['issue']} ({issue[3]}), item {act['item'].rstrip('.')}; the later acts were applied "
             f"by scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit checked "
             "against the amending act's text in its issue (every inserted text found word for word)."
             if act["amendments"] else
             f"The law as the Assembly of Zeničko-dobojski kanton adopted it and published it in {act['issue']} "
             f"({issue[3]}), item {act['item'].rstrip('.')}; no act has amended it (amendment check below)."),
            act.get("source_note") or SOURCE_NOTE,
        ] + NOTES[slug] + [
            "Text as extracted (scripts/corpus/zdk_education.py): the issue's text layer; running headers and page "
            "numbers dropped; the enacting clause above the title and the signature after the last article are left "
            "out." + (f" Issue {act['issue']} draws č, Č, ž, Ž and đ in some fonts as 'ĉ', 'Ĉ', 'ţ', 'Ţ' and 'Ċ'; corrected."
                      if act.get("translate") else ""),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end: {len(report['joined'])}"
            + (" (the issue's text layer gives every printed line as a line of its own)" if len(report["joined"]) > 500
               else ": " + "; ".join(report["joined"])) + ".",
            f"Hyphens at line ends: the gazette divides words at a line end and also breaks compounds after their "
            f"hyphen. Kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept) + f"; dropped as a word "
            f"division ({len(dropped)}): " + ", ".join(dropped) + ". A hyphen is kept where the act prints the "
            "compound with its hyphen inside a line too, dropped where it prints the joined word inside a line; the "
            "others were read on the page (lists in the recipe)." ,
        ] + ([f"Article titles printed over two lines and read into the text, moved to the heading: "
              + ", ".join(report["headings"]) + "."] if report["headings"] else [])
          + [CHECKS[act["check"]]]
          + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": issue[2], "source": f"the issue's masthead ('{issue[3]}')"},
    }
    if act.get("repealed"):
        meta["repealed"] = act["repealed"]
    meta.update(act.get("meta", {}))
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
