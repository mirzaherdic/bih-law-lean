#!/usr/bin/env python3
"""Ingests the state Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; MH-636).

  python3 scripts/corpus/state_medicines.py [--offline] [--lines]

Source: the Agency for Medicinal Products and Medical Devices of BiH (Agencija za lijekove i medicinska sredstva
BiH, almbih.gov.ba), the body the law establishes, posts the gazette pages of Službeni glasnik BiH 58/08 (21. 7.
2008, pages 8-33 and on) as `zakon_o_lijekovima_bih_bo.pdf`: the Bosnian edition of the law, set in the old Latin
YU font (CC-TimesRoman: 'Slu`beni', '^lan'; decoded by yu_font.decode), with the end of the High Representative's
decision before it and the start of the Croatian edition after it. Službeni glasnik BiH 58/08 has no free act page
or issue PDF on sluzbenilist.ba (act texts start about 2009/2010).

The page layout defeats yu_font.gazette_lines: paragraphs "(1)" and list items "a)" are set with a hanging indent
(label at the column edge, the following lines indented), the reverse of the first-line indent its paragraph rule
reads. paragraph_lines() rebuilds the paragraphs from the line positions instead. A line starts a new paragraph or
list item when
  - it is an article heading ("Član 12."), a chapter or section title ("POGLAVLJE …", "Odjeljak …") or an
    article heading in parentheses under an article heading (wrapped headings and capital-letter chapter titles
    are joined);
  - it begins with a label "(1)", "1)", "a)" or a dash, unless the line before ends inside a reference ("stavom",
    "člana", "tačka", …: REFERENCE_END);
  - the line before ends short of its column's right edge (justified text: only a paragraph's last line does);
  - it is set with the 14-point first-line indent of an unlabelled paragraph and the line before ends a sentence.
Every other line continues the one before (join). The running header of each page
('Broj 58 - Strana 9 S L U Ž B E N I G L A S N I K B i H …') is dropped. The lines from the title 'O LIJEKOVIMA I
MEDICINSKIM SREDSTVIMA' to the signature 'PSBiH, broj 217/08' are the law. Then fetch_act's splitter.

Corrections, all written to meta.json notes: words the typesetter letter-spaced, which the text layer gives in pieces
('stu pa', 'far ma ceu tskog'), are joined (SPACED); a hyphen set apart at a line end (' -', the typesetter's
hyphenation of such a word) is removed with the line break, while a hyphen attached to the word at a line end
('farmaceutsko-' / 'hemijsko') is a compound's and is kept (join); nothing else in the text is changed.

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

ROOT = HERE.parent.parent
SLUG = "zakon-o-lijekovima-i-medicinskim-sredstvima"
FOLDER = ROOT / "corpus" / "state" / SLUG
TITLE = "Zakon o lijekovima i medicinskim sredstvima"
GAZETTE = "Službeni glasnik BiH 58/08"
URL = "https://almbih.gov.ba/wp-content/uploads/2023/09/zakon_o_lijekovima_bih_bo.pdf"
RAW = "zakon_o_lijekovima_bih_bo.pdf"

HEADER = re.compile(r"S L U Ž B E N I G L A S N I K B i H")
LABEL = re.compile(r"^(\(\d+\)|\d{1,2}\)|[a-zčćžšđ]{1,3}\)|[-–•])\s")
# A line ending inside a reference ("predviđenu stavom" / "(1) tačkom c)", "tač. a), b)," / "c) i e)"): the label on the
# next line is cited.
REFERENCE_END = re.compile(r"(?:^|\s)\(?(član\w*|čl\.|stav\w*|st\.|tačk\w*|tač\.|t\.|alinej\w*)$|\d+\.\s*(i|ili)$|\s[a-zčćžšđ\d]{1,3}\),$")
TITLE_LINE = re.compile(r"^(POGLAVLJE|Odjeljak)\b")
FIRST = "O LIJEKOVIMA I MEDICINSKIM SREDSTVIMA"
LAST = "PSBiH, broj 217/08"
RIGHT = (230.9, 476.1)     # where justified lines of the left and the right column end
SHORT = 4.0                # a line ending further than this short of the edge ends its paragraph
INDENT = (13.5, 15.0)      # first-line indent of an unlabelled paragraph, from the column's left edge
SPLIT_X = 240.0            # lines starting right of this are in the right column

# Letter-spaced words that the text layer gives in pieces (the typesetter's spaces between syllables, also where a
# hyphenation ' -' at a line end was undone): (pattern, replacement). Each must match at least once.
SPACED = [
    (r"\b([Rr]adio)?far ?ma ?ceu ?t(?=sk)", r"\1farmaceut"),
    (r"\bfar ma ko lo ško", "farmakološko"),
    (r"\btok ?si ?ko ?lo ?š", "toksikološ"),
    (r"\bvi tro\b", "vitro"),
    (r"\bal ter na tive\b", "alternative"),
    (r"\bca rina\b", "carina"),
    (r"\bdava nje\b", "davanje"),
    (r"\bkaz nit\b", "kaznit"),
    (r"\blit er a ture\b", "literature"),
    (r"\bmed i cine\b", "medicine"),
    (r"\bmin i ?mum\b", "minimum"),
    (r"\bpe riod\b", "period"),
    (r"\bprin cipe\b", "principe"),
    (r"\btrans port\b", "transport"),
    (r"\bPro gram\b", "Program"),
    (r"\bmedicin skog\b", "medicinskog"),
    (r"\bod nosno\b", "odnosno"),
    (r"\bstu pa\b", "stupa"),
    (r"\bhemij sko\b", "hemijsko"),
    (r"\bmikro biološki\b", "mikrobiološki"),
    (r"\bOf fi cial Med i cine Con trol Lab o ra tories\b", "Official Medicine Control Laboratories"),
]

NOTES = [
    "Text: the gazette pages of Službeni glasnik BiH 58/08 (Ponedjeljak, 21. 7. 2008, pages 8-33), Bosnian edition, "
    "as the Agency for Medicinal Products and Medical Devices of BiH (almbih.gov.ba), which the law establishes, posts "
    "them ('zakon_o_lijekovima_bih_bo.pdf'). The pages are set in the old Latin YU font CC-TimesRoman "
    "(yu_fonts.py: latin-yu), decoded with yu_font.decode. sluzbenilist.ba gives no free text of 58/08 (act pages "
    "start about 2009/2010). (MH-636)",
    "Amendments: the act lists of Službeni glasnik BiH 2008-2026 (gazette_toc.py --gazette bih --from 2008 --to 2026 "
    "--match \"ZAKON.*LIJEKOVIMA\", run 2026-12-19; issues listing no act whose free PDF was not conclusive are "
    "unchecked: 2013/016, 2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, 061, 063, 065, 2018/073, "
    "2019/018, 031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, 2021/037, 055, 072, "
    "2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, 2024/001, 030, "
    "045, 076, 2025/019, 027, 055, 061, 080, 2026/001, 005) list the law in 58/08 (21. 7. 2008) and no act amending "
    "it (72/09 is the Ministry of Finance's order on the payment account for the fees under the law). Read as in force "
    "as published in 58/08.",
    "Paragraphs and list items were rebuilt from the line positions (scripts/corpus/state_medicines.py, "
    "paragraph_lines): the gazette sets paragraphs '(1)' and items 'a)' with a hanging indent, so a line starts a new "
    "paragraph at a label, after a line that ends short of the column edge, or at the first-line indent after a "
    "sentence end; article headings in parentheses wrapped over two lines and chapter titles wrapped over two lines "
    "were joined. The page headers were dropped.",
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
    """(issue, ISO date) from the first page's running header."""
    for _, _, lines in pdf_text.page_lines(raw)[:1]:
        for line in lines:
            m = re.search(r"Broj (\d+) - Strana \d+ .*?(\d{1,2})\. (\d{1,2})\. (\d{4})\.", yu_font.decode(line.text))
            if m:
                return f"{m.group(1)}/{m.group(4)[2:]}", f"{m.group(4)}-{int(m.group(3)):02d}-{int(m.group(2)):02d}"
    raise SystemExit("no running header with the issue number and date on the first page")


