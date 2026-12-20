#!/usr/bin/env python3
"""Ingests the spatial planning and construction law of Tuzlanski kanton (roadmap phase 5; MH-172) from Službene novine
Tuzlanskog kantona.

  python3 scripts/corpus/tk_spatial.py [--offline]

  * Zakon o prostornom uređenju i građenju, 6/11 (item 126, Croatian edition; 185 articles; it repealed the Zakon o
    prostornom uređenju 3/05 and the Zakon o građenju 3/05, čl. 184), with the amending laws 4/13, 15/13, 3/15, 2/16,
    4/17, 22/22, 20/23 and 7/26 applied by amend.py (scripts/corpus/amendments/canton-tuzlanski-<slug>.json). No
    consolidated text has been published (20/23 čl. 20 authorises the Legislative Commission to establish one).

The issues are read as tk_education.py reads them (MH-166): the issue's text layer joined into paragraphs with every
hyphen at a line end kept, the act cut from its title ('Z A K O N') to the next item number, lines broken at a column
or page end rejoined, the articles split, and every text an edit inserts checked word for word against the amending act
in its issue. This recipe adds the issues and the act to tk_education's tables, and two things of its own:

  * Source. Since December 2026 the Assembly's site (skupstinatk.gov.ba) answers with a proof-of-work check page
    ('Security Check Required', ALTCHA) and resets requests for the gazette files; the check is not bypassed. The
    issues are read from the Wayback Machine's captures of the Assembly's own file URLs (web.archive.org/web/<time>id_/
    <url>, the file as the site served it); meta.json names both.
  * 2/16 draws its text in fonts without a usable ToUnicode map (as 9/15 does, tk_education GLYPH_ISSUES): glyph id
    + 29 is the ASCII character, and the Croatian letters and quotation marks of the amending law are read from their
    words (GLYPHS_216).

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
import usk_education as usk  # noqa: E402

SLUG = "zakon-o-prostornom-uredjenju-i-gradjenju"
WAYBACK = "https://web.archive.org/web/"

# issue: (file on the Assembly's site, masthead line), as tk_education.ISSUES; WAYBACK_TIMES: the capture read
tk.ISSUES.update({
    "6/11": ("2011/Sluzbene_TK_broj_6.pdf",
             "GODINA 18 • TUZLA, SUBOTA, 30. TRAVNJA 2011. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 6"),
    "4/13": ("2013/SluzbeneNovineTK BR.4-2013.pdf",
             "GODINA 20 • TUZLA, PONEDJELJAK, 29. TRAVNJA 2013. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 4"),
    "15/13": ("2013/Sluzbene novine TK br. 15 - 2013.pdf",
              "GODINA 20 • TUZLA, PONEDJELJAK, 18. NOVEMBAR 2013. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 15"),
    "3/15": ("2015/SluzbeneNovineTK BR.3-2015.pdf",
             "GODINA 22 • TUZLA, UTORAK 31. OŽUJAK 2015. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 3"),
    "2/16": ("2016/SluzbeneNovineTK BR.2-2016.pdf",
             "GODINA 23 • TUZLA, PETAK, 12. VELJAČE 2016. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 2"),
    "4/17": ("2017/Sluzbene novine TK br. 4 - 2017.pdf",
             "GODINA 24 • TUZLA, PONEDJELJAK, 06. OŽUJKA 2017. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 4"),
    "22/22": ("2022/SlubenenovineTKBR222022.pdf",
              "GODINA 29 • TUZLA, PETAK, 30. DECEMBAR 2022. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 22"),
    "20/23": ("2023/Slu%C5%BEbenenovineTKBR.20-20223.pdf",
              "GODINA 30 • TUZLA, ČETVRTAK, 21. DECEMBRA 2023. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 20"),
    "7/26": ("2026/Sluzbene_novine_TK_BR_7-2026.pdf",
             "ГОДИНА 33 • ТУЗЛА, ЧЕТВРТАК, 7. МАЈ 2026. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • BROJ 7"),
})
tk.DATES.update({"6/11": "2011-04-30", "4/13": "2013-04-29", "15/13": "2013-11-18", "3/15": "2015-03-31",
                 "2/16": "2016-02-12", "4/17": "2017-03-06", "22/22": "2022-12-30", "20/23": "2023-12-21",
                 "7/26": "2026-05-07"})
WAYBACK_TIMES = {"6/11": "20240808005054", "4/13": "20240808053103", "15/13": "20240809054959",
                 "3/15": "20240808010746", "2/16": "20240808033553", "4/17": "20240808060728",
                 "22/22": "20240809040607", "20/23": "20240808015227", "7/26": "20260818141733"}

_issue_url = tk.issue_url


def issue_url(number: str) -> str:
    """The Wayback Machine's capture of the issue's URL on the Assembly's site."""
    if number in WAYBACK_TIMES:
        return f"{WAYBACK}{WAYBACK_TIMES[number]}/{_issue_url(number)}"
    return _issue_url(number)


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    url = issue_url(number)
    if number in WAYBACK_TIMES:   # 'id_': the file as captured, without the archive's banner
        url = url.replace(WAYBACK_TIMES[number] + "/", WAYBACK_TIMES[number] + "id_/", 1)
    return usk.fetch(url, folder / "raw" / tk.raw_name(number), offline)


