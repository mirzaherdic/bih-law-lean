#!/usr/bin/env python3
"""Ingests the RS Zakon o vanparničnom postupku (MH-440: the parent law of the Ministry of Justice's rulebook on the
register of wills, Službeni glasnik Republike Srpske 6/26, made under its čl. 207 st. 3; found in MH-434).

  python3 scripts/corpus/rs_noncontentious.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws
are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, legacy .doc in a ZIP) is
split, its paragraph, item and section numbers (Word list numbering in the .doc) are put back from the copy it is
checked against, it is compared word by word, then with case and punctuation too ("strict"), with that copy, and the
amending laws are applied by amend.py from scripts/corpus/amendments/rs-zakon-o-vanparnicnom-postupku.json, every
inserted text looked up in the amending law's adopted text.

No gazette page of 36/09 was found on a free official site. The copy the text is checked against is the Ministry of
Justice of RS's Cyrillic PDF of the law ('zakon o vanparnicnom postupku.pdf' under vladars.net/…/mpr/Documents/,
captured by the Wayback Machine; vladars.net does not answer from the runner): the law as adopted on 8 April 2009, with
no masthead, so not a gazette page. No copy of the amending laws' gazette pages was found either.

  zakon-o-vanparnicnom-postupku   Zakon o vanparničnom postupku 36/09, 91/16, 16/23, 27/24.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Ministry's copy, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
MPR = "http://www.vladars.net:80/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/zakon%20o%20vanparnicnom%20postupku.pdf"
WAYBACK = "https://web.archive.org/web/20120523200918id_/"

NOTES = []

ACTS = [
    {
        "slug": "zakon-o-vanparnicnom-postupku",
        "strict": True,
        "title": "Zakon o vanparničnom postupku",
        "gazette": "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24",
        "base": {"act": "36/09", "url": ASSEMBLY + "Zakon_o_vanparnicnom_postupku_0.zip",
                 "file": "Zakon_o_vanparnicnom_postupku_0.zip"},
        "labels_from_gazette": True,
        "numbered_subtitles": True,   # "1.1. Prethodne radnje" … "1.7. …" under "1. Raspravljanje zaostavštine" (IV)
        "base_copy": "the Ministry of Justice of RS's Cyrillic copy of the law as adopted",
        "line_fixes": [("Broj: 01- 637/09 PREDSJEDNIK", None), ("Datum: 08. april 2009. godine NARODNE SKUPŠTINE", None),
                       ("Mr Igor Radojičić", None), ("47", None)],
        # sentences the .doc breaks with a hard line break inside čl. 102 st. 1 t. a), g), d), đ) and čl. 145 st. 2; the
        # Ministry's copy prints each on one line
        "join_lines": ["ime jednog roditelja, zanimanje, datum rođenja i", "zanimanje, prebivalište odnosno boravište",
                       "prebivalište odnosno boravište ostalih", "i posebno približna vrijednost",
                       "ostavinski predmet povjeriti notaru sa"],
        "gazette_pages": {
            "36/09": {"url": WAYBACK + MPR, "file": "MPR_zakon_o_vanparnicnom_postupku.pdf",
                      "start": "ЗАКОН\nО ВАНПАРНИЧНОМ ПОСТУПКУ", "end": "Број: 01- 637/09"},
        },
        "amendments": [
            {"act": "91/16", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20van%20postupku_la.zip",
             "file": "Zakon_o_izmj_i_dop_Zakona_o_van_postupku_la.zip", "end": "Broj: 02/1-021-1175/16"},
            {"act": "16/23", "url": ASSEMBLY + "Zak%20o%20izmj%20Zakona%20o%20vanparnicnom%20postupku_la.zip",
             "file": "Zak_o_izmj_Zakona_o_vanparnicnom_postupku_la.zip", "end": "Broj: 02/1-021-97/23"},
            # the adopted text types a zero-width non-joiner inside "d‌jeteta" / "d‌jelimične" (six times, a typesetting
            # mark that keeps "dj" from being read as "đ"); the act and the lookups read the word without it
            {"act": "27/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip", "end": "Broj:02/1-021-279/24",
             "gazette_wording_all": [("\u200c", "", 6)]},
        ],
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_noncontentious.py",
        "other_urls": [LIST + "zakon-o-vanparnicnom-postupku"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the Ministry's copy")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
