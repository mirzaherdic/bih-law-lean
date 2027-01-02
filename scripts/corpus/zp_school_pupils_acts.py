"""The gazette issues and acts read by zp_school_pupils.py (MH-3199), with the places where a layout needs a hand."""
from zp_school_staff_acts import ISSUES as STAFF

ISSUES = {
    "5/99": STAFF["5/99"],
    "18/22": STAFF["18/22"],
    "1/26": {**STAFF["1/26"], "date": "2026-01-30", "masthead": "Godina 31 Broj 1 Orašje, 30. siječnja 2026. godine"},
    "4/98": {"file": "nn-zp-1998-04.doc", "folder": "1996-1999/1998", "name": "Broj 4-98.doc",
             "date": "1998-07-06", "masthead": "Godina 3 Broj 4 Orašje, 06. srpnja 1998. godine",
             "sha256": "598bfbad543212fdc76e96a16f9a3a898265d428bc7cfb4d2c1246d6be256f27"},
    "4/15": {"file": "nn-zp-2015-04.pdf", "folder": "2010-2019/2015", "name": "Narodne Novine NN Broj 4-15.pdf",
             "date": "2015-06-18", "masthead": "Godina 20 Broj 4 Orašje, 18. lipanj 2015. godine",
             "sha256": "02affc208363773f1c6bfa9adcefc725378a015437132eb1075a960c801ca4d8"},
    "6/15": {"file": "nn-zp-2015-06.pdf", "folder": "2010-2019/2015", "name": "Narodne Novine NN Broj 6-15.pdf",
             "sha256": "65e64b5ef65731bc488142e478137e15723a262990d88a2dcab1fd7d6ce2a446"},
    "8/17": {"file": "nn-zp-2017-08.pdf", "folder": "2010-2019/2017", "name": "Narodne novine ŽP broj 8_.pdf",
             "sha256": "06623fcb0bdb79c2237c2d58f6351732142456632bdb8c9e02ba4c213999ba90"},
    "16/19": {"file": "nn-zp-2019-16.pdf", "folder": "2010-2019/2019", "name": "Narodne novine ŽP br. 16_",
             "sha256": "f548234e2b07fa35424e09d99616230495f5375fd81646fe2807ae4d8c8f28f5"},
    "4/20": {"file": "nn-zp-2020-04.pdf", "folder": "2020", "name": "Narodne novine ŽP br. 4_ .pdf",
             "sha256": "2c25de49203d0cae5423db0a5b64050cda59ce1671f5edf72b237e2c75078769"},
    "6/21": {"file": "nn-zp-2021-06.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 6_ .pdf",
             "date": "2021-04-30", "masthead": "Godina 26 Broj 6 Orašje, 30. travnja 2021. godine",
             "sha256": "21d415354720e55ec3fc0861bbee67c3c4a938e6a6a5e9d8811ac41514e20114"},
    "7/21": {"file": "nn-zp-2021-07.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 7_ .pdf",
             "date": "2021-05-21", "masthead": "Godina 26 Broj 7 Orašje, 21. svibnja 2021. godine",
             "sha256": "383923f6fb8f95b83228d0cd2aa470a288d77c5e2f4eb1050682f524281138cd"},
    "11/21": {"file": "nn-zp-2021-11.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 11_ .pdf",
             "date": "2021-07-23", "masthead": "Godina 26 Broj 11 Orašje, 23. srpnja 2021. godine",
             "sha256": "5a3ba87e4b41ba0d86da1584e4904e40641b2a80e181587d14047b5d71b64afd"},
    "12/21": {"file": "nn-zp-2021-12.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 12_ .pdf",
             "date": "2021-08-26", "masthead": "Godina 26 Broj 12 Orašje, 26. kolovoza 2021. godine",
             "sha256": "30c29038e2af4fa60a3667ce3da0e991e5d8870c50c5abb048537b6f509fa14f"},
    "5/22": {"file": "nn-zp-2022-05.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 5_ .pdf",
             "date": "2022-04-14", "masthead": "Godina 27 Broj 5 Orašje, 14. Travanj 2022. godine",
             "sha256": "456890ec59c8f8807274bfc0e62aacf1cfa9205e0143b8914bd9382bf5a531a3"},
    "7/22": {"file": "nn-zp-2022-07.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 7_ .pdf",
             "sha256": "4e385d984a83cf0165f3422add52f7f38e701150877e454ff5a2d5c222a1cd20"},
    "14/22": {"file": "nn-zp-2022-14.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 14_ .pdf",
             "sha256": "24b1c4f7c2802bb07552c18ddc7a9b359e7efae7032a280e7e94f5f82379fece"},
    "15/22": {"file": "nn-zp-2022-15.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 15_ .pdf",
             "sha256": "d35b87a6fe6cf7858bcb607465e04ac2fe735c927bd11fa337d60dd68ef47b40"},
    "6/23": {"file": "nn-zp-2023-06.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 6_.pdf",
             "sha256": "2302449afa08b04ef96985951b76f0763138c6e09e522b3781e69269728b0629"},
    "7/23": {"file": "nn-zp-2023-07.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 7_.pdf",
             "sha256": "2c4aa1c0adaf48ddc9cb4b4fc10e1b8a619a8183ee969995c635d91cc4ea0a79"},
    "18/23": {"file": "nn-zp-2023-18.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 18_.pdf",
             "date": "2023-12-01", "masthead": "Godina 28 Broj 18 Orašje, 1. prosinca 2023. godine",
             "sha256": "1c855fcb590aa8553e08020a2e092b2e484c772cefbd6fd827ae16be988d0453"},
    "1/25": {"file": "nn-zp-2025-01.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 1.pdf",
             "date": "2025-01-31", "masthead": "Godina 30 Broj 1 Orašje, 31. siječnja 2025. godine",
             "sha256": "7a5fa0e954aba6b1959b5e87c7d905a983f1e4bad50664209ee73dcfca2608c7"},
    "2/25": {"file": "nn-zp-2025-02.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 2.pdf",
             "date": "2025-02-21", "masthead": "Godina 30 Broj 2 Orašje, 21. veljače 2025. godine",
             "sha256": "efd8e84b21601a4508b5f03fb90a3d9bb1ee880dd988d036668552f7012c1c9f"},
    "5/25": {"file": "nn-zp-2025-05.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 5.pdf",
             "sha256": "3e6d6fd60aa1beebba80ac00dd5058ac25612cb52529497bc2d735dfa36b3d96"},
    "8/25": {"file": "nn-zp-2025-08.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 8.pdf",
             "date": "2025-06-27", "masthead": "Godina 30 Broj 8 Orašje, 27. lipnja 2025. godine",
             "sha256": "9c3e598d83f264d960af5ca586e6e6a0e55c8715ec16060ab9a970910691e95e"},
    "2/26": {"file": "nn-zp-2026-02.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 2.pdf",
             "sha256": "3aff5aa0b951c75de6ccd3908da7922229099d0fe4fc9f9dd5174d4d0d8af8ed"},
    "7/26": {"file": "nn-zp-2026-07.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 7.pdf",
             "sha256": "2e5e81807432f73dcd6f4e2bf18ab7adf94624e975c05cde898982fb94a3f661"},
}

