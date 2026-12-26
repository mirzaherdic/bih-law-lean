#!/usr/bin/env python3
"""Ingests the RS Zakon o prekršajima Republike Srpske (MH-98).

  python3 scripts/corpus/rs_misdemeanours.py [--offline] [--compare]

No official consolidated text exists on a free official site (the gazette's e-RP database is paid), so the act is built
as the other RS laws are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net) is
split, compared word by word, then with case and punctuation too ("strict"), with the gazette page the Ministry of
Finance of RS posted (read via the Wayback Machine), and the amending laws are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-prekrsajima-republike-srpske.json. The gazette pages of 110/16 and 100/17 come from
the same ministry; none was found of 90/23, whose inserted text is looked up in the adopted text alone.

  zakon-o-prekrsajima-republike-srpske   Zakon o prekršajima Republike Srpske 63/14, 110/16, 100/17, 90/23.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path
from urllib.parse import quote

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
COURT = "http://www.ustavnisud.org/OdlukeTxt.aspx?id="


def ministry(stamp: str, name: str) -> str:
    """The Ministry of Finance's copy of a gazette page, as the Wayback Machine captured it."""
    return (f"https://web.archive.org/web/{stamp}id_/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mf/Documents/"
            + quote(name))


NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 2 July 2014 (Broj: 01-992/14), Službeni glasnik Republike "
    "Srpske 63/14 (18 July 2014). In force on the eighth day after publication (čl. 245); it repealed the Zakon o prekršajima "
    "Republike Srpske 34/06, 1/09, 29/10, 109/11 (čl. 244). It governs misdemeanours set by laws of the Republic, decrees and "
    "decisions of its Government and decisions of town and municipal assemblies (čl. 4), and the procedure of the courts of the "
    "Republic, also for misdemeanours of the law of BiH (čl. 109).",
    "Not an official consolidated text: none exists on a free official site (the gazette's e-RP database is paid). The text is "
    "63/14 with the Zakon o izmjenama i dopunama 110/16 (22 December 2016; Broj: 02/1-021-1385/16), 100/17 (3 November 2017; "
    "Broj: 02/1-021-1099/17) and 90/23 (9 October 2023; Broj: 02/1-021-1053/23), each in force on the eighth day after "
    "publication. The act lists of the gazette (gazette_toc.py --match PREKRSAJ) name no other amending law "
    "from 2014 to 124/26 (checked 2026-12-26); 90/23 čl. 1 itself lists the earlier ones, and of the issues after it only 74/24 "
    "and 104/24 could not be read.",
    "Base text: the National Assembly's adopted text (.doc), compared with the gazette page of 63/14 (posted by the Ministry of "
    "Finance of RS, read via the Wayback Machine; its file name says '63-13') word by word, with case and punctuation, and "
    "corrected to the gazette's wording ('text_fixes' in the recipe). The gazette pages of 110/16 and 100/17 come from the same "
    "ministry and were compared the same way; where they differ from the adopted text, the inserted text is the gazette's. No "
    "gazette page of 90/23 was found: its text is the adopted one.",
    "Constitutional Court of Republika Srpska: U-14/14 (29 April 2015, 36/15) found čl. 232 unconstitutional, and U-12/20 (24 "
    "February 2021, 19/21) čl. 191 st. 5. Neither changes the text here: 110/16 čl. 12 deleted čl. 232, and 90/23 čl. 7 "
    "replaced čl. 191. For the time before those laws the decisions must be read with the text. Later decisions of the Court "
    "were not searched for in full.",
    "110/16 čl. 12 deletes čl. 232–234 (recorded as '(brisano)'). 90/23 čl. 1 adds item 7) to čl. 45 st. 1 without a final full "
    "stop: the full stop that ended item 6) now ends item 7). 110/16 čl. 11 puts 'pogrešno ili nepotpuno utvrđeno činjenično "
    "stanje,' in the place of 'materijalnih propisa o prekršajima' in čl. 217 st. 1 and 3; the sentences are kept as that makes them.",
    "As published: division titles are recorded as 'part', with 'NJ' and 'LJ' in capitals typed 'Nj', 'Lj'; the numbered titles of "
    "glava IX and XVIII as 'section'. Every article has a title, printed above its number. čl. 114 has one unnumbered paragraph, "
    "which čl. 115 and 117 cite as 'stav 1.'. Slips of the gazette are kept ('novčane kane', original čl. 235 st. 2; 'ponavljana', čl. 217 st. 3).",
]

