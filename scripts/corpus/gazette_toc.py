#!/usr/bin/env python3
"""Search the free tables of contents of gazettes on sluzbenilist.ba for act titles.

Used by the maintenance rounds (docs/roadmap.md, phase 6) to find amendments to ingested acts:
the act lists of every issue are free, even where the act texts need a subscription.

  gazette_toc.py --gazette fbih --from 2022 --to 2026 --match "UPRAVNOM POSTUPKU" --match "USTAV"
  gazette_toc.py --gazette bih --from 2008 --to 2026 --match "^ODLUK" --body "AGENCIJA ZA LIJEKOVE"

Prints one line per matching act: gazette, issue number, issue date, issuing body, title; then
the number of issues read per year, so a reader can see the scan was complete. An issue whose page
lists no act is checked in its free PDF edition: when the PDF says it has no official part
("ne sadrži službeni dio"), it is counted as such; otherwise it is reported as unchecked. Matching is
case-insensitive and ignores diacritics (č, ć, đ, š, ž). --body (MH-664) keeps only acts whose issuing body matches
too: the act lists name many bodies' decisions by a bare "ODLUKU", so their subject is not in the title. Issue pages
are cached in --cache (default: a temporary directory) so a second run with other patterns reads nothing again.

Gazettes: bih (Službeni glasnik BiH, level 1), fbih (Službene novine Federacije BiH, level 2),
ks (Službene novine Kantona Sarajevo, level 5; level 3 lists nothing, checked MH-226), mu (Službeni glasnik BiH –
Međunarodni ugovori, level 7, act lists from 1996, MH-244), rs (Službeni glasnik Republike Srpske: the issue list of
online.slglasnik.org's JSON API and each issue's free table of contents, /sr/propisi/<n>-<year>, from 1992; the
texts need a login; MH-116). RS titles are in Cyrillic: fold() transliterates them, so one Latin --match finds
both scripts. Python 3 standard library only.
"""
import argparse
import hashlib
import subprocess
import html
import json
import re
import sys
import tempfile
import time
import unicodedata
import urllib.error
import urllib.request
from pathlib import Path

BASE = "https://www.sluzbenilist.ba"
RS_BASE = "https://online.slglasnik.org"
LEVELS = {"bih": 1, "fbih": 2, "ks": 5, "mu": 7}
NAMES = {"bih": "Službeni glasnik BiH", "fbih": "Službene novine FBiH", "ks": "Službene novine KS",
         "mu": "Službeni glasnik BiH – Međunarodni ugovori", "rs": "Službeni glasnik RS"}
