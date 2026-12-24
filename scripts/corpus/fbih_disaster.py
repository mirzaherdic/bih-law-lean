#!/usr/bin/env python3
"""Builds the FBiH Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća (MH-280):
the 2003 gazette text with its two amending laws applied.

  python3 scripts/corpus/fbih_disaster.py [--offline] [--base-only]

Source: the gazette pages of Službene novine Federacije BiH 39/03 (the law), 22/06 and 43/10 (Zakon o izmjenama i
dopunama), posted together in one PDF ("SNFBIH-2003_39-2006_22-2010_43.pdf") by the Federal Civil Protection
Administration (Federalna uprava civilne zaštite, fucz.gov.ba), which administers the law. No official consolidated
text exists, so this recipe:
  1. reads the PDF's text layer (old YU font, decoded by yu_font.decode: here '~' č, '`' ž, '{' š, '}' ć, '|' đ,
     '^' Č, '@' Ž, '[' Š, ']' Ć, '\\' Đ; 'q' lj occurs only in the running headers ("Ponedjeqak"); 'w', 'W', 'Q',
     'x' do not occur), laid out by pdf_text.page_lines with a word-gap threshold of 0.12 em instead of 0.2 (the
     gazette's justified columns set word gaps so tight that 0.2 em runs words together: "Proglašavase Zakonozaštiti");
  2. joins the lines of the 39/03 pages into titles, article headings and paragraphs by their position in the
     column (join_base): a line indented from the column's left edge starts a paragraph or a list item; a line
     further in continues a list item; a line at the left edge continues the paragraph, unless it follows a
     paragraph and reads as a chapter title ("XIV - RADNI ODNOSI"), section title ("2. Nadležnost kantona") or
     sub-title ("1) Sklanjanje ljudi i materijalnih dobara"); a line at the left edge after a title continues it.
     List items stay in their paragraph, one per line (corpus/README.md);
  3. builds the articles itself (paragraphs are not numbered in this act; chapter titles become "part", section
     titles "section", with the sub-title after " / "; articles have no titles of their own);
  4. applies scripts/corpus/amendments/fbih-zakon-o-zastiti-i-spasavanju-ljudi-i-materijalnih-dobara-od-
     prirodnih-i-drugih-nesreca.json with amend.py (22/06, then 43/10), after checking that every paragraph and
     article an edit inserts appears in the amending law's text (whitespace, hyphens and quotation marks
     ignored) and that every article of the two amending laws is either the "by" of an edit or listed in
     NOT_APPLIED;
  5. writes corpus/fbih/<slug>/{meta.json,articles.jsonl} ("consolidated": false).

Corrections of extraction artefacts in the 39/03 text (each also written to meta.json notes):
  - the issue's masthead ("Godina X – Broj 39", date, "SARAJEVO", subscription price, ISSN), which the PDF draws
    after the first paragraph of čl. 5, is left out; the promulgation decree (ukaz) before the title and the
    signatures after čl. 204 are left out;
  - a hyphen at a line end is taken for a word break and dropped ("osposob-" / "ljavanje"), except in the
    compounds of KEEP_HYPHEN ("materijalno-" / "tehnička", "radiološko-" / "biološko-hemijskih"), which the act also
    prints with the hyphen inside a line.
Corrections in the text the amending laws insert (in the edit list, by hand; also in meta.json notes): running
headers printed inside a paragraph ("Broj 22 – Strana 2164 SLUŽBENE NOVINE FEDERACIJE BiH Ponedjeljak, 8.5.2006.")
are left out; letter-spaced words that the text layer splits ("or gan", "pro gram", "sta tus", "pro ce dure",
"ca rine", "ra dio", "pe riod") are joined; a hyphen at a line end inside a word is dropped ("operativ -" / "nog",
"ra -" / "dio-uređaja"); "radno- pravni" is written "radno-pravni" as in the same article.

--offline uses the PDF already in the act's raw/ folder. --base-only prints the 39/03 text as JSON lines.
"""
import argparse
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles  # noqa: E402
from pdf_text import drop_running, join, page_lines  # noqa: E402
from yu_font import columns, decode, decode_counts, gaps  # noqa: E402

