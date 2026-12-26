#!/usr/bin/env python3
"""Ingests the laws on free zones of the Federation (25/22) and of Republika Srpska (15/21) (MH-2256).

  python3 scripts/corpus/entity_free_zones.py [--offline] [--only fbih|rs]        --offline: read the originals in raw/

FBiH: the Government's register page of the law as published. RS: the gazette pages 15/21, Cyrillic, posted by the Ministry of
Economy and Entrepreneurship (Wayback Machine). Each is compared word by word, on every build, with a second official copy: the
text as adopted, posted by the Parliament of FBiH and by the National Assembly of RS. A difference not in SAME stops the build.
The build is procurement.py's (build_act). Python 3 standard library, plus the vendored pypdf wheel.
"""
import argparse
import difflib
import io
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

VLADARS = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpp/pravniokvir/Documents/Zakon%20o%20slobodnim%20zonama%20Republike%20Srpske.pdf"
LOOKALIKE = str.maketrans("aceopxyj", "асеорхуј")
SKUPSTINA = "https://www.narodnaskupstinars.net/"


def original(act: dict, url: str, name: str, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def between(lines: list[str], first: str, end: str) -> list[str]:
    start = lines.index(first)
    return lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith(end))]


def words(lines: list[str]) -> list[str]:
    """Words for the comparison: one form of quotation marks, a space after '(1)'."""
    return re.sub(r"(\(\d\))(?=\S)", r"\1 ", re.sub("[“”„]", '"', " ".join(lines))).split()


def compare(act: dict, text: list[str], other: list[str]) -> None:
    a, b = words(text), words(other)
    found = [(" ".join(a[i:j]), " ".join(b[k:m])) for op, i, j, k, m in
             difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if op != "equal"]
    if found != act["differs"]:
        raise SystemExit(f"{act['slug']}: the two copies differ: {found}")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = original(act, act["url"], act["file"], offline)
    lines = between(labour_bylaws.text_lines(act, raw), *act["span"])
    raw = original(act, act["also"][0], act["second"], offline)
    if act["second"].endswith(".zip"):
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            other = fetch_act.docx_lines(z.read(z.namelist()[0]), word_numbering=True)
    else:
        other = labour_bylaws.text_lines(act, raw)
    compare(act, lines, between([x.strip() for x in other], *act["second_span"]))
    return act["repair"](lines) if act.get("repair") else (lines, [])


def repair_rs(lines: list[str]) -> tuple[list[str], list[str]]:
    """Latin letters typed inside Cyrillic words read by shape; čl. 10 st. 1, broken by the page's column, joined."""
    fixed = [re.sub(r"\w*[a-z]\w*", lambda m: m[0].translate(LOOKALIKE), line) for line in lines]
    changed = [w for old, new in zip(lines, fixed) for w, v in zip(old.split(), new.split()) if w != v]
    if len(changed) != 2 or re.search("[A-Za-z]", " ".join(fixed)):
        raise SystemExit(f"rs: Latin letters: {changed}")
    i = next(i for i, x in enumerate(fixed) if x.startswith("савремених технологија, уз навођење"))
    fixed[i - 1:i + 1] = [fixed[i - 1] + " " + fixed[i]]
    return fixed, ["A Latin letter typed inside two Cyrillic words read as Cyrillic: 'којима' (čl. 5 st. 1), 'Елаборат' (čl. 10 st. 1). čl. 10 st. 1: a line broken by the page's column joined."]