ASSESSMENT = "pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-osnovnoj-i-srednjoj-skoli"
MODULAR = ("pravilnik-o-ocjenjivanju-i-pracenju-ucenika-srednjeg-strukovnog-obrazovanja-koji-rade-po-m"
           "odularnim-nastavnim-planovima-i-programima")
MATURA = "pravilnik-o-uvjetima-nacinu-i-postupku-polaganja-mature-i-zavrsnog-ispita"
ENROLMENT = "pravilnik-o-upisu-djece-u-osnovnu-skolu"
DIFFICULTIES = "pravilnik-o-osnovnoskolskom-odgoju-i-obrazovanju-ucenika-s-teskocama-u-razvoju"
GIFTED = "pravilnik-o-uvjetima-i-nacinu-obrazovanja-darovitih-ucenika-u-srednjoj-skoli"
GIFTED_PRIMARY = "pravilnik-o-osnovnoskolskom-odgoju-i-obrazovanju-darovitih-ucenika"
VIOLENCE = "pravilnik-o-postupanju-skole-u-slucaju-nasilja"
DISCRIMINATION = "pravilnik-o-prepoznavanju-prevenciji-i-zastiti-od-diskriminacije-u-osnovnim-i-srednjim-skolama"
DOCS_PRIMARY = "pravilnik-o-pedagoskoj-dokumentaciji-i-evidenciji-u-osnovnoj-skoli"
DOCS_SECONDARY = "pravilnik-o-pedagoskoj-dokumentaciji-i-evidenciji-u-srednjoj-skoli"
DOCS_PRESCHOOL = ("pravilnik-o-obrascima-i-nacinu-vodjenja-pedagoske-dokumentacije-i-evidencije-u-predskolski"
                  "m-ustanovama-zupanije-posavske")