SLUG = "zakon-o-zastiti-i-spasavanju-ljudi-i-materijalnih-dobara-od-prirodnih-i-drugih-nesreca"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
URL = "https://fucz.gov.ba/download/36281/"
RAW = "SNFBIH-2003_39-2006_22-2010_43.pdf"
FETCHED_AT = "2026-12-14"
SPACE_GAP = 0.12

CHAPTER = re.compile(r"^[IVX]+ - [A-ZČĆŽŠĐ ,]+$")
SECTION = re.compile(r"^\d{1,2}\. [A-ZČĆŽŠĐ][^.;:]*$")
SUBTITLE = re.compile(r"^\d{1,2}\) [A-ZČĆŽŠĐ][^.;:]*$")
ITEM = re.compile(r"^(\d{1,2}\)|[a-zčćžšđ]\)|[-–]) ")
INDENT_MIN = 4.0     # points from the column edge: a paragraph or list item starts
CONTINUED_MIN = 25.0  # points from the column edge: the continuation lines of a list item
# The 39/03 masthead, drawn after the first paragraph of čl. 5: its first and last line.
MASTHEAD = ("Godina X – Broj 39", "ISSN 1512-7079")
FIRST, LAST = "I - OSNOVNE ODREDBE", "Predsjedavajući"
# Compounds printed with a hyphen at a line end that is part of the word (the act prints them so inside lines too).
KEEP_HYPHEN = ["materijalno-", "radiološko-"]
# Running headers of the amending laws' pages ("Broj 22 – Strana 2164 SLUŽBENE NOVINE FEDERACIJE BiH Ponedjeljak, …").
HEADER = re.compile(r"^(Broj \d+ [-–] Stranic?a \d+ SLUŽBENE NOVINE FEDERACIJE BiH \S+, [\d. ]+\.?"
                    r"|\S+, [\d. ]+\.? SLUŽBENE NOVINE FEDERACIJE BiH Broj \d+ [-–] Stranic?a \d+)$")

# Articles of the amending laws that do not amend the text (checked: every other article is the "by" of an edit).
NOT_APPLIED = {
    "22/06 čl. 100": "entry into force: 'Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u \"Službenim "
                     "novinama Federacije BiH\".'",
    "43/10 čl. 32": "independent provision: 'Kantoni, gradovi i općine dužni su uskladiti svoje propise sa ovim zakonom "
                    "u roku od šest mjeseci od dana njegovog stupanja na snagu.'",
    "43/10 čl. 33": "entry into force: 'Ovaj zakon stupa na snagu narednog dana od dana objavljivanja u \"Službenim "
                    "novinama Federacije BiH\".'",
}


def fetch(offline: bool) -> bytes:
    path = FOLDER / "raw" / RAW
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    if raw[:4] != b"%PDF":
        raise SystemExit(f"{URL} did not return a PDF")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def decoded_pages(raw: bytes):
    """The PDF's lines per page, YU font decoded, whitespace normalised, running headers dropped."""
    pages = page_lines(raw, space_gap=SPACE_GAP)
    for _, _, lines in pages:
        for line in lines:
            line.text = decode(re.sub(r"\s+", " ", line.text).strip())
    out = []
    for lines in drop_running(pages, ARTICLE):
        out.append([line for line in lines if line.text and not HEADER.match(line.text)])
    return out


def is_title(text: str) -> bool:
    return bool(CHAPTER.match(text) or SECTION.match(text) or SUBTITLE.match(text))


def join_base(pages) -> tuple[list[list[str]], list[str]]:
    """The 39/03 lines as units [kind, text]: "H" article heading, "T" title, "P" paragraph (list items on their
    own lines), "X" other text (centred lines: decree, signatures). Returns the units and the hyphens dropped."""
    units: list[list[str]] = []
    dropped: list[str] = []

    def add(text: str) -> None:
        last = units[-1][1]
        if any(last.endswith(" " + k) or last.endswith("\n" + k) or last == k for k in KEEP_HYPHEN):
            units[-1][1] = last + text
            return
        if re.search(r"[^\W\d_]-$", last) and text[:1].islower():
            dropped.append(last.split()[-1] + re.sub(r"\W+$", "", text.split()[0]))
        units[-1][1] = join(last, text)

    for lines in pages:
        cols = columns(lines)
        for line in lines:
            text = line.text
            left, _ = gaps(line, cols)
            last = units[-1][0] if units else None
            if ARTICLE.match(text):
                units.append(["H", text])
            elif left < INDENT_MIN:
                if last == "T" and not is_title(text):
                    add(text)
                elif is_title(text) and last in ("P", "H", "T", "X", None):
                    units.append(["T", text])
                elif last == "P":
                    add(text)
                else:
                    units.append(["X", text])
            elif left < CONTINUED_MIN:
                if ITEM.match(text) and last == "P":
                    units[-1][1] += "\n" + text
                else:
                    units.append(["P", text])
            elif last == "P":
                add(text)
            else:
                units.append(["X", text])
    return units, dropped


