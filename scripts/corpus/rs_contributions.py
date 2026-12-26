#!/usr/bin/env python3
"""Ingests the RS law on contributions (Tier 1 batch contributions-rs; MH-2323).

  python3 scripts/corpus/rs_contributions.py [--offline] [--compare]

  zakon-o-doprinosima  Zakon o doprinosima 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25.

Built as the RS tax laws are (rs_tax.py), by rs_education.build: no official consolidated text exists on an official
site, so the National Assembly's adopted text (narodnaskupstinars.net) is compared word by word, then with case and
punctuation, with the Cyrillic copy of the law the Ministry of Finance posted, and the eight amending laws are applied
from scripts/corpus/amendments/rs-zakon-o-doprinosima.json. The Ministry's gazette pages of 112/19, 49/21 and 119/21
have a text layer; the Tax Administration's scans of 56/22, 112/23, 110/24 and 114/25 (JBIG2 images, scripts/corpus/jbig2.py)
were read by eye. --offline and --compare as in rs_education.py.
"""
import argparse
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402
from rs_tax import ASSEMBLY, MF  # noqa: E402

TAX = "https://poreskaupravars.org/wp-content/uploads/"
PAGES = "PAO/PublishingImages/Pages/default/"


def mf(timestamp: str, where: str, name: str, file: str, **fields) -> dict:
    return {"url": MF.format(timestamp).replace("/http://", "/https://") + where + urllib.parse.quote(name, safe=","),
            "file": file, **fields}


NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is the Zakon o doprinosima as adopted for Službeni glasnik Republike Srpske 114/17 (22 December 2017; in force 1 January 2018, čl. 33; it repealed 116/12 and 103/15, čl. 32), with its eight amending laws applied by hand (MH-2323), as recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-doprinosima.json and rebuilt by scripts/corpus/rs_contributions.py: 112/19 (31 December 2019, in force 1 January 2020), 49/21 (27 May 2021, in force 1 July 2021), 119/21 (29 December 2021, in force 1 January 2022), 56/22 (14 June 2022, in force on the eighth day after publication, 22 June 2022), 132/22 (30 December 2022, in force 1 January 2023), 112/23 (22 December 2023, in force 1 January 2024), 110/24 (20 December 2024, in force 1 January 2025) and 114/25 (29 December 2025, in force 1 January 2026).",
    "Sources. The words are the National Assembly's adopted texts (narodnaskupstinars.net, filter 'doprinosima'; 112/19 in Cyrillic, the others in Latin). 114/17 was compared word by word, then with case and the marks . , ; : ( ) /, with the Cyrillic copy the Ministry of Finance posted ('Закон о доприносима СГ 114_17.pdf', Wayback Machine): no difference; the numbers of the four items of čl. 2 st. 1, lost in the DOCX, are taken from it. That copy has no masthead and the Assembly's signature block, so it is a Cyrillic copy of the adopted text, not the gazette page, which was not found.",
    "Gazette pages of the amending laws. 112/19, 49/21 and 119/21: the Ministry of Finance's pages, with a text layer, compared by the script; the adopted texts differ only in word order in 112/19 čl. 3 and in punctuation. 56/22, 112/23, 110/24 and 114/25: scans the Tax Administration of RS posted, rendered with scripts/corpus/jbig2.py and read by eye against the adopted texts: the same words (only house-style punctuation differs). 132/22: no gazette page was found; it rests on the adopted text.",
    "How the amendments were read. 132/22 čl. 3 adds ', čl. 16a. i 16b' after 'člana 16. stav 1' in čl. 24 st. 1; the full stop printed after '1' then closes the list ('člana 16. stav 1, čl. 16a. i 16b. ovog zakona'). New items added after the last item of a list take its closing full stop (čl. 3 st. 1 tač. 13, čl. 4 tač. 4, čl. 6 tač. 7 to 9). 112/19 čl. 1 deleted čl. 21 st. 2 and the number '(1)'; 110/24 čl. 4 put the number back and added a different st. 2. Čl. 11 tač. 1 was replaced by 110/24 (70% for 2025, 80% from 1 January 2026) and again by 114/25 (70%), in force the day the 80% would have begun. The gazette's name, quoted inside a quoted text with single marks, is written with the act's own marks.",
    "Kept as published: čl. 16v follows čl. 16b (Cyrillic order а, б, в); 'u skladu za zakonom' (čl. 6 tač. 5), 'jedinisu' (čl. 26 st. 2), 'člana 6. stav 1.' where čl. 6 has only numbered items (čl. 19 tač. 7), 'člana 3. tačka 5)' and 'člana 8. t. 1)' without the paragraph (čl. 14, 18). Two items of čl. 5 that the DOCX breaks inside a sentence are joined.",
    "Amendment check: 114/25 čl. 1 cites all the earlier amending laws applied here. The act lists of all 124 issues of 2026 (to 26 December 2026, gazette_toc.py --match DOPRINOS) and the Assembly's list name no later one. Laws of another title that amend this law were not searched for. Constitutional Court decisions are listed without the act's name, so one on this law would not show.",
]

