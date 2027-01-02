"""From the items of tk_standards_reader.py to paragraphs and articles (MH-3201; used by tk_standards.py)."""
import re
from collections import Counter

from tk_standards_reader import ARTICLE, LABEL, Item

END = re.compile(r"^(Б\s?О\s?С\s?Н\s?А И|Б о с н а|B\s?O\s?S\s?N\s?A I|B o s n a|Босна и Херц|Bosna i Herc|-\s?Ф|-\s?F|Federacija Bosne|Федерација Босне)", re.I)
TITLE = re.compile(r"^[IVXL]+ [–-] [А-ЯЉЊЂЋЏ]{4,}( [А-ЯЉЊЂЋЏ]+)+$")     # a division title printed without bold
DIVISION = re.compile(r"^([IVXL]+|ДИО|ПОГЛАВЉЕ|DIO)\b")
SUBDIVISION = re.compile(r"^(ПОГЛАВЉЕ|[IVXL]+\s?-\s?\d)")
NUMBER = re.compile(r"^(\d\.\d+(?:\.\d+)?)\. ?[А-ЯЉЊЂЋЏ]")
NUMBERED = re.compile(r"^\((\d+[a-zа-ш]?)\)")
TAIL = re.compile(r"[^\W\d_]+-$")
HEAD = re.compile(r"^[^\W\d_]+")


class Hyphens:
    """Hyphens at line ends: kept in a compound (the words in `keep`), undone in a divided word (`divided`); both lists are complete,
    so an unlisted one stops the run."""

    def __init__(self, keep, divided):
        self.keep, self.divided, self.used, self.open = set(keep), set(divided), Counter(), Counter()

    def join(self, a: str, b: str) -> str:
        tail, head = TAIL.search(a), HEAD.match(b)
        if tail and head:
            pair = tail[0] + head[0]
            self.used[pair] += 1
            if pair in self.divided:
                return a[:-1] + b
            if pair not in self.keep:
                self.open[pair] += 1
            return a + b
        if a.endswith("/"):
            return a + b
        return a + " " + b

    def cell(self, text: str) -> str:
        """The cells of a table are joined by the table reader: a hyphen and a letter there may be a line end."""
        for pair in self.divided:
            if pair in text:
                self.used[pair] += 1
                text = text.replace(pair, pair.replace("-", "", 1))
        return text


def act_items(items: list[Item], start: str, number: int) -> list[Item]:
    """From the first 'Član 1.' after the title line `start` to the signature."""
    first = next(i for i, item in enumerate(items) if re.search(start, item.text))
    first = next(i for i in range(first, len(items)) if (m := ARTICLE.match(items[i].text)) and m[2] == str(number))
    last = next((i for i in range(first, len(items)) if END.match(items[i].text)), None)
    if last is None:
        raise SystemExit(f"{start}: no end")
    return items[first:last]


def paragraphs(items: list[Item], hyphens: Hyphens, breaks=(), joins=()) -> list[tuple[str, str]]:
    """(kind, text): kind 'article', 'bold', 'row', 'text'. breaks: lines at the column's edge that start a paragraph; joins: indented
    lines that go on the one before (both read on the page, each used once)."""
    out: list[list[str]] = []
    breaks, joins = list(breaks), list(joins)
    for item in items:
        text = item.text
        kind = "row" if item.row else "article" if ARTICLE.match(text) and item.centred else "bold" if item.bold or TITLE.match(text) else "text"
        if kind == "row":
            listed = text.startswith("а) ") and " | " not in text     # a whole list set in one ruled cell (12/22 čl. 42)
            out += [["row", hyphens.cell(t)] for t in (re.split(r" (?=[а-яј]\) )", text) if listed else [text])]
            continue
        previous = out[-1] if out else ["article", ""]
        if previous[1].startswith("(") and ")" not in previous[1] and len(out) > 1 and out[-2][0] == "article":
            previous[1] = hyphens.join(previous[1], text)      # an article's title over two lines
            continue
        new = item.indent > 5
        if (hit := next((b for b in breaks if text.startswith(b)), None)) is not None:
            new = True
            breaks.remove(hit)
        elif (hit := next((b for b in joins if text.startswith(b)), None)) is not None:
            new = False
            joins.remove(hit)
        elif kind == "bold" and previous[0] == "bold":
            new = bool(DIVISION.match(text) or text.startswith("(") and not previous[1].startswith("(") or previous[1].endswith(")") and previous[1].startswith("("))
        if kind == "article" or previous[0] in ("article", "row") or kind != previous[0] and (kind == "bold" or new or previous[0] == "bold") or new:
            out.append([kind, text])
        else:
            previous[1] = hyphens.join(previous[1], text)
    if breaks or joins:
        raise SystemExit(f"not found: {breaks} {joins}")
    return [(k, " ".join(t.split())) for k, t in out]


