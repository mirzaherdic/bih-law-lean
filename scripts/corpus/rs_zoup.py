#!/usr/bin/env python3
"""Builds the RS Zakon o opštem upravnom postupku (MH-57): the 2002 gazette text with its amendments applied.

  python3 scripts/corpus/rs_zoup.py [--offline] [--compare]

No official consolidated text exists, so this recipe:
  1. reads Službeni glasnik Republike Srpske 13/02 (vladars.net, from the Wayback Machine). Its pages are the
     Cyrillic edition, set in the old YU Cyrillic font "CirTimes New Roman" (MH-407; yu_fonts.py shows the fonts),
     so the text is read in Cyrillic with yu_font.cyrillic_paragraphs; check_latin compares it, letter for letter,
     with the reading of the same glyphs through the Latin YU table (yu_font.gazette_paragraphs, MH-57's text).
     The layout artefacts (masthead, signature, a line-end dash) are corrected and the text is split with
     fetch_act.split_articles;
  2. applies the edits in scripts/corpus/amendments/rs-zakon-o-opstem-upravnom-postupku.json with amend.py:
     the correction 87/07, then 50/10 and 66/18, in that order. The edits are in Cyrillic as the amending acts
     print them; every inserted provision is checked letter for letter against the 87/07 and 50/10 gazette pages
     and the National Assembly's Cyrillic text of 66/18, and no edit may bring in a word in Latin letters;
  3. writes corpus/rs/zakon-o-opstem-upravnom-postupku/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the originals already in the act's raw/ folder. --compare also reads the Cyrillic copy of
13/02 published by an RS ministry and prints, article by article, where its words differ from the gazette text
(both transliterated, case and punctuation ignored); it checks the reading and the paragraphing, and is how the
notes on the base text were found.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import USER_AGENT, count_articles, is_title, split_articles  # noqa: E402
from yu_font import cyrillic_paragraphs, gazette_paragraphs  # noqa: E402

SLUG = "zakon-o-opstem-upravnom-postupku"
FOLDER = ROOT / "corpus" / "rs" / SLUG
EDITS = HERE / "amendments" / f"rs-{SLUG}.json"
WAYBACK = "https://web.archive.org/web/{snapshot}id_/{url}"
VLADARS = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva"
SOURCES = {
    "13/02": {"url": f"{VLADARS}/mper/PAO/Documents/ZakonOp%C5%A1tiUpravniPostupak1302.pdf",
              "snapshot": "20260106220523", "file": "ZakonOpstiUpravniPostupak1302.pdf"},
    "13/02 cyr": {"url": f"{VLADARS}/mirl/DJEL/Documents/Zakon%20o%20opstem%20upravnom%20postupku.pdf",
                  "snapshot": "20260209104621", "file": "Zakon_o_opstem_upravnom_postupku_cyr.pdf"},
    "87/07": {"url": f"{VLADARS}/mper/PAO/Documents/IzmeneZakonOp%C5%A1tiUpravniPostupak8707.pdf",
              "snapshot": "20260106203807", "file": "IzmeneZakonOpstiUpravniPostupak8707.pdf"},
    "50/10 gazette": {"url": f"{VLADARS}/mper/PAO/Documents/IzmenaZakonOp%C5%A1tiUpravniPostupak5010.pdf",
                      "snapshot": "20260106203807", "file": "IzmenaZakonOpstiUpravniPostupak5010.pdf"},
    # The National Assembly's adopted texts in Cyrillic (MH-407; MH-57 used the Latin ones, ..._0.zip and ..._la.zip).
    "50/10": {"url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
                     "Zakon_o_opstem_upravnom_postupku.zip", "file": "Zakon_o_opstem_upravnom_postupku.zip"},
    "66/18": {"url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
                     "Zak%20izmj%20dop%20Zak%20oup_ci.zip", "file": "Zak_izmj_dop_Zak_oup_ci.zip"},
}

# Layout artefacts of the 13/02 gazette pages, corrected before splitting (each becomes a meta.json note).
# Words of the page the base text is cut and cleaned by, as the Cyrillic glyphs read (the page's script) and as the
# same glyphs read through the Latin YU table (the text layer, used only to check the Cyrillic reading: check_latin).
MARKS = {
    "cyrillic": {"title": "ЗАКОН", "masthead": " ЈП Службени гласник Републике Српске, Бања Лука",  # inside čl. 9
                 "masthead_end": "РЕПУБЛИКЕ СРПСКЕ", "signature": " Број: 01-165/02 Председник",  # end of čl. 277
                 "heading": r"^Члан (\d+)\.$", "capitals": "А-ЯЂЈЉЊЋЏ"},
    "latin": {"title": "ZAKON", "masthead": " JP Službeni glasnik Republike Srpske, Banja Luka",
              "masthead_end": "REPUBLIKE SRPSKE", "signature": " Broj: 01-165/02 Predsednik",
              "heading": r"^Član (\d+)\.$", "capitals": "A-ZČĆŽŠĐ"},
}


def fetch(key: str, offline: bool) -> bytes:
    source = SOURCES[key]
    path = FOLDER / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    url = WAYBACK.format(snapshot=source["snapshot"], url=source["url"]) if "snapshot" in source else source["url"]
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def base_lines(paragraphs: list[tuple[str, bool]], script: str = "cyrillic") -> tuple[list[str], dict[str, str], list[str]]:
    """The act's lines from the gazette paragraphs, its article headings (number -> heading) and notes."""
    notes = []
    mark = MARKS[script]
    start = next(i for i, (t, c) in enumerate(paragraphs) if t == mark["title"] and c)
    notes.append(f"The text is read from the line 'ЗАКОН'; the President's promulgation decree (ukaz) before it "
                 f"({start} lines) is left out.")
    masthead, signature = mark["masthead"], mark["signature"]
    paragraphs = paragraphs[start:]
    # The masthead of the issue's first page is drawn after the first paragraph of čl. 9 in reading order.
    i = next(i for i, (t, _) in enumerate(paragraphs) if masthead in t)
    j = next(j for j in range(i, len(paragraphs)) if paragraphs[j][0] == mark["masthead_end"])
    head = paragraphs[i][0][:paragraphs[i][0].index(masthead)]
    paragraphs = paragraphs[:i] + [(head, False)] + paragraphs[j + 1:]
    notes.append(f"The issue's masthead ('ЈП Службени гласник Републике Српске, Бања Лука …' to 'СЛУЖБЕНИ ГЛАСНИК "
                 f"РЕПУБЛИКЕ СРПСКЕ', {j - i + 1} lines), which the PDF draws after the first paragraph of čl. 9, "
                 f"is left out.")
    i = next(i for i, (t, _) in enumerate(paragraphs) if signature in t)
    paragraphs = paragraphs[:i] + [(paragraphs[i][0][:paragraphs[i][0].index(signature)], False)]
    notes.append("The text ends with čl. 277; the signature (Broj: 01-165/02, President of the National Assembly "
                 "Dr Dragan Kalinić) and the next act in the issue (Zakon o standardizaciji u Republici Srpskoj) are "
                 "left out.")
    out = []
    for t, c in paragraphs:
        if re.match(rf"^\d{{1,2}}\.[{mark['capitals']}]", t):
            spaced = re.sub(r"^(\d{1,2}\.)", r"\1 ", t)
            notes.append(f"Section title {t!r} is printed without a space after the number; read as {spaced!r}.")
            t = spaced
        out.append((t, c))
    paragraphs = out
    # Article titles: centred lines right above "Član N." that are not division or section titles. A title
    # can take two lines ("Načelo dvostepenosti u rešavanju" / "(Pravo na žalbu)").
    headings: dict[str, str] = {}
    lines: list[str] = []
    pending: list[str] = []
    for t, c in paragraphs:
        m = re.match(mark["heading"], t)
        if m and pending:
            headings[m.group(1)] = " ".join(pending)
            pending = []
        elif c and not m and not is_title(t):
            pending.append(t)
            continue
        lines.extend(pending)
        pending = []
        lines.append(t)
    lines.extend(pending)
    notes.append("Article titles are the centred lines right above an article heading that are not division or section "
                 "titles: those of čl. 1-16 (Глава I) and 'Уверење' above čl. 159 inside section '2. Исправе', which may "
                 "also be meant to cover čl. 160 (also on certificates) but is recorded as čl. 159's title.")
    return lines, headings, notes


