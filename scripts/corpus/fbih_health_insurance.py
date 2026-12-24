#!/usr/bin/env python3
"""Builds the FBiH Zakon o zdravstvenom osiguranju (MH-340): the 1997 gazette text with its five amending acts applied.

  python3 scripts/corpus/fbih_health_insurance.py [--offline] [--base-only]

Sources:
  - the law, Službene novine Federacije BiH 30/97: the gazette pages posted by the Federal Ministry of Health
    (fmoh.gov.ba, /zakoni/4/zakon-o-zdravstvenom-osiguranju, 'Zakon_o_zdravstvenom_osiguranju-30_97_1.pdf'). The
    issue prints the law in Bosnian (pp. 653-667) and then in Croatian (from 'Članak 1.'); only the Bosnian text is
    read. The text layer uses an old YU font for some letters, decoded by yu_font.decode ('~' č, '{' š, '}' ć,
    '|' đ, '^' Č, '@' Ž, '[' Š; no 'w', 'q', 'x', 'W', 'Q' occur) and here '‘' for ž, which yu_font does not map;
  - the amending acts 7/02, 70/08, 48/11 and 36/18: the Bosnian texts in the Government of FBiH's old register of
    laws (fbih_register.py), and 61/22: the Bosnian text in its new register (/bs/34-zakon-o-izmjeni-i-dopunama-
    zakona-o-zdravstvenom-osiguranju). The Ministry also posts PDFs of the amending acts, but 7/02 and 70/08 are
    retyped (70/08 in its Croatian version), 48/11 and 61/22 whole gazette pages with other acts, and the text layer
    of 36/18 is broken, so the register's Bosnian texts are used.

No official consolidated text exists, so this recipe:
  1. lays out the 30/97 pages with pdf_text.page_lines (word gaps of 0.12 em, as fbih_disaster.py) and decodes them;
  2. joins the lines of the Bosnian text into titles, article headings and paragraphs by their distance from the
     column's left edge (join_base): about 14 pt starts a paragraph (or a lettered sub-title such as 'a)
     Osiguranici'), about 16 pt a numbered list item ('1. …'), a line starting '- ' further in a dashed item; other
     lines further in continue the item above them, and lines at the edge continue the paragraph, or are a chapter
     ('II - OBAVEZNO …') or section title ('1. Osigurana lica') when a heading follows them; list items stay in their
     paragraph, one per line (corpus/README.md);
  3. builds the articles (paragraphs are not numbered in this act; chapter titles are "part", section titles
     "section" with the lettered sub-title after " / ");
  4. applies scripts/corpus/amendments/fbih-zakon-o-zdravstvenom-osiguranju.json with amend.py (7/02, 70/08, 48/11,
     36/18, 61/22), checking first that every line an edit brings in appears in the amending act's register text
     (whitespace, dashes and quotation marks ignored) and that every article of the amending acts is the "by" of an
     edit or listed in NOT_APPLIED;
  5. writes corpus/fbih/zakon-o-zdravstvenom-osiguranju/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the files already in the act's raw/ folder. --base-only prints the 30/97 text as JSON lines.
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
import fbih_register  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles  # noqa: E402
from pdf_text import join, page_lines  # noqa: E402
from yu_font import columns, decode, decode_counts, gaps  # noqa: E402

SLUG = "zakon-o-zdravstvenom-osiguranju"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
BASE_URL = "https://fmoh.gov.ba/uploads/files/Zakon_o_zdravstvenom_osiguranju-30_97_1.pdf"
BASE_RAW = "Zakon_o_zdravstvenom_osiguranju-30_97_1.pdf"
OLD = "https://fbihvlada.gov.ba/bosanski/zakoni/"
# The amending acts: gazette number -> (register page, file in raw/, date of the issue).
AMENDING = {
    "7/02": (OLD + "2002/zakoni/zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20zdravstvenom%20osiguranju_bos.htm",
             "register-7-02.htm"),
    "70/08": (OLD + "2008/zakoni/27bos.htm", "register-70-08.htm"),
    "48/11": (OLD + "2011/zakoni/15bos.html", "register-48-11.htm"),
    "36/18": (OLD + "2018/zakoni/10.htm", "register-36-18.htm"),
    "61/22": ("https://fbihvlada.gov.ba/bs/34-zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenom-osiguranju",
              "register-61-22.html"),
}
FETCHED_AT = "2026-12-16"
SPACE_GAP = 0.12

CHAPTER = re.compile(r"^[IVX]+ - [A-ZČĆŽŠĐ ,]+$")
SECTION = re.compile(r"^\d{1,2}\. [A-ZČĆŽŠĐ][^.;:]*$")
LETTERED = re.compile(r"^[a-z]\) [A-ZČĆŽŠĐ][^.;:]*$")
EDGE_MAX = 4.0             # points from the column edge: a line continues (or is an edge title)
PARAGRAPH = (12.0, 15.0)   # a paragraph start or a lettered sub-title
NUMBERED = (15.0, 16.5)    # a numbered list item "1. …"
# Running headers ("Broj 30 - Strana 654 SLUŽBENE NOVINE FEDERACIJE BiH Četvrtak, 25. decembra/prosinca 1997.").
HEADER = re.compile(r"^(Broj 30 - Strana \d+ SLUŽBENE NOVINE FEDERACIJE BiH .*|.*SLUŽBENE NOVINE FEDERACIJE BiH "
                    r"Broj 30 - Strana \d+)$")
# The issue's masthead on the first page (drawn after the columns).
MASTHEAD = {"Godina IV - Broj 30", "Četvrtak, 25. decembra/prosinca 1997.", "S A R A J E V O", "bosanski jezik",
            "hrvatski jezik"}
FIRST, LAST = "I - OSNOVNE ODREDBE", "Predsjedavajući"
# Compounds whose hyphen at a line end belongs to the word.
KEEP_HYPHEN: list[str] = []


def download(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        return response.read()


def fetch(offline: bool) -> tuple[bytes, dict[str, bytes]]:
    raw_dir = FOLDER / "raw"
    if not offline:
        raw_dir.mkdir(parents=True, exist_ok=True)
        pdf = download(BASE_URL)
        if pdf[:4] != b"%PDF":
            raise SystemExit(f"{BASE_URL} did not return a PDF")
        (raw_dir / BASE_RAW).write_bytes(pdf)
        for url, name in AMENDING.values():
            (raw_dir / name).write_bytes(download(url))
    return (raw_dir / BASE_RAW).read_bytes(), {k: (raw_dir / name).read_bytes() for k, (_, name) in AMENDING.items()}


def decode_text(text: str) -> str:
    return decode(re.sub(r"\s+", " ", text).strip()).replace("‘", "ž")


def decoded_pages(raw: bytes):
    """The lines of the Bosnian text's pages as (offset from the column edge, text), headers and masthead dropped."""
    out = []
    for _, _, lines in page_lines(raw, space_gap=SPACE_GAP):
        cols = columns(lines)
        page = []
        for line in lines:
            text = decode_text(line.text)
            if not text or HEADER.match(text) or text in MASTHEAD:
                continue
            page.append((gaps(line, cols)[0], text))
        out.append(page)
    return out


