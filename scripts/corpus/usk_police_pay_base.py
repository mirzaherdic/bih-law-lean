#!/usr/bin/env python3
"""Ingests the USK rulebook on the permanent police supplement and the agreements on the police pay base (MH-1827).

  python3 scripts/corpus/usk_police_pay_base.py [--offline] [--only SLUG]

  * Pravilnik o radnim mjestima za koja se dodjeljuje trajni dodatak na plaću za posebne uslove rada i visini dodatka
    izraženog procentualno, Službeni glasnik USK 14/14 (item 666), with 11/24 (item 381) applied by amend.py
    (scripts/corpus/amendments/canton-unsko-sanski-<slug>.json);
  * the four agreements between the Government and the two police unions on the base for the salary: 15/24 (item 672),
    10/25 (item 579), 31/25 (item 1849), 21/26 (item 1018).

Source and reading as in usk_education.py, whose functions this recipe uses, and usk_police_pay.py (the acts of 2024
these belong to). --offline uses the issues already in each act's raw/ folder.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402

RULEBOOK = "pravilnik-o-radnim-mjestima-za-koja-se-dodjeljuje-trajni-dodatak-na-placu-policijskih-sluzbenika"
BASE = "sporazum-o-visini-osnovice-za-obracun-place-policijskih-sluzbenika-"
BASE_TITLE = ("Sporazum o visini osnovice za obračun plaće policijskih službenika Uprave policije Ministarstva "
              "unutrašnjih poslova")
SITE_NOTE = (
    "Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette archive "
    "www.sluzbeniglasnikusk.com, read from the copy downloaded for MH-150 in December 2026: {files}. On 2026-12-25 the site "
    "answered every request with a bot check ('One moment, please…'), which was not circumvented, so nothing was downloaded again.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-25, MH-1827): the text of every issue in the archive with a text layer to 28/26 (29. 11. 2026; "
    "ids 1 to 738) was searched for {what}: {found}. Issues after 28/26 could not be looked for (the bot check).")
AGREEMENT_NOTE = (
    "An agreement between the Government of the canton and the two representative police unions, recorded with rank 'bylaw' "
    "because the schema has no rank for it. It is concluded under čl. 85 st. (1) of the canton's Zakon o policijskim "
    "službenicima (the base is set by the Government){ku} and stands below the law. {force}")
SPLIT_NUMBER = re.compile(r"(03-017-) (1473/2009)")


def agreement_articles(lines: list[str]) -> list[dict]:
    """The agreement's articles; the number '03-017-1473/2009', broken after a hyphen at a line end, is joined."""
    return usk.unmask(usk.split_articles(usk.mask([SPLIT_NUMBER.sub(r"\1\2", line) for line in lines])))


def rulebook_articles(lines: list[str]) -> list[dict]:
    """The rulebook's articles: its headings are 'Član N.' but for čl. 6, printed 'Ćlan 6.'; no paragraph is numbered,
    so each line that is not a list item is a paragraph."""
    if lines.count("Ćlan 6.") != 1:
        raise SystemExit("the heading 'Ćlan 6.' is not where the recipe expects it")
    lines = ["Član 6." if line == "Ćlan 6." else line for line in lines]
    lines = lines[lines.index("Član 1."):]   # the title's last line, 'I VISINI DODATKA …', is no division title
    return usk.unmask(usk.split_articles(usk.mask(lines, True), line_paragraphs=True))


def agreement(number: str, date: str, file: str, ident: int, masthead: str, item: str, expected: int, end: str,
              continues: tuple[str, ...] = (), title: str = BASE_TITLE) -> dict:
    return {"title": title, "rank": "bylaw",
            "issue": {"number": number, "date": date, "file": file, "id": ident, "masthead": masthead},
            "number": item, "start": "S P O R A Z U M", "end": end, "amendments": [], "monks": [], "hyphens_read": number,
            "continues": continues, "split": agreement_articles, "expected": expected}


