#!/usr/bin/env python3
"""Ingests the state law on the system of state aid, Zakon o sistemu državne pomoći u Bosni i Hercegovini (MH-2196).

  python3 scripts/corpus/state_state_aid.py [--offline]        --offline: split the originals in raw/

Službeni glasnik BiH 10/12 from its act page on sluzbenilist.ba, with 39/20 (its act page) applied by amend.py
(scripts/corpus/amendments/state-<slug>.json). Every line of both act pages is looked for in the gazette pages the State Aid Council
posted (szdp.gov.ba, Wayback Machine); from them comes the number and title of čl. 18, which the act page of 10/12 leaves out.
The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
COUNCIL = "https://web.archive.org/web/2022id_/http://www.szdp.gov.ba/data/dokumenti/pdf/"
PAGES = {"10-12.pdf": COUNCIL + "Zakon%20o%20sustavu%20DP%20BOS.pdf", "39-20.pdf": COUNCIL + "Izmjene%20Zakona%20BOS.pdf"}
END = "Broj 01,02-02-1-"
CHAPTER = "POGLAVLJE III. POVRAT DRŽAVNE POMOĆI"
TITLE_18 = ["Član 18.", "(Povrat i ex post kontrola državne pomoći)"]   # printed in the gazette, missing on the act page
PAGE_BREAK = "број39страна4службенигласникбихпетак,3.7.2020."   # running header inside a sentence of 39/20 čl. 5


def squeeze(text: str) -> str:
    return re.sub(r'[\s"„“”\-–—]', "", text).casefold()


def raw(name: str, url: str, offline: bool) -> bytes:
    path = procurement.folder(ACT) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def check(lines: list[str], name: str, offline: bool) -> None:
    """Every line of the act, from the enacting words to the number, is in the gazette page."""
    printed = squeeze("".join(labour_bylaws.text_lines(ACT, raw(name, PAGES[name], offline)))).replace(PAGE_BREAK, "")
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    last = next(i for i, line in enumerate(lines) if i > first and line.startswith(END))
    missing = [line for line in lines[first:last] if squeeze(line) not in printed]
    if missing:
        raise SystemExit(f"not in the gazette page {name}: {missing}")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    at = next(i for i, line in enumerate(lines) if line.startswith(CHAPTER)) + 1
    if not lines[at].startswith("(1) Vijeće odlučuje o povratu"):
        raise SystemExit("the act page now prints something between the title of chapter III and čl. 18 st. 1")
    lines[at:at] = TITLE_18
    check(lines, "10-12.pdf", offline)
    amending = act["amendments"][0]
    check(labour_bylaws.text_lines(act, raw(amending["file"], amending["url"], offline)), "39-20.pdf", offline)
    return lines, []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-sistemu-drzavne-pomoci-u-bosni-i-hercegovini",
    "title": "Zakon o sistemu državne pomoći u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 10/12, 39/20",
    "url": GAZETTE + "rHkD0Nb8YIU=",
    "published": {"issue": "10/12", "date": "2012-02-07",
                  "source": "act list of Službeni glasnik BiH 10/12 on sluzbenilist.ba (gazette_toc.py, MH-2196)"},
    "read": read,
    "start": "POGLAVLJE I. OPĆE ODREDBE",
    "end": END,
    "amendments": [{"act": "39/20", "file": "39-20.html", "url": GAZETTE + "HfW4hMiSLGg="}],
    "also": list(PAGES.values()),
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Broj 01,02-02-1-8/12 of 3. 2. 2012, Službeni glasnik BiH 10/12 (7. 2. 2012), in force eight days "
        "after publication (čl. 25); amended by 39/20 (3. 7. 2020, Broj 01,02-02-1-1694/19), in force on the eighth day after publication (39/20 čl. 13).",
        "Not an official consolidated text: the act page of 10/12 on sluzbenilist.ba with 39/20 applied. Every line of both act pages was found in the "
        "gazette pages posted by the State Aid Council (szdp.gov.ba, read from the Wayback Machine), quotation marks, dashes and spaces apart.",
        "čl. 18: the act page of 10/12 leaves out 'Član 18.' and the title '(Povrat i ex post kontrola državne pomoći)'; both are taken from the gazette page.",
        "The result was compared with the Council's own 'Integralni tekst' (same site, for internal use only). It ends the items of čl. 2 tač. b and c with commas, where "
        "39/20 has semicolons, repeats words in tač. b, and has 'OPTŠE' for 'OPĆE'; the gazette is followed.",
        "39/20 čl. 5 replaces čl. 6 with its title: 'Odobrena državna pomoć' for 'Dozvoljena državna pomoć'. čl. 12 st. 1 and 6, čl. 14 st. 2 and čl. 24 st. 1 still say 'dozvoljena'.",
        "39/20 čl. 8 adds 'i podzakonskim aktima …' after the word 'Zakonom' in čl. 12 st. 7, which prints 'zakonom'.",
        "Kept as printed: 'klasificirne' (čl. 2 tač. f), 'koju su … dostupni' (čl. 21 st. 3). čl. 12 st. 5 speaks of the decision 'iz stava (1) ovog člana', while the "
        "decisions are listed in st. 3; so in the gazette. čl. 16 st. 2 cites no article for the action before the Court of BiH.",
        "The Constitutional Court of BiH found čl. 7 st. 2, čl. 9 st. 3 and čl. 11 st. 4 in line with the Constitution (decision in Službeni glasnik BiH 72/15, act page "
        "eLIIhOOFAE4= of sluzbenilist.ba); 39/20 did not change them.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2011 to 2026 (gazette_toc.py --gazette bih --match 'DRZAVN\\w* (POMO|POTPOR)', 2026-12-26): 39/20 only. "
        "Issues whose list was not conclusive: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; "
        "2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; "
        "2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
