#!/usr/bin/env python3
"""Ingests the education laws of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (roadmap phase 5; MH-211).

  python3 scripts/corpus/zzh_education.py [--offline] [--only SLUG] [--dump SLUG]

The canton's laws on primary, secondary and higher education, each in its current version
(corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: education laws (MH-211)"):

  * Zakon o odgoju i obrazovanju u osnovnoj školi, Narodne novine Županije Zapadnohercegovačke 20/17 (item 459), with
    the Zakon o izmjenama i dopunama 11/24 (item 367) and the Zakon o dopuni 17/24 (item 526; MH-3499) applied by amend.py;
  * Zakon o odgoju i obrazovanju u srednjoj školi, 20/17 (item 460), with the Zakon o izmjenama i dopunama 11/24
    (item 368) applied by amend.py as the Ispravka 13/24 (item 457; MH-3499) corrects it: the text of its čl. 15 is a new
    čl. 88a, and čl. 88 stands;
  * Zakon o visokom obrazovanju, 10/09 (item 309), no amending act found.

Source: the canton's Ministry of Education, Science, Culture and Sport (mozkszzh.gov.ba) posts each law as the gazette
pages of its issue. The base laws are 'Microsoft: Print To PDF' copies of scanned pages traced to filled paths, with
no text layer and no font; they are read glyph by glyph by zzh_reader.py with the shapes labelled once in
scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json. The amending laws of 11/24 are gazette pages with a
text layer (pdf_text.py); 13/24 and 17/24 are whole issues from the Assembly's archive, entered as a guest
(zzh_pay_base.archive), with a text layer (zzh_gazette.py). The recipe

  1. reads the base law's pages into logical lines (zzh_reader.logical_lines) and joins the printed lines of each.
     A hyphen at a line end is kept where the act prints the same compound with its hyphen inside a line, dropped
     where it prints the joined word inside a line, and otherwise decided by the act's lists "compounds" and
     "divided" (read on the page); a hyphen left undecided stops the run;
  2. applies the fixes listed for the act (FIXES: the reader's word spaces where the page shows otherwise, each read
     on the page), cuts the act from its title to the signature and splits it with fetch_act.split_articles;
  3. applies the edit list scripts/corpus/amendments/canton-zapadnohercegovacki-<slug>.json, checking that every text
     an edit inserts is in the amending act it names (whitespace aside), and writes
     corpus/canton-zapadnohercegovacki/<slug>/{meta.json,articles.jsonl}.

--offline uses the files already in each act's raw/ folder; --dump prints an act's logical lines before the split.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zzh_gazette  # noqa: E402
import zzh_pay_base  # noqa: E402
import zzh_reader  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
MINISTRY = "https://mozkszzh.gov.ba"
TABLE = HERE / "outline_glyphs" / "zzh-narodne-novine-education.json"

# Each file read (2026-12-20): its URL on the Ministry's site (WordPress media library) and the SHA-256 of the copy.
FILES = {
    "nn-zzh-20-2017-osnovna-skola.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2023/11/Zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf",
        "sha256": "6bcad0f5635de5224f09ff214e86e60f3ac444fb367b754e806be0289ac4d1fe"},
    "nn-zzh-20-2017-srednja-skola.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2023/11/Zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli.pdf",
        "sha256": "8d95f82736e3095b4301defcbb0c2090507854f657ce7da9489f97cdffd1b434"},
    "nn-zzh-10-2009-visoko-obrazovanje.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2023/11/Zakon-o-visokom-obrazovanju.pdf",
        "sha256": "2ebea7daf55e62c30fb20abe28e51dbe6d2bde95c5f4c0a31d1057e7bddb2640"},
    "nn-zzh-11-2024-osnovna-skola.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2024/08/"
                          "Zakon-o-izmjenama-i-dopunama-Zakona-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf",
        "sha256": "80cc9e40cd59ac9b4715db3786a7fd22bb512982f654eb05291743e29fd1d32c"},
    "nn-zzh-11-2024-srednja-skola.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2024/08/"
                          "Zakon-o-izmjenama-i-dopunama-Zakona-o-odgoju-i-obrazovanju-u-srednjoj-skoli.pdf",
        "sha256": "869c59ee6a3a8f807f3a971923694c2c427c279bb0a6b54bd1e8afc343f9d350"},
    # whole issues from the Assembly's archive (2027-01-02, MH-3499): `archive` is (year, number)
    "zzh-2024-13.pdf": {
        "url": zzh_pay_base.ARCHIVE, "archive": ("2024", "13"),
        "sha256": "c687dfe5f9f3922077310927371bd3ae9f282809acd8579e5a91e4e2cc98539e"},
    "zzh-2024-17.pdf": {
        "url": zzh_pay_base.ARCHIVE, "archive": ("2024", "17"),
        "sha256": "f52c68017894482d692191342f755834ed7e02db2ab624565b80b3d3bf8b78c3"},
}

ACTS = {
    "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli": {
        "title": "Zakon o odgoju i obrazovanju u osnovnoj školi",
        "file": "nn-zzh-20-2017-osnovna-skola.pdf",
        "issue": "20/17", "item": "459", "pages": "726–746",
        "date": "2017-11-16", "masthead": "STRANICA 726 - BROJ 20 … ČETVRTAK 16. STUDENOG 2017.",
        "title_lines": ("ZAKON", "O ODGOJU I OBRAZOVANJU", "U OSNOVNOJ ŠKOLI"),
        "amendments": [{"issue": "11/24", "item": "367", "file": "nn-zzh-11-2024-osnovna-skola.pdf",
                        "title": "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O ODGOJU I OBRAZOVANJU U OSNOVNOJ ŠKOLI",
                        "signature": "Broj: 01-02-1-XV-679/24"},
                       {"issue": "17/24", "item": "526", "file": "zzh-2024-17.pdf", "pages": (16,),
                        "kind": "the Zakon o dopuni",
                        "title": "ZAKON O DOPUNI ZAKONA O ODGOJU I OBRAZOVANJU U OSNOVNOJ ŠKOLI",
                        "signature": "Broj: 01-02-1-XVI-995/24"}],
        "compounds": [], "divided": [],
    },
    "zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli": {
        "title": "Zakon o odgoju i obrazovanju u srednjoj školi",
        "file": "nn-zzh-20-2017-srednja-skola.pdf",
        "issue": "20/17", "item": "460", "pages": "746–768",
        "date": "2017-11-16", "masthead": "STRANICA 746 - BROJ 20 … ČETVRTAK 16. STUDENOG 2017.",
        "title_lines": ("ZAKON", "O ODGOJU I OBRAZOVANJU", "U SREDNJOJ ŠKOLI"),
        "amendments": [{"issue": "11/24", "item": "368", "file": "nn-zzh-11-2024-srednja-skola.pdf",
                        "title": "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O ODGOJU I OBRAZOVANJU U SREDNJOJ ŠKOLI",
                        "signature": "Broj: 01-02-1-XV-680/24"},
                       # no edit of its own: it says how čl. 15 of 11/24 reads, and the edit list applies čl. 15 so
                       {"issue": "13/24", "item": "457", "file": "zzh-2024-13.pdf", "pages": (32,),
                        "kind": "the Ispravka", "correction": True,
                        "title": "ISPRAVKU ZAKONA O IZMJENAMA I DOPUNAMA ZAKONA O ODGOJU I OBRAZOVANJU U SREDNJOJ ŠKOLI",
                        "signature": "Broj: 01-02-5-840/24",
                        "words": ["u članku 15. umjesto riječi: „Članak 88. mijenja se i glasi: „Članak 88.“",
                                  "trebaju stajati riječi: „Iza članka 88. dodaje se novi članak 88a. koji glasi: "
                                  "„Članak 88a.“"]}],
        "compounds": ["pedagoško-psihološko"], "divided": [],
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "file": "nn-zzh-10-2009-visoko-obrazovanje.pdf",
        "issue": "10/09", "item": "309", "pages": "906–931",
        "date": "2009-07-06", "masthead": "STRANICA 906 - BROJ 10 … PONEDJELJAK, 6. SRPNJA 2009.",
        "title_lines": ("ZAKON", "O VISOKOM OBRAZOVANJU"),
        "amendments": [],
        "compounds": ["samo-vrednovanja", "znanstveno-istraživačkog", "znanstveno-nastavna", "ekspertno-konzultantsku",
                      "znanstveno-nastavnog"], "divided": [],
    },
}

# Word spaces the reader gets wrong and misprinted article headings, each read on the page (zzh_reader measures gaps;
# a capital's box can stand apart from the next capital inside a word): (old, new, count).
FIXES = {
    "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli": [
        ("Članka 68.", "Članak 68.", 1),   # the page misprints the heading 'Članka 68.' (page 736)
    ],
    "zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli": [],
    "zakon-o-visokom-obrazovanju": [
        ("(ISBN i IS SN)", "(ISBN i ISSN)", 1),
        ("(2 )Studijski", "(2) Studijski", 1),   # whitespace only: the page prints '(2 )Studijski' (čl. 136)
    ],
}


def fetch(name: str, folder: Path, offline: bool) -> bytes:
    path = folder / name
    if not offline or not path.exists():
        if "archive" in FILES[name]:
            data = zzh_pay_base.archive(*FILES[name]["archive"])
        else:
            req = urllib.request.Request(FILES[name]["url"], headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(req, timeout=120) as r:
                data = r.read()
        folder.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if FILES[name]["sha256"] and digest != FILES[name]["sha256"]:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {FILES[name]['sha256']}: the Ministry's file changed")
    return data


def act_lines(raw: bytes, act: dict) -> list[str]:
    """The act's logical lines from its title to the signature, printed lines still joined by '\\n'."""
    table = zzh_reader.load(TABLE, raw)
    lines = zzh_reader.logical_lines(zzh_reader.printed_lines(raw, table))
    title = "\n".join(act["title_lines"])
    starts = [i for i, ln in enumerate(lines) if ln == title]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: title found {len(starts)} times")
    body = lines[starts[0] + 1:]
    for i, ln in enumerate(body):   # the signature block can continue the last paragraph's logical line
        cut = re.search(r"\n(Bosna i Hercegovina|Broj:)", ln)
        if cut:
            body = body[:i] + [ln[:cut.start()], ln[cut.start() + 1:]]
            break
    end = next((i for i, ln in enumerate(body) if ln.startswith(("Bosna i Hercegovina", "Broj:"))), None)
    if end is None:
        raise SystemExit(f"{act['title']}: no signature found")
    body = body[:end]
    bad = [ln for ln in body if zzh_reader.UNKNOWN in ln]
    if bad:
        raise SystemExit(f"{act['title']}: unlabelled glyphs in {bad[:3]}")
    return body