CYRILLIC = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                    ["a", "b", "v", "g", "d", "dj", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                     "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š",
                     "A", "B", "V", "G", "D", "Dj", "E", "Ž", "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P",
                     "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    """Serbian Cyrillic transliterated to Latin (Latin text unchanged)."""
    return "".join(CYRILLIC.get(c, c) for c in text)


def fold(text: str) -> str:
    text = latin(text).replace("đ", "dj").replace("Đ", "Dj")
    return "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c)).upper()


def pattern(text: str) -> re.Pattern:
    """A --match regular expression for fold()ed titles: diacritics removed, case ignored. Not upper-cased, which
    would turn escapes such as \\w, \\s, \\d into their negations (MH-68)."""
    text = text.replace("đ", "dj").replace("Đ", "Dj")
    bare = "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c))
    return re.compile(bare, re.IGNORECASE)


def fetch(url: str, cache: Path, suffix: str = ".html") -> Path:
    path = cache / (hashlib.sha1(url.encode()).hexdigest() + suffix)
    if path.exists():
        return path
    # The runner's connections drop for seconds at a time ("No route to host", MH-116): retry for about two minutes.
    for attempt in range(10):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (bih-law corpus maintenance)"})
            with urllib.request.urlopen(request, timeout=60) as response:
                data = response.read()
            break
        except OSError as error:
            if attempt == 9 or (isinstance(error, urllib.error.HTTPError) and error.code < 500):
                raise SystemExit(f"cannot read {url}: {error}")
            time.sleep(min(3 * (attempt + 1), 20))
    path.write_bytes(data)
    return path


def get(url: str, cache: Path) -> str:
    return fetch(url, cache).read_text(encoding="utf8", errors="replace")


def no_official_part(gazette: str, year: int, label: str, cache: Path) -> bool:
    """True when the issue's free PDF edition says it has no official part."""
    number = label.lstrip("0") or "0"
    if not number.isdigit():
        return False
    path = fetch(f"{BASE}/page/PdfDownload?BrojIzdanja={number}&NivoIzdavanja_FK={LEVELS[gazette]}&GodinaIzdanja={year}",
                 cache, ".pdf")
    if not path.read_bytes().startswith(b"%PDF"):
        return False
    text = subprocess.run([sys.executable, str(Path(__file__).with_name("pdf_text.py")), str(path)],
                          capture_output=True, text=True).stdout
    return bool(re.search(r"NE SADRZI SLUZBENI DIO", fold(text))) or "не садржи службени дио" in text.lower()


def issues(gazette: str, year: int, cache: Path) -> list[tuple[str, str]]:
    """(button label, issue path) for every issue of the year, as listed on the year page."""
    if gazette == "rs":
        listed = json.loads(get(f"{RS_BASE}/api/documents/category/{year}", cache))["data"]
        # The year's register ("Регистар 2016", slug "-2016-2016") is an index, not an issue.
        return [(item["title"], f"/sr/propisi/{item['slug']}") for item in reversed(listed)
                if item["title"].strip().isdigit()]
    page = get(f"{BASE}/Docs/Izdanja?godina={year}&nivoIzdavanja_FK={LEVELS[gazette]}", cache)
    return re.findall(r'onclick="Doc\(this\)"[^>]*>\s*([^<]*?)\s*</button>\s*<a href="(/page/i/[^"]+)"', page)


def rs_acts(path: str, cache: Path) -> tuple[str, list[tuple[str, str]]]:
    """Službeni glasnik RS: the table of contents of the issue page's first language tab (Serbian), one line per act
    after a line in capitals naming the issuing body. Corrections ('Исправка …') are listed at the end with no heading
    of their own, so they carry the last body named, which did not issue them."""
    page = get(RS_BASE + path, cache)
    number = re.search(r"<title>[^<]*?(\d+/\d{4})\s*</title>", page)
    date = re.search(r"\d{1,2}\. [^\W\d]+ \d{4}\.", page)
    pane = re.search(r'id="sr"[^>]*>(.*?)(?:<div class="tab-pane|$)', page, flags=re.S)
    text = re.sub(r"<br\s*/?>", "\n", pane.group(1) if pane else "")
    text = html.unescape(re.sub(r"<[^>]+>", " ", text))
    body, found = "", []
    for line in (" ".join(raw.split()) for raw in text.split("\n")):
        if not line or line in ("Преузми ПДФ", "Preuzmi PDF"):
            continue
        letters = [c for c in line if c.isalpha()]
        if letters and all(c.isupper() for c in letters) and len(letters) > 3:
            body = line
        elif body:
            found.append((body, line))
    heading = (number.group(1) if number else path) + (f" [{date.group(0)}]" if date else "")
    return heading, found


def acts(path: str, cache: Path) -> tuple[str, list[tuple[str, str]]]:
    """Issue heading ('broj 1/26 [9.1.2026.]') and (body, title) of every act listed on the issue page."""
    if path.startswith("/sr/propisi/"):
        return rs_acts(path, cache)
    page = get(BASE + path, cache)
    heading = re.search(r"broj\s+([^<\[]+?)\s*\[([^\]]*)\]", page)
    found = re.findall(r'<span class="underline"[^>]*>(.*?)</span>\s*<br\s*/>\s*<span style="padding-left:20px;">(.*?)</span>',
                       page, flags=re.S)
    clean = lambda s: " ".join(html.unescape(re.sub(r"<[^>]+>", " ", s)).split())
    return (f"{heading.group(1)} [{heading.group(2)}]" if heading else path), [(clean(b), clean(t)) for b, t in found]


def selected(body: str, title: str, patterns: list[re.Pattern], bodies: list[re.Pattern]) -> bool:
    """An act is printed when a --match pattern finds its title and, if --body was given, a --body pattern its body."""
    return any(p.search(fold(title)) for p in patterns) and (not bodies or any(b.search(fold(body)) for b in bodies))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--gazette", choices=sorted(NAMES), required=True)
    parser.add_argument("--from", dest="start", type=int, required=True, help="first year")
    parser.add_argument("--to", dest="end", type=int, required=True, help="last year")
    parser.add_argument("--match", action="append", required=True, help="regular expression on the act title")
    parser.add_argument("--body", action="append", default=[],
                        help="regular expression on the issuing body (any of them must match too)")
    parser.add_argument("--cache", type=Path)
    args = parser.parse_args()
    cache = args.cache or Path(tempfile.mkdtemp(prefix="gazette_toc_"))
    cache.mkdir(parents=True, exist_ok=True)
    patterns = [pattern(m) for m in args.match]
    bodies = [pattern(b) for b in args.body]
    counts = []
    for year in range(args.start, args.end + 1):
        listed = issues(args.gazette, year, cache)
        empty, unchecked = 0, []
        for label, path in listed:
            heading, entries = acts(path, cache)
            if not entries:
                if args.gazette != "rs" and no_official_part(args.gazette, year, label, cache):
                    empty += 1
                else:
                    unchecked.append(label)
            for body, title in entries:
                if selected(body, title, patterns, bodies):
                    print(f"{NAMES[args.gazette]}\t{heading}\t{body}\t{title}")
        counts.append(f"{year}: {len(listed)} issues" + (f", {empty} without official part" if empty else "")
                      + (f", UNCHECKED (no act listed, PDF not conclusive): {' '.join(unchecked)}" if unchecked else ""))
    print("# read " + "; ".join(counts), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
