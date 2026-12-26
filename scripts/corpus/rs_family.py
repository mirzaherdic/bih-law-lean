#!/usr/bin/env python3
"""Ingests the RS Porodični zakon, 17/23 with 27/24, 20/25 (Constitutional Court) and 61/25 applied (MH-2319).

The National Assembly's adopted texts are compared with the gazette page of 17/23; the edits are in
scripts/corpus/amendments/rs-porodicni-zakon.json. --compare prints every word difference from the gazette page. The norms are in
family_norms_rs.txt (family_norms.py): run that again after a rebuild.

  python3 scripts/corpus/rs_family.py [--offline] [--compare]
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

# The downloads need no contact details in the request.
rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 8 February 2023 (Broj 02/1-021-96/23), Službeni glasnik RS 17/23 of "
    "22 February 2023, in force since 1 September 2023 (čl. 349). It repealed the Porodični zakon 54/02, 41/08, 63/14 and 56/19 (čl. 348).",
    "Not an official consolidated text: the Assembly's adopted text of 17/23 was compared word by word, with case and punctuation, with "
    "the gazette pages (posted by the Chamber of Commerce of RS), and 27/24 (26 March 2024) and 61/25 (16 July 2025) were applied by "
    "hand-written edits. No gazette page of 27/24 or 61/25 was found: their text is that of the Assembly's adopted laws.",
    "Constitutional Court of RS, U-4/24 of 26 February 2025 (20/25): čl. 141 and čl. 149 st. 2 are not in line with the Constitution. "
    "61/25 added čl. 141a and rewrote čl. 149; čl. 141 is kept without text. 61/25 čl. 3 st. 1 says that čl. 141a enters into force on "
    "6 March 2025, before 61/25 itself was published.",
    "Constitutional Court of RS, U-50/23 of 26 June 2024 (59/24): čl. 346 as in 17/23 was unconstitutional while in force. 27/24 čl. 26 "
    "had already replaced it, so it changes nothing here. The gazette pages of 20/25 and 59/24 were not read, only the Court's PDFs.",
    "Amendment check: act lists of the gazette 2023 to 124/26 (gazette_toc.py) show only 17/23, 27/24 and 61/25 for this law; the lists of "
    "74/24 and 104/24 were not conclusive. 61/25 čl. 1 itself lists 17/23, 27/24, 59/24 and 20/25.",
    "As published: čl. 270 st. 3 'poništen ili razveden ili poništen' (27/24); čl. 34 st. 3 cites st. 1 for the court's decision of st. 2; "
    "čl. 136 cites čl. 128 st. 3 for the mother's statement of st. 1 and 2; čl. 193 st. 4 'socijalne zaštitu'; čl. 304 st. 2 "
    "'ovog člana ovog člana'.",
]
TEXT_FIXES = [
    ("čl. 129", "iz člana 128. stava 3. ovog", "iz člana 128. stav 3. ovog"),
    ("čl. 136", "iz člana 128. stava 3. ovog", "iz člana 128. stav 3. ovog"),
    ("čl. 201", "djeci, kojeg donosi", "djeci, koji donosi"),
    # case and punctuation (the strict comparison)
    ("čl. 18", "to potrebno i druge", "to potrebno, i druge"),
    ("čl. 19", "saopštenja matičara, uložiti prigovor", "saopštenja matičara uložiti prigovor"),
    ("čl. 27", "zaključe brak, matičar upisuje", "zaključe brak matičar upisuje"),
    ("čl. 46", "se poništiti, ako je", "se poništiti ako je"),
    ("čl. 46", "bračnih supružnika, ako je", "bračnih supružnika ako je"),
    ("čl. 47", "prvom stepenu, ako utvrdi", "prvom stepenu ako utvrdi"),
    ("čl. 48", "se poništiti, ako ga", "se poništiti ako ga"),
    ("čl. 54", "bračnih supružnika, ako oni", "bračnih supružnika ako oni"),
    ("čl. 65", "bračnog supružnika, mogu nastaviti", "bračnog supružnika mogu nastaviti"),
    ("čl. 90", "tiču djeteta, najbolji interes", "tiču djeteta najbolji interes"),
    ("čl. 117", "pravo žalbe shodno se", "pravo žalbe, shodno se"),
    ("čl. 124", "roditeljskog prava, sud će", "roditeljskog prava sud će"),
    ("čl. 124", "vratiti roditelju, ako prestane", "vratiti roditelju ako prestane"),
    ("čl. 127", "prestanku braka, smatra se", "prestanku braka smatra se"),
    ("čl. 150", "van braka, može osporavati", "van braka može osporavati"),
    ("čl. 154", "njegova žena, ako je", "njegova žena ako je"),
    ("čl. 177", "zasnivanje usvojenja, dijete daje", "zasnivanje usvojenja dijete daje"),
    ("čl. 183", "deset godina, potreban je", "deset godina potreban je"),
    ("čl. 184", "ili staratelja, dužan je", "ili staratelja dužan je"),
    ("čl. 196", "zasnivanje usvojenja, podnosioci zahtjeva", "zasnivanje usvojenja podnosioci zahtjeva"),
    ("čl. 212", "nadležnih organa, radi vaspitanja", "nadležnih organa radi vaspitanja"),
    ("čl. 215", "sličnu ustanovu, organ starateljstva", "sličnu ustanovu organ starateljstva"),
    ("čl. 239", "i vaspitanje, ako nađe", "i vaspitanje ako nađe"),
    ("čl. 242", "sposobnosti štićenika, radi ponovnog", "sposobnosti štićenika radi ponovnog"),
    ("čl. 243", "poslovna sposobnost, organ starateljstva", "poslovna sposobnost organ starateljstva"),
    ("čl. 243", "te odluke, lice kome", "te odluke lice kome"),
    ("čl. 246", "poslovna sposobnost, u dužnostima", "poslovna sposobnost u dužnostima"),
    ("čl. 254", "prebivalište štićenika mijenja se", "prebivalište štićenika, mijenja se"),
    ("čl. 254", "sukobu nadležnosti, dužan je", "sukobu nadležnosti dužan je"),
    ("čl. 255", "organ starateljstva, pokreće organ", "organ starateljstva pokreće organ"),
    ("čl. 262", "interesu štićenika, podmiruju se", "interesu štićenika podmiruju se"),
    ("čl. 263", "pod starateljstvo, uređuje se", "pod starateljstvo uređuje se"),
    ("čl. 267", "ostvaruje prihode, dužno je", "ostvaruje prihode dužno je"),
    ("čl. 267", "te imovine, dužno je", "te imovine dužno je"),
    ("čl. 279", "pravo koristi, zaključi novi", "pravo koristi zaključi novi"),
    ("čl. 280", "ovog zakona, ima pravo", "ovog zakona ima pravo"),
    ("čl. 283", "pravo koristi, stupi u", "pravo koristi stupi u"),
    ("čl. 291", "alimentira izdržavanje ostvaruje u", "alimentira izdržavanje, ostvaruje u"),
    ("čl. 296", "roditeljsko pravo, sud može", "roditeljsko pravo sud može"),
    ("čl. 301", "bračnih supružnika, predstavljaju posebnu", "bračnih supružnika predstavljaju posebnu"),
    ("čl. 304", "tome doprinio, ima pravo", "tome doprinio ima pravo"),
    ("čl. 305", "zajedničkoj svojini, može raspolagati", "zajedničkoj svojini može raspolagati"),
    ("čl. 316", "bračnih ugovora koji vodi", "bračnih ugovora, koji vodi"),
    ("čl. 316", "način vođenja registra iz stava", "način vođenja Registra iz stava"),
    ("čl. 321", "zajedničkoj imovini, izvršena je", "zajedničkoj imovini izvršena je"),
    ("čl. 327", "ovog zakona, dužni su", "ovog zakona dužni su"),
    ("čl. 328", "u brak, ne odgovara", "u brak ne odgovara"),
    ("čl. 331", "toku braka, ne vraćaju", "toku braka ne vraćaju"),
    ("čl. 333", "zajednice života kao i", "zajednice života, kao i"),
    ("čl. 333", "ovog zakona smatra se", "ovog zakona, smatra se"),
    ("čl. 333", "člana 342 st.", "člana 342. st."),
    ("čl. 337", "ovim zakonom, supsidijarno se", "ovim zakonom supsidijarno se"),
    ("čl. 338", "zajedničku imovinu, bez saglasnosti", "zajedničku imovinu bez saglasnosti"),
    ("čl. 339", "roditeljsko pravo, ako bi", "roditeljsko pravo ako bi"),
    ("čl. 345", "bio valjan, ne može", "bio valjan ne može"),
    ("čl. 347", "Pravilnik o jedinstvenom ličnom registru", "Pravilnik o Jedinstvenom ličnom registru"),
]
CORRECTIONS = []
ACT = {
    "slug": "porodicni-zakon",
    "strict": True,
    "title": "Porodični zakon",
    "gazette": "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25",
    "published": {"issue": "17/23", "date": "2023-02-22",
                  "source": "act list of Službeni glasnik Republike Srpske 17/2023 on online.slglasnik.org (gazette_toc.py, MH-2319)"},
    "base": {"act": "17/23", "url": ASSEMBLY + "Porodicni%20zakon_la.zip", "file": "17-23.zip"},
    "title_above": True,
    "numbered_subtitles": True,
    "gazette_pages": {
        "17/23": {"url": "https://infobiz.komorars.ba/wp-content/uploads/2023/03/Broj-017.pdf", "file": "17-23.pdf",
                  "start": "ПОРОДИЧНИ ЗАКОН\nГЛАВА", "end": "Број: 02/1-021-",
                  "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "562-099-00004292-34")],
                  "layer_fixes": [("О дузимање", "Одузимање")]},
    },
    "amendments": [
        {"act": "27/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_porodicnog_zakona_la.zip", "file": "27-24.zip", "end": "Broj:02/1-021-277/24"},
        {"act": "61/25", "url": ASSEMBLY + "zakon_o_izmjeni_i_dopuni_porodicnog_zakona_0.zip", "file": "61-25.zip", "end": "Broj: 02/1-021-837/25"},
    ],
    "annulled": [
        {"article": "čl. 141", "by": "20/25 (Ustavni sud RS U-4/24)",
         "footnote": "Utvrđuje se da član 141. i član 149. stav 2. Porodičnog zakona („Službeni glasnik Republike Srpske“ broj "
                     "17/23 i 27/24) nisu u saglasnosti sa Ustavom Republike Srpske."},
    ],
    "text_fixes": TEXT_FIXES,
    "corrections": CORRECTIONS,
    "notes": NOTES,
    "recipe": "rs_family.py",
    "other_urls": [LIST + x for x in ("porodicni-zakon", "zakon-o-izmjenama-i-dopunama-porodicnog-zakona-0",
                                      "zakon-o-izmjeni-i-dopuni-porodicnog-zakona")]
    + ["http://www.ustavnisud.org/database/pdf/U-50_23.pdf", "http://www.ustavnisud.org/database/pdf/U-4_24.pdf"],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    rs_education.build(ACT, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
