#!/usr/bin/env python3
"""Ingests the Unsko-sanski kanton Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (MH-435).

  python3 scripts/corpus/usk_preschool_standards.py [--offline]

The Government's preschool standards (Službeni glasnik USK 27/18, item 741), which the Zakon o predškolskom odgoju i
obrazovanju 5/26 čl. 96 st. 2 keeps in force until new ones are adopted, with the three amending acts applied by
amend.py (scripts/corpus/amendments/canton-unsko-sanski-pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-
obrazovanje.json): Pedagoški standardi i normativi o dopuni … (31/21, item 1179), Pedagoški standardi o izmjenama i
dopunama … (26/22, item 1112) and Pedagoški standardi i normativi … o dopuni … (25/25, item 1425).

The act has no articles: it is divided into chapters "POGLAVLJE I." … "POGLAVLJE XVII.", each with a title and
paragraphs "(1)", "(2)", …, and closes with "ZAVRŠNE ODREDBE" (one paragraph, no chapter number). The amending acts
cite it so ("u poglavlju VIII, u dijelu „OSNOVNI USLOVI ZA PEDAGOŠKI RAD“ u stavu (1) tačka a)"). Each chapter is
an entry "čl. I" … "čl. XVII" with the chapter's title as "heading" (as the points of a decision are stored as
"čl. I", corpus/README.md), so that norms cite "čl. VIII st. 1 tač. a"; the closing part is the entry
"Završne odredbe" (not a numbered unit; it holds the entry into force).

Source and reading as in usk_education.py (the whole issue from www.sluzbeniglasnikusk.com, glyphs filled in white
dropped), but the act is printed in one column across the page, justified, and indents carry no meaning, so lines
are joined by the right margin: a line continues the one before when that one reaches the right margin (x1 ≥
RIGHT_MARGIN) or ends without punctuation before a line in lower case, unless it starts a paragraph "(N)", a list
item ("a)", "a.", a dash, a bullet), a table row (a digit) or a chapter. Tables (staff by group, hours per week,
staff by capacity) are kept as the text layer gives their lines, each line on its own; a quote reads them with
whitespace collapsed. 27/18 draws its letters with the right code points; 31/21 draws 'ž' as 'ţ' and 'đ' as 'Ď' in
some fonts, corrected with usk_education.WRONG_CODE_POINTS; 26/22 and 25/25 need no correction.
"""
import argparse
import dataclasses
import difflib
import datetime as dt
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

SLUG = "pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje"
TITLE = "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje"
ISSUE = {"number": "27/18", "date": "2018-09-07", "file": "5b926791e8532_27.pdf", "id": 450,
         "masthead": "Petak, 7. septembar 2018."}
START = "PEDAGOŠKE STANDARDE I NORMATIVE"
AMENDMENTS = [
    {"number": "31/21", "date": "2021-11-19", "file": "61979503ac9be_31.pdf", "id": 558, "item": "1179.",
     "title": "Pedagoški standardi i normativi o dopuni Pedagoških standarda i normativa za predškolski odgoj i "
              "obrazovanje", "adopted": "12. 11. 2021", "translate": usk.WRONG_CODE_POINTS},
    {"number": "26/22", "date": "2022-08-31", "file": "630f38be54256_26.pdf", "id": 590, "item": "1112.",
     "title": "Pedagoški standardi o izmjenama i dopunama Pedagoških standarda i normativa za predškolski odgoj i "
              "obrazovanje", "adopted": "28. 7. 2022"},
    {"number": "25/25", "date": "2025-11-07", "file": "691191dc0485f_25.pdf", "id": 704, "item": "1425.",
     "title": "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje o dopuni Pedagoških standarda i "
              "normative za predškolski odgoj i obrazovanje", "adopted": "2. 10. 2025"},
]
ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII"]
RIGHT_MARGIN = 555.0

RUNNING = re.compile(r"^7\.septembar 2018\. SLUŽBENI GLASNIK US KANTONA Broj 27 – Strana \d+$")
CHAPTER = re.compile(r"^POGLAVLJE ([IVX]+)\.$")
CLOSING = "ZAVRŠNE ODREDBE"
PARAGRAPH = re.compile(r"^\(\d+\)")
# A line that starts a unit of its own inside a paragraph: a lettered item "a)" or "a.", a dash or bullet, a digit
# (numbered items "1. …", table rows "1 Pedagog …", values "1* 2* 1"), a footnote mark "*", or the table head "R/B".
ITEM = re.compile(r"^([a-zčćđšž]\)|[a-z]\.\s|[-−–•]|\d|\*|R/B\b)")