def classify(lines: list[tuple[float, str]]) -> list[str]:
    """A kind per line: "H" heading, "T" title, "t" title continued, "P" paragraph start, "I" list item, "C" continues
    the paragraph or item before it, "X" other (centred lines: decree, signatures)."""
    kinds = []
    for offset, text in lines:
        if ARTICLE.match(text):
            kinds.append("H")
        elif offset < EDGE_MAX:
            kinds.append("C")
        elif PARAGRAPH[0] <= offset < PARAGRAPH[1]:
            kinds.append("P")
        elif NUMBERED[0] <= offset < NUMBERED[1]:
            if not re.match(r"^(\d{1,2}\.|[a-z]\)) ", text):
                raise SystemExit(f"a line at the list item indent that is no item: {text!r}")
            kinds.append("I")
        elif text.startswith("- ") and offset < 30:
            kinds.append("I")
        elif offset < 30:
            kinds.append("C")
        else:
            kinds.append("X")
    # Titles: an edge line that reads as a chapter or section title, or a lettered sub-title at the paragraph indent,
    # followed (after edge lines that continue it, and other titles) by an article heading.
    for i in range(len(lines) - 1, -1, -1):
        offset, text = lines[i]
        candidate = ((kinds[i] == "C" and (CHAPTER.match(text) or SECTION.match(text)))
                     or (kinds[i] == "P" and LETTERED.match(text)))
        if not candidate:
            continue
        j = i + 1
        while j < len(kinds) and kinds[j] == "C" and not re.search(r"[.;:,]$", lines[j][1]) \
                and not CHAPTER.match(lines[j][1]) and not SECTION.match(lines[j][1]):
            j += 1
        if j < len(kinds) and kinds[j] in ("H", "T"):
            kinds[i] = "T"
            for k in range(i + 1, j):
                kinds[k] = "t"
    return kinds


