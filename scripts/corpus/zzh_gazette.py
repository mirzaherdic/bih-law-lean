#!/usr/bin/env python3
"""Reads the pages of Narodne novine Županije Zapadnohercegovačke (the gazette of Zapadnohercegovački kanton) that
have a text layer, as lines of an act (MH-215).

  zzh_gazette.py FILE.pdf [--raw]       print the act lines (--raw: page lines with position, font and label flag)

The issues are set in two columns of Times New Roman (article headings, article titles and division titles bold,
'Odjeljak' titles italic). Paragraph and list labels hang in the margin ('1) Policijski …', '1. pozivanje …',
'– raspoloživosti …') and the content stream draws them after the first line of their paragraph, so pdf_text.py's
lines put them at the start of the next line. This module reads the glyphs with pdf_text.PageReader and its line
step (to_lines), then puts each label back in front of the line it stands beside (same baseline, left of it); a
dash label drawn as two hyphens ('--') is read as one '-'. The running header (masthead and page line, above
y = 760 pt) is dropped.

An act's lines are then assembled from the cut that starts at its title and ends before its signature ('Broj:'):

  * a bold line 'Članak N.' starts an article; the bold lines right under it are its title (heading);
  * other bold lines between articles are division titles ('DIO PRVI' / 'UVODNE ODREDBE', 'POGLAVLJE I.' /
    'OPĆE ODREDBE'), italic lines section titles ('Odjeljak 1 - …');
  * a label line 'N)' at the column's left edge starts a numbered paragraph; other labels ('1.', 'a)', '-', or 'N)'
    further in) start a list item, a new line of the paragraph;
  * a line without a label continues the paragraph, unless the line before ends a sentence (. : ;) and stops short of
    the column's right edge, or a blank line separates them, and this one starts further in than the column's edge:
    then it starts an unnumbered paragraph (first-line indent). Every such decision is listed (paragraph_breaks) so that it can be read.

Lines are joined with a space; a hyphen at the end of a line before a lower-case letter is dropped unless the word is
listed as a compound (the act's own words decide; joins() records every one).
"""
import io
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
import pypdf  # noqa: E402

LABEL = re.compile(r"^(\(\d{1,2}\)|\d{1,2}\)|\d{1,2}\.|[a-zčćšžđ]\)|--|-|–)$")
PARAGRAPH_LABEL = re.compile(r"^\(?\d{1,2}\)$")
HEADER_Y = 760.0
ARTICLE = re.compile(r"^Član(?:ak)?\s*(\d+)\s*\.?\s*([a-z]?)\s*\.?\*?$")


@dataclass
class Row:
    page: int
    x0: float
    x1: float
    y: float
    font: str
    text: str
    label: str = ""      # the hanging label put back in front of the text, if any
    label_x: float = 0.0

    @property
    def bold(self) -> bool:
        return "Bold" in self.font

    @property
    def italic(self) -> bool:
        return "Italic" in self.font

    @property
    def full(self) -> str:
        return f"{self.label} {self.text}" if self.label else self.text


def rows(raw: bytes, skip_white: bool = False) -> list[Row]:
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, skip_white)
    out: list[Row] = []
    for number, page in enumerate(reader.pages, 1):
        merged: list[Row] = []
        for line in pdf_text.to_lines(interpreter.page(page)):
            if line.y > HEADER_Y:
                continue
            text = line.text
            previous = merged[-1] if merged else None
            if (previous is not None and LABEL.match(text) and not previous.label and abs(line.y - previous.y) < 1
                    and line.x1 <= previous.x0 + 1):
                previous.label = "-" if text in ("--", "–") else text
                previous.label_x = line.x0
                continue
            merged.append(Row(number, line.x0, line.x1, line.y, line.font_start, text))
        out.extend(merged)
    for row in out:   # a label printed inline ('1. pozivanje', '- javnom …'): split it off as a label too
        if not row.label:
            m = (re.match(r"^(\(\d{1,2}\)|\d{1,2}\)|[a-zčćšžđ]\)|-|–)\s+(\S.*)$", row.text)
                 or re.match(r"^(\d{1,2}\))([^\W\d_].*)$", row.text))   # '10)redovito' (12/03 čl. 26)
            if m and not row.bold:
                row.label, row.label_x, row.text = ("-" if m.group(1) == "–" else m.group(1)), row.x0, m.group(2)
    return out


