"""The acts of brcko_employment_bylaws.py: files on zzzbrcko.org with their SHA-256, transcriptions and notes (MH-3263)."""

SITE = "https://zzzbrcko.org/"
READ = "Read on 2027-01-02 from the Institute's site, which gives the signed PDF; not an official consolidated text."
COMPARED = "Transcribed by hand from the scan of the Latin copy and read against the Cyrillic one: numbers, deadlines and references are the same."
OLD_LAW = (
    "Made under the repealed law 33/04, 19/07, 25/08 and cites its articles; that law is not in the corpus. Whether it still applies, the texts "
    "do not say: the law 1/23 repeals the old law (čl. 82) and no bylaw, obliges the Institute to align its general acts within 90 days "
    "(čl. 79 st. 1), and no later act repealing this one was found. The Institute listed it among its current rulebooks (page updated 3 July 2026). "
    "Rights acquired and procedures begun before 1/23 follow the old rules (čl. 80).")
LETTERHEAD = (r"^\d{1,2}$|^asdfl$|marulića|^76100|049 217|zzzbrcko|facebook|[\u0400-\u04ff]|^pravilnik$|^o (uslovima|finansiranju i sufinansiranju programa i projekata od javnog)|"
              r"^((invalidsko )?osiguranje nezaposlenih lica$|interesa udruženja, fondacija|strane zavoda)")

