#!/usr/bin/env python3
"""Ingests Brčko District's special criminal laws from the Assembly's register of laws, skupstinabd.ba (MH-2827).

  python3 scripts/corpus/brcko_criminal_special.py [--offline] [--only KEY]

  witnesses     Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka 10/03 with 8/07 and 19/07 applied
  confiscation  Zakon o oduzimanju nezakonito stečene imovine 29/16 with 13/19 applied
  register      Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela … djeteta 39/25
  pardon        Zakon o pomilovanju 13/07
  amnesty       Zakon o amnestiji 10/01 with 19/07 applied; the correction 16/01 is already in the register's text

Edit lists: scripts/corpus/amendments/brcko-<slug>.json. The build is procurement.py's (build_act). Python 3 standard
library only (and the vendored pypdf).
"""
import argparse
import contextlib
import io
import logging
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402  (puts the vendored pypdf first on sys.path)
import procurement  # noqa: E402
import pypdf  # noqa: E402
from brcko_criminal_special_notes import NOTES  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

# Letters the files' fonts map wrongly: 10/01 and 16/01 (ž, Ž, đ), 8/07 (đ)
FONT = str.maketrans({"ţ": "ž", "Ţ": "Ž", "Ď": "đ", "ñ": "đ"})
# 13/07: its Type 1 fonts name no encoding for the letters outside ASCII. The embedded font's character set (/CharSet)
# lists the four glyphs of the subset 'Times-Roman~c' in the order of its codes 1 to 4; codes 138, 154 and 158 are WinAnsi's.
SUBSET = {"\x01": "č", "\x02": "đ", "\x03": "ć", "\x04": "Č"}
MAIN = {"\x8a": "Š", "\x9a": "š", "\x9e": "ž"}


class PardonReader(pdf_text.PageReader):
    def font(self, resources, name):
        result = super().font(resources, name)
        if result and result[0] in ("Times-Roman", "Times-Roman~c"):
            result[1].character_map.update(SUBSET if result[0].endswith("~c") else MAIN)
        return result


def pardon_lines(raw: bytes) -> list[str]:
    """13/07 draws the letters of its second font after the rest of the text run: the glyphs are put in the order of the page."""
    logging.getLogger("pypdf").setLevel(logging.ERROR)   # it asks for fontTools to read the encodings given here
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = PardonReader(reader)
    pages = []
    for page in reader.pages:
        rows: list[list] = []
        for piece in sorted(interpreter.page(page), key=lambda p: -p.y):
            if rows and abs(rows[-1][0].y - piece.y) < 3:
                rows[-1].append(piece)
            else:
                rows.append([piece])
        pieces = [p for row in rows for p in sorted(row, key=lambda p: p.x0)]
        pages.append((float(page.mediabox.bottom), float(page.mediabox.top), pdf_text.to_lines(pieces)))
    with contextlib.redirect_stderr(io.StringIO()):
        lines = pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, labour_bylaws.PROTECT)), labour_bylaws.PROTECT)
    return [line.strip() for line in lines if line.strip()]


