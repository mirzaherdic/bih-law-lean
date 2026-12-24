#!/usr/bin/env python3
"""Ingests the FBiH Zakon o hraniteljstvu, Službene novine FBiH 19/17 (MH-1548).

  python3 scripts/corpus/fbih_foster_care.py [--offline]

Text: the Bosnian page of the Government of FBiH's old register of laws, read from the Wayback Machine. It was read against
the gazette pages (19/17 pp. 23-34, posted by the inspection authority of Kanton Sarajevo), which are drawn as vector
outlines and have no text layer (render_outlines.py); GAZETTE holds what they correct. Every run compares the register's
Croatian text: the same articles, paragraphs, list items and numbers. Čl. 53 is emptied: 52/22 čl. 49 ended it. The build
is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fetch_act import split_articles  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SLUG = "zakon-o-hraniteljstvu-u-federaciji-bosne-i-hercegovine"
OLD = "http://www.fbihvlada.gov.ba:80/bosanski/zakoni/2017/zakoni/"
BOSNIAN = f"https://web.archive.org/web/20180626063449id_/{OLD}4.html"
CROATIAN = f"https://web.archive.org/web/20171007151450id_/{OLD}4h.html"
PAGES = "https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/19_17.pdf"
FILES = {"source.html": BOSNIAN, "croatian.html": CROATIAN, "19-17.pdf": PAGES}
LOOKALIKES = str.maketrans("аеосјкАЕОСЈК", "aeosjkAEOSJK")
# The register's words set to the gazette page's; each occurs exactly once.
GAZETTE = [
    ("iz člana 24. Stav (1) ovog zakona", "iz člana 24. stav (1) ovog zakona"),
    ("odgojnoobrazovne i zdravstvene", "odgojno-obrazovne i zdravstvene"),
    ("najkasnije do 1. Marta tekuće godine", "najkasnije do 1. marta tekuće godine"),
]
# Lines the register breaks before a capital letter, which unwrap() does not join.
BREAKS = [("neto-plaće u\nFederaciji prema", "neto-plaće u Federaciji prema"), ("na snagu\nZakona, osim", "na snagu Zakona, osim")]
ENDED = ("Danom početka primjene ovoga zakona prestaje primjena odredbi iz čl. 87-96. Zakona o osnovama socijalne zaštite, "
         "zaštite civilnih žrtava rata i zaštite porodica sa djecom (\"Službene novine Federacije BiH\", br. 36/99, 54/04, 39/06, "
         "14/09, 45/16 i 40/18) i člana 53. Zakona o hraniteljstvu u Federaciji Bosne i Hercegovine (\"Službene novine Federacije "
         "BiH\", broj 19/17).")
NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 19/17 (15. 3. 2017). In force on the eighth day after "
    "publication (čl. 61), 23. 3. 2017; applied after 12 months from the entry into force, except čl. 48 and 49.",
    "Text: the Bosnian page of the Government of FBiH's old register of laws (Wayback Machine, snapshot of 26. 6. 2018), read whole against "
    "the gazette pages (19/17, pp. 23-34, on the site of the Kantonalna uprava za inspekcijske poslove of Kanton Sarajevo; vector outlines without a text "
    "layer, read from renderings; MH-1548). They agree but for three slips of the register, set to the gazette's wording: 'Stav (1)' (čl. 25 "
    "st. 1), 'odgojnoobrazovne' (čl. 41 st. 1), 'Marta' (čl. 58 st. 4).",
    "The script checks on every run that the register's Croatian text ('udomiteljstvo') has the same articles, paragraphs, list items and numbers ('1. marta' "
    "is '01. ožujka' there).",
    "Čl. 53 (working body that follows the application of the Law) is empty: the Zakon o materijalnoj podršci porodicama s djecom 52/22 čl. 49 "
    "ended its application from the start of its own (three months after its entry into force, čl. 50; published 1. 7. 2022). Čl. 54 still "
    "refers to the working body 'iz člana 53.'.",
    "Act lists of Službene novine FBiH 2017-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match HRANITELJ --match UDOMITELJ, read "
    "2026-12-24): no amending act; the Federal Minister's rulebooks 31/18 (housing and material conditions) and 35/18 (central register), "
    "ingested in MH-1568. Not conclusive: 2018/090, 2019/059 and 061, 2022/004 and 005. The lists give titles only: the end of čl. 53 does not show in them. "
    "A draft of a new Zakon o hraniteljstvu is on the Government's site (file of December 2025; not read); no new law is in the lists.",
    "Kept as printed in the gazette: 'voditelj individulanog plana' (čl. 2 j), 'UVJETI ZA OBAVLJENJE' (title of IV; also čl. 26 st. 2), 'obrascu … koju propisuju "
    "federalni ministar' (čl. 23 st. 1), 'iz stava (1) član 23.' (čl. 24 st. 1), 'iz st. (3) i (5) ovog zakona' (čl. 25 st. 6; the paragraphs of this "
    "article), 'povratka u vlastitu porodicu radi usvojenja' (čl. 38 st. 10), 'na kontinuirano starenje' (čl. 47 st. 2 c), 'podake' (čl. 56 st. 1 a), "
    "'u hraniteljsku porodice' (čl. 57 st. 1).",
    "Cyrillic letters the register's page types inside Latin words (čl. 12, 50: 'zа', 'prаvа') are written in Latin.",
]


def tidy(raw: bytes) -> list[str]:
    return [line.translate(LOOKALIKES) for line in fbih_register.text_lines(raw)]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(tidy(labour_bylaws.source(act, offline)))
    for old, new in GAZETTE + BREAKS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} occurs {text.count(old)} times")
        text = text.replace(old, new)
    if found := re.findall(r"\w*[\u0400-\u04ff]\w*", text):
        raise SystemExit(f"Cyrillic letters left: {found}")
    return text.split("\n"), []


def shape(a: dict) -> list[tuple]:
    """Of each paragraph its label, the labels of its items and its numbers."""
    return [(re.findall(r"(?m)^(\(\d+\)|[a-z]\))", p), re.findall(r"\d+(?:[.,]\d+)*", p)) for p in a["paragraphs"]]


def compare(act: dict, articles: list[dict]) -> list[str]:
    raw = (procurement.folder(act) / "raw" / "croatian.html").read_bytes()
    lines = tidy(raw)
    lines, _ = fbih_register.unwrap(lines[next(i for i, x in enumerate(lines) if x.startswith("DIO PRVI")):], numbers=False)
    other = split_articles(lines)
    if [a["article"] for a in articles] != [a["article"] for a in other]:
        raise SystemExit("the Croatian text has other articles")
    different = {a["article"]: [(x, y) for x, y in zip(shape(a), shape(b)) if x != y] or "paragraphs"
                 for a, b in zip(articles, other) if shape(a) != shape(b)}
    if different != act["croatian_differs"]:
        raise SystemExit(f"the Croatian text differs: {different}")
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": SLUG,
    "title": "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 19/17",
    "url": BOSNIAN,
    "urls": [BOSNIAN, CROATIAN, PAGES],
    "read": read,
    "reader": "fbih_register",
    "start": "DIO PRVI",
    "end": "Predsjedavajuća",
    "fix": compare,
    "croatian_differs": {"čl. 58": [((["(4)"], ["4", "48", "1", "1"]), (["(4)"], ["4", "48", "1", "01"]))]},   # "1. marta", "01. ožujka"
    "amendments": [],
    "court_edits": True,   # the one edit inserts nothing: 52/22 čl. 49 ended čl. 53
    "repealed": {"čl. 53": {"by": "52/22 čl. 49", "kind": "act", "footnote": ENDED}},
    "published": {"issue": "19/17", "date": "2017-03-15",
                  "source": "act list of Službene novine FBiH 19/17 on sluzbenilist.ba (gazette_toc.py, MH-1548)"},
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    if not parser.parse_args().offline:
        raw = procurement.folder(ACT) / "raw"
        raw.mkdir(parents=True, exist_ok=True)
        for name, url in FILES.items():
            (raw / name).write_bytes(labour_bylaws.fetch(url))
    procurement.build_act(ACT, True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
