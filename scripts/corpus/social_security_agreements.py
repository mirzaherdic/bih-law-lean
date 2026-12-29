#!/usr/bin/env python3
"""Ingests the social security agreements of BiH with Turkey, Hungary, Belgium, Luxembourg, Switzerland and the Czech Republic (MH-3034).

  python3 scripts/corpus/social_security_agreements.py [--offline] [--only WORD]

Each agreement and each administrative agreement is an act of its own, read from the text layer of the free whole-issue PDF of Službeni
glasnik BiH – Međunarodni ugovori: the Bosnian edition, or, for Turkey, the only one printed (Serbian, Cyrillic). The issues of 2003 to
2011 are set in the old YU fonts ('Times-C' draws Cyrillic on the same code points), that of 2022 gives č, ž, đ as other letters.

An act is found by its first page, "body" (first line of the preamble) and "closing" (first line of the formula after the last article).
Lines become units by their place on the page: a line opens a unit when it starts with a label ('(1)', '1.', 'a)', a dash) or when the
line before it stops short of the right margin. "fixes" are the places where that misleads or the print splits a word; each must be found
as often as it says. The build fails unless every letter of the pages is in the act. --offline re-splits the originals in raw/.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from social_security_agreements_data import ACTS, COMMON, SPLIT_WORDS  # noqa: E402

ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
LETTERS = str.maketrans({"ĉ": "č", "Ĉ": "Č", "ţ": "ž", "Ţ": "Ž", "Ċ": "đ", "Ď": "đ"})
COLUMNS = {"2003": ((0, 231), (245, 476)), "2007": ((0, 231), (245, 476)), "2008": ((0, 231), (245, 476)), "2011": ((68, 299), (313, 544)),
           "2020": ((59.6, 293), (304.7, 538)), "2022": ((59.6, 293), (304.7, 538))}
ARTICLE = re.compile(r"^(?:Član|Члан) (\d+)\.?$")
LABEL = re.compile(r"^(\(\d+\)|\([a-zčćšđž]\) |\d{1,2}(\.\d{1,2})*\.(?= ?[\"“„]?[^\W\d])|\d{1,2}\) |[a-zčćšđža-шђјљњћџ]{1,2}\) ?|[-–] )")
DIVISION = re.compile(r"^(DIO|GLAVA|ODJELJAK|POGLAVLJE|Poglavlje|Glava|Odjeljak|ДИО|ОДЈЕЛ|ОДЈЕЉАК) |^[IVX]+\. DIO\b|^\d\. Poglavlje\b")
SECTION = re.compile(r"^(POGLAVLJE|Poglavlje|Odjeljak|Glava|ОДЈЕЛ|ОДЈЕЉАК) |^\d\. Poglavlje\b")
HEAD = re.compile(r"GLASNIK BiH - Međunarodni ugovori|ГЛАСНИК БиХ - Међународни уговори")
OPEN_END = re.compile(r"\b(st|čl|stav|stava|stavu|člana|članu|članom|član|tačka|tačke|tač|br|od|do|став|става|члана|чл|ст)\.?$")
CLOSED = re.compile(r"[.;:,]$|\b(i|ili|и|или)$")


class Row:
    """One printed line: its text, offset from its column's left edge, gap to the right edge, and whether it is bold."""

    def __init__(self, line, column):
        left, right = column
        self.text = " ".join(line.text.split())
        self.x, self.gap, self.bold = line.x0 - left, right - line.x1, "Bold" in line.font_start

    def centred(self) -> bool:
        return self.x > 1.5 and abs(self.x - self.gap) < 4


def rows(raw: bytes, act: dict) -> list[Row]:
    columns = COLUMNS[act["issue"][-4:]]
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out = []
    first, last = act["pages"]
    for page in reader.pages[first - 1:last]:
        pieces = interpreter.page(page)
        for piece in pieces:
            if "Times-C" in piece.font:
                piece.text = yu_font.decode_cyrillic(piece.text)
            elif "CC-Times" in piece.font:
                piece.text = piece.text.translate(YU)
            else:
                piece.text = piece.text.translate(LETTERS)
        for line in pdf_text.to_lines(pieces, 0.08):
            if not HEAD.search(line.text) and line.text.strip():
                wide = line.x0 < columns[1][0] - 5 and line.x1 > columns[0][1] + 5
                column = (columns[0][0], columns[1][1]) if wide else columns[line.x0 >= columns[1][0] - 5]
                row = Row(line, column)
                row.text = row.text.replace("G L AVA I V", "GLAVA IV")
                if row.text not in act.get("ghosts", ()):
                    out.append(row)
    return out


