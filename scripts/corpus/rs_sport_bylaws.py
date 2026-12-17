#!/usr/bin/env python3
"""Ingests the implementing bylaws of the RS Zakon o sportu Republike Srpske (79/20, corpus/rs/zakon-o-sportu-republike-
srpske) that were read for the health care of athletes (MH-439).

  python3 scripts/corpus/rs_sport_bylaws.py [--offline] [--list]

Acts:
  - Правилник о здравственој заштити спортиста (Službeni glasnik Republike Srpske 47/21), the rulebook of the law's
    čl. 121 st. 2, adopted by the Minister of Health and Social Protection with the consent of the Minister of Family,
    Youth and Sport.

Source: the whole issue 47/21 of Službeni glasnik Republike Srpske (24 pages, with a text layer in Cyrillic, extracted by
pdf_text.py) as posted by the Sportski savez Republike Srpske (the sports association of Republika Srpska) at
ssrepublikesrpske.org/files/broj_47_21.pdf. The Ministry of Family, Youth and Sport posts the issue's pages 8–10 with the
rulebook on vladars.net (mpos/Documents/'Правилник о здравственој заштити спортиста_237941966.pdf'), but vladars.net
refuses connections from the runner and the Wayback Machine has no capture of that file (checked 2026-12-17); its first
page's running header, as a web search indexes it ('8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 47 24.5.2021. 889'), is
the header of page 8 of this file, where the rulebook (item 889) begins. The act is cut from its enacting sentence ('На
основу члана 121. …', kept as "preambula") to its signature line ('Број: 11/04-020-3/21'), the build shared with the
labour and health insurance bylaws (labour_bylaws.build). --offline re-splits the PDF already in
corpus/rs/<slug>/raw/source.pdf; the file's SHA-256 is checked either way.
"""
import argparse
import hashlib
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import health_insurance_bylaws as hib  # noqa: E402  (note_mixed_script)
import labour_bylaws as lb  # noqa: E402

ISSUE_47_21 = "https://ssrepublikesrpske.org/files/broj_47_21.pdf"
ISSUE_47_21_SHA256 = "b75a7fb9be180a6e3b02d9b18cccc958f279326b4a42503bfec146b341e2136c"
MINISTRY_COPY = ("https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpos/Documents/"
                 "Правилник о здравственој заштити спортиста_237941966.pdf")
LAW = "Zakon o sportu Republike Srpske (RS; corpus/rs/zakon-o-sportu-republike-srpske)"

ACTS = [
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-zdravstvenoj-zastiti-sportista",
        "title": "Правилник о здравственој заштити спортиста",
        "gazette": "Službeni glasnik Republike Srpske 47/21",
        "law": "Zakon o sportu Republike Srpske čl. 121 st. 2",
        "url": ISSUE_47_21,
        "sha256": ISSUE_47_21_SHA256,
        "start": "На основу члана 121. Закона о спорту Републике Српске",
        "end": "Број: 11/04-020-3/21",
        "corrections": [("Астрандов тест на бициклергометру, спироергометрија), као", "Астрандов тест на "
                         "бицикл-ергометру, спироергометрија), као", "a compound hyphenated at a line end ('бицикл-' / "
                         "'ергометру'), which the text layer joins without its hyphen; čl. 6 tač. 7 prints "
                         "'бицикл-ергометру' inside a line")],
        "published": {"issue": "47/21", "date": "2021-05-24",
                      "source": "act list of Službeni glasnik Republike Srpske 47/21 (gazette_toc.py, "
                                "online.slglasnik.org: '047/2021 [24. мај 2021.] МИНИСТАРСТВО ЗДРАВЉА И СОЦИЈАЛНЕ "
                                "ЗАШТИТЕ Правилник о здравственој заштити спортиста')"},
        "notes": [
            "Bylaw of the RS Minister of Health and Social Protection, with the consent of the Minister of Family, Youth "
            "and Sport, under " + LAW + " čl. 121 (the law's čl. 121 st. 2 leaves the manner, kind, scope and frequency "
            "of systematic examinations of athletes to this rulebook) and the Zakon o republičkoj upravi čl. 76 st. 2, "
            "21 April 2021 (Број: 11/04-020-3/21, signed Dr Alen Šeranić); item 889 of Službeni glasnik Republike "
            "Srpske 47/21 (24. 5. 2021), pp. 8–9; in force on the eighth day after publication (čl. 16). It repealed "
            "the Правилник о здравственом надзору и здравственој заштити над лицима која се организовано баве "
            "систематским физичким вјежбањем и спортским активностима, 28/02 (čl. 15), which is not ingested.",
            "Text: the whole issue 47/21 as posted by the Sportski savez Republike Srpske (the sports association of "
            "Republika Srpska; " + ISSUE_47_21 + ", read 2026-12-17, SHA-256 " + ISSUE_47_21_SHA256 + "; 24 pages, "
            "PDF created 24 May 2021, the day of the issue). It is not a government site: the Ministry of Family, Youth "
            "and Sport posts the same pages (" + MINISTRY_COPY + "), but vladars.net refuses connections from the "
            "runner and the Wayback Machine has no capture of the file (2026-12-17). The running header of the "
            "Ministry file's first page, as a web search indexes it ('8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 47 "
            "24.5.2021. 889'), is the header of page 8 of this file, where the rulebook begins; the text itself could "
            "not be compared with the Ministry's copy. The PDF has a text layer (Cyrillic, extracted by pdf_text.py); "
            "the other acts of the issue are cut off.",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2021–2026 (gazette_toc.py --gazette rs "
            "--match SPORTIST, read 2026-12-17; issues listing no act and not conclusive from their PDF: 3/21, 116/22, "
            "74/24, 104/24) list no amending act and no correction of this rulebook (only the separate Правилник о "
            "категоризацији спортова, спортиста и спортских стручњака и стручњака у спорту, 56/21, and its amendments).",
            "The rulebook has no article headings and no division titles; čl. 1–6, 12, 14–16 have no numbered "
            "paragraphs (one paragraph each, list items joined by newlines); čl. 14 tač. 6 prints a blank line for the "
            "reason ('због _____________ (навести разлог)'), kept as published.",
        ],
    },
]


def check_source(act: dict, offline: bool) -> None:
    """The SHA-256 of the issue's PDF, so a changed file on the association's site is noticed."""
    raw = lb.source(act, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{act['slug']}: source SHA-256 {digest}, expected {act['sha256']}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the PDF in raw/ instead of downloading")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        check_source(act, args.offline)
        if args.list:
            print("\n".join(lb.source_lines(act, True)))
            continue
        lb.build(act, True)
        hib.note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
