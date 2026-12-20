#!/usr/bin/env python3
"""The Government of FBiH's old register of laws, as published in Službene novine FBiH (MH-291).

  fbih_register.py list YEAR [--match REGEX]     the laws of a year: gazette number, title, page URL
  fbih_register.py text URL_OR_FILE              a law's page as lines (one per paragraph or line break),
                                                 for gazette_diff.py

https://fbihvlada.gov.ba/bosanski/zakoni/YYYY/zakoni%20registar%20YYYY.htm ("Hronološki registar zakona objavljenih
u Službenim novinama FBiH u YYYY. godini") lists the laws of each issue under the issue's heading ("Službene novine
Federacije BiH", broj 40/10 /14.7.2010./) and links each to an HTML page with its text in Bosnian and in Croatian
("(bosanski jezik)", "(hrvatski jezik)"), under /bosanski/zakoni/YYYY/zakoni/. The pages are windows-1250. They are
the Government's copies of the texts as published, not gazette pages. The newer register (/bs/zakoni, 2019 on) is
another site; corpus/SOURCES.md lists both. Python 3 standard library only.
"""
import argparse
import html
import re
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import TextExtractor, download, normalise  # noqa: E402

BASE = "https://fbihvlada.gov.ba/bosanski/zakoni/"
ISSUE = re.compile(r"Službene\s+novine\s+Federacije\s+BiH\W*,?\s*broj\s+(\d+/\d+)")


def register_url(year: int) -> str:
    return f"{BASE}{year}/zakoni%20registar%20{year}.htm"


def decode(raw: bytes) -> str:
    m = re.search(rb"charset=([\w-]+)", raw[:2000])
    if m:
        return raw.decode(m.group(1).decode(), errors="replace")
    try:   # the new register's pages (/bs/…, MH-117) are UTF-8 and declare it only after the first 2000 bytes
        return raw.decode("utf-8")
    except UnicodeDecodeError:
        return raw.decode("windows-1250", errors="replace")


def laws(year: int) -> list[tuple[str, str, str]]:
    """(gazette number, title, page URL) for each law the year's register links, in register order."""
    raw, _, _ = download(register_url(year))
    page = decode(raw)
    out, issue = [], ""
    for m in re.finditer(r"(?is)<a[^>]+href=\"([^\"]+)\"[^>]*>(.*?)</a>|" + ISSUE.pattern, html.unescape(page)):
        if m.group(3):
            issue = m.group(3)
            continue
        title = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", m.group(2)))).strip()
        out.append((issue, title, urllib.parse.urljoin(register_url(year), m.group(1).split("#")[0])))
    return out


class PageText(TextExtractor):
    """As fetch_act's extractor, but a newline in the HTML source is a space: these pages wrap their source lines."""

    def handle_data(self, data):
        super().handle_data(re.sub(r"\s*[\r\n]+\s*", " ", data))


def text_lines(raw: bytes) -> list[str]:
    extractor = PageText()
    extractor.feed(decode(raw))
    return normalise("".join(extractor.parts))


ITEM = re.compile(r"^(\d{1,2}\)|[a-z]{1,3}\)|-|–|•)\s")   # "aa) …", "bbb) …": FBiH Zakon o bankama čl. 2 (MH-117)


def unwrap(lines: list[str], numbers: bool = True, keep: tuple[str, ...] = ()) -> tuple[list[str], list[str]]:
    """Joins the lines a page breaks inside a sentence (<br> where the gazette wraps a line): a line that starts
    with a small letter, or with a number ("41. ovog zakona", "2.500,00 KM") after a line that ends with no
    punctuation (after "…nedopustiv," a line "4. u drugim slučajevima" is the next item). Not a line that starts as a
    list item ("1) ", "a) ", a dash or bullet). numbers=False joins only lines that start with a small letter: in a
    list numbered "1." whose items end "… i" (Zakon o koncesijama 40/02, čl. 3, 6, 29) a number starts the next item.
    keep: lines that start so are never joined to the line before (a section title "1. Pripadnost …" under a part
    title, items "a. Općine …"; FBiH Zakon o pripadnosti javnih prihoda, MH-695).
    Returns the lines and the joins made, for meta.json notes."""
    out: list[str] = []
    joins = []
    for line in lines:
        if out and not ITEM.match(line) and not line.startswith(keep) and (re.match(r"[a-zčćžšđ]", line) or (
                numbers and re.match(r"\d", line) and not re.search(r"[.:;!?,]$", out[-1]))):
            joins.append(f"{out[-1][-25:]!r} / {line[:25]!r}")
            out[-1] = out[-1] + " " + line
        else:
            out.append(line)
    return out, joins


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    p_list = sub.add_parser("list")
    p_list.add_argument("year", type=int)
    p_list.add_argument("--match", help="regular expression on the title (case-insensitive)")
    p_text = sub.add_parser("text")
    p_text.add_argument("source")
    args = parser.parse_args()
    if args.command == "list":
        for issue, title, url in laws(args.year):
            if not args.match or re.search(args.match, title, re.I):
                print(f"{issue}\t{title}\t{url}")
    else:
        raw = Path(args.source).read_bytes() if Path(args.source).exists() else download(args.source)[0]
        print("\n".join(text_lines(raw)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