def base_articles(pages) -> tuple[list[dict], list[str]]:
    notes = []
    # The masthead: lines of the first page from its first to its last line, drawn inside čl. 5.
    first = pages[0]
    i = next(i for i, line in enumerate(first) if line.text == MASTHEAD[0])
    j = next(j for j in range(i, len(first)) if first[j].text == MASTHEAD[1])
    notes.append("The issue's masthead (" + " / ".join(repr(line.text) for line in first[i:j + 1]) + "), which the "
                 "PDF draws after the first paragraph of čl. 5, is left out.")
    pages = [first[:i] + first[j + 1:]] + list(pages[1:])
    # The act ends at the signatures after čl. 204 (the first line LAST); the amending laws follow.
    k = next(k for k, page in enumerate(pages) if any(line.text == LAST for line in page))
    cut = next(n for n, line in enumerate(pages[k]) if line.text == LAST)
    pages = pages[:k] + [pages[k][:cut]]
    units, dropped = join_base(pages)
    texts = [t for _, t in units]
    start = texts.index(FIRST)
    end = len(texts)
    notes.append(f"The text is read from the first chapter title {FIRST!r}; the President's promulgation decree (ukaz, "
                 f"Broj 01-543/03, 30 July 2003) and the act's title before it are left out, as are the signatures after "
                 f"čl. 204 (Predsjedavajući Doma naroda Slavko Matić, Predsjedavajući Predstavničkog doma Muhamed "
                 f"Ibrahimović).")
    units = units[start:end]
    articles: list[dict] = []
    part = section = sub = ""
    for kind, text in units:
        if kind == "T":
            if CHAPTER.match(text):
                part, section, sub = text, "", ""
            elif SECTION.match(text):
                section, sub = text, ""
            elif SUBTITLE.match(text):
                sub = text
            else:   # a chapter title wrapped onto the next line is joined above; anything else is unexpected
                raise SystemExit(f"unclassified title {text!r}")
            continue
        if kind == "H":
            m = ARTICLE.match(text)
            article = {"article": f"čl. {m.group(3)}{m.group(4)}"}
            if part:
                article["part"] = part
            if section:
                article["section"] = section + (" / " + sub if sub else "")
            article["paragraphs"] = []
            articles.append(article)
            continue
        if kind != "P" or not articles:
            raise SystemExit(f"text outside an article: {text[:60]!r}")
        articles[-1]["paragraphs"].append(text)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    notes.append("Hyphens at line ends dropped as word breaks: " + ", ".join(sorted(set(dropped))) + "; kept in the "
                 "compounds " + ", ".join(f"'{k}…'" for k in KEEP_HYPHEN) + " (printed with the hyphen inside lines "
                 "too, e.g. 'materijalno-tehničkim sredstvima').")
    return articles, notes


def amending_acts(pages) -> dict[str, list[str]]:
    """The lines of 22/06 and 43/10 (from their title 'ZAKON' to the signatures)."""
    lines = [line.text for page in pages for line in page]
    starts = [i for i, t in enumerate(lines) if t == "ZAKON"]
    if len(starts) != 3:
        raise SystemExit(f"expected three acts titled 'ZAKON', found {len(starts)}")
    decree = next(i for i in range(starts[1], starts[2]) if lines[i].startswith("Na osnovu člana IV.B.7."))
    return {"22/06": lines[starts[1]:decree], "43/10": lines[starts[2]:]}


