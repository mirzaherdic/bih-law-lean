#!/usr/bin/env python3
"""Ingests the internal affairs laws of Unsko-sanski kanton (roadmap phase 5; MH-152) from Službeni glasnik USK.

  python3 scripts/corpus/usk_internal_affairs.py [--offline] [--only SLUG]

The canton's laws on internal affairs and police officials, found by searching the text of every issue of the
gazette in the archive (MH-150, MH-152; see corpus/sources/canton-unsko-sanski.md, "Unsko-sanski kanton: internal affairs laws"):

  * Zakon o unutrašnjim poslovima Unsko-sanskog kantona, 13/16, with the amending laws 16/17 and 8/24 applied by
    amend.py (scripts/corpus/amendments/canton-unsko-sanski-zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona.json);
  * Zakon o policijskim službenicima Unsko-sanskog kantona – prečišćeni tekst, 27/24 (the official consolidated
    text of 14/06, 5/08, 3/14, 31/18 and 8/24; no amending law to 28/26).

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

SOURCE_NOTE = (
    "Source: the whole issues of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com, kept by the Government's Ured za zajedničke poslove (the site's footer). "
    "Since December 2026 the archive's issue lists need a subscriber's login, but each issue still downloads without "
    "one through 'do.php?form=download&id=N', which redirects to the file; the Government's and Assembly's own sites "
    "(vladausk.ba, skupstinausk.ba) show only 'Nova web stranica je u izradi' (checked 2026-12-17).")

AMENDMENT_CHECK = (
    "Amendment check (2026-12-17, MH-152): the text of every issue in the archive from 2001 to 28/26 (29. 11. 2026, the "
    "last; ids 739 and later are empty) that has a text layer (all but 1/01 and 16/05, scans; 8/10 is missing) was "
    "searched for laws whose title names the act ('Zakon o izmjenama / dopunama / izmjeni … Zakona o {name}'), "
    "corrections (ispravka) and Constitutional Court decisions naming it: {found}. Later issues cite the act as "
    "{cited}. Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not "
    "searched.")

ACTS = {
    "zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona": {
        "title": "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
        "issue": {"number": "13/16", "date": "2016-09-01", "file": "sl_glasnik_2016/Sl.gl.13-16.pdf", "id": 20,
                  "masthead": "Četvrtak, 1. septembra 2016."},
        "number": "643.",
        "start": "ZAKON",
        "amendments": [
            {"number": "16/17", "date": "2017-10-06", "file": "59db1e3d1bb48_16.pdf", "id": 398,
             "title": "Zakon o izmjeni Zakona o unutrašnjim poslovima Unsko-sanskog kantona", "item": "660.",
             "adopted": "18. 9. 2017", "articles": "čl. 1 (čl. 99), čl. 2 (entry into force)"},
            {"number": "8/24", "date": "2024-03-08", "file": "65eb246986bf0_08.pdf", "id": 646,
             "title": "Zakon o izmjenama i dopunama Zakona o unutrašnjim poslovima Unsko-sanskog kantona",
             "item": "313.", "adopted": "7. 3. 2024",
             "articles": "čl. 1-16 (čl. 21, 23, 24, 27, 38, 42, 43, 44, 45, new čl. 51a, 57, 58, 69, 70, 72, 74), "
                         "čl. 17 ('policijski komesar' to 'direktor Uprave policije'), čl. 18 (entry into force)"},
        ],
        "monks": [],
        "hyphens_read": "13/16, 16/17 and 8/24",
        # čl. 24 st. (4): 'Za vršenje određenih poslova iz st.' / '(2) i (3) ovog člana ministar može …' is one
        # sentence; the line break before '(2)' is not a new paragraph.
        "continues": ["(2) i (3) ovog člana ministar može prenijeti"],
        # Lines the layout step left apart: čl. 38 'odredba člana IX1.' / 'Ustava Bosne i Hercegovine;' (one list item,
        # the full stop is the constitution's numbering); čl. 67 '(u daljem tesktu:' / 'Odbor)' (the misprint keeps
        # the rule for '(u daljem tekstu:' from applying).
        "relines": (
            ("čl. 38", 1, "IX1.\nUstava Bosne", "IX1. Ustava Bosne"),
            ("čl. 67", 1, "tesktu:\nOdbor)", "tesktu: Odbor)"),
        ),
        "expected": 101,
    },
    "zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona": {
        "title": "Zakon o policijskim službenicima Unsko-sanskog kantona",
        "issue": {"number": "27/24", "date": "2024-09-24", "file": "66f2b262cba9d_27.pdf", "id": 665,
                  "masthead": "Utorak, 24. septembra 2024.", "consolidated": True},
        "number": "1253.",
        "start": "Z A K O N",
        "end": "Predsjedavajuća Komisije za ustavna, Broj:",
        "amendments": [],
        "monks": [],
        "hyphens_read": "27/24",
        "relines": (
            # čl. 34 st. (1): the items 'lj)', 'nj)', 'š)', 'ž)' each start a line on the page; the layout step reads
            # only single Latin letters as labels and ran them into the item before. 'AFIS,' ends item 'ćć)' on a line
            # of its own (an all-capitals line, which the layout step takes for a title).
            ("čl. 34", 1, "informacija, lj)", "informacija,\nlj)"),
            ("čl. 34", 1, "žalbi, nj)", "žalbi,\nnj)"),
            ("čl. 34", 1, "osoba, š)", "osoba,\nš)"),
            ("čl. 34", 1, "lica, ž)", "lica,\nž)"),
            ("čl. 34", 1, "dlanova,\nAFIS,", "dlanova, AFIS,"),
            # čl. 64 st. (4): 'iz stava (1),' / '(2) i (3) donosi' is one sentence.
            ("čl. 64", 4, "(1),\n(2) i (3)", "(1), (2) i (3)"),
            # čl. 112 st. (3): the table of fines, one row per line (header, then 'Od 5 do 9' … 'Od 25 ili više').
            ("čl. 112", 3, "plaće Od 5 do 9", "plaće\nOd 5 do 9"),
            ("čl. 112", 3, "mjeseca Od 10 do 14", "mjeseca\nOd 10 do 14"),
            ("čl. 112", 3, "mjeseca Od 15 do 19", "mjeseca\nOd 15 do 19"),
            ("čl. 112", 3, "mjeseca Od 20 do 24", "mjeseca\nOd 20 do 24"),
            ("čl. 112", 3, "mjeseca Od 25 ili više", "mjeseca\nOd 25 ili više"),
            # čl. 112 st. (8): 'tačke od' / 'm) do bb) ovog Zakona' is one sentence (a citation, not an item).
            ("čl. 112", 8, "tačke od\nm) do bb)", "tačke od m) do bb)"),
        ),
        "expected": 156,
    },
}

NOTES: dict[str, list[str]] = {
    "zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona": [
        "Not an official consolidated text: none was found (later issues cite the act as '13/16, 16/17 i 8/24'), so the "
        "text is the original act (Službeni glasnik USK 13/16, 1 September 2016, item 643; adopted by the Assembly at its "
        "24th regular session on 25. 8. 2016; in force on the eighth day after publication, čl. 101) with two amending "
        "laws applied by hand (MH-152), as recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-zakon-o-"
        "unutrasnjim-poslovima-unsko-sanskog-kantona.json and rebuilt by scripts/corpus/usk_internal_affairs.py: the Zakon "
        "o izmjeni Zakona o unutrašnjim poslovima USK (16/17, 6 October 2017, item 660; adopted 18. 9. 2017 by the "
        "shortened procedure; in force on the day after publication) and the Zakon o izmjenama i dopunama Zakona o "
        "unutrašnjim poslovima USK (8/24, 8 March 2024, item 313; adopted 7. 3. 2024 by the shortened procedure; in force "
        "on the eighth day after publication, so on 16. 3. 2024). Every text an edit inserts was checked to appear word "
        "for word in the amending act's gazette text, except the case forms of čl. 17 the amending act does not print "
        "('Direktor', 'direktorom Uprave policije'; edits marked 'inflected'). čl. 100 repealed the earlier Zakon o "
        "unutrašnjim poslovima USK (1/97, 1/02, 6/02, 8/02, 11/03).",
        SOURCE_NOTE + " Files: 13/16 sl_glasnik_2016/Sl.gl.13-16.pdf (id 20), 16/17 59db1e3d1bb48_16.pdf (id 398), 8/24 "
        "65eb246986bf0_08.pdf (id 646).",
        "Applying 16/17: its čl. 1 replaces 'broj 12' by 'brojem 16' in čl. 99 (the period for the decision on dividing "
        "the equipment: 'U roku od 16 mjeseci').",
        "Applying 8/24: čl. 1 (čl. 21: new tač. l), the former l) becomes m)), čl. 2 (čl. 23 tač. k) replaced; the new "
        "item ends without a semicolon, as printed), čl. 3 (čl. 24 st. (5): new tač. f), the former f) becomes g)), čl. 4 "
        "(čl. 27 replaced; its title '(Zamjena policijskog komesara)' is kept, as the amending act names no title), čl. 5 "
        "(čl. 38 tač. d) replaced, tač. h) deleted: the list goes on with i) to k) as printed, not relettered), čl. 6 (čl. "
        "42 st. (2) tač. c) replaced: it now ends with a full stop and no 'i', before tač. d), as printed), čl. 7 and 8 "
        "(čl. 43, 44: the number of candidates deleted), čl. 9 (čl. 45: st. (1) replaced, st. (2) deleted, the former st. "
        "(3) and (4) renumbered (2) and (3), their numbers written anew; the former st. (4), now (3), still cites 'stava "
        "(3)' and 'stava (2)', which the amending act did not change), čl. 10 (new čl. 51a, printed with no title), čl. 11 "
        "(čl. 57: new st. (3), the former st. (3) to (5) renumbered (4) to (6)), čl. 12 (čl. 58 st. (2) replaced), čl. 13 "
        "(čl. 69 st. (1): words added to tač. i), new tač. k), the former k) and l) become l) and lj)), čl. 14 (čl. 70 st. "
        "(2): 15 → 30 days), čl. 15 (čl. 72: ten → seven years in st. (1); the Assembly commission's consent deleted from "
        "st. (2)), čl. 16 (čl. 74: new st. (3)).",
        "Applying 8/24 čl. 17, which replaces 'policijski komesar' in each case form by 'direktor Uprave policije' in the "
        "corresponding case in a list of provisions: the replacement was made only in the provisions listed, read as "
        "printed. Where an article is named with paragraphs or points, only those were changed (čl. 24 st. (3) tač. d) "
        "and st. (5) tač. a), b), d), e); čl. 26 st. (1), (2), (3) tač. u) and st. (4); čl. 36 tač. a)-d) and f); čl. 51 "
        "tač. a) and d)); 'članu 28. stav (1), (2) i (3)' names st. (2), which has no such words. So the words "
        "'policijski komesar' remain in čl. 26 st. (3) (the opening words, 'policijski komesar obavlja sljedeće poslove'), "
        "čl. 36 tač. e) and čl. 51 (the opening words), and in the article titles and the titles of Poglavlje V and VI, "
        "which the amending act does not name; they name the same office, the director of the Police Administration. The "
        "new čl. 27 and čl. 51a (8/24 čl. 4 and 10) already use 'direktor Uprave policije'.",
        AMENDMENT_CHECK.format(name="unutrašnjim poslovima Unsko-sanskog kantona",
                               found="only 16/17 and 8/24 amend the act",
                               cited="'13/16, 16/17 i 8/24' (to 27/26)"),
        "Kept as published: 'člana IX1. Ustava Bosne i Hercegovine' (čl. 38 tač. g)), 'Mnistarstva' (čl. 24 st. (4)), "
        "'spečavanje' (čl. 23 tač. b)), '(u daljem tesktu: Odbor)' (čl. 67), and the article titles that still name the "
        "'policijski komesar' (see above).",
    ],
    "zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona": [
        "Official consolidated text (prečišćeni tekst): Službeni glasnik USK 27/24 (24 September 2024, item 1253), "
        "established by the Assembly's Komisija za ustavna, zakonodavno-pravna i pitanja evropskih integracija at its 18th "
        "session on 30. 5. 2024 under čl. 38 of the Zakon o izmjenama i dopunama Zakona o policijskim službenicima USK "
        "(8/24). Its čl. 139 lists the acts it consolidates: the Zakon o policijskim službenicima USK 14/06 and the "
        "amending laws 5/08, 3/14, 31/18 and 8/24; čl. 140 orders its publication. The consolidated text has no article "
        "on its own entry into force; the dates are those of the acts it consolidates (the provisions of 8/24 apply "
        "from 16. 3. 2024). The first publication (14/06) was not read for this act, so meta.json has no 'published' "
        "date.",
        SOURCE_NOTE + " File: 27/24 66f2b262cba9d_27.pdf (id 665).",
        "Checked against 8/24 (item 314, the last amending law): each text that 8/24 inserts or puts in place of an "
        "older one ('… mijenja se i glasi: „…“', 'dodaje se …') is in the consolidated text, word for word, except that "
        "27/24 letters the points a), b), c) … where 8/24 numbers them 1., 2., 3. or prints dashes (e.g. čl. 107 st. "
        "(1): 8/24 replaces 'tačka 16. i 17.', which 27/24 prints as tač. p) and q), in a list lettered a) to t), v) to z), aa), bb), with no u); čl. 133: the 'alineja 17.' 8/24 adds "
        "is tač. q)). The earlier amending laws 5/08, 3/14 and 31/18 were not read.",
        AMENDMENT_CHECK.format(name="policijskim službenicima Unsko-sanskog kantona",
                               found="none after 27/24 (the amending laws before it, 5/08, 3/14, 31/18 and 8/24, "
                                     "are in the consolidated text)",
                               cited="'27/24' or '27/24 – prečišćeni tekst' (to 27/26)"),
        "Kept as published: the first paragraphs of čl. 33a and 33c are numbered '(l)' (a letter l for the 1), and čl. 33, "
        "33b and 33c cite 'stava (l)' (norms.jsonl cites those paragraphs on the article and reads the citations as st. "
        "1); the editorial notes of the consolidated text are part of its articles (čl. 139: the list of "
        "the consolidated acts, with 'Zakon o izmjenama Zakon o …'); čl. 122 st. (2) ends without a full stop; čl. 133 numbers its second paragraph '(2)' (added by 8/24) and not its first; the table "
        "of čl. 112 st. (3) prints 'za 5 mjeseca', 'za 6 mjeseca'; čl. 135 st. (3) still speaks of 'ovog Zakona o "
        "izmjenama Zakona o policijskim službenicima' (the wording of an amending law the consolidation took over).",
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
        if args.only and slug != args.only:
            continue
        status = usk.build(slug, args.offline, False) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
