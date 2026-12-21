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

  * Source. On 2026-12-20 the Assembly's site (skupstinatk.gov.ba) answered with a proof-of-work check page
    ('Security Check Required', ALTCHA) and reset requests for the gazette files; the check was not bypassed. The
    issues are read from the Wayback Machine's captures of the Assembly's own file URLs (web.archive.org/web/<time>id_/
    <url>, the file as the site served it); meta.json names both. The site answered normally again on 2026-12-21,
    and its file of 7/26 is the capture byte for byte (MH-741).
  * 2/16 draws its text in fonts without a usable ToUnicode map (as 9/15 does, tk_education GLYPH_ISSUES): glyph id
    + 29 is the ASCII character, and the Croatian letters and quotation marks of the amending law are read from their
    words (GLYPHS_216).

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import hashlib
import json
import sys
import urllib.error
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


# SHA-256 of the files MH-172 read (corpus/sources/canton-tuzlanski.md). MH-741 (2026-12-21): the Wayback Machine now
# serves 2/16 cut at 5 MiB, and the Assembly's site, open again, serves all nine files byte for byte as captured.
SHA256 = {
    "6/11": "bad3e287e0484a5a3d8c746fb2dd4a753e8381a80d1b9c8c1dac2f58e52e4f59",
    "4/13": "30df2c82b6be1df7d0ba7475387ef762b7f5ef23fc956958d766b5ece943690b",
    "15/13": "a5abe63a6f94102df1a71294c096b3c5197aa23edaf78cbd40aa1ec749722a1c",
    "3/15": "080cf149075db8c1301a2e8b2e7a7eea9d2756bbcb80688add39f76294ef56c8",
    "2/16": "e10d31d7a8c4ef3f2aecf0535aa40349cb990008f792b5f4ab8bcd53f65c1d35",
    "4/17": "a8b07df95c9e149a8a20332ee6c6960914e02e27bc368117c909e00fcdbd28de",
    "22/22": "989da917ba5b3ad0d2079236eacd91ddee1c8bb5d7217f798e8480d26db3ea93",
    "20/23": "d4b7e8a2868686fdcc0156ae3656f18bc40a21e009b40bfb4a06a54be6f8edd5",
    "7/26": "c2938abe6f0d6599fbb076fa61559346e884102adb339fed1f8aadbdef0840bd",
}


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    """The issue from its Wayback capture; where that fails or is not the file MH-172 read (a cut capture), from the
    Assembly's own URL, which must then be that file."""
    url = issue_url(number)
    if number in WAYBACK_TIMES:   # 'id_': the file as captured, without the archive's banner
        url = url.replace(WAYBACK_TIMES[number] + "/", WAYBACK_TIMES[number] + "id_/", 1)
    path = folder / "raw" / tk.raw_name(number)
    try:
        raw = usk.fetch(url, path, offline)
    except urllib.error.URLError as error:   # the archive refusing (429) or failing (500)
        print(f"{number}: capture not read ({error}); the Assembly's file", file=sys.stderr)
        raw = b""
    if offline or hashlib.sha256(raw).hexdigest() == SHA256.get(number, hashlib.sha256(raw).hexdigest()):
        return raw
    raw = usk.fetch(_issue_url(number), path, offline)
    if hashlib.sha256(raw).hexdigest() != SHA256[number]:
        sys.exit(f"{number}: neither the capture nor the Assembly's file is the file read in MH-172")
    return raw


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
    "repealed": {"čl. 180": {"by": "15/13 čl. 31", "footnote": "Član 180. briše se."}},
    # references the layout broke before an article or indent number, which it reads as a list item '91.' (penal
    # provisions čl. 164, 166, 169, 171, 172; čl. 152 'alineja' / '1. do 4.'), and čl. 26 item f) broken before its
    # dash ('posebnih obilježja' / '– urbanistički plan')
    "rejoin": (("unutar područja posebnih obilježja", "– urbanistički plan, ako je"),
               ("ako u odredbama alineja", "1. do 4. ovog članka"),
               ("nije nadležan za takve slučajeve (članak", "65. stavci 1. i 2."),
               ("promjenu investitora u propisanom roku (članak", "91. stavak 10.),"),
               ("izvrši obvezni pregled (članak", "91. stavak 11.),"),
               ("u određenom roku (članak", "106. stavak 3.)."),
               ("definiranim projektom (članak", "94. stavak 5. alineja 4.),"),
               ("građevinsku knjigu (članak", "94. stavak 5. alineja 9.),")),
    # čl. 25 st. (1): the group titles 'B) …' and 'C) …', which the layout joins to the last indent of the group
    # before ('- urbanistički plan B) Detaljni planski dokumenti:'); each starts a line, as 'A) Razvojni planovi:' does
    "item_breaks": ("B) Detaljni planski dokumenti:", "C) Drugi planski dokumenti:"),
    # čl. 54 st. (3): the end of a line justified by spacing its letters, which the layout step reads with a space
    # after every letter
    "respaced": (("a n a j k a s n i j e d o t e h n i č k o g p r i j e m a z a v r š e n e g r a đ e v i n e .",
                  "a najkasnije do tehničkog prijema završene građevine."),),
    # Faults of the amending texts as read, corrected before the words the edits insert are checked against them
    # (issue, as read, as printed). 15/13 čl. 18 (the new čl. 109): the issue draws each indent's dash after the first
    # line of the indent, at the column's indent (x = 85 and 326 pt), and the '2' of 'm2' raised on the dash's line, so
    # the text layer reads 'upotrebi -- individualnog', '30 m -- 2 i visine'; each dash is put before its indent's first
    # line, as written '-' in 6/11. 20/23 čl. 14 prints its two new indents of čl. 114 as '“- ugovor … ili općine”, -
    # pisana … i sl.).“': the marks are left out and the comma kept between the indents.
    "amending_fixes": (
        ("15/13", "nije potrebno za: pomoćne građevine namijenjene redovnoj upotrebi -- individualnog",
         "nije potrebno za: - pomoćne građevine namijenjene redovnoj upotrebi individualnog"),
        ("15/13", "do 10 m3; staklenik za bilje bruto površine do 30 m -- 2 i visine",
         "do 10 m3; - staklenik za bilje bruto površine do 30 m2 i visine"),
        ("15/13", "terena; montažne objekte i kioske površine do 12 m -- 2; dječija igrališta i temelje stabilnih "
                  "dječijih igračaka; -- nadstrešnice za sklanjanje ljudi u javnom saobraćaju; -- reklamne panoe površine "
                  "do 12 m -- 2; sportske terene bez tribina koji su cijelom svojom -- površinom",
         "terena; - montažne objekte i kioske površine do 12 m2; - dječija igrališta i temelje stabilnih dječijih "
         "igračaka; - nadstrešnice za sklanjanje ljudi u javnom saobraćaju; - reklamne panoe površine do 12 m2; - "
         "sportske terene bez tribina koji su cijelom svojom površinom"),
        ("15/13", "slično); radove na stubištima, hodnicima i sl., na promjeni pristupa -- građevini",
         "slično); - radove na stubištima, hodnicima i sl., na promjeni pristupa građevini"),
        ("15/13", "sposobnostima; radove na zamjeni i dopuni opreme, ako je to u skladu sa -- namjenom građevine; "
                  "spomen-obilježja. -- (2)",
         "sposobnostima; - radove na zamjeni i dopuni opreme, ako je to u skladu sa namjenom građevine; - "
         "spomen-obilježja. (2)"),
        ("15/13", "sljedeće zahvate: radove redovnog održavanja i sanacije oštećene -- građevine, koji se mogu smatrati "
                  "radovima tekućeg održavanja; građenje individualne ili porodične grobnice, u skladu sa -- propisanim "
                  "lokalnim standardima; uređenje okućnice individualnog stambenog objekta za -- koji je",
         "sljedeće zahvate: - radove redovnog održavanja i sanacije oštećene građevine, koji se mogu smatrati radovima "
         "tekućeg održavanja; - građenje individualne ili porodične grobnice, u skladu sa propisanim lokalnim "
         "standardima; - uređenje okućnice individualnog stambenog objekta za koji je"),
        ("15/13", "do 3 m; postavljanje plastenika namijenjenih isključivo -- poljoprivrednoj proizvodnji; kablovske i "
                  "zračne priključke na niskonaponsku, PTT i -- CATV mrežu",
         "do 3 m; - postavljanje plastenika namijenjenih isključivo poljoprivrednoj proizvodnji; - kablovske i zračne "
         "priključke na niskonaponsku, PTT i CATV mrežu"),
        ("20/23", "“- ugovor o zakupu", "- ugovor o zakupu"),
        ("20/23", "grada ili općine”, - pisana", "grada ili općine, - pisana"),
    ),
}

