#!/usr/bin/env python3
"""Search the free tables of contents of gazettes on sluzbenilist.ba for act titles.

Used by the maintenance rounds (docs/roadmap.md, phase 6) to find amendments to ingested acts:
the act lists of every issue are free, even where the act texts need a subscription.

  gazette_toc.py --gazette fbih --from 2022 --to 2026 --match "UPRAVNOM POSTUPKU" --match "USTAV"

Prints one line per matching act: gazette, issue number, issue date, issuing body, title; then
the number of issues read per year, so a reader can see the scan was complete. An issue whose page
lists no act is checked in its free PDF edition: when the PDF says it has no official part
("ne sadrži službeni dio"), it is counted as such; otherwise it is reported as unchecked. Matching is
case-insensitive and ignores diacritics (č, ć, đ, š, ž). Issue pages are cached in --cache
(default: a temporary directory) so a second run with other patterns reads nothing again.

Gazettes: bih (Službeni glasnik BiH, level 1), fbih (Službene novine Federacije BiH, level 2),
ks (Službene novine Kantona Sarajevo, level 5; level 3 lists nothing, checked MH-226), mu (Službeni glasnik BiH –
Međunarodni ugovori, level 7, act lists from 1996, MH-244). Python 3 standard library only.
"""
import argparse
import hashlib
import subprocess
import html
import re
import sys
import tempfile
import time
import unicodedata
import urllib.request
from pathlib import Path

BASE = "https://www.sluzbenilist.ba"
LEVELS = {"bih": 1, "fbih": 2, "ks": 5, "mu": 7}
NAMES = {"bih": "Službeni glasnik BiH", "fbih": "Službene novine FBiH", "ks": "Službene novine KS",
         "mu": "Službeni glasnik BiH – Međunarodni ugovori"}


def fold(text: str) -> str:
    text = text.replace("đ", "dj").replace("Đ", "Dj")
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
    for attempt in range(4):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (bih-law corpus maintenance)"})
            with urllib.request.urlopen(request, timeout=60) as response:
                data = response.read()
            break
        except OSError as error:
            if attempt == 3:
                raise SystemExit(f"cannot read {url}: {error}")
            time.sleep(3 * (attempt + 1))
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
    page = get(f"{BASE}/Docs/Izdanja?godina={year}&nivoIzdavanja_FK={LEVELS[gazette]}", cache)
    return re.findall(r'onclick="Doc\(this\)"[^>]*>\s*([^<]*?)\s*</button>\s*<a href="(/page/i/[^"]+)"', page)


def acts(path: str, cache: Path) -> tuple[str, list[tuple[str, str]]]:
    """Issue heading ('broj 1/26 [9.1.2026.]') and (body, title) of every act listed on the issue page."""
    page = get(BASE + path, cache)
    heading = re.search(r"broj\s+([^<\[]+?)\s*\[([^\]]*)\]", page)
    found = re.findall(r'<span class="underline"[^>]*>(.*?)</span>\s*<br\s*/>\s*<span style="padding-left:20px;">(.*?)</span>',
                       page, flags=re.S)
    clean = lambda s: " ".join(html.unescape(re.sub(r"<[^>]+>", " ", s)).split())
    return (f"{heading.group(1)} [{heading.group(2)}]" if heading else path), [(clean(b), clean(t)) for b, t in found]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--gazette", choices=sorted(LEVELS), required=True)
    parser.add_argument("--from", dest="start", type=int, required=True, help="first year")
    parser.add_argument("--to", dest="end", type=int, required=True, help="last year")
    parser.add_argument("--match", action="append", required=True, help="regular expression on the act title")
    parser.add_argument("--cache", type=Path)
    args = parser.parse_args()
    cache = args.cache or Path(tempfile.mkdtemp(prefix="gazette_toc_"))
    cache.mkdir(parents=True, exist_ok=True)
    patterns = [pattern(m) for m in args.match]
    counts = []
    for year in range(args.start, args.end + 1):
        listed = issues(args.gazette, year, cache)
        empty, unchecked = 0, []
        for label, path in listed:
            heading, entries = acts(path, cache)
            if not entries:
                if no_official_part(args.gazette, year, label, cache):
                    empty += 1
                else:
                    unchecked.append(label)
            for body, title in entries:
                if any(p.search(fold(title)) for p in patterns):
                    print(f"{NAMES[args.gazette]}\t{heading}\t{body}\t{title}")
        counts.append(f"{year}: {len(listed)} issues" + (f", {empty} without official part" if empty else "")
                      + (f", UNCHECKED (no act listed, PDF not conclusive): {' '.join(unchecked)}" if unchecked else ""))
    print("# read " + "; ".join(counts), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
