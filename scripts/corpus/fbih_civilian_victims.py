#!/usr/bin/env python3
"""Ingests the FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine, 60/23 (MH-1546).

  python3 scripts/corpus/fbih_civilian_victims.py [--offline]

The text is the Bosnian (Latin) print in the gazette pages the Federal Ministry of Labour and Social Policy posts. The
build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

URL = "https://api.fmrsp.gov.ba/files/79b85d55-7aca-4617-8278-d57aac8a6ebc"
SLUG = "zakon-o-zastiti-civilnih-zrtava-rata"
# Lines the PDF breaks inside a sentence: the start of the second line.
BROKEN = ["(bombardovanje, ulične borbe", "ne pripadaju ta prava", "nastavi obavljati", "e) ovog zakona.", "81. do 85. Zakona"]
GROUP = re.compile(r"[IV]+ grupa - ")   # čl. 19 and 23: lines of a list, which the splitter would take for paragraphs

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 60/23 (9. 8. 2023); in force on the eighth day after "
    "publication and applied from 1. 1. 2024 (čl. 58).",
    "Text: the Bosnian print of the law in the gazette pages (a PDF with a text layer) on the site of the Federal Ministry of Labour and "
    "Social Policy. The PDF begins inside the Cyrillic print (čl. 51 st. 4 to čl. 58), which was read against the Bosnian one "
    "(MH-1546); the Croatian print is not in the PDF.",
    "Act lists of Službene novine FBiH 2023-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24): no amending act. Bylaws "
    "seen, not ingested: 62/23 (register of organisations), 5/24 (work of the Commission of čl. 41), 6/24 (instruction on the "
    "procedure for recognising the status), 27/24 with 53/24 and 7/25 (assessment of damage to the organism).",
    "Čl. 57 ends the application of 'član 1. stav (1) tač. 4. i 5., st. (2), (3) i (4)' and of čl. 54-85 of the law 36/99 from the day "
    "this law enters into force, while čl. 58 applies this law only from 1. 1. 2024. Čl. 1 of 36/99 has one paragraph (see that act's notes).",
    "Kept as published: 'finanisiraju' (čl. 11), 'ošećenja' (čl. 19), 'utvđeno' (čl. 42), 'zašite' (čl. 56). Čl. 14 st. 2 has a second, unnumbered paragraph; "
    "it is the last line of st. 2 here.",
]


def fetch(url: str) -> bytes:
    """The ministry's server sends no intermediate certificate (the same one as fba.ba): added, verification stays on."""
    context = ssl.create_default_context()
    with urllib.request.urlopen(banking_bylaws.FBA_INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"})
    with urllib.request.urlopen(request, timeout=120, context=context) as response:
        return response.read()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(act["url"]))
    out: list[str] = []
    joined = []
    for line in labour_bylaws.text_lines(act, path.read_bytes()):
        if out and any(line.startswith(b) for b in BROKEN):
            joined.append(line[:30])
            out[-1] += " " + line
        elif out and re.match(r"(POGLAVLJE|ZAKON$)", out[-1]) and line.isupper():   # a chapter title over several lines
            out[-1] += " " + line
        elif out and re.fullmatch(r"Član \d+\.", out[-1]) and (m := re.match(r"(\([^)\d][^)]*\)) (?=\S)", line)):
            out += [m.group(1), line[m.end():]]   # the title and the text of an article of one paragraph
        else:
            out.append("- " + line if GROUP.match(line) else line)
    if len(joined) != len(BROKEN):
        raise SystemExit(f"lines joined: {joined}")
    return out, ["Lines the PDF breaks inside a sentence joined before: '" + "', '".join(joined) + "'."]


def ungroup(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        a["paragraphs"] = [re.sub(r"\n- (?=[IV]+ grupa - )", "\n", p) for p in a["paragraphs"]]
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": SLUG,
    "title": "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 60/23",
    "url": URL,
    "read": read,
    "fix": ungroup,
    "start": "POGLAVLJE I. OPĆE ODREDBE",
    "end": "Predsjedavajuća Predstavničkog doma",
    "amendments": [],
    "notes": NOTES,
    "published": {"issue": "60/23", "date": "2023-08-09",
                  "source": "act list of Službene novine FBiH 60/23 on sluzbenilist.ba (gazette_toc.py, MH-1546)"},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
