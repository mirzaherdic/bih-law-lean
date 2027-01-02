#!/usr/bin/env python3
"""Assembles the acts of zzh_health_bylaws.py (MH-3396) from the rows of zzh_gazette.rows, from a transcription, or from a table.

The gazette's acts: a line at its column's edge goes on, a line about 14 pt further in starts a paragraph, a list label ('a)', '-', '1.')
further in starts an item. The institute's files set no first-line indent: there only '(N)' starts a paragraph. Bold lines between
two articles are a division ('POGLAVLJE I. …', 'VI - …', 'I. …') or, without such a number, a section title.
"""
import io
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
import pypdf  # noqa: E402
import zzh_gazette  # noqa: E402

ARTICLE = re.compile(r"^Članak\s+(\d+)\s*\.$")
ITEM = re.compile(r"^([a-zčćđšž]\)|-)\s*\S")
NUMBER_ITEM = re.compile(r"^(\d)\. ?\S")
DIVISION = re.compile(r"^(POGLAVLJE [IVX]+\b|[IVX]+( - |\. ))")
ANCHOR = re.compile(r"^(\d{3,4}) (\d\.\d+\.[\d.]*\d\.?)(?= |$)")
TEXT_LINE = re.compile(r"^(Indikacije:|Pomagalo propisuje|- |[a-f]\) |Ne mogu se|Osiguranoj osobi može)")


def join(line: str, text: str) -> str:
    return line + text if re.search(r"[^\W\d_]-$", line) else f"{line} {text}"


def titles(blocks: list[str], place: dict) -> None:
    for text in blocks:
        if DIVISION.match(text):
            place.clear()
            place["part"] = text
        elif text.isupper() and "part" in place and DIVISION.fullmatch(place["part"] + " "):
            place["part"] += " " + text
        elif text.isupper() and not place:   # 6/08 prints the first division without its number
            place["part"] = text
        else:
            place["section"] = text


def assemble(rows: list, indented: bool = True, emphasis: tuple = ()) -> list[dict]:
    """emphasis: the start of a bold line that belongs to a paragraph, not to a title."""
    edges: dict = {}
    for r in rows:
        if not r.bold:
            key = (r.page, r.x0 > 290)
            edges[key] = min(edges.get(key, 999), r.label_x if r.label else r.x0)
    articles: list[dict] = []
    place: dict = {}
    blocks: list[str] = []
    state, previous = "titles", None
    for r in rows:
        text = re.sub(r"^(\(\d{1,2}\))(?=\w)", r"\1 ", " ".join(r.full.split()))
        if m := ARTICLE.match(text):
            titles(blocks, place)
            blocks = []
            articles.append({"article": f"čl. {m[1]}", **place, "lines": []})
            state = "heading"
            continue
        if state == "heading" and text.startswith("(") and not re.match(r"\(\d", text) or state == "title goes on":
            a = articles[-1]
            a["heading"] = f"{a['heading']} {text}" if "heading" in a else text
            state = "body" if text.endswith(")") else "title goes on"
            continue
        if r.bold and not text.startswith(emphasis or ("\0",)):
            near = state == "titles" and previous is not None and previous.page == r.page and 0 < previous.y - r.y < 13
            if near and not DIVISION.match(text):
                blocks[-1] = join(blocks[-1], text)
            else:
                blocks.append(text)
            state, previous = "titles", r
            continue
        state = "body"
        lines = articles[-1]["lines"]
        x = r.label_x if r.label else r.x0
        offset = x - edges[(r.page, r.x0 > 290)]
        number = NUMBER_ITEM.match(text)
        last = max((int(m[1]) for s in lines if (m := re.match(r"\n(\d)\. ", s))), default=0)
        if not lines:
            lines.append(text)
        elif offset > 1 and ITEM.match(text) or number and offset > 8 and int(number[1]) == last + 1:
            lines.append("\n" + text)
        elif 10 < offset < 18 if indented else re.match(r"\(\d\) ", text) and offset < 2:
            lines.append(text)
        else:
            lines[-1] = join(lines[-1], text)
    for a in articles:
        a["paragraphs"] = "\x00".join(a.pop("lines")).replace("\x00\n", "\n").split("\x00")
    return articles


def cut(rows: list, title: str, drop: tuple = (), first: str = "") -> list:
    """From the first division or article after the act's title to its signature, without the rows of other text on the page.

    drop: (page, right column?, y): the rows above y in that column belong to the issue's contents or to another act."""
    rows = [r for r in rows if not any(r.page == p and (r.x0 > 290) == right and r.y > y for p, right, y in drop)]
    i = next(k for k, r in enumerate(rows) if r.text.startswith(title))
    i = next(k for k in range(i + 1, len(rows)) if (rows[k].text.startswith(first) if first else
             ARTICLE.match(rows[k].text) or DIVISION.match(rows[k].text + " ")))
    j = next(k for k in range(i, len(rows)) if re.match(r"(Bosna (i )?Hercegovina|Bosna i|Predsjednik Upravnog vijeća)\s*$", rows[k].full))
    return rows[i:j]


