#!/usr/bin/env python3
"""Assembles the acts of zzh_social_protection.py from the rows of zzh_gazette.rows (MH-3052).

Two layouts. The law 16/01 numbers no paragraph: a line further in than its column's edge starts a paragraph or an item, a line at
the edge or at an item's hanging edge goes on (`indented`). The acts from 2020 on number their paragraphs '(1)' when an article has
more than one: '(N)' starts a paragraph when N is the next number and the line before does not end in a citation, other labels start
an item, and every other line goes on (`numbered`). `tails` names the lines that start a new line of the paragraph all the same.
"""
import re

import zzh_gazette

ARTICLE = re.compile(r"^Članak (\d+)\s*\.?$")
CITED = re.compile(r"(?i)\b(stav\w*|st\.|član\w*|točk\w*|i|ili|odnosno|od|do)$")
PARAGRAPH = re.compile(r"^\((\d{1,2})\)\s*(\S.*)$")
ITEM = re.compile(r"^([a-zčćđšž]\)|\d{1,2}\)|\d{1,2}\.|-)\s*(\S.*)$")
ROMAN = re.compile(r"^(I|II|III|IV|V|VI|VII|VIII)\. [A-ZČĆĐŠŽ ,-]{5,}$")
COMPOUND = re.compile(r"(?i)\b(žen[aeiou]|kulturno|braniteljsko|gradskog|socijalno|dijagnostičko|promatračko|arhitektonsko)-$")
SECTION_LEVEL = ((r"\d\.\d\. ", 1), (r"\d\. [a-f]\. ", 1), (r"\d\. ", 0), (r"[a-f]\) \d\. ", 2), (r"[a-f]\) ", 1))


def merged(rows: list) -> list:
    """Rows of one baseline that the page draws in two pieces, the item's first word before its label."""
    out: list = []
    for r in rows:
        p = out[-1] if out else None
        m = ITEM.match(r.full)
        if p is not None and p.page == r.page and abs(p.y - r.y) < 1 and abs(p.x0 - r.x0) < 60 and m and not p.label:
            r.label, r.text = "", f"{m[1]} {p.text} {m[2]}".replace(" ,", ",")
            out[-1] = r
            continue
        out.append(r)
    return out


def join(line: str, text: str, log: list) -> str:
    if re.search(r"[^\W\d_]-$", line) and re.match(r"[^\W\d_]", text) and (text[0].islower() or line[-2].isupper()):
        word = line.split()[-1] + text.split()[0]
        if COMPOUND.search(line):
            log.append(f"kept {word}")
            return line + text
        log.append(f"joined {word}")
        return line[:-1] + text
    return f"{line} {text}"


def cut(rows: list, title: str, first: str) -> list:
    """From the first division or article after the act's title to its signature.

    Pages whose content stream draws the right column first are put in reading order (the rows' order is kept inside a column)."""
    rows = sorted(rows, key=lambda r: (r.page, r.x0 > 290, -round(r.y))) if title.startswith("O UTVRĐIVANJU") else rows
    i = next(i for i, r in enumerate(rows) if r.bold and r.text.startswith(title))
    i = next(k for k in range(i, len(rows)) if rows[k].text.startswith(first))
    j = next(k for k in range(i, len(rows)) if rows[k].text.startswith("Bosna i Hercegovina") and not rows[k].label
             and (rows[k + 1].text.upper().startswith(("FEDERACIJA", "ŽUPANIJA"))))
    return rows[i:j]


def assemble(rows: list, indented: bool = False, tails: tuple = (), log: "list | None" = None) -> list[dict]:
    log = [] if log is None else log
    articles: list[dict] = []
    part, section, state = ["", ""], ["", "", ""], "body"
    edges: dict = {}
    for r in rows:
        key = (r.page, r.x0 > 290)
        edges[key] = min(edges.get(key, 999), r.x0)
    previous = None
    for r in merged(rows):
        text = re.sub(r"^(\(\d{1,2}\))(?=\w)", r"\1 ", " ".join(r.full.split()))
        lines = articles[-1]["lines"] if articles else []
        if m := ARTICLE.match(text):
            a = {"article": f"čl. {m[1]}"}
            if any(part):
                a["part"] = " / ".join(x for x in part if x)
            if any(section):
                a["section"] = " / ".join(x for x in section if x)
            articles.append({**a, "lines": []})
            state, previous = "body" if indented else "article", None
            continue
        if state == "article" and r.bold:
            articles[-1]["heading"] = text
            state = "body" if text.endswith(")") else "heading"
            continue
        if state == "heading":
            articles[-1]["heading"] = join(articles[-1]["heading"], text, log)
            state = "body" if text.endswith(")") else "heading"
            continue
        level = None
        if indented:
            if r.bold or r.italic:
                level = next((("s", n) for p, n in SECTION_LEVEL if re.match(p, text)), None)
            elif ROMAN.match(text) and not text.startswith("II., III."):
                level = ("p", 0)
        elif re.match(r"DIO \S+ [-–] ", text):
            level = ("p", 0)
        elif text.startswith("POGLAVLJE "):
            level = ("p", 1)
        elif text.startswith("Odjeljak "):
            level = ("s", 0)
        if level:
            where = part if level[0] == "p" else section
            for k in range(level[1], len(where)):
                where[k] = ""
            where[level[1]] = text
            if level[0] == "p":
                section = [""] * 3
            state = level
            continue
        if isinstance(state, tuple):   # a title set in more than one line
            where = part if state[0] == "p" else section
            where[state[1]] = join(where[state[1]], text, log)
            continue
        state = "body"
        item = ITEM.match(text)
        if indented:
            edge = edges[(r.page, r.x0 > 290)]
            offset = r.x0 - edge
            ended = previous is not None and re.search(r"[.:]$", previous.text)
            flush = offset < 5 and ended and previous.x1 < edge + 200 and text[0].isupper()
            if not lines or offset < 5 and not flush or 18 < offset:
                new = "" if lines else "P"
            else:
                new = "I" if item else "P"
        else:
            last = max((int(PARAGRAPH.match(x)[1]) for x in lines if PARAGRAPH.match(x)), default=0)
            m = PARAGRAPH.match(text)
            cited = bool(lines) and CITED.search(lines[-1])
            if not lines or m and int(m[1]) == last + 1 and not cited:
                new = "P"
            elif text.startswith(tails) if tails else False:
                new = "I"
            else:
                new = "I" if item and not re.match(r"\d", text) and not cited else ""
        previous = r
        if new == "P":
            lines.append(text)
        elif new == "I":
            lines.append("\n" + text)
        else:
            lines[-1] = join(lines[-1], text, log)
    for a in articles:
        a["paragraphs"] = "\x00".join(a.pop("lines")).replace("\x00\n", "\n").split("\x00")
    return articles


def read(raw: bytes, title: str, first: str, **options) -> list[dict]:
    return assemble(cut(zzh_gazette.rows(raw), title, first), **options)