ACT = {
    "slug": "zakon-o-doprinosima",
    "strict": True,
    "title": "Zakon o doprinosima",
    "gazette": "Službeni glasnik Republike Srpske 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25",
    "published": {"issue": "114/17", "date": "2017-12-22",
                  "source": "the issue list of the gazette (online.slglasnik.org/api/documents/category/2017)"},
    "base": {"act": "114/17", "url": ASSEMBLY + "Zakon%20o%20doprinosima_la.zip", "file": "Zakon_o_doprinosima_la.zip"},
    "base_copy": "the Ministry of Finance's Cyrillic copy of 114/17",
    "labels_from_gazette": True,
    "join_lines": ["na teritoriji Republike, ako", "djelimično ostvaruje"],
    "gazette_pages": {
        "114/17": mf("20221208184716", "Documents/", "Закон о доприносима СГ 114_17.pdf", "MF_114-17.pdf",
                     start="ЗАКОН\nО ДОПРИНОСИМА", end="Број: 02/1-021-1319/17"),
        "112/19": mf("20221129015600", PAGES, "Закон о измјенама Закона о доприносима СГ РС 112_19.pdf", "SG_112-19.pdf",
                     start="ЗАКОН\nО ИЗМЈЕНАМА", end="Број: 02/1-021-1307/19"),
        "49/21": mf("20221208093017", PAGES, "Закон о допуни Закона о доприносима Републике Српске СГ РС 49-21.pdf",
                    "SG_49-21.pdf", start="ЗАКОН\nО ДОПУНИ", end="Број: 02/1-021-424/21",
                    drop=[("14 СЛУЖБЕНИ ГЛАСНИК", "27.5.2021.")]),
        "119/21": mf("20240809181036", PAGES, "Закон о измјенама и допунама Закона о доприносима СГ РС 119-21.pdf",
                     "SG_119-21.pdf", start="ЗАКОН\nО ИЗМЈЕНАМА", end="Број: 02/1-021-1065/21"),
    },
    "amendments": [
        {"act": "112/19", "url": ASSEMBLY + "Zak%20izmj%20Zak%20doprinosima_la.zip", "file": "Zak_izmj_Zak_doprinosima_la.zip",
         "end": "Број: 02/1-021-1307/19", "compare": True, "strict": True,
         # the adopted text is in Cyrillic; the gazette's word order and punctuation
         "gazette_wording": [("Овај закон се објављује у", "Овај закон објављује се у"),
                             ("број 114/17), у члану", "број 114/17) у члану")]},
        {"act": "49/21", "url": ASSEMBLY + "Zakon%20o%20dop%20Zakona%20o%20doprinosima_la.zip",
         "file": "Zakon_o_dop_Zakona_o_doprinosima_la.zip", "end": "Broj: 02/1-021-424/21", "compare": True, "strict": True,
         "gazette_wording": [("ovog zakona.“\n", "ovog zakona.“.\n")]},
        {"act": "119/21", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20doprinosima_la.zip",
         "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_doprinosima_la.zip", "end": "Broj: 02/1-021-1065 /21", "compare": True,
         "strict": True, "gazette_wording": [("lična primanja.“\n", "lična primanja“.\n")]},
        {"act": "56/22", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20doprinosima%2C%20hp_la.zip",
         "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_doprinosima_hp_la.zip", "end": "Broj: 02/1-021-575/22"},
        {"act": "132/22", "url": ASSEMBLY + "lat%20Zak%20o%20dopunama%20Zakona%20o%20doprinosima_la.zip",
         "file": "lat_Zak_o_dopunama_Zakona_o_doprinosima_la.zip", "end": "Broj: 02/1-021-1291/22"},
        {"act": "112/23", "url": ASSEMBLY + "lat_zakon_o_dopunama_zakona_o_doprinosima_hp_la.zip",
         "file": "lat_zakon_o_dopunama_zakona_o_doprinosima_hp_la.zip", "end": "Broj: 02/1-021-1450/23"},
        {"act": "110/24", "url": ASSEMBLY + "lat_zak_o_doprinosima_hp_la.zip", "file": "lat_zak_o_doprinosima_hp_la.zip",
         "end": "Broj: 02/1-021-1499/24"},
        {"act": "114/25", "url": ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20doprinosima.zip",
         "file": "Zak_o_izmj_i_dop_Zak_o_doprinosima.zip", "end": "Broj: 02/1-021-1628/25"},
    ],
    "corrections": [],
    "notes": NOTES,
    "recipe": "rs_contributions.py",
    "other_urls": [
        "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=doprinosima",
        TAX + "2022/06/Zakon-o-izmjenama-i-dopunama-Zakona-o-doprinosima-i-porezu-na-dohodak-.pdf",
        TAX + "2023/12/doprinosi.pdf",
        TAX + "2024/12/Scan25122024-1.pdf",
        TAX + "2025/12/Doprinosi.pdf",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the copy compared with")
    args = parser.parse_args()
    rs_education.build(ACT, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