# (article, the adopted text's words, the gazette's words): the gazette page of 63/14 is the published text
GAZETTE_WORDING = [
    ("čl. 1", "zakonom uređuje se", "zakonom uređuju se"),
    ("čl. 9", "izboru, ili ukoliko", "izboru ili, ukoliko"),
    ("čl. 9", ") ispitaju ili", ") ispita ili"),
    ("čl. 9", "ne razumiju jezik", "ne razumije jezik"),
    ("čl. 10", "pomoći, ukoliko", "pomoći ukoliko"),
    ("čl. 10", "bude obaviješten o", "bude obaviješteno o"),
    ("čl. 10", "prekršaja odmah", "prekršaja, odmah"),
    ("čl. 10", "lica, propisuje", "lica propisuje"),
    ("čl. 11", "prekršaju, da", "prekršaju da"),
    ("čl. 11", "prekršaj,", "prekršaj;"),
    ("čl. 11", "čiju naležnost spada", "čiju nadležnost spada"),
    ("čl. 11", "prekršaji,", "prekršaji;"),
    ("čl. 11", "postupak,", "postupak;"),
    ("čl. 11", "prekršaja,", "prekršaja;"),
    ("čl. 11", "propisu, koristiće", "propisu koristiće"),
    ("čl. 11", "zakonu, ukoliko", "zakonu ukoliko"),
    ("čl. 18", "otkloniti, i", "otkloniti i"),
    ("čl. 18", "nehata, ili", "nehata ili"),
    ("čl. 18", "nužde, može", "nužde može"),
    ("čl. 19", "kazniti, ako", "kazniti ako"),
    ("čl. 19", "prekršaja, smatraće", "prekršaja smatraće"),
    ("čl. 21", "zakona, odgovara", "zakona odgovara"),
    ("čl. 24", "olako držao da", "olako smatrao da"),
    ("čl. 25", "obilježja, ili", "obilježja ili"),
    ("čl. 30", "pomagač, u", "pomagač u"),
    ("čl. 31", "člana, pravno", "člana pravno"),
    ("čl. 36", "člana za", "člana, za"),
    ("čl. 42", "porođaja dok", "porođaja, dok"),
    ("čl. 43", "KM za", "KM, za"),
    ("čl. 43", "opštine, novčana", "opštine novčana"),
    ("čl. 46", "ublažiti, tako", "ublažiti tako"),
    ("čl. 57", "zahtjev ponosioca zahtjeva", "zahtjev podnosioca zahtjeva"),
    ("čl. 61", "ne budu mogli biti", "ne mogu biti"),
    ("čl. 61", "novčane protivrijednosti.", "novčane protivvrijednosti."),
    ("čl. 63", "sa Zakonom o osnovama bezbjednosti saobraćaja.", "sa Zakonom o osnovima bezbjednosti saobraćaja."),
    ("čl. 63", "i Zakonom o osnovama bezbjednosti saobraćaja na", "i Zakonom o osnovima bezbjednosti saobraćaja na"),
    ("čl. 65", "u zdrastvenoj ustanovi", "u zdravstvenoj ustanovi"),
    ("čl. 74", "upozorenje se može izreći", "upozorenje može se izreći"),
    ("čl. 98", "ministarstvo nadležano za", "ministarstvo nadležno za"),
    ("čl. 98", "licu kome je", "licu kojem je"),
    ("čl. 98", "člana, ne", "člana ne"),
    ("čl. 98", "protiv koga je", "protiv kojeg je"),
    ("čl. 99", "kada protekne dvije", "kada proteknu dvije"),
    ("čl. 115", "u prekršajanom postupku", "u prekršajnom postupku"),
    ("čl. 116", "zakona, mogu", "zakona mogu"),
    ("čl. 119", "opštoj sjenica tog", "opštoj sjednici tog"),
    ("čl. 125", "člana, nije", "člana nije"),
    ("čl. 126", "advokat koga u", "advokat kojeg u"),
    ("čl. 129", "zapisnicima, shodno", "zapisnicima shodno"),
    ("čl. 134", "okrivljeni kome je", "okrivljeni kojem je"),
    ("čl. 136", "Lice kome pismeno", "Lice kojem pismeno"),
    ("čl. 138", "lica kome se", "lica kojem se"),
    ("čl. 139", "lice kome je", "lice kojem je"),
    ("čl. 139", "strane, upisati", "strane upisati"),
    ("čl. 140", "lica kome pismeno", "lica kojem pismeno"),
    ("čl. 142", "lice kome dostavljanje", "lice kojem dostavljanje"),
    ("čl. 142", "lica kome dostavljanje", "lica kojem dostavljanje"),
    ("čl. 142", "člana, obavijestiće", "člana obavijestiće"),
    ("čl. 143", "lice kome se", "lice kojem se"),
    ("čl. 144", "lice kome je", "lice kojem je"),
    ("čl. 144", "adresi, umro", "adresi umro"),
    ("čl. 144", "dostave, vratiti", "dostave vratiti"),
    ("čl. 146", "lice kome se", "lice kojem se"),
    ("čl. 146", "poštom, potvrđuje", "poštom potvrđuje"),
    ("čl. 149", "lica protiv koga je izdat", "lica protiv kojeg je izdat"),
    ("čl. 149", "lice protiv koga je izdat", "lice protiv kojeg je izdat"),
    ("čl. 153", "a kome je", "a kojem je"),
    ("čl. 155", "nalogom, za", "nalogom za"),
    ("čl. 155", "odlučivanje, utvrditi", "odlučivanje utvrditi"),
    ("čl. 162", "člana se može i", "člana može se i"),
    ("čl. 169", "okrivljenog koga treba", "okrivljenog kojeg treba"),
    ("čl. 169", "Lice kome je", "Lice kojem je"),
    ("čl. 170", "kod koga se", "kod kojeg se"),
    ("čl. 170", "branioca koga samo", "branioca kojeg samo"),
    ("čl. 195", "na kome je", "na kojem je"),
    ("čl. 196", "protiv koga je", "protiv kojeg je"),
    ("čl. 212", "dostaviti dugostepenom sudu", "dostaviti drugostepenom sudu"),
    ("čl. 216", "ako se postupak", "ako je postupak"),
    ("čl. 216", "postupak trebalo obustaviti,", "postupak trebao biti obustavljen,"),
    ("čl. 226", "koji donose ministar", "koji donosi ministar"),
    ("čl. 230", "kažnjenom nadležn organ", "kažnjenom nadležni organ"),
    ("čl. 230", "bilo koju promjena registracije pravnog", "bilo koju promjenu registracije pravnog"),
    ("čl. 230", "bilo koju promjena registracije preduzetničke", "bilo koju promjenu registracije preduzetničke"),
    ("čl. 232", "slobode posebim rješenjem", "slobode posebnim rješenjem"),
    ("čl. 232", "stranaka, samo", "stranaka samo"),
    ("čl. 234", "korišćenju navedih prava", "korišćenju navedenih prava"),
    ("čl. 234", "dostavi dugostepenom sudu", "dostavi drugostepenom sudu"),
    ("čl. 235", "sud kome je", "sud kojem je"),
    ("čl. 235", "dostavi dugostepenom sudu", "dostavi drugostepenom sudu"),
    ("čl. 241", "prema Programu edukacije", "prema programu edukacije"),
    ("čl. 242", "donijeće Uputstvo o", "donijeće uputstvo o"),
    ("čl. 242", "donijeće Pravilnik o", "donijeće pravilnik o"),
]