def with_headings(articles: list[dict], headings: dict[str, str]) -> list[dict]:
    out = []
    for a in articles:
        number = a["article"].removeprefix("čl. ")
        if number in headings:
            b = {k: v for k, v in a.items() if k != "paragraphs"}
            b["heading"] = headings.pop(number)
            b["paragraphs"] = a["paragraphs"]
            a = b
        out.append(a)
    if headings:
        raise SystemExit(f"headings without an article: {headings}")
    return out


# Words the layout step joined wrongly: a dash at the end of a line, taken for hyphenation (found by --compare).
BASE_FIXES = {"cyrillic": [("čl. 41", "немају својство правног лицапреко", "немају својство правног лица-преко")],
              "latin": [("čl. 41", "nemaju svojstvo pravnog licapreko", "nemaju svojstvo pravnog lica-preko")]}
# Items numbered "(1)", "(2)" (tačke of the first paragraph, as 50/10 cites "član 234. stav 1. tačka 3.") are
# not paragraphs: they are joined to the paragraph that introduces them with ":".
ITEM = re.compile(r"^\(\d+\) ")


def fix_base(articles: list[dict], script: str = "cyrillic") -> list[str]:
    notes = []
    for ident, old, new in BASE_FIXES[script]:
        a = next(a for a in articles if a["article"] == ident)
        hits = [i for i, p in enumerate(a["paragraphs"]) if old in p]
        if len(hits) != 1:
            raise SystemExit(f"base fix {old!r} in {ident}: found in {len(hits)} paragraphs")
        a["paragraphs"][hits[0]] = a["paragraphs"][hits[0]].replace(old, new)
        notes.append(f"{ident}: the layout step read the line-end dash in {new!r} as hyphenation; restored "
                     f"(the Cyrillic copy has the two words).")
    joined = []
    for a in articles:
        out: list[str] = []
        for p in a["paragraphs"]:
            if out and ITEM.match(p) and (out[-1].endswith(":") or ITEM.match(out[-1].split("\n")[-1])):
                out[-1] += "\n" + p
                if a["article"] not in joined:
                    joined.append(a["article"])
            else:
                out.append(p)
        a["paragraphs"] = out
    if joined:
        notes.append(f"Items numbered '(1)', '(2)' … after a paragraph ending with ':' are kept in that paragraph as "
                     f"its points (tačke), as the amendments cite them ('члан 234. став 1. тачка 3.'): "
                     f"{', '.join(joined)}.")
    return notes


