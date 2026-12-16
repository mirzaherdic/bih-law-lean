#!/usr/bin/env python3
"""Ingests implementing bylaws of the pension and disability insurance laws (roadmap phase 4, pensions sweep, stage 1b;
MH-130).

  python3 scripts/corpus/pension_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws of the laws ingested by MH-129 and MH-393 (the FBiH and the RS Zakon o penzijskom i invalidskom
osiguranju; the state and Brčko District have no such law) that are freely available from an official source. The
survey of the legal orders, with what could not be read and why, is in corpus/SOURCES.md ("Pension and disability
insurance bylaws (MH-130)").

Source (RS): the gazette pages of Službeni glasnik Republike Srpske that the RS Ministry of Labour and Veterans' and
Disabled Persons' Protection posts in its folder mpb/PAO/Documents on vladars.net. The site does not answer from the
runner, so the PDFs are read from the Wayback Machine (snapshot URLs below), as labour_bylaws.py does. Each PDF is a page
range of the gazette issue with a text layer (Cyrillic, extracted by pdf_text.py); other acts of the same pages are cut
off (labour_bylaws.cut: from the enacting sentence, kept as the entry "preambula", to the signature line 'Број: …', and
`drop` for annex rows the two-column layout puts among the articles). The 45/14 amendment is applied by amend.py
(scripts/corpus/amendments/rs-<slug>.json), its text checked against its gazette page.

Not ingested here, and why (corpus/SOURCES.md): the RS Уредба о медицинском вјештачењу у пензијском и инвалидском
осигурању of 71/23 (it presumably replaces 2/13; the only copies, the Ministry's and the Pension Fund's, are 'Print to
PDF' files whose Cyrillic is drawn as outlines, and the Wayback Machine holds them cut at 1 and 5 MiB), the 103/25
amendments of the two lists (not found), and the FBiH bylaws (scans, or not found).

Annexes printed after an act's signature (the lists of professional diseases and of bodily impairments, the methodology)
are not ingested; each act's notes say so. --offline re-splits the originals already downloaded to
corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (source, cut, joins, corrections, amendments and the build are shared)

MPB_LIST = "https://web.archive.org/cdx/search/cdx?url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/&matchType=prefix"
RS_SOURCE = ("Text: the gazette pages as posted by the RS Ministry of Labour and Veterans' and Disabled Persons' Protection "
             "in its folder mpb/PAO/Documents on vladars.net (listed by the Wayback Machine, " + MPB_LIST + ", read "
             "2026-12-16, MH-130); vladars.net does not answer from the runner, so the PDF was read from the Wayback "
             "Machine snapshot named in source_urls. The PDF has a text layer (Cyrillic, extracted by pdf_text.py); the "
             "gazette number and date are those of the pages' running headers.")
RS_TOC = ("the act lists of Službeni glasnik Republike Srpske 2012–2026 (gazette_toc.py --gazette rs --match VJESTACENJ "
          "--match 'UVECANIM TRAJANJEM' --match 'PROFESIONALNIH BOLESTI' --match 'TJELESNIH OSTECENJA' --match PENZIJ "
          "--match INVALIDSK, read 2026-12-16, MH-130; 1 791 issues; issues that list no act and whose PDF was not "
          "conclusive: 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; "
          "2024/074, 104)")
AMENDED_103_25 = ("**Not applied: the Правилник о измјени Правилника о Листи {} (Službeni glasnik Republike Srpske 103/25, "
                  "25. 11. 2025)**, listed by " + RS_TOC + "; its text was not found on a free official site "
                  "(neither the Ministry's folder nor the Pension Fund's uploads in the Wayback Machine hold a copy; MH-130), so this "
                  "is the text of 84/18 as published. The amendment changes one provision ('о измјени'), possibly the "
                  "list in Прилог 1, which is not ingested; until it is read, any article here may be out of date.")
LAW = "Zakon o penzijskom i invalidskom osiguranju (RS; corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju)"


def rs_act(slug: str, title: str, gazette: str, law: str, snapshot: str, file: str, start: str, end: str,
           notes: list[str], **extra) -> dict:
    act = lb.rs_act(slug, title, gazette, law, snapshot, file, start, end, notes, **extra)
    act["notes"] = notes[:1] + [RS_SOURCE] + notes[1:]
    return act


ACTS = [
    rs_act(
        "pravilnik-o-postupku-utvrdjivanja-radnih-mjesta-na-kojima-se-staz-osiguranja-racuna-sa-uvecanim-trajanjem",
        "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
        "Službeni glasnik Republike Srpske 57/13, 45/14", LAW + " čl. 34 st. 8",
        "20180821002717", "Pravilnik-Radna-mjesta-uvecani-staz.pdf",
        "На основу члана 34. став 8. Закона о пензијском и инвалидском осигурању", "Број: 16-020-30/2013",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under " + LAW + " čl. 34 "
            "st. 8 (the procedure for establishing and reviewing the jobs on which insurance periods count with "
            "increased duration, the kinds of risk, the documentation and the conditions for the authorised "
            "organisations), 26 June 2013; in force on the eighth day after publication (čl. 16). Službeni glasnik "
            "Republike Srpske 57/13 (8. 7. 2013).",
            "Прилог 1 (the methodology for the analysis and opinion, čl. 4 st. 2) is not ingested.",
            "Amended by the Правилник о допуни Правилника о поступку утврђивања радних мјеста на којима се стаж "
            "осигурања рачуна са увећаним трајањем (Službeni glasnik Republike Srpske 45/14, 3. 6. 2014, p. 38; posted in "
            "the same folder, 'Pravilnik-Radna-mjesta-uvecani-staz-Izmjena1.pdf'; in force on the eighth day after "
            "publication, its čl. 2), which inserts čl. 12a; applied here.",
            "Amendments: " + RS_TOC + " list 57/13, 45/14 and no other act amending or replacing it.",
            "Kept as printed: 'равизију' (čl. 12, for 'ревизију').",
        ],
        joins=["(2) Евиденције из става 1. овог члана воде послодавац"],
        amendments=[{"act": "45/14", "file": "45-14.pdf",
                     "url": lb.WAYBACK.format("20180821002540",
                                              lb.RS_MPB + "Pravilnik-Radna-mjesta-uvecani-staz-Izmjena1.pdf"),
                     "start": "На основу члана 34. став 8. Закона о пензијском и инвалидском осигурању",
                     "end": "Број: 16-020-44/2014"}],
    ),
    rs_act(
        "pravilnik-o-listi-profesionalnih-bolesti",
        "Правилник о Листи професионалних болести",
        "Službeni glasnik Republike Srpske 84/18", LAW + " čl. 53 st. 2",
        "20220308195827", "Pravilnik%20o%20listi%20profesionalnih%20bolesti.pdf",
        "На основу члана 53. став 2. Закона о пензијском и инвалидском осигурању", "Број: 16-020-108/18",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under " + LAW + " čl. 53 "
            "st. 2 (the list of professional diseases, the jobs on which they occur and the conditions under which they "
            "count as professional), with the prior opinion of the minister responsible for health care, 29 August "
            "2018; in force on the eighth day after publication (čl. 8). Službeni glasnik Republike Srpske 84/18 "
            "(10. 9. 2018). It repealed the Правилник о Листи професионалних болести, 116/12 (čl. 7).",
            "Прилог 1 (the list itself, a table of diseases, jobs and conditions, čl. 6 st. 1) is not ingested; the "
            "two-column layout puts its first rows between čl. 4 st. 2 and its items, and they are dropped.",
            AMENDED_103_25.format("професионалних болести"),
        ],
        drop=[("ПРИЛОГ 1", "1) процјеном ризика из акта о процјени ризика")],
        joins=["(1) Листа професионалних болести налази се у Прилогу"],
        corrections=[("сваки х пет година", "сваких пет година",
                      "the text layer gives the word's last letter apart, after a space")],
    ),
    rs_act(
        "pravilnik-o-listi-tjelesnih-ostecenja",
        "Правилник о Листи тјелесних оштећења",
        "Službeni glasnik Republike Srpske 84/18", LAW + " čl. 32 st. 5",
        "20220308195812", "Pravilnik%20o%20listi%20tjelesnih%20ostecenja.pdf",
        "На основу члана 32. став 5. Закона о пензијском и инвалидском осигурању", "Број: 16-020-109/18",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under " + LAW + " čl. 32 "
            "st. 5 (the list of bodily impairments), with the prior opinion of the minister responsible for health care, "
            "29 August 2018; in force on the eighth day after publication (čl. 6). Službeni glasnik Republike Srpske "
            "84/18 (10. 9. 2018). It repealed the Правилник о Листи тјелесних оштећења, 116/12 (čl. 5).",
            "Прилог 1 (the list itself, impairments with their percentages, čl. 4 st. 1) is not ingested.",
            AMENDED_103_25.format("тјелесних оштећења"),
        ],
    ),
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(lb.cut(act, lb.text_lines(act, lb.source(act, args.offline)))))
            continue
        lb.build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
