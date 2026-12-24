#!/usr/bin/env python3
"""Ingests the health care law of Tuzlanski kanton (roadmap phase 5; MH-168) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_health.py [--offline] [--only SLUG]

  * Zakon o zdravstvenoj zaštiti Tuzlanskog kantona, 12/25 (item 689, Serbian edition, in Cyrillic; 223 articles),
    with the Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti Tuzlanskog kantona, 2/26 (item 135, Croatian
    edition), applied by amend.py (scripts/corpus/amendments/canton-tuzlanski-<slug>.json).

The canton's issues are read as tk_education.py reads them (MH-166): the issue's text layer joined into paragraphs
with every hyphen at a line end kept, the act cut from its title ('З А К О Н') to the next item number, lines broken
at a column or page end rejoined, the articles split, and every text an edit inserts checked word for word against
the amending act in its issue. This recipe only adds the issues and the act to tk_education's tables and its notes.

MH-731 adds three laws on health institutions and health insurance (NEW_ACTS, below): the founder's law of the
Univerzitetski klinički centar Tuzla (9/97 with 1/98, 6/02), the law on the Smoluća centre for addicts (9/12) and the
Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona (14/99 with 15/13, 7/15, 14/16), read from the Wayback
Machine's captures of the Assembly's files (14/16 from a transcription of the gazette page).

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402

SLUG = "zakon-o-zdravstvenoj-zastiti-tuzlanskog-kantona"

tk.ISSUES.update({
    "12/25": ("2025/Sluzbene_novine_TK_BR_12-2025.pdf",
              "ГОДИНА 32 • ТУЗЛА, СРИЈЕДА, 13. АВГУСТ 2025. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 12"),
    "2/26": ("2026/Sluzbene_novine_TK_BR_2-2026.pdf",
             "GODINA 33 • TUZLA, ČETVRTAK, 12. VELJAČE 2026. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 2"),
})
tk.DATES.update({"12/25": "2025-08-13", "2/26": "2026-02-12"})

ACT = {
    "title": "Закон о здравственој заштити Тузланског кантона",
    "issue": "12/25", "item": "689", "next": "690", "expected": 223,
    "consolidated_base": False,
    # the signature block after čl. 223 ('БОСНА И ХЕРЦЕГОВИНА' … 'Жарко Вујовић, с.р.') is not part of the text
    "end": "БОСНА И ХЕРЦЕГОВИНА",
    # a penal provision's reference broken before an article number, which the layout reads as an item '175.'
    # (čl. 211 st. (1) item 23), čl. 213 item 2), čl. 215 item 12))
    "rejoin": (("(чланови од 172. до", "175. овог закона);"), ("(чланови од", "172. до 176. овог закона)."),
               ("(чланови од 172. до", "176. овог закона).")),
    "amendments": [("2/26", "ZDRAVSTVENOJ")],
    "check": "health",
}

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
    "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba). 12/25 is the "
    "Serbian edition (Cyrillic); the amending law 2/26 is in the Croatian edition (Latin), and the words it inserts "
    "keep its wording.")

CHECK = (
    "Amendment check (2026-12-20): the Assembly's chronological registers of Službene novine TK (Hronološki registar, "
    "listing every act of each issue; on the site for 1994–2025) were searched for every law on health care and health "
    "institutions ('zdravstv', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'klini', and "
    "their Cyrillic forms); the text of the issues 12/25–18/25 and of every issue of 2026 on the site (1/26 to 14/26; "
    "15/26 and later return 404 on 2026-12-20) was searched for the law's title in Latin and Cyrillic. The register of "
    "2025 lists the law as item 689 of 12/25 ('Zakon o zdravstvenoj zaštiti Tuzlanskog kantona 12/1433'); 2/26 (item "
    "135) is the only act that amends it; bylaws of 2026 cite it as '12/25' (1/26, 3/26, 8/26). The law names no earlier "
    "cantonal law it repeals. Not checked: issues after 14/26.")

NOTES = [
    "The amending law 2/26 (Croatian edition, Latin) was applied by two edits: čl. 1 replaces čl. 80 st. (4) with its "
    "Croatian text and deletes st. (5); čl. 2 inserts 'članak 140. stavak (2),' into čl. 220 'in the fourth line after "
    "the words „i stavak (2),”': the gazette page of 12/25 prints čl. 220 with 'члана 131. став (1) и став (2), члана' "
    "as its fourth line (its second line holds the other 'и став (2),', after 'члана 119. став (1)'), so the words go "
    "after 'члана 131. став (1) и став (2),', between the references to čl. 131 and čl. 142, in the nominative as 2/26 "
    "prints them. čl. 3 of 2/26 (entry into force on the eighth day after publication) is not part of the text.",
    "Recipe: scripts/corpus/tk_health.py, which reads the issues with tk_education.py's reader (the note on the text "
    "below names that module) and adds three corrections of the layout: the first division title 'I ОСНОВНЕ ОДРЕДБЕ', "
    "printed right under the act's title, given to čl. 1–5; the three section titles of division VIII printed between "
    "articles in sentence case ('Здравствене установе примарне здравствене заштите' above čl. 77, '… секундарне …' "
    "above čl. 89, '… терцијарне …' above čl. 102) moved from the end of the article before into `section`; and three "
    "penal items whose reference the layout broke before an article number ('(чланови од 172. до' / '175. овог "
    "закона);', čl. 211, 213, 215) rejoined.",
    "Kept as printed: čl. 201 numbers its paragraphs (1), (2), (2) and čl. 207 (1)–(6), (6), (7); čl. 62 prints an "
    "unnumbered sentence after st. (4) ('Уколико начелник/градоначелник не достави сагласност …'), kept as a line of "
    "st. (4); čl. 136, 196 and 211–223 have no title; 'Облик здравствних установа' (čl. 76 title), 'прузимање' (čl. "
    "201 title), Latin look-alike letters inside Cyrillic words ('лицa', 'свакo', "
    "'одраслa', 'oвисности', 'кажњенo', 'медицинскe-биохемијскe', …), and the lists that skip a letter (čl. 158 "
    "st. (1): а)–е), г)–и); čl. 161 st. (1): а)–д), ф)–х)).",
]


# Section titles of division VIII, printed between articles in sentence case with no number ('Здравствене установе
# примарне здравствене заштите' above čl. 77, '… секундарне …' above čl. 89, '… терцијарне …' above čl. 102), which
# fetch_act.split_articles leaves as the last line of the article before: each becomes the `section` of the articles
# under it, to the next section title or the end of the division.
SECTIONS = ("Здравствене установе примарне здравствене заштите", "Здравствене установе секундарне здравствене заштите",
            "Здравствене установе терцијарне здравствене заштите")


def sections(articles: list[dict]) -> list[str]:
    found, current, part = [], None, None
    for a in articles:
        if a.get("part") != part:
            current, part = None, a.get("part")
        if current:
            a["section"] = current
            a.update({k: a.pop(k) for k in ("heading", "paragraphs") if k in a})
        lines = a["paragraphs"][-1].split("\n")
        if lines[-1] in SECTIONS:
            current = lines[-1]
            a["paragraphs"][-1] = "\n".join(lines[:-1])
            found.append(f"{current!r} after {a['article']}")
    if len(found) != len(SECTIONS):
        raise SystemExit(f"{SLUG}: section titles found: {found}")
    return found


# The first division title, 'I ОСНОВНЕ ОДРЕДБЕ' (a Roman numeral and Cyrillic capitals, no full stop), comes right
# under the act's title, where fetch_act.split_articles keeps only a title that names its kind or number in Latin
# letters ('I. OPĆE ODREDBE'); it reads the later ones ('II ДРУШТВЕНА БРИГА …') between articles. The recipe gives it
# to the articles before 'II …' (čl. 1–5), after checking that the issue prints it there.
FIRST_PART = "I ОСНОВНЕ ОДРЕДБЕ"
_act_articles = tk.act_articles


def act_articles(raw: bytes, act: dict):
    articles, report = _act_articles(raw, act)
    if act is not ACT:
        if act.get("line_paragraphs"):
            report["continued"] = line_paragraphs(articles, act)
        return articles, report
    lines, _ = tk.issue_lines(raw, act["issue"])
    start = lines.index(act["item"])
    if lines[start:start + 8].count(FIRST_PART) != 1 or lines[lines.index(FIRST_PART) + 1] != "Члан 1.":
        raise SystemExit(f"{SLUG}: no title {FIRST_PART!r} above Члан 1.")
    leading = [a for a in articles[:next(i for i, a in enumerate(articles) if a.get("part"))]]
    if [a["article"] for a in leading] != [f"čl. {n}" for n in range(1, 6)]:
        raise SystemExit(f"{SLUG}: articles without a division title: {[a['article'] for a in leading]}")
    for a in leading:
        a["part"] = FIRST_PART
        a.update({k: a.pop(k) for k in ("heading", "paragraphs")})   # key order as split_articles writes it
    report["sections"] = sections(articles)
    return articles, report


tk.act_articles = act_articles


def line_paragraphs(articles: list[dict], act: dict) -> list[str]:
    """The laws of 1997 and 1999 number no paragraph and cite them by position ('stava 1. ovog člana'): each line that
    is not a list item ('- …') starts a paragraph, its items joined to it, except the lines act["continued"] names (the
    text of a seal printed on a line of its own under the sentence that introduces it), which stay in the paragraph
    above. split_articles reads such an article as one paragraph of lines; this splits it."""
    used = []
    for a in articles:
        out = []
        for line in "\n".join(a["paragraphs"]).split("\n"):
            if out and (line.startswith("- ") or line in act.get("continued", ())):
                out[-1] += "\n" + line
                if not line.startswith("- "):
                    used.append(f"{a['article']}: {line[:40]!r}")
            else:
                out.append(line)
        a["paragraphs"] = out
    missing = [c for c in act.get("continued", ()) if not any(c[:40] in u for u in used)]
    if missing:
        raise SystemExit(f"{act['title']}: continued lines not found: {missing}")
    return used


# ---------------------------------------------------------------------------------------------------------------
# MH-731: the canton's laws on health institutions and on the health insurance institute (follow-up of MH-168)
#
#  * Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla, 9/97 (item 410,
#    Bosnian and Croatian in one issue; the Bosnian text), with 1/98 (item 584) and 6/02 (item 89);
#  * Zakon o preuzimanju dijela osnivačkih prava i obaveza nad Centrom za rehabilitaciju ovisnika o psihoaktivnim
#    supstancama Smoluća, 9/12 (item 571, Serbian edition, Cyrillic);
#  * Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona, 14/99 (item 304, the Bosnian text), with 15/13 (item
#    521), 7/15 (item 384, Serbian edition) and 14/16 (item 979; read from a transcription of the gazette page).
#
# Source: the Assembly's whole issues, read from the Wayback Machine's captures of the Assembly's own file URLs (the
# site answers with a proof-of-work check page, which is not bypassed; tk_spatial.py, MH-172). 14/16 is captured only
# in part (5 MiB of 79 MB, unreadable): its amending law is transcribed from the scan of the gazette page that the
# Zavod zdravstvenog osiguranja Tuzlanskog kantona posts (scripts/corpus/transcribed/). The issues of 1997–2002 draw
# their text in Latin YU fonts ('SSTimesNewRomanPS', 'SSHelveticaNeue'), read with tk_education.LATIN_YU (their 'q',
# 'w', 'x' are the Latin letters: 'software', 'fax'); 7/15 draws every glyph twice at the same place (an overprint),
# so the second copy is dropped before the lines are joined.
# ---------------------------------------------------------------------------------------------------------------
WAYBACK = "https://web.archive.org/web/"
tk.ISSUES.update({
    "9/97": ("1997/sl_novine_9-1997.pdf", "Godina 4 - Broj 9 / Ponedjeljak, 21. juli/srpanj 1997. g. / TUZLA / "
             "Izdanje na bosanskom i hrvatskom jeziku"),
    "1/98": ("1998/sl_novine_1-1998.pdf", "Godina 5 - Broj 1 / Petak 6. februar/veljača 1998. g. / TUZLA / "
             "Izdanje na bosanskom i hrvatskom jeziku"),
    "14/99": ("1999/sl_novine_14-1999.pdf", "Godina 6 - Broj 14 / Ponedjeljak, 8. novembar/studeni 1999. g. / TUZLA / "
              "Izdanje na bosanskom i hrvatskom jeziku"),
    "6/02": ("2002/sl_novine_6-2002.pdf",
             "GODINA 9 • TUZLA, PONEDJELJAK, 13. MAJ/SVIBANJ 2002. GODINE • IZDANJE NA BOSANSKOM I HRVATSKOM JEZIKU • "
             "BROJ 6"),
    "9/12": ("2012/Sluzbene_novine_TK_broj_9.pdf",
             "GODINA 19 • TUZLA, PETAK, 3. AVGUST 2012. GODINE • IZDAWE NA SRPSKOM JEZIKU • BROJ - 9"),
    "15/13": ("2013/Sluzbene novine TK br. 15 - 2013.pdf",
              "GODINA 20 • TUZLA, PONEDJELJAK, 18. NOVEMBAR 2013. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 15"),
    "7/15": ("2015/Sluzbene novine TK br 7 2015.pdf",
             "ГОДИНА 22 • ТУЗЛА, ПОНЕДЕЉАК, 29. ЈУНИ 2015. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 7"),
    "14/16": ("2016/Sluzbene_novine_TK_br_14_2016.pdf", "Utorak, 27.12. 2016. god. (running head of p. 1137)"),
})
tk.DATES.update({"9/97": "1997-07-21", "1/98": "1998-02-06", "14/99": "1999-11-08", "6/02": "2002-05-13",
                 "9/12": "2012-08-03", "15/13": "2013-11-18", "7/15": "2015-06-29", "14/16": "2016-12-27"})
WAYBACK_TIMES = {"9/97": "20240808012219", "1/98": "20240808010323", "14/99": "20240808050009",
                 "6/02": "20240808020046", "9/12": "20240808011430", "15/13": "20240809054959",
                 "7/15": "20240808021338"}
tk.YU_ISSUES.update({"9/97": "latin", "1/98": "latin", "14/99": "latin", "6/02": "latin"})
OVERPRINTED = {"7/15"}
TRANSCRIBED = {"14/16": "canton-tuzlanski-zakon-o-izmjenama-i-dopunama-zakona-o-zavodu-zdravstvenog-osiguranja-14-16.txt"}
ZZO_COPY = "https://zzotk.ba/wp-content/uploads/2021/12/Izmjene-i-dopune-Zakona-o-zavodu-zdravstvenog-osiguranja.pdf"

_issue_url, _fetch, _issue_lines, _amending_text, _raw_name = (tk.issue_url, tk.fetch, tk.issue_lines,
                                                               tk.amending_text, tk.raw_name)


def raw_name(number: str) -> str:
    n, y = number.split("/")
    return f"Sluzbene_novine_TK_{n}-{'19' if int(y) > 90 else '20'}{y}.pdf"


def issue_url(number: str) -> str:
    """The Wayback Machine's capture of the issue's URL on the Assembly's site; for a transcribed issue, the copy the
    transcription was read from."""
    if number in TRANSCRIBED:
        return ZZO_COPY
    if number in WAYBACK_TIMES:
        return f"{WAYBACK}{WAYBACK_TIMES[number]}/{_issue_url(number)}"
    return _issue_url(number)


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    if number in TRANSCRIBED:
        return (HERE / "transcribed" / TRANSCRIBED[number]).read_bytes()
    if number in WAYBACK_TIMES:   # 'id_': the file as captured, without the archive's banner
        url = issue_url(number).replace(WAYBACK_TIMES[number] + "/", WAYBACK_TIMES[number] + "id_/", 1)
        return tk.usk.fetch(url, folder / "raw" / raw_name(number), offline)
    return _fetch(number, folder, offline)


def overprint_pages(raw: bytes) -> list:
    """pdf_text.page_lines of an issue that draws each glyph twice at the same place: the second copy dropped."""
    import io
    pdf_text = tk.usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    pages = []
    for page in reader.pages:
        seen, kept = {}, []
        for piece in interpreter.page(page):
            # the same glyph within 1.5 pt of one already drawn on the same line is the overprint's copy
            near = seen.setdefault((round(piece.y), piece.text), [])
            if not any(abs(piece.x0 - x) < 1.5 for x in near):
                near.append(piece.x0)
                kept.append(piece)
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(kept)))
    return pages


def issue_lines(raw: bytes, number: str):
    if number in OVERPRINTED:
        return tk.usk.joined_lines(overprint_pages(raw))
    return _issue_lines(raw, number)


def transcription(number: str) -> str:
    lines = [line for line in (HERE / "transcribed" / TRANSCRIBED[number]).read_text(encoding="utf8").splitlines()
             if not line.startswith(("#", "=== str."))]
    start = lines.index("Z A K O N")
    end = next(k for k in range(start, len(lines)) if lines[k].startswith("Broj:"))
    return " ".join(" ".join(lines[start - 2:end]).split())


def amending_text(raw: bytes, key: str, number: str = "") -> str:
    """tk_education.amending_text, cut after the Assembly president's signature ('v.r.', 'с.р.'), as tk_spatial.py
    does: in 7/15 the signature's 'Број:' shares a line with the president's name, so the text would run on to later
    acts of the issue."""
    if number in TRANSCRIBED:
        return transcription(number)
    text = _amending_text(raw, key, number)
    first = min(k for k in (text.find(w) for w in ("Član 1.", "Члан 1.")) if k >= 0)
    ends = [k for k in (text.find(" v.r.", first), text.find(" с.р.", first)) if k >= 0]
    return text[:min(ends) + 5] if ends else text


NEW_ACTS = {
    "zakon-o-preuzimanju-prava-osnivaca-nad-javnom-zdravstvenom-ustanovom-klinicki-centar-tuzla": {
        "title": "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla",
        "issue": "9/97", "item": "410", "expected": 26, "titles": ("ZAKON",), "consolidated_base": False,
        "end": "Predsjednik Skupštine Tuzlansko-podrinjskog kantona",
        "line_paragraphs": True,
        "continued": ("“Javna zdravstvena ustanova Univerzitetski klinički centar” “Tuzla” (u sredini).",),
        "syllable_breaks": ("cen-tra.", "pe-riod"),
        # words the amending laws divide at a line end, joined before their inserted words are checked
        "amending_fixes": (("1/98", "specijalisti-čke", "specijalističke"), ("1/98", "zdrav-stvene", "zdravstvene"),
                           ("6/02", "zdrav-stvene", "zdravstvene")),
        "amendments": [("1/98", "PREUZIMANJU PRAVA OSNIVA"), ("6/02", "PREUZIMANJU PRAVA OSNIVA")],
        "check": "ukc",
    },
    "zakon-o-preuzimanju-dijela-osnivackih-prava-i-obaveza-nad-centrom-za-rehabilitaciju-ovisnika-o-psihoaktivnim-supstancama-smoluca": {
        "title": ("Закон о преузимању дијела оснивачких права и обавеза над Центром за рехабилитацију овисника о "
                  "психоактивним супстанцама Смолућа"),
        "issue": "9/12", "item": "571", "next": "572", "expected": 12, "consolidated_base": False,
        "end": "Босна и Херцеговина Предсједник Скупштине",
        "amendments": [],
        "check": "smoluca",
    },
    "zakon-o-zavodu-zdravstvenog-osiguranja-tuzlanskog-kantona": {
        "title": "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona",
        "issue": "14/99", "item": "304", "expected": 28, "titles": ("ZAKON",), "consolidated_base": False,
        "end": "Bosna i Hercegovina Predsjednik",
        "line_paragraphs": True,
        # the seal's text, printed on a line of its own, and the next paragraph, which the layout joins to it
        "item_breaks": ("Bliže odredbe",),
        "continued": ("“Bosna i Hercegovina Federacija Bosne i Hercegovine Tuzlanski kanton Zavod zdravstvenog "
                      "osiguranja Tuzlanskog kantona Tuzla”",),
        "syllable_breaks": ("dokumenta-ciju", "istra-živanja", "izvrše-nih", "zdravs-tvenim", "zdravs-tvenog"),
        "amendments": [("15/13", "ZAVODU ZDRAVSTVENOG"), ("7/15", "ZAVODU ZDRAVSTVENOG"),
                       ("14/16", "ZAVODU ZDRAVSTVENOG")],
        "check": "zzo",
    },
}


UKC, SMOLUCA, ZZO = NEW_ACTS
_WAYBACK_NOTE = (
    "read from the Wayback Machine's captures of those URLs (source_urls: web.archive.org/web/<capture time>/<the "
    "Assembly's URL>; the files fetched with 'id_', as the site served them): since December 2026 the Assembly's site "
    "answers automated requests with a proof-of-work check page ('Security Check Required'), which was not bypassed "
    "(corpus/SOURCES.md).")
NEW_SOURCE_NOTES = {
    UKC: ("Source: the whole issues 9/97, 1/98 and 6/02 of Službene novine Tuzlansko-podrinjskog kantona / Tuzlanskog "
          "kantona as the Assembly posts them (skupstinatk.gov.ba, 'Službene novine TK', files under "
          "/Dokumenti/sl_novine/<year>/), " + _WAYBACK_NOTE + " Each issue prints every act twice, in Bosnian and then "
          "in Croatian ('Izdanje na bosanskom i hrvatskom jeziku'); the text here is the Bosnian one, and the amending "
          "laws' Bosnian texts were applied. The issues draw their text in Latin YU fonts (SSTimesNewRomanPS, "
          "SSHelveticaNeue; scripts/corpus/yu_fonts.py), read with tk_education.LATIN_YU ('~' č, '{' š, '}' ć, '|' đ, "
          "'`' and '‘' ž, '^' Č, '[' Š, '@' Ž …); their 'q', 'w', 'x' are the Latin letters ('software', 'fax')."),
    SMOLUCA: ("Source: the whole issue 9/12 of Službene novine Tuzlanskog kantona (Serbian edition, Cyrillic) as the "
              "Assembly posts it (skupstinatk.gov.ba, file 2012/Sluzbene_novine_TK_broj_9.pdf), " + _WAYBACK_NOTE +
              " The issue's laws are set in TimesNewRomanPSMT with a ToUnicode map (its masthead and running heads in "
              "Cyrillic YU fonts: 'IZDAWE' is 'ИЗДАЊЕ'); the act is the text layer as printed."),
    ZZO: ("Source: the whole issues 14/99, 15/13 and 7/15 of Službene novine Tuzlanskog kantona as the Assembly posts "
          "them (skupstinatk.gov.ba, 'Službene novine TK'), " + _WAYBACK_NOTE + " 14/99 prints the law in Bosnian and "
          "then in Croatian; the text here is the Bosnian one, read from its Latin YU fonts with tk_education.LATIN_YU. "
          "15/13 is a Bosnian edition, 7/15 a Serbian one (Cyrillic): the words 7/15 inserts keep its wording and "
          "script. 7/15 draws every glyph twice at the same place (an overprint): the second copy is dropped before the "
          "lines are joined (tk_health.overprint_pages). 14/16 (item 979, p. 1137, Bosnian edition) could not be read "
          "from the Assembly's file: the Wayback Machine serves only a capture of it cut at 5 MiB of 79 MB, which does "
          "not open. Its amending law was transcribed by hand from the scan of the gazette page that the Zavod "
          "zdravstvenog osiguranja Tuzlanskog kantona posts (zzotk.ba, 'Zakoni', "
          "wp-content/uploads/2021/12/Izmjene-i-dopune-Zakona-o-zavodu-zdravstvenog-osiguranja.pdf, page 4, a JPEG; "
          "its pages 1-3 are the pages of 15/13 and 7/15 that print the earlier amending laws, the same text as the "
          "Assembly's issues) into scripts/corpus/transcribed/canton-tuzlanski-zakon-o-izmjenama-i-dopunama-zakona-o-"
          "zavodu-zdravstvenog-osiguranja-14-16.txt, and the words its edits insert are checked against that "
          "transcription."),
}
_REGISTERS = ("the Assembly's chronological registers of Službene novine TK (Hronološki registar, one a year, "
              "1994–2025; copies downloaded from the site on 2026-12-20, read in MH-731)")
NEW_CHECKS = {
    "ukc": ("Amendment check (2026-12-21): " + _REGISTERS + " were searched for 'Klini', 'preuzimanju prava osniva', "
            "'osnivačkih prava', 'prestanku važenja' / 'stavljanju van snage' and their Cyrillic forms. They list the "
            "law (1997, entry 15) and two amending laws: 1/98 (entry 5; Bosnian text item 584, adopted 28. 1. 1998) and "
            "6/02 (item 89, adopted 16. 4. 2002); 6/02 cites the law as '9/97 i 1/98'. No later law amends or repeals it. "
            "The Assembly's Odluka o preuzimanju osnivačkih prava nad JZU Univerzitetski klinički centar Tuzla (12/13, "
            "item 398, 26. 7. 2013; under čl. 234 st. 2 and čl. 54 of the FBiH Zakon o zdravstvenoj zaštiti 46/10) took "
            "over the founder's rights together with the Federation, renamed the institution 'JZU Univerzitetsko-klinička "
            "bolnica Tuzla' and referred its activity, financing and organs to the FBiH Zakon o zdravstvenoj zaštiti, the "
            "Zakon o ustanovama and other acts; the Odluka o stavljanju van snage of 31. 5. 2023 (9/23, item 597) "
            "repealed that decision and names no other act. The cantonal Zakon o zdravstvenoj zaštiti Tuzlanskog kantona "
            "(12/25) čl. 221 st. (2) keeps the institution's status and name 'Javna zdravstvena ustanova Univerzitetski "
            "klinički centar Tuzla', and st. (3) keeps the management 'by the competent bodies in the manner and under "
            "the conditions established on the day of entry into force of this law' until the founder's rights are "
            "taken over; it names no law it repeals (MH-168). The law is therefore ingested as not repealed; whether "
            "and how far it governs the UKC beside 12/25 čl. 221 and the federal law is a question for the candidate "
            "stage (corpus/notes/canton-tuzlanski.md). Not checked: issues after 14/26."
            " Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read "
            "2026-12-24): U-2/02 found the law (9/97 and 1/98) not contrary to the FBiH Constitution. U-50/23 of "
            "21 May 2024 (pid=914) found that the canton's Government breached the rights of the Federation's "
            "Government by appointing a temporary board of the institution (TK 15/23) and ordered both to settle "
            "its registration under the Zakon o zdravstvenoj zaštiti; it does not review this law. No provision "
            "changed."),
    "smoluca": ("Amendment check (2026-12-21): " + _REGISTERS + " were searched for 'Smoluć', 'ovisnik', 'CROPS', "
                "'preuzimanju dijela osnivačkih prava' and their Cyrillic forms. They list the law (2012, entry 19; item "
                "571 of 9/12, page 1083), the Assembly's earlier Odluka o usvajanju Elaborata o društvenoj opravdanosti "
                "transformacije Centra za rehabilitaciju ovisnika o psihoaktivnim supstancama (CROPS) (2012, item 9, 1/12) "
                "and Government appointments to the institution's governing board (2015, item 152; 2021, item 898), and "
                "no act that amends or repeals the law. Not checked: issues after 14/26."),
    "zzo": ("Amendment check (2026-12-21): " + _REGISTERS + " were searched for 'Zavodu zdravstvenog osiguranja', "
            "'Заводу здравственог', 'prestanku važenja' and the law's Croatian title. They list the law (1999, entry 28, "
            "item 304; 15/13 cites it as '14/99') and three amending laws: 15/13 (item 521, page 1626, adopted 29. 10. "
            "2013), 7/15 (item 384, page 1021, adopted 15. 6. 2015) and 14/16 (item 979, page 1137, adopted 23. 12. "
            "2016); 7/15 cites the law as '14/99 i 15/13', 14/16 as '14/99, 15/13 i 7/15'. The registers of 2000–2004 "
            "are scans with a poor text layer (OCR), so an amending law there could have been missed; 15/13 cites only "
            "'14/99', which rules out an amendment before 2013. No act repeals the law. The Zavod's own list of laws "
            "(zzotk.ba/zakoni, read 2026-12-21) gives the law and one file of 'Izmjene i dopune' holding 15/13, 7/15 and "
            "14/16. Not checked: issues after 14/26."),
}
NEW_NOTES = {
    UKC: [
        "Paragraphs: the law numbers no paragraph and cites them by position ('stava 1. ovog člana', 'prethodnog "
        "stava'); each line of the issue that is not a dash item starts a paragraph and its items follow it "
        "(meta.json paragraphs_by_position). The list of activities of čl. 6 (class titles, 'Ovaj razred obuhvata:' "
        "and dash items, as 1/98 and 6/02 print them) is one paragraph, as is the seal's text in čl. 4 with the "
        "sentence that introduces it (6/02 counts 'stavaka 1. i 2.' so).",
        "Amending laws applied: 1/98 (Zakon o izmjenama i dopunama …, Bosnian text, item 584; čl. 1 replaces čl. 6, "
        "čl. 2 inserts čl. 25a; čl. 3: in force on the day of publication, 6. 2. 1998) and 6/02 (item 89; čl. 1–10 "
        "amend čl. 3, 4, 6, 10, 10a (new), 16, 18, 19, 20 and 22; čl. 11: in force on the eighth day after publication, "
        "21. 5. 2002). Readings: 6/02 čl. 3 deletes indents 2–6 of the class 'Ostala zdravstvena zaštita ljudi' (the "
        "five on participation in education) and adds 'Ovaj razred takođe obuhvata i: …' and, 'iza razreda', the "
        "section 'Obrazovanje'; both are put after the class's remaining indent, before the sentence 'Djelatnosti, "
        "kojima Klinički centar učestvuje u višem i visokom obrazovanju, …', which 6/02 neither deletes nor moves. 6/02 "
        "čl. 6 ('Dosadašnja alineja 8. postaje alineja 9. Alineja 9. briše se.') is read as deleting the former indent "
        "9 of čl. 16 (second-instance decisions on workers' rights): the clause before gives its number to the former "
        "indent 8, which is kept. 6/02 čl. 6 replaces 'Pravila' in indent 1 of čl. 16, which 9/97 prints in lower case "
        "('pravila').",
        "The law's title is the one 9/97 prints (the institution's name then: Klinički centar Tuzla); 1/98 and 6/02 "
        "cite it with the institution's later name ('… Univerzitetski klinički centar Tuzla') and do not change the "
        "title. Kept as printed: 'slijedećim', 'saradjuje' (čl. 8), 'nadpolovičnom' (čl. 15), the indent of čl. 16 "
        "'imenuje i razrješava rukovodioce - direktore …' and others 6/02 prints without a closing semicolon, čl. 22 "
        "st. 1 without a full stop, 'transplataciju' (čl. 6), 'Pravila Kliničkog centra' in čl. 25 (6/02 replaced the "
        "word only in čl. 16 and 22), and '30 ( trideset )' (čl. 25a).",
        "Status: not repealed by any law found (the amendment check below), but the Assembly took over the founder's "
        "rights by a decision of 2013 that referred the institution's organs to the federal law, repealed that decision "
        "in 2023, and 12/25 čl. 221 st. (2), (3) keeps the UKC's status and management 'as established on the day of "
        "entry into force' of 12/25 until the founder's rights are taken over (corpus/notes/canton-tuzlanski.md).",
    ],
    SMOLUCA: [
        "The law has no amending act (amendment check below); 9/12 numbers its paragraphs '(1)' and its list of "
        "activities '1)' to '40)' (čl. 5). Kept as printed: 'суспстанцама' (čl. 1 st. (2)), 'Тузланског Кантона' "
        "(čl. 12), the decision of the Sabor of the Islamic Community cited in čl. 1 st. (1), which is not in corpus/.",
        "Entry into force: on the eighth day after publication (čl. 12), 11. 8. 2012; applies from 1. 1. 2013 (čl. 12).",
    ],
    ZZO: [
        "Paragraphs: the law numbers no paragraph and cites them by position ('stava 1. ovog člana'); each line that is "
        "not a dash item starts a paragraph and its items follow it (meta.json paragraphs_by_position). The seal's text "
        "in čl. 4 is a line of st. 1, the sentence that introduces it; the layout joined the next paragraph ('Bliže "
        "odredbe …') to that line, which is split again (item_breaks).",
        "Amending laws applied: 15/13 (item 521, Bosnian; čl. 1 inserts čl. 18 st. 3, čl. 2 inserts čl. 18a; čl. 3, the "
        "institute's duty to align its acts within 30 days, is not part of the text; čl. 4: in force on the day after "
        "publication, 19. 11. 2013), 7/15 (item 384, Serbian, Cyrillic; čl. 1–6 amend čl. 6, 14, 15, 18, 18a and 22; "
        "čl. 7: in force on the eighth day after publication, 7. 7. 2015) and 14/16 (item 979, Bosnian; čl. 1 replaces "
        "čl. 12 st. 3 and adds st. 4 and 5; čl. 2: in force on the day of publication, 27. 12. 2016). Readings: 7/15 "
        "čl. 2 replaces 'veća od 50.000. KM' by words that end in a comma, read as taking the comma after 'KM' in; 7/15 "
        "čl. 4 'Dosadašnji stav 3.' is the paragraph 15/13 inserted (the fourth after the new st. 2); 7/15 čl. 5 "
        "replaces čl. 18a with one paragraph, so 15/13's second paragraph (no appeal against the decision on dismissal) "
        "is no longer in the text.",
        "Kept as printed: 'именује са на основу' (7/15 for 'se'), the new paragraphs of 7/15 without a full stop (čl. "
        "18 st. 2 and 4) and its indent 'дјелатности кантоналног завода' without a comma (čl. 22), 'mjenja' (14/16 "
        "čl. 1, in the amending clause only), 'i/ ili' (čl. 12 st. 4), '50.000. KM' (14/99, replaced by 7/15), "
        "'slijedećim' (čl. 4).",
    ],
}

LANGUAGE_NOTES = {
    UKC: ("Language and script: until 2002 Službene novine Tuzlansko-podrinjskog kantona / Tuzlanskog kantona printed "
          "every act in Bosnian and then in Croatian in the same issue ('Izdanje na bosanskom i hrvatskom jeziku'); the "
          "base text and the amending laws applied are the Bosnian ones, in Latin script."),
    ZZO: ("Language and script: 14/99 prints the law in Bosnian and then in Croatian ('Izdanje na bosanskom i hrvatskom "
          "jeziku'); the base text is the Bosnian one. Later issues are printed in one of the canton's three official "
          "languages in turn: 15/13 and 14/16 in Bosnian, 7/15 in Serbian (Cyrillic). The words 7/15 inserts keep their "
          "script (corpus/README.md: inserted text keeps the amendment's wording), so čl. 6, 14, 18, 18a and 22 mix "
          "Latin and Cyrillic text."),
}


def finish(slug: str) -> None:
    """The first publication (for the linter's deadline check), paragraphs by position, and the notes tk_education
    writes for its own issues, restated for these."""
    import json
    act = NEW_ACTS[slug]
    path = tk.ROOT / "corpus" / tk.JURISDICTION / slug / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["published"] = {"issue": act["issue"], "date": tk.DATES[act["issue"]],
                         "source": "the issue's masthead: '" + tk.ISSUES[act["issue"]][1] + "'"}
    if act.get("line_paragraphs"):
        meta["paragraphs_by_position"] = True
    if slug == UKC:
        meta["gazette"] = ("Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona "
                           "6/02")
    notes = []
    for n in meta["notes"]:
        if n.startswith("Lines rejoined") and "(0)" in n:
            continue
        if n.startswith("Language and script:") and slug in LANGUAGE_NOTES:
            n = LANGUAGE_NOTES[slug]
        if not act["amendments"] and n.startswith("No consolidated text:"):
            n = n.split("; the later amending acts")[0] + "; no amending act has been published."
        if n.startswith("Hyphens at line ends were kept: the gazette divides no word"):
            n = (f"Hyphens at line ends: {act['issue']} divides no word of the act at a line end (no line of the act "
                 "ends in a hyphen).") if "(0)" in n else n
        if n.startswith(f"Hyphens at line ends: {act['issue']} divides words"):
            n += (" The amending laws' words divided at a line end ('zdrav-stvene', 'specijalisti-čke') were joined "
                  "before their inserted words were checked (amending_fixes)." if slug == UKC else "")
        if n.startswith("Text as extracted (scripts/corpus/tk_education.py)"):
            n = n.replace("(scripts/corpus/tk_education.py)", "(scripts/corpus/tk_health.py, with tk_education.py's "
                          "reader)")
        notes.append(n)
    meta["notes"] = notes
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", help="build one act (its slug); default: all")
    args = parser.parse_args()
    tk.ACTS[SLUG] = ACT
    tk.SOURCE_NOTES[SLUG] = SOURCE_NOTE
    tk.CHECKS["health"] = CHECK
    tk.NOTES[SLUG] = NOTES
    slugs = [SLUG, *NEW_ACTS] if not args.only else [args.only]
    for slug in slugs:
        if slug == SLUG:
            if tk.build(SLUG, args.offline):
                return 1
            continue
        tk.ACTS[slug] = NEW_ACTS[slug]
        tk.SOURCE_NOTES[slug] = NEW_SOURCE_NOTES[slug]
        tk.CHECKS.update(NEW_CHECKS)
        tk.NOTES[slug] = NEW_NOTES[slug]
        tk.issue_url, tk.fetch, tk.issue_lines, tk.amending_text = issue_url, fetch, issue_lines, amending_text
        tk.TITLE = ("З А К О Н", "Z A K O N", "ZAKON")
        try:
            if tk.build(slug, args.offline):
                return 1
        finally:
            tk.issue_url, tk.fetch, tk.issue_lines, tk.amending_text = _issue_url, _fetch, _issue_lines, _amending_text
            tk.TITLE = ("З А К О Н", "Z A K O N")
        finish(slug)
    return 0


if __name__ == "__main__":
    sys.exit(main())
