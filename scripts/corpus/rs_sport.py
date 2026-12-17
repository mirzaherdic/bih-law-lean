#!/usr/bin/env python3
"""Ingests the RS Zakon o sportu Republike Srpske (79/20; MH-433, for candidate BIH-0151: what the sports law says about
the health care of athletes).

  python3 scripts/corpus/rs_sport.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), and none is needed: the act lists of
Službeni glasnik Republike Srpske 2020-2026 show no amending act (gazette_toc.py --match SPORT, read 2026-12-16). The
act is built by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, DOCX in a ZIP)
is split, compared word by word with the gazette page, then with case and punctuation too, and corrected to the
gazette's wording.

The gazette page: the pages of issue 79/20 that print the act (Cyrillic, text layer), as posted by the High Judicial and
Prosecutorial Council of BiH (portalfo1.pravosudje.ba, 'Zakon o sportu RS-79-2020.pdf').

  zakon-o-sportu-republike-srpske   79/20 (in force 1 January 2021, čl. 174).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
HJPC = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"

NOTES = [
    "Not an official consolidated text, but none is needed: the act is the original Zakon o sportu Republike Srpske "
    "(Službeni glasnik Republike Srpske 79/20, 7 August 2020, adopted 22 July 2020, Broj: 02/1-021-676/20, in force on "
    "1 January 2021, čl. 174) with no amending act. The act lists of Službeni glasnik Republike Srpske 2020-2026 "
    "(scripts/corpus/gazette_toc.py --gazette rs --match SPORT, read 2026-12-16) list no Zakon o izmjenama i dopunama "
    "of this act and no decision of the Constitutional Court of Republika Srpska on it (issues listing no act and not "
    "conclusive from their PDF: 113/20, 3/21, 116/22, 74/24, 104/24); the National Assembly's list of adopted laws "
    "(full-text filter 'sportu', read 2026-12-16) shows this law and the amending law 73/08 of the earlier law only.",
    "Which act: čl. 173 repealed the earlier Zakon o sportu ('br. 4/02, 66/03, 73/08 i 102/08'), which is not ingested; "
    "čl. 171 st. 5 keeps the bylaws made under it in force, where they do not conflict with this act, until the bylaws "
    "of čl. 171 st. 1-4 are adopted.",
    "Sources. The text is the Assembly's adopted Latin text (narodnaskupstinars.net, law page 'Zakon o sportu Republike "
    "Srpske', gazette 79/20, dated 24.08.2020; 'Pr zakona o sportu RS - lat_la.zip', DOCX; its paragraph and item numbers "
    "are Word list numbering). Its closing line gives 'Broj: 02/1-021-576/20' where the gazette prints "
    "'02/1-021-676/20'; the gazette's number is recorded here. The Cyrillic attachment ('… - cir_ci.zip') is a legacy "
    ".doc and was not used.",
    "Checked against the 79/20 gazette page: the issue's pages printing the act (Cyrillic, text layer, with its "
    "promulgation decree, Ukaz 01-020-2227/20) as posted by the High Judicial and Prosecutorial Council of BiH "
    "(portalfo1.pravosudje.ba/vstvfo-api/vijest/download/88052, 'Zakon o sportu RS-79-2020.pdf'). The issue's masthead "
    "falls inside čl. 6 and is left out. The comparison after transliteration (whitespace, hyphens, case and punctuation "
    "ignored) and the strict one keeping case and the marks . , ; : ( ) / (rs_education.py 'strict', strict_words; "
    "quotation marks, hyphens and dashes are not compared) found the differences listed in rs_sport.py CORRECTIONS, each "
    "corrected to the gazette. 'python3 scripts/corpus/rs_sport.py --compare' prints every word difference, including "
    "extraction artefacts.",
    "Language as published: ijekavian. Every article has a title ('heading'); the chapter titles 'GLAVA …' and their "
    "numbered sub-titles are recorded as 'part' or 'section' as the splitter reads them. Articles whose paragraphs the "
    "source does not number have one paragraph each, their list items joined by newlines.",
]

# (article, paragraph number or title field, the adopted text's words, the gazette's words): filled from the comparison.
CORRECTIONS = rs_education.gazette_corrections([
    ("čl. 1", 1, "Ovim zakonom uređuje se sistem", "Ovim zakonom uređuju se sistem"),
    ("čl. 10", 1, "od opšteg intresa", "od opšteg interesa"),
    ("čl. 12", 1, "u sportu obavzni su", "u sportu obavezni su"),
    ("čl. 14", 1, "U cilju obezbjeđenja", "S ciljem obezbjeđenja"),
    ("čl. 14", 1, "te u cilju zaštite", "te s ciljem zaštite"),
    ("čl. 21", 1, "koja obuhata sportsku", "koja obuhvata sportsku"),
    ("čl. 21", 1, "odvija u cilju zadovoljenja", "odvija s ciljem zadovoljenja"),
    ("čl. 30", 3, "organizacija nija zaključila", "organizacija nije zaključila"),
    ("čl. 31", 3, "organizacija utvrđuje se:", "organizacija utvrđuju se:"),
    ("čl. 32", 1, "pravilima, utvrđuje se:", "pravilima, utvrđuju se:"),
    ("čl. 47", 1, "više ogranizacionih dijelova", "više organizacionih dijelova"),
    ("čl. 52", 5, "uz sagalasnost roditelja", "uz saglasnost roditelja"),
    ("čl. 53", 4, "niti nasljediti.", "niti naslijediti."),
    ("čl. 70", 3, "Registarcionu prijavu", "Registracionu prijavu"),
    ("čl. 78", 1, "osnivačkim aktim ili", "osnivačkim aktom ili"),
    ("čl. 85", 1, "članova sporskog udruženja", "članova sportskog udruženja"),
    ("čl. 96", 3, "ovjerenu foto-kopiju", "ovjerenu fotokopiju"),
    ("čl. 108", 1, "oblasti sporta se smatra:", "oblasti sporta smatra se:"),
    ("čl. 108", 1, "školskih i studenstih takmičenja", "školskih i studentskih takmičenja"),
    ("čl. 110", 1, "odnose na publiciteta programa.", "odnose na publicitet programa."),
    ("čl. 111", 6, "kontinuirane edukcije", "kontinuirane edukacije"),
    ("čl. 112", 1, "bude u postuku likvidacije", "bude u postupku likvidacije"),
    ("čl. 112", 1, "potrebne za ralizaciju", "potrebne za realizaciju"),
    ("čl. 112", 1, "sredstava budžeta Repulike", "sredstava budžeta Republike"),
    ("čl. 116", 2, "iz pojednih stručnih", "iz pojedinih stručnih"),
    ("čl. 117", 2, "na zahtjev namanje tri", "na zahtjev najmanje tri"),
    ("čl. 118", 2, "promotivni i markentiški", "promotivni i marketinški"),
    ("čl. 120", 5, "se sprovode u cilju kontrole", "se sprovode s ciljem kontrole"),
    ("čl. 126", 5, "u evidenciji prijaviljuju se", "u evidenciji prijavljuju se"),
    ("čl. 127", 1, "ovim zakonom, su:", "ovim zakonom, jesu:"),
    ("čl. 128", 2, "Sportisti, državljanu Republike", "Sportisti, državljaninu Republike"),
    ("čl. 133", 1, "pravo na navčanu naknadu", "pravo na novčanu naknadu"),
    ("čl. 136", 2, "Strategijom se utvrđuje:", "Strategijom se utvrđuju:"),
    ("čl. 151", 1, "naselja, obaveno se planira", "naselja, obavezno se planira"),
    ("čl. 163", 1, "sportska oranizacija ili", "sportska organizacija ili"),
    ("čl. 163", 1, "štete za sportsite,", "štete za sportiste,"),
    ("čl. 166", 1, "sporta koja su registrovana prije stupanja na snagu ovog zakona, dužna su",
     "sporta koji su registrovani prije stupanja na snagu ovog zakona dužni su"),
    ("čl. 166", 2, "stavu 1. ovog člana, gube", "stavu 1. ovog člana gube"),
    ("čl. 168", 1, "u skladu sa važećim Zakonom", "u skladu sa važećim zakonom"),
    ("čl. 100", 1, "u skladu sa ovim zakonom", "u skladu sa ovim zakonom."),
    # article titles: the gazette writes 'Zakon' in capitals where a title means this act
    ("čl. 19", "heading", "uređuju zakonom", "uređuju Zakonom"),
    ("čl. 166", "heading", "odredbama zakona", "odredbama Zakona"),
    ("čl. 173", "heading", "važenja zakona", "važenja Zakona"),
    ("čl. 174", "heading", "snagu zakona", "snagu Zakona"),
])

ACTS = [
    {
        "slug": "zakon-o-sportu-republike-srpske",
        "title": "Zakon o sportu Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 79/20",
        "recipe": "rs_sport.py",
        "strict": True,
        "title_above": True,
        "published": {"issue": "79/20", "date": "2020-08-07",
                      "source": "masthead of Službeni glasnik Republike Srpske 79/20 ('Петак, 7. август 2020. године')"},
        "base": {"act": "79/20", "url": ASSEMBLY + "Pr%20zakona%20o%20sportu%20RS%20-%20lat_la.zip",
                 "file": "Pr_zakona_o_sportu_RS_-_lat_la.zip"},
        "gazette_pages": {
            "79/20": {"url": HJPC + "88052", "file": "Zakon_o_sportu_RS-79-2020.pdf",
                      "start": "ЗАКОН\nО СПОРТУ РЕПУБЛИКЕ СРПСКЕ", "end": "Број: 02/1-021-676/20",
                      # the issue's masthead, printed inside čl. 6
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "552-030-00026976-18")]},
        },
        "amendments": [],
        "corrections": CORRECTIONS,
        "notes": NOTES,
        "norms_partial": (
            "MH-433: norms extracted only for the provisions on athletes and their health care, read for candidate "
            "BIH-0151: čl. 21 (definitions), 24, 30, 31, 33, 35, 38, 44, 108, 120-124, 148, 159, 172, and the items of "
            "the penal articles on those provisions (čl. 163 st. 1 tač. 1, 2, 15, 22 and st. 2; čl. 164 st. 1 tač. 11 "
            "and st. 2; čl. 165 tač. 1 and 5). Every paragraph and item of the other listed articles has a norm; the rest "
            "of the act is not extracted."),
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
