#!/usr/bin/env python3
"""Ingests the education laws of Unsko-sanski kanton (roadmap phase 5; MH-148) from Službeni glasnik USK.

  python3 scripts/corpus/usk_education.py [--offline] [--only SLUG] [--compare]

The canton's laws on primary, secondary and higher education, each in its current version:

  * Zakon o osnovnom odgoju i obrazovanju, 19/23, with the amending laws 20/24 and 5/26 applied by amend.py
    (scripts/corpus/amendments/canton-unsko-sanski-zakon-o-osnovnom-odgoju-i-obrazovanju.json);
  * Zakon o srednjem obrazovanju, 29/25 (no amending law to 28/26);
  * Zakon o visokom obrazovanju na području Unsko-sanskog kantona, 26/24 (no amending law to 28/26).

Source: the whole issues of Službeni glasnik Unsko-sanskog kantona on www.sluzbeniglasnikusk.com, the gazette
archive kept by the Government's Ured za zajedničke poslove (vladausk.ba and skupstinausk.ba show only "Web
stranica je u izradi"). The issues are PDFs with a text layer; this recipe

  1. reads every glyph drawn in a visible colour (pdf_text.page_lines(skip_white=True): the gazette pads
     indents with full stops filled in white, ".....samouprave", "(1).Na", which are not seen on the page);
  2. joins lines into paragraphs as pdf_text.paragraphs does, with list items "aa)" … "ll)" starting lines
     like "a)", and records every hyphen it removes at a line end;
  3. cuts the act from its title to the signature ("Broj: …") and drops the issue's masthead line
     ("Godina XXVII – Broj 19") that the PDF draws inside the first page's text;
  4. rejoins lines that the layout step broke at a column or page end (a line that starts in lower case and is
     not a list item continues the line before). A hyphen at a line end is kept: the gazette does not divide
     words at line ends, so every such hyphen belongs to a compound ("Unsko-" / "sanskog", "odgojno-" /
     "obrazovnog", "IPP-" / "u"); the notes list them;
  5. splits the act with fetch_act.split_articles, applies the edit list (if any) and writes
     corpus/canton-unsko-sanski/<slug>/{meta.json,articles.jsonl}.

--offline uses the issues already in each act's raw/ folder. --compare also splits the copies of the act posted
by the cantonal Ministry of Education (Ministarstvo obrazovanja, nauke, kulture i sporta USK, monksusk.ba,
"Propisi ministarstva") and reports whether their articles are identical to the gazette's.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-unsko-sanski"
GAZETTE = "https://www.sluzbeniglasnikusk.com/"
MONKS = "https://www.monksusk.ba/preuzmi.php?putanja=propisi/"
GAZETTE_NAME = "Službeni glasnik Unsko-sanskog kantona"

# Lines never joined to their neighbours: article headings and article titles on a line of their own.
PROTECT = re.compile(ARTICLE.pattern + r"|^\([^()]*\)$")
# List items: those of pdf_text, and two- and three-letter items "aa)" … "zz)", "aaa)" … "hhh)" (higher education
# law čl. 2). The primary education law also letters items
# "q)", "w)", "x)", "y)" (čl. 117, 150, 160).
ITEM = re.compile(pdf_text.ITEM.pattern + r"|^([a-zčćđšž])\2{1,2}\)\s")
LETTERED = re.compile(r"^([a-zčćđšž]|([a-zčćđšž])\2{1,2})\)\s")
MASTHEAD = re.compile(r"^Godina [XVIL]+ – Broj \d+$")
SIGNATURE = re.compile(r"^Broj:")

ACTS = {
    "zakon-o-osnovnom-odgoju-i-obrazovanju": {
        "title": "Zakon o osnovnom odgoju i obrazovanju",
        "issue": {"number": "19/23", "date": "2023-09-18", "file": "650a05e042994_19.pdf", "id": 627,
                  "masthead": "Ponedjeljak, 18. septembra 2023."},
        "number": "935.",
        "start": "ZAKON O OSNOVNOM ODGOJU I",
        "amendments": [
            {"number": "20/24", "date": "2024-07-26", "file": "66a38fac27bc2_20.pdf", "id": 658,
             "title": "Zakon o dopuni Zakona o osnovnom odgoju i obrazovanju", "item": "886.",
             "adopted": "2. 7. 2024", "articles": "čl. 1 (čl. 138 st. 1), čl. 2 (entry into force)"},
            {"number": "5/26", "date": "2026-03-10", "file": "69affe8d9b663_05.pdf", "id": 715,
             "title": "Zakon o izmjenama Zakona o osnovnom odgoju i obrazovanju", "item": "227.",
             "adopted": "25. 2. 2026", "articles": "čl. 1-10 (čl. 45, 107, 137, 139, 141, 143, 146, 150, 160, "
                                                   "161), čl. 11 (entry into force)"},
        ],
        "monks": ["0a09c8844ba8f0936c20bd791130d6b6103.pdf"],
        "expected": 170,
    },
    "zakon-o-srednjem-obrazovanju": {
        "title": "Zakon o srednjem obrazovanju",
        "issue": {"number": "29/25", "date": "2025-12-22", "file": "694921e11ca08_29.pdf", "id": 708,
                  "masthead": "Ponedjeljak, 22. decembra 2025."},
        "number": "1699.",
        "start": "Z A K O N",
        "amendments": [],
        "monks": ["2723d092b63885e0d7c260cc007e8b9d11.pdf"],
        "expected": 198,
    },
    "zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona": {
        "title": "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
        "issue": {"number": "26/24", "date": "2024-09-18", "file": "66eaba347ada9_26.pdf", "id": 664,
                  "masthead": "Srijeda, 18. septembra 2024."},
        "number": "1242.",
        "start": "Z A K O N",
        "amendments": [],
        # The Ministry's file for this law (b3e3e393…103.pdf) is a scan without a text layer: nothing to compare.
        "monks": [],
        "expected": 145,
    },
}


def fetch(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=300) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def issue_url(issue: dict) -> str:
    return GAZETTE + "files/" + issue["file"]


def joined_lines(raw: bytes) -> tuple[list[str], list[tuple[str, str]]]:
    """Paragraph lines of a gazette PDF (pdf_text.paragraphs with white glyphs dropped and two-letter items) and
    the (before, after) fragments around every hyphen at a line end (kept, see join)."""
    pages = pdf_text.drop_footnotes(pdf_text.drop_running(pdf_text.page_lines(raw, skip_white=True), PROTECT))
    out: list[str] = []
    hyphens: list[tuple[str, str]] = []
    previous = None
    for lines in pages:
        for i, line in enumerate(lines):
            if previous is not None and pdf_text.joins(previous, line, i > 0, PROTECT, ITEM):
                out[-1] = join(out[-1], line.text, hyphens)
            else:
                out.append(line.text)
            previous = line
    return [text.replace(pdf_text.SOFT_HYPHEN, "") for text in out], hyphens


def join(a: str, b: str, hyphens: list[tuple[str, str]]) -> str:
    """pdf_text.join, but a hyphen at the end of a line stays (the gazette divides no word at a line end)."""
    if re.search(r"[^\W\d_]-$", a) and not a.endswith(pdf_text.SOFT_HYPHEN):
        hyphens.append((re.search(r"(\S*)-$", a).group(1), re.match(r"\S*", b).group(0)))
        return a + b
    return pdf_text.join(a, b)


def cut(lines: list[str], act: dict) -> list[str]:
    number = lines.index(act["number"])
    start = next(i for i in range(number, len(lines)) if lines[i] == act["start"])
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
    return lines[start:end]


def broken(a: str, b: str) -> bool:
    """Whether line b continues line a although the layout step (column or page end) left them apart."""
    if re.match(r"^\([A-Z]+\),", b):                    # "centrima za djecu s teškoćama u razvoju" / "(CRIP),"
        return True
    if PROTECT.match(a) or PROTECT.match(b) or pdf_text.is_heading(a) or pdf_text.is_heading(b) or a.startswith("POGLAVLJE"):
        return False
    if b[:1].islower():
        return not LETTERED.match(b)
    if re.search(r"(tekstu|broj):$", a):            # "(u daljnjem tekstu:" / "Skupština)", "broj:" / "6/92)."
        return True
    if re.match(r"^\(\d+\)(,|\s+ovog\b)", b):           # "vrlo dobar" / "(4), dobar (3)", "stavom" / "(6) ovog člana"
        return True
    if a.endswith(",") and re.match(r"^\d+\.\s+i\s+\d+\.", b):   # "(član 65.," / "70. i 73. ovog propisa),"
        return True
    return not ITEM.match(b) and not re.search(r"[.:;!?]$", a)   # "na račun Budžeta" / "Unsko-sanskog kantona, …"


def rejoin(lines: list[str], hyphens: list[tuple[str, str]]) -> tuple[list[str], list[str], list[str]]:
    """Drops the masthead, rejoins lines broken at column and page ends; returns (lines, dropped, joined)."""
    dropped = [line for line in lines if MASTHEAD.match(line)]
    merged: list[str] = []
    joined: list[str] = []
    for line in lines:
        if MASTHEAD.match(line):
            continue
        if merged and broken(merged[-1], line):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = join(merged[-1], line, hyphens)
        else:
            merged.append(line)
    return merged, dropped, joined


def move_titles(articles: list[dict]) -> list[str]:
    """A chapter title the splitter left at the end of an article's last paragraph (it does not read 'UČENIKA l
    RODITELJA', with a lower-case 'l' for 'I', as a title) becomes the "part" of the articles after it, up to the
    next chapter. Returns the titles moved, with the article they followed."""
    moved = []
    for k, a in enumerate(articles):
        last = a["paragraphs"][-1].split("\n")
        at = next((i for i, line in enumerate(last) if line.startswith("POGLAVLJE ")), None)
        if at is None:
            continue
        title = " ".join(last[at:])
        a["paragraphs"][-1] = "\n".join(last[:at])
        old = a.get("part")
        for b in articles[k + 1:]:
            if b.get("part") != old:
                break
            b["part"] = title
        moved.append(f"{title!r} (printed after {a['article']})")
    return moved


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = joined_lines(raw)
    lines = cut(lines, act)
    lines, dropped, joined = rejoin(lines, hyphens)
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    articles = split_articles(lines)
    moved = move_titles(articles)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "kept": kept, "moved": moved}


def amending_act_text(raw: bytes, amendment: dict) -> str:
    """The amending act's text in its issue, from its item number to its signature, whitespace collapsed."""
    lines, _ = joined_lines(raw)
    start = lines.index(amendment["item"])
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
    return " ".join(" ".join(lines[start:end]).split())