def find(lines: list[Row], text: str, start: int = 0) -> int:
    for i in range(start, len(lines)):
        if lines[i].text.startswith(text):
            return i
    raise SystemExit(f"not found: {text!r}")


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
            if LABEL.match(row.text):
                outdented = row.x < before.x - 10
                number = OPEN_END.search(before.text) or (re.search(r"\b(i|ili|и|или)$", before.text) and row.text[0].isdigit())
                opens = not (full and (number or (not CLOSED.search(before.text) and not outdented)))
            else:
                hanging = LABEL.match(out[-1][0]) or row.x > 20
                opens = not full and (hanging or row.x > before.x - 5) or (not hanging and row.x > before.x + 5)
        if opens:
            out.append([row.text])
        else:
            out[-1].append(row.text)
        before = row
    return [join(u) for u in out]


def paragraphs(lines: list[Row], numbered: str) -> list[str]:
    """One entry per numbered paragraph, items on lines of their own; without numbers, one per printed paragraph."""
    out: list[str] = []
    found = units(lines)
    has_numbers = bool(re.match(numbered, found[0])) or any(re.match(r"\(\d+\)", u) for u in found) if found else False
    for unit in found:
        opens = re.match(numbered, unit) if has_numbers else not LABEL.match(unit) and out and re.search(r'\.["“”]?$', out[-1])
        if not out or opens:
            out.append(unit)
        else:
            out[-1] += "\n" + unit
    return out


def title_lines(lines: list[Row], i: int, stop) -> int:
    """The index after a title that begins at i and goes on until stop(row)."""
    j = i + 1
    while j < len(lines) and not stop(lines[j]):
        j += 1
    return j


def split(lines: list[Row], act: dict) -> list[dict]:
    """The entries of the agreement, from the first line under its title to the line before the closing formula."""
    first = next(i for i, r in enumerate(lines) if DIVISION.match(r.text))
    entries = [{"article": "preambula", "paragraphs": ["\n".join(units(lines[:first]))]}]
    part = section = None
    current, body = None, []

    def close():
        if current is not None:
            current["paragraphs"] = paragraphs(body, act.get("numbered", r"\(\d+\)"))

    i = first
    while i < len(lines):
        row = lines[i]
        number = ARTICLE.match(row.text)
        if DIVISION.match(row.text):
            close()
            current, body = None, []
            j = title_lines(lines, i, lambda r: ARTICLE.match(r.text) or DIVISION.match(r.text) or r.text in act.get("subsections", ()))
            text = join([r.text for r in lines[i:j]])
            if SECTION.match(row.text):
                section = (section.split(" / ")[0] + " / " if row.text.startswith("Odjeljak") and section else "") + text
            else:
                part, section = text, None
            i = j
        elif row.text in act.get("subsections", ()):
            close()
            current, body = None, []
            j = title_lines(lines, i, lambda r: ARTICLE.match(r.text) or DIVISION.match(r.text))
            above = [x for x in (section or "").split(" / ") if x and x not in act["subsections"]]
            section = " / ".join([*above, join([r.text for r in lines[i:j]])])
            i = j
        elif number:
            close()
            body = []
            current = {"article": f"čl. {number.group(1)}"}
            current.update({k: v for k, v in (("part", part), ("section", section)) if v})
            entries.append(current)
            i += 1
            if act.get("untitled") or number.group(1) in act.get("no_title", ()):
                continue
            j = i
            kind = lines[i].bold
            wide = act.get("wide_titles", ())
            most = act.get("title_lines", {}).get(number.group(1), 9)
            while j < len(lines) and j - i < most and (lines[j].centred() or number.group(1) in wide and j - i < 2 or j == i and (kind or lines[j].x < 25)) and lines[j].bold == kind:
                if j > i and LABEL.match(lines[j].text):
                    break
                j += 1
            if j > i:
                current["heading"] = join([r.text for r in lines[i:j]])
            i = j
        else:
            body.append(row)
            i += 1
    close()
    return entries


def decision(lines: list[Row], start: int, body: int, closing: int, act: dict) -> dict:
    """The Presidency's ratification decision around the treaty: enacting sentence, title, and its three articles."""
    word = "Члан" if act.get("cyrillic") else "Član"
    title = next(i for i in range(start, body) if lines[i].text in ("ODLUKU", "ОДЛУКУ"))
    heads = [i for i in range(title, body) if ARTICLE.match(lines[i].text)][:2]
    treaty = next(i for i in range(heads[1] + 1, body) if lines[i].bold)
    last = next(i for i in range(closing, len(lines)) if lines[i].text == f"{word} 3." and re.match("(Ova|Ова) [Ooо]", lines[i + 1].text))
    end = next(i for i in range(last, len(lines)) if re.match(r"(Broj|Број) 0", lines[i].text))

    def text(a: int, b: int) -> str:
        return join([r.text for r in lines[a:b]])

    return {"article": "odluka", "heading": act["decision"], "paragraphs": [
        text(start, title), text(title, heads[0]), f"{word} 1.\n" + text(heads[0] + 1, heads[1]), f"{word} 2.\n" + text(heads[1] + 1, treaty),
        f"{word} 3.\n" + text(last + 1, end)]}


