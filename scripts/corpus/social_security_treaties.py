#!/usr/bin/env python3
"""Ingests the social security agreements of BiH with Croatia, Slovenia, Montenegro, North Macedonia and Austria (MH-3033).

  python3 scripts/corpus/social_security_treaties.py [--offline] [--only WORD]

Each agreement and its administrative agreement is an act of its own, read in the Bosnian edition of the free whole-issue PDF of
Službeni glasnik BiH – Međunarodni ugovori (text layer; until 2011 in the old Latin YU font, 10/25 in Unicode). The Bosnian edition
is the one with 'član', 'august', 'februar'; it is found by "start", a line of the text (or of the ratification decision above it),
counted from "nth". A page's lines are joined to paragraphs by three facts: a line opens a unit when it starts with '(1)', '1.', 'a)' or
a dash; a line after one that does not reach the right margin opens a unit; so does an indented line after a line at the margin.
"fixes" are the places where these facts mislead or a word was split by kerning; each must be found as often as it says.
--offline re-splits the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from social_security_treaties_notes import ACTS, COMMON, FIXES  # noqa: E402

ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
ARTICLE = re.compile(r"^Član (\d+)\.?$")
PARAGRAPH = re.compile(r"^\(\d+\) ?")
ITEM = re.compile(r"^(\(\d+\)|\([a-zčćšđž]\) |\d{1,2}\. ?[\"“a-zčćšđžA-ZČĆŠĐŽ-]|\d{1,2}\) |[a-zčćšđž]\) ?|[-–] )")
DIVISION = re.compile(r"^(DIO|GLAVA|POGLAVLJE|Poglavlje) |^[IVX]+\. DIO\b")
HEAD = re.compile(r"S ?L ?U ?Ž ?B ?E ?N ?I ?G ?L ?A ?S ?N ?I ?K|M E Đ U N A R|СЛУЖБЕНИ ГЛАСНИК")
OPEN_END = re.compile(r"\b(st|čl|stav|stava|stavu|člana|članu|članom|član|tačka|tačke|tač|br|od|do)\.?$")
CLOSED = re.compile(r"[.;:,]$|\b(i|ili)$")


class Row:
    """One printed line: its text, offset from its column's left edge, gap to the right edge, and whether it is bold."""

    def __init__(self, line, column):
        left, right = column
        self.text = " ".join(line.text.split())
        self.x, self.gap, self.bold = line.x0 - left, right - line.x1, "Bold" in line.font_start

    def centred(self) -> bool:
        return self.x > 1.5 and abs(self.x - self.gap) < 4


def rows(raw: bytes, columns) -> list[Row]:
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        for piece in pieces:
            if "Times-C" in piece.font:
                piece.text = yu_font.decode_cyrillic(piece.text)
            elif "CC-Times" in piece.font:
                piece.text = piece.text.translate(YU)
        for line in pdf_text.to_lines(pieces, 0.08):
            if not HEAD.search(line.text) and line.text.strip():
                wide = line.x0 < columns[1][0] - 5 and line.x1 > columns[0][1] + 5
                column = (columns[0][0], columns[1][1]) if wide else columns[line.x0 >= columns[1][0] - 5]
                out.append(Row(line, column))
    return out


def find(lines: list[Row], text: str, start: int = 0, nth: int = 1) -> int:
    found = [i for i in range(start, len(lines)) if lines[i].text.startswith(text)]
    if len(found) < nth:
        raise SystemExit(f"not found: {text!r}")
    return found[nth - 1]


def join(lines: list[str]) -> str:
    out = lines[0]
    for line in lines[1:]:
        out = pdf_text.join(out, line)
    return out