def base_articles(raw: bytes, script: str = "cyrillic") -> tuple[list[dict], list[str]]:
    """The 13/02 articles in the script the page shows (Cyrillic: yu_font.cyrillic_paragraphs), or, for check_latin,
    as the text layer reads through the Latin YU table (yu_font.gazette_paragraphs)."""
    paragraphs = cyrillic_paragraphs(raw) if script == "cyrillic" else gazette_paragraphs(raw)
    lines, headings, notes = base_lines(paragraphs, script)
    articles = with_headings(split_articles(lines, line_paragraphs=True), headings)
    notes += fix_base(articles, script)
    return articles, notes


def check_latin(articles: list[dict], raw: bytes) -> int:
    """Checks the Cyrillic reading of 13/02 against the reading of the same glyphs through the Latin YU table
    (MH-57's text): the same articles, titles and paragraphs, letter for letter once transliterated (case aside:
    the Latin table reads W as 'Nj' or 'NJ' by context). Returns the number of paragraphs compared."""
    latin_articles, _ = base_articles(raw, "latin")
    if [a["article"] for a in articles] != [a["article"] for a in latin_articles]:
        raise SystemExit("check_latin: the two readings split into different articles")
    compared = 0
    for a, b in zip(articles, latin_articles):
        for field in ("part", "section", "heading"):
            if latin(a.get(field, "")).casefold() != b.get(field, "").casefold():
                raise SystemExit(f"check_latin: {a['article']} {field}: {a.get(field)!r} / {b.get(field)!r}")
        if len(a["paragraphs"]) != len(b["paragraphs"]):
            raise SystemExit(f"check_latin: {a['article']}: {len(a['paragraphs'])} / {len(b['paragraphs'])} paragraphs")
        for x, y in zip(a["paragraphs"], b["paragraphs"]):
            if latin(x).casefold() != y.casefold():
                raise SystemExit(f"check_latin: {a['article']}: {x[:80]!r} / {y[:80]!r}")
            compared += 1
    return compared