def join_base(lines: list[tuple[float, str]]) -> tuple[list[list[str]], list[str]]:
    """Units [kind, text]: "H" heading, "T" title, "P" paragraph (list items on their own lines), "X" other."""
    kinds = classify(lines)
    units: list[list[str]] = []
    dropped: list[str] = []
    items_at_indent: list[str] = []

    def add(text: str) -> None:
        last = units[-1][1]
        if any(last.endswith(" " + k) or last.endswith("\n" + k) for k in KEEP_HYPHEN):
            units[-1][1] = last + text
            return
        if re.search(r"[^\W\d_]-$", last) and text[:1].islower():
            dropped.append(re.split(r"[\s\n]", last)[-1] + re.sub(r"\W+$", "", text.split()[0]))
        units[-1][1] = join(last, text)

    for (offset, text), kind in zip(lines, kinds):
        last = units[-1][0] if units else None
        if kind == "H":
            units.append(["H", text])
        elif kind == "T":
            units.append(["T", text])
        elif kind == "t":
            units[-1][1] += " " + text
        elif kind == "P" and last == "P" and (m := re.match(r"^(\d{1,2})\. ", text)) and re.search(
                rf"(^|\n){int(m.group(1)) - 1}\. ", units[-1][1]):
            # The next numbered item printed at the paragraph indent (čl. 31: "2. Članovima porodice osiguranika:").
            items_at_indent.append(text)
            units[-1][1] += "\n" + text
        elif kind == "P":
            units.append(["P", text])
        elif kind == "I":
            if last != "P":
                raise SystemExit(f"a list item outside a paragraph: {text!r}")
            units[-1][1] += "\n" + text
        elif kind == "C" and last == "P":
            add(text)
        else:
            units.append(["X", text])
    return units, dropped, items_at_indent


def base_articles(pages) -> tuple[list[dict], list[str]]:
    lines = [line for page in pages for line in page]
    texts = [t for _, t in lines]
    start = texts.index(FIRST)
    end = texts.index(LAST, start)
    if "Članak 1." not in texts[end:]:
        raise SystemExit("the Croatian text should follow the signatures")
    units, dropped, items_at_indent = join_base(lines[start:end])
    articles: list[dict] = []
    part = section = sub = ""
    for kind, text in units:
        if kind == "T":
            if CHAPTER.match(text):
                part, section, sub = text, "", ""
            elif SECTION.match(text):
                section, sub = text, ""
            elif LETTERED.match(text):
                sub = text
            else:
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
    notes = [f"The text is read from the first chapter title {FIRST!r} to the signatures after čl. 129; the "
             "President's promulgation decree (ukaz, Broj 01-972/97, 21 November 1997) and the act's title before it, "
             "the issue's masthead, the running headers and the Croatian text that follows the signatures are left "
             "out.",
             "List items printed at the paragraph indent, read as the next item of the list above them: "
             + ", ".join(repr(t) for t in items_at_indent) + ".",
             "Hyphens at line ends dropped as word breaks: " + ", ".join(sorted(set(dropped))) + "."]
    return articles, notes


