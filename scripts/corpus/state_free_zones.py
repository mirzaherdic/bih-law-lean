#!/usr/bin/env python3
"""Ingests the state law on free zones, Zakon o slobodnim zonama u Bosni i Hercegovini (MH-2242).

  python3 scripts/corpus/state_free_zones.py [--offline]        --offline: read the two PDFs in raw/

Službeni glasnik BiH 99/09. The gazette gives no free text of 2009 acts, so the text is the Latin copy posted by the Foreign
Investment Promotion Agency of BiH (FIPA), read from the Wayback Machine. Its text layer gives 'd' for every 'ć'; FIPA's Cyrillic
copy of the same law is read beside it, word by word: it says where a 'd' is a 'ć', and any other difference stops the build.
The build is procurement.py's (build_act). Python 3 standard library.
"""
import argparse
import difflib
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FIPA = "http://www.fipa.gov.ba/publikacije_materijali/zakoni/"
LATIN = "https://web.archive.org/web/20220522194944id_/" + FIPA + "04.08.2016.Zakon%20o%20slobodnim%20zonama%20BiH.pdf"
CYRILLIC = "https://web.archive.org/web/20220303074747id_/" + FIPA + "03.08.2016.Zakon%20o%20slobodnima%20zonama%20BiH.pdf"
START = {"latin": "POGLAVLJE I. ", "cyrillic": "ПОГЛАВЉЕ I. "}
LETTERS = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџш",
                   "a b v g d đ e ž z i j k l lj m n nj o p r s t ć u f h c č dž š".split()))
# the two copies print these differently, and nothing else: the Croatian and the Bosnian/Serbian word for 'article', a stop after 'VII'
SAME = {("Članak", "Član"), ("VII.", "VII")}


def latin(text: str) -> str:
    """Cyrillic to Latin; a word in capitals keeps capital digraphs ('ПОГЛАВЉЕ' → 'POGLAVLJE')."""
    def word(w: str) -> str:
        out = "".join(LETTERS.get(c) or (LETTERS[c.lower()].capitalize() if c.lower() in LETTERS else c) for c in w)
        return out.upper() if len(w) > 1 and w.isupper() else out
    return " ".join(word(w) for w in text.split())


def pdf(url: str, name: str, offline: bool) -> list[str]:
    path = procurement.folder(ACT) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return labour_bylaws.text_lines(ACT, path.read_bytes())


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = pdf(LATIN, "latin.pdf", offline)
    other = pdf(CYRILLIC, "cyrillic.pdf", offline)
    lines = lines[next(i for i, x in enumerate(lines) if x.startswith(START["latin"])):]
    first = next(i for i, x in enumerate(other) if x.startswith(START["cyrillic"]))
    last = next(i for i, x in enumerate(other) if x.startswith("ПСБиХ, број 453/09"))
    a = [(n, w) for n, x in enumerate(lines) for w in x.split()]
    b = [w for x in other[first:last] for w in latin(x).split() if set(w) != {"_"}]
    words = [w for _, w in a]
    fixed, changed = list(words), {}
    for op, i, j, k, m in difflib.SequenceMatcher(None, words, b, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        if op != "replace" or j - i != m - k:
            raise SystemExit(f"the copies differ: {words[i:j]} / {b[k:m]}")
        for n, (x, y) in enumerate(zip(words[i:j], b[k:m]), i):
            if x != y and x == y.replace("ć", "d"):
                fixed[n] = y
                changed[y.strip(",.")] = changed.get(y.strip(",."), 0) + 1
            elif (x, y) not in SAME:
                raise SystemExit(f"the copies differ: {x} / {y}")
    out: list[list[str]] = [[] for _ in lines]
    for (n, _), w in zip(a, fixed):
        out[n].append(w)
    text = [" ".join(x) for x in out]
    i = next(i for i, x in enumerate(text) if x.startswith("29/02, 12/04 i 88/07"))   # čl. 17: a page's line break
    text[i - 1:i + 1] = [text[i - 1] + " " + text[i]]
    return text, ["The Latin copy's text layer gives 'd' for every 'ć'; restored where the Cyrillic copy has 'ћ' "
                  f"({sum(changed.values())}×): " + ", ".join(sorted(changed)) + ". čl. 17: a line broken inside the citation joined."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-slobodnim-zonama-u-bosni-i-hercegovini",
    "title": "Zakon o slobodnim zonama u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 99/09",
    "url": LATIN,
    "read": read,
    "also": [CYRILLIC, "https://www.parlament.ba/law/LawDetails?lawId=842"],
    "published": {"issue": "99/09", "date": "2009-12-22",
                  "source": "act list of Službeni glasnik BiH 99/09 on sluzbenilist.ba (gazette_toc.py, MH-2242)"},
    "start": "POGLAVLJE I. ",
    "amendments": [],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, PSBiH broj 453/09 of 7. 12. 2009, Službeni glasnik BiH 99/09 (22. 12. 2009; the Assembly's page on the law, lawId=842, gives the same number). "
        "In force on the eighth day after publication (čl. 21). It replaced the law of the same title, 3/02 and 13/03 (čl. 19 st. 1), which is not in corpus/.",
        "Text: NOT read on the gazette's pages, which are not free (sluzbenilist.ba lists the act without its text; the issue's PDF needs a subscription; parlament.ba posts no file). It is the copy in "
        "Latin script posted by the Foreign Investment Promotion Agency of BiH (FIPA, a state body), whose site does not answer from the runner, so read from the Wayback Machine. FIPA's copy in Cyrillic, "
        "with the Assembly's number, date and signatures, was compared word by word on every build: the two differ only in 'Članak' / 'Član' above the articles and a full stop after 'POGLAVLJE VII'. "
        "Neither copy names its language edition; the Latin one has 'Članak' above the articles and 'član' in the text.",
        "The Council of Ministers' bill (parlament.ba, 2009, a scan, archived) was read beside it: the same 21 articles, reworded in places. Of substance the adopted text has 24 months where the bill had 12 (čl. 12, 15 "
        "st. 1 tač. a), three months where it had six (čl. 20), čl. 19 st. 2 (new), čl. 10 st. 3 only for zones in ports, more gazette numbers in čl. 8 st. 2, and čl. 13 and 14 in čl. 18 st. 1 where the bill miscited 12 and 13.",
        "The act lists of Službeni glasnik BiH 2002–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih, free zones and customs zones in the title, 2026-12-26, MH-2242) show no act amending 99/09. Issues "
        "whose list was not conclusive, from 99/09 on: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, "
        "11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
        "čl. 1 cites the customs policy law 57/04, 51/06 and 93/08, which 58/15 replaced from 1. 8. 2022 (58/15 čl. 277); the law was not adapted.",
        "Kept as printed: 'Korisnici slobodne zone obavljanju djelatnost' (čl. 5 st. 2); a full stop after čl. 18 st. 1 tač. b, before tač. c.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