CYRILLIC = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                    ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                     "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š", "A", "B", "V", "G", "D", "Đ", "E", "Ž",
                     "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C",
                     "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    return "".join(CYRILLIC.get(c, c) for c in text)


def words(text: str) -> list[str]:
    return re.findall(r"\w+", latin(text).casefold())


def compare(articles: list[dict], cyrillic_raw: bytes) -> None:
    from fetch_act import lines_of  # noqa: PLC0415
    lines = lines_of(cyrillic_raw, "cyr.pdf", "")
    cyr = split_articles(lines, allow_irregular=True, line_paragraphs=True)
    cyr = [a for a in cyr if a["article"].startswith("čl. ")]
    print(f"gazette: {len(articles)} articles, Cyrillic copy: {len(cyr)} (compared by position)")
    for a, b in zip(articles, cyr):
        x = words(" ".join(a["paragraphs"]))
        y = words(" ".join(b["paragraphs"]))
        if x == y:
            continue
        ops = [op for op in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes() if op[0] != "equal"]
        shown = "; ".join(f"{' '.join(x[i1:i2]) or '∅'} | {' '.join(y[j1:j2]) or '∅'}" for _, i1, i2, j1, j2 in ops[:6])
        print(f"{a['article']} ({b['article']} in the copy): {shown}")


def squeeze(text: str) -> str:
    """Text for comparing an inserted provision with its source, letter for letter in its script and case, without
    whitespace, dashes, hyphens and quotation marks (the 50/10 gazette page extracts with spaces and hyphens inside
    words)."""
    return re.sub(r"[\s\-–—\u00ad„“”\"']", "", text)


def inserted_texts(edit: dict) -> list[str]:
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        new = edit["article"]
        return [t for t in [new.get("heading", ""), new.get("section", "")] if t] + new["paragraphs"]
    return []


LATIN_WORD = re.compile(r"\b(?![IVXLC]+\b)\w*[A-Za-zčćžšđČĆŽŠĐ]\w*")


def verify_insertions(edits: list[dict], sources: dict[str, str]) -> list[str]:
    """Checks that every paragraph, title and article an edit inserts appears word for word in the amending
    act's text (sources: act -> text), and that no text an edit brings in (also the words a replacement puts in)
    has a word in Latin letters other than a Roman numeral: the amending acts print in Cyrillic, as 13/02 does.
    Returns the problems found."""
    problems = []
    for edit in edits:
        for text in inserted_texts(edit) + ([edit["new"]] if edit["op"] == "replace" else []):
            if LATIN_WORD.search(text):
                problems.append(f"{edit['by']}: Latin letters in {text[:60]!r}")
    squeezed = {act: squeeze(text) for act, text in sources.items()}
    for edit in edits:
        act = edit["by"].split()[0]
        if act not in squeezed:
            continue
        for text in inserted_texts(edit):
            if squeeze(text) not in squeezed[act]:
                problems.append(f"{edit['by']}: not found in {act}: {text[:60]!r}")
    return problems


