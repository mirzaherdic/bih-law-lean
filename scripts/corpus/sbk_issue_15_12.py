#!/usr/bin/env python3
"""Reads the Bosnian column of Službene novine Srednjobosanskog kantona 15/12 of 7. 12. 2012 (MH-1737).

A library for sbk_secondary_school.py (item 469) and sbk_administration.py (item 473). The file is the whole issue, found in
MH-1731 (sbk_fire_protection.py, which reads the law of item 471 with rules of its own). The Bosnian edition is the left column;
a paragraph, an item and an article's title start with an indent, a division title at the margin.
"""
import hashlib
import re
import urllib.request
from pathlib import Path

import pdf_text
from fetch_act import USER_AGENT
from sbk_fire_protection import MIDDLE, NAME, ORIGINAL, SHA256, TOP, URL  # noqa: F401

PUBLISHED = {"issue": "15/12", "date": "2012-12-07",
             "source": "the masthead and running headers of the issue ('7. decembra/prosinca 2012. godine')"}
DIVISION = re.compile(r"([IVX]+|[A-Z])\. [A-ZČĆĐŠŽ]")
HEADING = re.compile(r"Član \d+\.$")


def fetch(folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / NAME
    if offline:
        raw = path.read_bytes()
    else:
        with urllib.request.urlopen(urllib.request.Request(URL, headers={"User-Agent": USER_AGENT}), timeout=60) as response:
            raw = response.read()
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit("15/12: the file is not the one that was read")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def paragraphs(pages: list, first: int, last: int, start: str, end: str) -> list[str]:
    """The paragraphs of the left column of the file's pages first … last, from the line `start` to before the line that
    begins with `end`. `pages` is pdf_text.page_lines of the file."""
    out: list[str] = []
    for _, _, lines in pages[first - 1:last]:
        column = sorted((line for line in lines if line.x0 < MIDDLE and line.y < TOP), key=lambda line: -line.y)
        margin = min(line.x0 for line in column)
        for line in column:
            text = line.text
            if not out and text != start:
                continue
            if text.startswith(end):
                return out
            previous = out[-1] if out else ""
            in_title = len(out) > 1 and HEADING.match(out[-2]) and previous.count("(") > previous.count(")")
            at_margin = line.x0 - margin < 4 and not DIVISION.match(text)
            if previous and (in_title or at_margin):
                # the gazette divides no word: a hyphen at a line end is a compound's own
                out[-1] = previous + ("" if re.search(r"\S[-–]$", previous) else " ") + text
            else:
                out.append(text)
    raise SystemExit(f"15/12: no line begins with {end!r}")


def read(raw: bytes) -> list:
    return pdf_text.page_lines(raw, skip_white=True)