REGISTER_PRESCHOOL = "pravilnik-o-postupku-utvrdjivanja-uvjeta-i-o-sadrzaju-i-nacinu-vodjenja-registra-predskolskih-ustanova"
ADULT_REGISTER = "pravilnik-o-nacinu-vodjenja-registra-organizatora-obrazovanja-odraslih"
ADULT_CONDITIONS = "pravilnik-o-postupku-utvrdjivanja-ispunjenosti-uvjeta-za-rad-organizatora-obrazovanja-odraslih"
ADULT_PROGRAMMES = "pravilnik-o-postupku-odobravanja-izvodjenja-programa-obrazovanja-odraslih"
ADULT_RECORDS = "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencije-obrazovanja-odraslih"
ADULT_STANDARDS = "standardi-i-normativi-za-obrazovanje-odraslih-u-zupaniji-posavskoj"
ADULT_DOCUMENTS = "pravilnik-o-sadrzaju-obliku-te-nacinu-vodjenja-i-cuvanja-andragoske-dokumentacije"
ADULT_EXAMS = ("pravilnik-o-formiranju-ispitnih-povjerenstava-nacinu-rada-i-provodjenju-ispita-u-okviru-pr"
               "ograma-obrazovanja-odraslih")

# "title": the act's title in the issue, after the word PRAVILNIK; "pages": the PDF pages read; "by_position": the act numbers
# no paragraph; "skipped": article numbers the act does not print; "annex": text after the signature that is read, its first
# line and the line after it
ACTS = {
    ASSESSMENT: {
        "title": "Pravilnik o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi",
        "expected": 30, "by_position": True,
        "issues": {
            "5/99": {"title": "o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi"},
            "16/19": {"pages": (45, 46),
                     "title": "o izmjeni Pravilnika o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi"},
            "4/20": {"pages": (13, 13),
                     "title": "o dopuni Pravilnika o načinu praćenja i ocjenjivanja učenika u osnovnim i srednjim školama"},
            "7/26": {"pages": (38, 38),
                     "title": "o izmjeni i dopuni Pravilnika o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi"},
        }},
    MODULAR: {
        "title": "Pravilnik o ocjenjivanju i praćenju učenika srednjeg strukovnog obrazovanja koji rade po modularnim nastavnim planovima i programima",
        "expected": 17,
        "issues": {
            "18/23": {"pages": (29, 31), "title": "o ocjenjivanju i praćenju učenika srednjeg strukovnog obrazovanja koji rade po modularnim nastavnim planovima i programima"},
        }},
    MATURA: {
        "title": "Pravilnik o uvjetima, načinu i postupku polaganja mature i završnog ispita",
        "expected": 22,
        "issues": {
            "2/25": {"pages": (29, 32), "title": "o uvjetima, načinu i postupku polaganja mature i završnog ispita"},
            "2/26": {"pages": (63, 63),
                     "title": "o izmjenama i dopunama Pravilnika o uvjetima, načinu i postupku polaganja mature i završnog ispita"},
        }},
    ENROLMENT: {
        "title": "Pravilnik o upisu djece u osnovnu školu",
        "expected": 16,
        "issues": {
            "18/22": {"pages": (82, 88), "title": "o upisu djece u osnovnu školu", "annex": ["ORIJENTACIJSKA LISTA", "MIŠLJENJE"]},
        }},
    DIFFICULTIES: {
        "title": "Pravilnik o osnovnoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju",
        "expected": 17, "by_position": True,
        "issues": {
            "4/98": {"title": "o osnovnoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju", "annex": ["ORIJENTACIJSKA LISTA", "Temeljem članka 28."]},
            "8/17": {"pages": (31, 32),
                     "title": "o izmjenama Pravilnika o osnovnoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju"},
            "16/19": {"pages": (45, 46),
                     "title": "o izmjeni Pravilnika o osnovnoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju"},
        }},
    GIFTED: {
        "title": "Pravilnik o uvjetima i načinu obrazovanja darovitih učenika u srednjoj školi",
        "expected": 21,
        "issues": {
            "1/26": {"pages": (34, 37), "title": "o uvjetima i načinu obrazovanja darovitih učenika u srednjoj školi"},
        }},
    GIFTED_PRIMARY: {
        "title": "Pravilnik o osnovnoškolskom odgoju i obrazovanju darovitih učenika",
        "expected": 14, "by_position": True,
        "issues": {
            "5/99": {"title": "o osnovnoškolskom odgoju i obrazovanju darovitih učenika"},
        }},
    VIOLENCE: {
        "title": "Pravilnik o postupanju škole u slučaju nasilja",
        "expected": 15, "skipped": [4],
        "issues": {
            "1/25": {"pages": (35, 40), "title": "o postupanju škole u slučaju nasilja"},
        }},
    DISCRIMINATION: {
        "title": "Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u osnovnim i srednjim školama",
        "expected": 23,
        "issues": {
            "8/25": {"pages": (123, 128), "title": "o prepoznavanju, prevenciji i zaštiti od diskriminacije u osnovnim i srednjim školama"},
        }},
    DOCS_PRIMARY: {
        "title": "Pravilnik o pedagoškoj dokumentaciji i evidenciji u osnovnoj školi",
        "expected": 38,
        "issues": {
            "5/22": {"pages": (1, 6), "title": "o pedagoškoj dokumentaciji i evidenciji u osnovnoj školi"},
            "7/22": {"pages": (18, 18),
                     "title": "o izmjenama Pravilnika o dokumentaciji i evidenciji u osnovnoj školi"},
            "14/22": {"pages": (31, 31),
                     "title": "o izmjeni i dopunama Pravilnika o dokumentaciji i evidenciji u osnovnoj školi"},
            "15/22": {"pages": (45, 45),
                     "title": "o izmjeni i dopunama Pravilnika o dokumentaciji i evidenciji u osnovnoj školi"},
            "7/23": {"pages": (128, 129),
                     "title": "o izmjenama i dopunama Pravilnika o pedagoškoj dokumentaciji i evidenciji u osnovnoj školi"},
        }},
    DOCS_SECONDARY: {
        "title": "Pravilnik o pedagoškoj dokumentaciji i evidenciji u srednjoj školi",
        "expected": 40,
        "issues": {
            "5/22": {"pages": (171, 177), "title": "o pedagoškoj dokumentaciji i evidenciji u srednjoj školi"},
            "7/22": {"pages": (21, 21),
                     "title": "o izmjenama Pravilnika o dokumentaciji i evidenciji u srednjoj školi"},
            "6/23": {"pages": (22, 23),
                     "title": "o izmjenama i dopunama Pravilnika o pedagoškoj dokumentaciji i evidenciji u srednjoj školi"},
            "5/25": {"pages": (19, 19),
                     "title": "o izmjenama Pravilnika o pedagoškoj dokumentaciji i evidenciji u srednjoj školi"},
            "2/26": {"pages": (63, 63),
                     "title": "o dopunama Pravilnika o pedagoškoj dokumentaciji i evidenciji u srednjoj školi"},
        }},
    DOCS_PRESCHOOL: {
        "title": "Pravilnik o obrascima i načinu vođenja pedagoške dokumentacije i evidencije u predškolskim ustanovama Županije Posavske",
        "expected": 14, "by_position": True,
        "issues": {
            "4/15": {"pages": (39, 41), "title": "o obrascima i načinu vođenja pedagoške dokumentacije i evidencije u predškolskim ustanovama Županije Posavske"},
            "6/15": {"pages": (33, 33),
                     "title": "o dopuni pravilnika o obrascima i načinu vođenja pedagoške dokumentacije i evidencije u predškolskim ustanovama Županije Posavske"},
        }},
    REGISTER_PRESCHOOL: {
        "title": "Pravilnik o postupku utvrđivanja uvjeta i o sadržaju i načinu vođenja registra predškolskih ustanova",
        "expected": 11,
        "issues": {
            "12/21": {"pages": (22, 23), "title": "o postupku utvrđivanja uvjeta i o sadržaju i načinu vođenja registra predškolskih ustanova"},
        }},
    ADULT_REGISTER: {
        "title": "Pravilnik o načinu vođenja Registra organizatora obrazovanja odraslih",
        "expected": 12,
        "issues": {
            "6/21": {"pages": (18, 19), "title": "o načinu vođenja Registra organizatora obrazovanja odraslih"},
        }},
    ADULT_CONDITIONS: {
        "title": "Pravilnik o postupku utvrđivanja ispunjenosti uvjeta za rad organizatora obrazovanja odraslih",
        "expected": 10,
        "issues": {
            "6/21": {"pages": (22, 24), "title": "o postupku utvrđivanja ispunjenosti uvjeta za rad organizatora obrazovanja odraslih"},
        }},
    ADULT_PROGRAMMES: {
        "title": "Pravilnik o postupku odobravanja izvođenja programa obrazovanja odraslih",
        "expected": 16,
        "issues": {
            "6/21": {"pages": (24, 26), "title": "o postupku odobravanja izvođenja programa obrazovanja odraslih"},
        }},
    ADULT_RECORDS: {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencije obrazovanja odraslih",
        "expected": 23,
        "issues": {
            "7/21": {"pages": (29, 33), "title": "o sadržaju i načinu vođenja evidencije obrazovanja odraslih"},
        }},
    ADULT_STANDARDS: {
        "title": "Standardi i normativi za obrazovanje odraslih u Županiji Posavskoj",
        "expected": 33,
        "issues": {
            "7/21": {"pages": (58, 62),
                     "title": "STANDARDE I NORMATIVE ZA OBRAZOVANJE ODRASLIH U ŽUPANIJI POSAVSKOJ"},
        }},
    ADULT_DOCUMENTS: {
        "title": "Pravilnik o sadržaju, obliku te načinu vođenja i čuvanja andragoške dokumentacije",
        "expected": 18,
        "issues": {
            "11/21": {"pages": (146, 149), "title": "o sadržaju, obliku te načinu vođenja i čuvanja andragoške dokumentacije"},
        }},
    ADULT_EXAMS: {
        "title": "Pravilnik o formiranju ispitnih povjerenstava, načinu rada i provođenju ispita u okviru programa obrazovanja odraslih",
        "expected": 10,
        "issues": {
            "12/21": {"pages": (26, 27), "title": "o formiranju ispitnih povjerenstava, načinu rada i provođenju ispita u okviru programa obrazovanja odraslih"},
        }},
}