def squeeze(text: str) -> str:
    """Text for comparing an inserted provision with its source: no whitespace, dashes, hyphens or quotation marks."""
    return re.sub(r"[\s\-–—­„“”\"']", "", text).casefold()


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text.casefold()))


def vocabulary_of(text: str) -> set[str]:
    """The words of an amending law, also each pair of neighbours joined (letter-spaced "or gan", "sta tus")."""
    tokens = re.findall(r"\w+", text.casefold())
    return set(tokens) | {a + b for a, b in zip(tokens, tokens[1:])}


# Words the edits put in a case the amending law does not print, where it says "u odgovarajućem padežu" or replaces
# a word in several sentences (22/06 čl. 74, 85, 89): 'operativnog' (centra), 'posebne' (naknade).
ADAPTED = {"operativnog", "posebne"}


def label_free(line: str) -> str:
    """A list line without its label ("3) …"): labels are renumbered by the edits themselves."""
    return squeeze(re.sub(r"^\d{1,2}\) ", "", line))


def apply_checked(articles: list[dict], edits: list[dict], acts: dict[str, list[str]]) -> list[str]:
    """Applies the edits one by one with amend.py and checks, for each, that the text it brings in comes from the
    amending law it names: every line of an inserted or replacing paragraph or article that was not in the text it
    replaces appears in that law (whitespace, dashes, hyphens and quotation marks ignored), and every word a "replace"
    adds occurs in that law (words are case-adapted in places, so only words are compared). Returns amend's log."""
    squeezed = {k: squeeze(" ".join(v)) for k, v in acts.items()}
    vocabulary = {k: vocabulary_of(" ".join(v)) | ADAPTED for k, v in acts.items()}
    log, problems = [], []
    for number, edit in enumerate(edits, 1):
        act = edit["by"].split()[0]
        old: list[str] = []
        new: list[str] = []
        if edit["op"] in ("replace_paragraph", "replace_article", "delete_paragraph"):
            a = articles[amend.find(articles, edit["article"])]
            old = [line for p in a["paragraphs"] for line in p.split("\n")]
        if edit["op"] in ("insert_paragraph", "replace_paragraph"):
            new = edit["text"].split("\n")
        elif edit["op"] == "replace_article":
            new = [line for p in edit["paragraphs"] for line in p.split("\n") if p != "(brisano)"]
        elif edit["op"] == "insert_article":
            new = [line for p in edit["article"]["paragraphs"] for line in p.split("\n")]
        elif edit["op"] == "replace":
            missing = words(edit["new"]) - words(edit["old"]) - vocabulary[act]
            if missing:
                problems.append(f"edit {number} ({edit['by']}): words not in {act}: {sorted(missing)}")
        kept = {label_free(line) for line in old}
        for line in new:
            if label_free(line) not in kept and label_free(line) not in squeezed[act]:
                problems.append(f"edit {number} ({edit['by']}): not found in {act}: {line[:70]!r}")
        try:
            log += amend.apply(articles, [edit])
        except amend.EditError as e:
            raise SystemExit(f"edit {number}: {e}")
    if problems:
        raise SystemExit("inserted text not found in the amending law:\n  " + "\n  ".join(problems))
    return log


def check_coverage(edits: list[dict], acts: dict[str, list[str]]) -> list[str]:
    """Every article of each amending law is the "by" of an edit or listed in NOT_APPLIED."""
    used = {e["by"] for e in edits}
    problems = []
    for act, lines in acts.items():
        numbers = [m.group(1) for t in lines for m in [re.match(r"^Član (\d+)\.$", t)] if m]
        if numbers != [str(n) for n in range(1, len(numbers) + 1)]:
            raise SystemExit(f"{act}: article numbers out of order: {numbers}")
        for n in numbers:
            ref = f"{act} čl. {n}"
            if (ref in used) == (ref in NOT_APPLIED):
                problems.append(f"{ref}: " + ("both applied and listed as not applied" if ref in used
                                              else "neither applied nor listed as not applied"))
    for ref in used:
        act, _, n = ref.partition(" čl. ")
        if act not in acts:
            problems.append(f"edit names an unknown act: {ref}")
    return problems