def articles(paras: list[tuple[str, str]], first: str = "") -> list[dict]:
    """The articles with their titles. A bold paragraph after an article's text is a division title if it opens like one, else text."""
    out: list[dict] = []
    fresh = False     # between an article's number and the next division title
    titles: dict[str, str] = {"top": first} if first else {}
    for kind, text in paras:
        if kind == "article":
            m = ARTICLE.match(text)
            out.append({"article": f"čl. {m[2]}{m[3]}", "paragraphs": []})
            if titles:
                out[-1] = {"article": out[-1]["article"], "part": " / ".join(titles.values()), "paragraphs": []}
            fresh = True
            continue
        article = out[-1]
        if kind == "bold" and text.startswith("(") and text.endswith(")") and not article["paragraphs"]:
            article["heading"] = text
            continue
        if kind == "bold" and DIVISION.match(text):
            fresh = False
            if SUBDIVISION.match(text):
                titles["sub"] = text
            else:
                titles = {"top": text}
            continue
        if titles and not fresh:     # a title that goes on in plain capitals
            titles[list(titles)[-1]] += " " + text
            continue
        entry = article["paragraphs"]
        if NUMBERED.match(text) or not entry:
            entry.append(text)
        elif kind == "row" or LABEL.match(text) or NUMBERED.match(entry[0]) or kind == "bold":
            entry[-1] += "\n" + text
        else:
            entry.append(text)
    for a in out:
        a.update({k: a.pop(k) for k in ("heading", "paragraphs") if k in a})
    return out


def annex(items: list[Item], start: str, end: str, hyphens: Hyphens, breaks: str) -> list[dict]:
    """An annex after the signature: one entry for each numbered title ('1.2.3. …'), its paragraphs and table rows one each. A line
    that matches `breaks` starts a paragraph."""
    first = next(i for i, item in enumerate(items) if re.search(start, item.text))
    last = next(i for i in range(first, len(items)) if re.match(end, items[i].text))
    out: list[dict] = []
    part, section, run = "", "", []

    def close():
        for kind, text in paragraphs(run, hyphens, [r.text for r in run if not r.row and not r.bold and re.match(breaks, r.text) and r.indent <= 5]):
            out[-1]["paragraphs"].append(text)
        run.clear()
    title = None
    for item in items[first:last]:
        m = NUMBER.match(item.text) if item.bold and not item.row else None
        if m:
            if out:
                close()
            title = {"article": f"Prilog {m[1]}", "part": part, "section": "", "heading": item.text, "paragraphs": []}
            out.append(title)
            if m[1].count(".") == 1:
                section = item.text
            title["section"] = section
        elif title is None:
            part = f"{part} {item.text}".strip()
        elif item.bold and not item.row and not run and item.text.isupper() and item.indent > 20 and item.text not in ("ПРОСТОР", "ОПРЕМА"):
            title["heading"] += " " + item.text
        else:
            run.append(item)
    close()
    return [e for e in out if e["paragraphs"]]