ACTS = {
    RULEBOOK: {
        "title": "Pravilnik o radnim mjestima za koja se dodijeljuje trajni dodatak na plaću za posebne uslove rada i visini "
                 "dodatka izraženog procentualno",
        "rank": "bylaw",
        "issue": {"number": "14/14", "date": "2014-09-10", "file": "sl_glasnik_2014/br_14-2014.pdf", "id": 49,
                  "masthead": "Srijeda, 10. septembra 2014."},
        "number": "666.", "start": "PRAVILNIK",
        "amendments": [{"number": "11/24", "date": "2024-04-05", "file": "660fbffd38799_11.pdf", "id": 649, "item": "381."}],
        "monks": [], "hyphens_read": "14/14", "split": rulebook_articles, "expected": 8,
    },
    BASE + "2024": agreement("15/24", "2024-06-03", "665e37a7780d9_15.pdf", 653, "Ponedjeljak, 3. juna 2024.", "672.", 3,
                             "Sindikat policije USK-a", ("2024. godine.",)),
    BASE + "2025": agreement("10/25", "2025-04-25", "680b57515ba2f_10.pdf", 689, "Petak, 25. aprila 2025.", "579.", 5,
                             "Sindikat policijskih službenika Po", ("2026. godinu",),
                             BASE_TITLE + " i isplati pomoći u skladu sa Uredbom o isplati pomoći radnicima od strane "
                             "poslodavca"),
    BASE + "2026": agreement("31/25", "2025-12-31", "6954f66917a1b_31.pdf", 710, "Srijeda, 31. decembra 2025.", "1849.", 4,
                             "Sindikat policijskih službenika Vlada"),
    BASE + "2026-avgust": agreement("21/26", "2026-08-31", "6a958c85eb327_21.pdf", 731, "Ponedjeljak, 31. augusta 2026.",
                                    "1018.", 7, "Sindikat policijskih službenika Vlada",
                                    ("2027. godinu", "2009. godine", "12. 2025. godine")),
}

KU = " and, from the second one on, čl. 25 of the police collective agreement 13/24 (the Government sets it 'u dogovoru sa Sindikatom')"
ONLY_LATER = "amendments, corrections and later agreements on the base"
CONCLUSION = (
    "The Government's Zaključak 03-017-1473/2009 of 21. 4. 2009, which the agreement keeps in use, is in Službeni glasnik USK 6/09 "
    "(6 May 2009, item 153; archive id 165), not ingested: the gross salary is the agreed net salary (base × coefficient) times 1,52555.")

