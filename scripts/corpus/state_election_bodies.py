#!/usr/bin/env python3
"""Ingests the Central Election Commission's by-laws on election bodies, polling places, voter lists and observers (Tier 2; MH-2865).

  python3 scripts/corpus/state_election_bodies.py [--only KEY] [--offline] [--compare]

  boards       Pravilnik o postupku imenovanja … biračkih odbora, clean text 32/26 with 41/26, 54/26 and 62/26 applied.
  commissions  Uputstvo o utvrđivanju kvalifikacija … članova izborne komisije osnovne izborne jedinice, clean text 32/26.
  numbers      Odluka o nazivu i broju članova izborne komisije osnovne izborne jedinice, 32/26 with 76/26.
  places       Uputstvo o … određivanju biračkih mjesta, 32/26 with 56/26.
  extracts     Pravilnik o … izvoda iz Centralnog biračkog spiska, 32/26 with 56/26.
  observers    Uputstvo o … akreditiranju izbornih posmatrača, 32/26 with 41/26, 54/26 and 60/26.
  procedure    Poslovnik Centralne izborne komisije BiH, clean text 32/23.

The texts are the free act pages of sluzbenilist.ba; what each act is and how its page was put right is in
state_election_bodies_notes.py. --compare looks up every line in the free PDFs of the issues (whitespace, dashes and
quotation marks removed), prints the lines it does not find and stops. The build is procurement.py's (build_act).
Python 3 standard library only (and the vendored pypdf for --compare).
"""
import argparse
import contextlib
import html
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import html_lines  # noqa: E402
from state_election_bodies_notes import ACTS, AKT, ISSUE, PUBLISHED  # noqa: E402

CYRILLIC = str.maketrans("аеојсрхАЕОЈСРХКМТВНО", "aeojcpxAEOJCPXKMTBHO")
WORD = re.compile(r"\w+")
FIRST = re.compile(r"(POGLAVLJE I\.|Član 1\.$)")
SIGNED = re.compile(r"Broj 05-1-")
TABLE = re.compile(r"<table.*?</table>", re.S | re.I)
ROW = re.compile(r"<tr.*?</tr>", re.S | re.I)
CELL = re.compile(r"<t[dh]\b.*?</t[dh]>", re.S | re.I)


def latin_word(match: "re.Match") -> str:
    """A word whose Cyrillic letters all look like Latin ones is Latin ('јe', 'naselјa')."""
    word = match[0].translate(CYRILLIC)
    return match[0] if re.search(r"[\u0400-\u04ff]", word) else word


def table_rows(match: "re.Match") -> str:
    """A table as one line per row, its cells joined by ' | '; empty rows (a form to fill in) are left out."""
    rows = []
    for row in ROW.findall(match[0]):
        cells = [re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", cell))).strip() for cell in CELL.findall(row)]
        if any(cells):
            rows.append("<p>" + html.escape(" | ".join(cells)) + "</p>")
    return "".join(rows)


def reader(raw: bytes) -> list[str]:
    raw = TABLE.sub(table_rows, raw.decode("utf-8")).encode("utf-8")
    return [WORD.sub(latin_word, line) for line in html_lines(raw)]


def body(act: dict, offline: bool) -> list[str]:
    """The act's lines from its first article (or division) to its signature, as the page has them."""
    lines = reader(labour_bylaws.source(act, offline))
    lines = lines[next(i for i, line in enumerate(lines) if FIRST.match(line)):]
    return lines[:next(i for i, line in enumerate(lines) if SIGNED.match(line))]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines with the page's own faults put right (each fault must stand there exactly once)."""
    text = "\n".join(body(act, offline))
    for old, new in act.get("faults", []):
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    if act.get("twice"):   # a passage printed twice in a row, both times ending with this line
        before, again, after = text.split(act["twice"])
        if not before.endswith(again):
            raise SystemExit(f"{act['slug']}: the passage is not repeated: {again[:80]!r}")
        text = before + act["twice"] + after
    header = act.get("repeated_header")   # a table header repeated where the printed page breaks
    if header:
        first, *rest = re.split(header, text)
        text = first + act["header"] + "".join(rest)
    act["start"] = "(tekst akta)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"], *text.split("\n")], []


def squeeze(text: str) -> str:
    return re.sub(r"[\s|\-–—­\"“”„ʻʼ']", "", text.replace("lj", "lj").replace("nj", "nj")).translate(CYRILLIC)


def compare(keys: list[str]) -> None:
    printed = {}
    for key in keys:
        act = ACTS[key]
        sources = [(act["published"], act["url"], read(act, False)[0][1:])]
        for amendment in act["amendments"]:
            lines = reader(labour_bylaws.fetch(amendment["url"]))
            lines = lines[lines.index("Član 1."):]
            sources.append((amendment["act"], amendment["url"], lines[:next(i for i, line in enumerate(lines) if SIGNED.match(line))]))
        for issue, url, lines in sources:
            if issue not in printed:
                with contextlib.redirect_stderr(io.StringIO()):
                    printed[issue] = squeeze(" ".join(pdf_text.pdf_lines(labour_bylaws.fetch(ISSUE.format(*issue.split("/"))))))
            missing = [line for line in lines if squeeze(line) not in printed[issue]]
            print(f"== {key} {issue}: {len(lines)} lines, {len(missing)} not found in the PDF", *missing, sep="\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="look the lines up in the issues' PDFs, and stop")
    args = parser.parse_args()
    keys = [args.only] if args.only else list(ACTS)
    for key in keys:
        act = ACTS[key]
        issue = act["published"]
        act.update(jurisdiction="state", rank="bylaw", read=read, reader=reader, url=AKT + act["page"])
        act["also"] = act.get("also", []) + [ISSUE.format(*i.split("/")) for i in [issue] + [a["act"] for a in act["amendments"]]]
    if args.compare:
        compare(keys)
        return 0
    for key in keys:
        act = ACTS[key]
        issue = act["published"]
        act["published"] = {"issue": issue, "date": PUBLISHED[issue],
                            "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-2865)"}
        procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