# The 66/18 adopted text types a Latin 'j' for the Cyrillic 'ј' inside some words of its čl. 4 ('мjесто', 'захтjева'):
# read as 'ј' (a typing slip; the words have 'ј' elsewhere in the same article).
LATIN_J = re.compile(r"(?<=[а-яђјљњћџ])j(?=[а-яђјљњћџ])")


def amending_texts(offline: bool) -> dict[str, str]:
    """The texts the inserted provisions are checked against, all in Cyrillic as published: the 87/07 gazette page
    (the Cyrillic YU font, read as yu_font.cyrillic_paragraphs reads 13/02), the 50/10 gazette page and the 66/18
    adopted text."""
    from fetch_act import lines_of  # noqa: PLC0415
    from pdf_text import pdf_lines  # noqa: PLC0415
    gazette = "\n".join(pdf_lines(fetch("50/10 gazette", offline)))
    start = gazette.index("ОПШТЕМ") if "ОПШТЕМ" in gazette else 0
    adopted_66 = "\n".join(lines_of(fetch("66/18", offline), SOURCES["66/18"]["file"], ""))
    adopted_66 = LATIN_J.sub("ј", adopted_66)
    fetch("50/10", offline)   # kept in raw/ with the others; 50/10 inserted text is checked against the gazette
    correction = "\n".join(t for t, _ in cyrillic_paragraphs(fetch("87/07", offline)))
    return {"87/07": correction, "50/10": gazette[start:], "66/18": adopted_66}