def starts_unit(line: pdf_text.Line, previous: str) -> bool:
    text = line.text
    if PARAGRAPH.match(text) or CHAPTER.match(text) or text == CLOSING:
        return True
    if re.search(r"\b(od|do)$", previous) and re.match(r"^\d{1,2}\. [a-zčćđšž]", text):   # "u razdoblju od" / "1. oktobra"
        return False
    if re.match(r"^\d+ [a-zčćđšž]", text) and re.search(r"[^\W\d_]$", previous):   # "sa preko" / "25 godina radnog"
        return False
    if ITEM.match(text):
        return True
    # the bullets "o" are drawn in Courier New ("o Princip demokratičnosti"); "o" in Times New Roman is the preposition
    return text.startswith("o ") and "Courier" in line.font_start


def continues(previous: pdf_text.Line, line: pdf_text.Line) -> bool:
    if starts_unit(line, previous.text):
        return False
    if pdf_text.is_heading(previous.text) or pdf_text.is_heading(line.text):
        return False
    if previous.x1 >= RIGHT_MARGIN:
        return True
    return line.text[:1].islower() and not re.search(r"[.:;\d_]$", previous.text)


def act_lines(raw: bytes) -> tuple[list[str], list[tuple[str, str]]]:
    """The act's lines from its title to the signature, joined (see the module's docstring); and the hyphens kept at
    line ends (before, after)."""
    # The running header is dropped by its words, not by pdf_text.drop_running, which also takes a bare number at
    # the top of a page for a page number (the hours "11" of the social worker's table open page 19).
    # Superscripts ("6 m2", the "2" raised) become plain text, as pdf_text.drop_footnotes leaves them.
    flat = [dataclasses.replace(line, text=pdf_text.unmark(line.text))
            for _, _, lines in pdf_text.page_lines(raw, skip_white=True) for line in lines]
    flat = [line for line in flat if not RUNNING.match(line.text)]
    start = next(i for i, line in enumerate(flat) if line.text == START)
    end = next(i for i in range(start, len(flat)) if usk.SIGNATURE.match(flat[i].text))
    out: list[str] = []
    hyphens: list[tuple[str, str]] = []
    previous = None
    for line in flat[start:end]:
        if previous is not None and continues(previous, line):
            out[-1] = usk.join(out[-1], line.text, hyphens)
        else:
            out.append(line.text)
        previous = line
    return out, hyphens


def split(lines: list[str]) -> list[dict]:
    """Chapters into entries: "POGLAVLJE VIII." and the title lines under it (up to the first paragraph) give
    {"article": "čl. VIII", "heading": …}; "(N) …" starts a paragraph and later lines stay in it, one per line."""
    entries: list[dict] = []
    title = True
    for line in lines:
        chapter = CHAPTER.match(line)
        if chapter or line == CLOSING:
            entries.append({"article": f"čl. {chapter[1]}" if chapter else "Završne odredbe", "heading": "",
                            "paragraphs": []})
            title = bool(chapter)
            if not chapter:
                del entries[-1]["heading"]
            continue
        if not entries:
            continue   # the title of the act above the first chapter
        entry = entries[-1]
        if title and not PARAGRAPH.match(line):
            entry["heading"] = (entry["heading"] + ("" if entry["heading"].endswith("-") or not entry["heading"]
                                                    else " ") + line)
            continue
        title = False
        if PARAGRAPH.match(line) or not entry["paragraphs"]:
            entry["paragraphs"].append(line)
        else:
            entry["paragraphs"][-1] += "\n" + line
    numbers = [e["article"] for e in entries if e["article"].startswith("čl. ")]
    if numbers != [f"čl. {r}" for r in ROMAN]:
        raise SystemExit(f"chapters read: {numbers}")
    for e in entries:
        printed = [int(re.match(r"\((\d+)\)", p)[1]) for p in e["paragraphs"] if PARAGRAPH.match(p)]
        if printed != list(range(1, len(printed) + 1)):
            raise SystemExit(f"{e['article']}: paragraphs numbered {printed}")
    return entries


