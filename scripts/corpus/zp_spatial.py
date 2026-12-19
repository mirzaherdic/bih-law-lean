#!/usr/bin/env python3
"""Ingests the spatial planning and construction law of Županija Posavska (Posavski kanton; roadmap phase 5, MH-163)
from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_spatial.py [--dump]

The canton has one law for both fields (corpus/sources/canton-posavski.md, "Županija Posavska: spatial planning and
construction (MH-163)"):

  * Zakon o prostornom uređenju i građenju Županije Posavske, 6/16 (adopted 18. 7. 2016; repealed the Zakon o
    prostornom uređenju 5/99 and the Zakon o građenju Županije Posavske 5/99, 7/00, 5/01), with the amending laws
    10/19 and 9/24 applied by amend.py (scripts/corpus/amendments/canton-posavski-zakon-o-prostornom-uredjenju-i-
    gradjenju-zupanije-posavske.json).

Source and reading as in zp_education.py, whose functions this recipe uses: the whole issues from the Government's
Proton Drive share (read with proton_drive.py into the act's raw/ folder when missing, checked by SHA-256), the two
justified columns rejoined into paragraphs where a line reaches its column's right edge (zp_education.paragraph_lines;
the act numbers its paragraphs '(1)' and its list items 'a)' or with dashes), wrong code points of the 2016 and 2019
fonts corrected, running headers dropped, the act cut from its title to the line before the signature block and split
with fetch_act.split_articles. Lines the layout step breaks inside a sentence are joined ("splits", each read on the
page geometry: a continuation line starts at the column's hanging indent, x0 + 18 points, a new paragraph at the
column's left edge). --dump prints the act's lines before the split.

9/24 čl. 3 st. 1 adds 'grad/' (or 'gradski/') 'u odgovarajućim padežima' before every 'općina' / 'općinski' in about
a hundred provisions it lists; each such edit is a replace on the provision named, marked "inflected" (the case form is
read in its sentence, so the words inserted are not printed in the amending act as such; usk_education.check_inserted).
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
import fetch_act  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from usk_education import check_inserted  # noqa: E402

JURISDICTION = zp.JURISDICTION
SLUG = "zakon-o-prostornom-uredjenju-i-gradjenju-zupanije-posavske"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"

ISSUES = {
    "6/16": {"file": "nn-zp-2016-06.pdf", "folder": "2010-2019/2016", "name": "Narodne novine ŽP broj 6_.pdf",
             "date": "2016-07-18", "masthead": "Godina 21 Broj 6 Orašje, 18. srpanj 2016. godine",
             "sha256": "7276e695a58c650814fb61ab2a9d073e626791eba3f7343b343c596a6b34c3e1", "translate": zp.WRONG},
    "10/19": {"file": "nn-zp-2019-10.pdf", "folder": "2010-2019/2019", "name": "Narodne novine ŽP broj 10_.pdf",
              "date": "2019-10-11", "masthead": "Godina 24 Broj 10 Orašje, 11. listopad 2019. godine",
              "sha256": "29f310d03c3c2c7587202c635622dab3163aba1bee064719ae3de6601c404c7c", "translate": zp.WRONG},
    "9/24": {"file": "nn-zp-2024-09.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 9.pdf",
             "date": "2024-07-10", "masthead": "Godina 29 Broj 9 Orašje, 10. srpnja 2024. godine",
             "sha256": "4183552eff720df5228f7f3eb839fff733770c2de449ee5a59f4fc22a2c4431b", "translate": None},
}

ACT = {
    "title": "Zakon o prostornom uređenju i građenju Županije Posavske",
    "issue": "6/16", "start": "ZAKON", "skip": ["o prostornom uređenju i građenju Županije", "Posavske"],
    "adopted": "18. 7. 2016", "number": "01-02-59/16", "expected": 205,
    "splits": [
        {"join": "(Pk) je dio građevine", "reason": "čl. 2 tač. 32 f): 'Potkrovlje'' (Pk)' broken after the term"},
        {"join": "Prostorni plan područja posebnih obilježja Županije, Prostorni i Urbanistički plan općina",
         "reason": "čl. 71 st. 3: a short line inside the sentence, the next line at the hanging indent"},
        {"join": "Povjerenstva, kojeg imenuje općinsko vijeće",
         "reason": "čl. 72 st. 1: a short line inside the sentence ('stručne ocjene' / 'Povjerenstva'), the next line "
                   "at the hanging indent"},
        # words the gazette divides at a line end without a hyphen (the first part ends one line, the rest starts the
        # next; the join put a space between them): whitespace only
        *({"respace": old, "new": new, "reason": f"{where}: a word divided at a line end without a hyphen"}
          for where, old, new in (
              ("čl. 2 tač. 32 f", "iznad p osljednje", "iznad posljednje"),
              ("čl. 2 tač. 32 g", "krovnim ravni ma donjeg", "krovnim ravnima donjeg"),
              ("čl. 2 tač. 32 g", "stupnjeva i k rovnim", "stupnjeva i krovnim"),
              ("čl. 2 tač. 32 h", "isključiv o koristi", "isključivo koristi"),
              ("čl. 2 tač. 32 h", "funkciji osno vne", "funkciji osnovne"),
              ("čl. 88 st. 2", "arhitekton sko-urbanističkih", "arhitektonsko-urbanističkih"),
              ("čl. 88 st. 2", "(\"Služben e novine", "(\"Službene novine"),
              ("čl. 121 st. 5", "invesitor i i zvođač", "invesitor i izvođač"))),
        {"join": "Posavske)", "reason": "čl. 31: the article title printed over two lines"},
        {"join": "(1) ovog Zakona izdaje se rješenje o završetku građevine.",
         "reason": "čl. 140 st. 2: a reference to 'člankom 121.' / '(1) ovog Zakona' broken at the line end and read as "
                   "paragraph (1)"},
    ],
    # article titles printed without parentheses on the line under the heading, read as the article's title
    "plain_titles": {"čl. 126": "Dokaz o pravu građenja", "čl. 127": "Postupak izdavanja odobrenja za građenje",
                     "čl. 162": "Obvezni, izvanredni i slučajni inspekcijski pregledi"},
    "amendments": [
        {"number": "10/19", "title": "Zakon o izmjenama Zakona o prostornom uređenju i građenju Županije Posavske",
         "start": "ZAKON O IZMJENAMA ZAKONA", "adopted": "2. 10. 2019", "published": "11. 10. 2019",
         "in_force": "19. 10. 2019", "number_assembly": "01-02-85/19",
         "articles": "čl. 1 (čl. 195 st. 1 and 3), čl. 2 (čl. 196), čl. 3 (entry into force, the eighth day after "
                     "publication)"},
        {"number": "9/24", "title": "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju Županije "
                                    "Posavske",
         "start": "ZAKON", "adopted": "10. 7. 2024", "published": "10. 7. 2024", "in_force": "10. 7. 2024",
         "articles": "čl. 1 (čl. 9 st. 2 tač. i, j), čl. 2 (čl. 121 st. 4, sixth to eighth indent), čl. 3 ('grad/' "
                     "before 'općina' in the provisions it lists, and ten word changes), čl. 4 (entry into force on "
                     "the day of publication)"},
    ],
}


def amending_texts() -> dict[str, str]:
    """Each amending act's text, from its title to the signature, whitespace collapsed (for check_inserted)."""
    out = {}
    for a in ACT["amendments"]:
        issue = ISSUES[a["number"]]
        lines, _, _ = zp.paragraph_lines(read_issue(a["number"]), issue["translate"])
        start = next(i for i, line in enumerate(lines) if line.startswith(a["start"]))
        end = next(k for k in range(start, len(lines)) if lines[k].startswith(zp.SIGNATURE))
        out[a["number"]] = " ".join(" ".join(lines[start:end]).split())
    return out


