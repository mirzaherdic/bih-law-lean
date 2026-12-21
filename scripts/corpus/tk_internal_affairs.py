#!/usr/bin/env python3
"""Ingests the internal affairs laws of Tuzlanski kanton (roadmap phase 5; MH-170).

  python3 scripts/corpus/tk_internal_affairs.py [--offline] [--only SLUG]

  * Zakon o unutarnjim poslovima Tuzlanskog kantona: the law as published in Službene novine TK 4/10 (Croatian
    edition), with the ten amending laws 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18 and 14/18 applied
    by amend.py (no consolidated text exists);
  * Zakon o policijskim službenicima Tuzlanskog kantona: the consolidated text the Assembly's Legislative Commission
    established (7/22 – prečišćeni tekst, Croatian edition), with the amending laws 17/23 and 10/26 applied;
  * Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (MH-737): the law as published in 16/22
    (Bosnian edition), with the amending law 8/26 (Serbian, Cyrillic) applied; the Assembly's authentic interpretation
    of čl. 6 and 7 (7/24) is listed with the gazettes and in the notes, not applied as an edit.

Source: the cantonal Ministry of Interior (muptk.ba, 'Zakoni i propisi MUP' and 'Zakoni i propisi UP') posts each act
as a PDF of the gazette pages that print it (cut from the issue; several hold the acts printed before and after).
The Assembly's site (skupstinatk.gov.ba), which tk_education.py reads, refused connections while this recipe was
written (2026-12-20); the pages are the same gazette pages.

The texts are read as tk_education reads them (usk_education.joined_lines, rejoin, fetch_act.split_articles; 9/15
and 13/16 draw their text in fonts without a ToUnicode map and are read by glyph id). Each amending text is cut from
its title to the 'Broj:' of its signature, and every text an edit inserts is checked to be in it word for word.
MH-737 reads its three issues from the Wayback Machine's captures of the Assembly's whole issues (the Ministry's site
does not post this law, and the Assembly's site answers with a proof-of-work check page, not bypassed; tk_spatial.py,
tk_health.py): WAYBACK_TIMES.

--offline uses the files already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

usk = tk.usk
JURISDICTION = tk.JURISDICTION
GAZETTE_NAME = tk.GAZETTE_NAME
MUP = "https://muptk.ba/media/dokumenti-Zakoni/"
INTERIOR = "zakon-o-unutrasnjim-poslovima-tk/"
POLICE = "Zakoni-i-propisi-Uprava-policije/Zakon-policijski-sluzbenici-TK/"

# Each issue: the Ministry's file, the page header or masthead that gives its date and edition, and the date.
ISSUES = {
    "4/10": (INTERIOR + "4 10 Zakon o unutrasnjim poslovima TK.pdf",
             "GODINA 17 TUZLA, PONEDJELJAK, 12. TRAVNJA 2010. GODINE IZDANJE NA HRVATSKOM JEZIKU BROJ 4", "2010-04-12"),
    "5/11": (INTERIOR + "5 11 Zakon o unutrasnjim poslovima TK.pdf",
             "GODINA 18 • TUZLA, UTORAK, 12. TRAVNJA 2011. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 5", "2011-04-12"),
    "14/11": (INTERIOR + "14 11 Zakon o unutrasnjim poslovima TK.pdf",
              "Petak, 11. novembar 2011. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 14", "2011-11-11"),
    "2/12": (INTERIOR + "2 12 Zakon o unutrasnjim poslovima TK.pdf",
             "GODINA 19 • TUZLA, PETAK, 23. OŽUJAK 2012. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 2", "2012-03-23"),
    "8/13": (INTERIOR + "8 13 Zakon o unutrasnjim poslovima TK.pdf",
             "Srijeda, 3. juli 2013. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 8", "2013-07-03"),
    "10/14": (INTERIOR + "10 14 Zakon o unutrasnjim poslovima TK.pdf",
              "Subota 26.07. 2014. g. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 10", "2014-07-26"),
    "9/15": (INTERIOR + "9 15 Zakon o unutrasnjim poslovima TK.pdf",
             "Utorak 18. 08. 2015. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 9", "2015-08-18"),
    "13/16": (INTERIOR + "13 16 Zakon o unutrasnjim poslovima TK.pdf",
              "Petak, 09.12. 2016. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 13", "2016-12-09"),
    "14/17": (INTERIOR + "14 17 Zakon o unutrasnjim poslovima TK.pdf",
              "Ponedjeljak, 09.10.2017. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 14", "2017-10-09"),
    "11/18": (INTERIOR + "11 18 Zakon o unutrasnjim psolovima TK.pdf",
              "Petak, 06.07.2018. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 11", "2018-07-06"),
    "14/18": (INTERIOR + "14 18 Zakon o unutrasnjim poslovima TK.pdf",
              "Četvrtak, 20.09.2018. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 14", "2018-09-20"),
    "7/22": (POLICE + "Zakon o policijskim službenicima TK prečišćeni tekst 7 22.pdf",
             "GODINA 29 • TUZLA, ČETVRTAK, 21. TRAVNJA 2022. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 7", "2022-04-21"),
    "17/23": (POLICE + "Zakon o policijskim službenicima TK 17 23.pdf",
              "Petak, 03.11.2023. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 17", "2023-11-03"),
    "10/26": (POLICE + "Službene novine Tuzlanskog kantona 10 26.pdf",
              "Петак, 10.7.2026. год. СЛУЖБЕНЕ НОВИНЕ ТУЗЛАНСКОГ КАНТОНА Број 10", "2026-07-10"),
    # MH-737: the Assembly's whole issues (paths under tk_education.SITE), read from the Wayback Machine's captures
    "16/22": ("2022/SluzenenovineTKbr162022.pdf",
              "GODINA 29 • TUZLA, ČETVRTAK, 08. SEPTEMBAR 2022. GODINE • IZDANJE NA BOSANSKOM ЈЕZIKU • BROJ 16",
              "2022-09-08"),
    "7/24": ("2024/SluzbenenovineTKBR.7-2024.pdf",
             "ГОДИНА 31 • ТУЗЛА, ЧЕТВРТАК, 09. МАЈ 2024. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 7", "2024-05-09"),
    "8/26": ("2026/Sluzbene_novine_TK_BR_8-2026.pdf",
             "ГОДИНА 33 • ТУЗЛА, ПОНЕДЈЕЉАК, 1. ЈУНИ 2026. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 8", "2026-06-01"),
}
# The Wayback Machine's capture of each issue the Assembly posts (web.archive.org/web/<time>/<the Assembly's URL>);
# the file is fetched with 'id_', as the site served it.
WAYBACK = "https://web.archive.org/web/"
WAYBACK_TIMES = {"16/22": "20240809102026", "7/24": "20240809015917", "8/26": "20260818144015"}

# 13/16 sets its text in the same Type0 fonts without a ToUnicode map as 9/15 (subsets of TimesNewRomanPSMT and
# TimesNewRomanPS-BoldMT, Identity-H): glyph id + 29 is the ASCII character, and the Latin letters with diacritics and
# the 'fi' ligature are the further glyphs below, each read from its words ('Član', 'način', 'obavještava',
# 'Skupština', 'utvrđuje', 'finansijskih', 'SLUŽBENE').
tk.GLYPH_ISSUES.add("13/16")
tk.GLYPHS.update({191: "fi", 226: "Š", 227: "š", 228: "Ž", 229: "ž", 252: "ć", 253: "Č", 254: "č", 255: "đ"})

ACTS = {
    "zakon-o-unutarnjim-poslovima-tuzlanskog-kantona": {
        "title": "Zakon o unutarnjim poslovima Tuzlanskog kantona",
        "issue": "4/10", "item": "62", "end": "B o s n a i H e r c e g o v i n a", "expected": 88,
        "consolidated_base": False, "titles": ("ZAKON",),
        # čl. 44: the gazette prints its second paragraph '2) Ministar predlaže …' without the opening parenthesis
        "reshape": [("split", "čl. 44", "2) Ministar predlaže"),
                    ("join", "čl. 24", "1991. godine")],   # 'prema popisu stanovništva iz' / '1991. godine.'
        "amendments": [("5/11", "UNUTARNJIM"), ("14/11", "UNUTRAŠNJIM"), ("2/12", "UNUTARNJIM"), ("8/13", "UNUTRAŠNJIM"),
                       ("10/14", "UNUTRAŠNJIM"), ("9/15", "UNUTRAŠNJIM"), ("13/16", "UNUTRAŠNJIM"),
                       ("14/17", "UNUTRAŠNJIM"), ("11/18", "UNUTRAŠNJIM"), ("14/18", "UNUTRAŠNJIM")],
    },
    "zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona": {
        "title": "Zakon o policijskim službenicima Tuzlanskog kantona",
        "issue": "7/22", "item": "344", "next": "345", "expected": 150, "consolidated_base": True,
        "reshape": [
            ("join", "čl. 111", "Zakona o mirovinskom i invalidskom osiguranju"),   # 'u članku 2.' / 'Zakona o …'
            ("para", "čl. 141", "(2));"),   # '(članak 62. stavak' / '(2));', read as a paragraph
            ("rows", "čl. 81", 1, ["3. da policijski službenik ima preporuku"]),   # item 3, read into item 2's line
            # the tables, header and one row per line, cells joined by spaces as the text layer gives them
            ("rows", "čl. 107", 2, ["od 6 mjeseci do 3 godine", "od 3 do 5 godina",
                                    "od 5 do 7 godina", "od 7 do 10 godina", "od 10 do 12 godina", "od 12 do 15 godina",
                                    "od 15 do 20 godina", "od 20 do 25 godina", "preko 25 godina"]),
            ("rows", "čl. 120", 3, ["od 5 do 9 ", "od 10 do 14 ", "od 15 do 19 ", "od 20 do 24 ", "od 25 ili više "]),
        ],
        "amendments": [("17/23", "POLICIJSKIM"), ("10/26", "POLICIJSKIM")],
    },
    "zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona": {
        "title": "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
        "issue": "16/22", "item": "854", "next": "855", "end": "Bosna i Hercegovina -Federacija",
        "expected": 38, "consolidated_base": False,
        "reshape": [
            # the table of čl. 10 (pay grades, ranks, coefficients): the header, printed on three lines, joined to one,
            # and one row per line, cells joined by spaces as the text layer gives them
            ("join", "čl. 10", "RAZREDI"), ("join", "čl. 10", "ČINOVI KOEFICIJENTI"),
            ("rows", "čl. 10", 1, ["II Glavni inspektor", "III Samostalni inspektor", "IV Viši inspektor",
                                   "V Inspektor", "VI Mlađi inspektor", "VII Stariji narednik", "VIII Narednik",
                                   "IX Stariji policajac", "X Policajac"]),
        ],
        # 7/24 is the Assembly's authentic interpretation of čl. 6 and 7: read (its text is checked to be found), no
        # edit; 8/26 amends čl. 11 and 13
        "amendments": [("7/24", "AUTENTIČNO TUMAČENJE"), ("8/26", "PLATAMA")],
    },
}

# Glyphs of a text layer that map to no character (U+FFFD), each dropped where listed (issue, line as read, line as
# printed): 7/22 draws one after the 'Č' of the title of čl. 75, '(Činovi policijskih službenika)', as the heading of
# the section above it ('Odjeljak 1 - Činovi') and the article's text spell the word.
TEXT_FIXES = {
    "7/22": (("(Č�inovi policijskih službenika)", "(Činovi policijskih službenika)"),),
}
_issue_lines = tk.issue_lines


def issue_lines(raw: bytes, number: str):
    lines, hyphens = _issue_lines(raw, number)
    for wrong, right in TEXT_FIXES.get(number, ()):
        if lines.count(wrong) != 1:
            raise SystemExit(f"{number}: line {wrong!r} not found once")
        lines[lines.index(wrong)] = right
    return lines, hyphens


tk.issue_lines = issue_lines

# Ligatures the text layer gives as one character followed by the space the layout reads after the wide glyph
# ('ﬁ nancija'): written as the two letters.
LIGATURES = (("ﬁ ", "fi"), ("ﬂ ", "fl"), ("ﬁ", "fi"), ("ﬂ", "fl"))


def unligature(text: str) -> str:
    for glyph, letters in LIGATURES:
        text = re.sub(re.escape(glyph) + r"(?=[a-zčćđšž])", letters, text) if glyph.endswith(" ") else \
            text.replace(glyph, letters)
    return text


def url(number: str) -> str:
    if number in WAYBACK_TIMES:
        return f"{WAYBACK}{WAYBACK_TIMES[number]}/{tk.SITE}{urllib.parse.quote(ISSUES[number][0])}"
    return MUP + urllib.parse.quote(ISSUES[number][0])


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    n, y = number.split("/")
    if number in WAYBACK_TIMES:   # 'id_': the file as captured, without the archive's banner
        time = WAYBACK_TIMES[number]
        return usk.fetch(url(number).replace(time + "/", time + "id_/", 1),
                         folder / "raw" / f"Sluzbene_novine_TK_{n}-20{y}.pdf", offline)
    return usk.fetch(url(number), folder / "raw" / f"muptk_{n}-20{y}.pdf", offline)


def amending_text(raw: bytes, key: str, number: str) -> str:
    """The amending law in the Ministry's pages, from its title ('Z A K O N' / 'З А К О Н' with the key words in the
    four lines after it, transliterated, in capitals; or the title 'AUTENTIČNO TUMAČENJE' / 'АУТЕНТИЧНО ТУМАЧЕЊЕ' of
    the Assembly's authentic interpretation) to the 'Broj:' / 'Број:' of its signature, which the layout may read
    inside the line of the signature block; whitespace collapsed."""
    lines, hyphens = tk.issue_lines(raw, number)
    upper = [tk.latin(line).upper() for line in lines]
    start = next(i for i, line in enumerate(lines) if (line in tk.TITLE or upper[i] == "AUTENTIČNO TUMAČENJE")
                 and key in " ".join(upper[i:i + 4]))
    end = next(k for k in range(start, len(lines)) if re.search(r"(Број|Broj):", lines[k]))
    body, _, _ = usk.rejoin(lines[max(0, start - 3):end + 1], hyphens)
    text = " ".join(" ".join(body).split())
    return unligature(text[:max(text.rfind("Broj:"), text.rfind("Број:"))])


# A citation the layout broke at a line end ('u članku' / '114. ovog zakona', 'stavak' / '(1) točke'): the next line
# would read as a list item or a paragraph; it continues the line before.
CITATION_END = re.compile(r"(?i)\b(članak|članka|članku|člankom|članaka|člancima|član|člana|članu|članom|članova|"
                          r"stavak|stavka|stavku|stavkom|stav|stava|stavu|stavom|točka|točke|točki|točkom|tačka|tačke|"
                          r"tački|br\.|broj:?)$")
CITATION_START = re.compile(r"^\(?\d+\.?\)?")
CITATION_ITEM_END = re.compile(r"(?i)\b(točka|točke|točki|tačka|tačke|tački)$")   # 'iz točke' / 'b) ovog članka


def squeeze(articles: list[dict]) -> str:
    return "".join("".join(p.split()) for a in articles for p in a["paragraphs"])


def reshape(articles: list[dict], act: dict) -> list[str]:
    """Line and paragraph breaks the layout put elsewhere than the page (whitespace only; the text is checked to stay
    the same): citations broken at a line end (CITATION_END), the act's 'reshape' list: ('join', article, words) joins
    the line that starts with the words to the line before; ('para', article, words) joins the paragraph that starts
    with the words to the paragraph before (a citation's '(2));' read as a paragraph); ('split', article, words) starts
    a paragraph at the line that starts with the words; ('rows', article, paragraph, [row starts]) puts each table row
    on a line of its own. Returns what was done, for the notes."""
    before = squeeze(articles)
    done = []
    by_id = {a["article"]: a for a in articles}
    for a in articles:
        for k, p in enumerate(a["paragraphs"]):
            lines = p.split("\n")
            out = [lines[0]]
            for line in lines[1:]:
                if CITATION_END.search(out[-1]) and CITATION_START.match(line) or (
                        CITATION_ITEM_END.search(out[-1]) and re.match(r"^[a-zčćđšž]\) ovog", line)):
                    done.append(f"{a['article']}: '{out[-1][-20:]}' / '{line[:20]}'")
                    out[-1] += " " + line
                else:
                    out.append(line)
            a["paragraphs"][k] = "\n".join(out)
    for fix in act.get("reshape", ()):
        kind, ident = fix[0], fix[1]
        a = by_id[ident]
        paragraphs = a["paragraphs"]
        if kind in ("join", "split"):
            hits = [(k, n) for k, p in enumerate(paragraphs) for n, line in enumerate(p.split("\n"))
                    if n and line.startswith(fix[2])]
            if len(hits) != 1:
                raise SystemExit(f"{ident}: line {fix[2]!r} not found once")
            k, n = hits[0]
            lines = paragraphs[k].split("\n")
            if kind == "join":
                lines[n - 1:n + 1] = [lines[n - 1] + " " + lines[n]]
                paragraphs[k] = "\n".join(lines)
            else:
                paragraphs[k:k + 1] = ["\n".join(lines[:n]), "\n".join(lines[n:])]
        elif kind == "para":
            hits = [k for k, p in enumerate(paragraphs) if k and p.startswith(fix[2])]
            if len(hits) != 1:
                raise SystemExit(f"{ident}: paragraph {fix[2]!r} not found once")
            k = hits[0]
            paragraphs[k - 1:k + 1] = [paragraphs[k - 1] + " " + paragraphs[k]]
        elif kind == "rows":
            k = fix[2] - 1
            for start in fix[3]:
                if paragraphs[k].count(" " + start) != 1:
                    raise SystemExit(f"{ident} st. {fix[2]}: row {start!r} not found once")
                paragraphs[k] = paragraphs[k].replace(" " + start, "\n" + start)
        done.append(f"{ident}: {kind} {fix[2] if kind != 'rows' else 'st. ' + str(fix[2])!s}"[:90])
    if squeeze(articles) != before:
        raise SystemExit("reshape changed the text")
    return done


AMENDING_FIXES = (
    ("11/18", " Petak, 06.07.2018. god. SLU@BENE NOVINE TUZLANSKOG KANTONA Broj 11 - Strana 925 ", " "),
    ("14/17", " Ponedjeljak, 09.10.2017. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 13 - 4trana 1323 ", " "),
    ("17/23", " Petak, 03.11.2023. god. SLUŽBENE NOVINE TUZLANSKOG KANTONA Broj 17 - Strana 2617" * 2 + " ", " "),
    ("10/26", " Петак, 10.7.2026. год. СЛУЖБЕНЕ НОВИНЕ ТУЗЛАНСКОГ КАНТОНА Број 10 - Страна 1191" * 2 + " ", " "),
)


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = tk.act_articles(raw, act)
    for a in articles:
        a["paragraphs"] = [unligature(p) for p in a["paragraphs"]]
        for field in ("part", "section", "heading"):
            if field in a:
                a[field] = unligature(a[field])
    reshaped = reshape(articles, act)
    report["reshaped"] = reshaped
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {}
    for number, key in act["amendments"]:
        texts[number] = amending_text(fetch(number, folder, offline), key, number)
    # running headers the layout reads inside an amending text (the Ministry's pages keep them in the text layer
    # where pdf_text does not take them for headers), removed before the inserted words are checked
    for number, wrong, right in AMENDING_FIXES:
        if number in texts:
            if texts[number].count(wrong) != 1:
                raise SystemExit(f"{slug}: {wrong!r} not once in the text of {number}")
            texts[number] = texts[number].replace(wrong, right)
    if "--dump" in sys.argv:
        for number, text in texts.items():
            print(f"=== {number}\n{text}\n")
    log = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
        tk.latin_ids(articles)
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; suffixed {report['suffixed']}; "
          f"{len(log)} edits")
    base = act["issue"]
    numbers = [base + (" – prečišćeni tekst" if act["consolidated_base"] else "")] + [
        a[0] + (" – autentično tumačenje" if a[1].startswith("AUTENTIČNO") else "") for a in act["amendments"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [url(base)] + [url(a[0]) for a in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": base, "date": ISSUES[base][2], "source": f"the issue's masthead ('{ISSUES[base][1]}')"},
        "notes": NOTES[slug] + [
            SOURCE_NOTES.get(slug, SOURCE_NOTE),
            tk.EDITIONS_NOTE,
            "Text as extracted (scripts/corpus/tk_internal_affairs.py, the layout functions of tk_education.py): the "
            "pages' text layer; running headers and page numbers dropped; " + (
                "the Commission's enacting clause and signature above the title are left out."
                if act["consolidated_base"] else
                "the enacting clause above the title and the signature after the last article are left out.")
            + " The ligature glyphs 'ﬁ', 'ﬂ' (read with a space after them, 'ﬁ nancija') are written 'fi', 'fl'.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            f"Line breaks moved where the text layer breaks a citation, a table or a paragraph otherwise than the page "
            f"(whitespace only; scripts/corpus/tk_internal_affairs.py reshape) ({len(report['reshaped'])}): "
            + "; ".join(report["reshaped"]) + ".",
            ("Hyphens at line ends were kept: the gazette divides no word at a line end, so a hyphen there is the "
             f"compound's. Compounds so joined ({len(report['kept'])}): " + ", ".join(report["kept"]) + ".")
            if report["kept"] else
            f"Hyphens at line ends: no line of the act in {base} ends in a hyphen.",
            CHECKS[slug] + tk.recheck(None),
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
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


SOURCE_NOTE = (
    "Source: the cantonal Ministry of Interior (Ministarstvo unutrašnjih poslova Tuzlanskog kantona, muptk.ba, pages "
    "'Zakoni i propisi MUP' and 'Zakoni i propisi UP') posts each act as a PDF of the gazette pages of Službene novine "
    "Tuzlanskog kantona that print it, one file per issue (files under media/dokumenti-Zakoni/, listed in "
    "source_urls). The Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'), which posts the whole issues, "
    "refused every connection from the runner while the act was ingested (2026-12-20, after its yearly registers had "
    "been read), so its copies were not compared.")

SOURCE_NOTES = {}   # per act, where it differs from SOURCE_NOTE (MH-737, below)

CHECKS = {
    "zakon-o-unutarnjim-poslovima-tuzlanskog-kantona": (
        "Amendment check (2026-12-20, MH-170): the Assembly's chronological registers of Službene novine TK for "
        "2002–2025 (Hronološki registar, listing every act of each issue) were searched for law titles naming "
        "'unutrašnj', 'unutarnj', 'унутрашњ' with 'poslov': they list the law (2010, item 62) and amending laws in "
        "5/11 (106), 14/11 (492), 2/12 (65), 10/14 (405), 9/15 (487), 13/16 (904), 14/17 (551), 14/18 (671); the "
        "registers' text layers of 2013 and 2018 garble or omit the Cyrillic titles of 8/13 (item 302) and 11/18 "
        "(item 526), which the Ministry lists and later acts cite. The text of every issue of 2026 on the Assembly's "
        "site (1/26 to 14/26; 15/26 and later returned 404 on 2026-12-20) was searched for the law's title: bylaws "
        "and appointments of 2026 cite it as '4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18 i "
        "14/18' (1/26, 2/26, 3/26, 10/26, 13/26), the gazette numbers applied here, and the Ministry's page lists the "
        "same eleven files. The Government's work programme for 2026 (2/26) plans a 'Zakon o izmjenama i dopunama "
        "Zakona o unutarnjim poslovima Tuzlanskog kantona' (proposal in March 2026), not published in 1/26–14/26. "
        "čl. 87 repealed the earlier Zakon o unutarnjim poslovima Tuzlanskog kantona (6/97, 1/98, 2/98, 5/02, 9/02, "
        "16/02, 5/03 and 12/03). Not checked: issues after 14/26."),
    "zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona": (
        "Amendment check (2026-12-20, MH-170): the Assembly's chronological registers of Službene novine TK for "
        "2018–2025 were searched for the law's title: they list the amending law 14/18 (item 670, which the consolidated "
        "text covers), but their text layers for 2022 and 2023 hold neither the consolidated text 7/22 nor 17/23, which "
        "the Ministry of Interior posts and the 2026 acts cite; the registers 2024 and 2025 list no act on the law. The "
        "text of every issue of 2026 on the site (1/26 to 14/26; 15/26 and later returned 404 on 2026-12-20) was "
        "searched for the law's title: 2026 acts cite it as '7/22 i 17/23' (1/26, 2/26), and 10/26 (item 694, adopted "
        "6. 7. 2026) amends it; both amending laws are applied here. "
        "The Government's work programme for 2026 (2/26) planned the amending law published in 10/26. The "
        "consolidated text names the laws it covers (6/06, 11/07, 16/11, 14/16, 14/18, 22/21; čl. 149). Not "
        "checked: issues after 14/26."),
}

NOTES = {
    "zakon-o-unutarnjim-poslovima-tuzlanskog-kantona": [
        "No consolidated text: the base is the law as the Assembly of Tuzlanski kanton adopted it (30. 3. 2010, "
        "Broj: 01-02-607-16/09) and published it in Službene novine TK 4/10 (12. 4. 2010, Croatian edition), item 62; "
        "the ten amending laws were applied by scripts/corpus/amend.py from "
        "scripts/corpus/amendments/canton-tuzlanski-zakon-o-unutarnjim-poslovima-tuzlanskog-kantona.json, each edit "
        "checked against the amending act's text (every inserted text found word for word, except the case forms "
        "of 11/18 čl. 1, marked 'inflected'): 5/11 (Croatian), 14/11 (Bosnian), 2/12 (Croatian), 8/13 and 10/14 "
        "(Serbian, Cyrillic), 9/15 (Serbian, Cyrillic), 13/16, 14/17 (Bosnian), 11/18 (Serbian, Cyrillic), 14/18 "
        "(Bosnian). Inserted text keeps the language and script of its amending act.",
    ],
    "zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona": [
        "Not an official consolidated text as a whole: the base is the consolidated text the Legislative Commission "
        "(Zakonodavno-pravna komisija) of the Assembly of Tuzlanski kanton established (28. 3. 2022, Broj: "
        "02-02-148-2/22) and published in Službene novine TK 7/22 (21. 4. 2022, Croatian edition), item 344; the "
        "amending laws 17/23 (Bosnian) and 10/26 (Serbian, Cyrillic) were applied by scripts/corpus/amend.py from "
        "scripts/corpus/amendments/canton-tuzlanski-zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona.json, each "
        "edit checked against the amending act's text (every inserted text found word for word). Inserted text "
        "keeps the language and script of its amending act.",
    ],
}


SLUG_737 = "zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona"
SOURCE_NOTES[SLUG_737] = (
    "Source: the whole issues 16/22 (Bosnian edition), 7/24 and 8/26 (Serbian editions, Cyrillic) of Službene novine "
    "Tuzlanskog kantona as the Assembly posts them (skupstinatk.gov.ba, 'Službene novine TK', files under "
    "/Dokumenti/sl_novine/<year>/), read from the Wayback Machine's captures of those URLs (source_urls: "
    "web.archive.org/web/<capture time>/<the Assembly's URL>; the files fetched with 'id_', as the site served them): "
    "since December 2026 the Assembly's site answers automated requests with a proof-of-work check page ('Security "
    "Check Required'), which was not bypassed (corpus/SOURCES.md), and the Ministry of Interior's page of laws "
    "(muptk.ba, 'Zakoni i propisi UP'), the source of the canton's other police laws, does not list this law.")
CHECKS[SLUG_737] = (
    "Amendment check (2026-12-21, MH-737): the Assembly's chronological registers of Službene novine TK for 2022–2025 "
    "(copies downloaded from the site on 2026-12-20) were searched for 'plaćam', 'платам', 'полиц', 'polic' and "
    "'tumačenj': the register 2022 lists the law (item 854, 16/1693), the register 2024 the Autentično tumačenje "
    "članova 6. i 7. (item 446, 7/978; MH-170 had noted it as 11/24, the issue of the entry above it), the registers "
    "2023 and 2025 no act on the law (the Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona, 2/25, item "
    "166, governs elected officials, executive office holders, appointed persons and civil servants and employees, and "
    "repeals only the two laws named in its čl. 45; read in 2/25). The text of every issue of 2026 on the site (1/26 to "
    "14/26, downloaded in MH-697) was searched for the law's title in Latin and Cyrillic: the Government's and the police "
    "union's agreement on the base for 2026 (1/26, item 12) cites its čl. 6 as '16/22', the Government's work programme for 2026 (2/26) plans a 'Zakon o "
    "izmjenama i dopunama Zakona o plaćama i naknadama policijskih službenika Tuzlanskog kantona' (proposal in April "
    "2026), and 8/26 (item 533, adopted 20. 5. 2026) amends it, citing it as '16/22 и 7/24'; it is applied here. "
    "čl. 36 ended the Uredba o plaćama i naknadama plaća policijskih službenika Tuzlanskog kantona (14/06 … 8/19) and "
    "the provisions of the Zakon o policijskim službenicima on pay that this law regulates otherwise. Not checked: "
    "issues after 14/26.")
NOTES[SLUG_737] = [
    "No consolidated text: the base is the law as the Assembly of Tuzlanski kanton adopted it (30. 8. 2022, Broj: "
    "01-02-360-9/22) and published it in Službene novine TK 16/22 (8. 9. 2022, Bosnian edition), item 854; the "
    "amending law 8/26 (Zakon o izmjeni i dopuni …, item 533, adopted 20. 5. 2026, Serbian edition, Cyrillic) was "
    "applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-tuzlanski-zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona"
    ".json, each inserted text checked against the amending act's text in its issue: čl. 1 inserts čl. 11 st. (4) "
    "(the special allowance of 35% for the criminal police) and makes the former st. (4) st. (5); čl. 2 replaces "
    "'30%' by '50%' in čl. 13 st. (1); čl. 3 (entry into force on the eighth day after publication, 9. 6. 2026) is not "
    "part of the text. The inserted paragraph keeps its Serbian wording and Cyrillic script.",
    "7/24 is not an amendment: the Assembly's authentic interpretation of čl. 6 and 7 (item 446, Broj: 01-02-230-4/24 "
    "of 29. 4. 2024, Serbian edition): I. the agreement signed by the Government and the Union on the base is the "
    "sole legal ground for the base of each fiscal year in the sense of čl. 6; II. the base of čl. 7 st. (1) is the "
    "one agreed and signed before the budget for the next fiscal year is adopted, within the budget deadlines of the "
    "FBiH Zakon o budžetima, that is by 31 December of the current year at the latest; III. the base of čl. 7 st. (2) "
    "is the previous year's base for at most 90 days of the next year, and where no agreement is reached and signed "
    "after those 90 days either, the base of čl. 6 applies; IV. it applies from the day the law applies. It is listed "
    "with the gazettes and its words are not inserted into the text; the norms of čl. 6 and 7 carry it as a "
    "condition.",
    "Kept as printed: 'u iznosi od 35%' (čl. 11 st. (3)), 'uobičajne' (čl. 21 st. (1) tač. d), 'noćni rad 40% ,' "
    "(čl. 18 st. (1) tač. b), čl. 4 tač. a) without a comma, the quotation marks '“…”' around 'Službene novine "
    "Federacije BiH' (čl. 6), 'IZDANJE NA BOSANSKOM ЈЕZIKU' in the masthead of 16/22 (a Cyrillic 'Ј' and 'Е'). The "
    "table of čl. 10 (pay grades I–X, ranks, coefficients) is one header line and one line per grade, its cells "
    "joined by spaces.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    parser.add_argument("--dump", action="store_true", help="print the amending texts as read")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only and slug != args.only:
            continue
        if build(slug, args.offline):
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