def transcribed(text: str) -> list[dict]:
    """One line per title, paragraph or item; '(N)' starts a paragraph, any other line goes on in the paragraph as a new line."""
    articles: list[dict] = []
    place: dict = {}
    for line in text.split("\n"):
        if not line or line.startswith(("#", "===")):
            continue
        line = re.sub(r"^(\(\d\)|[a-z]\)|-)(?=\w)", r"\1 ", line)
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1]}", **place, "paragraphs": []})
        elif DIVISION.match(line):
            titles([line], place)
        elif not articles[-1]["paragraphs"] and re.match(r"\( ?[^\W\d]", line):
            articles[-1]["heading"] = line
        elif not articles[-1]["paragraphs"] or re.match(r"\(\d\) ", line):
            articles[-1]["paragraphs"].append(line)
        else:
            articles[-1]["paragraphs"][-1] += "\n" + line
    return articles


def cells(rows: list, pieces: dict) -> str:
    """One device of the list: ID | Podgrupa | Naziv | Šifra | Rok | Sudjelovanje, each cell read down its column."""
    page, left = rows[0].page, rows[0].x0
    here = [r for r in rows if r.page == page]
    columns: list[list] = [[], [], [], [], []]
    for p in pieces[page]:
        if p.text.strip() and any(abs(p.y - r.y) <= 5.5 and r.x0 - 1 <= p.x0 <= r.x1 + 1 for r in here):
            columns[sum(p.x0 - left >= x for x in (75, 275, 327, 385))].append(p)
    out = []
    for column in columns:
        lines: list[list] = []
        for p in sorted(column, key=lambda p: -p.y):
            if lines and lines[-1][0].y - p.y < 3:
                lines[-1].append(p)
            else:
                lines.append([p])
        words = []
        for line in lines:
            line.sort(key=lambda p: p.x0)
            words.append("".join((" " if k and p.x0 - line[k - 1].x1 > 1.2 else "") + p.text for k, p in enumerate(line)))
        out.append(" ".join(" ".join(words).split()))
    for r in rows:   # a name that goes on at the head of the next page
        if r.page != page:
            out[1] = f"{out[1]} {r.text}"
    first = ANCHOR.match(rows[0].text)
    if out[0].split() != list(first.groups()) or not all(out[1:]):
        raise SystemExit(f"list p.{page}: {out}")
    return " | ".join([*first.groups(), *out[1:]])


def device_list(raw: bytes, first: str, last: str) -> list[str]:
    """The paragraphs of the list of devices: a group's title, or the devices with the indications that follow them."""
    rows = zzh_gazette.rows(raw)
    i = next(k for k, r in enumerate(rows) if r.bold and r.text == first)
    j = next(k for k in range(i, len(rows)) if rows[k].bold and rows[k].text == last)
    rows = [r for r in rows[i:j] if r.x0 < 560 and not (r.page == rows[i].page and r.bold and r.text.isdigit())]
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, False)
    pieces = {n: interpreter.page(reader.pages[n - 1]) for n in range(rows[0].page, rows[-1].page + 1)}
    head = next(k for k, r in enumerate(rows) if r.text.startswith("ID Podgrupa"))
    k = head + 1
    while rows[k].x0 > 340:   # the head's other cells
        k += 1
    out = [rows[0].text + " " + " ".join(r.text for r in rows[1:3]), rows[3].text,
           "ID | Podgrupa | Naziv pomagala | Šifra pomagala | Rok u mjesecima | Sudjelovanje Zavoda u KM"]
    state = "title"
    while k < len(rows):
        r = rows[k]
        if r.bold:
            out.append(r.text)
            state, k = "title", k + 1
            continue
        if ANCHOR.match(r.text):
            n = k + 1
            while n < len(rows) and not (rows[n].bold or ANCHOR.match(rows[n].text) or rows[n].text.startswith("Indikacije:")):
                n += 1
            line = cells(rows[k:n], pieces)
            out[-1:] = [f"{out[-1]}\n{line}"] if state == "devices" else [out[-1], line]
            state, k = "devices", n
            continue
        text = " ".join(r.full.split())
        out[-1] = f"{out[-1]}\n{text}" if TEXT_LINE.match(text) or out[-1].endswith("Indikacije:") else join(out[-1], text)
        state, k = "text", k + 1
    return out