def read_issue(number: str) -> bytes:
    issue = ISSUES[number]
    saved = zp.ISSUES.get(number)
    zp.ISSUES[number] = issue
    try:
        return zp.read_issue(FOLDER, number)
    finally:
        if saved is None:
            del zp.ISSUES[number]
        else:
            zp.ISSUES[number] = saved


def act_lines() -> tuple[list[str], dict]:
    issue = ISSUES[ACT["issue"]]
    lines, hyphens, counts = zp.paragraph_lines(read_issue(ACT["issue"]), issue["translate"])
    lines = zp.cut(lines, ACT["start"], ACT["skip"])
    lines = zp.apply_splits(lines, ACT["splits"])
    text = "\n".join(lines)
    return lines, {"hyphens": sorted({h for h in hyphens if h in text}), "counts": dict(counts)}


PART_LABEL = re.compile(r"^(\d)\. ?dio$")
# 'IV PLANSKI DOKUMENTI', 'I.NAČELA'; not the second line of a title ('III. SUDIONICI U PROJEKTIRANJU' / 'I GRAĐENJU',
# 'I. IZRADA NOVIH I USKLAĐIVANJE' / 'VAŽEĆIH PLANSKIH DOKUMENATA', 'V TEHNIČKA DOKUMENTACIJA GRAĐEVINE' / 'ILI ZAHVATA
# U PROSTORU'): every chapter I of the act is printed 'I.'
CHAPTER_TITLE = re.compile(r"^(?!I )[IVX]+(\. ?| )[A-ZČĆŽŠĐ]")