def inserted(edit: dict) -> list[str]:
    """usk_education.inserted, but for a replace a run that differs from the old words only in punctuation is left
    out (25/25 turns the full stop after 'usmjerenja' into a comma), and a list label or paragraph number that opens
    a run is not part of the words checked (26/22 'dodaje se nova tačka p) koja glasi: „te druga …')."""
    if edit["op"] != "replace":
        runs = usk.inserted(edit)
    else:
        old, new = edit["old"].split(), edit["new"].split()
        runs = []
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(a=old, b=new, autojunk=False).get_opcodes():
            bare = [re.sub(r"[^\w]", "", w) for w in new[j1:j2]]
            if tag == "insert" or (tag == "replace" and bare != [re.sub(r"[^\w]", "", w) for w in old[i1:i2]]):
                runs.append(" ".join(new[j1:j2]).strip(",."))
    return [re.sub(r"^([a-z]\)|\(\d+\))\s*", "", " ".join(run.split())) for run in runs]


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is found word for word in the amending act it names ("by": "26/22 tač. IV …")."""
    for edit in edits:
        act = edit["by"].split()[0]
        for words in inserted(edit):
            if words and words not in texts[act]:
                raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {words!r} not in the text of {act}")


def build(offline: bool) -> int:
    folder = ROOT / "corpus" / usk.JURISDICTION / SLUG
    raw = usk.fetch(usk.issue_url(ISSUE), folder / "raw" / ISSUE["file"], offline)
    lines, hyphens = act_lines(raw)
    articles = split(lines)
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}".rstrip(",.;") for a, b in hyphens if f"{a}-{b}" in text})
    amending_text = {}
    for amendment in AMENDMENTS:
        raw_amendment = usk.fetch(usk.issue_url(amendment), folder / "raw" / amendment["file"], offline)
        amending_text[amendment["number"]] = usk.amending_act_text(raw_amendment, amendment)
    edits = json.loads((HERE / "amendments" / f"{usk.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    check_inserted(edits, amending_text)
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE,
        "jurisdiction": usk.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{usk.GAZETTE_NAME} " + ", ".join([ISSUE["number"]] + [a["number"] for a in AMENDMENTS]),
        "source_urls": [usk.issue_url(ISSUE)] + [usk.issue_url(a) for a in AMENDMENTS],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": sum(a["article"].startswith("čl. ") for a in articles),
        "published": {"issue": ISSUE["number"], "date": ISSUE["date"],
                      "source": f"the issue's masthead ('{ISSUE['masthead']}')"},
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/usk_preschool_standards.py): the issue's text layer, glyphs filled in "
            "white left out, the running headers and page numbers dropped; the enacting clause and the act's title "
            "above the first chapter and the signature below the closing part are left out. The act is printed in one "
            "column across the page, so lines were joined by the right margin (the module's docstring); list items, "
            "the lines of a table and sentences printed after a list stay on lines of their own.",
            "Hyphens at line ends were kept: the act divides no word at a line end (every line of 27/18 that ends in "
            f"a hyphen ends in the first part of a compound). Compounds so joined ({len(kept)}): " + ", ".join(kept) + ".",
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} entries")
    return 0


NOTES: list[str] = [
    "Not an official consolidated text: none was found, so the text is the original act (Službeni glasnik USK 27/18, "
    "7 September 2018, item 741; adopted by the Government of the Canton on 28. 8. 2018, Broj: 03-017-2615/2018, under "
    "čl. 16 of the Zakon o Vladi Unsko-sanskog kantona 5/08 'a u vezi sa članom 5.' of the Zakon o predškolstvu 3/97, "
    "6/05, 23/11; in force on the day of adoption, 'Završne odredbe') with three amending acts applied by hand (MH-435), "
    "as recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-pedagoski-standardi-i-normativi-za-"
    "predskolski-odgoj-i-obrazovanje.json and rebuilt by scripts/corpus/usk_preschool_standards.py: the Pedagoški "
    "standardi i normativi o dopuni … (31/21, 19 November 2021, item 1179; adopted 12. 11. 2021, in force on the day of "
    "adoption 'a naknadno će se objaviti'), the Pedagoški standardi o izmjenama i dopunama … (26/22, 31 August 2022, item "
    "1112; adopted 28. 7. 2022, in force on the day of adoption) and the Pedagoški standardi i normativi … o dopuni … "
    "(25/25, 7 November 2025, item 1425; adopted 2. 10. 2025, in force on the day of adoption). Every text an edit inserts was checked to "
    "appear word for word in the amending act's gazette text.",
    "Status: the Zakon o predškolskom odgoju i obrazovanju 5/26 (corpus/canton-unsko-sanski/zakon-o-predskolskom-"
    "odgoju-i-obrazovanju) ended the Zakon o predškolstvu under which the act was adopted (čl. 96 st. 1) and keeps the "
    "act in application 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona' (čl. 96 st. 2, citing "
    "it as 27/18, 31/21, 26/22 i 25/25). No new standards under that law were found in the issues to 28/26.",
    usk.SOURCE_NOTE.replace("lists the law with the gazette numbers used here", "was not consulted for this act")
    + " Files: 27/18 5b926791e8532_27.pdf (archive id 450), 31/21 61979503ac9be_31.pdf (id 558), 26/22 "
    "630f38be54256_26.pdf (id 590), 25/25 691191dc0485f_25.pdf (id 704); the dates are the issues' mastheads (the "
    "archive lists 25/25 under 10. 11. 2025, its masthead reads 'Petak, 7. novembra 2025.').",
    "Form of the entries: the act numbers no articles; its chapters 'POGLAVLJE I.' … 'POGLAVLJE XVII.' are the entries "
    "'čl. I' … 'čl. XVII', each with the chapter's title as 'heading', and their paragraphs '(1)', '(2)', … as printed, so "
    "that 'u poglavlju VIII … u stavu (1) tačka a)' of the amending acts is čl. VIII st. 1 tač. a. The closing part "
    "'ZAVRŠNE ODREDBE' (one paragraph '(1)', the entry into force; no chapter number) is the entry 'Završne odredbe'.",
    "Applying 31/21: its tač. I adds, after st. (9) 'Uslovi angažmana prema kapacitetu ustanove' of chapter XII, 'novi "
    "stav' without a number ('Direktor iz prethodnog stava ima pravo na dodatak na plaću …'); it is kept as an unnumbered "
    "paragraph after st. (9).",
    "Applying 26/22: tač. I inserts st. (3) and (4) in chapter I and renumbers st. (3)-(8) as (5)-(10); tač. II (chapter V "
    "st. (5) a sentence added, st. (16) 25 → 28); tač. III (chapter VIII st. (1) a) 3,6 → 3 and 6 → 5, b) 2,4 → 2 and 6 → "
    "5: 'broj 6' read as the 6 m2 of open space, the only '6' that is an area; st. (6) new item p), the full stop after "
    "o) 'pozornica.' kept); tač. IV (chapter IX st. (1) and (2) replaced, the new st. (2)'s table kept in the order of its "
    "cells in the issue's text layer; st. (9) 'djeca sa posebnim potrebama' → 'djeca sa teškoćama u razvoju' and a "
    "sentence added; st. (10), which prints 'djece sa posebnim potrebama', changed to 'djece sa teškoćama u razvoju'; st. "
    "(12) 'mijenja se i glasi' quotes only its table ('optimum (min-max) a) … b) …'), so the number (12) and the words "
    "'Kraći i specijalizirani programi' were kept and the table replaced); tač. V numbers its points (1), (1), (2): the "
    "first replaces chapter X st. (1), the second st. (2) (its new text ends 'nadležnog Ministarstva' with the full stop "
    "after the closing quotation mark, kept so), the third st. (8); tač. VI (chapter XI st. (8) 'javne i privatne "
    "predškolske' added after 'kapacitetu'; st. (10) replaced; a new st. (15), printed without its number, numbered (15) "
    "as the amending point names it); tač. VII (chapter XII, below); tač. VIII (chapter XIII st. (13) table replaced, its "
    "asterisks printed without a footnote; new st. (14)); tač. IX (chapter XIV st. (7) fourth bullet 10 → 11); tač. X "
    "(chapter XV st. (6) and (7) deleted; the later paragraphs keep their numbers (8) to (17), as the amending act "
    "renumbers nothing); tač. XI (chapter XVII new st. (2) to (5), st. (2) becomes (6)). tač. XII is its entry into force.",
    "Applying 26/22 tač. VII (chapter XII), whose alineja numbers do not all fit the lists of 27/18: st. (1) 'alineja 12' "
    "'javne' → 'predškolske' (the twelfth item, 'zastupanje i prestavljanje javne ustanove'); st. (1) 'alineja 18' "
    "'ostali poslovi': the director's list has seventeen items, the last, 'ostali poslovi', printed without a dash, and "
    "the sentence was added there; st. (2) 'alineja 10' 'ravnateljem' → 'direktorom': the only 'ravnateljem' is in the "
    "eleventh item, changed there; st. (2) 'alineja 12' 'iza riječi „ustanove“': the twelfth item ('pripremanje izvješća o "
    "radu u odgojno obrazovnoj ustanovi') has no word 'ustanove', and of the two items that end in it (the eleventh, "
    "'… sa direktorom ustanove', and the sixteenth, '… kao i ostali poslovi po nalogu direktora ustanove') the words "
    "'(potrebne interventne zamjene i pomoć pri realizaciji odgojnog procesa).' were added after the sixteenth, the "
    "only reading in which they make sense (a reading, not certain); st. (5) 'alineja 7' 'škole' → 'predškolske "
    "ustanove' (the seventh line of the secretary's list); st. (9) the coordinator's row: the amending act quotes the "
    "old text as 'na 10 odgojnih grupa …' where 27/18 prints 'Na 10 …', and its new words, in lower case, replace it; "
    "a sentence below the table (printed without a full stop inside the quotation marks, kept so); the bookkeeper's "
    "row 'Po ustanovi' → 'po ustanovi ili angažiranjem ovlaštenog knjigovođe/ knjigovodstvenog biroa …' (point (8), "
    "which names no chapter, read as chapter XII like the points before it).",
    "Applying 25/25: tač. I deletes the full stop at the end of chapter X st. (7) tač. a), adds a comma, and adds 'ili "
    "fizioterapeutskog' after 'pedijatrijskog ili akušerskog'; the item now ends '… pedijatrijskog ili akušerskog ili "
    "fizioterapeutskog usmjerenja,' with a comma, as the amending act says. tač. II is its entry into force.",
    "Amendment check (2026-12-17): the text of every issue of Službeni glasnik USK from 27/18 to 28/26 (29. 11. 2026, the "
    "last in the archive; 273 issues) was searched for the act's title in its case forms ('Pedagoški standardi i "
    "normativi', 'Pedagoških standarda i normativa', 'Pedagoškim standardima i normativima' for preschool education) and "
    "for '27/18': only 31/21, 26/22 and 25/25 amend it (25/25 cites it as 27/18, 31/21 i 26/22; 5/26 čl. 96 st. 2 as "
    "27/18, 31/21, 26/22 i 25/25); acts in 32/18 (the Ministry's Odluka o donošenju Programa predškolskog odgoja i "
    "obrazovanja u godini pred polazak u osnovnu školu, under 'Poglavlja V. stav (1) pod e) i stav (22)'), 13/19, 22/20 "
    "and 4/25 cite it, and the Government's work programmes in 20/20, 7/21 and 11/22 plan new standards; no correction "
    "(ispravka) and no Constitutional Court decision naming it was found. Decisions of the Constitutional Court of the "
    "Federation published only in Službene novine FBiH were not searched.",
    "Kept as published: 'odgajtelj' in chapter X st. (1) of 27/18 is gone with the st. (1) of 26/22 ('odgajatelji'); "
    "'predškolska ustanova može imati ima pedagoga' (chapter XI st. (1)); the psychologist's table in chapter XI st. (13) "
    "is headed 'Poslovi stručnog saradnika – pomoćnik u odgojno-obrazovnom procesu'; chapter XI st. (14) says 'Osobe iz "
    "stava (2) i stava (3) ovog člana', meaning its second and third lines; 'odgojno.obrazovnom' (chapter XI st. (8)); "
    "'utvrđujuju' (chapter VI st. (1)); 'do kumentacije', 'adržaja' (chapter XII st. (5)); 'i sl..' (chapter III st. (1)); "
    "'20 - 22oC', '18oC', '5oC', '35oC' (chapter XV: the degree sign is a raised 'o'); the bullets 'o' (chapters I and "
    "V), '−' and '•' as printed. 26/22 names chapter XIV 'MJERE ZDRAVSTVENE ZAŠTITE I PREHRANE DJECE U DJEČIJEM VRTIĆU' "
    "where 27/18 prints 'DJEČJEM'.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