def column_edges(all_rows: list[Row]) -> dict[tuple[int, int], tuple[float, float]]:
    """Left and right edge of the text of each column of each page (column 0: left of the page's middle)."""
    edges: dict[tuple[int, int], list[float]] = {}
    for r in all_rows:
        if r.bold or r.italic:
            continue
        key = (r.page, 0 if (r.label_x or r.x0) < 290 else 1)
        lo = r.label_x if r.label else r.x0
        e = edges.setdefault(key, [lo, r.x1])
        e[0], e[1] = min(e[0], lo), max(e[1], r.x1)
    return {k: (v[0], v[1]) for k, v in edges.items()}


@dataclass
class Assembly:
    articles: list[dict] = field(default_factory=list)
    breaks: list[str] = field(default_factory=list)         # unnumbered paragraph breaks decided by indent
    hyphens: list[str] = field(default_factory=list)        # line-end hyphens: joined or kept
    preamble: list[str] = field(default_factory=list)       # rows before the first division or article


def join_text(line: str, text: str, compounds: tuple[str, ...], log: list[str]) -> str:
    if re.search(r"[^\W\d_]-$", line) and text[:1].islower():
        word = re.search(r"(\w+)-$", line).group(1) + "-" + re.match(r"\w+", text).group(0)
        if word in compounds:
            log.append(f"kept {word}")
            return line + text
        log.append(f"joined {word}")
        return line[:-1] + text
    return line + " " + text


DIVISION_LEVEL = ((r"DIO\b", 0), (r"POGLAVLJE\b", 1), (r"Odjeljak\b", "section"))