ACTS = {
    "odluka-o-utvrdjivanju-obveznika-osnovici-i-stopi-doprinosa-kontroli-obracuna-i-uplata-doprinosa-za-obavezno-osiguranje-za-slucaj-nezaposlenosti": {
        "title": "Odluka o utvrđivanju obveznika, osnovici i stopi doprinosa, kontroli obračuna i uplata doprinosa za obavezno osiguranje za slučaj nezaposlenosti",
        "gazette": "broj 04-786/23 od 11. 4. 2023 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; objava u Službenom glasniku nije nađena)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-odluka-o-doprinosu-za-slucaj-nezaposlenosti-04-786-23.txt",
        "files": [("latinica.pdf", "dokumenti/odluka o utvrdjivanju obveznika lat.pdf", "be075ab6881d619efe24f4622439c00811eb8c4ae5d77e87d639f408e158201e")],
        "notes": [
            READ + " Transcribed by hand from the scan; no Cyrillic copy was found.",
            "Adopted under čl. 51 st. 2 of the law 1/23 at the session of 7 April 2023. In force on the day the Government consented (čl. 9): the enacting clause dates the "
            "consent 22 December 2023, after the decision's own date. The gazette čl. 9 names for publication was not found.",
            "As published: 'bruto plaća' beside 'plata' (čl. 4); paragraphs of čl. 4 and 6 numbered '1)' and cited as 'stav'; 'objavljejne' (čl. 8).",
        ],
    },
    "pravilnik-o-uslovima-i-nacinu-za-ostvarivanje-prava-na-uplatu-doprinosa-za-penzijsko-invalidsko-osiguranje-nezaposlenih-lica": {
        "title": "Pravilnik o uslovima i načinu za ostvarivanje prava na uplatu doprinosa za penzijsko-invalidsko osiguranje nezaposlenih lica",
        "gazette": "broj 04-736/16 od 2. 6. 2016 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna ploča)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-uplati-doprinosa-za-pio-nezaposlenih-04-736-16.txt",
        "drop": LETTERHEAD + r"|^broj: 04-736|^datum: 02|^predsjednik|maratović",
        "files": [("latinica.pdf", "legislativa/pravilnik - dokup staž latinica.pdf", "c02f4bc530351fb25a9c4adace709380d28773568bdadee280981a8e7bde67b9"),
                  ("cirilica.pdf", "legislativa/pravilnik - dokup staž.pdf", "21445258dc3830427e8c6f21b56bedfa599c1bb495928ae7426e94a1fc98e295")],
        "notes": [
            READ + " The text layer types the Latin text with Cyrillic look-alike letters, written here in Latin; letters and digits of the Latin and the Cyrillic copy are the same.",
            OLD_LAW + " The law 1/23 čl. 63 st. 2 again leaves the conditions of this right to a general act of the Institute, and the site lists no other on it.",
            "References to the old law: čl. 3, 10, 15 to its čl. 27 st. 4 (now čl. 63 st. 1), čl. 12 to eight indents of its čl. 33 (now čl. 72).",
            "In force 'prvog dana od dana donošenja' (čl. 23), adopted on 1 June 2016, dated 2 June. It repealed the rulebook 04-958-2/08, 04-294-2/10 (čl. 22).",
            "As published: 'zahjev' (čl. 9, 15), 'Neazaposleno' (čl. 11 st. 2), 'stav (1)' of čl. 3, which has one unnumbered paragraph (čl. 5).",
        ],
    },
    "pravilnik-o-vodjenju-evidencija-aktivnom-trazenju-zaposlenja-prijavi-i-javljanju-lica-na-evidenciju-zavoda-za-zaposljavanje-brcko-distrikta-bosne-i-hercegovine": {
        "title": "Pravilnik o vođenju evidencija, aktivnom traženju zaposlenja, prijavi i javljanju lica na evidenciju Zavoda za zapošljavanje Brčko distrikta Bosne i Hercegovine",
        "gazette": "broj 04-899/25 od 30. 5. 2025 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-vodjenju-evidencija-04-899-25.txt",
        "files": [("latinica.pdf", "dokumenti/zakoni/pravilnik o evidenciji 25 lat.pdf", "dfd2cc9fe8035c5ef1f8ddddf2f8f8e89d4b46c4a95287330a9460f3e8478d3b"),
                  ("cirilica.pdf", "dokumenti/zakoni/pravilnik o evidenciji 25 cir.pdf", "b426f683f7db48903b38c65bee341cc75ce6558fa7de54155d6b4907c5e1e934")],
        "notes": [
            READ + " " + COMPARED,
            "In force on the day the Government consents (čl. 20). The text names no consent and none was found, so the day is not known.",
            "It repeals the rulebook 04-169/23 and its amendment 04-1378-2/23 (čl. 21), neither read.",
            "As published in both copies: 'stava (1) I (2)' (čl. 4 st. 3), 'lice koja traži' (čl. 7 st. 1), '24. mjeseca' and 'zaisnosti' (čl. 13 st. 2), 'dijeteta' (čl. 16 st. 1), "
            "'bezbijednosti' (čl. 17 st. 1), 'pza koje' (čl. 19 st. 1 tač. p); alternatives left in brackets ('obavezno (ili dužno)', 'za vrijeme (ili u periodu)'). "
            "'i s p l a t i' (čl. 19 st. 1 tač. i) is letter-spacing, joined here.",
        ],
    },
    "pravilnik-o-sadrzaju-evidencija-zavoda-za-zaposljavanje-brcko-distrikta-bosne-i-hercegovine": {
        "title": "Pravilnik o sadržaju evidencija Zavoda za zapošljavanje Brčko distrikta Bosne i Hercegovine",
        "gazette": "broj 04-828/23 od 19. 4. 2023 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-sadrzaju-evidencija-04-828-23.txt",
        "files": [("latinica.pdf", "dokumenti/pravilnik o sadrzaju evidencija.pdf", "2cdf2ec2ccded7ba4f9f6652ebec11bb55ea457bd2d8af29913cd2d2ca0fcc48"),
                  ("cirilica.pdf", "dokumenti/pravilnik o sadrzaju evidencija cir.pdf", "6a54d5d1020c4b46db283be91debb138bafbed200d058786f37b7e22ffd3c263")],
        "notes": [
            READ + " " + COMPARED,
            "Adopted on 18 April 2023; in force on the day the Government consented (čl. 8), which the enacting clause dates 13 December 2023. It cites čl. 17 tač. a of the law 1/23; "
            "the power over the content of the records is in čl. 73.",
            "As published in both copies: 'uređuje se se' (čl. 1), 'Brčko distrikt' without an ending (čl. 2 st. 1), '2actor2' in place of a word (čl. 3 tač. d), 'vrsta oštećenja I kategorija' (čl. 3 tač. f).",
        ],
    },
    "pravilnik-o-mjerama-za-podsticaj-zaposljavanja": {
        "title": "Pravilnik o mjerama za podsticaj zapošljavanja",
        "gazette": "broj 04-1918/25 od 24. 10. 2025 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-mjerama-za-podsticaj-zaposljavanja-04-1918-25.txt",
        "files": [("latinica.pdf", "dokumenti/ostali dokumenti/prav mjer pods zapos lat.pdf", "ff8184745a471b759dc7d180b8d751e4dbccfb54b0e72cc281e6278a60fb4054"),
                  ("cirilica.pdf", "dokumenti/ostali dokumenti/prav mjer pods zapos cir.pdf", "656f80b4afa7c95558e6aab5df28714811600cadae3409e15b291ec8adc41555")],
        "notes": [
            READ + " " + COMPARED,
            "In force on adoption (čl. 28): session of 23 October 2025, dated 24 October. The Government consented before, on 1 October 2025 (enacting clause). "
            "It repeals the consolidated rulebook 04-115/20 and its amendment 04-170/23 (čl. 29), neither read; contracts made under them keep their rules (čl. 27).",
            "As published in the Latin copy, right in the Cyrillic one: 'OSPOSOBLAVANJA' (title of Part Two), 'Sredstava po programu' (čl. 22 st. 2), 'Korisnik koji sredstava koristi' (čl. 24 st. 3).",
            "As published in both: 'osposobljavanje i pripremom' (čl. 3 tač. e), 'dijelimično' (čl. 7 st. 4), 'u posljednja 24. mjeseca' (čl. 10 st. 1 tač. f), 'direktora. odnosno' (čl. 21 st. 1), "
            "'angažovo' (čl. 23 tač. e).",
        ],
    },
    "statut-zavoda-za-zaposljavanje-brcko-distrikta-bosne-i-hercegovine": {
        "title": "Statut Zavoda za zapošljavanje Brčko distrikta Bosne i Hercegovine",
        "gazette": "broj 04-230/25 od 6. 2. 2025 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/statut",
        "transcribed": "brcko-statut-zavoda-za-zaposljavanje-04-230-25.txt",
        "files": [("latinica.pdf", "dokumenti/Statut Latinica.pdf", "967d1d5612d690ca0318feaaa4b43ede3afe4a335c292261088541fcabbe7571"),
                  ("cirilica.pdf", "dokumenti/Statut Cirilica.pdf", "776830cc1823bdf1fb6b06d989c4f8ecd5a3f1afaf718da1b595771c66d04b4e"),
                  ("odluka-zavoda.pdf", "dokumenti/Odluka Zavoda latinica.pdf", "13f1a2a2653a9e003730dd6f141b03751a440b15767f794ffcd616aa3801d406"),
                  ("odluka-vlade.pdf", "dokumenti/Odluka Vlade cir.pdf", "8da4b9f536fe7e351c92a653afc1032bc89b22e6c4f5e34cef026dc2f1cbae1b")],
        "notes": [
            READ + " " + COMPARED,
            "In force on the first day after the Government's consent (čl. 36). The consent (predmet 33-001299/25, akt 01.11-1186NK-008/25) was adopted at the session of 14 May 2025 and "
            "is dated 15 May 2025, so the Statute is in force since 15 or 16 May 2025. The Board's decision adopting it (04-230/25, 6 February 2025, čl. 3) says instead: on the day of the consent.",
            "Repeals: čl. 35 names the consolidated Statute 04-111/20 and its amendment 04-1372/20; čl. 4 of the adopting decision also the decision of 11 April 2023 (04-785/23) that adopted a Statute, "
            "which čl. 35 does not name. None was read.",
            "As published in both copies: 'ineteresa' (čl. 1), 'učestuje' (čl. 19 tač. j), 'finasijskim' (čl. 20 st. 2), 'finasije' (čl. 25). Only in the Latin one: 'tablik' (čl. 36).",
            "Chapters of Part Five stand in `part` after the part's title.",
        ],
    },
    "pravilnik-o-koriscenju-sredstava-zavoda-za-zaposljavanje-brcko-distrikta-bih": {
        "title": "Pravilnik o korišćenju sredstava Zavoda za zapošljavanje Brčko distrikta BiH",
        "gazette": "broj 04-2912-2/15 od 3. 7. 2015, 04-649/20 od 12. 5. 2020 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-koriscenju-sredstava-zavoda-04-2912-2-15.txt",
        "files": [("latinica.pdf", "dokumenti/ostali dokumenti/Pravilnik o koristenju sredstava Zavoda - latinica.pdf", "fbc7cb6947b79c0ae415d5608ed057f9a52d9b825d0966a0e7c4f2c8b788b474"),
                  ("cirilica.pdf", "dokumenti/ostali dokumenti/Pravilnik o koristenju sredstava Zavoda - cir.pdf", "a1659b0a59ec10fe2d2b08f3a41ec4f578afbab20a1fc2327c1c71022d5f7394"),
                  ("dopuna-04-649-20.pdf", "dokumenti/ostali dokumenti/Dopuna Pravilnika o koristenju sredstava Zavoda.pdf", "53b03bb4fa3c43f10d2bd716562c5525dc3be3d32d5295429cb244921e5aeb6e")],
        "notes": [
            READ + " " + COMPARED + " The transcription is the text of 2015; the last page of the scan is blank.",
            OLD_LAW,
            "In force on the first day after it is posted on the notice board (čl. 18), the amendment likewise (04-649/20 čl. 3); the days are not known.",
            "Amendment 04-649/20 čl. 1 replaces 'zaposleni' by 'radnik' in the whole text: applied where the word is the noun (čl. 3, 4). Left: 'zaposlenicima', another word (čl. 4 st. 2, 3), and "
            "'zaposlenom licu', an adjective (čl. 11). čl. 2 gives the new tač. f of čl. 5 without a mark at its end.",
            "As published in both copies: 'Korišćenje … utvrđuju se' (čl. 4 st. 1), 'nezaposleno lice ispunjavaju' (čl. 5 tač. c). čl. 4 speaks of a Supervisory Board.",
            "Chapters of Part Four stand in `part` after the part's title.",
        ],
    },
    "pravilnik-o-finansiranju-i-sufinansiranju-programa-i-projekata-od-javnog-interesa-udruzenja-fondacija-i-drugih-pravnih-i-fizickih-lica-od-strane-zavoda-za-zaposljavanje-brcko-distrikta-bih": {
        "title": "Pravilnik o finansiranju i sufinansiranju programa i projekata od javnog interesa udruženja, fondacija i drugih pravnih i fizičkih lica od strane Zavoda za zapošljavanje Brčko distrikta BiH",
        "gazette": "broj 04-1710/21 od 28. 10. 2021 (Upravni odbor Zavoda za zapošljavanje Brčko distrikta BiH; oglasna tabla)",
        "page": "api/pages/pravilnici",
        "transcribed": "brcko-pravilnik-o-finansiranju-programa-od-javnog-interesa-04-1710-21.txt",
        "cover": 1,
        "drop": LETTERHEAD + r"|^broj: 04 - 1710|^brčko\. 28",
        "files": [("latinica.pdf", "dokumenti/Pravilnik o finansiranju i sufinansiranju programa i projekata od javnog interesa sa aneksima - latinica.pdf",
                   "5010151482433d56d307ff8fa892eda709b1d95b8a96de94b2be7429a398dbe1"),
                  ("cirilica.pdf", "dokumenti/Pravilnik o finansiranju i sufinansiranju programa i projekata od javnog interesa sa aneksima - ћирилица.pdf",
                   "1e1f144f0fc97322621aeede6b47d23ede765498f912b7a9fd1637b778ab8788")],
        "notes": [
            READ + " The text layer types the Latin text with Cyrillic look-alike letters, written here in Latin; letters and digits of the Latin and the Cyrillic copy are the same.",
            OLD_LAW,
            "In force on the first day after adoption (čl. 20): adopted on 27 October 2021, dated 28 October.",
            "The twelve annexes are forms, kept as `Aneks I` to `Aneks XII`, one line per row or label in the order of the text layer; lines for filling in and signing are left out.",
            "'Zakon' is here the law on the District's budget (čl. 2), not the employment law.",
            "As published in both copies: 'Upravni odbora' (enacting clause), 'i)' printed in place of 'f)' (čl. 5 st. 1), 'iz stava (1) ovog člana' inside čl. 5 st. 1 for the applicants of čl. 4 st. 2, "
            "'U skaldu' and 'člana 4, ovog' (čl. 7), 'obrscu' (čl. 10), 'aganžman' (čl. 12, Aneks VII), 'suflnansiranju' (title of čl. 15), 'FINASIJSKU' (Aneks XII).",
        ],
    },
}