WORD = r"[^\W\d_]+"


def join(lines: list[str], act: dict, inline: str) -> tuple[list[str], dict]:
    """Joins the printed lines of each logical line, resolving each hyphen at a line end (module docstring, step 1).
    `inline` is the text of the three acts with line breaks kept as '\\n', where a word counts only inside a line."""
    decided: dict[str, list[str]] = {"kept": [], "dropped": []}
    undecided = []
    out = []
    for ln in lines:
        parts = ln.split("\n")
        text = parts[0]
        for nxt in parts[1:]:
            m = re.search(rf"({WORD})-$", text)
            if m:
                tail = re.match(WORD, nxt)
                if not tail:
                    raise SystemExit(f"{act['title']}: a line-end hyphen before {nxt[:20]!r}")
                head, rest = m.group(1), tail.group(0)
                compound, word = f"{head}-{rest}", head + rest
                # the same compound in another case form counts: the stem of the word after the hyphen
                stem = rest[:max(3, len(rest) - 3)]
                has_compound = re.search(rf"(?<!\w){re.escape(head)}-{re.escape(stem)}", inline, re.I)
                has_word = re.search(rf"(?<!\w){re.escape(head + stem)}", inline, re.I)
                if compound in act["compounds"] or (has_compound and not has_word and word not in act["divided"]):
                    decided["kept"].append(compound)
                    text = text + nxt
                elif word in act["divided"] or (has_word and not has_compound):
                    decided["dropped"].append(word)
                    text = text[:-1] + nxt
                else:
                    undecided.append(f"{compound} / {word}")
                    text = text + nxt
            else:
                text = text + " " + nxt
        out.append(text)
    if undecided:
        raise SystemExit(f"{act['title']}: line-end hyphens to read on the page: {undecided}")
    return out, decided


