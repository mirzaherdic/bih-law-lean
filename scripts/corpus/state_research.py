#!/usr/bin/env python3
"""Ingests the state framework law on scientific research (Službeni glasnik BiH 43/09; MH-730).

  python3 scripts/corpus/state_research.py [--offline] [--lines]

Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne
znanstvenoistraživačke suradnje Bosne i Hercegovine (Croatian edition; Bosnian: Okvirni zakon o osnovama
naučnoistraživačke djelatnosti i koordinaciji unutrašnje i međunarodne naučnoistraživačke saradnje Bosne i
Hercegovine), item 217 of Službeni glasnik BiH 43/09 (Utorak, 2. 6. 2009).

Source: Službeni glasnik BiH 43/09 has no free act page or issue PDF on sluzbenilist.ba (the issue page lists the
titles only; the issue PDF answers 'Nemate prava na pdf fajl'), and the Parliamentary Assembly's page of the law
(parlament.ba /law/LawDetails?lawId=890) links no document. The University of Sarajevo (a public university) posts
pages 31-34 of the issue ('Okvirni zakon NIR BiH.pdf', under its 'Propisi'): the end of item 216 (the Agency for
Labour and Employment law, Bosnian edition), the whole Croatian edition of item 217 and the start of its Serbian
edition, set in the old Latin YU font CC-TimesRoman (Croatian) and in the Cyrillic YU font Times-C (Serbian;
yu_fonts.py). The Bosnian edition is on later pages, not in the copy. The Croatian edition, one of the three
official editions the gazette prints, is read: from the line 'DIO PRVI - UVODNE ODREDBE' to the signature 'PSBiH, broj
358/09', decoded by yu_font.decode. The Ministry of Education, Science, Youth, Culture and Sport of the
Bosansko-podrinjski kanton posts a retyped Bosnian text (mo.bpkg.gov.ba); it differs from the gazette in wording
(čl. 3 st. 1) and is not used as the text (notes).

The page layout is that of 58/08 (state_medicines.py), and paragraph_lines() is the same reading of the line
positions: paragraphs "(1)" and list items "a)" are set with a hanging indent; a line starts a new paragraph or item
at an article heading ("Članak 12."), at a heading in parentheses under it (wrapped headings joined), at a division
title ("DIO …", wrapped titles joined), at a label (unless the line before ends inside a reference), after a line that
ends short of its column's right edge, or at the 14-point first-line indent after a sentence end. Every other line
continues the one before (join). The running headers are dropped.

Corrections, all written to meta.json notes: words the typesetter letter-spaced, which the text layer gives in pieces
('stu pa'), are joined (SPACED); a hyphen set apart at a line end (' -') is removed with the line break, while a hyphen
attached to the word at a line end is a compound's and is kept (join); nothing else in the text is changed.

--offline re-splits the original already downloaded to raw/; --lines prints the paragraph lines and stops.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from state_medicines import join  # noqa: E402

ROOT = HERE.parent.parent
TITLE = ("Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne "
         "znanstvenoistraživačke suradnje Bosne i Hercegovine")
SLUG = ("okvirni-zakon-o-osnovama-znanstvenoistrazivacke-djelatnosti-i-koordinaciji-unutarnje-i-medjunarodne-"
        "znanstvenoistrazivacke-suradnje-bosne-i-hercegovine")
FOLDER = ROOT / "corpus" / "state" / SLUG
GAZETTE = "Službeni glasnik BiH 43/09"
URL = "https://www.unsa.ba/sites/default/files/dodatak/2022-02/Okvirni%20zakon%20NIR%20BiH.pdf"
PAGE = ("https://www.unsa.ba/index.php/o-univerzitetu/propisi/"
        "okvirni-zakon-o-osnovama-naucno-istrazivacke-djelatnosti-i-koordinaciji")
RAW = "Okvirni zakon NIR BiH.pdf"

HEADER = re.compile(r"S L U Ž B E N I G L A S N I K B i H")
LABEL = re.compile(r"^(\(\d+\)|\d{1,2}\)|[a-zčćžšđ]{1,3}\)|[-–•])\s")
# A line ending inside a reference: the label on the next line is cited.
REFERENCE_END = re.compile(r"(?:^|\s)\(?(član\w*|čl\.|stav\w*|st\.|točk\w*|toč\.|t\.|alinej\w*)$|\d+\.\s*(i|ili)$"
                           r"|\s[a-zčćžšđ\d]{1,3}\),$")
TITLE_LINE = re.compile(r"^DIO\b")
FIRST = "DIO PRVI - UVODNE ODREDBE"
LAST = "PSBiH, broj 358/09"
RIGHT = (230.9, 476.1)     # where justified lines of the left and the right column end
SHORT = 4.0                # a line ending further than this short of the edge ends its paragraph
INDENT = (13.5, 15.0)      # first-line indent of an unlabelled paragraph, from the column's left edge
SPLIT_X = 240.0            # lines starting right of this are in the right column

# Letter-spaced words that the text layer gives in pieces: (pattern, replacement). Each must match at least once.
SPACED = [
    (r"\bstu pa\b", "stupa"),
    (r"\bpat ent\b", "patent"),
    (r"\bznanstvenoistra živačk", "znanstvenoistraživačk"),
    (r"\bznanstve noistraživačk", "znanstvenoistraživačk"),
    (r"\bkonferen cijama\b", "konferencijama"),
]

NOTES = [
    "Text: the gazette pages of Službeni glasnik BiH 43/09 (Utorak, 2. 6. 2009, pages 31-34), item 217, Croatian "
    "edition, as the University of Sarajevo posts them under 'Propisi' ('Okvirni zakon NIR BiH.pdf', linked from "
    + PAGE + "). The pages are set in the old Latin YU font CC-TimesRoman (yu_fonts.py: latin-yu), decoded with "
    "yu_font.decode. The copy holds the end of item 216, the whole Croatian edition of item 217 and the start of its "
    "Serbian edition (Cyrillic YU font Times-C); the Bosnian edition is not in it. sluzbenilist.ba gives no free text "
    "of 43/09 (the issue page lists titles only, the issue PDF needs a subscription), and the Parliamentary "
    "Assembly's page of the law (parlament.ba /law/LawDetails?lawId=890: Vijeće ministara BiH, adopted by the House "
    "of Representatives 29. 4. 2009 and the House of Peoples 20. 5. 2009, 'Broj službenog glasnika BiH 43/09') links "
    "no document. (MH-730)",
    "Title: the Croatian edition's title as printed. The Bosnian edition's title, as the act list of 43/09 on "
    "sluzbenilist.ba and the Parliamentary Assembly name the law: 'Okvirni zakon o osnovama naučnoistraživačke "
    "djelatnosti i koordinaciji unutrašnje i međunarodne naučnoistraživačke saradnje Bosne i Hercegovine'. The start "
    "of the Serbian edition (čl. 1 to čl. 3 st. 2 tač. f) in the copy agrees with the Croatian text in substance.",
    "Not used as the text: the retyped Bosnian text posted by the Ministry of Education of the Bosansko-podrinjski "
    "kanton Goražde (http://www.mo.bpkg.gov.ba/media/uploads_mo/2013/02/Okvirni-zakon-o-osnovama-naučno-istraživačke-"
    "djelatnosti-i-koordinaciji.pdf, linked from http://mo.bpkg.gov.ba/nauka/1482/nauka-page). It has the same 24 "
    "articles and signature (PSBiH, broj 358/09), but its wording differs from the gazette's editions (čl. 3 st. 1 'se "
    "ostvaruje na povezanosti osnovnih, primjenjenih i razvojnih istraživanja, osposobljavanjem' where the Serbian "
    "edition prints 'ostvaruje se povezivanjem osnovnih, primijenjenih i razvojnih istraživanja, kroz "
    "osposobljavanje'), and it hyphenates 'naučno-istraživačke'.",
    "Paragraphs and list items were rebuilt from the line positions (scripts/corpus/state_research.py, "
    "paragraph_lines, the reading of state_medicines.py): the gazette sets paragraphs '(1)' and items 'a)' with a "
    "hanging indent, so a line starts a new paragraph at a label, after a line that ends short of the column edge, or "
    "at the first-line indent after a sentence end. The page headers were dropped.",
    "Kept as printed: čl. 11 st. 1 tač. k 'znansveno-tehnološkoj' (for 'znanstveno-'), and čl. 12 'znanstvenotehnološke "
    "djelatnosti' where čl. 11 st. 1 tač. d names the same rulebook '… za obavljanje znanstvenoistraživačke "
    "djelatnosti'.",
]


def get(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
    with urllib.request.urlopen(req, timeout=120) as r:
        data = r.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def published(raw: bytes) -> tuple[str, str]:
    """(issue, ISO date) from a running header of the pages ('Utorak, 2. 6. 2009. … Broj 43 - Stranica 31')."""
    for _, _, lines in pdf_text.page_lines(raw):
        for line in lines:
            text = yu_font.decode(line.text)
            m = re.search(r"(\d{1,2})\. (\d{1,2})\. (\d{4})\. S L U Ž B E N I G L A S N I K B i H Broj (\d+)", text)
            if m:
                return f"{m.group(4)}/{m.group(3)[2:]}", f"{m.group(3)}-{int(m.group(2)):02d}-{int(m.group(1)):02d}"
    raise SystemExit("no running header with the issue number and date")


def paragraph_lines(raw: bytes) -> list[str]:
    """The pages' text as one line per paragraph, list item, heading or title (see the module docstring)."""
    out: list[str] = []
    prev = None          # the previous Line
    prev_kind = ""       # "heading" (Članak N.), "title" (in parentheses), "division", "text"
    prev_right = RIGHT[0]
    for _, _, lines in pdf_text.page_lines(raw):
        for line in lines:
            text = re.sub(r"\s+", " ", yu_font.decode(line.text)).strip()
            if not text or HEADER.search(text):
                continue
            right = RIGHT[1] if line.x0 > SPLIT_X else RIGHT[0]
            left = 245.2 if line.x0 > SPLIT_X else 0.0
            if fetch_act.ARTICLE.match(text):
                out.append(text)
                kind = "heading"
            elif prev_kind == "heading" and text.startswith("("):
                out.append(text)
                kind = "title" if not text.endswith(")") else "done"
            elif prev_kind == "title" and not out[-1].endswith(")"):
                out[-1] += " " + text
                kind = "title" if not text.endswith(")") else "done"
            elif TITLE_LINE.match(text):
                out.append(text)
                kind = "division"
            elif prev_kind == "division" and (fetch_act.is_division(text) or text[:1].islower()):
                out[-1] = join(out[-1], text)
                kind = "division"
            else:
                new = (prev is None or prev_kind in ("heading", "done", "division")
                       or (LABEL.match(text) and not REFERENCE_END.search(out[-1]))
                       or prev.x1 < prev_right - SHORT
                       or (INDENT[0] <= line.x0 - left <= INDENT[1] and re.search(r"[.:;]$", out[-1])))
                if new:
                    out.append(text)
                else:
                    out[-1] = join(out[-1], text)
                kind = "text"
            prev, prev_kind, prev_right = line, kind, right
    first = out.index(FIRST)
    last = out.index(LAST)
    return out[first:last]