def fix(entries: list[dict], fixes: list) -> list[str]:
    """Replaces text in headings and in the paragraphs, which "\\f" separates here, so a fix can also join or part them."""
    problems = []
    for old, new, times in fixes:
        seen = 0
        for entry in entries:
            text = "\f".join(entry["paragraphs"])
            seen += text.count(old) + entry.get("heading", "").count(old)
            entry["paragraphs"] = text.replace(old, new).split("\f")
            if "heading" in entry:
                entry["heading"] = entry["heading"].replace(old, new)
        if seen != times:
            problems.append(f"fix {old!r}: found {seen} times, not {times}")
    return problems


def lost(lines: list[Row], entries: list[dict]) -> list[str]:
    """Letters and digits the pages have and the entries do not, or the other way round (a title of a part counts once)."""
    page = Counter(re.findall(r"\w", "".join(r.text for r in lines)))
    text, before = "", {}
    for e in entries:
        if e["article"] != "preambula" and not e["article"].startswith("čl. "):
            continue
        text += "".join(e["paragraphs"]) + e.get("heading", "") + e["article"][4:] * e["article"].startswith("čl. ")
        for name in ("part", "section"):
            levels, old = e.get(name, "").split(" / "), before.get(name, "").split(" / ")
            text += "".join(x for i, x in enumerate(levels) if levels[:i + 1] != old[:i + 1] or before.get("part") != e.get("part") and name == "section")
        before = e
    have = Counter(re.findall(r"\w", text))
    page -= Counter(re.findall(r"\w", "".join(ARTICLE.match(r.text)[0].split()[0] for r in lines if ARTICLE.match(r.text))))
    return [f"letters differ from the page: only there {dict(page - have)}, only here {dict(have - page)}"] if page != have else []


def build(act: dict, offline: bool) -> list[str]:
    folder = ROOT / "corpus" / "state" / act["slug"]
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    pdf = folder / "raw" / "issue.pdf"
    url = ISSUE.format(*act["issue"].split("/"))
    if not offline:
        pdf.write_bytes(fetch_act.download(url)[0])
    lines = rows(pdf.read_bytes(), act)
    title = find(lines, act["title_start"])
    body = find(lines, act["body"], title)
    closing = find(lines, act["closing"], body)
    entries = split(lines[body:closing], act)
    if "decision" in act:
        start = next(i for i in range(find(lines, act.get("ratifies", "O RATIFIKACIJI")), -1, -1) if re.match("(Na osnovu člana V|На основу члана V)", lines[i].text))
        entries.insert(0, decision(lines, start, body, closing, act))
    if "annex" in act:
        name, first = act["annex"]
        begin = find(lines, first, closing)
        end = next(i for i in range(begin, len(lines)) if ARTICLE.match(lines[i].text))
        head = next(i for i in range(begin + 1, end) if not lines[i].bold)
        entries.append({"article": name, "heading": join([r.text for r in lines[begin + 1:head]]), "paragraphs": ["\n".join(units(lines[head:end]))]})
    problems = lost(lines[body:closing], entries)
    for old, new in SPLIT_WORDS:
        for entry in entries:
            entry["paragraphs"] = [re.sub(old, new, p) for p in entry["paragraphs"]]
            for key in ("heading", "part", "section"):
                if key in entry:
                    entry[key] = re.sub(old, new, entry[key])
    problems += fix(entries, act.get("fixes", []))
    numbers = [e["article"] for e in entries if e["article"].startswith("čl. ")]
    if numbers != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"unexpected articles {numbers}")
    problems += [f"{e['article']}: no text" for e in entries if not e["paragraphs"] or not all(e["paragraphs"])]
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [url],
            "fetched_at": old.get("fetched_at", now) if offline else now, "consolidated": False,
            "published": {"issue": "Međunarodni ugovori " + act["issue"].replace("/20", "/"), "date": act["date"],
                          "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py --gazette mu, MH-3034)"},
            "articles": fetch_act.count_articles(entries), "notes": [COMMON, *act["notes"]]}
    meta.update({k: v for k, v in old.items() if k not in meta})
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/state/{act['slug']}: {meta['articles']} articles, {len(problems)} problems")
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