def fixed(lines: list[str], fixes: list[tuple[str, str, int]]) -> list[str]:
    text = "\n".join(lines)
    for old, new, count in fixes:
        if text.count(old) != count:
            raise SystemExit(f"fix {old!r}: found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    return text.split("\n")


def amending_text(raw: bytes, amendment: dict) -> str:
    """The amending act in its issue, from its title to its signature, as one string."""
    if "pages" in amendment:   # a whole issue from the archive
        lines = [row.text for row in zzh_gazette.rows(raw) if row.page in amendment["pages"]]
    else:
        lines = pdf_text.paragraphs(pdf_text.drop_running(pdf_text.page_lines(raw)))
    text = "\n".join(lines)
    title = re.sub(r"\s+", " ", text)
    start = title.find(amendment["title"])
    if start < 0:
        raise SystemExit(f"{amendment['issue']}: title {amendment['title']!r} not found")
    end = title.find(amendment["signature"], start)
    if end < 0:
        raise SystemExit(f"{amendment['issue']}: signature not found")
    found = title[start:end]
    for words in amendment.get("words", ()):
        if bare(words) not in bare(found):
            raise SystemExit(f"{amendment['issue']}: not on the page: {words!r}")
    return found


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


QUOTES = re.compile(r"[„“”\"˝’‘']|,,")


def bare(text: str) -> str:
    """Text with quotation marks and all whitespace removed (the text layer of 11/24 drops some word spaces)."""
    return re.sub(r"\s+", "", QUOTES.sub("", text))


def added(old: str, new: str) -> str:
    """What a replace adds: `new` without the words it shares with `old` at its start and end."""
    a, b = old.split(" "), new.split(" ")
    i = 0
    while i < min(len(a), len(b)) and a[i] == b[i]:
        i += 1
    j = 0
    while j < min(len(a), len(b)) - i and a[-1 - j] == b[-1 - j]:
        j += 1
    return " ".join(b[i:len(b) - j])


def check_inserted(edits: list[dict], texts: dict) -> None:
    """Every text an edit inserts is in the amending act it names (its issue: the 'by' before ' čl.'). An edit marked
    'unquoted' writes what the amending act states without quoting it (a case form, a paragraph number); its text
    after a leading '(N) ' must still be quoted unless it is a replace of a few words."""
    for e in edits:
        issue = e["by"].split(" čl.")[0]
        source = bare(texts[issue])
        pieces = [added(e["old"], e["new"]) if e["op"] == "replace" else None, e.get("text")] \
            + list(e.get("paragraphs", []))
        if e["op"] == "insert_article":
            pieces += e["article"].get("paragraphs", []) + [e["article"].get("heading")]
        for piece in pieces:
            if not piece or (e.get("unquoted") and e["op"] == "replace"):
                continue
            for chunk in piece.split("\n"):
                if e.get("unquoted"):
                    chunk = re.sub(r"^\(\d+\)\s*", "", chunk)
                if bare(chunk) and bare(chunk) not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in {issue}: {chunk[:80]!r}")


def build(slug: str, offline: bool, dump: bool = False) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug / "raw"
    raws = {name: fetch(name, folder, offline) for name in [act["file"]] + [a["file"] for a in act["amendments"]]}
    lines = list(act_lines_cached(slug))
    inline = "\n".join("\n".join(act_lines_cached(s)) for s in ACTS)
    lines, hyphens = join(lines, act, inline)
    lines = fixed(lines, FIXES[slug])
    if dump:
        print("\n".join(lines))
        print(f"\nhyphens kept: {hyphens['kept']}\nhyphens dropped: {hyphens['dropped']}", file=sys.stderr)
        return 0
    articles = usk.unmask(split_articles(usk.mask(lines)))
    check_sequence(articles)
    return write(slug, act, articles, raws, hyphens, offline)


_CACHE: dict = {}


def act_lines_cached(slug: str) -> list[str]:
    if slug not in _CACHE:
        act = ACTS[slug]
        folder = ROOT / "corpus" / JURISDICTION / slug / "raw"
        _CACHE[slug] = act_lines(fetch(act["file"], folder, True), act)
    return _CACHE[slug]


SOURCE_NOTE = (
    "Source: the gazette pages of the act's issue as the Ministry of Education, Science, Culture and Sport of Županija "
    "Zapadnohercegovačka (Ministarstvo obrazovanja, znanosti, kulture i športa) posts them in its WordPress media "
    "library (mozkszzh.gov.ba, /wp-content/uploads/…; listed by /wp-json/wp/v2/media?search=zakon). The gazette's own "
    "archive (skupstina-zzh.ba, NarodneNovineApp) is open to guests for issues older than 365 days. The base law's file is a 'Microsoft: Print "
    "To PDF' copy of the scanned pages traced to filled paths, with no text layer and no font: read glyph by glyph "
    "(scripts/corpus/zzh_reader.py) with each shape labelled once from drawings of it "
    "(scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json, tied to the files' SHA-256). Every word of "
    "the reading not in the corpus's vocabulary, and every pair of words the corpus joins (or word it splits), was "
    "checked on renderings of the page; the reader's fixes are listed in the recipe (FIXES).")

NOTES = {
    "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli": [
        "Printed as published: the heading of čl. 68 is misprinted 'Članka 68.' (read as čl. 68); čl. 77 st. (4) prints "
        "its last item 'e) e) s osobom iz stavka (5) ovog članka.'; čl. 42 st. (2), čl. 76 st. (2) and čl. 91 st. (1) "
        "(its last item, d) end without a full stop; čl. 75 st. (5) prints 'pedagoškopsihološko-didaktičko-metodičko'.",
        "11/24 čl. 1 replaces 'nastavni plan i program' by 'nastavni plan i kurikul' and 'Pedagoški standardi i "
        "normativi' by 'Županijskim pedagoški standardom osnovnoškolskog sustava odgoja i obrazovanja' throughout the "
        "text 'u odgovarajućim padežima': each case form is an edit of its own (the instrumental as the amending act "
        "prints it, 'Županijskim pedagoški standardom', the other cases inflected: 'Županijski pedagoški standard …'; "
        "where the law prints 'županijskim pedagoškim standardima i normativima', čl. 8, the adjective is read as part of "
        "the old term). The replacements are applied to the text of 20/17 only, not to the text 11/24 itself inserts "
        "(its new čl. 23 st. (2) keeps 'nastavnih planova i programa', the Framework Law's term). 11/24 čl. 12 st. 5 "
        "adds 'novi stavci (9), (10), (11)' after the former st. (7), which becomes st. (8), and quotes them as '(8)', "
        "'(9)', '(10)': numbered (9) to (11) here. 11/24 čl. 20 to 24 are its own transitional and final provisions "
        "(not applied to the text).",
        "17/24 of 31. 7. 2024 (MH-3499; in force on the eighth day after publication, 8. 8. 2024) adds 'koje donosi "
        "ministar.' after 'kurikula' in čl. 23 st. (1); its quoted full stop is the one that already ends the sentence. "
        "From 5. 6. to 7. 8. 2024 the paragraph, as 11/24 wrote it, named no body.",
    ],
    "zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli": [
        "Printed as published: čl. 4 prints its item 'd) d) djelatnosti odgoja i obrazovanja u srednjoj školi …'; čl. 90 "
        "numbers its paragraphs (1), (2), (2); čl. 51 numbered its paragraphs (1), (2), (3), (2), (3) until 11/24 čl. 9 "
        "renumbered them (1) to (5). The line-end hyphen in čl. 84 'pedagoško-' / 'psihološko-didaktičko-metodičko' is "
        "kept: both laws print 'pedagoško-psihološko-…' inside a line several times, the primary school law once "
        "'pedagoškopsihološko-…' (čl. 75), and the issue divides no other word at a line end.",
        "11/24 čl. 1 replaces 'nastavni plan i program' by 'nastavni plan i kurikul' and 'Pedagoški standardi i "
        "normativi' by 'Županijskim pedagoški standardom srednjoškolskog sustava odgoja i obrazovanja' throughout the "
        "text 'u odgovarajućim padežima': each case form is an edit of its own (the instrumental as the amending act "
        "prints it, the other cases inflected: 'Županijski pedagoški standard …'). The replacements are applied to the "
        "text of 20/17 only, not to the text 11/24 itself inserts (its new čl. 31 st. (2) keeps 'nastavnih planova i "
        "programa', the Framework Law's term). 11/24 čl. 14 st. 2 quotes the new čl. 86 st. (4) tač. d) as '(d) na "
        "temelju …' and cites 'člankom 16.' (written 'd)', the citation as printed). 11/24 čl. 22 to 26 are its own "
        "transitional and final provisions (not applied to the text).",
        "11/24 čl. 15 is applied as the Assembly's secretary corrected it in 13/24 of 25. 6. 2024 (MH-3499). 11/24 "
        "printed 'Članak 88. mijenja se i glasi: „Članak 88.“'; the correction, made after comparison with the original "
        "text and the amendment, reads 'Iza članka 88. dodaje se novi članak 88a. koji glasi: „Članak 88a.“'. So čl. 88 of "
        "20/17 (moving to another school) stands and the new text (moving between posts in one school) is čl. 88a. Until "
        "MH-3499 this corpus had the new text under čl. 88. Čl. 88 st. (1) prints 'potrebna isti smjer'. Later acts that "
        "cite this law with 17/24 mean 13/24: 17/24 amends the primary school law only.",
    ],
    "zakon-o-visokom-obrazovanju": [
        "Printed as published: čl. 61 numbers its paragraphs (1), (3), (4), (5), (6); čl. 113 (1) to (6), (8), (9); čl. "
        "122 '1)' and (2); čl. 124 (1), (2), (1), (2); čl. 142 (1), (2), (2), (3); čl. 80 lists items d) to f) only; čl. "
        "131 prints two lists, a) to f) and a) to k), in one paragraph; čl. 46, 151 to 153, 163 and 164 have no "
        "heading; čl. 136 prints '(2 )Studijski' (whitespace normalised to '(2) Studijski'). The final article cites "
        "the repealed law with mixed quotation marks ('«Narodne novine Županije Zapadnohercegovačke br: 6/04)').",
        "Amendment check: the Ministry posts the law alone (with no amending act, 2026-12-20), the laws of 2023–2025 "
        "it posts beside it name no amendment of it, and a web search (2026-12-20) found none; the gazette's lists of "
        "acts could not be read (the gazette's archive needs a login). Taken as unamended; not verified against the "
        "gazette's registers.",
    ],
}


def write(slug: str, act: dict, articles: list[dict], raws: dict, hyphens: dict, offline: bool) -> int:
    texts = {a["issue"]: amending_text(raws[a["file"]], a) for a in act["amendments"]}
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if act["amendments"]:
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    elif edits_path.exists():
        raise SystemExit(f"{slug}: an edit list for an act with no amending act")
    check_sequence(articles)
    folder = ROOT / "corpus" / JURISDICTION / slug
    numbers = [act["issue"]] + [a["issue"] + (" (ispravka)" if a.get("correction") else "") for a in act["amendments"]]
    kept, dropped = sorted(set(hyphens["kept"])), sorted(set(hyphens["dropped"]))
    sources = [FILES[act["file"]]["url"]] + [FILES[a["file"]]["url"] for a in act["amendments"]]
    applied = "; ".join(f"{a.get('kind', 'the Zakon o izmjenama i dopunama')} {a['issue']} (item {a['item']}, {a['signature']})"
                        for a in act["amendments"]) + (" was" if len(act["amendments"]) == 1 else " were")
    print(f"{slug}: {count_articles(articles)} articles; {len(log)} edits")
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE} " + ", ".join(numbers),
        "source_urls": sources,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            (f"No consolidated text: the base is the law as the Assembly of Županija Zapadnohercegovačka adopted it and "
             f"published it in {act['issue']} (pages {act['pages']}, item {act['item']}; masthead '{act['masthead']}'); "
             + applied + f" applied by scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, "
             "each inserted text checked against the amending act's text layer (quotation marks and whitespace aside; "
             "edits marked 'unquoted' write a case form or a paragraph number the amending act states but does not "
             "quote)."
             if act["amendments"] else
             f"The law as the Assembly of Županija Zapadnohercegovačka adopted it and published it in {act['issue']} "
             f"(pages {act['pages']}, item {act['item']}; masthead '{act['masthead']}'); no amending act found "
             "(amendment check below)."),
            SOURCE_NOTE,
        ] + NOTES[slug] + [
            "Text as read (scripts/corpus/zzh_education.py): the running header dropped; the enacting clause above the "
            "title and the signature after the last article left out; printed lines joined into paragraphs and list "
            "items.",
            f"Hyphens at line ends: kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept)
            + (f"; dropped as a word division ({len(dropped)}): " + ", ".join(dropped) if dropped else "")
            + ". A hyphen is kept where the acts print the compound with its hyphen inside a line, dropped where they "
            "print the joined word inside a line; the others are listed in the recipe (the issues divide no other "
            "word at a line end).",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the masthead of the issue's pages ('{act['masthead']}')"},
    }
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


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", choices=sorted(ACTS) + ["all"])
    args = parser.parse_args()
    if args.dump:
        for slug in ACTS:
            if args.dump in ("all", slug):
                print(f"===== {slug}")
                build(slug, args.offline, dump=True)
        return 0
    for slug in ACTS:
        if not args.only or args.only == slug:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