def capitals(line: str) -> bool:
    letters = [c for c in line if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


def take_titles(lines: list[str]) -> tuple[list[str], list[str]]:
    """Removes the division titles and returns the lines left and each article's "part", in article order.

    The act is divided into parts printed as a label on a line of its own ('1. dio', '3.dio') over a title in capitals,
    the first part ('OPĆE ODREDBE') without a label, and most parts into chapters ('I. TEMELJNA NAČELA PROSTORNOG' /
    'PLANIRANJA'); a title printed over two or three lines is one title. fetch_act.split_articles reads the label in
    lower case as text of the article before it, so the titles are taken here: part is '<label> <TITLE>' (or 'OPĆE
    ODREDBE'), followed by ' / <chapter>' within a chapter."""
    out: list[str] = []
    parts: list[str] = []
    main = chapter = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        label = PART_LABEL.match(line)
        if label or (line == "OPĆE ODREDBE" and not main):
            j = i + 1 if label else i
            words = []
            while j < len(lines) and capitals(lines[j]) and not (words and CHAPTER_TITLE.match(lines[j])):
                words.append(lines[j])
                j += 1
            main = (line + " " if label else "") + " ".join(words)
            chapter = ""
            i = j
            continue
        if capitals(line) and CHAPTER_TITLE.match(line):
            words = [line]
            j = i + 1
            while j < len(lines) and capitals(lines[j]) and not CHAPTER_TITLE.match(lines[j]) \
                    and not fetch_act.ARTICLE.match(lines[j]):
                words.append(lines[j])
                j += 1
            chapter = " ".join(words)
            i = j
            continue
        if fetch_act.ARTICLE.match(line):
            parts.append(main + (" / " + chapter if chapter else ""))
        out.append(line)
        i += 1
    return out, parts


def build(dump: bool) -> int:
    lines, report = act_lines()
    if dump:
        print("\n".join(lines))
        return 0
    lines, parts = take_titles(lines)
    articles = split_articles(lines, line_paragraphs=False)
    if len(parts) != len(articles):
        raise SystemExit(f"{len(parts)} article headings, {len(articles)} articles")
    for a, part in zip(articles, parts):
        a.pop("part", None)
        a.pop("section", None)
        rest = {k: a.pop(k) for k in list(a) if k != "article"}
        a.update({"part": part, **rest})
    for a in articles:
        title = ACT["plain_titles"].get(a["article"])
        if title:
            if a["paragraphs"][0] != title or "heading" in a:
                raise SystemExit(f"{a['article']}: title {title!r} not on its own line")
            a["paragraphs"] = a["paragraphs"][1:]
            rest = {k: a.pop(k) for k in list(a) if k not in ("article", "part")}
            a.update({"heading": title, **rest})
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    log: list[str] = []
    if EDITS.exists():
        edits = json.loads(EDITS.read_text(encoding="utf8"))
        check_inserted(edits, amending_texts())
        log = amend.apply(articles, edits)
    issue = ISSUES[ACT["issue"]]
    numbers = [ACT["issue"]] + [a["number"] for a in ACT["amendments"]]
    meta = {
        "title": ACT["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": ACT["issue"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {"folder": ISSUES[n]["folder"], "name": ISSUES[n]["name"], "sha256": ISSUES[n]["sha256"]}
                         for n in numbers},
        "notes": NOTES + [
            SOURCE_NOTE,
            "Text as extracted (scripts/corpus/zp_spatial.py, with the layout functions of zp_education.py): the issue's "
            "text layer; lines joined into paragraphs where a line reaches its column's right edge (the columns are "
            "justified, so a line that stops short ends its paragraph or a line the gazette breaks; such lines inside a "
            "numbered paragraph stay in it, on lines of their own); running headers and page numbers dropped; the "
            "enacting clause above the title and the signature block below the last article left out.",
            "Paragraph boundaries set by hand where the layout does not show them, each read on the page geometry: "
            + "; ".join(f"{s.get('at') or s.get('join') or s.get('respace')!r} ({s['reason']})" for s in ACT["splits"])
            + ".",
            "Paragraph numbers the gazette prints run in, inside the line of the paragraph before, stay in that "
            "paragraph as printed; the act's own numbering goes on as if they were not there, so the next paragraph "
            "repeats the number: čl. 35 st. 6 ('… odredbe zoning plana. (7) Na područjima …', then '(7) Zoning plan …'), "
            "čl. 36 st. 2 ('… oblikovanje građevina. (3) Radi što …', then '(3) Provedbeni …'), čl. 50 st. 4 ('… ovog "
            "Zakona. (4) Revizija plana …'), čl. 98 st. 6 ('… u određenom roku. (7) U izvješću …', then '(7) prije "
            "početka …'), čl. 149 st. 1 ('… primijenjenih članaka. (2) Kod promjene …', then '(2) Zahtjev …').",
            "Article titles printed without parentheses on the line under the heading are the article's heading as "
            "printed: " + ", ".join(f"{k} '{v}'" for k, v in ACT["plain_titles"].items()) + ".",
            "Division titles: parts are printed as a label on a line of their own ('1. dio', '3.dio', as printed) over a "
            "title in capitals, the first ('OPĆE ODREDBE') without a label; 'part' is '<label> <TITLE>', followed by "
            "' / <chapter>' within a numbered chapter (titles printed over two or three lines joined; the chapter "
            "numbers as printed: two chapters 'VI.' in 1. dio, 'IV' and 'V' without a full stop).",
            "Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
            + ", ".join(f"'{a}' to '{b}' ({report['counts'][a]}× in the issue)"
                        for a, b in zip(*issue["translate"]) if report["counts"].get(a))
            + " ('Ċ' and 'Ď' both stand for a lower-case 'đ'; U+F02D is the list dash of the Symbol font).",
            f"Hyphens at line ends were kept: the gazette divides no word at a line end (every line of the act that ends "
            f"in a hyphen ends in the first part of a compound). Compounds so joined ({len(report['hyphens'])}): "
            + ", ".join(report["hyphens"]) + ".",
            "Amending laws applied (scripts/corpus/amendments/" + f"{JURISDICTION}-{SLUG}.json, each edit naming the "
            "amending article it carries out; every word an edit inserts is checked against the amending law's text, "
            "except the case forms of 'grad/' and 'gradski/' that 9/24 čl. 3 st. 1 adds 'u odgovarajućim padežima', "
            "marked \"inflected\"): "
            + "; ".join(f"{a['number']} {a['title']} (adopted {a['adopted']}, published {a['published']}, in force "
                        f"{a['in_force']}): {a['articles']}" for a in ACT["amendments"]) + ".",
            AMENDMENT_CHECK,
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = FOLDER / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "repealed"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


SOURCE_NOTE = (
    "Source: the whole issues of Narodne novine Županije Posavske posted by the Government of Županija Posavska: "
    "www.zupanijaposavska.ba ('Vlada' → 'Narodne Novine') links a Proton Drive share (source_urls) holding each issue as "
    "a PDF, one folder per period; the share is end-to-end encrypted, its files read with scripts/corpus/proton_drive.py "
    "and identified by their folder, name and SHA-256 in source_files. No other official copy and no consolidated text "
    "was found.")

AMENDMENT_CHECK = (
    "Amendment check (2026-12-19, MH-163): the chronological registers in the share (1998–2009, 2015, 2018–2025) and the "
    "text of every issue of Narodne novine of 2010 to 2026 (1/26 to 15/26, the last in the share on 2026-12-19) were "
    "searched for 'prostornom uređenju i građenju' (amending laws, consolidated texts, corrections and the gazette "
    "numbers later acts cite): the amending laws 10/19 and 9/24 and no other; issues of 2025 and 2026 cite the act as "
    "'6/16, 10/19, 9/24' (3/25, 17/25, 2/26). The Government's work programme for 2025 (2/25) plans a further Zakon o "
    "izmjenama i dopunama for the second quarter of 2025; none was published by 15/26. Decisions of the Constitutional "
    "Court of the Federation published only in Službene novine FBiH were not searched; its judgment of 29. 1. 2026 "
    "printed in 4/26 (the term 'županija' in acts of authorities in the Federation is not in conformity with the FBiH "
    "Constitution) changes no word of this act, whose text is kept as published.")

NOTES: list[str] = [
    "The original act (Narodne novine Županije Posavske 6/16, 18 July 2016; adopted by the Assembly on 18. 7. 2016, "
    "Broj: 01-02-59/16; in force on the eighth day after publication, čl. 205, i.e. 26. 7. 2016). It repealed the Zakon "
    "o prostornom uređenju 5/99 and the Zakon o građenju Županije Posavske 5/99, 7/00, 5/01 (čl. 204).",
    "Kept as printed (the text layer of 6/16; norm quotes copy them): 'o pćinskoj' (čl. 101 st. 4, a space glyph "
    "inside the word on the line, so 9/24 adds no 'grad/' there); the "
    "marks '' after 'Potkrovlje', 'Mansarda', 'Mezanin' (čl. 2 tač. 32); misprints such as 'načieće' (čl. 2 tač. 24), "
    "'zavrpne', 'kji' (tač. 29), 'u dalem tekstu' (čl. 21 st. 1), '71//08' (čl. 22 st. 3), 'posebnih posebnih' (čl. 69 "
    "st. 5), 'invesitor' (čl. 121 st. 5), 'struke struke' (čl. 122 st. 3), 'se izdaje se' (čl. 145 st. 1), 'slobodan "
    "slobodan', 'povjeri povjeri' (čl. 180 st. 1, čl. 177 st. 1). čl. 2 numbers its definitions '1.' to '51.' in its "
    "paragraph (1); čl. 52 st. 1, čl. 56 st. 1 and čl. 149 st. 1 print '(1) (1)'; čl. 50 st. 3 begins '56. ovog Zakona' "
    "(a reference 'iz članka' / '56.' broken at the page's paragraph number); čl. 67 st. 4 begins 'se izdaje' (one "
    "sentence printed across '(3)' and '(4)'); čl. 98 st. 7 prints a list labelled '(7)', '1.', '2.'; čl. 105 and čl. 163 "
    "st. 1 print a dash before lines that continue the item above; čl. 169 st. 1 ends with a second '(1) Inspektor ima "
    "pravo …' inside it; čl. 187 st. 1 prints its first offence over two indents, so the 'alineja 5. do 10.' of st. 4 count "
    "the printed indents.",
    "Cross-references as printed that do not point where the context leads (read in MH-163, not corrected): čl. 46 st. 3 "
    "to 5 cite 'stavka (3)' for the expert debate of st. 2; čl. 75 st. 4 cites 'roku iz stavka (2)' for the 8 days of "
    "st. 3; čl. 97 st. 6 cites itself; čl. 117 st. 1 cites 'članka 104. do članka 115.' (104–107 are the Engineering "
    "Chamber); čl. 132 st. 10 cites 'članku 42. stavak 2.'; čl. 147 st. 3 cites čl. 140 to 146 where čl. 149 st. 1 cites "
    "140 to 145; čl. 180 st. 1 cites 'članak 92. stavak 8', 'članak 10' and 'članak 91.stavak 12' for duties of čl. 96 "
    "st. 8, 10, 12; čl. 183 st. 1 cites čl. 92 st. 3, 5, 7 for duties of designers (čl. 97); čl. 2 tač. 9 cites 'uvjet iz "
    "prethodnog stavka'.",
    "9/24 čl. 3 st. 1 read in the sentence of each word: 'grad/' (nominative, accusative singular), 'grada/' (genitive "
    "singular, also after 'dvije'), 'gradu/', 'gradom/', 'gradovi/' (nominative plural: 'Gradovi/Općine su dužne'), "
    "'gradove/' (accusative plural, 'od značaja za gradove/općine'), 'gradova/' (genitive plural: 'sporazumne odluke "
    "gradova/općina', 'dvije ili više gradova/općina'), 'gradovima/', and 'gradsk-' with the ending of 'općinsk-'; the "
    "inserted word takes the capital of a word at the start of a sentence, the word after the slash keeps its own. "
    "Literal results kept: 'dva grada/općine' (čl. 29, with st. 3), 'dvije grada/općine' (čl. 41 st. 2), 'te "
    "gradovi/općine utvrdile' (čl. 29 st. 2). 9/24 čl. 3 st. 7 adds 'gradonačelnika, odnosno' before 'općinskog' in čl. 142 "
    "st. 10, where st. 1 had already made it 'gradskog/općinskog načelnika': the words are put before 'gradskog/'.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dump", action="store_true", help="print the act's lines before the split and stop")
    args = parser.parse_args()
    return build(args.dump)


if __name__ == "__main__":
    sys.exit(main())
