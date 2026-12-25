#!/usr/bin/env python3
"""Ingests the spatial planning and construction law of Unsko-sanski kanton (roadmap phase 5; MH-154) from
Službeni glasnik USK.

  python3 scripts/corpus/usk_spatial.py [--offline]

The canton has one law on spatial planning and construction, found by searching the text of every issue of the
gazette in the archive (MH-154; see corpus/sources/canton-unsko-sanski.md, "Unsko-sanski kanton: spatial planning and construction"):

  * Zakon o prostornom uređenju i građenju – Novi prečišćeni tekst, 8/25 (the official consolidated text of 12/13 –
    prečišćeni tekst, 3/16, 15/20, 10/22, 23/23, 7/24, 13/24 and 1/25, established by the Assembly's legislative
    commission on 6. 3. 2025), with the Zakon o izmjenama i dopunama 8/26 applied by amend.py
    (scripts/corpus/amendments/canton-unsko-sanski-zakon-o-prostornom-uredjenju-i-gradjenju.json).

Source and reading as in usk_education.py, whose functions this recipe uses (the whole issue from
www.sluzbeniglasnikusk.com, glyphs filled in white left out, lines rejoined at column and page ends, the act cut
from its title to the signature). --offline uses the issues already in the act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402

SLUG = "zakon-o-prostornom-uredjenju-i-gradjenju"

SOURCE_NOTE = (
    "Source: the whole issues of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com, kept by the Government's Ured za zajedničke poslove (the site's footer). "
    "Since December 2026 the archive's issue lists need a subscriber's login, but each issue still downloads without "
    "one through 'do.php?form=download&id=N', which redirects to the file; the Government's and Assembly's own sites "
    "(vladausk.ba, skupstinausk.ba) show only 'Nova web stranica je u izradi' (checked 2026-12-17). Files: 8/25 "
    "67ef839783d9a_08.pdf (id 687), 8/26 69df34104e815_08.pdf (id 718).")

ACTS = {
    SLUG: {
        "title": "Zakon o prostornom uređenju i građenju",
        "issue": {"number": "8/25", "date": "2025-04-03", "file": "67ef839783d9a_08.pdf", "id": 687,
                  "masthead": "Četvrtak, 3. aprila 2025.", "consolidated": True},
        "number": "435.",
        "start": "Z A K O N",
        "end": "Predsjedavajuća Komisije za ustavna",
        "amendments": [
            {"number": "8/26", "date": "2026-04-14", "file": "69df34104e815_08.pdf", "id": 718,
             "title": "Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju", "item": "346.",
             "adopted": "24. 3. 2026", "articles": "čl. 1 (čl. 71), čl. 2 (čl. 91), čl. 3 (čl. 107), čl. 4 "
                                                  "(pending procedures), čl. 5 (entry into force)",
             # The first page's title block, which the text layer gives inside the new čl. 71 st. (4).
             "drop": ["Utorak, 14. aprila 2026.", "BIHAĆ", "Izdanje na bosanskom jeziku"]},
        ],
        "monks": [],
        "hyphens_read": "8/25 and 8/26",
        # čl. 187: its title runs over two lines ('(Primjena Prostornog plana Bosne i Hercegovine za period od 1981.
        # godine do' / '2000. godine)'), and its text breaks a line before the same year ('do' / '2000. godine
        # („Službeni'); a line that starts with a year is not a numbered list item.
        "continues": ["2000. godine)", "2000. godine („Službeni"],
        # čl. 195: the first indent's title runs over two lines, the second starting with its en dash ('Zakon o
        # prostornom uređenju i građenju' / '– prečišćeni tekst („Službeni …'), which is not a new indent.
        "relines": (("čl. 195", 1, "građenju\n– prečišćeni tekst", "građenju – prečišćeni tekst"),),
        "expected": 202,
    },
}

NOTES: dict[str, list[str]] = {SLUG: [
    "Not an official consolidated text as it stands: the base is the official consolidated text 'Zakon o prostornom "
    "uređenju i građenju – Novi prečišćeni tekst' (Službeni glasnik USK 8/25, 3 April 2025, item 435, pp. 1–57), "
    "established by the Assembly's Komisija za ustavna, zakonodavno-pravna i pitanja evropskih integracija at its 25th "
    "session on 6. 3. 2025 under čl. 156 of the Assembly's Poslovnik, on the proposal of the Ministry for construction, "
    "spatial planning and environmental protection. Its čl. 195 lists the acts it consolidates: the Zakon o prostornom "
    "uređenju i građenju – prečišćeni tekst 12/13 (itself consolidating 10/11, 13/11 and 19/11, as issues of 2011–2012 "
    "cite the act) and the amending laws 3/16, 15/20, 10/22, 23/23, 7/24, 13/24 and 1/25; čl. 196 orders its "
    "publication. The consolidated text has no article on its own entry into force: its čl. 194 (the 2011 law's repeal "
    "of the Zakon o prostornom uređenju 9/02, 4/04 and the Zakon o građenju 6/05, 22/07) and the deadlines 'od dana "
    "stupanja na snagu ovog Zakona' of čl. 64 st. (6), 82 st. (3), 128, 182–185, 189 and 192 are the 2011 law's "
    "text; čl. 25 (with its st. (8)) and čl. 126 st. (4) are the text of the amending law 3/16 (MH-598). The 2011 law (10/11, 27. 6. 2011, in force 5. 7. 2011) and the amending laws before "
    "8/25 were read in MH-598 (scripts/corpus/usk_spatial_history.py, amending_acts.jsonl): 'published' is the 2011 "
    "law's, and 'validity' gives the act's dates and those of the paragraphs each amending law wrote. The 12/13 list "
    "names a further amending law that 8/25 čl. 195 omits, the Zakon o izmjenama i dopunama 8/13 (20. 5. 2013); the "
    "edits of every law are in documentation/leads/mh-598-usk-spatial-history.md.",
    "The one later amending law, the Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju (8/26, 14 "
    "April 2026, item 346; adopted by the Assembly at its 36th regular session on 24. 3. 2026 by the shortened "
    "procedure; in force on the eighth day after publication, čl. 5, so on 22. 4. 2026), is applied by hand (MH-154), "
    "edit by edit in scripts/corpus/amendments/canton-unsko-sanski-zakon-o-prostornom-uredjenju-i-gradjenju.json: "
    "čl. 1 (čl. 71: st. (2) tač. c) replaced; new st. (4) and (5) after st. (3); the former st. (4), (5), (6) "
    "renumbered (6), (7), (8), their numbers written anew; in the former st. (5), now (7), '(4)' replaced by '(6)'), "
    "čl. 2 (čl. 91 st. (5): the words 'osim za objekte iz člana 107. stav (1) tačaka a), b) i c) navedenog člana' "
    "added after 'Zakona', before the full stop), čl. 3 (čl. 107 replaced: 13 paragraphs where there were 3; the "
    "amending act opens the new text with '„' and prints no closing quotation mark, so the new article is read to the "
    "heading 'Član 4.'). Every text an edit inserts was checked to appear word for word in the amending act's gazette "
    "text. 8/26 čl. 4 (procedures for a location information, urban planning consent, building permit or use permit "
    "begun before 8/26 entered into force are finished under the rules in force when the request was filed, unless "
    "the investor asks for 8/26 to be applied) is a transitional rule of the amending law, not a change to the act's "
    "text, and is not in articles.jsonl.",
    SOURCE_NOTE,
    "Kept as published (read in MH-154): čl. 71a st. (2) and čl. 112 read only 'Briše se.' (deleted by an amending law "
    "before 8/25; the consolidated text keeps the numbers), and čl. 71a st. (3), (5), (6) still refer to st. (2) ('iz "
    "prethodnog stava', 'strankama iz stava (2)'); čl. 119 st. (5) and čl. 144 st. (3) tač. b) cite 'člana 109. stav "
    "(2) tačka d)' for the proof of the right to build, which is tač. c) (tač. d) is the three copies of the main "
    "design); čl. 184 cites 'člana … 70. stav (4)' and čl. 189 st. (1) 'člana 70. stav 3.' for the commission and its "
    "rulebook, which are in čl. 70 st. (5) and (6); čl. 107 st. (1) (8/26) lists a greenhouse up to 50 m² both in tač. "
    "c) and in tač. h), and čl. 91 st. (5) (8/26) speaks of 'jednostavne građevine iz člana 107.', a term čl. 107 does "
    "not use; čl. 175 'u iznosu do 1.000,00 do 1.500,00 KM'; misprints 'prozvodi' (čl. 4 tač. dd)), 'zaštine pojaseve' "
    "(čl. 16 st. (8)), 'rade sa za' (čl. 27 st. (7)), 'Fedracije' (čl. 30 st. (1)), 'dokumetacije' (čl. 38 st. (3)), "
    "'nadležanog' (čl. 74 st. (1)), 'cjepanju' (čl. 109 st. (2) tač. b)), 'ovim Zakona' (čl. 155 st. (1) tač. e)), 'šest "
    "mjeseca' (čl. 184), 'odrebama' (čl. 192), a stray '¸' after 'akata o građenju' (čl. 92 st. (4)) and stray quotation "
    "marks in čl. 151 st. (1); čl. 27 st. (3) letters its items e) to g), going on from st. (2); čl. 195 opens each "
    "gazette name with '„' and never closes it.",
    "Amendment check (2026-12-17, MH-154): the text of every issue in the archive from 2001 to 28/26 (27. 11. 2026, "
    "the last; ids 739 and later are empty) that has a text layer (all but 1/01 and 16/05, scans; 8/10 is missing) "
    "was searched for law titles naming the act ('Zakon o izmjenama / dopunama / izmjeni … Zakona o prostornom uređenju "
    "i građenju'), corrections (ispravka) and Constitutional Court decisions naming it: after 8/25 only 8/26 amends "
    "it; later issues cite the act as '12/13, 3/16, 15/20, 10/22, 23/23, 7/24, 13/24 i 1/25' (25/25) or with the "
    "older lists. Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were "
    "not searched.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-52/14 of 20. 1. 2016 (Službeni glasnik "
    "Unsko-sanskog kantona 6/16) found that čl. 23 st. 1, 25 st. 1 and 2 and 49 st. 1 of the earlier "
    "consolidated text (12/13), on who draws up planning documents, do not breach Velika Kladuša's right to "
    "local self-government; no provision changed.",
]}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    return usk.build(SLUG, args.offline, False)


if __name__ == "__main__":
    sys.exit(main())
