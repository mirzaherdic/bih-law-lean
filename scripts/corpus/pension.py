#!/usr/bin/env python3
"""Ingests the pension and disability insurance laws (roadmap phase 4, pensions sweep, stage 1; MH-129).

  python3 scripts/corpus/pension.py [--offline] [--only KEY]

  fbih  Zakon o penzijskom i invalidskom osiguranju (FBiH, 13/18): the Government of FBiH's old register
        (fbih_register.py), with the amending laws 90/21 (the Parliament of FBiH's PDF of the law as adopted),
        19/22, 47/24, 19/25 and 6/26 (the Government's new register) applied by amend.py.

The RS Zakon o penzijskom i invalidskom osiguranju (134/11 with its later changes) is built by rs_pension.py (MH-393).
The state and Brčko District have no pension and disability insurance law (searched in
the act lists of Službeni glasnik BiH and the Brčko Assembly's register).

The build is procurement.py's (build_act): the page is cut between "start" and "end_line", split into articles, and
each amending act's edits (scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied, every inserted text
looked up in the amending act's page first. --offline re-splits the originals already downloaded to
corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import procurement  # noqa: E402

FBIH_REGISTER = fbih_register.BASE
FBIH_NEW = "https://fbihvlada.gov.ba/bs/"
PFBIH = "https://parlamentfbih.gov.ba/v2/userfiles/file/"
TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-129)"


FBIH_NOTES = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 13/18 (21 February 2018, act list); in force on the "
    "eighth day after publication (čl. 153). It repealed the Zakon o penzijskom i invalidskom osiguranju 29/98, 49/00, "
    "32/01, 73/05, 59/06, 4/09 and 55/12 (čl. 152). The organisation of the insurer (Federalni zavod za penzijsko i "
    "invalidsko osiguranje, 'nosilac osiguranja', čl. 2 tač. j) is left to a special law (čl. 7 st. 2).",
    "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2018, "
    "/bosanski/zakoni/2018/zakoni/7.htm, Bosnian; Croatian 7h.htm, not used), the Government's copy of the text as "
    "published, not a gazette page. The table of čl. 67 st. 5 (degree of physical disability, its class and the "
    "allowance as a percentage of the base) is kept one cell per line, row by row, as the page prints it: the three "
    "column heads, then '100%', '1', '60%' and so on.",
    "Not an official consolidated text: 13/18 with five amending laws applied by scripts/corpus/pension.py (amend.py, "
    "41 edits): the Zakon o izmjenama Zakona o penzijskom i invalidskom osiguranju 90/21 (10 November 2021; in force on "
    "the eighth day after publication, its čl. 4); the Zakon o izmjenama i dopunama 19/22 (11 March 2022; čl. 10, eighth "
    "day); the Zakon o izmjeni i dopuni 47/24 (21 June 2024; House of Representatives 28 and 29 May 2024, House of "
    "Peoples 12 June 2024, ukaz of 18 June 2024; čl. 3, eighth day); the Zakon o izmjenama 19/25 (14 March 2025; čl. 2, "
    "eighth day); and the Zakon o izmjenama i dopuni 6/26 (24 January 2026; House of Representatives 19 and 20 January "
    "2026, House of Peoples 23 January 2026, ukaz of 23 January 2026; in force on the eighth day after publication 'a "
    "primjenjivat će se od 01.01.2026. godine', čl. 13: applied from a day before it entered into force). Each later act "
    "cites the earlier ones (6/26: '13/18, 90/21, 19/22, 47/24 i 19/25').",
    "Sources of the amending laws: 90/21 is the Parliament of FBiH's PDF of the law as adopted (parlamentfbih.gov.ba/v2, "
    "'Usvojeni materijali_2021/Zakon-izm- PIO_bos.pdf'), not the gazette page: the Government's 2021 register lists the "
    "law without a page, next to the issue line of 92/21 (17 November 2021); the act list of 90/21 (ukaz) and the later "
    "laws' citations give 90/21. 19/22, "
    "47/24, 19/25 and 6/26 are the Government's new register (fbihvlada.gov.ba/bs/, 'Hronološki registar zakona' 2022 "
    "item 11, 2024 item 9, 2025 item 12, 2026 item 4; the 2026 register titles it 'Zakon o izmjenama i dopuni Zakona o "
    "penzijsko invalidskom osiguranju', the law itself '… o penzijskom i invalidskom osiguranju'). Issue numbers and "
    "dates are from the act lists of Službene novine FBiH (gazette_toc.py) and the registers' issue headings.",
    "Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --match PENZIJ --match MIROVIN, read "
    "2026-12-16, MH-129) list the ukaz of 13/18 and of the five amending laws above and no other law amending this act; "
    "the other hits are the insurer's notices and decisions under it and two special laws on pensions under the state "
    "Zakon o službi u Oružanim snagama BiH (25/22, 81/23), which do not amend it. Issues 2018/090, 2019/059, 2019/061, "
    "2022/004 and 2022/005 list no act and their PDFs were not conclusive (not covered).",
    "Judgments, none applied to the text. Constitutional Court of FBiH (MH-1152; the Court's pages in the "
    "Internet Archive's copies, read 2026-12-24): U-36/18 of 12. 11. 2019 (93/19; pid=636) found čl. 116 (the "
    "difference to the full pension of early-retired insurees, paid from the budget only for some laws) not in "
    "conformity with the Constitution, and its ruling of 9. 12. 2020 (94/20) says the judgment was not carried "
    "out; U-13/22 of 9. 5. 2023 (42/23; pid=828) found čl. 9 of 19/22, which added to čl. 116, not in conformity. "
    "47/24 čl. 2 has since deleted čl. 116, so nothing is left to remove. U-17/24 of 13. 5. 2025 (pid=971) found "
    "čl. 79 st. 2 and čl. 80 st. 2 in conformity; U-11/24 (pid=902) and U-13/23 (pid=874) rejected requests on "
    "čl. 79, 80 and on 19/22 čl. 9, U-34/25 of 29. 1. 2026 (pid=1001) one on čl. 46 st. 1. "
    "Constitutional Court of BiH, U-5/24 (30 May 2024, Službeni glasnik BiH 43/24 "
    "of 21 June 2024) removed from čl. 147 st. 1 the words 'sa prebivalištem u Federaciji ili Distriktu Brčko "
    "Bosne i Hercegovine' (the Court's overview of rulings on FBiH acts, ustavnisud.ba, read 2026-12-23; the decision "
    "itself read in the gazette in MH-3242: it also repealed čl. 2 st. 3 of the rulebook on funeral costs, 47/18); 6/26 "
    "čl. 12 has since replaced čl. 147 st. 1 without them.",
    "Readings of 90/21: čl. 1 replaces '0,5', '0,041666' and '0,001388' in čl. 44 st. 5 by '1', '0,083332' and "
    "'0,002777', so the text reads '… iznose 1 bodova, …' (as the edit gives). čl. 2 replaces čl. 144 ('mijenja se i "
    "glasi') by the quoted sentence, which says 'iz člana 40. Zakona' (90/21 čl. 1 abbreviates this law as 'Zakon'): kept "
    "as quoted; the article's title stays. čl. 3 deletes 'i 144' in čl. 145; the ordinal dot of '144.' goes with it, so "
    "the text reads 'Osiguranicima iz čl. 142., 143. ovog zakona' (no conjunction is left; as the edit gives).",
    "Readings of 19/22: čl. 1 adds its words 'na kraju rečenice' of čl. 2 tač. k); the quoted words end with a full stop, "
    "so the comma and words replace the point's full stop. čl. 2 deletes 'Bosne i Hercegovine (u daljnjem tekstu: "
    "Federacija)' from čl. 7 st. 2, which then ends 'u Federaciji.' (the abbreviation is now defined in čl. 2 tač. k). "
    "čl. 3 turns the full stop of čl. 49 st. 1 tač. b) into a comma and adds tač. c). čl. 4 adds '(2)' to čl. 69 "
    "'iza stava (1)', though čl. 69 prints its first paragraph without a number: kept so (first paragraph unnumbered, "
    "then '(2)'); 47/24 does the same in čl. 89. čl. 5 replaces 'realnog bruto društvenog proizvoda' after 'procenta "
    "porasta' and after 'stope rasta' in čl. 79 st. 1 (both occurrences). čl. 8 and čl. 9 amend čl. 82 and čl. 116, "
    "which later acts replace or delete (below).",
    "Readings of 19/25: its single amending article is printed without the heading 'Član 1.' (the next is 'Član 2.'). It "
    "says 'dosadašnji stavovi (2) i (3) mijenjaju se i glase' and prints new st. (2) and (3), then 'Dosadašnji stav (3) "
    "postaje stav (4).': read as st. (2) replaced, the new st. (3) inserted, and the former st. (3) (the insurer's act "
    "on the procedure) kept as st. (4), to which the new st. (2) refers ('u skladu sa stavom (4) ovog člana'). Its new "
    "st. (3) prints 'srazmjеrnu' with a Cyrillic 'е'. All of čl. 82 was replaced by 6/26 čl. 7, so none of this text "
    "stands.",
    "Readings of 47/24 and 6/26: 47/24 čl. 1 adds 'i invalidsku' after 'porodičnu' in the title of čl. 89 ('u nazivu "
    "člana'); čl. 2 deletes čl. 116 ('Član 116. briše se'), kept as '(brisano)' with its title, as 6/26 čl. 5 deletes "
    "čl. 80. 6/26 replaces čl. 79, 81, 82, 124 and 125 ('mijenja se i glasi', the quoted article with its number and "
    "title): čl. 81 and 82 get the new titles quoted ('Najniža, zajamčena i najviša penzija'; 'Izuzeci od najniže i "
    "zajamčene penzije i isplata razlike penzije'). 6/26 čl. 11 replaces čl. 130 st. (3) and deletes st. (4) and (5). "
    "Kept as in the amending texts: straight quotation marks in quoted citations ('(\"Službene novine Federacije BiH\", "
    "broj 24/00)'); 'ovog Zakona' (19/25); 'ako bi stopa koji predstavlja zbir … odnosno smanjena indeksa' (6/26, čl. 79 "
    "st. 3); and in čl. 124 st. (2) the words 'kamate na novčana sredstva i sredstva uplaćena za usluge stručnih službi "
    "nosioca osiguranja' printed twice. The 6/26 page writes the 'č' of 'člana 124.' (čl. 125 st. 1) as 'c' with a "
    "combining caron; the text here uses the composed letter (Unicode NFC), the same letter.",
]

ACTS = {
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-penzijskom-i-invalidskom-osiguranju",
        "title": "Zakon o penzijskom i invalidskom osiguranju",
        "gazette": "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
        "url": FBIH_REGISTER + "2018/zakoni/7.htm",
        "published": {"issue": "13/18", "date": "2018-02-21", "source": TOC},
        "reader": "fbih_register",
        "start": "ZAKON",
        "end_line": "Predsjedavajući",
        "amendments": [
            {"act": "90/21", "file": "90-21.pdf", "url": PFBIH + "Usvojeni%20materijali_2021/Zakon-izm-%20PIO_bos.pdf"},
            {"act": "19/22", "file": "19-22.html",
             "url": FBIH_NEW + "10-zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-invalidskom-osiguranju"},
            {"act": "47/24", "file": "47-24.html",
             "url": FBIH_NEW + "zakon-o-izmjeni-i-dopuni-zakona-o-penzijskom-i-invalidskom-osiguranju"},
            {"act": "19/25", "file": "19-25.html",
             "url": FBIH_NEW + "12-zakon-o-izmjenama-zakona-o-penzijskom-i-invalidskom-osiguranju"},
            {"act": "6/26", "file": "6-26.html",
             "url": FBIH_NEW + "4-zakon-o-izmjenama-i-dopuni-zakona-o-penzijsko-invalidskom-osiguranju"},
        ],
        "also": [FBIH_REGISTER + "2018/zakoni/7h.htm"],
        "notes": FBIH_NOTES,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
