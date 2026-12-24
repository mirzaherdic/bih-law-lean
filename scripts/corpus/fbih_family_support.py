#!/usr/bin/env python3
"""Ingests the FBiH Zakon o materijalnoj podršci porodicama s djecom (52/22) with the amending law 58/24 (MH-1537).

  python3 scripts/corpus/fbih_family_support.py [--offline]

Both texts are the pages of the Government of FBiH's register of laws, read from the Wayback Machine because the site
answers the runner with a page that asks for a browser. The amending law is applied by
scripts/corpus/amendments/fbih-<slug>.json. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SITE = "https://fbihvlada.gov.ba/"
LAW = "29-zakon-o-materijalnoj-podrsci-porodicama-s-djecom-u-federaciji-bosne-i-hercegovine"
AMENDING = "13-zakon-o-izmjenama-i-dopunama-zakona-o-materijalnoj-podrsci-porodicama-s-djecom-u-federaciji-bosne-i-hercegovine"
ADOPTED = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2024/Zakon_mat_podr%C5%A1ka_bos.pdf"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 52/22 (1. 7. 2022); in force on the eighth day after "
    "publication and applied from three months after that (čl. 50).",
    "Text: the Bosnian page of the Government of FBiH's register of laws, its copy of the law as published, not a gazette page. The site "
    "answers the runner only with a page that asks for a browser (2026-12-24), so the page was read from the Wayback Machine (snapshots "
    "of 28. 1. 2023 and, for 58/24, 23. 1. 2025). Consolidated here; no official consolidated text was found.",
    "Compared (MH-1537): the register's Bosnian and Croatian texts of 52/22 have the same 50 articles with the same numbers (paragraphs, "
    "cited articles, time limits, percentages, fines) in each; words were not compared. The register's text of 58/24 agrees word for "
    "word with the Parliament's PDF of the law as adopted.",
    "Amending law 58/24 (26. 7. 2024), in force on the eighth day after publication and applied from a month after that (čl. 10): čl. 4, 5, "
    "13 and 15 replaced, čl. 9 st. 3, 12 st. 2, 16 and 24 changed. Its čl. 9 is not in the text: requests filed before it entered into force and not yet "
    "decided are decided under it; first-instance decisions made before are aligned with it 'od datuma do kojega je istima priznato pravo'.",
    "Act lists of Službene novine FBiH 2022-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24): 52/22 and 58/24, and the "
    "Pravilnik o potrebnoj dokumentaciji za ostvarivanje prava na dječji dodatak 69/22 (not ingested); no other amending act. Issues "
    "2022/004 and 005 were not conclusive.",
    "Kept as published: 'vanbracne' (čl. 4 as first published), 'odrebama' (čl. 39), 'krivičnoa' "
    "(čl. 41), and both 'dječji' and 'dječiji dodatak' (the second in čl. 36, 48 and in the articles 58/24 replaced). 58/24 prints the number of čl. 12 "
    "st. 2 as '(2 Bez obzira'; it is written '(2)'. Čl. 16 item d) (no proof in the prescribed time) stayed after 58/24 replaced "
    "the renewal duty of čl. 15 st. 3 and 4 by a yearly check by the authority; čl. 44 st. 1 speaks of an amount set by a decision of the "
    "Government of the Federation 'u skladu s članom 33', which itself sets the amounts.",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines, with the paragraphs and list items it runs together put on lines of their own."""
    out: list[str] = []
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        line = re.sub(r"(?<=[.:;])(?=\((?:[2-9]|1\d)\) )", "\n", line)
        line = re.sub(r"(?<=[:;])(?=[a-h]\) )", "\n", line)
        line = re.sub(r"(?<=naplaćuju ulaznice i)(?=d\) )", "\n", line)   # čl. 33
        out += line.split("\n")
    out, joined = labour_bylaws.join_continuations(out)
    if len(joined) != 2:   # čl. 38
        raise SystemExit(f"lines joined: {joined}")
    return out, ["Lines the page breaks inside a sentence joined: " + "; ".join(joined) + ".", "The register's page runs the paragraphs and list items of čl. 10 to 41 together ('… su:a) Dječji dodatak;b) …'); each is on a "
                 "line of its own here."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-materijalnoj-podrsci-porodicama-s-djecom",
    "title": "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 52/22, 58/24",
    "url": f"https://web.archive.org/web/20230128225156id_/{SITE}bs/{LAW}",
    "read": read,
    "start": "DIO PRVI: OSNOVNE ODREDBE",
    "end": "Predsjedavajući",
    "amendments": [{"act": "58/24", "file": "58-24.html",
                    "url": f"https://web.archive.org/web/20250123011350id_/http://fbihvlada.gov.ba/bs/{AMENDING}"}],
    "also": [f"{SITE}bs/{LAW}", f"{SITE}bs/{AMENDING}", f"https://web.archive.org/web/20230401162959id_/{SITE}hr/{LAW}", ADOPTED],
    "notes": NOTES,
    "published": {"issue": "52/22", "date": "2022-07-01",
                  "source": "act list of Službene novine FBiH 52/22 on sluzbenilist.ba (gazette_toc.py, MH-1537)"},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