NOTES = [
    "Not an official consolidated text: no consolidated text of this act was found on an official site, so the text is "
    "the original act (Službeni glasnik Republike Srpske 13/02) with its amendments applied by hand (MH-57), as recorded "
    "edit by edit in scripts/corpus/amendments/rs-zakon-o-opstem-upravnom-postupku.json and rebuilt by "
    "scripts/corpus/rs_zoup.py (in Cyrillic since MH-407). Applied, in this order: the correction 87/07 (ispravka), the Zakon o izmjenama i dopunama "
    "50/10 (33 articles) and the Zakon o izmjenama i dopunama 66/18 (16 articles). The National Assembly's list of adopted "
    "laws (checked 2026-12-13, newest entry August 2026) shows no later amendment.",
    "Sources. 13/02: the gazette pages (Službeni glasnik Republike Srpske 13/02, 18 March 2002, pp. 1-28) posted by the RS "
    "Government (vladars.net, ministry mper), read from the Wayback Machine snapshot 20260106220523 because vladars.net does not "
    "answer from the runner. They are the Cyrillic edition (MH-407): the text is set in the old YU Cyrillic font "
    "'CirTimes_New_Roman' (and ',Bold'), which draws Cyrillic letters on ASCII code points, so the text layer reads like Latin "
    "('Slu`beni glasnik'), but the glyph widths are those of Cyrillic letters (i 542, l 509, f 640 per mille: и, л, ф; Times New "
    "Roman has 278, 278, 333), and only the Roman numerals of the chapter titles are set in a Latin font (Times_New_Roman); "
    "scripts/corpus/yu_fonts.py lists the fonts. The text is read in Cyrillic by yu_font.cyrillic_paragraphs ({counts}). MH-57 read "
    "the same glyphs through the Latin YU table and called the pages the Latin edition; that reading agrees with the Cyrillic one "
    "letter for letter, case aside, in every title and in all {compared} paragraphs of the 2002 text (rs_zoup.check_latin, run on "
    "every build). The text was compared word by word with the Cyrillic copy of 13/02 posted by another RS ministry (mirl, "
    "snapshot 20260209104621): apart from the copy's own typing errors and its numbering slip (two articles '193', the second "
    "being 195) they agree; the differences that are slips of the gazette text are kept as published (see below). Paragraph "
    "breaks are taken from the gazette's first-line indents (yu_font.py); they agree with its extra spacing between paragraphs "
    "at all 2 928 line breaks inside the act's columns. "
    "87/07: the gazette page (Wayback snapshot 20260106203807), set in the same Cyrillic YU font and read the same way; its "
    "corrected words are checked against it. 50/10: the gazette page (Cyrillic, text layer in Unicode, Wayback snapshot "
    "20260106203807), against which every inserted provision is checked letter for letter; the National Assembly's adopted "
    "text (narodnaskupstinars.net, the Cyrillic file) is kept with the originals. 66/18: the National Assembly's adopted text in "
    "Cyrillic (narodnaskupstinars.net, 'Zak izmj dop Zak oup_ci.zip'; MH-57 used the Latin file '_la'), against which its "
    "inserted provisions are checked letter for letter; it types a Latin 'j' for 'ј' in some words of its čl. 4 ('мjесто', "
    "'захтjева'), read as 'ј'. The vladars.net file named for 66/18 holds pages 34-35 of issue 66/18 with a different act "
    "(Zakon o izmjenama i dopunama Zakona o izvršnom postupku), so the gazette wording of 66/18 is not verified.",
    "Language and script as published: Cyrillic throughout (13/02 and 87/07 in the Cyrillic edition of the gazette, 50/10 in "
    "its gazette page, 66/18 in the Assembly's Cyrillic text); until MH-407 the corpus held a Latin transliteration. The 2002 "
    "text is ekavian (решење, место), the provisions inserted or reworded by 50/10 and 66/18 are ijekavian (рјешење, мјесто), "
    "so amended articles mix both.",
    "50/10 čl. 1 (global replacements 'у цијелом тексту Закона у одговарајућем падежу'): every occurrence of 'државни орган' in "
    "the 2002 text was replaced by 'републички орган управе' in the same case and number (čl. 1 st. 1, 4, 20 st. 1 t. 2, 39 st. 2, "
    "40 st. 1, 41 st. 2, 3 and 4, 68 st. 5, 79 section title and st. 1 and 3, 83 st. 1, 211 st. 2), and every occurrence of "
    "'предузеће' by 'привредно друштво' (čl. 1 st. 2, 4, 20 st. 1 t. 3 twice, 79 section title and st. 1 and 3, 80 st. 3, 83 st. 1, "
    "152 st. 1 and 2, 154 st. 1, 156, 174 st. 2, 213 st. 4). The case of 'предузећа' was read from the context: nominative plural "
    "in čl. 1 st. 2 ('привредна друштва, установе и друге организације'), genitive singular elsewhere. Only the words themselves "
    "were replaced: 'други државни орган' (čl. 4) became 'други републички орган управе' although čl. 4 already names 'орган "
    "управе'; 'послове државне управе' (čl. 1 st. 2), 'предузетник' and the verb 'предузети' are other words and stay. Article and "
    "section titles were included ('у цијелом тексту'). Text inserted by 50/10 and 66/18 already uses the new terms.",
    "50/10 čl. 7: 'јавни' was deleted before 'правобранилац' (čl. 40, 211) and before 'тужилац' in every case (čl. 40, 46, 211, "
    "235, 247, 249, 253). Where 'Јавни' began the sentence the next word now begins it, capitalised: 'Тужилац, правобранилац и "
    "други републички органи управе …' (čl. 40 st. 1, 211 st. 2), 'Тужилац може …' (čl. 235 st. 4).",
    "Doubts in applying 50/10, read literally: (1) čl. 2 inserts čl. 20 st. 1 t. 4 as quoted, without the ';' that ends the other "
    "points, and renumbers the old t. 4-6 to 5-7, but t. 7 (old t. 6) still says 'по одредбама тач. 1. до 5. овог члана' (now t. 1 "
    "to 6 hold the rules): kept as published. (2) čl. 13 replaces the word 'прибити' in čl. 74 and 83; čl. 74 st. 1 also has "
    "'saopštenje pribio na vrata', another form of the verb, which the amendment does not name: kept. (3) čl. 26 deletes 'ili u "
    "postupku po privrednom prestupu' in čl. 234 st. 1 t. 3 and čl. 237 st. 1 t. 2; čl. 237 st. 1 t. 2 keeps 'odnosno za gonjenje "
    "za privredni prestup', which the amendment does not name. In čl. 237 the comma before the deleted words is dropped with them. "
    "(4) čl. 32 inserts čl. 276a and 276b after čl. 276, the last article of Glava XVIII (section '2. Privremeni zaključak o "
    "obezbeđenju'), with no title of their own; they carry that part and section, as does 66/18's čl. 276v. (5) čl. 19 (čl. 173): "
    "st. 4 was reworded and st. 3 deleted, so the reworded paragraph is now st. 3.",
    "Wording of the 50/10 gazette page used where the Assembly's adopted text differs: commas in 'општине, односно града' and "
    "'начелник, односно градоначелник' (čl. 26 st. 2), 'руководилац, односно старјешина' (čl. 31a st. 1, 31b st. 1 and 3, 189a "
    "st. 3, 199 st. 1), 'униште, по потреби' (čl. 189a st. 1), no comma in 'захтјева странка поднесе' (čl. 114 st. 2), the full stop "
    "ending čl. 240 st. 3 and 264 st. 3, 'Члан 57а.' (the adopted text has '57а.') and 'спровођењем' in čl. 276a (adopted text: "
    "'провођењем'). In čl. 31b st. 2 the gazette's dash between 'спреме' and 'одговарајућег смјера' is written '–' as in the "
    "adopted text.",
]