NOTES = [
    "Not an official consolidated text: none was found on an official site, so the text is the original act "
    "(Službene novine Federacije BiH 39/03) with its two amending laws applied (MH-280), as recorded edit by edit in "
    "scripts/corpus/amendments/fbih-zakon-o-zastiti-i-spasavanju-ljudi-i-materijalnih-dobara-od-prirodnih-i-drugih-"
    "nesreca.json and rebuilt by scripts/corpus/fbih_disaster.py with amend.py. Applied, in this order: the Zakon o "
    "izmjenama i dopunama 22/06 (8 May 2006; 100 articles) and the Zakon o izmjenama i dopunama 43/10 (26 July 2010; "
    "33 articles). The act lists of Službene novine FBiH 2001-2026 (gazette_toc.py, to 95/26; issues 2012/072, "
    "2018/090, 2019/059, 2019/061, 2022/004-005 unchecked) show no other act amending this law; the Government named "
    "working groups for an amending law (21/16) and a new law (59/16), and the Administration posts a draft "
    "(prednacrt) of a Zakon o sistemu zaštite i spašavanja i civilnoj zaštiti, not adopted.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-17/17 of 25. 9. 2018 (pid=562) found that čl. 192 does not breach the right of Srebrenik to local "
    "self-government, and U-9/19 of 24. 9. 2020 (pid=696) discontinued the same question for Tuzla; no provision "
    "changed.",
    "Source: the gazette pages of 39/03 (pp. 2117-2137), 22/06 (pp. 2164-2170) and 43/10 (pp. 7-11), posted together "
    "as one PDF ('SNFBIH-2003_39-2006_22-2010_43.pdf') by the Federal Civil Protection Administration (Federalna "
    "uprava civilne zaštite, fucz.gov.ba), the body that administers the law. The PDF's text layer uses an old YU font, "
    "decoded by scripts/corpus/yu_font.py ({counts}; 'q' only in the running headers' 'Ponedjeqak'; no 'w', 'W', 'Q' or "
    "'x', so the font's nj/lj/dž code points are not used: the pages print 'nj', 'lj' as two letters). Words are "
    "separated at gaps of 0.12 em or more (pdf_text.py's default 0.2 em runs words of the tightly justified columns "
    "together). Font check (MH-407, scripts/corpus/yu_fonts.py): the text of all three issues is set in 'CC-TimesRoman' (also Bold and Italic), a Latin "
    "face (i 274, l 274, f 328 per mille, the widths of Times), so the pages show Latin letters and the decoded text is in the "
    "script printed; only the running header of 22/06 is set in 'Times-C', a Cyrillic face on the same code points (i 489, "
    "l 489, f 685), and running headers are not part of the text.",
    "Paragraphs are not numbered in this act (the amending laws cite them 'stav 2.' by position): each paragraph is "
    "one entry of 'paragraphs', list items ('1)', '–') on their own lines inside it. Chapter titles ('XIV - RADNI "
    "ODNOSI') are 'part', section titles ('1. Nadležnost organa Federacije') 'section', with the sub-titles of "
    "section '3. Mjere zaštite i spašavanja' (chapter VI) after ' / ' ('3. Mjere zaštite i spašavanja / 1) "
    "Sklanjanje ljudi i materijalnih dobara'). Articles have no titles of their own.",
]


def build(offline: bool) -> int:
    raw = fetch(offline)
    pages = decoded_pages(raw)
    articles, base_notes = base_articles(pages)
    acts = amending_acts(pages)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = check_coverage(edits, acts)
    if problems:
        raise SystemExit("edit list problems:\n  " + "\n  ".join(problems))
    log = apply_checked(articles, edits, acts)
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence after the amendments:\n  " + "\n  ".join(sequence))
    text = "".join(line.text for _, _, lines in page_lines(raw, space_gap=SPACE_GAP) for line in lines)
    letters = {"~": "č", "`": "ž", "{": "š", "}": "ć", "|": "đ", "^": "Č", "@": "Ž", "[": "Š", "]": "Ć", "\\": "Đ",
               "q": "lj"}
    counts = "code points decoded: " + ", ".join(f"'{c}' {letters.get(c, c)} {n}×" for c, n in decode_counts(text).items())
    notes = [NOTES[0], NOTES[1].format(counts=counts), NOTES[2]]
    notes += ["Base text (39/03) as extracted: " + " ".join(base_notes)]
    notes += AMENDMENT_NOTES
    notes.append("Articles of the amending laws not applied (they do not amend the text): " + "; ".join(
        f"{k} ({v})" for k, v in NOT_APPLIED.items()) + ".")
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća",
        "jurisdiction": "fbih",
        "rank": "law",
        "gazette": "Službene novine Federacije BiH 39/03, 22/06, 43/10",
        "source_urls": [URL],
        "fetched_at": FETCHED_AT,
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