def units(lines: list[Row]) -> list[str]:
    """The printed lines of an article (or preamble) as units: paragraphs and list items."""
    out: list[list[str]] = []
    before = None
    for row in lines:
        opens = before is None
        if not opens:
            full = before.gap < 9
            if row.bold != before.bold:
                opens = True
            elif ITEM.match(row.text):
                outdented = (PARAGRAPH.match(row.text) and row.x < 1.5 < before.x) or row.x < before.x - 10
                number = re.search(r"\d\.$", before.text) and not outdented          # 'člana 5.' / '1. ovog …'
                pair = re.search(r"\b(i|ili)$", before.text) and row.text[0].isdigit()
                opens = not (full and ((not CLOSED.search(before.text) and not (outdented and row.x > 1.5)) or OPEN_END.search(before.text) or number or pair))
            else:
                hanging = ITEM.match(out[-1][0]) or row.x > 20
                opens = not full and (hanging or row.x > before.x - 5) or (not hanging and row.x > before.x + 5)
        if opens:
            out.append([row.text])
        else:
            out[-1].append(row.text)
        before = row
    return [join(u) for u in out]


def paragraphs(lines: list[Row]) -> list[str]:
    out: list[str] = []
    found = units(lines)
    numbered = any(PARAGRAPH.match(u) for u in found)
    for unit in found:
        if not out or PARAGRAPH.match(unit) or (not numbered and not ITEM.match(unit) and out[-1].endswith(".")):
            out.append(unit)
        else:
            out[-1] += "\n" + unit
    return out


def split(lines: list[Row], act: dict) -> list[dict]:
    """The entries of the agreement, from the first line under its title to the line before the closing formula."""
    first = next(i for i, r in enumerate(lines) if DIVISION.match(r.text))
    entries = [{"article": "preambula", "paragraphs": ["\n".join(units(lines[:first]))]}]
    part = section = None
    body: list[Row] = []
    current = None
    waiting: list[Row] = []          # centred lines above 'Član N.' (a title printed over the number)

    def close():
        nonlocal body
        if current is not None:
            current["paragraphs"] = paragraphs(body)
        body = []

    i = first
    while i < len(lines):
        row = lines[i]
        number = ARTICLE.match(row.text)
        if DIVISION.match(row.text) or (row.bold and row.x < 1.5):
            close()
            current = None
            title = [row.text]
            while not (ARTICLE.match(lines[i + 1].text) or DIVISION.match(lines[i + 1].text) or lines[i + 1].centred()
                       or (lines[i + 1].bold and not title[-1].isupper() and not row.text.startswith("P"))
                       or (lines[i + 1].bold and lines[i + 1].x < 1.5 and not row.bold)):
                i += 1
                title.append(lines[i].text)
            text = join(title)
            if re.match(act.get("sections", "POGLAVLJE|Poglavlje"), text) or not DIVISION.match(text):
                section = text
            else:
                part, section = text, None
        elif number:
            close()
            current = {"article": f"čl. {number.group(1)}"}
            current.update({k: v for k, v in (("part", part), ("section", section)) if v})
            title = [r.text for r in waiting]
            waiting = []
            while not title and (lines[i + 1].bold or (act.get("plain_titles") and (lines[i + 1].centred() or lines[i + 1].x < 1.5))):
                i += 1
                title.append(lines[i].text)
                while lines[i + 1].centred() and lines[i + 1].bold == lines[i].bold and not ARTICLE.match(lines[i + 1].text):
                    i += 1
                    title.append(lines[i].text)
            if title:
                current["heading"] = join(title)
            entries.append(current)
        elif act.get("titles_above") and row.centred() and any(ARTICLE.match(r.text) for r in lines[i + 1:i + 4]):
            waiting.append(row)
        else:
            body.append(row)
        i += 1
    close()
    return entries