tk.issue_url = issue_url
tk.fetch = fetch

# 2/16: glyph ids of the letters and marks the amending law (item 205) uses beyond ASCII, each read from its words:
# 'članka', 'točka', 'Članak', 'Službene', 'Skupština', 'Alić', 'UREĐENJU', 'uređenju', and the quotation marks of
# '„Službene novine Tuzlanskog kantona“' and '„do 31.12.2015. godine”'.
GLYPHS_216 = {254: "č", 253: "Č", 229: "ž", 227: "š", 252: "ć", 264: "Đ", 255: "đ", 196: "„", 179: "“", 180: "”"}
tk.GLYPH_ISSUES = {"2/16"}


def glyph_char(gid: int) -> str:
    if 3 <= gid <= 97:
        return chr(gid + 29)
    return GLYPHS_216.get(gid, "�")


tk.glyph_char = glyph_char
# 2/16 prints the title 'ZAKON' with its letters unspaced
tk.TITLE = tk.TITLE + ("ZAKON",)

KEY = "ZAKONA O PROSTORNOM UREĐENJU"
ACT = {
    "title": "Zakon o prostornom uređenju i građenju",
    "issue": "6/11", "item": "126", "next": "127", "expected": 185,
    "consolidated_base": False,
    "end": "B o s n a i H e r c e g o v i n a",
    "amendments": [("4/13", KEY), ("15/13", KEY), ("3/15", KEY), ("2/16", KEY), ("4/17", KEY), ("22/22", KEY),
                   ("20/23", KEY), ("7/26", KEY)],
    "check": "spatial",
}

# The act's divisions: seven parts, each printed as a label on a line of its own ('1. dio') over a title in capitals
# (one or two lines), most with numbered chapters ('I. NAČELA'); the first articles (čl. 1, 2) under 'OPĆE ODREDBE'
# with no label. fetch_act.split_articles keeps the chapter title (or, in a part without chapters, the part's title) as
# `part` and leaves the label 'N. dio' as the last line of the article before. The recipe drops each label there,
# after checking it, and writes `part` as '<label> <TITLE>', followed by ' / <chapter>' within a chapter (as for the
# Posavski law, MH-163). (first article, label, title as printed, joined)
PARTS = (("čl. 1", None, "OPĆE ODREDBE"),
         ("čl. 3", "1. dio", "SUSTAV PLANIRANJA I UREĐENJA PROSTORA"),
         ("čl. 61", "2. dio", "PROVOĐENJE PLANSKIH DOKUMENATA"),
         ("čl. 77", "3. dio", "PROJEKTIRANJE, GRAĐENJE I VRŠENJE DRUGIH ZAHVATA U PROSTORU"),
         ("čl. 140", "4. dio", "UPOTREBA I ODRŽAVANJE GRAĐEVINE"),
         ("čl. 146", "5. dio", "NADZOR NAD PROVOĐENJEM ZAKONA I INSPEKCIJSKI NADZOR"),
         ("čl. 163", "6. dio", "KAZNENE ODREDBE"),
         ("čl. 179", "7. dio", "PRIJELAZNE I ZAVRŠNE ODREDBE"))
_act_articles = tk.act_articles