AMENDMENT_NOTES = [
    "How the amendments were applied. Inserted and replacing text keeps the amending law's wording (variant forms "
    "such as 'uslov', 'organizuje', 'obezbjeđuje', 'saradnja' next to the 2003 text's 'uvjet', 'organizira', "
    "'osigurava', 'suradnja'). A paragraph "
    "is taken as quoted; where the quotation ends without a full stop and the gazette prints one after the closing "
    "quotation mark ('…sa tog područja\".'), the paragraph ends with it. Inserted list items are taken as quoted, also "
    "where they lack the ';' of the other items: čl. 25 t. 2, čl. 31 t. 8, čl. 109 t. 4, čl. 184 t. 7, čl. 194 t. 8 and "
    "t. 27 (no punctuation); čl. 28 t. 8, čl. 194 t. 21, čl. 24 t. 9 (',' as printed); čl. 194 t. 22 and čl. 24 t. 10 "
    "('.'). Where an amendment deletes the full stop (or the ';' of a point) at the end of a sentence, or replaces it "
    "with a comma, and adds words, the full stop (or ';') follows the added words: 22/06 čl. 15, 23, 31, 32, 37, 50, 53, "
    "54, 56, 89, 90; 43/10 čl. 1, 2, 3, 17, 18, 19, 28. Where the quoted words end with a full stop and replace the end "
    "of a sentence (22/06 čl. 38, 47), the base text's full stop goes with the words replaced.",
    "Line references ('u šestom redu', 'u drugom redu iza riječi …') were read against the printed lines of 39/03 "
    "and the change applied to that paragraph, each edit checking how often the replaced words occur there.",
    "The amending laws quote some replaced words differently from the 39/03 text; the 39/03 words were replaced: "
    "22/06 čl. 1 'uništavanje ljudi i' (39/03: 'uništavanja ljudi i', čl. 3 t. 3, now 'masovnog stradanja ljudi i "
    "uništavanja materijalnih dobara'); čl. 4 '(u daljnjem tekstu: Vojska Federacije)' (39/03: 'u daljem'); čl. 19 "
    "'odbrane - Federalnom … (u daljnjem tekstu …) … ovog Zakona' (39/03: 'odbrane-Federalnom', 'u daljem', 'ovog "
    "zakona'); čl. 23 'Zakloni se, po pravilu pripremaju u ratnim uslovima' (39/03: 'po pravilu, pripremaju u ratnim "
    "uvjetima'); čl. 67 'Centara OiU' (39/03: 'centara OiU'); čl. 74 'Centar OiU' in čl. 163 (39/03: 'službe OiU', "
    "replaced by 'operativnog centra'); čl. 89 'službi OiU' in čl. 190 st. 2 (39/03: 'službe OiU'); čl. 93 'Centrima "
    "OiU' (39/03: 'centrima OiU'); 43/10 čl. 11 'nadziđavanje' (39/03: 'nadziđivanje', čl. 56 st. 1).",
    "Punctuation around deleted words: 22/06 čl. 3 deletes 'službi osmatranja i uzbunjivanja' from čl. 10 st. 1 with "
    "the comma before it; čl. 21 deletes the clause 'organiziranje sistema veza … uzbunjivanje' from čl. 43 with the "
    "'; ' after it (the amendment quotes 'organizovanja'); čl. 44 deletes 'veterinarske službe Vojske Federacije' from "
    "čl. 93 st. 2 with the ', ' after it; čl. 23 replaces 'Kao zaštitni objekti mogu se koristiti' in čl. 50 st. 2 by "
    "words ending with ':', which takes the place of the 39/03 colon.",
    "Words put in the case (and number) the sentence needs: 22/06 čl. 65 replaces 'centri OiU' in lines 1 and 7 of "
    "čl. 152 st. 1 'u odgovarajućem padežu': 'Operativni centri prikupljaju …, susjednim općinskim operativnim centrima, "
    "kao i operativnim centrima kantona, odnosno operativnom centru Federacije' (plural kept where 39/03 has it); čl. 67 "
    "(čl. 154 st. 2, 3, 5: 'Operativni centri', 'operativnom centru', 'operativnim centrima'; st. 4 'operativni centri "
    "mogu' begins the sentence and is capitalised); čl. 73 and 74 ('Operativni centar', 'nadležni operativni centri', "
    "'daju operativni centri', 'za potrebe operativnog centra'); čl. 85 (čl. 180: 'Posebna naknada iz stava 1.', 'Za "
    "posebnu naknadu koji obveznik nije uplatio' with the relative pronoun 'koji' kept, as the amendment does not name "
    "it; 'posebne naknade' in st. 6 and 7, the former st. 5 and 6); čl. 89 and 90 ('službi OiU' in čl. 190 st. 1 t. 7 "
    "and čl. 191 st. 1 t. 8 → 'operativnih centara', although 22/06 čl. 90 gives 'operativni centar' without 'u "
    "odgovarajućem padežu'; 'ili operativnog centra' in čl. 190 st. 2).",
    "Chapter titles: 22/06 čl. 18 replaces 'Vojske Federacije' in the title of chapter V, printed in capitals: written "
    "'V - UČEŠĆE ORUŽANIH SNAGA BiH U ZAŠTITI I SPAŠAVANJU' ('BiH' as the amendment writes it). 22/06 čl. 61 renames "
    "chapter VIII 'VIII - OPERATIVNI CENTAR CIVILNE ZAŠTITE' (it quotes the old title hyphenated, 'UZBUNJIVA- NJE') and "
    "čl. 81 chapter XI 'XI - ANGAŽOVANJE SNAGA I SREDSTAVA CIVILNE ZAŠTITE, GRAĐANA I PRAVNIH LICA NA ZAŠTITI I "
    "SPAŠAVANJU'. Deleted articles (22/06 čl. 20, 29, 63, 96, 98: čl. 38, 39, 57, 150, 198, 202) read '(brisano)'. "
    "'Član N. mijenja se i glasi' replaces all paragraphs, also where the new text has fewer (čl. 147, 177: one "
    "paragraph each).",
    "Doubtful readings, applied as written: (1) 22/06 čl. 15 inserts 'te organizira i provodi poslove zaštite od požara "
    "i vatrogastvo;' after 'spašavanja' in the second line of čl. 31 st. 2 t. 7, where 39/03 continues ', predlaže "
    "program …': the point now reads '… spašavanja te organizira i provodi poslove zaštite od požara i vatrogastvo;, "
    "predlaže program samostalnih vježbi …'. (2) 22/06 čl. 55 inserts 'uslove za organizovanje' after 'će' in čl. 133 "
    "without the comma 22/06 čl. 51 puts in čl. 126: 'utvrdit će uslove za organizovanje poslove, zadatke i način rada'. "
    "(3) 43/10 čl. 19 (čl. 134) inserts a new st. 1, changes 'stav 2.' and inserts a new st. 3 after it, then renumbers "
    "'st. 1. i 2.' to '2. i 3.' and 'stav 3.' to '4.', which leaves no number for the new st. 3. 'Stav 2.' is read as the "
    "paragraph so numbered before the insertion (activation of the staffs when danger is imminent: the added words "
    "'odnosno dok nadležni organ ne proglasi stanje …' fit only it), so the article reads: new paragraph, former st. 1, "
    "former st. 2 as amended, new paragraph ('U uslovima iz stava 2. ovog člana …', kept as published), former st. 3 "
    "(added by 22/06). The new paragraphs' references to 'stav 2.' are kept as published. (4) 22/06 čl. 7 deletes čl. 16 "
    "st. 2 and amends 'stav 3.', read as the former st. 3. (5) 22/06 čl. 79 'i za stava 5.' and čl. 95 'iz stava 2.' "
    "are read as 'iza stava'. (6) 43/10 čl. 16 inserts t. 4 in čl. 109 and adds 'Bosne i Hercegovine' in 't. 4' "
    "after 'organa': read as the former t. 4 (now t. 5; the new t. 4 has no 'organa'). (7) 43/10 čl. 26 replaces in "
    "čl. 180 st. 4 'broj 5' and 'broj 6' (the references 'tač. 2. do 5;', 'tač. 2. do 6;') and 'st.' in 'člana 184. st. "
    "2. do 7.' (inserted by 22/06 čl. 85) by 'tačke'; 39/03 writes '30 %', '50 %' with a space, kept. (8) 43/10 čl. 27 "
    "adds words after 'civilne zaštite' in čl. 182 st. 1 t. 6 and 43/10 čl. 11 after 'nadziđivanje' in čl. 56 st. 1 "
    "without a comma, as written. (9) 22/06 čl. 93 renumbers čl. 194 st. 1: new t. 21 and 22 after t. 20, former t. 21-24 "
    "become t. 23-26 and the new point added after former t. 24 becomes t. 27.",
    "Corrections in the text the amending laws insert (artefacts of the PDF's text layer): running headers printed "
    "inside paragraphs left out (22/06 čl. 19, 59, 78; 43/10 čl. 7, 25, 31); letter-spaced words joined: 'or gan' "
    "(organ), 'Or gan', 'pro gram' (program), 'Pro gram', 'sta tus' (status), 'pro ce dure' (procedure), 'ca rine' "
    "(carine), 'ra dio' (radio), 'Ra dio', 'pe riod' (period); hyphens at line ends inside a word dropped: "
    "'operativ -' / 'nog' (43/10 čl. 6, t. 14), 'ra -' / 'dio-uređaja' (22/06 čl. 70); 'radno- pravni' written "
    "'radno-pravni' as twice more in the same article (43/10 čl. 30). Kept as published (no gap in the text layer): "
    "'općiine', 'općiinski' (22/06 čl. 52, 62), 'koja pripadaju Federaciju' (22/06 čl. 86), 'Zakonom o deminiranju u "
    "Bosne i Hercegovine' (22/06 čl. 91), 'radijacijskohemijsko-biološke' (22/06 čl. 68), 'Bosanskohercegovački auto - "
    "moto klub', 'ra dio - amateri' as 'radio - amateri' and 'Javnim radio - televizijskim servisom' (22/06 čl. 70), "
    "'službenikei namještenike' and '( \"Službene novine Federacije BiH\",br.43/99,32/00 i 29/03)' (43/10 čl. 30). Slips of "
    "the 39/03 text kept as published: 'gräd' (čl. 3), 'kaznenopopravnih' (čl. 12), 'ustanovama- rukovodilac' (čl. "
    "119), 'opasnoti' (čl. 84), 'kontonalnim' (čl. 109), 'zašite' (čl. 143, 197), 'i4.' (čl. 194), "
    "'katonalne' (čl. 191).",
    "Transitional provisions now in the text: čl. 199 as replaced by 43/10 čl. 30 (it had been replaced before by 22/06 "
    "čl. 97) governs the deminers of the Federal Administration's demining programme: those with fixed-term contracts "
    "between 16.01.2008 and 31.12.2009 are taken into employment for an indefinite period with the status of civil "
    "servants and employees (st. 3), and are assigned by decision of the Federal Administration 'bez objavljivanja "
    "javnog konkursa, odnosno oglasa' (st. 5); cantonal administrations give their demining teams permanent employment "
    "on the same terms (st. 6). The 2003 provision on taking over staff of the Federal Ministry of Defence 'bez javnog "
    "oglašavanja' (čl. 203 st. 2) was replaced by 22/06 čl. 99 and is no longer in the text. Čl. 197 st. 3 (inserted "
    "by 22/06 čl. 95) obliges cantons and municipalities to adopt their regulations within 90 days of 22/06; 43/10 čl. 32 "
    "(not applied, an independent provision of the amending law) gives cantons, cities and municipalities six months "
    "from its entry into force to harmonise their regulations with 43/10.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the PDF in the act's raw/ folder")
    parser.add_argument("--base-only", action="store_true", help="print the 39/03 text as JSON lines and stop")
    args = parser.parse_args()
    if args.base_only:
        articles, _ = base_articles(decoded_pages(fetch(args.offline)))
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return 0
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
