#!/usr/bin/env python3
"""Ingests the collective agreement for employees in the institutions of Bosnia and Herzegovina (MH-1892).

  python3 scripts/corpus/state_collective_agreement.py [--offline]

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25), from its free act page on
sluzbenilist.ba. The build is labour_bylaws.py's. Python 3 standard library and the vendored pypdf.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
TITLE = "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine"


def read(raw: bytes) -> list[str]:
    """The page's lines from the recital on, without the agreement's own title (it is in meta.json)."""
    lines = labour_bylaws.text_lines({}, raw)
    title = lines.index("KOLEKTIVNI UGOVOR")
    if lines[title + 1] != "ZA ZAPOSLENE U INSTITUCIJAMA BOSNE I HERCEGOVINE":
        raise SystemExit(f"unexpected title: {lines[title + 1]!r}")
    return lines[:title] + lines[title + 2:]


ACT = {
    "jurisdiction": "state",
    "slug": "kolektivni-ugovor-za-zaposlene-u-institucijama-bosne-i-hercegovine",
    "title": TITLE,
    "gazette": "Službeni glasnik BiH 14/25",
    "law": "Zakon o radu u institucijama Bosne i Hercegovine čl. 90, 91",
    "url": "https://www.sluzbenilist.ba/page/akt/QVkSHNe4JDA=",
    "start": "Na osnovu člana 90.",
    "end": "Samostalni sindikat državnih službenika i",
    "reader": read,
    "published": {"issue": "14/25", "date": "2025-03-11",
                  "source": "act list of Službeni glasnik BiH 14/25 on sluzbenilist.ba (gazette_toc.py, MH-1892)"},
    "notes": [
        "Collective agreement of 26 February 2025 between the Council of Ministers and three representative unions (civil servants and employees; the Indirect "
        "Taxation Authority; police bodies), concluded under čl. 90 of the Zakon o radu u institucijama Bosne i Hercegovine. In force on signature (čl. 57), for "
        "three years, and applied after that until a new agreement is concluded (čl. 51 st. 2). Rank 'bylaw': by čl. 91 st. 1 of that law an agreement "
        "regulates rights 'u skladu sa zakonom i drugim propisima'.",
        "Text: the act page of sluzbenilist.ba, which says the act 'was not entered in Bosnian'; the Latin text on the page is the one taken. The signatures are left out.",
        "Kept as printed: čl. 7 st. 1 has no item e); čl. 45 sends to 'lica iz člana 42.', which names nobody (the holders of union office are in čl. 43); 'dopunjavajnja' and "
        "'incijative' (čl. 7), 'nephodne' (čl. 36), 'razmotrit' (čl. 50), 'Vijeće minista' (čl. 56).",
        "Amendment check (2026-12-25): act lists of Službeni glasnik BiH 2008 to 2026 (gazette_toc.py --gazette bih --match KOLEKTIVN): no earlier agreement for these "
        "employees and no amendment; 70/25 appoints the joint commission of čl. 50 (not ingested). Issues since 14/25 whose list names no act and whose PDF was "
        "not conclusive are not covered: 2025: 19, 27, 55, 61, 80; 2026: 1, 5."],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the file in raw/ instead of downloading")
    labour_bylaws.build(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