_amending_text = tk.amending_text


def amending_text(raw: bytes, key: str, number: str = "") -> str:
    """tk_education.amending_text, cut after the Assembly president's signature ('v.r.', 'с.р.'): 3/15 and 2/16 print
    'Broj:' inside the signature line, so the text it reads runs on to a later act of the issue."""
    text = _amending_text(raw, key, number)
    first = min(k for k in (text.find(w) for w in ("Članak 1.", "Član 1.", "Члан 1.")) if k >= 0)
    ends = [k for k in (text.find(" v.r.", first), text.find(" с.р.", first)) if k >= 0]
    return text[:min(ends) + 5] if ends else text


tk.amending_text = amending_text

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
    "fetched with 'id_', as the site served them): on 2026-12-20 the Assembly's site answered automated requests "
    "with a proof-of-work check page ('Security Check Required') and reset requests for the files, and the check was "
    "not bypassed (corpus/SOURCES.md); on 2026-12-21 it answered normally again, and its file of 7/26 is the capture "
    "byte for byte (MH-741). The Government's list 'zakoni-tk' (vladatk.gov.ba) links a file "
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
    "15/13, 3/15, 2/16, 4/17, 22/22 i 20/23', so no amending law was published before them. MH-741 (2026-12-21) "
    "downloaded the issues 1/26 to 14/26 from the Assembly's site, which answered normally again (its 7/26 and 8/26 are "
    "the captures byte for byte; 2/26 opened in full), and searched the text of 2/26 and 9/26 to 14/26 for the same "
    "words and their case forms and the tables of contents of 9/26 to 14/26 for every law, correction, consolidated text "
    "and judgment: 2/26 names the law only in the Government's work programme for 2026, which plans the amending law "
    "published in 7/26; 9/26 to 14/26 neither cite nor amend it (their only laws are 10/26 items 693 and 694, on weapons "
    "and police officers; the Constitutional Court of the Federation's opinion U-35/25 in 10/26 and judgment U-27/26 in "
    "13/26 concern fines on the Corridor 5c motorway and acts of the Assembly of Unsko-sanski kanton). Not checked: issues "
    "after 14/26 (the latest the site posts on 2026-12-21; 15/26 and later return 404).")