def build(cut: list[Row], edges, compounds: tuple[str, ...] = (), keep_breaks: tuple[str, ...] = (),
          no_breaks: tuple[str, ...] = (), levels=DIVISION_LEVEL) -> Assembly:
    """The act's articles (corpus/README.md: article, part, section, heading, paragraphs).

    keep_breaks / no_breaks: the opening words of a line that does / does not start an unnumbered paragraph where the
    indent rule decides wrongly (read on the page)."""
    out = Assembly()
    divisions: list[str] = ["", ""]
    section = ""
    article: dict | None = None
    lines: list[str] = []          # the article's lines (paragraphs and items) being built
    state = "title"                # title | divisions | heading | body
    pending_titles: list[tuple[str, str]] = []   # (kind, text) of division/section titles before the next article
    numbered = False
    prev: Row | None = None

    def close_article():
        nonlocal lines
        if article is not None:
            article["paragraphs"] = paragraphs(lines)
            out.articles.append(article)
        lines = []

    def apply_titles():
        nonlocal section
        for kind, text in pending_titles:
            if kind == "section":
                section = text
                continue
            level = kind
            divisions[level] = text
            for k in range(level + 1, len(divisions)):  # noqa: B007
                divisions[k] = ""
            section = ""
        pending_titles.clear()

    for r in cut:
        text = r.text.strip()
        left, right = edges.get((r.page, 0 if (r.label_x or r.x0) < 290 else 1), (r.x0, r.x1))
        m = ARTICLE.match(text) if r.bold else None
        if m:
            close_article()
            apply_titles()
            article = {"article": f"čl. {m.group(1)}{m.group(2)}"}
            part = " / ".join(d for d in divisions if d)
            if part:
                article["part"] = part
            if section:
                article["section"] = section
            state, numbered, prev = "heading", False, None
            continue
        if r.bold or r.italic:
            if state == "heading":
                article["heading"] = join_text(article["heading"], text, compounds, out.hyphens) \
                    if "heading" in article else text
                continue
            if state == "title":
                out.preamble.append(text)
                if not any(re.match(k, text) for k, _ in levels) and not r.italic:
                    continue
            kind = "section" if r.italic else next((lvl for k, lvl in levels if re.match(k, text)), None)
            if kind is None and pending_titles and prev is None:
                k0, t0 = pending_titles[-1]
                pending_titles[-1] = (k0, join_text(t0, text, compounds, out.hyphens) if k0 == "section"
                                      else t0 + " " + text)
            elif kind is None:
                raise SystemExit(f"p.{r.page}: bold line outside a heading or division: {text!r}")
            elif kind == "section" and pending_titles and pending_titles[-1][0] == "section" and prev is None:
                pending_titles[-1] = ("section", join_text(pending_titles[-1][1], text, compounds, out.hyphens))
            else:
                pending_titles.append((kind, text))
            state = "divisions" if state != "title" or kind is not None else state
            if state == "title":
                state = "divisions"
            prev = None
            continue
        if state == "title":
            out.preamble.append(text)
            continue
        if state == "divisions" and article is None:
            raise SystemExit(f"p.{r.page}: text before the first article: {text!r}")
        state = "body"
        if r.label:
            numbered = bool(PARAGRAPH_LABEL.match(r.label) and abs(r.label_x - left) < 4) or numbered
            kind = "P" if PARAGRAPH_LABEL.match(r.label) and abs(r.label_x - left) < 4 else "I"
            last_p = next((t for k, t in reversed(lines) if k == "P"), None)
            if kind == "P" and last_p is not None and not LABEL.match(last_p.split(" ")[0]) \
                    and last_p.split("\n")[0].endswith(":"):
                kind = "I"   # 'Platne stavke i način obračuna su:' and its items '1)', '2)' at the column's edge
            lines.append([kind, f"{r.label} {text}"])
        elif prev is None:
            lines.append(["P", text])
            numbered = False
        else:
            ended = re.search(r"[.:;]$", prev.text) and prev.x1 < right - 15
            words = " ".join(text.split()[:5])
            gap = prev.page == r.page and abs(prev.x0 - r.x0) < 60 and prev.y - r.y > 18   # a blank line between
            starts = bool(ended or gap) and r.x0 > left + 8 and not any(text.startswith(n) for n in no_breaks)
            if any(text.startswith(k) for k in keep_breaks):
                starts = True
            if starts:
                lines.append(["P", text])
                numbered = False
                out.breaks.append(f"p.{r.page} {article['article']}: {words}")
            else:
                lines[-1][1] = join_text(lines[-1][1], text, compounds, out.hyphens)
        prev = r
    close_article()
    return out


def paragraphs(lines: list[list[str]]) -> list[str]:
    """Item lines joined to the paragraph before them by line breaks."""
    out: list[str] = []
    for kind, text in lines:
        if kind == "I" and out:
            out[-1] += "\n" + text
        else:
            out.append(text)
    return out


def cut_act(all_rows: list[Row], title_start: str, title_page: int | None = None) -> list[Row]:
    """The rows from the act's title ('ZAKON' followed by title_start on the next bold line) to the line before its
    signature block ('Bosna i Hercegovina' after the last article, or 'Broj:')."""
    start = None
    for i, r in enumerate(all_rows):
        if (r.bold and r.text.replace(" ", "") == "ZAKON" and i + 1 < len(all_rows)
                and all_rows[i + 1].text.startswith(title_start) and (title_page is None or r.page == title_page)):
            start = i
            break
    if start is None:
        raise SystemExit(f"title 'ZAKON / {title_start}' not found")
    for j in range(start + 1, len(all_rows)):
        t = all_rows[j].text
        if t.startswith("Bosna i Hercegovina") or re.match(r"^Broj\s*:", t):
            return all_rows[start:j]
    raise SystemExit("no signature after the act")


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--raw", action="store_true")
    args = parser.parse_args()
    all_rows = rows(Path(args.file).read_bytes())
    for r in all_rows:
        print(f"{r.page:3} {r.x0:6.1f} {r.x1:6.1f} {r.y:6.1f} {r.font[-6:]:>6} {r.label!r:>6} {r.text}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