def build(offline: bool) -> int:
    raw = fetch("13/02", offline)
    articles, base_notes = base_articles(raw)
    compared = check_latin(articles, raw)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = verify_insertions(edits, amending_texts(offline))
    if problems:
        raise SystemExit("inserted text not found in the amending acts:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(str(e))
    from fetch_act import check_sequence  # noqa: PLC0415
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence after the amendments:\n  " + "\n  ".join(sequence))
    decoded = raw_text_counts(raw)
    notes = [NOTES[0], NOTES[1].format(counts=decoded, compared=compared)] + NOTES[2:] + [
        "Base text (13/02) as extracted: " + " ".join(base_notes),
        "Slips of the 2002 gazette text kept as published (the Cyrillic copy has the correct word): 'орагана' (čl. 26 st. 1), "
        "'закљука' (čl. 113), 'одредабама' (čl. 130), 'изједначва' (čl. 152 st. 2), 'одговрити' (čl. 166), 'реешење' (čl. 202), "
        "'Аднинистративно' (čl. 259); ijekavian 'рјешење' in čl. 205 and 227 st. 2 of the 2002 text is also as published. Where the gazette and the copy "
        "use different words that both read correctly or where it is unclear which is right, the gazette is followed: e.g. "
        "čl. 32 t. 3 'заступником или помоћником странке' (copy: 'пуномоћником'), čl. 152 st. 3 'неисправно састављене' (copy: "
        "'неистинито'), čl. 164 'имовинској' (copy: 'материјалној'), čl. 268 'положи' (copy: 'наложи'). "
        "'python3 scripts/corpus/rs_zoup.py --compare' prints every difference.",
    ]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Закон о општем управном поступку",
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18",
        "source_urls": [WAYBACK.format(**SOURCES[k]) if "snapshot" in SOURCES[k] else SOURCES[k]["url"]
                        for k in ("13/02", "87/07", "50/10", "50/10 gazette", "66/18", "13/02 cyr")],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def raw_text_counts(raw: bytes) -> str:
    """The glyphs the file draws in each font, for the note on the source (yu_fonts.survey)."""
    from yu_fonts import survey  # noqa: PLC0415
    return "glyphs drawn in the file, by font: " + ", ".join(
        r["font"] + " " + f"{r['glyphs']:,}".replace(",", " ") for r in survey(raw) if r["glyphs"])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="compare the base text with the Cyrillic copy")
    parser.add_argument("--base-only", action="store_true", help="print the 2002 base text as JSON lines and stop")
    args = parser.parse_args()
    if args.compare or args.base_only:
        articles, _ = base_articles(fetch("13/02", args.offline))
        if args.compare:
            compare(articles, fetch("13/02 cyr", args.offline))
        else:
            for a in articles:
                print(json.dumps(a, ensure_ascii=False))
        return 0
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