# paragraph and item numbers the .doc sets as Word list numbering, taken from the gazette page
GAZETTE_NUMBERS = [
    ("čl. 79", "U prvom stepenu za", "(1) U prvom stepenu za"),
    ("čl. 79", "Kada sudi u drugom", "(2) Kada sudi u drugom"),
    ("čl. 79", "Vijeće sastavljeno od troje", "(3) Vijeće sastavljeno od troje"),
    ("čl. 92", "Mjeru pojačanog nadzora roditelja,", "(1) Mjeru pojačanog nadzora roditelja,"),
    ("čl. 92", "Pri izricanju mjere iz stava 1. ovog člana sud", "(2) Pri izricanju mjere iz stava 1. ovog člana sud"),
    ("čl. 92", "Pri izricanju mjere iz stava 1. ovog člana,", "(3) Pri izricanju mjere iz stava 1. ovog člana,"),
    ("čl. 92", "Ova mjera može da", "(4) Ova mjera može da"),
    ("čl. 93", "Ako roditelji, usvojilac, odnosno", "(1) Ako roditelji, usvojilac, odnosno"),
    ("čl. 93", "Dok traje ova mjera,", "(2) Dok traje ova mjera,"),
    ("čl. 93", "Organ starateljstva brine se", "(3) Organ starateljstva brine se"),
    ("čl. 93", "Ova mjera može da", "(4) Ova mjera može da"),
    ("čl. 93", "Kada organ starateljstva zadužen", "(5) Kada organ starateljstva zadužen"),
    ("čl. 95", "Za izvršenje vaspitnih mjera", "(1) Za izvršenje vaspitnih mjera"),
    ("čl. 95", "Organ starateljstva dužan je", "(2) Organ starateljstva dužan je"),
    ("čl. 95", "Sudija i stručni savjetnici", "(3) Sudija i stručni savjetnici"),
    ("čl. 95", "Nadležni organ starateljstva dužan", "(4) Nadležni organ starateljstva dužan"),
    ("čl. 95", "Izvještaji iz stava 4.", "(5) Izvještaji iz stava 4."),
    ("čl. 98", "Evidenciju o izrečenim vaspitnim", "(1) Evidenciju o izrečenim vaspitnim"),
    ("čl. 98", "Podaci o izrečenim vaspitnim", "(2) Podaci o izrečenim vaspitnim"),
    ("čl. 98", "Lica koja su na", "(3) Lica koja su na"),
    ("čl. 98", "Podaci o izrečenoj vaspitnoj", "(4) Podaci o izrečenoj vaspitnoj"),
    ("čl. 198", "Prekršajni postupak se završava", "(1) Prekršajni postupak se završava"),
    ("čl. 214", "Odlučujući o žalbi, drugostepeni", "(1) Odlučujući o žalbi, drugostepeni"),
    ("čl. 241", "O sticanju posebnih znanja", "(1) O sticanju posebnih znanja"),
    ("čl. 241", "Ministarstvo pravde, Ministarstvo zdravlja", "(2) Ministarstvo pravde, Ministarstvo zdravlja"),
    ("čl. 11", "nadležna ministarstva i", "1. nadležna ministarstva i"),
    ("čl. 11", "Ministarstvo unutrašnjih poslova,", "2. Ministarstvo unutrašnjih poslova,"),
    ("čl. 11", "nadležni organi jedinica", "3. nadležni organi jedinica"),
    ("čl. 11", "privredna društva i", "4. privredna društva i"),
]

