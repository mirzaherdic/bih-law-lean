#!/usr/bin/env python3
"""Ingests the preschool and adult education laws of Kanton Sarajevo (MH-808) and its textbook, scientific research and
student organisation laws (MH-874) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_education_other.py [--offline] [--only SLUG]

  * Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo, 26/08, with 21/09, 33/21 and 31/22 applied;
  * Zakon o obrazovanju odraslih, 40/15, with 40/20 applied;
  * Zakon o udžbenicima u Kantonu Sarajevo, 31/19, with 34/20 and 33/21 applied;
  * Zakon o naučnoistraživačkoj djelatnosti, 26/16;
  * Zakon o studentskom organizovanju na području Kantona Sarajevo, 11/10.

Sources: gazette pages posted by the Ministry for Upbringing and Education (mo.ks.gov.ba, 'Propisi ministarstvo';
corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: preschool and adult education laws (MH-808)"). All but 31/22 are
set in Type 3 fonts with no Unicode maps: type3_text.py reads them through a table of the 408 glyph drawings. 31/22
draws every run of text with a č, ć, đ, š or ž as vector outlines and keeps the rest as text: its amending law was
transcribed from renderings (scripts/corpus/transcribed/) and every word the text layer does give is checked against the
transcription. The rest is as in ks_education.py: running headers dropped, lines joined, line-end hyphens decided,
articles split and compared word for word with the cut text, the edit list applied by amend.py, every inserted text
found in the amending law.

The last two are posted by the Ministry for Science, Higher Education and Youth (mon.ks.gov.ba): 26/16 as a printout of the
act's page on sluzbenilist.ba, whose text layer pdf_text.py reads (the article's title stands on the line of 'Član N.'),
and 11/10 as a fax-coded scan with no text layer, transcribed from the renderings of g4.py (one line per paragraph or
item, page markers; a paragraph that runs over a page is joined).

--offline uses the files already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import ks_education  # noqa: E402,F401  (its import widens usk_education's item patterns)
import pdf_text  # noqa: E402
import type3_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
GAZETTE_NAME = "Službene novine Kantona Sarajevo"
BASE = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/2024-06/"
MON = "https://mon.ks.gov.ba/sites/mon.ks.gov.ba/files/"
TABLE = json.loads((HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json").read_text(encoding="utf8"))
TRANSCRIBED = HERE / "transcribed" / (
    "canton-sarajevo-zakon-o-izmjeni-i-dopunama-zakona-o-predskolskom-odgoju-i-obrazovanju-31-22.txt")
STUDENTS = HERE / "transcribed" / (
    "canton-sarajevo-zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo-11-10.txt")

# The masthead and the running header, printed over the columns of each page.
RUNNING = re.compile(r"^(S L U ?Ž ?B E N E N O V I N E|Broj \d+ . Strana \d+ KANTONA SARAJEVO .*|"
                     r".* KANTONA SARAJEVO Broj \d+ . Strana \d+|Godina [XVI]+ . Br ?oj \d+|"
                     r"Četvrtak, \d+\. \w+ 20\d\d\. godine|S A R A J E V O( ISSN .*)?|ISSN .*|KANTON SARAJEVO)$")

# Each file read (2026-12-22): its name under BASE and the SHA-256 of the copy read.
FILES = {
    "26/08": ("zakon_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_sn_ks_26_08.pdf",
              "be1f3432371890161ff8038e41aab1e0d6121e2b78512510bb393d8502b8fc9c"),
    "21/09": ("zakon_o_izmjenama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_sn_ks_21_09.pdf",
              "38cec23546be948e71db1cf25c5d50c03554c771c62d95ab8f3cb1934938d4fa"),
    "33/21": ("zakon_o_izmjenama_i_dopunama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_snks_br_33_21.pdf",
              "28f082d5e27e43afd6d22e13d90a36fcd0cfe513c59c8acb31e79708a2be622a"),
    "31/22": ("zakon_o_izmjeni_i_dopunama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo.pdf",
              "1e2096ffe5a4f82b4e059eb3650b70001402aa6612416d949a080278191334fe"),
    "40/15": ("zakon_o_obrazovanju_odraslih_40_15.pdf",
              "b9aabaefee24e3fcf806bc60a694969ab187608305ce49f81d594ac7a8960e34"),
    "40/20": ("zakon_o_izmjenama_i_dopunama_zakona_o_obrazovanju_odraslih_40_20.pdf",
              "bd9790e91300427ebf11808b5a613ce1a22a02ad770db01e9c8c0cdefe1508de"),
    "31/19": ("zakon_o_udzbenicima_u_kantonu_sarajevo_snks_31_19.pdf",
              "e86cb079c50ce89e1057d01a67192170906abab30bb3970b9b5de412573365b6"),
    "34/20": ("zakon_o_izmjeni_zakona_o_udzbenicima_u_kantonu_sarajevo_snks_34_20.pdf",
              "ea4c6a487567cc975f499a5a47a450961491c73f6e0aa294e9050ce92927dee7"),
    # 33/21 also amends the preschool law, in another file
    "33/21 (udžbenici)": ("zakon_o_izmjenama_zakona_o_udzbenicima_u_kantonu_sarajevo_snks_br_33_21.pdf",
                          "d5937e552becc6fb9aaae76a6d8a8013128a701e9f2cee4d0e0c9ce90598663f"),
    "26/16": (MON + "2022-04/Zakon-o-naucnoistrazivackoj-djelatnosti-26-16.pdf",
              "99d3e196aec2817233c4ad3359dabcb8d5bdff48b56620ad795a9a897d3a7f70"),
    "11/10": (MON + "2022-10/Zakon%20o%20studentskom%20organizovanju%202010..pdf",
              "c561f2bf1049ac586e67319251d9db4491d988e9c8389c88eeb35a2f2fd1dffb"),
}


def url_of(number: str) -> str:
    name = FILES[number][0]
    return name if name.startswith("https:") else BASE + name


def label(number: str) -> str:
    """The gazette number of a FILES key ('33/21 (udžbenici)' is 33/21)."""
    return number.split(" ")[0]

# The signature line that closes each amending law read through the glyph table, and the line its text starts with.
AMENDING = {
    "21/09": ("U Zakonu o predškolskom odgoju i obrazovanju u Kantonu", "Broj 01-02-20944/09"),
    "33/21": ("(1) U Zakonu o predškolskom odgoju i obrazovanju u Kantonu", "Broj 01-02-30588/21"),
    "40/20": ("U Zakonu o obrazovanju odraslih (\"Službene novine", "Broj 01-02-37643/20"),
    "34/20": ("U članu 39. Zakona o udženicima u Kantonu Sarajevo", "Broj 01-02-32962/20"),
    "33/21 (udžbenici)": ("(1) U Zakonu o udžbenicima u Kantonu Sarajevo (\"Službene", "Broj 01-02-30585/21"),
}

# 21/09 sets some letters apart inside a word as wide as a word space: read on the page as one word.
GAPPED = {"21/09": ("dje cu", "s a ovim")}

TOC = (
    "Amendment check (2026-12-22, MH-808): the act lists of every issue of Službene novine Kantona Sarajevo 2008–50/26 "
    "(scripts/corpus/gazette_toc.py --gazette ks; unchecked, no act listed and no conclusive PDF: 18/08, 14, 15 and "
    "17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46 and 49/15, 28 and 29/16, 20, 28 and 40/17, 28 and 43/18, "
    "8/19, 3/21) searched for ")
TOC_874 = TOC.replace("MH-808", "MH-874").replace("2008–50/26", "2010–50/26").replace("18/08, 14, 15 and 17/09, ", "")

MON_LIST = ("Source: posted by the Ministry for Science, Higher Education and Youth of Kanton Sarajevo (Ministarstvo za "
            "nauku, visoko obrazovanje i mlade) in its list https://mon.ks.gov.ba/propisi.")

MO_LIST = ("Source: the gazette pages posted by the Ministry for Upbringing and Education of Kanton Sarajevo "
           "(Ministarstvo za odgoj i obrazovanje) in its list 'Propisi ministarstvo' "
           "(https://mo.ks.gov.ba/propisi-ministarstvo?page=12).")
TYPE3 = ("Text as extracted (scripts/corpus/ks_education_other.py): the files set their text in Type 3 fonts without "
         "Unicode maps, read by scripts/corpus/type3_text.py through a table of the glyph drawings (408 shapes, each "
         "labelled from its drawing); word spaces from the gaps between glyphs; running headers dropped; the enacting "
         "clause above the title and the signature are left out.")

ACTS = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo": {
        "title": "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
        "issue": "26/08", "expected": 72, "signature": "Broj 01-02-23724/08",
        "published": ("2008-07-24", "the running header of the issue's pages ('Četvrtak, 24. jula 2008.') and the act "
                                    "list of the issue on sluzbenilist.ba (24.7.2008.)"),
        "compounds": ("finansijsko-materijalnog",), "divided": ("vaninstitucional-nog",),
        "amendments": ["21/09", "33/21", "31/22"],
        "notes": [
            "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo published it in Službene "
            "novine Kantona Sarajevo 26/08 of 24. 7. 2008 (Broj 01-02-23724/08); its amending laws 21/09 (8. 7. 2009), "
            "33/21 (19. 8. 2021) and 31/22 (4. 8. 2022) were applied by scripts/corpus/amend.py from "
            "scripts/corpus/amendments/canton-sarajevo-zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo.json, "
            "each inserted text checked word for word against the amending law. 21/09 replaces čl. 68; 33/21 changes "
            "čl. 14, 22, 26, 27, 35, 37, 40, 41, 58, 59 and 67; 31/22 replaces čl. 53 and inserts čl. 53a to 53h.",
            "Readings of the amendments: 33/21 čl. 1 replaces 'tačka a) alineja 1)' of čl. 14, applied to the item "
            "numbered 1) as named, though its words resemble item 2), which stays. 33/21 čl. 8 deletes 'Zavodu' in čl. 41 "
            "st. (3) and (4) only; st. (2) still names it, while the new čl. 40 st. (4) no longer defines 'Zavod'. 33/21 "
            "čl. 2 renames the Ministry in čl. 22 only; čl. 17, 57, 58 and 60 keep the old names. 31/22 čl. 2 announces "
            "'čl. 53a., 53b., 54c., 53d.' (53c. is meant; the inserted article is headed 'Član 53c.').",
            "Kept as printed: čl. 25 st. (1) opens '(1 Programi', without the closing bracket; čl. 47 has no item f); "
            "čl. 14 tač. a) and čl. 30 st. (1) have numbered items inside lettered ones; 'Pravilinik' (čl. 46 st. (7)), "
            "'realizairanje' (čl. 57 st. (2)), 'Ministravstvo' (čl. 59 st. (2)), 'čl. iz 63. i 64.' (čl. 66), 'donosi "
            "ministar … donosi ministar' (čl. 31 st. (2)); in 31/22 the quotation before 'Electronic Management "
            "Information System' is never closed (čl. 53a st. (1)), 'odgojno-obrazovanog' (čl. 53h st. (3)).",
        ],
        "check": "'PREDŠKOLSK': the law in 26/08, its amending laws 21/09, 33/21 and 31/22, and no act amending, "
                 "correcting or interpreting it after 31/22 (the later hits are bylaws and Government appointments).",
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "issue": "40/15", "expected": 69, "signature": "Broj 01-02-26601/15",
        "published": ("2015-10-15", "the running header of the issue's pages ('Četvrtak, 15. oktobra 2015.')"),
        "compounds": ("didaktičko-metodičkim", "društveno-ekonomski", "higijensko-tehničke"),
        "divided": ("dokumen-tiranje", "dopunja-vanju", "ispunja-vanju", "logič-kog", "metodič-ke", "potvr-du",
                    "pro-vođenje", "profesio-nalnom", "stanov-ništa", "stu-dent", "tehnič-ko"),
        "amendments": ["40/20"],
        "notes": [
            "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 7. 10. 2015 and "
            "published it in Službene novine Kantona Sarajevo 40/15 of 15. 10. 2015 (Broj 01-02-26601/15); the Zakon o "
            "izmjenama i dopunama Zakona o obrazovanju odraslih 40/20 of 8. 10. 2020 (Broj 01-02-37643/20) was applied "
            "by scripts/corpus/amend.py from scripts/corpus/amendments/canton-sarajevo-zakon-o-obrazovanju-odraslih.json, "
            "each inserted text checked word for word against the amending law.",
            "Readings of the amendments: 40/20 čl. 14 deletes item b) of čl. 37 and reletters the rest by a list that "
            "leaves out g) ('Dosadašnje tač. c), d), e), f), h) … postaju tač. b), c), d), e), f), h) …'); applied as "
            "written, so g) keeps its letter and stands before the new f). 40/20 čl. 2 renumbers nothing; the new st. (6) "
            "of čl. 9 lets private organisers finish 'dvije generacije polaznika' from the day 'ovog zakona' (40/20) "
            "enters into force. The items of the new čl. 8 are printed '(a)', '(b)'.",
            "Kept as printed: čl. 4 defines its terms in unnumbered lines; 'tekatu' (čl. 4), 'obavljane' (čl. 48), "
            "'prvi I)' (čl. 50 st. (2)), 'stiči' (čl. 45 st. (5), deleted by 40/20), 'iz st. (1) i (2) i ovoga člana' "
            "(čl. 64 st. (3)), brackets left open in čl. 68 tač. a), d) and f); 40/20 corrects 'Kantna' (čl. 9) and "
            "'obarazovanja' (čl. 22).",
        ],
        "check": "'ODRASLIH': the law in 40/15, its amending law 40/20, and no other act amending, correcting or "
                 "interpreting it (the later hits are the Ministry's rulebooks on public documents 24/16, 4/20, 3/22 "
                 "and 12/26).",
    },
    "zakon-o-udzbenicima-u-kantonu-sarajevo": {
        "title": "Zakon o udžbenicima u Kantonu Sarajevo",
        "issue": "31/19", "expected": 39, "signature": "Broj 01-02-28400/19",
        "published": ("2019-08-01", "the issue's masthead and running header ('Četvrtak, 1. augusta 2019.')"), "toc": TOC_874,
        "divided": ("multi-medijskih", "odgoj-nom", "podsti-canje", "razumije-vanja"),
        "continues": ("- osnivača osnovne i srednje škole",),   # 'vjerske zajednice' / '- osnivača', no list item
        "glued": (("drugihnastavnihsredstava", "drugih nastavnih sredstava", 2),),
        "amendments": ["34/20", "33/21 (udžbenici)"],
        "notes": [
            "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo published it in Službene novine "
            "Kantona Sarajevo 31/19 of 1. 8. 2019 (Broj 01-02-28400/19); its amending laws 34/20 (31. 8. 2020) and 33/21 "
            "(19. 8. 2021) were applied by scripts/corpus/amend.py from scripts/corpus/amendments/"
            "canton-sarajevo-zakon-o-udzbenicima-u-kantonu-sarajevo.json, each inserted text checked word for word against "
            "the amending law. 34/20 changes čl. 39; 33/21 changes čl. 10, 36, 37 and 39: the law applies from the school "
            "year 2025/2026.",
            "Kept as printed: 'od od šest mjeseci' (čl. 12), 'obaviještene' (čl. 13), 'tesktu' (čl. 17), 'upustvo' (čl. 6), "
            "'numerisan. uvezan' (čl. 11 tač. a)), '7. 000 KM', 'čl. 23.i 24.' and '3.000, KM' (čl. 33), '7.000. KM' (čl. 34 "
            "st. (1)). Two occurrences of 'drugihnastavnihsredstava', set without gaps in a tight line, are read as 'drugih "
            "nastavnih sredstava'. 34/20 names the law 'Zakona o udženicima'.",
        ],
        "check": "'UDŽBENI': the law in 31/19, its amending laws 34/20 and 33/21, and no other act amending, correcting or "
                 "interpreting it (the later hits are municipal decisions on buying textbooks).",
    },
    "zakon-o-naucnoistrazivackoj-djelatnosti": {
        "title": "Zakon o naučnoistraživačkoj djelatnosti", "source": "printout",
        "issue": "26/16", "expected": 39, "signature": "Broj 01-02-20035/16",
        "published": ("2016-06-30", "the act list of the issue on sluzbenilist.ba (30.6.2016.)"), "toc": TOC_874,
        "amendments": [],
        "where": MON_LIST,
        "extracted": (
            "Text as extracted (scripts/corpus/ks_education_other.py): the file is a printout of the act's page on "
            "sluzbenilist.ba, the official gazette's site, not the gazette page; read by scripts/corpus/pdf_text.py. The "
            "enacting clause above the title and the signature are left out."),
        "notes": [
            "The law as the Assembly of Kanton Sarajevo published it in Službene novine Kantona Sarajevo 26/16 of 30. 6. "
            "2016 (Broj 01-02-20035/16); no amending act found.",
            "Kept as printed: 'načnoistraživačkog' (čl. 11 st. (3)), 'u skladu Strategijom' (čl. 8 st. (2)); item i) of čl. "
            "19 st. (1) is a duty of the Ministry set in a list of the application's enclosures.",
        ],
        "check": "'NAUČN': the law in 26/16 and no act amending, correcting or interpreting it (the later hits are yearly "
                 "Government decisions on research funds, consents to the founding of institutes and rulebook 22/22).",
    },
    "zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo": {
        "title": "Zakon o studentskom organizovanju na području Kantona Sarajevo", "source": "scan",
        "issue": "11/10", "expected": 50, "signature": "Broj 01-02-11472/10",
        "published": ("2010-05-07", "the issue's masthead ('Godina XV – Broj 11, Petak, 7. maja 2010. godine')"),
        "toc": TOC_874,
        "amendments": [],
        "where": MON_LIST,
        "extracted": (
            "Text: the file is a fax-coded scan (CCITT group 3, one-dimensional) of the gazette pages with no text layer, "
            "decoded by scripts/corpus/g4.py and transcribed from the renderings into scripts/corpus/transcribed/"
            "canton-sarajevo-zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo-11-10.txt. No second copy of "
            "the text was found to compare it with. The enacting clause above the title and the signature are left out."),
        "notes": [
            "The law as the Assembly of Kanton Sarajevo published it in Službene novine Kantona Sarajevo 11/10 of 7. 5. "
            "2010 (Broj 01-02-11472/10); no amending act found. The higher education law 36/22 "
            "(corpus/canton-sarajevo/zakon-o-visokom-obrazovanju) still refers to it by this number.",
            "Kept as printed, each checked on an enlarged rendering: 'pa principu' and 'studenski' (čl. 19), 'tjelima' (čl. "
            "35), 'SPUV-e' (čl. 38), 'studenati' (čl. 44), 'finsiranje', 'Sredstava se dodjeljuju' and 'u najmanje, jednom' "
            "(čl. 45), 'pet studenta' (čl. 8), 'Službene novina' (čl. 6), 'u skladu zakonom' (čl. 43); čl. 45 st. (1) cites "
            "'člana 43. st. (1) i (4)', though čl. 43 has no numbered paragraphs. Čl. 21 st. (7) sets 'odgovoran je' so "
            "tightly that it looks like one word; read as two.",
        ],
        "check": "'STUDENT': the law in 11/10 and no act amending, correcting or interpreting it (the later hits are "
                 "scholarships, the student centre and working groups; 6/24 names one for a bill on student standards).",
    },
}


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    url, sha = url_of(number), FILES[number][1]
    raw = usk.fetch(url, folder / "raw" / url.rsplit("/", 1)[1].replace("%20", "_"), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {sha}")
    return raw


def lines_of(raw: bytes) -> list:
    return [(bottom, top, [line for line in lines if not RUNNING.match(line.text)])
            for bottom, top, lines in type3_text.page_lines(raw, TABLE)]


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(lines_of(raw))
    lines, _, joined = usk.rejoin(lines[lines.index("ZAKON"):lines.index(act["signature"])], hyphens,
                                   continues=act.get("continues", ()))
    lines, decided = zdk.resolve_hyphens(lines, hyphens, act)
    for glued, apart, count in act.get("glued", ()):   # a justified line that prints its words with no gap
        if sum(line.count(glued) for line in lines) != count:
            raise SystemExit(f"{act['title']}: {glued!r} not found {count} times")
        lines = [line.replace(glued, apart) for line in lines]
    return finish(lines, act, {"joined": joined, "hyphens": decided})


def printout_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    """The act page of sluzbenilist.ba printed to PDF (26/16): a line per paragraph or item, read by pdf_text.py."""
    lines = pdf_text.pdf_lines(raw, ARTICLE)
    lines = lines[lines.index("ZAKON"):lines.index(act["signature"])]
    out, joined = [], []
    for line in lines:
        title = re.match(r"^(Član \d+\.) (\(.*\))$", line)
        if title:
            out += title.groups()
        elif out and re.search(r"tekstu:$|prijava$", out[-1]):   # '(u daljnjem tekstu:' / 'Ministarstvo).'
            joined.append(f"{out[-1][-25:]!r} / {line[:25]!r}")
            out[-1] += " " + line
        else:
            out.append(line)
    return finish(out, act, {"joined": joined, "hyphens": {}})


def transcribed_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    """The transcription of the scan (11/10): a line that starts a page in lower case continues the paragraph before."""
    out, joined, page_start = [], [], False
    for line in STUDENTS.read_text(encoding="utf8").splitlines():
        if line.startswith("=== str."):
            page_start = True
            continue
        if page_start and line[:1].islower() and not re.match(r"^[a-z]\) ", line):
            joined.append(f"{out[-1][-25:]!r} / {line[:25]!r}")
            out[-1] += " " + line
        else:
            out.append(line)
        page_start = False
    return finish(out[:out.index(act["signature"])], act, {"joined": joined, "hyphens": {}})


def finish(lines: list[str], act: dict, report: dict) -> tuple[list[dict], dict]:
    """The lines split into articles, their titles moved to the heading, and compared word for word with the lines."""
    articles = usk.unmask(split_articles(usk.mask(lines)))
    # a title set over two lines is split off its text; "(1)" is a paragraph's number, not a title
    numbered = [a for a in articles if a["paragraphs"] and re.match(r"^\(\d+\) ", a["paragraphs"][0])]
    headings = zdk.split_headings([a for a in articles if a not in numbered])
    first = next(i for i, line in enumerate(lines) if re.match(r"(POGLAVLJE )?I\. |(DIO )?I - |DIO PRVI - ", line))
    zdk.check_words(["Član 0."] + lines[first:], articles, act)
    return articles, {**report, "headings": headings}


def amending_text(raw: bytes, number: str) -> str:
    """The amending law's text, each word divided at a line end joined, whitespace collapsed."""
    if number == "31/22":
        text = re.sub(r"=== str\. \d+\n", "", TRANSCRIBED.read_text(encoding="utf8"))
        text = " ".join(text.split())
        check_transcription(raw, text)
        return text
    start, signature = AMENDING[number]
    lines = [line.text for _, _, page in lines_of(raw) for line in page]
    first, last = lines.index(start), lines.index(signature)
    text = " ".join(re.sub(r"(?<=\w)-\n(?=[a-zčćđšž])", "", "\n".join(lines[first:last])).split())
    for gapped in GAPPED.get(number, ()):
        if text.count(gapped) != 1:
            raise SystemExit(f"{number}: {gapped!r} found {text.count(gapped)} times")
        text = text.replace(gapped, gapped.replace(" ", "", 1))
    return text