def amending_texts(registers: dict[str, bytes]) -> dict[str, list[str]]:
    """Each amending act's lines in the register, from 'Član 1.' to the signatures."""
    out = {}
    for act, raw in registers.items():
        lines = fbih_register.text_lines(raw)
        start = lines.index("Član 1.")
        end = next(i for i in range(start, len(lines)) if lines[i].casefold() in ("predsjedavajući", "predsjedavajuća"))
        out[act] = lines[start:end]
    return out


# Articles of the amending acts that do not amend the text (checked: every other article is the "by" of an edit).
NOT_APPLIED = {
    "7/02 čl. 20": "transitional: within 30 days the Government adopts the decisions 'iz člana 7. stav 3. i člana 11. st. 3 "
                   "i 7. ovog zakona' and appoints the management board, director and deputy director of the Federal "
                   "Institute; the cantonal governments, the Government and the federal minister adopt the rulebooks; "
                   "the institutes harmonise their statutes within 60 days",
    "7/02 čl. 21": "transitional: 'Svi dosadašnji kantonalni i međukantonalni zavodi zdravstvenog osiguranja dužni su "
                   "izvršiti svoju preregistraciju u skladu sa ovim zakonom.'",
    "7/02 čl. 22": "transitional: the provisions on collecting and using the federal solidarity fund apply within 30 days "
                   "of the Government's decisions under its čl. 20 st. 1",
    "7/02 čl. 23": "transitional: the provisions on establishing the federal solidarity fund apply once the health "
                   "insurance institutes of all cantons are organised and working",
    "7/02 čl. 24": "entry into force: 'narednog dana od dana objavljivanja'",
    "70/08 čl. 4": "transitional: cantonal administrations, institutes and governments harmonise their acts within 90 days",
    "70/08 čl. 5": "entry into force: 'narednog dana od dana objavljivanja …, a primjenjuje se od 01.01.2009. godine'",
    "48/11 čl. 4": "entry into force: 'narednog dana od dana objavljivanja'",
    "36/18 čl. 2": "entry into force: 'osmoga dana od dana objave'",
    "61/22 čl. 4": "entry into force: 'osmog dana od dana objave …, a primjenjivat će se u skladu sa propisima o budžetima u "
                   "Federaciji i propisima o izvršavanju budžeta Federacije'",
}


LABEL = re.compile(r"^(\d{1,2}[a-z]?\.|[a-z]\)|-) ")


def squeeze(text: str) -> str:
    """Text for comparing an inserted provision with its source: no whitespace, dashes, hyphens or quotation marks."""
    return re.sub(r"[\s\-–—­„“”\"']", "", text).casefold()


def vocabulary_of(text: str) -> set[str]:
    return set(re.findall(r"\w+", text.casefold()))