def decision(lines: list[Row], start: int, body: int, closing: int, act: dict) -> dict:
    """The Presidency's ratification decision around the treaty: enacting sentence, title, and its three articles."""
    odluka = next(i for i in range(start, body) if lines[i].text == "ODLUKU")
    heads = [i for i in range(odluka, body) if ARTICLE.match(lines[i].text)][:2]
    last = next(i for i in range(closing, len(lines)) if lines[i].text == "Član 3." and re.match("Ova [Oo]dluka", lines[i + 1].text))
    end = next(i for i in range(last, len(lines)) if lines[i].text.startswith("Broj 0"))
    text = [join([r.text for r in lines[start:odluka]]), join([r.text for r in lines[odluka:heads[0]]]),
            "Član 1.\n" + join([r.text for r in lines[heads[0] + 1:heads[1]]]),
            "Član 2.\n" + join([r.text for r in lines[heads[1] + 1:act_title(lines, heads[1])]]),
            "Član 3.\n" + join([r.text for r in lines[last + 1:end]])]
    return {"article": "odluka", "heading": f"Odluka o ratifikaciji (Predsjedništvo BiH, {act['decision']})", "paragraphs": text}


def act_title(lines: list[Row], start: int) -> int:
    """The first line of the treaty's title under the decision's 'Član 2.'."""
    return next(i for i in range(start + 1, len(lines)) if lines[i].bold)


def fix(entries: list[dict], fixes: list) -> list[str]:
    problems = []
    for old, new, times in fixes:
        seen = 0
        for entry in entries:
            for key in ("part", "section", "heading"):
                if key in entry:
                    if key == "heading":
                        seen += entry[key].count(old)
                    entry[key] = entry[key].replace(old, new)
            seen += sum(p.count(old) for p in entry["paragraphs"])
            entry["paragraphs"] = [p.replace(old, new) for p in entry["paragraphs"]]
        if seen != times:
            problems.append(f"fix {old!r}: found {seen} times, not {times}")
    return problems


def build(act: dict, offline: bool) -> list[str]:
    folder = ROOT / "corpus" / "state" / act["slug"]
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    pdf = folder / "raw" / "issue.pdf"
    url = ISSUE.format(*act["issue"].split("/"))
    if not offline:
        pdf.write_bytes(fetch_act.download(url)[0])
    lines = rows(pdf.read_bytes(), act.get("columns", ((0, 231), (245, 476))))
    top = find(lines, act["title_start"], 0, act.get("nth", 1))
    body = find(lines, act["body"], top)
    closing = find(lines, act["closing"], body)
    entries = split(lines[body:closing], act)
    if "decision" in act:
        start = next(i for i in range(top, 0, -1) if lines[i].text.startswith("Na osnovu člana V"))
        entries.insert(0, decision(lines, start, body, closing, act))
    seen = 0
    for old, new in FIXES:                 # words the PDF's kerning splits, the same in every issue
        for entry in entries:
            seen += sum(len(re.findall(old, p)) for p in entry["paragraphs"])
            entry["paragraphs"] = [re.sub(old, new, p) for p in entry["paragraphs"]]
            for key in ("heading", "part", "section"):
                if key in entry:
                    entry[key] = re.sub(old, new, entry[key])
    problems = fix(entries, act.get("fixes", []))
    numbers = [e["article"] for e in entries if e["article"].startswith("čl. ")]
    if numbers != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"unexpected articles {numbers}")
    problems += [f"{e['article']}: no text" for e in entries if not all(e["paragraphs"]) or not e["paragraphs"]]
    edits = HERE / "amendments" / f"state-{act['slug']}.json"
    if edits.exists():
        amend.apply(entries, json.loads(edits.read_text(encoding="utf8")))
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"],
            "source_urls": [url, *act.get("urls", [])],
            "fetched_at": old.get("fetched_at", now) if offline else now, "consolidated": False,
            "published": {"issue": f"Međunarodni ugovori {act['issue']}", "date": act["date"],
                          "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py --gazette mu, MH-3033)"},
            "articles": fetch_act.count_articles(entries), "notes": [COMMON, *act["notes"]]}
    meta.update({k: v for k, v in old.items() if k not in meta})
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/state/{act['slug']}: {meta['articles']} articles, {seen} split words joined, {len(problems)} problems")
    return [f"{act['slug']}: {p}" for p in problems]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", default="", help="only the acts whose folder name has this word")
    args = parser.parse_args()
    problems = [p for act in ACTS if args.only in act["slug"] for p in build(act, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
