"""The acts of state_election_bodies.py: sources, the page's faults put right, and the notes of meta.json (MH-2865)."""

AKT = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja=20{}"
PUBLISHED = {"32/26": "2026-05-07", "32/23": "2023-05-09"}
LAW = "the Izborni zakon BiH (corpus/state/izborni-zakon-bosne-i-hercegovine)"
COMMISSION = "Centralna izborna komisija Bosne i Hercegovine"
LISTS = ("Later changes: the act lists of Službeni glasnik BiH 2011 to 89/26 (gazette_toc.py, acts of the IZBORNA KOMISIJA, 2026-12-29) have {}. "
         "The lists of some issues could not be read (corpus/sources/, MH-2865).")
SOURCE = ("Source: the act page of sluzbenilist.ba (free HTML), Bosnian text, compared with the Bosnian edition in the free PDF of the issue "
          "(state_election_bodies.py --compare). Cyrillic letters that stand in Latin words are written in Latin. ")
DAY = "In force on the day it was made, 6. 5. 2026, one day before its publication ({}: 'stupa na snagu danom donošenja')."
FORMS = "The forms ({}) are pictures on the page and are not ingested."
OFFICIAL = {"status": "official", "by": "Central Election Commission of BiH", "by_bs": COMMISSION, "label": "PREČIŠĆENI TEKST",
            "evidence": "The Central Election Commission, which made the act, established this clean text"}


def clean(session: str, date: str) -> str:
    return (f"The text is the '(PREČIŠĆENI TEKST)' published in the gazette. The Central Election Commission, which made the act, established this "
            f"clean text ('utvrdila') at its {session} session, on {date}.")


# čl. 4 st. 2 of the polling-place instruction: the page prints the lines that end with this one twice, the PDF once.
PLACES_TWICE = "\nPripadajući kod općine (001-200), oznaka entiteta ili Brčko Distrikta BiH (A, B, C) i tri slova N (npr. Biračko mjesto 133ANNN)."
HEADER = "Redni broj | Oznaka osnovne izborne jedinice | Naziv općine, grada, distrikta | Naziv izborne komisije | Broj članova izborne komisije\n"