def join(a: str, b: str) -> str:
    """Joins a line to the next: a hyphen set apart at the line end (' -', the typesetter's hyphenation of a
    letter-spaced word) is removed; a hyphen attached to the word ('farmaceutsko-' / 'hemijsko') is a compound's and
    stays, with no space; otherwise a space."""
    if a.endswith(" -"):
        return a[:-2] + b
    if re.search(r"[^\W\d_]-$", a):
        return a + b
    return a + " " + b


def paragraph_lines(raw: bytes) -> list[str]:
    """The pages' text as one line per paragraph, list item, heading or title (see the module docstring)."""
    out: list[str] = []
    prev = None          # the previous Line
    prev_kind = ""       # "heading" (Član N.), "title" (in parentheses or a division), "text"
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
    return out[first + 1:last]


def correct(lines: list[str]) -> tuple[list[str], list[str]]:
    notes = []
    joined = []
    for old, new in SPACED:
        pattern = re.compile(old)
        forms = {}
        for line in lines:
            for m in pattern.finditer(line):
                if " " in m.group(0):   # a form already written as one word is left as it is
                    forms[m.group(0)] = forms.get(m.group(0), 0) + 1
        if not forms:
            raise SystemExit(f"no match for {old!r}")
        lines = [pattern.sub(new, line) for line in lines]
        joined += [f"'{form}' ({n}×)" for form, n in forms.items()]
    notes.append("Words the typesetter letter-spaced, which the text layer gives in pieces, were joined (only the "
                 "spaces inside the word removed; pieces as extracted): " + ", ".join(joined) + ".")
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
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")


if __name__ == "__main__":
    main()