def correct(lines: list[str]) -> tuple[list[str], list[str]]:
    joined = []
    for old, new in SPACED:
        pattern = re.compile(old)
        forms: dict[str, int] = {}
        for line in lines:
            for m in pattern.finditer(line):
                forms[m.group(0)] = forms.get(m.group(0), 0) + 1
        if not forms:
            raise SystemExit(f"no match for {old!r}")
        lines = [pattern.sub(new, line) for line in lines]
        joined += [f"'{form}' ({n}×)" for form, n in forms.items()]
    notes = ["Words the typesetter letter-spaced, which the text layer gives in pieces, were joined (only the spaces "
             "inside the word removed; pieces as extracted): " + ", ".join(joined) + "."]
    return lines, notes


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    ap.add_argument("--lines", action="store_true", help="print the paragraph lines and stop")
    args = ap.parse_args()
    raw = get(URL, FOLDER / "raw" / RAW, args.offline)
    lines, fix_notes = correct(paragraph_lines(raw))
    if args.lines:
        print("\n".join(lines))
        return
    articles = fetch_act.split_articles(lines)
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    issue, date = published(raw)
    meta_path = FOLDER / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "state",
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [URL],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": {"issue": issue, "date": date, "source": "running header of the gazette pages (" + URL + ")"},
        "notes": NOTES + fix_notes,
    }
    for key in ("consolidation", "validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")


if __name__ == "__main__":
    main()
