#!/usr/bin/env python3
"""Ingests the education laws of Tuzlanski kanton (roadmap phase 5; MH-166) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_education.py [--offline] [--only SLUG]

The canton's laws on primary, secondary and higher education, each in its current version: the consolidated text
established by the Assembly's Legislative Commission (Zakonodavno-pravna komisija) with every later amending law
applied by amend.py (scripts/corpus/amendments/canton-tuzlanski-<slug>.json):

  * Zakon o osnovnom odgoju i obrazovanju, 10/20 – prečišćeni tekst, with 8/21, 11/21, 22/21, 5/22, 10/22, 11/22,
    12/23 and 5/25 (the judgments of the Constitutional Court of FBiH U-31/21, 6/22, and U-25/22, 9/23, on 8/21
    čl. 19 and 10/22 čl. 7 and 11);
  * Zakon o srednjem obrazovanju i odgoju, 10/20 – prečišćeni tekst, with 11/20, 8/21, 11/21, 22/21, 5/22, 10/22,
    11/22, 9/23, 12/23, 5/25 and 18/25 (the judgment U-30/21, 6/22, on 8/21 čl. 16);
  * Zakon o visokom obrazovanju, 21/21 – prečišćeni tekst, with 22/21 (the Assembly's authentic interpretation of
    čl. 68 st. (9)), 5/22, 11/22, 16/22, 5/25 and 14/25.

Službene novine Tuzlanskog kantona prints each issue in one of the canton's three official languages in turn
("Izdanje na bosanskom / hrvatskom / srpskom jeziku", the masthead): the consolidated texts of the primary and
secondary laws (10/20) are in Serbian, in Cyrillic, and so are several amending laws; others are in Bosnian or
Croatian, in Latin. Each text is kept in the language and script of the issue that published it, so an article that
a Latin amending law changed mixes Latin text into a Cyrillic article (corpus/README.md: inserted text keeps the
amendment's wording).

Source: the whole issues on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'). The recipe

  1. reads the issue's text layer (usk_education.joined_lines: lines joined into paragraphs, every hyphen at a line
     end kept, as the gazette divides no word at a line end: in 10/20 and 21/21 every line that ends in a hyphen
     ends in the first part of a compound, 'одгојно-' / 'образовни');
  2. cuts the act from its title ('З А К О Н' / 'Z A K O N' after the item number) to the next item number;
  3. rejoins lines that the layout step broke at a column or page end (usk_education.rejoin, its rules read on a
     Latin transliteration of the lines, so that they hold for the Cyrillic texts too);
  4. splits the act with fetch_act.split_articles (an article lettered in Cyrillic, 'Члан 14а.', has the Latin id
     'čl. 14a'), applies the edit list, checking that every text an edit inserts is in the amending act it names,
     and writes corpus/canton-tuzlanski/<slug>/{meta.json,articles.jsonl}.

--offline uses the issues already in each act's raw/ folder.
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
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-tuzlanski"
GAZETTE_NAME = "Službene novine Tuzlanskog kantona"
SITE = "https://skupstinatk.gov.ba/Dokumenti/sl_novine/"

CYR = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
               ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p", "r",
                "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š", "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I",
                "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž",
                "Š"]))
# The Cyrillic letters the gazette uses for list items and article suffixes, in the order of the Latin alphabet
# the canton's Serbian texts follow ('а) б) ц) д) е) ф) г) х) и) ј) к) л)'): their Latin letter for an id.
SUFFIX = dict(zip("абцдефгхијклмнопрстуз", "abcdefghijklmnoprstuz"))


def latin(text: str) -> str:
    return "".join(CYR.get(c, c) for c in text)


# usk_education.broken reads Latin text ("(u daljnjem tekstu:" / "Kanton)."); here it reads the lines transliterated,
# and a list item may be lettered in Cyrillic too.
_broken = usk.broken
usk.LETTERED = re.compile(r"^([a-zčćđšž]|([a-zčćđšž])\2{1,2}|dž|lj|nj)\)\s")


def broken(a: str, b: str) -> bool:
    a, b = latin(a), latin(b)
    if re.search(r"\bbr\.$", a) and re.match(r"^\d+/\d+", b):   # "(„Službene novine Federacije BiH“, br." / "26/16, …"
        return True
    return _broken(a, b)


usk.broken = broken

# Each issue: its file on the Assembly's site, its date and the masthead line that gives date and edition.
ISSUES = {
    "9/08": ("2008/kanton9-08.pdf",
             "GODINA 15 • TUZLA, PETAK, 26. SEPTEMBAR 2008. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 9"),
    "8/10": ("2010/Sluzbene 8 - 2110_cirilica.pdf",
             "ГОДИНА 17 • ТУЗЛА, ПЕТАК 18. 06. 2010. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 8"),
    "7/11": ("2011/Sluzbene_TK_broj_7.pdf",
             "ГОДИНА 18 • ТУЗЛА, СРИЈЕДА, 8. ЈУНИ 2011. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ - 7"),
    "13/24": ("2024/SluzbenenovineTKBR.13-2024.pdf",
              "GODINA 31 • TUZLA, ČETVRTAK, 12. SEPTEMBAR 2024. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 13"),
    "9/15": ("2015/SluzbeneNovineTK BR 9 2015.pdf",
             "ГОДИНА 22 • ТУЗЛА, УТОРАК , 18. АУГУСТ 2015. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 9"),
    "14/17": ("2017/Sluzbene novine TK br. 14 - 2017.pdf",
              "GODINA 24 • TUZLA, PONEDJELJAK, 9. OKTOBAR 2017. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 14"),
    "10/20": ("2020/SluzbenenoviniTKr10juni2020.pdf",
              "ГОДИНА 27 • ТУЗЛА, ЧЕТВРТАК, 25. ЈУНИ 2020. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 10"),
    "11/20": ("2020/SluzbenenovinetKBR11020.pdf",
              "ГОДИНА 27 • ТУЗЛА, УТОРАК, 28. ЈУЛИ 2020. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 11"),
    "8/21": ("2021/Sluzbene novine TK BR. 8-2021.pdf",
             "ГОДИНА 28 • ТУЗЛА, УТОРАК, 11. МАЈ 2021. ГОДИНЕ • ИЗДАЊE НА СРПСКОМ ЈЕЗИКУ • БРОЈ 8"),
    "11/21": ("2021/Sluzbene novine TK BR. 11-2021.pdf",
              "GODINA 28 • TUZLA, UTORAK, 29. JUNI 2021. GODINE • IZDAWE NA SRPSKOM JEZIKU • BROJ 11"),
    "21/21": ("2021/SluzbenenovineTKBR21-2021.pdf",
              "GODINA 28 • TUZLA, PETAK, 3. DECEMBAR 2021. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 21"),
    "22/21": ("2021/SluzbenenovineTKbroj22-2021.pdf",
              "GODINA 28 • TUZLA, UTORAK, 28. DECEMBAR 2021. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 22"),
    "5/22": ("2022/SluzbennovineTKBR5-2022.pdf",
             "GODINA 29 • TUZLA, ČETVRTAK, 31. OŽUJKA 2022. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 5"),
    "6/22": ("2022/Sluzbene novine TK BR. 6-2022.pdf",
             "GODINA 29 • TUZLA, UTORAK, 12. TRAVNJA 2022. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 6"),
    "10/22": ("2022/Slu%C5%BEbene novineTK BR. 10-2022.pdf",
              "ГОДИНА 29 • ТУЗЛА, ПЕТАК, 20. МАЈ 2022. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 10"),
    "11/22": ("2022/Sluzbenenovine11-22%D1%98uni2022WEB.pdf",
              "ГОДИНА 29 • ТУЗЛА, ЧЕТВРТАК, 16. ЈУНИ 2022. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 11"),
    "16/22": ("2022/SluzenenovineTKbr162022.pdf",
              "GODINA 29 • TUZLA, ČETVRTAK, 08. SEPTEMBAR 2022. GODINE • IZDANJE NA BOSANSKOM ЈЕZIKU • BROJ 16"),
    "9/23": ("2023/SluzbenenovineTKBR9-2023.pdf",
             "ГОДИНА 30 • ТУЗЛА, ПОНЕДЈЕЉАК, 12. ЈУНИ 2023. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 9"),
    "12/23": ("2023/Slu%C5%BEbenenovineTKBR12-20223.pdf",
              "ГОДИНА 30 • ТУЗЛА, СРИЈЕДА, 02. АВГУСТА 2023. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 12"),
    "5/25": ("2025/Sluzbene_novine_TK_BR_5-2025.pdf",
             "GODINA 32 • TUZLA, PETAK, 21. OŽUJKA 2025. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 5"),
    "14/25": ("2025/Sluzbene_novine_TK_BR_14-2025.pdf",
              "GODINA 31 • TUZLA, PETAK, 17. OKTOBAR 2025. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 14"),
    "3/24": ("2024/SluzbenenovineTKBR.3-2024.pdf",
             "GODINA 31 • TUZLA, PONEDJELJAK, 26. VELJAČE 2024. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 3"),
    "2/25": ("2025/Sluzbene_novine_TK_BR_2-2025.pdf",
             "GODINA 32 • TUZLA, SRIJEDA, 29. SIJEČNJA 2025. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 2"),
    "18/25": ("2025/Sluzbene_novine_TK_BR_18-2025.pdf",
              "GODINA 32 • TUZLA, UTORAK, 30. DECEMBAR 2025. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 18"),
}
DATES = {"9/08": "2008-09-26", "8/10": "2010-06-18", "7/11": "2011-06-08", "13/24": "2024-09-12",
         "9/15": "2015-08-18", "14/17": "2017-10-09", "3/24": "2024-02-26", "2/25": "2025-01-29",
         "10/20": "2020-06-25", "11/20": "2020-07-28", "8/21": "2021-05-11", "11/21": "2021-06-29",
         "21/21": "2021-12-03", "22/21": "2021-12-28", "5/22": "2022-03-31", "6/22": "2022-04-12",
         "10/22": "2022-05-20", "11/22": "2022-06-16", "16/22": "2022-09-08", "9/23": "2023-06-12",
         "12/23": "2023-08-02", "5/25": "2025-03-21", "14/25": "2025-10-17", "18/25": "2025-12-30"}

ACTS = {
    "zakon-o-osnovnom-odgoju-i-obrazovanju": {
        "title": "Закон о основном одгоју и образовању",
        "issue": "10/20", "item": "660", "next": "661", "expected": 156,
        # (issue, words of the amending law's title that pick it in the issue); a judgment: (issue, None, case)
        "repealed": {
            f"čl. {n}": {"by": "9/23 (Ustavni sud FBiH U-25/22)", "footnote": (
                "Утврђује се да чл. 7. и 11. Закона о измјенама и допунама Закона о основном одгоју и образовању "
                "(„Службене новине Тузланског кантона“, број: 10/22) нису у складу са Уставом Федерације Босне и "
                "Херцеговине.")} for n in ("104a", "114a")},
        "amendments": [("8/21", "OSNOVNOM"), ("11/21", "OSNOVNOM"), ("22/21", "OSNOVNOM"), ("5/22", "OSNOVNOM"),
                       ("6/22", None, "U-31/21"), ("10/22", "OSNOVNOM"), ("11/22", "OSNOVNOM"),
                       ("9/23", None, "U-25/22"), ("12/23", "OSNOVNOM"), ("5/25", "OSNOVNOM")],
    },
    "zakon-o-srednjem-obrazovanju-i-odgoju": {
        "title": "Закон о средњем образовању и одгоју",
        "issue": "10/20", "item": "661", "next": "662", "expected": 185,
        "end": "На основу члана 46. Закона о измјенама и допунама Закона о допунским правима",
        "repealed": {
            "čl. 125a": {"by": "5/25 čl. 22", "footnote": "Članak 125a. briše se."},
            "čl. 135a": {"by": "5/25 čl. 26", "footnote": "Članak 135a. briše se."}},
        "amendments": [("11/20", "SREDNJEM"), ("8/21", "SREDNJEM"), ("11/21", "SREDNJEM"), ("22/21", "SREDNJEM"),
                       ("5/22", "SREDNJOJ"), ("10/22", "SREDNJEM"), ("11/22", "SREDNJEM"),
                       ("9/23", "SREDNJEM"), ("12/23", "SREDNJEM"), ("5/25", "SREDNJOJ"), ("18/25", "SREDNJEM")],
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "issue": "21/21", "item": "1103", "expected": 175,
        "end": "Na osnovu člana 4. Zakona o Vladi Tuzlanskog kantona",
        "amendments": [("22/21", "AUTENTIČNO TUMAČENJE"), ("5/22", "VISOKOJ"), ("11/22", "VISOKOM"),
                       ("16/22", "VISOKOM"), ("5/25", "VISOKOJ"), ("14/25", "VISOKOM")],
    },
    # MH-697: the canton's other education laws
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Закон о предшколском одгоју и образовању",
        "issue": "10/20", "item": "659", "next": "660", "expected": 102,
        "drop": ("Број: 01-02-342-2/20 Тузла, 11.6.2020. године Предсједник Законодавно-правне комисије Скупштине "
                 "Тузланског кантона Муамер Зукић, с.р.",),
        "amendments": [("5/22", "PREDŠKOLSKOM"), ("5/25", "PREDŠKOLSKOM"), ("18/25", "PREDŠKOLSKOM")],
        "check": "preschool",
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Закон о образовању одраслих",
        "issue": "9/15", "item": "484", "end": "Б о с н а и Х е р ц е г о в и н а", "expected": 62,
        "titles": ("ЗАКОН",), "consolidated_base": False,
        "syllable_breaks": ("вре-менски", "испу-њености", "ко-мисија,", "научно-истраживачких", "обра-зовања",
                            "одго-варајући", "оспо-собљавања", "тржи-шним"),
        # a line the gazette justified by spacing its letters: the layout step reads a space after every letter; the
        # word spaces are the space glyphs drawn between the words (čl. 6 item д))
        "respaced": (("к о н т и н у и р а н о г с т р у ч н о г у с а в р ш а в а њ а и т о к о м ц и ј е л о г",
                      "континуираног стручног усавршавања и током цијелог"),),
        "repealed": {"čl. 38": {"by": "5/22 čl. 17", "footnote": "Članak 38. briše se."}},
        "amendments": [("5/22", "ODRASLIH")],
        "check": "adult",
    },
    "zakon-o-naucnoistrazivackom-radu": {
        "title": "Zakon o naučnoistraživačkom radu",
        "issue": "14/17", "item": "549", "item_prefix": True, "end": "B o s n a i H e r c e g o v i n a",
        "expected": 113, "consolidated_base": False,
        "syllable_breaks": ("istra-živačkorazvojnog", "istraživačko-razvojnom", "naučno-istraživački,",
                            "naučno-istraživačkog", "orga-nizacija,"),
        "rejoin": (("u stavu (1) tačke a), b),", "d) i e) ovog člana"),),
        "repealed": {
            "čl. 21": {"by": "8/21 čl. 5", "footnote": "Члан 21. брише се."},
            "čl. 23": {"by": "8/21 čl. 7", "footnote": "Члан 23. брише се."},
            "čl. 24": {"by": "8/21 čl. 8", "footnote": "Члан 24. брише се."}},
        "amending_fixes": (
            ("8/21", "развоја; ТУЗЛАНСКОГ КАНТОНА ф)", "развоја; ф)"),   # the masthead of the next page
            ("8/21", "научноистра-живачког", "научноистраживачког")),   # 8/21 čl. 6 (items ц), д)): divided words
        "amendments": [("8/21", "ISTRAŽIVAČK"), ("16/22", "ISTRAŽIVAČK"), ("9/23", "ISTRAŽIVAČK"),
                       ("3/24", "ISTRAŽIVAČK"), ("2/25", "ISTRAŽIVAČK"), ("18/25", "ISTRAŽIVAČK")],
        "check": "research",
    },
    # MH-701: the University law, the base text of 9/08 (Latin YU fonts) with 8/10 and 7/11 (Cyrillic YU fonts)
    "zakon-o-univerzitetu-u-tuzli": {
        "title": "Zakon o Univerzitetu u Tuzli",
        "issue": "9/08", "item": "271", "next": "272", "expected": 47,
        "titles": ("ZAKON",), "consolidated_base": False, "end": "Bosna i Hercegovina Predsjednik",
        "syllable_breaks": ("Herce-govine;", "Unive-rziteta;", "dodiplo-mskog,", "dvotre-ćinskom", "izvje-štajima",
                            "poslo-vanju", "tehno-loškim", "transpa-rentnoj", "upra-vnog", "zapo-slenika"),
        # list items printed with no space after the label ('bb)poslovi', 'dd)djelatnost', čl. 8 st. (1)), which the
        # layout step joins to the item before: each starts a line of its own, as printed
        "item_breaks": ("bb)poslovi", "dd)djelatnost"),
        "amendments": [("8/10", "UNIVERZITET"), ("7/11", "UNIVERZITET"), ("13/24", "UNIVERZITET")],
        "check": "university",
    },
}

TITLE = ("З А К О Н", "Z A K O N")

# 9/15 (the adult education law) draws its text in Type0 fonts (Identity-H) with no ToUnicode map, so a reader takes
# each glyph id for a character: Cyrillic letters come out shifted ('ɁȺɄɈɇ' for 'ЗАКОН') and digits, parentheses
# and full stops as control characters, which pdf_text drops. The fonts (subsets of TimesNewRomanPSMT,
# TimesNewRomanPS-BoldMT, Arial-BoldMT) keep the TrueType glyph order: glyph id + 29 is the ASCII character (space
# 3 … '~' 97: the widths in /W are those of '(' ')' at 11, 12, ',' '-' '.' '/' at 15–18 and the digits at 19–28),
# glyph id + 0x1D6 the Cyrillic letters А–я, and the other glyphs the act uses are read from their words and widths
# (GLYPHS). Any other glyph stops the run (glyph_text).
GLYPH_ISSUES = {"9/15"}
GLYPHS = {
    135: "•",        # masthead separator, width 350
    177: "–",        # en dash, width 500 ('ниво образовања – висока стручна спрема', čl. 34)
    179: "“",        # width 444: closes a citation ('Тузланског кантона“.'); also opens one, as printed
    180: "”",        # width 444 ('кантона”, бр. 7/97')
    196: "„",        # width 444 ('у „Службеним новинама')
    242: "½", 243: "¼",   # 8/15 (MH-3201), read on the page
    237: "−",        # width 564, the width of the minus sign; printed as a dash in čl. 34 ('образовања − висока')
    563: "Ј", 564: "Љ", 565: "Њ", 566: "Ћ",
    635: "ђ", 641: "ј", 642: "љ", 643: "њ", 644: "ћ", 647: "џ",
}


def glyph_char(gid: int) -> str:
    if 3 <= gid <= 97:
        return chr(gid + 29)
    if 0x410 <= gid + 0x1D6 <= 0x44F:
        return chr(gid + 0x1D6)
    return GLYPHS.get(gid, "\ufffd")


class _GlyphFont:
    """A pypdf Font whose characters are read from glyph ids (glyph_char)."""

    def __init__(self, font):
        self._font = font

    def __getattr__(self, name):
        return getattr(self._font, name)

    def get_unicode_characters(self, codes):
        return [glyph_char(ord(c) if isinstance(c, str) else c) for c in codes]


class GlyphReader(usk.pdf_text.PageReader):
    """pdf_text.PageReader that reads Type0 fonts without a ToUnicode map by glyph id."""

    def font(self, resources, name):
        got = super().font(resources, name)
        if got is None or isinstance(got[1], _GlyphFont):
            return got
        fonts = resources.get("/Font").get_object()
        resource = fonts[name].get_object()
        if resource.get("/Subtype") == "/Type0" and "/ToUnicode" not in resource:
            ref = fonts.raw_get(name)
            got = (got[0] + "#glyph", _GlyphFont(got[1]))
            self.fonts[(ref.idnum, ref.generation) if hasattr(ref, "idnum") else id(ref)] = got
        return got


def glyph_pages(raw: bytes) -> list:
    """pdf_text.page_lines for an issue in GLYPH_ISSUES."""
    import io
    pdf_text = usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    # skip_white off: 9/15 fills its text in a Separation colour space at tint 1 ('/Cs8 cs 1 scn'), full ink, which
    # PageReader's white test (every value 1.0) would take for white
    interpreter = GlyphReader(reader, None, False)
    pages = []
    for page in reader.pages:
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(interpreter.page(page))))
    return pages


# MH-701: the issues 9/08, 8/10 and 7/11 set their text in old YU fonts, which draw letters on ASCII code points
# (yu_fonts.py). 9/08 (Bosnian) uses Latin YU faces ('SSTimesNewRomanPS', regular, bold and italic): '~' č, '`' and
# '‘' ž, '{' š, '}' ć, '|' đ, '^' Č, '@' Ž, '[' Š, ']' Ć, '\' Đ, each glyph as wide as the letter it draws (ž 444
# like z, š 389 like s, Č 667 like C, Š 556 like S, Đ 722 like D); its 'q', 'w', 'x' are the Latin letters (widths
# 500, 722, 500, those of q, w, x in Times; the digraphs lj, nj, dž would be wider), as the University law's list
# of activities shows ('p) …; q) …; r) …', 'izrada softwera'). 8/10 and 7/11 (Serbian editions) set the text in
# Cyrillic YU faces ('YUCTimes', 'YUCTimesBold', 'YUCSwissBold', 'YUCFrizQuadrata': И 722–834 wide where I is
# 278–333, љ and њ 778 on 'q' and 'w'), read with yu_font.decode_cyrillic; their other faces ('SSTimes-Roman': page
# numbers, the Latin item labels 'x)', 'y)' of 8/10 čl. 1, the numbers '17)', '18', … of 7/11 čl. 1) are kept as drawn.
YU_ISSUES = {"9/08": "latin", "8/10": "cyrillic", "7/11": "cyrillic"}
LATIN_YU = {"~": "č", "`": "ž", "\u2018": "ž", "{": "š", "}": "ć", "|": "đ", "^": "Č", "@": "Ž", "[": "Š", "]": "Ć",
            "\\": "Đ"}
LATIN_YU_FONTS = ("SSTimesNewRomanPS", "SSHelveticaNeue")
CYRILLIC_YU_FONTS = ("YUCTimes", "YUCSwiss", "YUCFriz")


def yu_pages(raw: bytes, kind: str) -> list:
    """pdf_text.page_lines of an issue in YU_ISSUES, each glyph run decoded by its font."""
    import io
    import yu_font
    pdf_text = usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    pages = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        for piece in pieces:
            if kind == "latin" and any(name in piece.font for name in LATIN_YU_FONTS):
                piece.text = "".join(LATIN_YU.get(c, c) for c in piece.text)
            elif kind == "cyrillic" and any(name in piece.font for name in CYRILLIC_YU_FONTS):
                piece.text = yu_font.decode_cyrillic(piece.text)
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(pieces)))
    return pages


def issue_lines(raw: bytes, number: str):
    """usk_education.joined_lines of the issue, read by glyph id where GLYPH_ISSUES says so, decoded from its YU
    fonts where YU_ISSUES says so."""
    if number in GLYPH_ISSUES:
        return usk.joined_lines(glyph_pages(raw))
    if number in YU_ISSUES:
        return usk.joined_lines(yu_pages(raw, YU_ISSUES[number]))
    return usk.joined_lines(raw)


def raw_name(number: str) -> str:
    n, y = number.split("/")
    return f"Sluzbene_novine_TK_{n}-20{y}.pdf"


def issue_url(number: str) -> str:
    return SITE + ISSUES[number][0].replace(" ", "%20")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    return usk.fetch(issue_url(number), folder / "raw" / raw_name(number), offline)


def amending_text(raw: bytes, key: str, number: str = "") -> str:
    """The amending law (or the Assembly's authentic interpretation) in its issue, from the line above its title to its
    signature ('Број:' / 'Broj:'), whitespace collapsed: the first act whose title (the four lines from 'З А К О Н',
    'Z A K O N', 'ZAKON O IZMJEN…', 'AUTENTIČNO TUMAČENJE', transliterated, in capitals) holds the key words."""
    lines, hyphens = issue_lines(raw, number)
    upper = [latin(line).upper() for line in lines]
    start = next(i for i, line in enumerate(lines) if (line in TITLE or upper[i].startswith(("ZAKON O IZMJEN",
                 "ZAKON O DOPUN", "AUTENTIČNO TUMAČENJE"))) and key in " ".join(upper[i:i + 4]))
    end = next(k for k in range(start, len(lines)) if re.match(r"^(Број|Broj):", lines[k]))
    body, _, _ = usk.rejoin(lines[max(0, start - 3):end], hyphens)
    return " ".join(" ".join(body).split())


def latin_ids(articles: list[dict]) -> list[str]:
    """'čl. 14а' (a Cyrillic letter, as the Serbian text prints 'Члан 14а.') becomes 'čl. 14a'."""
    changed = []
    for a in articles:
        m = re.match(r"^čl\. (\d+)([а-я])$", a["article"])
        if m:
            a["article"] = f"čl. {m.group(1)}{SUFFIX[m.group(2)]}"
            changed.append(a["article"])
    return changed


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = issue_lines(raw, act["issue"])
    if act.get("item_prefix"):   # the item number joined to its enacting clause ("549 Na osnovu člana 24. …")
        item = next(i for i, line in enumerate(lines) if line.startswith(act["item"] + " "))
    else:
        item = lines.index(act["item"])
    start = next(i for i in range(item, len(lines)) if lines[i] in act.get("titles", TITLE))
    # the next item: its number on a line of its own, or its enacting clause where the layout joined the number
    # to the line before (cut off there, "end_number")
    end = next(i for i in range(start, len(lines)) if lines[i] == act.get("next") or lines[i].startswith(act.get("end", "\0")))
    if act.get("end_number"):
        if not lines[end - 1].endswith(" " + act["end_number"]):
            raise SystemExit(f"{act['title']}: no item number {act['end_number']!r} at the end of {lines[end - 1][-40:]!r}")
        lines[end - 1] = lines[end - 1][:-len(act["end_number"]) - 1]
    lines, dropped, joined = usk.rejoin(lines[start:end], hyphens)
    # Breaks the layout step left inside a sentence that rejoin does not take for one: (end of the line, start of
    # the next), joined by a space ("tačke a), b)," / "d) i e) ovog člana", 14/17 čl. 39 st. (2))
    for a_end, b_start in act.get("rejoin", ()):
        k = next((k for k in range(len(lines) - 1) if lines[k].endswith(a_end) and lines[k + 1].startswith(b_start)),
                 None)
        if k is None:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r}")
        joined.append(f"{lines[k][-25:]!r} / {lines[k + 1][:25]!r}".replace('"', "'"))
        lines[k:k + 2] = [lines[k] + " " + lines[k + 1]]
    # Lines the layout reads into the act's text that are not part of it, each dropped once where the act lists it
    # (10/20, preschool law: the Commission's signature, printed in the column beside čl. 5, read after its item ц))
    for line in act.get("drop", ()):
        if line not in lines:
            raise SystemExit(f"{act['title']}: no line {line[:60]!r} to drop")
        lines.remove(line)
    for label in act.get("item_breaks", ()):
        found = [k for k, line in enumerate(lines) if " " + label in line]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: item {label!r} not found once inside a line")
        before, after = lines[found[0]].split(" " + label, 1)
        lines[found[0]:found[0] + 1] = [before, label + after]
    for printed, read in act.get("respaced", ()):
        if sum(line.count(printed) for line in lines) != 1:
            raise SystemExit(f"{act['title']}: letter-spaced words {printed!r} not found once")
        lines = [line.replace(printed, read) for line in lines]
    # Issues that do divide words at a line end (9/15, 14/17): the hyphen of each division listed is dropped
    # ("обра-" / "зовања" is "образовања"); every other hyphen at a line end is a compound's and stays.
    divided = []
    for word in act.get("syllable_breaks", ()):
        a, b = word.split("-", 1)
        if (a, b) not in hyphens or not any(word in line for line in lines):
            raise SystemExit(f"{act['title']}: no line-end hyphen {word!r}")
        lines = [line.replace(word, a + b) for line in lines]
        divided.append(word)
    text = "\n".join(lines)
    if "\ufffd" in text:
        raise SystemExit(f"{act['title']}: a glyph not in GLYPHS: {text[max(0, text.index(chr(0xfffd)) - 60):][:120]!r}")
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    articles = usk.unmask(split_articles(usk.mask(lines)))
    suffixed = latin_ids(articles)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "kept": kept, "suffixed": suffixed, "divided": divided}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {}
    # the amending texts read before, by the issue's SHA-256 and the key (raw/ is not committed)
    cache_path = folder / "raw" / "amending_texts.json"
    cache = json.loads(cache_path.read_text(encoding="utf8")) if cache_path.exists() else {}
    for amendment in act["amendments"]:
        raw_amendment = fetch(amendment[0], folder, offline)
        if amendment[1]:
            key = hashlib.sha256(raw_amendment).hexdigest() + " " + amendment[1]
            if key not in cache:
                cache[key] = amending_text(raw_amendment, amendment[1], amendment[0])
            texts[amendment[0]] = cache[key]
    # Layout faults of an amending text, corrected before its inserted words are checked (act "amending_fixes":
    # issue, words as read, words as printed): a masthead line read inside an article, a word divided at a line end
    for number, wrong, right in act.get("amending_fixes", ()):
        if wrong not in texts[number]:
            raise SystemExit(f"{slug}: {wrong!r} not in the text of {number}")
        texts[number] = texts[number].replace(wrong, right)
    cache_path.write_text(json.dumps(cache, ensure_ascii=False, indent=0), encoding="utf8")
    log = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
        latin_ids(articles)
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; suffixed {report['suffixed']}; "
          f"{len(log)} edits")
    consolidated_base = act.get("consolidated_base", True)
    numbers = [act["issue"] + (" – prečišćeni tekst" if consolidated_base else "")] + [
        a[0] + (f" – presuda Ustavnog suda FBiH {a[2]}" if not a[1] else
                " – autentično tumačenje" if a[1].startswith("AUTENTIČNO") else "") for a in act["amendments"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [issue_url(act["issue"])] + [issue_url(a[0]) for a in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        # an official consolidated text with later amending laws applied here: not a consolidated text as a whole
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            (f"Not an official consolidated text as a whole: the base is the consolidated text the Legislative Commission "
             f"(Zakonodavno-pravna komisija) of the Assembly of Tuzlanski kanton established and published in "
             f"{act['issue']} ({ISSUES[act['issue']][1]}), item {act['item']}; the later amending acts were applied by "
             f"scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit checked "
             "against the amending act's text in its issue (every inserted text found word for word)."
             if consolidated_base else
             f"No consolidated text: the base is the law as the Assembly of Tuzlanski kanton adopted it and published "
             f"it in {act['issue']} ({ISSUES[act['issue']][1]}), item {act['item']}; the later amending acts were "
             f"applied by scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit "
             "checked against the amending act's text in its issue (every inserted text found word for word)."),
            SOURCE_NOTES.get(slug, SOURCE_NOTE),
            EDITIONS_NOTE,
        ] + NOTES[slug] + [
            "Text as extracted (scripts/corpus/tk_education.py): the issue's text layer; running headers and page "
            "numbers dropped; " + ("the Commission's enacting clause and signature above the title are left out."
                                   if consolidated_base else
                                   "the enacting clause above the title and the signature after the last article are "
                                   "left out."),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends were kept: the gazette divides no word at a line end (in the issues 10/20 and 21/21 "
            "every line that ends in a hyphen ends in the first part of a compound, 'одгојно-' / 'образовни'), so the "
            f"hyphen is the compound's. Compounds so joined ({len(report['kept'])}): " + ", ".join(report["kept"]) + "."
            if not report["divided"] else
            f"Hyphens at line ends: {act['issue']} divides words at a line end, so a hyphen there is kept only where "
            f"it joins two words of a compound ({len(report['kept'])}: "
            + ", ".join(report["kept"]) + f"); dropped where it divides a word ({len(report['divided'])}: "
            + ", ".join(report["divided"]) + ")." + DIVIDED_NOTES.get(slug, ""),
            CHECKS.get(act.get("check"), AMENDMENT_CHECK) + recheck(act.get("check")),
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    if act.get("repealed"):
        meta["repealed"] = act["repealed"]
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "published"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
    "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba). The cantonal "
    "Ministry of Education and Science (montk.gov.ba, 'Propisi') posts the law as copies of the same gazette pages "
    "(the consolidated text and the amending laws, pages of several editions in one file), not as a text of its own.")
EDITIONS_NOTE = (
    "Language and script: Službene novine Tuzlanskog kantona prints each issue in one of the canton's three official "
    "languages in turn (the masthead: 'Izdanje na bosanskom / hrvatskom / srpskom jeziku'). Each text here is in the "
    "language and script of the issue that published it, so an article an amending law of another edition changed "
    "mixes the two: Latin Bosnian or Croatian words inside a Cyrillic article, or Cyrillic inside a Latin one, as the "
    "amending law printed them (corpus/README.md: inserted text keeps the amendment's wording). Where an amending law "
    "in another edition quotes the words it replaces in its own language, the edit replaces the corresponding words of "
    "the base text (its 'note' says so). Article ids are Latin ('Члан 14а.' is čl. 14a); list items keep their "
    "printed letters, Cyrillic or Latin.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-19): the Assembly's chronological registers of Službene novine TK for 2020–2025 "
    "(Hronološki registar, listing every act of each issue) were searched for every law, judgment and authentic "
    "interpretation on primary, secondary and higher education; the text of every issue of 2026 on the site (1/26 to "
    "14/26, early October 2026; 15/26 and later not yet posted) was searched for the laws' titles. The acts found are "
    "those applied here; bylaws of 2026 cite the laws with the same gazette numbers (primary: '10/20, 8/21, 11/21, "
    "22/21, 5/22, 6/22 - presuda US FBiH, 10/22, 11/22, 9/23 - presuda US FBiH, 12/23 i 5/25', 5/26; secondary: "
    "'10/20, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25 i 18/25', 3/26; higher: '21/21, 22/21, "
    "5/22, 11/22, 16/22, 5/25 i 14/25', 1/26). Not checked: issues after 14/26.")

SOURCE_NOTES = {
    "zakon-o-univerzitetu-u-tuzli": (
        "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
        "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba, whose list "
        "'zakoni-tk' links 8/10 and 7/11). The cantonal Ministry of Education and Science posts the law as a scan with no "
        "text layer (montk.gov.ba, wp-content/uploads/2020/01/zakon-o-univerzitetu.pdf), not used. 9/08, 8/10 and 7/11 "
        "set the text in old YU fonts, decoded by the font of each glyph run (see the note on fonts)."),
    "zakon-o-obrazovanju-odraslih": (
        "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
        "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba). The cantonal "
        "Ministry of Education and Science (montk.gov.ba, 'Obrazovanje odraslih – propisi') posts the law as a copy of "
        "the same gazette pages ('zakon-o-obrazovanju-odraslih-sa-izmjenama.pdf', 9/15 and 5/22), not as a text of its "
        "own. 9/15 draws the law in fonts without a ToUnicode map: its text layer, read as printed, shifts every "
        "Cyrillic letter ('ɁȺɄɈɇ' for 'ЗАКОН') and loses every digit, parenthesis and full stop; the recipe reads "
        "each glyph by its id in the font (tk_education.GLYPHS: glyph id + 29 for ASCII, + 0x1D6 for А–я, and ten "
        "further glyphs read from their words and widths: Ј Љ Њ Ћ ђ ј љ њ ћ џ, the quotation marks „ “ ”, an en "
        "dash and a minus sign)."),
    "zakon-o-naucnoistrazivackom-radu": (
        "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
        "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba). The cantonal "
        "Ministry of Education and Science (montk.gov.ba, 'Nauka – propisi') posts the law as copies of the gazette "
        "pages of the amending laws ('zakon-NIR.pdf', its link naming '14/17, 8/21, 16/22, 9/23, 3/24, 1/25 i 18/25'; "
        "the register of 2025 and the bylaws of 2026 give 2/25), not as a text of its own."),
}
DIVIDED_NOTES = {
    "zakon-o-obrazovanju-odraslih": (
        " 'научно-' / 'истраживачких' (čl. 46 st. (2)) is read as a division: the canton's laws write the word as one "
        "('научноистраживачки', the title of its law of 14/17); 'педагошко-психолошко-методичко-дидактичким' is printed so inside a line "
        "too (čl. 35)."),
    "zakon-o-naucnoistrazivackom-radu": (
        " The law writes 'naučnoistraživački' (about 200 times) and 'istraživačkorazvojni' (10 times) as one word "
        "inside a line, but 'naučno-tehnološki' and 'poslovno-tehnološki' with a hyphen."),
}
_CHECK = (
    "Amendment check (2026-12-20): the Assembly's chronological registers of Službene novine TK (Hronološki registar, "
    "listing every act of each issue; on the site for 1994–2025 except 2014) were searched for every act on {what} "
    "('{terms}', in Latin and Cyrillic); the text of every issue of 2026 on the site (1/26 to 14/26; 15/26 and later "
    "return 404 on 2026-12-20) was searched for the law's title. {found} Not checked: issues after 14/26.")
CHECKS = {
    "university": (
        "Amendment check (2026-12-20): the Assembly's chronological registers of Službene novine TK for 2008–2025 "
        "(Hronološki registar, listing every act of each issue; the page now links a register for 2014 too) were searched "
        "for the law ('Univerzitetu', 'Универзитету', 'Sveučilištu'); they list item 271 (9/08), the amending laws 148 "
        "(8/10), 180 (7/11) and 812 (13/24), and no other act on the law. The text of every issue of 2026 on the site "
        "(1/26 to 14/26; 15/26 and later return 404 on 2026-12-20) was searched for the law's title and '9/08': none "
        "cites or amends it. 13/24 cites the law as '9/08, 8/10 i 7/11'; the Ministry of Education and Science "
        "(montk.gov.ba, 'Visokoškolsko obrazovanje – propisi', read 2026-12-20) lists the law as '9/08, 8/10 i 7/11', without "
        "13/24. Not checked: issues after 14/26."),
    "preschool": _CHECK.format(
        what="preschool education", terms="predškol', 'предшкол",
        found="The acts found are the consolidated text 10/20 and the amending laws 5/22, 5/25 and 18/25 applied here "
              "(the laws the consolidated text names, 12/09, 8/11, 10/13 and 8/18, are in it, čl. 101); a bylaw of 2026 "
              "cites the law as '10/20, 5/22, 5/25 i 18/25' (3/26)."),
    "adult": _CHECK.format(
        what="adult education", terms="odrasl', 'одрасл', 'naobrazb",
        found="The acts found are 9/15 and the amending law 5/22 applied here; no bylaw of 2026 cites the law with its "
              "gazette numbers. The Government's work programmes for 2025 (5/25) and 2026 (2/26) plan a further "
              "'Zakon o izmjenama i dopunama Zakona o naobrazbi odraslih' (draft and proposal in 2026), not adopted in "
              "the issues read."),
    "research": _CHECK.format(
        what="scientific research", terms="istraživačk', 'истраживачк', 'znanstven",
        found="The acts found are 14/17 and the amending laws 8/21, 16/22, 9/23, 3/24, 2/25 and 18/25 applied here; "
              "bylaws of 2026 cite the law as '14/17, 8/21, 16/22, 9/23, 3/24, 2/25 i 18/25' (3/26, 6/26, 14/26). 18/25 "
              "čl. 3 authorises the Legislative Commission to establish a consolidated text; none is in 1/26–14/26."),
}


# MH-741: the re-check of 2026's issues to the latest one the Assembly's site posts, appended to every Tuzlanski kanton
# act's amendment check (tk_education, tk_health, tk_internal_affairs, tk_legalization; tk_spatial's CHECK says it in its
# own words). RECHECK_KEYS holds the acts whose earlier check read the registers only, not the issues of 2026.
_RECHECK_TAIL = (
    "and their tables of contents for every law, correction, consolidated text and judgment: the only laws of 9/26 to "
    "14/26 are 10/26 items 693 (Zakon o izmjenama i dopunama Zakona o oružju i municiji) and 694 (the amending law of "
    "the Zakon o policijskim službenicima Tuzlanskog kantona, applied to that law), and the Constitutional Court of the "
    "Federation's opinion U-35/25 (10/26) and judgment U-27/26 (13/26) concern no act of the canton. 14/26 (14. 10. "
    "2026) is the latest issue the site posts on 2026-12-21; 15/26 and later return 404.")
RECHECK_MH741 = (
    "Re-check (2026-12-21, MH-741): the text of the issues 9/26 to 14/26, downloaded again from the Assembly's site that "
    "day, was searched for the titles of every Tuzlanski kanton act in corpus/ in Latin and Cyrillic, " + _RECHECK_TAIL)
RECHECK_KEYS = {
    "ukc": "the institution is named in 1/26, 2/26, 5/26 and 6/26 (programmes, the Government's work programme, a "
           "consent to a financing contract), and no act amends or repeals the law",
    "smoluca": "8/26 names the institution in a programme of grants, and no act amends or repeals the law",
    "zzo": "6/26 cites the law as '14/99, 15/13, 7/15 i 14/16' and 7/26 as '14/99, 15/13, 17/15 и 14/16' (17/15 for "
           "7/15), and no act amends or repeals it",
}


def recheck(key: str | None) -> str:
    """The MH-741 sentence for an act whose amendment check is CHECKS[key] (empty for the spatial law)."""
    if key == "spatial":
        return ""
    if key in RECHECK_KEYS:
        return (" Re-check (2026-12-21, MH-741): the text of every issue of 2026 (1/26 to 14/26, downloaded from the "
                "Assembly's site that day) was searched for the law's title and the institution's name in Latin and "
                "Cyrillic (" + RECHECK_KEYS[key] + "), " + _RECHECK_TAIL)
    return " " + RECHECK_MH741

NOTES = {
    "zakon-o-univerzitetu-u-tuzli": [
        "Fonts (scripts/corpus/yu_fonts.py; tk_education YU_ISSUES): 9/08 (Bosnian edition) sets the law in Latin YU faces "
        "('SSTimesNewRomanPS', regular, bold, italic) that draw č, ć, đ, š, ž, Č, Š, Ž on '~', '}', '|', '{', '`' or '‘', "
        "'^', '[', '@' (each glyph as wide as its letter); its 'q', 'w', 'x' are the Latin letters (widths 500, 722, 500, "
        "Times' q, w, x), so čl. 8 st. (1) as published listed a) to p), q), r) to v), w), x), y), z), aa) to dd) and "
        "printed 'softwera', 'hardwer'. 8/10 and 7/11 (Serbian editions) set the amending laws in Cyrillic YU faces "
        "('YUCTimes', 'YUCTimesBold', 'YUCSwissBold'; И 722–834 wide where I is 278–333), read in Cyrillic "
        "(yu_font.decode_cyrillic); 8/10 prints the item labels 'x)' and 'y)' of its čl. 1 in a Latin face.",
        "Applying 8/10 (Serbian, Cyrillic; 'Закон о измјенама и допунама Закона о Универзитету у Тузли', item 148; in force "
        "on the eighth day after its publication on 18. 6. 2010): čl. 1 (čl. 8 st. (1): items r), x), y), cc), dd) deleted, "
        "which it prints 'р), x), y), цц), дд)'; words added at the end of item s), before its semicolon), čl. 2 (čl. 18 "
        "st. (1): new item б) after a); the items b)–k) become ц)–л), labelled in Cyrillic as 8/10 gives them, their text "
        "Latin), čl. 3 (čl. 20 replaced, its title kept), čl. 4 (čl. 27: new st. (4), (5)), čl. 5 (čl. 28: new st. (2), "
        "st. (2), (3) become (3), (4)), čl. 6 (čl. 33: new st. (8)), čl. 7 (čl. 35: new st. (3)), čl. 8 (new čl. 35а and "
        "35б, ids čl. 35a and 35b); čl. 9 (the statute and general acts aligned within 30 days) and čl. 10 (entry into "
        "force) not applied.",
        "Applying 7/11 (Serbian, Cyrillic; item 180; in force on the eighth day after its publication on 8. 6. 2011): "
        "čl. 1 (čl. 8 replaced: st. (1) items 1) to 27), st. (2); the title kept); čl. 2 (alignment within 30 days), čl. 3 "
        "(basis for the entry in the court register) and čl. 4 (entry into force) not applied. 8/10 čl. 1 had changed "
        "čl. 8 before; nothing of it is left.",
        "Applying 13/24 (Bosnian; 'Zakon o izmjeni i dopuni Zakona o Univerzitetu u Tuzli', item 812; in force on the day "
        "of its publication, 12. 9. 2024): čl. 1 (čl. 8 st. (1): new item 16) 'arhitektonske djelatnosti;' after item "
        "15), in Latin; items 16)–27) become 17)–28) (it prints '20,' for '20)'); st. (2): 'od 2) do 27)' becomes 'od 2) "
        "do 28)': it quotes the words in Latin, the Cyrillic words of 7/11 were replaced by the Latin ones); čl. 2 "
        "(alignment within 30 days), čl. 3 and čl. 4 not applied.",
        "Relation to the Zakon o visokom obrazovanju (corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju, 21/21 – "
        "prečišćeni tekst): its čl. 16 makes the University a higher education institution of special importance for the "
        "Canton whose matters a special law regulates 'u skladu sa ovim zakonom', and its čl. 173 st. (2) says that from "
        "the entry into force of the law 7/16 the provisions of the Zakon o Univerzitetu u Tuzli (9/08, 8/10 i 7/11) "
        "contrary to that law cease to apply. It repeals no article by number; which provisions are so displaced is a "
        "reading, not settled here, so the text is kept whole.",
        "Kept as printed: čl. 3 st. (1) without a final full stop; '(1)Višak' (čl. 11); 'Univeziteta' (čl. 16 st. (1)); "
        "'namanje' and 'u dugim slučajevima' (čl. 25); 'finasijskim' (čl. 38 st. (2)); '(u daljem tekstu Ministarstvo)' "
        "without a colon (čl. 15 st. (6)); čl. 23 items e) and f) ending in a comma, čl. 34 item f) in a full stop inside "
        "the list; čl. 46 citing the earlier law without an opening parenthesis; the chapter title 'VI . ORGANI "
        "UNIVERZITETA' with the space the text layer gives; 'Član 12' without a full stop (split as čl. 12); čl. 42's "
        "title naming the 'nadzorni odbor'. After the amending laws: čl. 8 in Cyrillic with the Latin item 16) and the "
        "Latin words 'od 2) do 28)' in st. (2), item 18) without a semicolon and st. (2) without a full stop (7/11); "
        "čl. 18 st. (1) lettered a) in Latin, then б) … л) in Cyrillic; čl. 20, čl. 27 st. (4), (5), čl. 28 st. (2), "
        "čl. 33 st. (8), čl. 35 st. (3) and čl. 35a, 35b in Cyrillic (8/10), their titles Latin except those of čl. 35a, "
        "35b.",
    ],
    "zakon-o-predskolskom-odgoju-i-obrazovanju": [
        "The consolidated text 10/20 (Serbian) covers 12/09, 8/11, 10/13 and 8/18 (its čl. 101).",
        "Applying 5/22 (Croatian, in force on the eighth day after 31. 3. 2022): čl. 1 (čl. 18: st. (4) replaced, new "
        "st. (5), st. (5), (6) become (6), (7)), čl. 2 (čl. 19 st. (1) replaced), čl. 3 (čl. 27: new st. (3)), čl. 4 "
        "(čl. 37 st. (2): item б) replaced by a Latin item b)), čl. 5 (čl. 42: new st. (5)), čl. 6 (čl. 50: words "
        "replaced), čl. 7 (čl. 51: gazette numbers added after '26/16'; it gives '89/18 i 23/20)' with no comma, so a "
        "comma was put after '26/16' and its parenthesis closes the citation), čl. 8 (čl. 52: '/sanitarni' added in "
        "st. (1) and (2), new st. (3), st. (3)–(6) become (4)–(7), a word replaced in the new st. (7)), čl. 9 (čl. 53 "
        "replaced, with its title), čl. 10 (čl. 55: words added), čl. 11 (čl. 57 st. (2) replaced), čl. 12 (new čl. 57a "
        "and 57b), čl. 13 (čl. 66 st. (3): words added at the end), čl. 14 (čl. 67: words replaced in st. (1), st. (2) "
        "deleted), čl. 15 (čl. 68 st. (2) replaced, items a)–f)), čl. 16 (čl. 69 replaced, with its title), čl. 17 "
        "(čl. 72: words added after 'osnivač'; no punctuation given, a comma put after 'оснивач'), čl. 18 (new čl. 72a "
        "and 72b), čl. 19 (čl. 73 replaced, with its title), čl. 20 (new čl. 74a), čl. 21 (čl. 83 item д): a word "
        "added), čl. 22 (new čl. 90a), čl. 23 (čl. 92 st. (1) item б): 'stavak (4)' becomes 'stavak (5)'); čl. 24–27 "
        "are its own transitional and final provisions, not applied.",
        "Applying 5/25 (Croatian, in force on the day after 21. 3. 2025): čl. 1 (čl. 2: new st. (3), st. (3) becomes (4), "
        "a word added in it), čl. 2 (čl. 16 st. (1): words replaced), čl. 3 (čl. 49 st. (4): 'osam' becomes '12'), čl. 4 "
        "(čl. 50: words added after 'asistenta', before the comma), čl. 5 (čl. 53: st. (3) replaced, items a)–c), new "
        "st. (4), st. (4)–(7) become (5)–(8); it prints 'Dasadašnji' for 'Dosadašnji'), čl. 6 (čl. 56: st. (2) replaced, "
        "new st. (3), st. (3) becomes (4)), čl. 7 (čl. 66: new st. (8)–(10)), čl. 8 (čl. 81 st. (1) item ф): words added "
        "after 'ustanove,', so the item ends without a comma), čl. 9 (new čl. 91a, with its title); čl. 10–13 not "
        "applied. 5/25 čl. 11 defers the application of čl. 91a to 1. 9. 2025 ('Primjena odredbe članka 91a. počet će "
        "od 01.09.2025. godine.').",
        "Applying 18/25 (Bosnian, in force on the day after 30. 12. 2025): čl. 1 (new čl. 85a); čl. 2 not applied.",
        "Where 5/22 or 5/25 quote the words they replace or add to in Croatian ('Pedagoškim standardima', "
        "'zdravstveni', 'osnivač', 'stavak (4)', 'ustanove,'), the corresponding Cyrillic words of the base were "
        "edited; the new words are in Latin letters, as the amending laws print them.",
        "Kept as printed: čl. 18 st. (4) and čl. 37 st. (2) item b) end without a full stop and čl. 18 st. (4), (5) "
        "print 'smetnjma' (5/22); čl. 53 st. (1), (5)–(8) and čl. 69 as 5/22 restated them (Croatian 'ravnatelj', "
        "'natječaj'), while čl. 66–68, 70–72 still say 'директор' and 'конкурс'; čl. 92 st. (1) item ц) still cites "
        "'члана 53. ставови (1), (2), (3), (4) и (5)', the paragraphs as numbered before 5/25.",
    ],
    "zakon-o-obrazovanju-odraslih": [
        "Applying 5/22 (Croatian; 'Zakon o izmjenama i dopunama Zakona o naobrazbi odraslih', item 292): čl. 1 (čl. 2 "
        "item к) replaced by the item 'k)'; the law names 'stavak (1)' of čl. 2, which prints its only paragraph without "
        "a number), čl. 2 (čl. 7: a word of st. (1) item ц), words of st. (2)), čl. 3 (new čl. 10a), čl. 4 (čl. 11 "
        "replaced, with its title), čl. 5 (čl. 13: title, st. (1) replaced, new st. (6)), čl. 6 (čl. 15: st. (6) "
        "replaced, new st. (7), (8)), čl. 7 (čl. 17 replaced, with its title), čl. 8 (čl. 18 replaced, with its title), "
        "čl. 9 (čl. 25 st. (1): words added), čl. 10 (čl. 26: words added in st. (1), st. (4) replaced, new st. (7)), "
        "čl. 11 (čl. 28 replaced, with its title), čl. 12 (čl. 29 replaced, with its title; it prints '(1)Prilikom', "
        "whitespace normalised), čl. 13 (čl. 30: new st. (2), st. (2)–(6) become (3)–(7), the former st. (5) and (6) "
        "replaced, new st. (8)), čl. 14 (čl. 32: words in st. (1), new st. (6)), čl. 15 (čl. 36: new st. (2)), čl. 16 "
        "(čl. 37 st. (2): words), čl. 17 (čl. 38 deleted: 'Članak 38. briše se.'; kept with its title and emptied, "
        "meta.json 'repealed', as the law does not renumber), čl. 18 (čl. 39 st. (1): a gazette citation added), čl. 19 "
        "(new chapter 'IVa. - ORGANI UPRAVLJANJA I RUKOVOĐENJA U CENTRU' with čl. 39a, 39b and 39c), čl. 20 (čl. 40 "
        "st. (1) replaced), čl. 21 (čl. 41 st. (1) replaced), čl. 22 (čl. 56 st. (2) replaced), čl. 23 (čl. 57: new "
        "st. (3), st. (3), (4) become (4), (5), a gazette citation added in the new st. (5)), čl. 24 (čl. 58 replaced, "
        "with its title), čl. 25 (new čl. 58a); čl. 26–28 are its own transitional and final provisions, not applied. "
        "Where 5/22 quotes words of the Serbian text in Croatian ('naobrazba', 'Ministarstva naobrazbe, znanosti, kulture "
        "i športa', 'naobrazbe', 'dopisno-konzultativnom nastavom,', 'šest mjeseci', 'jednom godišnje', 'djelatnostima', "
        "'Kantona'), the corresponding Serbian words were replaced or the words added after them (each edit's note). "
        "5/22 čl. 10 adds 'online nastavom' after 'dopisno-konzultativnom nastavom,' without a comma after it, so čl. 26 "
        "st. (1) reads 'online nastavom кроз практичан рад'.",
        "Kept as printed: two chapters numbered 'IX' ('IX - ФИНАНСИРАЊЕ ОБРАЗОВАЊА ОДРАСЛИХ', čl. 53–56, and 'IX - "
        "НАДЗОР', čl. 57); Latin letters the gazette sets inside Cyrillic words ('коморa' in čl. 16, 'самопоштовањe' "
        "in čl. 46, 'лицa' in čl. 55, 'провјерe' in čl. 56; glyphs of the Latin alphabet, read by their ids); a minus sign "
        "for the dash in čl. 35 st. (2) and (3) (glyph 237, width 564), an en dash in st. (1); 'Тузланског кантона' "
        "closed by '“' and opened by '„' in čl. 14 st. (2) and čl. 62 as the font draws them; new paragraphs numbered "
        "'(2)' after an unnumbered first paragraph (čl. 36), as 5/22 prints them; čl. 41 st. (1) item j) ending ' i' "
        "before item k).",
        "Read from the glyphs: čl. 6 item д) is set with its letters spaced to justify the line ('к о н т и н у и р а н "
        "о г …'); its words are read with the space glyphs the line draws between them ('континуираног стручног "
        "усавршавања и током цијелог', tk_education ACTS 'respaced').",
    ],
    "zakon-o-naucnoistrazivackom-radu": [
        "Applying 8/21 (Serbian, Cyrillic): čl. 1 (čl. 7 st. (2): 'obrazovanja, nauke, kulture i sporta' becomes "
        "'образовања и науке'; the law quotes the replaced words in Cyrillic, the Latin words of the text were "
        "replaced), čl. 2 (čl. 13: the same), čl. 3 (čl. 19: 'Владе Кантона' added after 'tijelo'), čl. 4 (čl. 20 "
        "replaced, with its title), čl. 5 (čl. 21 deleted), čl. 6 (čl. 22 replaced, with its title; 'научноистраживачког' "
        "in items ц) and д) is printed divided at a line end, and the masthead line 'ТУЗЛАНСКОГ КАНТОНА' of the next "
        "page is read between items е) and ф): both corrected in the amending text before the check, ACTS "
        "'amending_fixes'), čl. 7 and 8 (čl. 23 and 24 deleted), čl. 9 (čl. 110 st. (3): '20. stav (9),' deleted); "
        "čl. 10–11 not applied. čl. 21, 23 and 24 are deleted without renumbering: kept with their titles and emptied "
        "(meta.json 'repealed').",
        "Applying 16/22 (Bosnian): čl. 1 (čl. 16: '(u daljem tekstu: ANU BiH)' added in st. (1) b), st. (3) replaced, "
        "new st. (4)), čl. 2 (čl. 17 st. (1): 'Akademija nauka i umjetnosti Bosne i Hercegovine' becomes 'ANU BiH'), "
        "čl. 3 (čl. 39 st. (2): 'četiri' becomes 'dva' and 'dva' becomes 'jednog'; the second change was made first, "
        "where 'dva' stands, so that the 'dva' written for 'četiri' is not taken), čl. 4 (čl. 99 st. (2), (3) replaced), "
        "čl. 5 (čl. 103 st. (1): words added after 'konkurs'; the law prints them after a space and a comma, ' , sa "
        "izuzetkom', written here 'konkurs, sa izuzetkom'); čl. 6–7 not applied.",
        "Applying 9/23 (Serbian, Cyrillic): čl. 1 (čl. 16 st. (3) and (4): 'и (2)' added after 'stava (1)', in "
        "Cyrillic); čl. 2 not applied.",
        "Applying 3/24 (Croatian): čl. 1 (čl. 33 st. (3) replaced, words in st. (4)), čl. 2 (čl. 42 st. (2) replaced, "
        "'članovi' becomes 'član' in st. (7), 'članova' becomes 'člana' in st. (9)), čl. 3 (čl. 46: 'ili u nastavnom' "
        "deleted in st. (3), new st. (4), st. (4) becomes (5), new st. (6)), čl. 4 (čl. 48 st. (4), (5) deleted); čl. 5 "
        "not applied.",
        "Applying 2/25 (Croatian): čl. 1 (čl. 27: new st. (4)), čl. 2 (čl. 33 st. (1) replaced); čl. 3 not applied.",
        "Applying 18/25 (Bosnian): čl. 1 (čl. 16: new item o) in st. (1), 'finansirati ili' added in st. (3)), čl. 2 "
        "(čl. 17: new st. (3)); čl. 3 (authorising a consolidated text) and čl. 4 not applied.",
        "Kept as printed: in čl. 16 st. (1) item m) still ends '… saradnje i' and item n) '… razvoja.' before the new "
        "item o) (18/25 changes neither); article titles 'Oblasti obavljanja naučnostraživačkog rada' (čl. 7) and "
        "'Kantonalni savjet za nauku i tenologiju' (čl. 19); čl. 2 st. (1) letters its definitions '… v), z), x)', "
        "in that order; čl. 22, as 8/21 left it, and čl. 20 in Cyrillic, čl. 33, 42, 46 partly in Croatian "
        "('znanstvenoistraživačka', 'članka'), as the amending laws print them. Rejoined: the line break "
        "'u stavu (1) tačke a), b),' / 'd) i e) ovog člana' in čl. 39 st. (2) (ACTS 'rejoin'), which the layout step "
        "had read as a list item d).",
    ],
    "zakon-o-osnovnom-odgoju-i-obrazovanju": [
        "Applying 8/21 (Serbian): čl. 1 (čl. 14: st. (4) replaced, new st. (5)), čl. 2 (čl. 21 st. (4) replaced), čl. 3 "
        "(čl. 40: new st. (3)), čl. 4 (čl. 51 st. (2): words added at the end), čl. 5 (čl. 82: new st. (12)–(14)), čl. 6 "
        "(new čl. 82a), čl. 7 (čl. 91 st. (1): a gazette citation deleted; it quotes a hyphen where the text prints an "
        "en dash), čl. 8 (čl. 93 st. (3) replaced), čl. 9 (čl. 97: new st. (2), st. (2)–(4) become (3)–(5)), čl. 10 "
        "(čl. 98: new st. (4), (5)), čl. 11 (čl. 99 st. (1): words deleted, with the comma after them), čl. 12 (čl. 104 "
        "st. (3) replaced), čl. 13 (čl. 110 st. (1) replaced), čl. 14 (new čl. 110a), čl. 15 (čl. 111: new st. (4)), "
        "čl. 16 (new čl. 115a), čl. 17 (čl. 116: st. (3) replaced, new st. (4), renumbering), čl. 18 (čl. 120: the "
        "same); čl. 19–21 are its own transitional and final provisions, not applied. The Constitutional Court of FBiH "
        "held čl. 19 (the mandates of school boards and directors ended) not in accordance with the FBiH Constitution "
        "(U-31/21 of 2. 3. 2022, 6/22); 10/22 čl. 16 also deletes it.",
        "Applying 11/21 (Serbian): čl. 1 (čl. 109: words added after the first 'директора', where the law says 'in the "
        "second line'; the line layout it counts could not be checked), čl. 2 (čl. 110a replaced, with its title), čl. 3 "
        "(čl. 122: new st. (2), st. (2) becomes (3)); čl. 4 (entry into force) not applied.",
        "Applying 22/21 (Bosnian): čl. 1 (čl. 53 st. (5)), čl. 2 (čl. 80: title and st. (2)), čl. 3 (čl. 88 st. (1)), "
        "čl. 4 (čl. 105 st. (2); the comma it asks for is already printed, so only the words were added), čl. 5 "
        "(čl. 115 st. (1)); čl. 6 not applied.",
        "Applying 5/22 (Croatian): čl. 1 (new čl. 14a), čl. 2 (čl. 94: words replaced); čl. 3–4 not applied.",
        "Applying 10/22 (Serbian): čl. 1 (čl. 5 st. (10)), čl. 2 (čl. 14 st. (2)), čl. 3 (čl. 37: new st. (7)–(9), "
        "st. (7) becomes (10)), čl. 4 (čl. 45), čl. 5 (čl. 82 st. (3) b)), čl. 6 (čl. 104 st. (1) and (3)), čl. 7 (new "
        "čl. 104a), čl. 8 (čl. 105 item х)), čl. 9 (čl. 108 st. (10) and (14)), čl. 10 (čl. 109: words replaced, new "
        "st. (2)), čl. 11 (new čl. 114a), čl. 12 (čl. 118 st. (3)), čl. 13 (čl. 122: new item у), the former у) becomes "
        "в); the law names st. (2), which 11/21 had made st. (3): applied to st. (3)); čl. 14–17 not applied (čl. 16 "
        "deletes 8/21 čl. 19, not a provision of this text).",
        "Applying 11/22 (Serbian): čl. 1 (čl. 14a: new st. (2)); čl. 2–3 not applied.",
        "Judgment U-25/22 of the Constitutional Court of FBiH of 18. 4. 2023 (9/23): 10/22 čl. 7 and 11, which inserted "
        "čl. 104a (Прекид мандата школског одбора) and čl. 114a (Прекид мандата директора), are not in accordance with "
        "the FBiH Constitution; both articles are kept with their titles and emptied (meta.json 'repealed'). 5/25 čl. 18 "
        "and 24 delete them again ('Članak 104a. briše se.', 'Članak 114a. briše se.'); nothing is left to delete, so "
        "those two edits are not written.",
        "Applying 12/23 (Serbian): čl. 1 (čl. 27: new st. (6), (7)), čl. 2 (new čl. 31a), čl. 3 (čl. 135: new st. (2), "
        "(3)); čl. 4–5 not applied.",
        "Applying 5/25 (Croatian): čl. 1 (čl. 14 st. (4)), čl. 2 (čl. 21: st. (1) two changes, st. (4) replaced, new "
        "st. (5), (6), st. (5), (6) become (7), (8)), čl. 3 (čl. 23: new st. (8)), čl. 4 (new čl. 23a), čl. 5 (čl. 24 "
        "replaced), čl. 6 (čl. 37 st. (7)), čl. 7 (čl. 39 st. (2) a)), čl. 8 (čl. 40 st. (2) replaced, words added in "
        "st. (3)), čl. 9 (čl. 45 replaced), čl. 10 (new čl. 75a), čl. 11 (čl. 76: words replaced, item ц) and st. (4) "
        "deleted), čl. 12 (čl. 82: st. (1), (2), (3) f) and g), new st. (9), st. (9)–(14) become (10)–(15), a citation "
        "deleted in st. (13), '(13)' becomes '(14)' in st. (15)), čl. 13 (čl. 82a st. (1), (3)), čl. 14 (čl. 85), čl. 15 "
        "(čl. 93 st. (1), (3)), čl. 16 (čl. 94 replaced), čl. 17 (new čl. 102a), čl. 18 and 24 (see the judgment above), "
        "čl. 19 (čl. 106), čl. 20 (čl. 108: new st. (15)), čl. 21 (čl. 110a st. (4)), čl. 22 (čl. 111 st. (3)), čl. 23 "
        "(čl. 112), čl. 25 (čl. 130 item c)), čl. 26 (čl. 132 st. (2)), čl. 27 (čl. 133 replaced), čl. 28 (čl. 134: "
        "fines, new item g), the former g)–j) become h)–k), new st. (3)); čl. 29–31 not applied. Where 5/25 restates an "
        "article with its title (čl. 24, 45, 94, 133) the title is its Croatian one. In čl. 134 the items after the new "
        "g) carry the Latin letters 5/25 gives them after the Cyrillic а)–ф).",
        "Kept as printed: new paragraphs numbered '(2)', '(3)' after an unnumbered first paragraph (čl. 14a, 109, 135), "
        "as the amending laws print them; čl. 5 st. (10) has no comma after 'библиотекар'.",
    ],
    "zakon-o-srednjem-obrazovanju-i-odgoju": [
        "Applying 11/20 (Serbian): čl. 1 (čl. 127 st. (2) item c) replaced); čl. 2–3 not applied.",
        "Applying 8/21 (Serbian): čl. 1 (čl. 46 st. (3) replaced), čl. 2 (čl. 63 st. (2) and (5): words), čl. 3 "
        "(čl. 101: new st. (14), (15)), čl. 4 (new čl. 101a), čl. 5 (čl. 109 st. (1): a gazette citation deleted), čl. 6 "
        "(čl. 111 st. (3) replaced), čl. 7 (čl. 114: new st. (2), renumbering), čl. 8 (čl. 115: new st. (4), (5), words "
        "deleted from the former st. (4), renumbering), čl. 9 (čl. 124 st. (2), (3) replaced), čl. 10 (čl. 131 st. (1) "
        "replaced), čl. 11 (new čl. 131a), čl. 12 (čl. 132: new st. (4)), čl. 13 (new čl. 136a), čl. 14 (čl. 137: st. (3) "
        "replaced, new st. (4), renumbering), čl. 15 (čl. 139: the same); čl. 16–18 are its own transitional and final "
        "provisions, not applied. The Constitutional Court of FBiH held čl. 16 (the mandates of school boards and "
        "directors ended) not in accordance with the FBiH Constitution (U-30/21 of 9. 2. 2022, 6/22); 10/22 čl. 17 also "
        "deletes it.",
        "Applying 11/21 (Serbian): čl. 1 (čl. 63 st. (2), (5); it quotes 'почетка првог полугодишта' where the text, as "
        "8/21 left it, reads 'почетка другог полугодишта': applied to those words), čl. 2 (čl. 130: words added after "
        "the first 'директора', 'in the second line'), čl. 3 (čl. 131a replaced, with its new title), čl. 4 (čl. 143: "
        "new st. (3)); čl. 5 not applied.",
        "Applying 22/21 (Bosnian): čl. 1 (čl. 100: title changed, new st. (2)), čl. 2 (čl. 106 st. (1) replaced), čl. 3 "
        "(čl. 126 st. (2): words added; the comma it asks for is already printed), čl. 4 (čl. 136 st. (1) replaced); "
        "čl. 5 not applied.",
        "Applying 5/22 (Croatian): čl. 1 (čl. 112: words replaced), čl. 2 (čl. 160 replaced, with its title); čl. 3–4 "
        "not applied.",
        "Applying 10/22 (Serbian): čl. 1 (čl. 15 st. (2)), čl. 2 (čl. 42 st. (7): words, new st. (9), st. (9) becomes "
        "(10)), čl. 3 (čl. 50 st. (4)), čl. 4 (čl. 60 st. (4)), čl. 5 (čl. 64 st. (3)), čl. 6 (čl. 101 st. (4) d)), čl. 7 "
        "(čl. 124 st. (1)–(3)), čl. 8 (new čl. 125a), čl. 9 (čl. 126 item g)), čl. 10 (čl. 129: words in st. (10), st. (15) "
        "replaced; it prints 'ставa' with a Latin final 'a', kept), čl. 11 (čl. 130: words, new st. (2)), čl. 12 (new "
        "čl. 135a), čl. 13 (čl. 140 st. (5)), čl. 14 (čl. 143: new item у), the former у) becomes в)); čl. 15–18 not "
        "applied (čl. 17 deletes 8/21 čl. 16).",
        "Applying 11/22 (Serbian): čl. 1 (čl. 160: new st. (3)); čl. 2–3 not applied.",
        "Applying 9/23 (Serbian): čl. 1 (čl. 160: new st. (4)); čl. 2–3 not applied.",
        "Applying 12/23 (Serbian): čl. 1 (čl. 28: new st. (5), (6)), čl. 2 (new čl. 34a), čl. 3 (new čl. 165a); čl. 4–5 "
        "not applied.",
        "Applying 5/25 (Croatian): čl. 1 (čl. 13 st. (5): a sentence added), čl. 2 (čl. 24: new st. (6)), čl. 3 (čl. 35 "
        "st. (1)), čl. 4 (new čl. 35a), čl. 5 (čl. 36: words of the title, st. (2) replaced, st. (3) deleted, st. (4) "
        "becomes (3)), čl. 6 (čl. 42 st. (7)), čl. 7 (čl. 44 item a)), čl. 8 (čl. 46: st. (2) replaced, words in st. (3), "
        "st. (4) deleted), čl. 9 (čl. 50 replaced, with its title), čl. 10 (čl. 63 st. (2): two insertions), čl. 11 "
        "(čl. 64 st. (3)), čl. 12 (čl. 65: new st. (3)), čl. 13 (čl. 86: '30' becomes '19'), čl. 14 (new čl. 94a), čl. 15 "
        "(čl. 95: words in st. (1), item c) and st. (5) deleted), čl. 16 (čl. 101 st. (1), (2), (4) f) twice, (4) g); it "
        "puts its words after 'prelazak uposlenika,' with a comma that item g) does not print, so the comma was added "
        "with them), čl. 17 (čl. 101a st. (1)–(3)), čl. 18 (čl. 103), čl. 19 (čl. 111 st. (1), (3)), čl. 20 (čl. 112 "
        "replaced, with its title), čl. 21 (čl. 122 st. (3)), čl. 22 (čl. 125a deleted: 'Članak 125a. briše se.'), čl. 23 "
        "(čl. 127 st. (2)), čl. 24 (čl. 131a st. (4)), čl. 25 (čl. 132 st. (3)), čl. 26 (čl. 135a deleted: 'Članak 135a. "
        "briše se.'), čl. 27 (čl. 159: new st. (2), (3)), čl. 28 (čl. 161 st. (3)), čl. 29 (čl. 163 st. (2)), čl. 30 "
        "(čl. 164 replaced, with its title), čl. 31 (čl. 165 replaced; its quotation opens with a doubled '„„' and item "
        "k) ends '132..', kept; it prints no title, so the Cyrillic title stays); čl. 32–34 not applied. čl. 125a and "
        "135a are kept with their titles and emptied (meta.json 'repealed'): the amending law deletes them without "
        "renumbering.",
        "Applying 18/25 (Bosnian): čl. 1 (čl. 87: words in st. (5), new st. (6)), čl. 2 (čl. 159: new st. (4)); čl. 3 not "
        "applied.",
        "Kept as printed: new paragraphs numbered '(2)' after an unnumbered first paragraph (čl. 100, 130, 159), as the "
        "amending laws print them; list items whose punctuation follows the amending law (čl. 127 c) without a comma, "
        "čl. 126 g) and 143 у) ending in a full stop inside the list, čl. 46 st. (3) without a final full stop).",
    ],
    "zakon-o-visokom-obrazovanju": [
        "22/21 is not an amendment: the Assembly's authentic interpretation (item 1140, broj 01-02-314-17/21 of "
        "22. 12. 2021) of čl. 68 st. (9) of the law as published in 7/16, 10/16, 5/17, 15/17, 15/19, 9/20 and 17/21 "
        "(the limit on repeated appointments applies from that law's entry into force and does not count appointments "
        "under earlier rules). In this consolidated text čl. 68 has three paragraphs; which provision the "
        "interpretation now concerns (probably čl. 71 st. (9), a dean appointed at most twice) is not settled here.",
        "Applying 5/22 (Croatian): čl. 1 (čl. 106: new st. (5)–(8)); čl. 2–3 not applied.",
        "Applying 11/22 (Serbian, Cyrillic): čl. 1 (čl. 106: new st. (5) in Cyrillic, st. (5)–(8) become (6)–(9), "
        "'sukladno mogućnostima' replaced in st. (7) (the law quotes the words in Cyrillic; the Latin words of the text "
        "were replaced), cross-references renumbered in st. (8) and (9)); čl. 2–3 not applied.",
        "Applying 16/22 (Bosnian): čl. 1 (čl. 9 st. (4) e)), čl. 2 (čl. 20 st. (1): 'Vlada' becomes 'Skupština'), čl. 3 "
        "(čl. 21: the same in st. (1), st. (2) deleted, renumbering, words added in the new st. (2)), čl. 4 (čl. 23: new "
        "st. (6), renumbering), čl. 5 (čl. 24 st. (6)), čl. 6 (čl. 27: new st. (9)–(11), renumbering, st. (13) replaced), "
        "čl. 7 (čl. 28: st. (1), (2) replaced, words in st. (3), new st. (4), (5)), čl. 8 (čl. 29 st. (2)), čl. 9 (čl. 30: "
        "words in st. (1), st. (2), (3) replaced, words in st. (4), new st. (6), (7)), čl. 10 (čl. 31 st. (7): 'šest' "
        "becomes 'pet'), čl. 11 (čl. 43 st. (3)), čl. 12 (čl. 52: 'javne' deleted in st. (3), st. (4) replaced), čl. 13 "
        "(čl. 59 st. (3)), čl. 14 (čl. 62 replaced), čl. 15 (čl. 67 st. (4)), čl. 16 (čl. 71 st. (8)), čl. 17 (čl. 80 "
        "st. (12) deleted), čl. 18 (čl. 92 st. (3): gazette numbers added; no punctuation given, a comma put after "
        "'23/20'), čl. 19 (čl. 96 st. (3)), čl. 20 (čl. 106: new st. (10), (11)), čl. 21 (čl. 155: new st. (11)); "
        "čl. 22–27 are its own transitional and final provisions, not applied. čl. 12 replaces čl. 52 st. (4), which said "
        "that the rector chairs the senate, with a rule on retirement: applied as written (a lead, not a reading).",
        "Applying 5/25 (Croatian): čl. 1 (čl. 106: new st. (12), (13)); čl. 2 not applied.",
        "Applying 14/25 (Bosnian): čl. 1 (čl. 2 st. (1) jj) and kk): '/komentorstvo(m)' added in four places), čl. 2 "
        "(čl. 13: new st. (4)), čl. 3 (čl. 24: new st. (6), the former st. (6) becomes (7) and is replaced), čl. 4 (čl. 25 "
        "st. (1): words deleted; it quotes 'u daljnjem tekstu' where the text reads 'u daljem tekstu'), čl. 5 (čl. 27 "
        "st. (13)), čl. 6 (čl. 29 st. (2)), čl. 7 (čl. 31 replaced), čl. 8 (new čl. 31a), čl. 9 ('web' becomes 'internet' "
        "in čl. 45 st. (2), čl. 71 st. (3), čl. 75 st. (2), čl. 125 st. (2) and (3)), čl. 10 (čl. 51 item p)), čl. 11 "
        "(čl. 62: new st. (3), renumbering, new st. (6), (7)), čl. 12 (čl. 67 st. (1)), čl. 13 (čl. 70 st. (3) c)), "
        "čl. 14 (new čl. 75a), čl. 15 (čl. 77 st. (3), two places), čl. 16 (čl. 80: st. (1) a), b), st. (2) d), st. (4), "
        "four changes in st. (6)), čl. 17 (čl. 83 st. (5)), čl. 18 (čl. 87: new st. (3), (4), st. (3) becomes (5)), "
        "čl. 19 (čl. 89: st. (1) replaced, new st. (2)–(6), the former st. (2)–(4) become (7)–(9); the law does not say "
        "so of the former st. (2), which the numbering requires), čl. 20 (čl. 98: new st. (8)–(10)), čl. 21 (čl. 101 "
        "replaced, with its title), čl. 22 (čl. 102: new st. (4)), čl. 23 (čl. 106 st. (6)), čl. 24 (čl. 107 st. (2): "
        "'54' becomes '55' twice), čl. 25 (čl. 112 st. (1)), čl. 26 (čl. 121: new st. (6)–(8)), čl. 27 (čl. 122 st. (3), "
        "(4) deleted), čl. 28 (čl. 124 replaced, with its title), čl. 29 (čl. 130 st. (1): 'u pravilu' deleted), čl. 30 "
        "(čl. 131: st. (1)–(3) changed, new st. (4)–(8), the former st. (4), (5) become (9), (10)), čl. 31 (čl. 138: new "
        "st. (8)), čl. 32 (čl. 149: words in st. (1), new st. (2), (3), renumbering), čl. 33 (new čl. 150a and 150b, whose "
        "headings it prints without the word 'Član'), čl. 34 (čl. 151 st. (1): items a), b) deleted, c)–e) relettered "
        "a)–c), new d), e)), čl. 35 (čl. 152 item h)), čl. 36 (čl. 155: st. (2) year changed, st. (7), (9) replaced, "
        "st. (10) deleted, st. (11) becomes (10)); čl. 37–40 not applied (bylaws, alignment of internal acts, a "
        "consolidated text, entry into force).",
        "Kept as printed: čl. 9 st. (4) e) and čl. 151 c) end in a full stop inside the list; čl. 152 h) begins 'Ako' "
        "with a capital; 'mentora/ komentora' with the space the gazette prints.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only and slug != args.only:
            continue
        if build(slug, args.offline):
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
