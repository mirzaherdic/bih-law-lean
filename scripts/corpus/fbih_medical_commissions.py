#!/usr/bin/env python3
"""Ingests the FBiH rulebook on the work of the medical commissions for veterans (Službene novine FBiH 41/04; MH-1654).

  python3 scripts/corpus/fbih_medical_commissions.py [--offline]

The text is the copy of the Federal Ministry for veterans, read from the Wayback Machine (its site asks for a browser), and
is checked word for word against the Ministry's Word file of 2020. The amendments 29/11, 63/15, 22/16 and 44/18 and the later
rulebooks 62/23 and 21/24 were found by title only: nothing is applied. Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_veterans  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PDF = fbih_veterans.archived("20220106205930", "2004/05/Pravilnik-o-radu-ljekarskih-komisija.pdf")
DOCX = fbih_veterans.archived("20210521161850", "2020/05/Pravilnik-o-radu-ljekarskih-komisija.docx")
END = "Broj:"


def words(text: str) -> str:
    return re.sub(r"\s+", "", text)


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = procurement.folder(act) / "raw"
    if not offline:
        raw.mkdir(parents=True, exist_ok=True)
        for name, url in (("source.pdf", PDF), ("2020.docx", DOCX)):
            (raw / name).write_bytes(labour_bylaws.fetch(url))
    lines = [line.replace("Ď", "đ") for line in labour_bylaws.text_lines(act, (raw / "source.pdf").read_bytes())]
    lines = lines[lines.index("Član 1."):lines.index(END)]
    # The PDF breaks this compound at a line end, where the hyphen was read as a word break; the Word file has it whole.
    lines = [line.replace("boračkoinvalidsku", "boračko-invalidsku") for line in lines]
    word = fbih_veterans.docx_text(raw / "2020.docx")
    word = word[word.index("Član 1."):word.index(END)]
    if words("".join(lines)) != words(word):
        raise SystemExit("the PDF and the Word file of 2020 differ")
    return lines, []


def finish(act: dict, articles: list[dict]) -> list[str]:
    """No paragraph is numbered and the rulebook cites them by position ('stav 1. ovog člana'): one entry per paragraph."""
    for a in articles:
        out: list[str] = []
        for line in (line for p in a["paragraphs"] for line in p.split("\n")):
            if out and re.match(r"\d\) |[•–-] ", line):
                out[-1] += "\n" + line
            else:
                out.append(line)
        a["paragraphs"] = out
    return []


ACT = {
    "slug": "pravilnik-o-radu-ljekarskih-komisija-u-postupku-za-ostvarivanje-prava-po-zakonu-o-pravima-branilaca-i-clanova-njihovih-porodica",
    "title": "Pravilnik o radu ljekarskih komisija u postupku za ostvarivanje prava po Zakonu o pravima branilaca i članova njihovih porodica",
    "jurisdiction": "fbih",
    "rank": "bylaw",
    "gazette": "Službene novine Federacije BiH 41/04 (29/11, 63/15, 22/16, 44/18 not included; later rulebooks of the same subject 62/23, 21/24)",
    "url": PDF,
    "also": [DOCX],
    "amendments": [],
    "start": "Član 1.",
    "read": read,
    "fix": finish,
    "published": {"issue": "41/04", "date": "2004-07-31", "source": "act list of Službene novine FBiH 41/04 on sluzbenilist.ba (gazette_toc.py, MH-1654)"},
    "notes": [
        "Rulebook of the Federal Minister for veterans and disabled veterans under čl. 55 st. 1 of the Zakon o pravima branilaca i članova njihovih porodica "
        "(33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica), Službene novine Federacije BiH 41/04 (31. 7. 2004); in force on the day after "
        "publication (čl. 28), applied from the start of application of that law (čl. 26).",
        "**Possibly replaced, and not the text in force**: the act lists name two later rulebooks of the Ministry titled 'Pravilnik o radu ljekarskih komisija', "
        "62/23 (16. 8. 2023, amended by 83/23, 27. 10. 2023) and 21/24 (20. 3. 2024, with the addition 16/25, 5. 3. 2025). Their texts were not found, so "
        "it is not known which of them ended 41/04, nor when. Do not cite a provision as the law in force after 16. 8. 2023 before they are read.",
        "**Amendments not included**: 29/11 (25. 5. 2011), 63/15 (14. 8. 2015), 22/16 (23. 3. 2016) and 44/18 (6. 6. 2018), each 'Pravilnik o izmjenama i "
        "dopunama', were found by title only (MH-1654; corpus/sources/fbih--social-protection.md). Which articles they change is not known, so the text is that of "
        "2004 only. A court judgment of 2022 or later (portalfo1.pravosudje.ba, download 92918) speaks of an objection to the commission's finding under "
        "čl. 4 of 63/15, and of čl. 1 st. 1 of an amending rulebook whose gazette it does not name (no percentage under 20 % for wounded and captured members of the Armed "
        "Forces); that is what the judgment says, not the gazette's text.",
        "**Not a gazette page**: the text is the Ministry's own copy (a PDF made from Word, without number and date), as the Wayback Machine keeps it, since "
        "fmbi.gov.ba answers scripts with a browser check. The Ministry's Word file of 2020 has the same words, so it is the text of 2004 too, not a consolidated one "
        "(the recipe compares them). Compare with the gazette page before a finding quotes it.",
        "The forms no. 1, 2 and 3 (čl. 8 and 23) are not in the Ministry's copies.",
        "The sign 'Ď' of the PDF is read as 'đ'; 'boračko-invalidsku' (čl. 13) has its hyphen from the Word file, as the PDF breaks the line there.",
        "Kept as in the copies: 'dostvljaju' (čl. 9), 'dodtak' (čl. 12), 'komije' (čl. 14), 'komisja' (čl. 17), 'komisje' (čl. 23), 'pomoći' for 'pomoć' (čl. 21), "
        "'Brčo Distrikt' (čl. 24), 'Služben novine' (čl. 26). Their title prints 'LJEKARASKIH'; the title here is the gazette act list's.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    offline = parser.parse_args().offline
    act = {**ACT, "read": lambda a, _: read(a, offline)}
    procurement.build_act(act, True)   # read() has downloaded the sources
    return 0


if __name__ == "__main__":
    sys.exit(main())