def apply_checked(articles: list[dict], edits: list[dict], acts: dict[str, list[str]]) -> list[str]:
    """Applies the edits one by one with amend.py and checks, for each, that the text it brings in comes from the
    amending act it names: every new line of an inserted or replacing paragraph or article, and every point or indent
    that a "replace" adds to a list, appears in that act (whitespace, dashes and quotation marks ignored); every word a
    "replace" adds inside an existing line occurs in it. Returns amend's log."""
    squeezed = {k: squeeze(" ".join(v)) for k, v in acts.items()}
    vocabulary = {k: vocabulary_of(" ".join(v)) for k, v in acts.items()}
    log, problems = [], []
    for number, edit in enumerate(edits, 1):
        act = edit["by"].split()[0]
        new: list[str] = []
        if edit["op"] in ("insert_paragraph", "replace_paragraph"):
            new = edit["text"].split("\n")
        elif edit["op"] == "replace_article":
            new = [line for p in edit["paragraphs"] for line in p.split("\n")]
        elif edit["op"] == "insert_article":
            new = [line for p in edit["article"]["paragraphs"] for line in p.split("\n")]
        elif edit["op"] == "replace":
            old_lines = edit["old"].split("\n")
            added = [line for line in edit["new"].split("\n") if line not in old_lines]
            # A new point or indent is looked up whole; words changed inside an existing line one by one.
            labels = {m.group(1) for line in old_lines for m in [LABEL.match(line)] if m}
            inside = []
            for line in added:
                m = LABEL.match(line)
                if squeeze(line) in squeezed[act]:
                    continue
                if m and m.group(1) not in labels and squeeze(edit["old"]) not in squeeze(line):
                    new.append(line)
                else:
                    inside.append(line)
            missing = vocabulary_of(" ".join(inside)) - vocabulary_of(edit["old"]) - vocabulary[act]
            if missing:
                problems.append(f"edit {number} ({edit['by']}): words not in {act}: {sorted(missing)}")
        for line in new:
            if squeeze(line) not in squeezed[act]:
                problems.append(f"edit {number} ({edit['by']}): not found in {act}: {line[:70]!r}")
        try:
            log += amend.apply(articles, [edit])
        except amend.EditError as e:
            raise SystemExit(f"edit {number}: {e}")
    if problems:
        raise SystemExit("inserted text not found in the amending act:\n  " + "\n  ".join(problems))
    return log


def check_coverage(edits: list[dict], acts: dict[str, list[str]]) -> list[str]:
    """Every article of each amending act is the "by" of an edit or listed in NOT_APPLIED."""
    used = {e["by"] for e in edits}
    problems = []
    for act, lines in acts.items():
        numbers = [m.group(1) for t in lines for m in [re.match(r"^Član (\d+)\.?$", t)] if m]
        if numbers != [str(n) for n in range(1, len(numbers) + 1)]:
            raise SystemExit(f"{act}: article numbers out of order: {numbers}")
        for n in numbers:
            ref = f"{act} čl. {n}"
            if (ref in used) == (ref in NOT_APPLIED):
                problems.append(f"{ref}: " + ("both applied and listed as not applied" if ref in used
                                              else "neither applied nor listed as not applied"))
    for ref in used | set(NOT_APPLIED):
        if ref.split()[0] not in acts:
            problems.append(f"unknown act: {ref}")
    return problems


def build(raw: bytes, registers: dict[str, bytes]) -> int:
    articles, base_notes = base_articles(decoded_pages(raw))
    acts = amending_texts(registers)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = check_coverage(edits, acts)
    if problems:
        raise SystemExit("edit list problems:\n  " + "\n  ".join(problems))
    log = apply_checked(articles, edits, acts)
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence after the amendments:\n  " + "\n  ".join(sequence))
    text = "".join(line.text for _, _, lines in page_lines(raw, space_gap=SPACE_GAP)[:15] for line in lines)
    letters = {"~": "č", "{": "š", "}": "ć", "|": "đ", "^": "Č", "@": "Ž", "[": "Š", "]": "Ć", "\\": "Đ"}
    counts = ", ".join(f"'{c}' {letters.get(c, c)} {n}×" for c, n in decode_counts(text).items())
    counts += f", '‘' ž {text.count('‘')}×"
    notes = [NOTES[0], NOTES[1].format(counts=counts), NOTES[2]]
    notes.append("Base text (30/97) as extracted: " + " ".join(base_notes))
    notes += AMENDMENT_NOTES
    notes.append("Articles of the amending acts not applied (they do not amend the text): " + "; ".join(
        f"{k} ({v})" for k, v in NOT_APPLIED.items()) + ".")
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Zakon o zdravstvenom osiguranju",
        "jurisdiction": "fbih",
        "rank": "law",
        "gazette": "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
        "published": {"issue": "30/97", "date": "1997-12-25",
                      "source": "masthead of the issue's first page: 'Godina IV - Broj 30', 'Četvrtak, 25. "
                                "decembra/prosinca 1997.'"},
        "source_urls": [BASE_URL] + [url for url, _ in AMENDING.values()],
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