def act_articles(raw: bytes, act: dict):
    articles, report = _act_articles(raw, act)
    if act is not ACT:
        return articles, report
    lines, _ = tk.issue_lines(raw, act["issue"])
    text = " ".join(lines[lines.index(act["item"]):lines.index(act["next"])])
    ids = [a["article"] for a in articles]
    starts = {first: (label, title) for first, label, title in PARTS}
    current = None
    fixed = []
    for i, a in enumerate(articles):
        if a["article"] in starts:
            label, title = starts[a["article"]]
            printed = (f"{label} {title}" if label else title)
            if printed + " " not in text:
                raise SystemExit(f"{SLUG}: no division title {printed!r} above {a['article']}")
            if label:   # the label left at the end of the article before
                before = articles[i - 1]["paragraphs"]
                if not before[-1].endswith("\n" + label):
                    raise SystemExit(f"{SLUG}: no label {label!r} at the end of {ids[i - 1]}")
                before[-1] = before[-1][:-len(label) - 1]
                fixed.append(f"{label!r} from the end of {ids[i - 1]}")
            current = printed
        chapter = a.get("part")
        if chapter and (chapter == starts.get(a["article"], (None, None))[1] or chapter in current):
            chapter = None   # a part without chapters: split_articles kept the part's own title
        if chapter and not chapter.split()[0].rstrip(".") in ("I", "II", "III", "IV", "V", "VI", "VII"):
            if current.endswith(chapter):
                chapter = None
            else:
                raise SystemExit(f"{SLUG}: {a['article']}: unexpected part {chapter!r}")
        a["part"] = current + (f" / {chapter}" if chapter else "")
        a.update({k: a.pop(k) for k in ("section", "heading", "paragraphs") if k in a})   # key order of split_articles
    report["parts"] = fixed
    return articles, report


tk.act_articles = act_articles

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Tuzlanskog kantona as the Assembly of Tuzlanski kanton posts them "
    "(skupstinatk.gov.ba, 'Službene novine TK', files under /Dokumenti/sl_novine/<year>/), read from the Wayback "
    "Machine's captures of those URLs (source_urls: web.archive.org/web/<capture time>/<the Assembly's URL>; the files "
    "fetched with 'id_', as the site served them): since December 2026 the Assembly's site answers automated requests "
    "with a proof-of-work check page ('Security Check Required') and resets requests for the files, and the check was "
    "not bypassed (corpus/SOURCES.md). The Government's list 'zakoni-tk' (vladatk.gov.ba) links a file "
    "'6_Zakon o prostornom uredjenju i gradjenju.pdf' that returns 404. 6/11, 4/13, 3/15, 2/16 and 4/17 are Croatian "
    "editions, 15/13, 22/22 and 20/23 Bosnian, 7/26 Serbian (Cyrillic); the words each amending law inserts keep its "
    "wording.")

CHECK = (
    "Amendment check (2026-12-20): the Assembly's chronological registers of Službene novine TK for 1994–2025 (Hronološki "
    "registar, listing every act of each issue) were searched for every law on spatial planning, building and "
    "legalisation ('prostorn', 'građen', 'gradnj', 'građevin', 'urbanis', 'legalizac', 'izgrađen' and their Cyrillic "
    "forms; the 2006–2008 registers in a Latin YU font, 'ure|enju'). They list the law (2011, item 126 of 6/11) and its "
    "amending laws 4/13 (item 271), 15/13 (item 517), 3/15 (item 225), 2/16 (item 205), 4/17 (item 169), 22/22 (item "
    "1167) and 20/23 (item 1127), and no consolidated text; the earlier Zakon o prostornom uređenju and Zakon o gradnji "
    "(2005, items 89, 90; 6/11 čl. 184 names them as 3/05) are repealed. The text of the issues 1/26 to 8/26 (the "
    "Wayback Machine's captures; 2/26 is captured only in part and was not read) was searched for 'prostornom uređenju "
    "i građenju' / 'просторном уређењу и грађењу': 7/26 (item 511) amends the law; 3/26 (the Zakon o uvjetima i "
    "postupku legalizacije bespravno izgrađenih građevina, prečišćeni tekst, čl. 26) and 7/26 cite it as '6/11, 4/13, "
    "15/13, 3/15, 2/16, 4/17, 22/22 i 20/23', so no amending law was published before them. Not checked: the issues "
    "after 8/26 (9/26–14/26 were on the Assembly's site on 2026-12-20 for MH-168 but are not captured, and the site now "
    "refuses automated requests).")

NOTES: list[str] = []


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    tk.ACTS[SLUG] = ACT
    tk.SOURCE_NOTES[SLUG] = SOURCE_NOTE
    tk.CHECKS["spatial"] = CHECK
    tk.NOTES[SLUG] = NOTES
    return tk.build(SLUG, args.offline)


if __name__ == "__main__":
    sys.exit(main())