NOTES: list[str] = [
    "The original act: Službene novine Tuzlanskog kantona 6/11 (30. 4. 2011, Croatian edition), item 126, adopted by the "
    "Assembly on 28. 4. 2011 (Broj: 01-02-249-30/10); in force on the eighth day after publication (čl. 185). It repealed "
    "the Zakon o prostornom uređenju 3/05 and the Zakon o građenju 3/05 (čl. 184). No consolidated text has been "
    "published: 20/23 čl. 20 authorises the Assembly's Legislative Commission to establish one.",
    "Applying 4/13 (Croatian; 'Zakon o izmjeni Zakona o prostornom uređenju i građenju', item 271, adopted 19. 4. 2013, "
    "published 29. 4. 2013, in force on the eighth day): čl. 1 replaces čl. 181 st. (1) ('najkasnije do 31.12.2014. "
    "godine'); 3/15 (item 225, adopted 30. 3. 2015, published 31. 3. 2015), 2/16 (item 205, adopted 29. 1. 2016, published "
    "12. 2. 2016) and 4/17 (item 169, adopted 28. 2. 2017, published 6. 3. 2017), each Croatian and in force on the eighth "
    "day, move that date to 31.12.2015, 31.12.2016 and 31.12.2017.",
    "Applying 15/13 (Bosnian; 'Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju', item 517, adopted "
    "29. 10. 2013, published 18. 11. 2013, in force on the eighth day): čl. 1 (čl. 9 st. (2): words deleted with the two "
    "commas around them), čl. 2 (čl. 13 replaced, its title kept), čl. 3 (čl. 43 st. (3), (4)), čl. 4 (čl. 46: st. (7) "
    "deleted, st. (8)–(15) become (7)–(14), words put before 'O nacrtu detaljnog planskog dokumenta' in the new st. (10), "
    "which keeps its capital O), čl. 5 (čl. 50 st. (3): it quotes 'pet godina' where 6/11 prints 'pet godine'), čl. 6 "
    "(čl. 61 st. (4)), čl. 7 (čl. 62 st. (2): words in indent 4, new indents 5 and 6, words in indents 10 and 11), čl. 8 "
    "(čl. 65), čl. 9 (čl. 67: title, st. (1), new st. (3)–(5)), čl. 10 (čl. 68 st. (6)), čl. 11 (čl. 70: words deleted; it "
    "quotes 'itd.' where 6/11 prints 'i td.'), čl. 12 (čl. 71: title; 'zainteresovanih strana' in every case replaced by "
    "'strankama u postupku' in the same case, and 'idejni projekt' by 'priloženu dokumentaciju'; new st. (2), st. (2)–(5) "
    "become (3)–(6); a number in the new st. (3)), čl. 13 (čl. 83 st. (4): first sentence deleted), čl. 14 (čl. 91 st. (11) "
    "replaced), čl. 15 (čl. 94: new st. (2), st. (2)–(7) become (3)–(8), words added to the new st. (7)), čl. 16 (čl. 98: new "
    "first indent), čl. 17 (čl. 99: title, new st. (1), st. (1)–(3) become (2)–(4)), čl. 18 (čl. 109 replaced, its title "
    "kept), čl. 19 (čl. 113 st. (2): indent 3 deleted), čl. 20 (čl. 115 st. (2), (3), (6)), čl. 21 (čl. 125 st. (2); it "
    "quotes the words replaced in Bosnian), čl. 22 (čl. 127: words deleted from indent 9; quoted in Bosnian), čl. 23 "
    "(čl. 133: st. (4) replaced, st. (7), (8) deleted, st. (9), (10) become (7), (8)), čl. 24 (čl. 134: the label '(1)' put "
    "before its text, new st. (2)), čl. 25 (čl. 145 replaced, its title kept), čl. 26 (čl. 150 st. (5): item 1 with its "
    "three indents replaced by the one sentence it gives), čl. 27 (čl. 162), čl. 28 (čl. 166 st. (1): indent 8 deleted, a "
    "new indent 9), čl. 29 (čl. 172 st. (1) indent 3: it quotes 'stav (3)' where 6/11 prints 'stavak (3)'), čl. 30 (čl. "
    "175 st. (1): words added inside the parenthesis after 'stavak 2.'), čl. 31 (čl. 180 deleted without renumbering: the "
    "entry is kept with no text, meta.json 'repealed'); čl. 32 (entry into force) not applied. Text 15/13 writes keeps its "
    "Bosnian ('stava', 'člana', 'uslova', 'saglasnost') inside the Croatian act.",
    "Applying 22/22 (Bosnian; 'Zakon o dopuni …', item 1167, adopted and published 30. 12. 2022, in force on the eighth "
    "day): čl. 1 adds indent 6 to čl. 109 st. (4) (indent 5 keeps the full stop it ends with).",
    "Applying 20/23 (Bosnian; 'Zakon o izmjenama i dopunama …', item 1127, adopted 15. 12. 2023, published 21. 12. 2023, "
    "in force on the eighth day): čl. 1 (čl. 2: words at the end of tač. 31, new tač. 43), čl. 2 ('/grad' or '/gradski' "
    "after 'općina' or 'općinski' in every case form, in the provisions it lists; see the next note), čl. 3 (čl. 9 "
    "st. (2): 'a naročito' becomes 'i to', indent 4 replaced, new indents 7 and 8 after indent 6, which keeps its full "
    "stop), čl. 4 (čl. 50 st. (3): the full stop replaced by a comma and words added; the paragraph now ends without a "
    "full stop, as the amending law gives none), čl. 5 (new čl. 50a), čl. 6 (čl. 51 st. (1)), čl. 7 (čl. 62 st. (2): "
    "words added to indent 2, new indents 10 and 11), čl. 8 (čl. 69 st. (1)), čl. 9 (čl. 73: st. (2) replaced, new "
    "st. (3)), čl. 10 ('/bachelor inženjer sa minimalno 240 ECTS bodova' after 'diplomirani inženjer' in every case form, "
    "in the provisions it lists), čl. 11 (čl. 95 st. (1) replaced), čl. 12 (čl. 106 st. (4)), čl. 13 (čl. 109: st. (1) "
    "indent 1 replaced; st. (4): new indent 4, indents 4–6 become 5–7, indent 5 (now 6) replaced, without the full stop it "
    "had), čl. 14 (čl. 114: indents 6 and 7 of 'stav (1)', the article's one paragraph, which 6/11 prints without a "
    "number, and new st. (2)–(5)), čl. 15 (čl. 117: indent 3 deleted; indent 2 keeps its semicolon), čl. 16 (čl. 119: "
    "title, st. (2), (3) replaced, new st. (4), st. (4)–(6) become (5)–(7), words deleted from the new st. (5)), čl. 17 "
    "(čl. 131 st. (3), (4) replaced), čl. 18 (čl. 156 st. (6) replaced); čl. 19 (procedures not finally concluded are "
    "finished under the law as it stood before 20/23), čl. 20 (consolidated text) and čl. 21 (entry into force) not "
    "applied.",
    "20/23 čl. 2, read: a provision listed as 'u stavu (N)' is the paragraph's own sentences, without its indents and "
    "lettered items, which the article names separately where it means them ('u članu 34. … u stavu (1) istog člana i u "
    "alinejama 4., 6., 7. i 12. istog stava'; 'u članu 151. u stavu (2) i u alinejama 1., 2., 3., 4. i 6.'); an "
    "article without numbered paragraphs (čl. 13, 15, 22, 76, 112, 162, 182) is read whole; 'u članu 25. u stavu (1) u "
    "tački 1. u alineji 3.' is the third indent under 'A) Razvojni planovi'. The paragraph numbers are those of the text as "
    "15/13 left it and as 20/23 found it before its own later articles: 'u članu 119. u stavovima (4) i (7)' is read so "
    "(st. (4) as it stood before 20/23 čl. 16 renumbered it (5)); čl. 119 then had six paragraphs, so there is no "
    "st. (7) to change. Each listed provision holds the word at least once. The case form of 'grad' is read in the "
    "sentence of each word: 'općine/grada' (genitive singular), 'općine/gradovi' (nominative plural: 'Općine/gradovi su "
    "dužne', čl. 181 st. (1); 'općine/gradovi nemaju mogućnost', čl. 26 st. (2); 'te općine/gradovi donošenjem', čl. 20 "
    "st. (1)), 'općine/gradove' (accusative plural: 'od značaja za Federaciju, Kanton i općine/gradove', čl. 29 st. (1)), "
    "'općina/gradova' (genitive plural, also after 'dvije ili više'), 'općina/grad' (nominative singular: 'općina/grad je "
    "dužna', čl. 34 st. (5), čl. 35 st. (6); čl. 54 st. (4)), 'općini/gradu', 'općinu/grad', 'općinom/gradom', "
    "'općinama/gradovima', and 'gradsk-' with the ending of 'općinsk-' ('općinsko/gradsko vijeće', 'općinski/gradski "
    "načelnik', where the new čl. 50a writes 'općinski načelnik odnosno gradonačelnik'). Literal results kept: "
    "'dužne' after 'Općine/gradovi' (čl. 181 st. (1)). Provisions 20/23 did not list keep 'općina' (e.g. čl. 6, 46 st. (6), "
    "the indents of čl. 29 st. (1) it does not name).",
    "20/23 čl. 10, read: '/bachelor inženjer sa minimalno 240 ECTS bodova' in the case of the word before it ('diplomiranog "
    "inženjera/bachelor inženjera sa minimalno 240 ECTS bodova', 'diplomirane inženjere/bachelor inženjere …', "
    "'diplomiranih inženjera/bachelor inženjera …'), after every 'diplomirani inženjer' form of čl. 92 st. (2), (3), "
    "čl. 93 st. (2), čl. 94 st. (2), (7), čl. 95 st. (1) (then replaced by 20/23 čl. 11), čl. 131 st. (4) (then replaced by "
    "čl. 17) and čl. 147. 'u članu 107. u stavu (1)': st. (1) of čl. 107 holds no such word (its st. (2) does: 'uposlene "
    "diplomirane inženjere'), so nothing was changed there; st. (2) is kept as 6/11 prints it.",
    "Applying 7/26 (Serbian, Cyrillic; 'Закон о измјенама и допунама Закона о просторном уређењу и грађењу', item 511, "
    "adopted 28. 4. 2026, published 7. 5. 2026, in force on the eighth day): čl. 1 (čl. 62 st. (2) replaced, in Cyrillic), "
    "čl. 2 (čl. 65 st. (1): the words 15/13 put there become 'стручни акт који'), čl. 3 (čl. 67: the words 15/13 added to "
    "the title deleted, st. (3)–(5) deleted), čl. 4 (čl. 123: new st. (3) in Cyrillic, st. (3) becomes (4), 'и става (3)' "
    "added after 'stavka (2)' of the Croatian text), čl. 5 (čl. 156 st. (6): the gazette citation 20/23 put there deleted; "
    "7/26 quotes it in Cyrillic with the gazette's full name); čl. 6 (procedures not finally concluded continue under "
    "this law) and čl. 7 (entry into force) not applied. The act thus mixes Croatian, Bosnian and, in čl. 62 st. (2), "
    "čl. 65 st. (1), čl. 123 st. (3), (4), Serbian Cyrillic text.",
    "Kept as printed (6/11): 'UREÐENJE' with 'Ð' (U+00D0) in the chapter titles 'II. UREÐENJE PROSTORA' and 'III. "
    "ORGANIZACIJA SUSTAVA PROSTORNOG PLANIRANJA I UREÐENJA'; čl. 2 tač. 11 and 26 without a final full stop; čl. 46 "
    "st. (6) 'stručnih osobe'; čl. 114's indents ending in commas; the title of čl. 15 '(Gradnja infrastrukturnih sustava )' "
    "with a space; čl. 163–178 (penal provisions) and čl. 179–185 without titles. As the amending laws leave them: čl. 71 "
    "st. (2) without a final full stop (15/13); čl. 71 st. (4) citing 'roku iz stavka (2)' for the 8 days that 15/13 moved "
    "to st. (3); čl. 71 'stranka u postupku u postupku' (15/13 čl. 12 replaced 'zainteresirane strane' where 'u postupku' "
    "followed); čl. 46 st. (10) 'Ukoliko prostorni plan općine/grada nije donesen, O nacrtu …'; čl. 133 st. (4) and čl. 150 "
    "st. (5) item 1 without a final full stop (15/13); čl. 9 st. (2) and čl. 109 st. (4) with an indent ending in a full "
    "stop before the indents added after it; čl. 114 with an unnumbered first paragraph before st. (2)–(5).",
    "Layout corrections (tk_spatial.py): the division labels 'N. dio' moved from the end of the article before into `part` "
    "('<label> <TITLE> / <chapter>'); čl. 25 st. (1): the group titles 'B) Detaljni planski dokumenti:' and 'C) Drugi "
    "planski dokumenti:' put on lines of their own, as 'A) Razvojni planovi:' is printed (the layout joins each to the "
    "last indent of the group before); references the layout broke before an article number rejoined (čl. 152, 164, 166, "
    "169, 171, 172) and čl. 26 item f) rejoined before its dash; čl. 54 st. (3): the words 'a najkasnije do tehničkog "
    "prijema završene građevine.', justified by letter spacing, which the text layer reads with a space after each "
    "letter, read as words.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    tk.ACTS[SLUG] = ACT
    tk.SOURCE_NOTES[SLUG] = SOURCE_NOTE
    tk.CHECKS["spatial"] = CHECK
    tk.NOTES[SLUG] = NOTES
    if tk.build(SLUG, args.offline):
        return 1
    # tk_education's note on hyphens names its own issues; and the first publication, for the linter's deadline check
    path = tk.ROOT / "corpus" / tk.JURISDICTION / SLUG / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["notes"] = [n.replace("(in the issues 10/20 and 21/21 every line that ends in a hyphen ends in the first part "
                               "of a compound, 'одгојно-' / 'образовни')", "(in 6/11 every line of the act that ends in "
                               "a hyphen ends in the first part of a compound, 'urbanističko-' / 'tehnički')")
                     for n in meta["notes"]]
    meta["published"] = {"issue": "6/11", "date": tk.DATES["6/11"], "source": "the issue's masthead: '"
                         + tk.ISSUES["6/11"][1] + "'"}
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