# See zp_school_pupils.fixed. Each place was read in its sentence.
FIXES = {
    (ADULT_CONDITIONS, "6/21"): [("join", "(2) ovoga Pravilnika.")],
    (DOCS_SECONDARY, "5/22"): [("split", "je 30x40 cm.", "(2) Za učenike")],
    (ENROLMENT, "18/22"): [("join", "1. srpnja ne može")],
    (ENROLMENT, "18/22", "annex"): [("join", "bolesti koje uvjetuju"), ("open",
        "Aktivna tuberkuloza", "Neoplazme", "Akutne leukemije", "Maligni tumori", "Bolesti žlijezda", "Teži oblici rane", "Razvojnii drugi",
        "Autizam,", "Bolesti nervnog", "Subakutni sklerozirajući", "Bolesti oka", "Akutne ulcerozne", "Uvietisi", "Akutni horioretinitis",
        "Prodromalni", "Ozljede prednjeg", "Bolesti uha", "Subsurditas", "Rhinolalia", "Disfazije", "Bolesti cirkulatornog", "Reumatski endo",
        "Kardiomiopatije", "Urođene greške", "Bolesti respiratornog", "Empijem pleure", "Svježe otkriveni", "Mukoviscidoza",
        "Bolesti probavnog", "Teži oblici kronično", "Ciroza jetre", "Bolesti urogenitalnog", "Teški oblici", "Idiopatski nefrotski",
        "Bolesti mišićno", "Kronični reumatoidni", "Stanja iza")],
    (DISCRIMINATION, "8/25"): [("split", "Članak16.", "(Evidencija")],
    (ADULT_RECORDS, "7/21"): [("join", a) for a in (
        "broj, ime i prezime, spol", "staž u obrazovanju, naziv", "stručna sprema, predmeti", "napredovanje u struci/",
        "programu (na predavanjima", "vježbama i slično)", "nastavni plan koji obuhvaća", "predmete i predviđeni broj",
        "voditelja/razrednika", "sadržaji ostvareni putem", "konzultacija, instrukcija", "sata i potpis učitelja")],
    (ADULT_DOCUMENTS, "11/21"): [("join", "IZVANREDNO POLAGANJE."), ("join", "IZVANREDNO POLAGANJE.")],
}