ACTS = [
    {
        "slug": "zakon-o-prekrsajima-republike-srpske",
        "strict": True,
        "title": "Zakon o prekršajima Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23",
        "published": {"issue": "63/14", "date": "2014-07-18",
                      "source": "act list of Službeni glasnik Republike Srpske 63/2014 on online.slglasnik.org (gazette_toc.py, MH-98)"},
        "base": {"act": "63/14", "url": ASSEMBLY + "Zakon_o_prekrsajima_RS_la.zip", "file": "Zakon_o_prekrsajima_RS_la.zip"},
        "title_above": True,
        "line_fixes": [("GLAVA", "GLAVA IX"), ("IX NADLEŽNOST I IZUZEĆE", "NADLEŽNOST I IZUZEĆE"),
                       ("Broj: 01-992/14 PREDSJEDNIK", None), ("Datum: 02. jul 2014. godine NARODNE SKUPŠTINE", None),
                       ("Mr Igor Radojičić", None)],
        "join_lines": ["Tok i prekid zastarjelosti pokretanja i vođenja", "strance i lica koja nemaju stalno"],
        "gazette_pages": {
            "63/14": {"url": ministry("20251107121718", "Закон о прекршајима СГ 63-13.pdf"), "file": "63-14.pdf",
                      "start": "ЗАКОН\nО ПРЕКРШАЈИМА", "end": "Број: 01-992/14",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Бања Лука 562-099-00004292-34")]},
            "110/16": {"url": ministry("20251107120352", "Закон о прекршајима_измјене и допуне СГ РС 110_16.pdf"),
                       "file": "110-16.pdf",
                       "remove": ["4 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 110 22.12.2016.\n"], "start": "ЗАКОН\nО ИЗМЈЕНАМА", "end": "Број: 02/1-021-1385/16"},
            "100/17": {"url": ministry("20251123181946", "Закон о прекршајима Републике Српске_измјене и допуне СГ РС 100_17.pdf"),
                       "file": "100-17.pdf",
                       "remove": ["3.11.2017. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 100 5\n"], "start": "ЗАКОН\nО ИЗМЈЕНАМА", "end": "Број: 02/1-021-1099/17",
                       "lookalikes": True},
        },
        "amendments": [
            # the .doc holds the law twice; the first copy types 'lj' and 'nj' with a Cyrillic 'ј', the lookups transliterate
            {"act": "110/16", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20prekrsajima%20RS_la.zip",
             "file": "110-16.zip", "end": "Broj: 02/1-021-1385/16", "compare": True, "strict": True,
             "gazette_wording": [("zapeta se briše i dodaje riječ", "zapeta se briše i dodaje se riječ"),
                                 ("briše se i dodaje tačka", "briše se i dodaje se tačka"),
                                 ("dodaje se zapeta", "dodaju se zapeta"), ("107b. koji glase", "107b, koji glase"),
                                 ("stepena, ili po tazbini", "stepena ili po tazbini"), ("1) koja glasi", "1), koja glasi"),
                                 ("131a. koji glasi", "131a, koji glasi"), ("odlučivanje, može podnijeti", "odlučivanje može podnijeti"),
                                 ("stanje, dozvolјena je", "stanje dozvolјena je"), ("Čl. 232. do", "Čl. od 232. do"),
                                 ("6. i 7. koji glase", "6. i 7, koji glase"), ("kazna sud, koji je", "kazna sud koji je"),
                                 ("kazne zatvora, kažnjenom", "kazne zatvora kažnjenom"),
                                 ("glasniku Republike Srpske.“", "glasniku Republike Srpske“.")],
             "gazette_wording_all": [(".“\n", ".“.\n", 8)]},
            {"act": "100/17", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20prekrsajima%20Republike%20Srpske_la.zip",
             "file": "100-17.zip", "end": "Broj: 02/1-021-1099/17", "compare": True, "strict": True,
             "gazette_wording": [("novi stav 4. koji glasi", "novi stav 4, koji glasi"),
                                 ("koji postaje stav 6. poslije", "koji postaje stav 6, poslije")],
             "gazette_wording_all": [("dodaje se zapeta", "dodaju se zapeta", 4), ("novi stav 2. koji glasi", "novi stav 2, koji glasi", 2),
                                     ("U dosadašnjem stavu 5. koji", "U dosadašnjem stavu 5, koji", 2),
                                     ("U dosadašnjem stavu 7. koji", "U dosadašnjem stavu 7, koji", 1), (".“\n", ".“.\n", 6)]},
            {"act": "90/23", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_prekrsajima_rs_la.zip",
             "file": "90-23.zip", "end": "Broj: 02/1-021-1053/23"},
        ],
        "text_fixes": GAZETTE_NUMBERS + GAZETTE_WORDING,
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_misdemeanours.py",
        "other_urls": [LIST + "zakon-o-prekrsajima-republike-srpske-0",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-prekrsajima-republike-srpske-0",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-prekrsajima-republike-srpske-1",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-prekrsajima-republike-srpske-2",
                       COURT + "2261", COURT + "3996"],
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