ACTS = {
    "boards": {
        "slug": "pravilnik-o-postupku-imenovanja-i-razrjesenja-predsjednika-i-clanova-birackih-odbora-u-bosni-i-hercegovini",
        "title": "Pravilnik o postupku imenovanja i razrješenja predsjednika i članova biračkih odbora u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 6/26, 16/26, 32/26, 41/26, 54/26, 62/26",
        "page": "0tRvi0v69e8=",
        "faults": [
            ("prilikom provjere\nznanja, te", "prilikom provjere znanja, te"),
            ("putem skenera, te obuka operatera i članova\n", "putem skenera, te obuka operatera i članova biračkih odbora\n"),
            ("\"Službenim novinama FBiH\"", "\"Službenim novinama Federacije BiH\""),
        ],
        "amendments": [
            {"act": "41/26", "file": "41-26.html", "url": AKT + "nBFdzFEWwf4="},
            {"act": "54/26", "file": "54-26.html", "url": AKT + "Xzgztz5k76kjn45hPr8BCgYc="},
            {"act": "62/26", "file": "62-26.html", "url": AKT + "vr1eGC8nXPw="},
        ],
        "also": [AKT + p for p in ("1gztz5k76kjn45hY5OpVrXHI=", "AdDB6Q10yOE=", "TYZUlEUiaDU=")],
        "published": "32/26",
        "notes": [
            f"Rulebook of the Central Election Commission of BiH under čl. 1.5 st. 3, 2.9 st. 1 tač. 2 and 2.19 of {LAW} on polling boards: conditions, "
            "competition, training and appointment of presidents (čl. 7 to 27) and members (čl. 28 to 38), operators of the machines, polling boards "
            "abroad, mobile teams. Not limited to one election.",
            "The base is the '(PREČIŠĆENI TEKST)' of 32/26 (7. 5. 2026, Broj 05-1-02-2-712-1/26), which the Commission established ('utvrdila') on 6. 5. "
            "2026. It covers the original 6/26 (27. 1. 2026), the correction 16/26 and the amendments 05-1-02-2-711-1/26, published in 32/26 too (čl. 52). "
            "It keeps no clause on entry into force; the original was in force on the day it was made, 13. 1. 2026.",
            "The amendments 41/26 (11. 6. 2026), 54/26 (22. 7. 2026) and 62/26 (20. 8. 2026) are applied here, so the text as a whole is not an "
            "official one. Each was in force on the day it was made, before its publication (16. 6., 31. 7., 25. 8. 2026).",
            "54/26 čl. 4 deletes in čl. 30 st. 2 tač. a 'u višečlanoj izbornoj jedinici u čijem sastavu je ta osnovna izborna jedinica'. The text has 'za "
            "Parlamentarnu skupštinu BiH' between 'jedinici' and 'u čijem'. Only the quoted words are deleted; what is left has the form tač. c has after "
            "the same act ('na općim izborima za Narodnu skupštinu RS').",
            "54/26 čl. 5 cites 'članu 50. stav (1)'; čl. 50 has one unnumbered paragraph. The items are replaced there.",
            SOURCE + "Taken from the PDF where the page departs from it: the end of the title of odjeljak C in poglavlje III ('… članova biračkih odbora') and "
            "'Službenim novinama Federacije BiH' in čl. 53. In čl. 13 the Bosnian text of the PDF prints the rows of Tabela 2 under Tabela 1 as well; the "
            "page's Tabela 1 is kept, since the Croatian and Serbian texts of 32/26 and the page of 6/26 have it.",
            "Tables (čl. 13, 32, 34) are one line per row, cells joined by ' | '. In čl. 34 the cells '001A001' and '001A044' span two rows; the second "
            "row starts with the next cell. The empty rows of the table in čl. 32 are left out.",
            "Kept as printed: 'HERCEGOVNI' stands in the gazette's title and is written 'Hercegovini' in the title here; čl. 34 has st. 6 and 7 twice (after "
            "st. 9 again); poglavlje II has two odjeljci D and two E; references that no longer fit after renumbering (čl. 32, 35, 36).",
            "After 41/26 and 62/26 čl. 39 has no st. 3 and čl. 41, on the training of operators, is deleted.",
            FORMS.format("čl. 50"),
            LISTS.format("no act on this rulebook but those named here"),
        ],
    },
    "commissions": {
        "slug": "uputstvo-o-utvrdjivanju-kvalifikacija-broju-imenovanju-obuci-i-razrjesenju-clanova-izborne-komisije-osnovne-izborne-jedinice-u-bosni-i-"
                "hercegovini",
        "title": "Uputstvo o utvrđivanju kvalifikacija, broju, imenovanju, obuci i razrješenju članova izborne komisije osnovne izborne jedinice u Bosni i "
                 "Hercegovini",
        "gazette": "Službeni glasnik BiH 31/24, 85/24, 32/26",
        "page": "5AaMmngztz5k76kjn45hzd2s=",
        "consolidated": True,
        "consolidation": OFFICIAL,
        "amendments": [],
        "also": [AKT + "piVH1ZcjEt4="],
        "published": "32/26",
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.2 st. 3 and 4, 2.9 st. 1 tač. 2 and 2.12 st. 2, 3 and 5 of {LAW} on the "
            "election commissions of the basic constituencies (municipal and city commissions), Službeni glasnik BiH 32/26 (7. 5. 2026, Broj "
            "05-1-02-2-718-1/26). Not limited to one election.",
            clean("29th", "6. 5. 2026") + " It covers 31/24 (8. 5. 2024), 85/24 and the amendments 05-1-02-2-717-1/26, published in 32/26 too (čl. 18). It keeps no "
            "clause on entry into force.",
            "The number of members of each commission is set by a separate decision (čl. 5), corpus/state/odluka-o-nazivu-i-broju-clanova-izborne-komisije-"
            "osnovne-izborne-jedinice-u-bosni-i-hercegovini.",
            SOURCE + "No difference but hyphens at line ends. The tables of čl. 11 are one line per row, cells joined by ' | '.",
            LISTS.format("no later act on this instruction"),
        ],
    },
    "numbers": {
        "slug": "odluka-o-nazivu-i-broju-clanova-izborne-komisije-osnovne-izborne-jedinice-u-bosni-i-hercegovini",
        "title": "Odluka o nazivu i broju članova izborne komisije osnovne izborne jedinice u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 32/26, 76/26",
        "page": "gztz5k76kjn45hxmEWCBp1SE=",
        "repeated_header": r"Redni broj \| Oznaka osnovne izborne jedinice \| Naziv općine, grada, distrikta \| Naziv izborne komisije \| "
                           r"Broj ?članova izborne komisije\n",
        "header": HEADER,
        "amendments": [{"act": "76/26", "file": "76-26.html", "url": AKT + "5OuUqYeGyf0="}],
        "published": "32/26",
        "notes": [
            f"Decision of the Central Election Commission of BiH under {LAW} and čl. 5 of the instruction on the election commissions of the basic "
            "constituencies (corpus/state/uputstvo-o-utvrdjivanju-kvalifikacija-broju-imenovanju-obuci-i-razrjesenju-clanova-izborne-komisije-osnovne-"
            "izborne-jedinice-u-bosni-i-hercegovini), Službeni glasnik BiH 32/26 (7. 5. 2026, Broj 05-1-02-2-729-1/26): the name of each of the 143 "
            "commissions and its number of members (3, 5 or 7).",
            DAY.format("čl. 3") + " It replaces the decision 27/22 with its five amendments (čl. 2).",
            "76/26 (16. 10. 2026, in force 8. 10. 2026) is applied: the commission of Foča (no. 124) is a city commission.",
            SOURCE + "The table is one line per row, cells joined by ' | '; its header, repeated where the printed page breaks, is kept once.",
            LISTS.format("no act on this decision but 76/26"),
        ],
    },
    "places": {
        "slug": "uputstvo-o-vrstama-nacinu-i-rokovima-za-odredjivanje-birackih-mjesta",
        "title": "Uputstvo o vrstama, načinu i rokovima za određivanje biračkih mjesta",
        "gazette": "Službeni glasnik BiH 32/26, 56/26",
        "page": "h7P3EC28Cco=",
        "twice": PLACES_TWICE,
        "amendments": [{"act": "56/26", "file": "56-26.html", "url": AKT + "ohz4nh78h77rohz4nh78h77VJbBmOpI="}],
        "published": "32/26",
        "notes": [
            f"Instruction of the Central Election Commission of BiH under {LAW} on polling places: types, marking, location, size, the decision on them "
            "and its time limits; Službeni glasnik BiH 32/26 (7. 5. 2026, Broj 05-1-02-2-716-1/26). Not limited to one election.",
            DAY.format("čl. 18"),
            "56/26 (7. 8. 2026, in force 30. 7. 2026) is applied: čl. 13 st. 1 now cites čl. 8 st. 2 tač. a.",
            SOURCE + "In čl. 4 st. 2 the page prints a passage twice (tač. a no. 2 and 3, tač. b and c); the PDF has it once, as it is here.",
            "Kept as printed: references that do not fit (čl. 3 st. 4, čl. 16), 'se nazi' in čl. 7.",
            FORMS.format("čl. 16"),
            LISTS.format("no act on this instruction but 56/26"),
        ],
    },
    "extracts": {
        "slug": "pravilnik-o-formi-sadrzaju-upotrebi-i-izradi-izvoda-iz-centralnog-birackog-spiska",
        "title": "Pravilnik o formi, sadržaju, upotrebi i izradi izvoda iz Centralnog biračkog spiska",
        "gazette": "Službeni glasnik BiH 32/26, 56/26",
        "page": "MxfuVy2gcQE=",
        "faults": [
            ("(IKCBSR – izvod iz\nCentralnog", "(IKCBSR – izvod iz Centralnog"),
            ("glasaju nepotvrđenim\nglasačkim", "glasaju nepotvrđenim glasačkim"),
            ("Izbornog zakona\n(1)", "Izbornog zakona BiH)\n(1)"),
            ("\"Službenim novinama FBiH\"", "\"Službenim novinama Federacije BiH\""),
        ],
        "amendments": [{"act": "56/26", "file": "56-26.html", "url": AKT + "ZE7mWhTTXTs="}],
        "published": "32/26",
        "notes": [
            f"Rulebook of the Central Election Commission of BiH under {LAW} on the Central Voters Register: the municipal centres that keep it, the "
            "provisional and final extracts for each kind of polling place, their use and protection; Službeni glasnik BiH 32/26 (7. 5. 2026, Broj "
            "05-1-02-2-710-1/26). Only čl. 13 st. 4 is limited to one election (the general elections of 2026).",
            DAY.format("čl. 39") + " It replaces 31/24 and 35/25 (čl. 38). The older Pravilnik o vođenju i upotrebi Centralnog biračkog spiska (32/16) ended "
            "in 2018, by čl. 33 of the rulebook 29/18.",
            "56/26 (7. 8. 2026, in force 30. 7. 2026) is applied: čl. 19 st. 7 is deleted.",
            SOURCE + "Taken from the PDF where the page departs from it: the end of the title of čl. 4 ('BiH)') and 'Službenim novinama Federacije BiH' in čl. 39.",
            "Kept as printed: čl. 9 has two paragraphs (2).",
            FORMS.format("čl. 36"),
            LISTS.format("no act on this rulebook but 56/26"),
        ],
    },
    "observers": {
        "slug": "uputstvo-o-uvjetima-i-procedurama-za-akreditiranje-izbornih-posmatraca-u-bosni-i-hercegovini",
        "title": "Uputstvo o uvjetima i procedurama za akreditiranje izbornih posmatrača u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 32/26, 41/26, 54/26, 60/26",
        "page": "noSGAx7a74g=",
        "faults": [("danom donošenja , a", "danom donošenja, a")],
        "amendments": [
            {"act": "41/26", "file": "41-26.html", "url": AKT + "BuhxxYfZAzM="},
            {"act": "54/26", "file": "54-26.html", "url": AKT + "Qlg0JEj2vJA="},
            {"act": "60/26", "file": "60-26.html", "url": AKT + "Ss6BalhOcx4="},
        ],
        "published": "32/26",
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 17.10 st. 2 of {LAW} on the accreditation, rights and "
            "duties of observers (international, of associations and of political subjects); Službeni glasnik BiH 32/26 (7. 5. 2026, Broj "
            "05-1-02-2-720-1/26). Not limited to one election.",
            DAY.format("čl. 26") + " It replaces 27/22 and 31/24 (čl. 25).",
            "The amendments 41/26 (11. 6. 2026), 54/26 (22. 7. 2026) and 60/26 (13. 8. 2026) are applied. Each was in force on the day it was made, before "
            "its publication (16. 6., 31. 7., 19. 8. 2026).",
            SOURCE + "No difference but hyphens at line ends.",
            "Kept as printed: čl. 20 cites 'Lokalne izbore 2024'.",
            FORMS.format("čl. 23"),
            LISTS.format("no act on this instruction but those named here"),
        ],
    },
    "procedure": {
        "slug": "poslovnik-centralne-izborne-komisije-bosne-i-hercegovine",
        "title": "Poslovnik Centralne izborne komisije Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 50/07, 33/09, 24/13, 32/14, 25/20, 32/23",
        "page": "eOnyVu5CjkU=",
        "consolidated": True,
        "consolidation": OFFICIAL,
        "amendments": [],
        "published": "32/23",
        "notes": [
            f"Rules of procedure of the Central Election Commission of BiH under čl. 2.7 of {LAW}: its composition, president, sessions, quorum and voting, "
            "acts, secretariat and publicity; Službeni glasnik BiH 32/23 (9. 5. 2023, Broj 05-1-02-2-616-2/23).",
            clean("36th", "4. 5. 2023") + " It covers 50/07, 33/09, 24/13, 32/14, 25/20 and the decision 05-1-02-2-616-1/23 of 3. 5. 2023 (čl. 31). It keeps no clause on "
            "entry into force.",
            SOURCE + "No difference but hyphens at line ends.",
            LISTS.format("no later act on these rules"),
        ],
    },
}