def file_lines(raw: bytes) -> list[str]:
    return [line.translate(FONT) for line in labour_bylaws.text_lines({}, raw)]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines from its first to its last, without the letterhead a page repeats and with its line breaks set right."""
    lines = act.get("lines", file_lines)(labour_bylaws.source(act, offline))
    first = [i for i, line in enumerate(lines) if line == act["first"]]
    if len(first) != 1:
        raise SystemExit(f"{act['slug']}: first line found {len(first)} times")
    lines = lines[first[0]:]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(act["last"])) + 1]
    page = "\n".join(lines)
    if act.get("letterhead"):   # (its first line, its last line)
        start = page.index("\n" + act["letterhead"][0])
        end = page.index(act["letterhead"][1], start) + len(act["letterhead"][1])
        page = page[:start] + page[end:]
    for old, new in act.get("line_fixes", []):   # white space only
        if page.count(old) != 1 or re.sub(r"\s", "", old) != re.sub(r"\s", "", new):
            raise SystemExit(f"{act['slug']}: {old!r} is {page.count(old)} times in the page, or its letters change")
        page = page.replace(old, new)
    act["start"] = "(tekst zakona)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"]] + page.split("\n"), []


def split_paragraphs(act: dict, articles: list[dict]) -> list[str]:
    """Articles whose paragraphs are printed '1)', '2)' or with no number: each line is a paragraph."""
    for article in articles:
        if article["article"] in act["split"]:
            paragraphs = article["paragraphs"][0].split("\n")
            if len(article["paragraphs"]) != 1 or len(paragraphs) != act["split"][article["article"]]:
                raise SystemExit(f"{act['slug']} {article['article']}: {article['paragraphs']}")
            article["paragraphs"] = paragraphs
    return []


WITNESSES = "Zakon o zas--titi svjedoka"
CONFISCATION = "Zakon o oduzimanju nezakonito stec--ene imovine"
REGISTER = ("Zakon o posebnom registru lica pravosanz--no osudjenih za krivic--na djela spolnog zlostavljanja i "
            "iskoris--tavanja djeteta")
PARDON = "Zakon o pomilovanju Brc--ko Distrikta BiH"
AMNESTY = "Zakon o amnestiji Brc--ko Distrikta BiH"
GAZETTE = "Službeni glasnik Brčko distrikta BiH "


def amendment(folder: str, issue: str, name: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + ".pdf", "url": brcko_url(folder, name)}


def as_published(evidence: str) -> dict:
    return {"consolidated": True, "consolidation": {
        "status": "as_published", "by": "Assembly of the Brčko District of BiH", "by_bs": "Skupština Brčko distrikta BiH",
        "evidence": evidence}}


ACTS = {
    "witnesses": {
        "slug": "zakon-o-zastiti-svjedoka-pod-prijetnjom-i-ugrozenih-svjedoka-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka Brčko distrikta Bosne i Hercegovine",
        "gazette": GAZETTE + "10/03, 8/07, 19/07",
        "url": brcko_url(WITNESSES, "000 10-03 Zakon o zas--titi svjedoka.pdf"),
        "first": "GLAVA I",
        "last": "Ovaj Zakon stupa na snagu 1 jula 2003.",
        "layout": {"title_below": True},
        "line_fixes": [
            ("Hercegovine (u daljem tekstu:\nSud)", "Hercegovine (u daljem tekstu: Sud)"),
            ("Hercegovine (u daljem tekstu:\nTužitelj)", "Hercegovine (u daljem tekstu: Tužitelj)"),
            ("(u daljem tekstu:\nZKP", "(u daljem tekstu: ZKP"),
            ("članom 15. do\n23. ovog", "članom 15. do 23. ovog"),
        ],
        "split": {"čl. 4": 2},
        "fix": split_paragraphs,
        "amendments": [
            amendment(WITNESSES, "8/07", "000 08-07 Zakon o izmjenama i dopunama zakona o zas--titi svjedoka.pdf"),
            amendment(WITNESSES, "19/07", "000 19-07 Zakon o izmjenama i dopunama Zakona o zas--titi svjedoka.pdf")],
        "also": [brcko_page(WITNESSES)],
    },
    "confiscation": {
        "slug": "zakon-o-oduzimanju-nezakonito-stecene-imovine",
        "title": "Zakon o oduzimanju nezakonito stečene imovine",
        "gazette": GAZETTE + "29/16, 13/19",
        "url": brcko_url(CONFISCATION, "001 29-16 zakon o oduzimanju nezakonito stec--ene imovine.pdf"),
        "first": "DIO PRVI – UVODNE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "letterhead": ("BOSNA I HERCEGOVINA", "факс: 049/215-516"),
        "line_fixes": [("(u daljnjem tekstu:\nDistrikt)", "(u daljnjem tekstu: Distrikt)")],
        "split": {"čl. 16": 2},
        "fix": split_paragraphs,
        "amendments": [
            amendment(CONFISCATION, "13/19", "002 13-19 Zakon o izmjenama i dopunama zakona o oduzimanju nezakonito stecene imovine B.pdf")],
        "also": [brcko_page(CONFISCATION)],
    },
    "register": {
        "slug": "zakon-o-posebnom-registru-lica-pravosnazno-osudjenih-za-krivicna-djela-spolnog-zlostavljanja-i-iskoristavanja-djeteta",
        "title": "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela spolnog zlostavljanja i iskorištavanja djeteta",
        "gazette": GAZETTE + "39/25",
        "url": brcko_url(REGISTER, "01B39-25  " + REGISTER + ".pdf"),
        "first": "DIO PRVI - OPŠTE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "amendments": [],
        "also": [brcko_page(REGISTER)],
        **as_published("holds this one file"),
    },
    "pardon": {
        "slug": "zakon-o-pomilovanju-brcko-distrikta-bih",
        "title": "Zakon o pomilovanju Brčko distrikta BiH",
        "gazette": GAZETTE + "13/07",
        "url": brcko_url(PARDON, "000 13-07 Zakon o pomilovanju Brc--ko Distrikta BiH.pdf"),
        "lines": pardon_lines,
        "first": "GLAVA I",
        "last": "Ovaj zakon stupa na snagu 8.",
        "line_fixes": [
            ("(u daljnjem tekstu:\nKrivični zakon)", "(u daljnjem tekstu: Krivični zakon)"),
            ("zločina protiv\nčovječnosti", "zločina protiv čovječnosti"),
            ("tački a i c ovog\nčlana", "tački a i c ovog člana"),
            ("u vrijeme\nčinjenja", "u vrijeme činjenja"),
        ],
        "amendments": [],
        "also": [brcko_page(PARDON)],
        **as_published("holds this one file"),
    },
    "amnesty": {
        "slug": "zakon-o-amnestiji",
        "title": "Zakon o amnestiji",
        "gazette": GAZETTE + "10/01, 16/01 (ispravka), 19/07",
        "url": brcko_url(AMNESTY, "000 10-01 Zakon o amnestiji Brc--ko Distrikta BiH.pdf"),
        "first": "Član 1",
        "last": "Ovaj zakon stupa na snagu danom objavljivanja",
        "amendments": [amendment(AMNESTY, "19/07", "000 19-07 Zakon o izmjenama i dopunama Zakona o amnestiji.pdf")],
        "also": [brcko_url(AMNESTY, "000 16-01 Ispravka Zakona o amnestiji.pdf"), brcko_page(AMNESTY)],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({**ACTS[key], "jurisdiction": "brcko", "read": read, "reader": file_lines, "notes": NOTES[key]},
                              args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