NOTES = [
    "Not an official consolidated text: none was found on an official site, so the text is the original act "
    "(Službene novine Federacije BiH 30/97) with its five amending acts applied (MH-340), as recorded edit by "
    "edit in scripts/corpus/amendments/fbih-zakon-o-zdravstvenom-osiguranju.json and rebuilt by "
    "scripts/corpus/fbih_health_insurance.py with amend.py. Applied, in this order: the Zakon o izmjenama i "
    "dopunama 7/02 (20 February 2002; 24 articles), the Zakon o izmjenama i dopunama 70/08 (5 November 2008; 5 "
    "articles), the Zakon o izmjenama i dopunama 48/11 (1 August 2011; 4 articles), the Zakon o izmjeni 36/18 (11 "
    "May 2018; 2 articles) and the Zakon o izmjeni i dopunama 61/22 (3 August 2022; 4 articles). The act lists of "
    "Službene novine FBiH 1997-2026 (gazette_toc.py --match 'ZDRAVSTVENOM OSIGURANJU' --match 'ZDRAVSTVENOG "
    "OSIGURANJA', read 2026-12-16, 97 issues of 2026; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004-005 "
    "unchecked) show no other act amending this law and no correction naming it (they print the Constitutional "
    "Court's judgments without the law's name); the Ministry's page lists the same five amending acts.",
    "Constitutional Court of FBiH (MH-1152, read 2026-12-24): U-13/11 of 14 October 2014 (100/14 of 10 December "
    "2014; the judgment itself was not found, it is known from the Government's bill for 36/18) found čl. 87 st. "
    "5 (st. 3 after 48/11) not in conformity with the Constitution; 36/18 čl. 1 deleted it, so nothing is left to "
    "remove. U-61/17 of 15 October 2019 (the Court's page in the Internet Archive's copy, pid=652) found čl. 19 "
    "tač. 12 and 13a in conformity. No provision changed.",
    "Sources: the gazette pages of 30/97 (pp. 653-667, Bosnian text; the Croatian text follows from p. 667) posted by "
    "the Federal Ministry of Health (fmoh.gov.ba, /zakoni/4/zakon-o-zdravstvenom-osiguranju); the Bosnian texts of the "
    "amending acts in the Government of FBiH's registers of laws (old register: 7/02, 70/08, 48/11, 36/18; new "
    "register: 61/22), which the act cites in each amending act's opening clause. The Ministry also posts the amending "
    "acts (7/02 retyped, in Bosnian, agreeing with the register on the clauses compared: čl. 11 'Stavovi 4., 5., 6., 7. "
    "i 8.', čl. 15, čl. 18 'alineje 5. do 11.'; 70/08 retyped in Croatian; 48/11 and 61/22 gazette pages with other "
    "acts; 36/18 with a broken text layer). The text layer of 30/97 draws some letters with an old YU font, decoded by "
    "scripts/corpus/yu_font.py, and ž as '‘', mapped here (code points decoded on the Bosnian pages: {counts}; no 'w', "
    "'q', 'x', 'W' or 'Q', so the font's nj/lj/dž code points are not used). Words are separated at gaps of 0.12 em. "
    "Font check (MH-407, scripts/corpus/yu_fonts.py): the YU font of the 30/97 pages is 'CC-TimesRoman' (also Bold and Italic), a Latin face (i 273, l 273, "
    "f 328 per mille, the widths of Times; the Cyrillic YU faces have about 490-540 for i and l and 640-685 for f), so the "
    "pages show Latin letters and the decoded text is in the script printed.",
    "Paragraphs are not numbered in this act (the amending acts cite them 'stav 2.' by position): each paragraph is one "
    "entry of 'paragraphs', list items ('1.', 'a)', '-') on their own lines inside it (the dashed sub-items of čl. 19 "
    "t. 12 and čl. 86 t. 7a after their point). Chapter titles ('II - OBAVEZNO ZDRAVSTVENO OSIGURANJE') are 'part', "
    "section titles ('1. Osigurana lica') 'section', with the lettered sub-titles after ' / ' ('1. Osigurana lica / a) "
    "Osiguranici'). Articles have no titles of their own.",
]
AMENDMENT_NOTES = [
    "How the amendments were applied. Inserted and replacing text keeps the amending act's wording (variant forms such "
    "as 'korištenje', 'sprovođenje', 'u daljnjem tekstu' next to the 1997 text's 'korišćenje', 'provođenje', 'u daljem "
    "tekstu'). A paragraph is taken as quoted; where the quotation ends before the full stop ('… pod uvjetima utvrđenim "
    "ovim zakonom\".', 7/02 čl. 1, 3, 7, 8), the paragraph ends with it. New list items are taken as quoted: the "
    "nine alineje 7/02 čl. 15 puts before the first alineja of čl. 100 st. 1 end with ';', the last with no punctuation, "
    "and the former alineje keep their ','; the eleven alineje 7/02 čl. 18 puts after alineja 4 of čl. 104 st. 1 end with "
    "';', the fifth with ':' and the last with '.', as printed; čl. 19 t. 21 and čl. 86 t. 12 keep their full stop before "
    "the points 61/22 čl. 1 and 3 add after them. The register prints the quotation mark of a quoted indent after its "
    "dash ('- \"prati politiku …'): not kept. Whitespace normalised: '13a . djeca', '7a . organ' (70/08) written '13a. "
    "djeca', '7a. organ'.",
    "Where the words to amend are quoted or placed differently from the 1997 text: 7/02 čl. 4 deletes from čl. 16 the "
    "words 'u daljem tekstu: Federalni zavod osiguranja i reosiguranja' 'i zagrada' (the definition moves to čl. 13 "
    "st. 2, inserted by 7/02 čl. 3): the bracketed words and the space before them are deleted. 7/02 čl. 9 adds to čl. 38 "
    "st. 1, after 'kantonalni zavod osiguranja', the words 'odnosno Federalni zavod osiguranja i reosiguranja u "
    "slučajevima iz člana 8. ovog zakona.': the full stop the quotation ends with is left out, as the sentence goes on "
    "('… plaća za pružanje ugovornih usluga'). 7/02 čl. 9 adds ', troškova' after 'način kontrole vrste, obima i "
    "kvaliteta izvršenih usluga' in čl. 38 st. 3, where 30/97 reads 'način kontrole, vrste, obima i kvaliteta izvršenih "
    "zdravstvenih usluga i drugo': the words follow 'izvršenih zdravstvenih usluga'. 7/02 čl. 19 adds 'i zamjenika "
    "direktora' after 'direktora' in the former čl. 105 st. 3, which begins 'Direktora'. 70/08 čl. 1 adds 'starija od 18 "
    "godina' after 'lica' in čl. 19 t. 14: after its first word ('14. lica starija od 18 godina koja su …').",
    "Doubtful readings, applied as written: (1) 7/02 čl. 11 replaces 'Stavovi 4., 5., 6., 7. i 8' of čl. 82 with five "
    "paragraphs, but 30/97 prints čl. 82 with seven paragraphs (the Ministry's copy of 7/02 also names st. 8): the "
    "former st. 4-7 are replaced by the five new paragraphs, now st. 4-8. (2) 7/02 čl. 18 announces 'nove alineje 5. do "
    "11.' (seven) and 'Dosadašnje alineje 5. do 10. postaju alineje 12. do 17.', but quotes eleven alineje (so does the "
    "Ministry's copy): all eleven are inserted after alineja 4, and the former alineje 5-10 are now 16-21. (3) Provisions "
    "an amending act inserts cite that act's own articles as 'ovog zakona', kept as published: čl. 37 st. 2 ('člana 7. "
    "stav 2. alineja 1. i 2.': the two alineje 7/02 čl. 7 puts in čl. 35 st. 2), čl. 38 st. 1 and 2, čl. 100 st. 1 and "
    "čl. 104 st. 1 ('člana 8. ovog zakona': 7/02 čl. 8, now čl. 37 st. 2), čl. 104 st. 1 ('člana 15. stav 1. alineje 6, "
    "7. i 8.': the alineje 7/02 čl. 15 puts in čl. 100 st. 1, now its alineje 6-8). (4) 36/18 čl. 1 deletes 'stav 3.' of "
    "čl. 87. After 48/11 (st. 1 replaced, st. 2 and 3 deleted, 'Dosadašnji st. od 4. do 10. postaju st. od 2. do 8.') "
    "st. 3 is the former st. 5, 'Pravo korišćenja zdravstvene zaštite u cijelosti uspostavlja se danom podmirenja svih "
    "dospjelih, a neuplaćenih sredstava …', which is deleted; st. 2, the suspension of health care for a contributor who "
    "has not paid ('obustavlja se dalje korišćenje zdravstvene zaštite po ovom zakonu, izuzev hitne medicinske pomoći'), "
    "stays. (5) Čl. 87 st. 6 (inserted by 7/02 čl. 12) refers to 'kontrole iz stava 8. ovog člana', the then st. 8 (the "
    "Federal Institute's monitoring of payments into the federal solidarity fund, now st. 5); after 48/11 and 36/18 the "
    "article has seven paragraphs. Kept as published (findings/lint.json). (6) 70/08 čl. 2 does not close the quotation "
    "of the new čl. 86 t. 7a; the point ends with its second indent ('… tačka 13b. Zakona.'). 70/08 cites 'člana 19. "
    "tačka 13a. Zakona' (its own abbreviation, 'u daljnjem tekstu: Zakon'), kept.",
    "Slips of the 30/97 text layer kept as published: 'prenostiti' (čl. 7), 'kantanalni' (čl. 18), 'sanmkcija', "
    "'spacijalizirane', 'porodočne' (čl. 19), 'izdražvanje' (čl. 20), 'stakao', 'prodružava' (čl. 21), 'posodavca' "
    "(čl. 23), 'inzulo ovisnog', 'provi dječijih' (čl. 32), 'u skladu a utvrđenom medicinskom indukcijom' (čl. 33), "
    "'uzluga' (čl. 38), 'ličenog' (čl. 80), 'dorpinosa', 'osovu', 'F MUP-a' (čl. 86), 'kantonanog' (čl. 96), "
    "'istaživanja' (čl. 100), 'djelatosti', 'izvješaj', 'međunaronih ugoovra' (čl. 104), 'ivisini' (čl. 125). Word gaps "
    "were compared at 0.12 and 0.2 em: the same words either way.",
    "Provisions now in the text that the amending acts made: the federal solidarity fund (čl. 13 st. 2 and 3, čl. 82 "
    "st. 4-8, čl. 87 st. 5-7, čl. 100 st. 1, čl. 104 st. 1; 7/02, whose čl. 22 and 23, not applied, delay the fund's "
    "provisions until the Government's decisions and the cantonal institutes are working); the basic package of health "
    "rights set by the Parliament (čl. 35 st. 2, čl. 90 st. 1; 7/02); compulsory insurance of children up to 18 and of "
    "persons over 65 with no other insurance (čl. 19 t. 13, 13a, 13b, čl. 86 t. 7a and 8, čl. 90 st. 2 and 3; 70/08, "
    "applied from 01.01.2009 under its čl. 5); registration and control of contributions through the Tax Administration "
    "under the Zakon o jedinstvenom sistemu registracije, kontrole i naplate doprinosa (čl. 18 st. 3, čl. 54, čl. 87 "
    "st. 1; 48/11); carer parents (čl. 19 t. 22, čl. 80 t. 12, čl. 86 t. 13; 61/22, applied under the budget rules, its "
    "čl. 4).",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--base-only", action="store_true", help="print the 30/97 text as JSON lines and stop")
    args = parser.parse_args()
    raw, registers = fetch(args.offline)
    if args.base_only:
        articles, notes = base_articles(decoded_pages(raw))
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        print("\n".join(notes), file=sys.stderr)
        return 0
    return build(raw, registers)


if __name__ == "__main__":
    sys.exit(main())