def inserted(edit: dict) -> list[str]:
    """The words an edit writes into the act that were not there: for a replace, what differs from old."""
    if edit["op"] == "replace":
        old, new = edit["old"].split(), edit["new"].split()
        runs = difflib.SequenceMatcher(a=old, b=new, autojunk=False).get_opcodes()
        return [" ".join(new[j1:j2]).strip(",.") for tag, _, _, j1, j2 in runs if tag in ("replace", "insert")]
    if edit["op"] in ("replace_paragraph", "insert_paragraph"):
        return [re.sub(r"^\(\d+\)\s*", "", edit["text"])]
    return []


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is found word for word in the amending act it names ("by": "5/26 čl. 6")."""
    for edit in edits:
        act = edit["by"].split()[0]
        for words in inserted(edit):
            if " ".join(words.split()) not in texts[act]:
                raise SystemExit(f"edit {edit['by']} {edit['article']}: {words!r} not in the text of {act}")


def compare(slug: str, act: dict, articles: list[dict], offline: bool) -> bool:
    same = True
    for name in act["monks"]:
        raw = fetch(MONKS + urllib.parse.quote(name), ROOT / "corpus" / JURISDICTION / slug / "raw" / f"monks_{name}",
                    offline)
        other, _ = act_articles(raw, act)
        diffs = [a["article"] for a, b in zip(articles, other) if a != b] + (["count"] if len(other) != len(articles) else [])
        print(f"{slug}: Ministry copy {name}: {'identical' if not diffs else 'DIFFERS in ' + ', '.join(diffs[:20])}")
        same = same and not diffs
    return same


def build(slug: str, offline: bool, compare_copies: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = act["issue"]
    raw = fetch(issue_url(issue), folder / "raw" / issue["file"], offline)
    articles, report = act_articles(raw, act)
    if compare_copies and not compare(slug, act, articles, offline):
        return 1
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    log = []
    amending_text = {}
    for amendment in act["amendments"]:
        raw_amendment = fetch(issue_url(amendment), folder / "raw" / amendment["file"], offline)
        amending_text[amendment["number"]] = amending_act_text(raw_amendment, amendment)
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if act["amendments"]:
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, amending_text)
        log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join([issue["number"]] + [a["number"] for a in act["amendments"]]),
        "source_urls": [issue_url(issue)] + [issue_url(a) for a in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": issue["number"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "notes": NOTES[slug] + [
            "Text as extracted (scripts/corpus/usk_education.py): the issue's text layer, glyphs filled in white "
            "left out (the gazette pads indents with white full stops: '.....samouprave', '(1).Na', 'c).paralelna'; "
            "they are not seen on the page). The masthead line the PDF draws inside the first page's text was "
            f"dropped ({'; '.join(repr(d) for d in report['dropped'])}), as were the running headers and page "
            "numbers. The enacting clause above the title and the signature below the last article are left out.",
            *([f"Chapter titles moved from the end of the article before them to the articles they head: "
               + "; ".join(report["moved"]) + "; the gazette prints 'l' (a lower-case L) for the conjunction 'I' in "
               "the title, kept as printed."] if report["moved"] else []),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends were kept: the gazette divides no word at a line end (in the issues 19/23, 26/24 "
            "and 29/25 every line that ends in a hyphen ends in the first part of a compound), so the hyphen is "
            f"the compound's. Compounds so joined ({len(report['kept'])}): " + ", ".join(report["kept"]) + ".",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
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
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


SOURCE_NOTE = (
    "Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com ('Službeni glasnici <year>.', download links 'do.php?form=download&id=N' "
    "redirecting to the files below), kept by the Government's Ured za zajedničke poslove (the site's footer); the "
    "Government's and Assembly's own sites (vladausk.ba, skupstinausk.ba) show only 'Web stranica je u izradi' "
    "(checked 2026-12-16). The cantonal Ministry of Education (Ministarstvo obrazovanja, nauke, kulture i sporta "
    "USK, monksusk.ba, 'Propisi ministarstva', updated 2026) lists the law with the gazette numbers used here.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-16): the text of every issue of Službeni glasnik USK from 1/23 to 28/26 (29. 11. 2026, "
    "the last in the archive; 126 issues) was searched for amending laws ('U Zakonu o …', 'Zakon o izmjenama / "
    "dopuni … Zakona o …'), corrections (ispravka) and Constitutional Court decisions naming the act: {found}. The "
    "Ministry's register lists {ministry}. Decisions of the Constitutional Court of the Federation published only "
    "in Službene novine FBiH were not searched.")

NOTES: dict[str, list[str]] = {
    "zakon-o-osnovnom-odgoju-i-obrazovanju": [
        "Not an official consolidated text: none was found, so the text is the original act (Službeni glasnik USK "
        "19/23, 18 September 2023, item 935; adopted by the Assembly at its 7th regular session on 29. 8. 2023; in "
        "force on the eighth day after publication, čl. 170) with two amending laws applied by hand (MH-148), as "
        "recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-zakon-o-osnovnom-odgoju-i-obrazovanju"
        ".json and rebuilt by scripts/corpus/usk_education.py: the Zakon o dopuni Zakona o osnovnom odgoju i "
        "obrazovanju (20/24, 26 July 2024, item 886; adopted 2. 7. 2024) and the Zakon o izmjenama Zakona o osnovnom "
        "odgoju i obrazovanju (5/26, 10 March 2026, item 227; adopted 25. 2. 2026 by the shortened procedure). Both "
        "enter into force on the eighth day after publication. Every text an edit inserts was checked to appear word "
        "for word in the amending act's gazette text. čl. 169 repealed the Zakon o osnovnom i općem srednjem odgoju i "
        "obrazovanju (5/04, 7/10, 11/15, 12/19, 15/20).",
        SOURCE_NOTE + " Files: 19/23 650a05e042994_19.pdf, 20/24 66a38fac27bc2_20.pdf, 5/26 69affe8d9b663_05.pdf. The "
        "Ministry's file for 19/23 (preuzmi.php?putanja=propisi/0a09c8844ba8f0936c20bd791130d6b6103.pdf, the issue's "
        "pages) gives articles identical to the archive's issue ('usk_education.py --compare'); its files for 20/24 "
        "and 5/26 were not needed (its 5/26 file is a scan without a text layer). The Pedagoški zavod USK (pzusk.ba, "
        "'Zakoni i pravilnici') posts the same 19/23 pages and both amending laws.",
        "Applying 20/24: its čl. 1 adds, in čl. 138 st. (1), 'VI ili' after the word 'ima' and 'viša školska sprema' "
        "with a comma after the words 'spreme' and the comma. 'ima' first follows 'u pogledu stručne spreme' (the "
        "qualification required), so the insertion was made there ('ima VI ili VII stepen'); the only 'spreme' followed "
        "by a comma is 'VII stepen stručne spreme,', so the second insertion reads '… stručne spreme, viša školska "
        "sprema, odnosno I, II ili III ciklus …'.",
        "Applying 5/26: čl. 1 (čl. 45 st. 7: 40 → 42), čl. 3 (čl. 137 st. 4 c) 136 → 135, d) 137 → 136; st. (6) "
        "deleted and the former st. (7), whose number was written anew, becomes st. (6)), čl. 4 (čl. 139 st. 2: 137 → "
        "138), čl. 5 (čl. 141 st. 2: 139 → 138), čl. 6 (čl. 143 st. (5) replaced, st. (6) to (8) deleted; the new st. (5) "
        "ends without a full stop, as printed), čl. 7 (čl. 146: 139 → 138), čl. 8 (čl. 150 st. 1 f): 90 → 89), čl. 9 (čl. "
        "160 st. 1 u), cc) to hh)), čl. 10 (čl. 161 st. 1 a), h), i)). Two places quote the base text differently from "
        "19/23, and the change was made where the quoted words are meant: čl. 2 replaces 'od jednog kilometra' by 'od tri "
        "kilometra', but čl. 107 st. (1) reads 'više od 1 kilometra' (now 'više od tri kilometra'); čl. 9 replaces in čl. 160 "
        "st. 1 tačka gg) the numbers '151., 152., 153.' by '150., 151., 152', where 19/23 prints 'članom 151,152,153.' (now "
        "'članom 150., 151., 152.', the full stop of 19/23 kept). The amending law's čl. 11 is its entry into force.",
        AMENDMENT_CHECK.format(found="only 20/24 and 5/26 amend the act; acts in 19/25, 4/26 "
                               "and 11/26 only cite it", ministry="19/23, 20/24 and 5/26"),
        "Kept as published: list items lettered 'q)', 'w)', 'x)', 'y)' among 'a)' … 'z)' (čl. 1, 125, 126, 134, 142, 150, "
        "160), two-letter items 'aa)' … 'hh)' (čl. 160), and cross-references that 5/26 did not correct (the linter's "
        "entries in findings/lint.json).",
    ],
    "zakon-o-srednjem-obrazovanju": [
        "Original text, the current version: Službeni glasnik USK 29/25 (22 December 2025, item 1699; adopted by the "
        "Assembly at its 32nd session on 28. 11. 2025); in force on 1. 1. 2026 (čl. 198). No amending law (see the "
        "amendment check). čl. 197 repealed the Zakon o srednjem obrazovanju (17/2012, 12/2019 and 15/2020).",
        SOURCE_NOTE + " File: 29/25 694921e11ca08_29.pdf. The Ministry's file "
        "(preuzmi.php?putanja=propisi/2723d092b63885e0d7c260cc007e8b9d11.pdf, the issue's pages) gives articles "
        "identical to the archive's issue ('usk_education.py --compare'); the Pedagoški zavod USK posts the same pages "
        "('Zakon o srednjem obrazovanju 29_25').",
        AMENDMENT_CHECK.format(found="none amends it", ministry="29/25 alone"),
        "Kept as published: čl. 164 numbers its paragraphs (1) to (4) and then (1) to (3) again (no heading 'Član' "
        "between them in the gazette); čl. 189 st. 1 letters its items o) and then r) (no p)); two-letter items 'aa)' … "
        "'ss)' (čl. 189, 194); the act calls itself 'ovaj propis' as often as 'ovaj Zakon'.",
    ],
    "zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona": [
        "Original text, the current version: Službeni glasnik USK 26/24 (18 September 2024, item 1242; adopted by the "
        "Assembly at its 21st regular session on 9. 9. 2024); in force on the eighth day after publication (čl. 145). No "
        "amending law (see the amendment check). čl. 144 ended the Zakon o visokom obrazovanju (24/17 – prečišćeni "
        "tekst, 15/20 and 24/21).",
        SOURCE_NOTE + " File: 26/24 66eaba347ada9_26.pdf. The Ministry's file for this law "
        "(preuzmi.php?putanja=propisi/b3e3e393c77e35a4a3f3cbd1e429b5dc103.pdf) is a 27-page scan without a text layer "
        "(the register links the same file for two other acts), so no second copy was compared.",
        AMENDMENT_CHECK.format(found="none amends it", ministry="26/24 alone"),
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    parser.add_argument("--compare", action="store_true", help="also compare the Ministry's copies")
    args = parser.parse_args()
    status = 0
    for slug in [args.only] if args.only else ACTS:
        status = build(slug, args.offline, args.compare) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