def check_transcription(raw: bytes, text: str) -> None:
    """Every word (or part of one) the text layer of 31/22 gives between the drawn ones is in the transcription, in order."""
    squeezed, at, checked = re.sub(r"\s", "", text), 0, 0
    runs = [line.text for _, _, page in pdf_text.page_lines(raw) for line in page]
    for run in runs[runs.index("ZAKON"):runs.index("Broj 01-02-29307/22") + 1]:
        if re.search(r"KANTONA SARAJEVO( Broj 31 - Strana 3)?$", run) or run == "N O V I N E":
            continue
        for word in run.split():   # a line's text can jump over drawn words: word by word
            found = squeezed.find(word, at)
            if not 0 <= found <= at + 400:   # at most a few drawn lines lie between two words
                raise SystemExit(f"31/22: {word!r} of {run!r} is not in the transcription after position {at}")
            at, checked = found + len(word), checked + 1
    print(f"31/22: {checked} words of the text layer found in the transcription, in order")


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    reader = {"printout": printout_articles, "scan": transcribed_articles}.get(act.get("source"), act_articles)
    articles, report = reader(fetch(act["issue"], folder, offline), act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {number: amending_text(fetch(number, folder, offline), number) for number in act["amendments"]}
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8")) if texts else []
    usk.check_inserted(edits, {label(number): text for number, text in texts.items()})
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: after the amendments: {problems[:5]}")
    kept = sorted({w for k, words in report["hyphens"].items() if k.startswith("compound") for w in words})
    dropped = sorted({w for k, words in report["hyphens"].items() if k.startswith("divided") for w in words})
    numbers = [act["issue"]] + act["amendments"]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(label(n) for n in numbers),
        "published": {"issue": act["issue"], "date": act["published"][0], "source": act["published"][1]},
        "source_urls": [url_of(n) for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": act["notes"] + [
            act.get("where", MO_LIST) + " Read 2026-12-22. SHA-256: "
            + "; ".join(f"{label(n)} {FILES[n][1]}" for n in numbers) + ".",
            act.get("extracted", TYPE3)
            + (" 31/22 draws the runs with č, ć, đ, š or ž as outlines: transcribed from renderings, and the words its "
               "text layer gives found in the transcription." if "31/22" in numbers else ""),
            f"Lines rejoined where {'a page end' if act.get('source') == 'scan' else 'the layout step'} broke a paragraph "
            f"({len(report['joined'])}): " + "; ".join(report["joined"]) + ".",
        ] + ([f"Hyphens at line ends kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept)
              + f"; dropped as a word division ({len(dropped)}): " + ", ".join(dropped) + "."] if kept or dropped else [])
        + ([f"Article titles printed over two lines, moved to the heading: {', '.join(report['headings'])}."]
           if report["headings"] else [])
        + [act.get("toc", TOC) + act["check"]] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