ACTS = {
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-slobodnim-zonama-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o slobodnim zonama u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 25/22",
        "url": "https://fbihvlada.gov.ba/bs/13-zakon-o-slobodnim-zonama-u-federaciji-bosne-i-hercegovine",
        "also": ["https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2022/Zakon-slobodne-zone-bos.pdf"],
        "file": "source.html", "second": "adopted.pdf",
        "read": read,
        "span": ("I. OSNOVNE ODREDBE", "Predsjedavajući"),
        "second_span": ("I. OSNOVNE ODREDBE", "PREDSJEDAVAJUĆI"),
        "differs": [],
        "start": "I. OSNOVNE ODREDBE",
        "published": {"issue": "25/22", "date": "2022-03-31",
                      "source": "act list of Službene novine FBiH 25/22 on sluzbenilist.ba (gazette_toc.py, MH-2256)"},
        "amendments": [],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 25/22 (31. 3. 2022). In force on the eighth day after publication (čl. 30). It replaced the law of the same title, 2/95, 37/04 and "
            "43/04 (ispravka) (čl. 29), which is not in corpus/.",
            "Text: the Government of FBiH's register of laws, Bosnian version of the law as published (fbihvlada.gov.ba, register for 2022, no. 14). Not read on the gazette's pages, which are not free. The text as adopted, "
            "posted by the Parliament of FBiH, is compared word by word on every build: no difference except quotation marks and the space after '(1)' in čl. 9.",
            "The act lists of Službene novine FBiH 1996–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, free zones and customs zones in the title, 2026-12-26, MH-2256) show no act amending 25/22. Issues whose list was not conclusive: none after 25/22 (before it, in 2022: 4, 5). Later hit: the Government's consent to a smaller zone 'Visoko' (78/23).",
            "Kept as printed: 'ugovor … koji sadrže' (čl. 16 st. 3); čl. 28 st. 2 cites 'stava 1. ovoga člana' without parentheses.",
        ],
    },
    "rs": {
        "jurisdiction": "rs",
        "slug": "zakon-o-slobodnim-zonama-republike-srpske",
        "title": "Закон о слободним зонама Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 15/21",
        "url": "https://web.archive.org/web/2023id_/" + VLADARS,
        "also": [SKUPSTINA + "sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/Zakon%20o%20slobodnim%20zonama%20RS_ci.zip",
                 SKUPSTINA + "la/akti/usvojeni-zakoni/zakon-o-slobodnim-zonama-republike-srpske"],
        "file": "gazette.pdf", "second": "adopted.zip",
        "read": read, "repair": repair_rs,
        "span": ("О СЛОБОДНИМ ЗОНАМА РЕПУБЛИКЕ СРПСКЕ", "Број: 02/1-021-116/21"),
        "second_span": ("О СЛОБОДНИМ ЗОНАМА РЕПУБЛИКЕ СРПСКЕ", "Број: 02/1-021-116/21"),
        "differs": [("аутопут,", "ауто-пут,"), ("", "се"), ("се", ""), ("робе", "роба"), ("став", "става"), ("", "су"), ("су", ""),
                    ("робе", "роба"), ("робе", "роба"), ("мјесеци", "мјесеца")],
        "start": "Члан 1.",
        "published": {"issue": "15/21", "date": "2021-02-23",
                      "source": "act list of Službeni glasnik Republike Srpske 15/21 on online.slglasnik.org (gazette_toc.py, MH-2256)"},
        "amendments": [],
        "notes": [
            "Law of the National Assembly of RS, broj 02/1-021-116/21 of 11. 2. 2021, Službeni glasnik Republike Srpske 15/21 (23. 2. 2021). In force on the eighth day after publication (čl. 34). It replaced the Zakon o "
            "slobodnim zonama, 65/03 (čl. 33), which is not in corpus/.",
            "Text: the gazette's pages (Cyrillic, text layer), posted by the Ministry of Economy and Entrepreneurship (vladars.net, Wayback Machine). The National Assembly's adopted text is compared word by word on every build. "
            "It differs in word forms and order only: 'ауто-пут' (čl. 5 st. 1), 'се може састојати' (čl. 5 st. 3), 'роба' for 'робе' (čl. 10 st. 1, čl. 26 st. 1 twice), 'члана 12. става 1.' (čl. 13 st. 1), 'су дужни' "
            "(čl. 24), 'шест мјесеца' (čl. 32).",
            "The act lists of Službeni glasnik Republike Srpske 1992–2026 on online.slglasnik.org (gazette_toc.py --gazette rs, same titles, 2026-12-26, MH-2256) show no act amending 15/21. Issues whose list was not conclusive, from 2021 on: 2021: 3; 2022: 116; 2024: 74, 104. Later hits: the rulebooks of čl. 32 (54/21, 87/21; in corpus/, MH-2257) and the Government's consents to the zones Trebinje (115/21), Gradiška (90/24) and Brod (111/25).",
            "Kept as printed: 'једнице локалне самоуправе' (čl. 13 st. 3 tač. 7).",
        ],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