NOTES: dict[str, list[str]] = {
    RULEBOOK: [
        "Not an official consolidated text: the text is the original rulebook (Službeni glasnik USK 14/14, 10 September 2014, item "
        "666; Broj 05-01-02-22/14, adopted by the minister on 5. 8. 2014 under čl. 87 st. 1 and 133 st. 1 of the Zakon o "
        "policijskim službenicima USK; in force the day after it was adopted, čl. 8) with the Pravilnik o izmjeni 11/24 (5 April "
        "2024, item 381; Broj 05-01-02-3/24, adopted 15. 3. 2024, in force 16. 3. 2024) applied by hand (MH-1827): its čl. 1 deletes "
        "points 8 (heads of department in the criminal police sector), 9 (heads of criminal police departments in police stations) and "
        "10 (officers of the police support unit) of čl. 6. Čl. 7 ended the rulebook 05-3-02-26/07 (8/07) with its amendments (not ingested).",
        SITE_NOTE.format(files="14/14 sl_glasnik_2014/br_14-2014.pdf (id 49, sha256 08b718149f8b2d0bb6b27da5e3885a7999a250ee296fccbb10ef7b9b44b66ccd) "
                         "and 11/24 660fbffd38799_11.pdf (id 649, sha256 c9acf9395d7aadd83e127cdcdd2c58265a5f059bed09cd73c50349cf83307a81)"),
        AMENDMENT_CHECK.format(what="'trajn- dodat-' and the rulebook's title", found="only 11/24 names it after 14/14; the "
                               "consolidated police officials law (27/24) still orders such a rulebook (čl. 133 st. 1 tač. m)"),
        "The rulebook was not aligned with the law of 8/24, in force on the same day as 11/24 (16. 3. 2024): that law raised the supplement "
        "of čl. 87 st. (3) to 35%, added a 50% supplement for the Jedinica policije za specijalističku podršku (st. 4) and made the "
        "former st. (4), which čl. 6 of the rulebook cites, st. (5). The law also renamed the police commissioner ('policijski komesar', here čl. "
        "3 and 6) director of the Police Administration.",
        "Kept as printed: 'dodijeljuje' (title, čl. 1, 7), 'Unsko- sanskog' (čl. 1), 'nedeljom' (čl. 2). The title is given in lower case; the text "
        "layer draws some of its capitals as small 'o'. The heading of čl. 6 is printed 'Ćlan 6.' and read as 'Član 6.'. No paragraph is "
        "numbered: each is one entry, so the second paragraph of čl. 5 is its st. 2.",
    ],
    BASE + "2024": [
        AGREEMENT_NOTE.format(ku="", force="Signed and in force on 2. 4. 2024 (Broj S-101/2024, SPS-32/24, 03-11-4585-1/24), the same day as "
                              "the collective agreement 13/24; the base applies from 1. 4. to 31. 12. 2024 (čl. 2), so it no longer governs."),
        "Original text: Službeni glasnik USK 15/24 (3 June 2024, item 672).",
        SITE_NOTE.format(files="665e37a7780d9_15.pdf (id 653, sha256 cb16cb61f2aebf149b864d86d291c2d98686e9858a5c7a21bfe1f1f20a61f3c7)"),
        AMENDMENT_CHECK.format(what=ONLY_LATER, found="the next agreement (10/25) applies from 1. 3. 2025; no agreement for January and "
                               "February 2025 was found"),
    ],
    BASE + "2025": [
        AGREEMENT_NOTE.format(ku=KU, force="Signed and in force on 26. 3. 2025 (Broj SPS-34125, as printed, S-087/2025, 03-30-4639-1/25); applied "
                              "from 1. 3. to 31. 12. 2025 (čl. 2, 5), so it no longer governs."),
        "Original text: Službeni glasnik USK 10/25 (25 April 2025, item 579).",
        SITE_NOTE.format(files="680b57515ba2f_10.pdf (id 689, sha256 8b0cb492ef78684656fd963f366995f41259288323dab63cc2b6de66793cc4f2)"),
        AMENDMENT_CHECK.format(what=ONLY_LATER, found="the next agreement is in 31/25"),
        "Kept as printed: čl. 4 cites 'stava 1. ovog člana' for the beneficiaries, who are named in čl. 1. The Uredba o isplati pomoći "
        "radnicima od strane poslodavca (Službene novine FBiH 8/25) is not in corpus/.",
    ],
    BASE + "2026": [
        AGREEMENT_NOTE.format(ku=KU, force="Signed and in force on 15. 12. 2025 (Broj 91/25, S-374/2025, 03-11-15088-1/25), for 1. 1. to 31. "
                              "12. 2026 (čl. 1, 4); ended on 1. 8. 2026 by čl. 6 st. (2) of the agreement 21/26."),
        "Original text: Službeni glasnik USK 31/25 (31 December 2025, item 1849).",
        SITE_NOTE.format(files="6954f66917a1b_31.pdf (id 710, sha256 d615b7453c065ff651ef7063eb06e7c9308a7193cfb9345adccecc2c2b457b7a)"),
        AMENDMENT_CHECK.format(what=ONLY_LATER, found="replaced by 21/26"),
        CONCLUSION,
    ],
    BASE + "2026-avgust": [
        AGREEMENT_NOTE.format(ku=KU, force="Signed and in force on 3. 8. 2026 (Broj SPS-52/26, S-331/2026, 03-30-9286-1/26), applied from 1. "
                              "8. to 31. 12. 2026 (čl. 1, 6); it ended the agreement 31/25 from 1. 8. 2026 (čl. 6 st. (2)). The current one."),
        "Original text: Službeni glasnik USK 21/26 (31 August 2026, item 1018).",
        SITE_NOTE.format(files="6a958c85eb327_21.pdf (id 731, sha256 d1c04cf94bd45f5a57a578a7d3bfca796aa2a0968a51302e22f139b6c19f8dca)"),
        AMENDMENT_CHECK.format(what=ONLY_LATER, found="none after 21/26"),
        CONCLUSION,
        "Kept as printed: čl. 5 st. (1) 'U slučaju indeksa potrošačkih cijena … većih od 5%' (31/25 reads 'povećanja indeksa').",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    status = 0
    for slug in ACTS:
        if not args.only or slug == args.only:
            status = usk.build(slug, args.offline, False) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
