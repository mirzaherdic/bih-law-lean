"""The issues, acts and notes of zdk_other_education_bylaws.py (MH-3206)."""
ISSUES = {
    "6/10": {"id": 7211, "file": "slzdk-06-2010-bs.pdf", "date": "2010-06-17", "masthead": "Broj 6, četvrtak, 17.06.2010. in the running heads; the text layer of page 1 is cut",
             "sha256": "20620917a753034a225910fbd46b3823955a552466fecd65aa2f324c5726c968"},
    "8/11": {"id": 7245, "file": "slzdk-08-2011-bs.pdf", "date": "2011-06-27", "masthead": "Godina XVI - Broj 8 ZENICA, ponedjeljak, 27.06.2011.",
             "sha256": "f59e892c5a06f59c73610489596540dd6deea8889419e7a4ebfa684f1b11be91"},
    "10/11": {"id": 7249, "file": "slzdk-10-2011-bs.pdf", "date": "2011-08-08", "masthead": "Godina XVI - Broj 10 ZENICA, ponedjeljak, 08.08.2011.",
             "sha256": "8b15031e5656c303cf6a497a4c7cc025191b05814baf04747002b3711cec2004"},
    "13/11": {"id": 7255, "file": "slzdk-13-2011-bs.pdf", "date": "2011-09-21", "masthead": "Godina XVI - Broj 13 ZENICA, srijeda, 21.09.2011.",
             "sha256": "6bc4419a8c8da57e654f1174cc497a010b9835940857e08ac335fa106631144e"},
    "3/12": {"id": 7271, "file": "slzdk-03-2012-bs.pdf", "date": "2012-03-19", "masthead": "Godina XVII - Broj 3 ZENICA, ponedjeljak, 19.03.2012.",
             "sha256": "af6cb1a940beacf9810b3956ea3266a2954c4d64bf2211cb1a7522736d3cf2a3"},
    "4/12": {"id": 7273, "file": "slzdk-04-2012-bs.pdf", "date": "2012-04-04", "masthead": "Godina XVII - Broj 4 ZENICA, srijeda, 04.04.2012.",
             "sha256": "d82c6636c7dfe6932957478d9d5710fa1ab997c762f1dda2403db73b7b7094ea"},
    "13/13": {"id": 7333, "file": "slzdk-13-2013-bs.pdf", "date": "2013-12-27", "masthead": "Godina XVIII - Broj 13 ZENICA, petak, 27.12.2013.",
             "sha256": "1340903e660b5511a7871d24df9bdb9203ff60fd1c3ce742793766aa6568b5b6"},
    "9/15": {"id": 7377, "file": "slzdk-09-2015-bs.pdf", "date": "2015-10-29", "masthead": "Godina XX - Broj 9 ZENICA, četvrtak, 29.10.2015.god.",
             "sha256": "9d35305d6ba2f841f16c29b58330d521c8b14466bc2ed91f820e79de88ee7119"},
    "1/16": {"id": 7383, "file": "slzdk-01-2016-bs.pdf", "date": "2016-01-29", "masthead": "Godina XXI - Broj 1 ZENICA, petak, 29.01.2016.god.",
             "sha256": "5cc6ba812284e33e5f7bc0f432106ca6bd095ef659bbcd1bf0740301eaa1c5f1"},
    "5/16": {"id": 7391, "file": "slzdk-05-2016-bs.pdf", "date": "2016-05-31", "masthead": "Godina XXI - Broj 5 ZENICA, utorak, 31.05.2016.god.",
             "sha256": "b84b4c2b78c907135b8d9224ab14fedefce229f6c8443a8b06fbbcef56aec7a5"},
    "10/19": {"id": 7507, "file": "slzdk-10-2019-bs.pdf", "date": "2019-06-20", "masthead": "Godina XXIV - Broj 10 ZENICA, četvrtak, 20.06.2019.god.",
             "sha256": "d962d9904d799ef9a9ad90312bcccd266ff55d6d0f4c65ed4fc791c8fc36de1e"},
    "2/20": {"id": 7545, "file": "slzdk-02-2020-bs.pdf", "date": "2020-02-05", "masthead": "Godina XXV - Broj 2 ZENICA, srijeda, 05.02.2020.god.",
             "sha256": "701c3a7213010a62283769524b8362567e0754f9022a2b1a9fce4c475b7c4acb"},
}

ACTS = {
    "pravilnik-o-standardima-i-normativima-za-obrazovanje-odraslih": {
        "title": "Pravilnik o standardima i normativima za obrazovanje odraslih",
        "issue": "1/16", "item": "32.", "pages": (227, 232), "printed": "227-232", "expected": 34,
        "divided": (
            "Hercego-vine", "djelat-nosti", "higi-jensko", "informi-sati", "nave-denih", "obezbije-diti", "odlu-kom",
            "odobra-vanja", "odre-đeno", "registra-cije", "vodo-vodne", "zaklju-čiti",
        ),
    },
    "pravilnik-o-postupku-odobravanja-izvodjenja-formalnih-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o postupku odobravanja izvođenja formalnih programa obrazovanja odraslih",
        "issue": "5/16", "item": "190.", "pages": (143, 145), "printed": "705-707", "expected": 16,
        "divided": ("odobra-vaju", "prekva-lifikacija"),
    },
    "pravilnik-o-postupku-utvrdjivanja-ispunjenosti-uvjeta-za-osnivanje-centra-za-obrazovanje-odraslih": {
        "title": "Pravilnik o postupku utvrđivanja ispunjenosti uvjeta za osnivanje centra za obrazovanje odraslih",
        "issue": "5/16", "item": "191.", "pages": (146, 147), "printed": "708-709", "expected": 6,
        "compounds": ("finansijsko-relevantan",),
        "divided": ("Usta-nova", "sufina-nsiranjem"),
    },
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-ustanova-za-obrazovanje-odraslih": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja Registra ustanova za obrazovanje odraslih",
        "issue": "5/16", "item": "192.", "pages": (147, 150), "printed": "709-712", "expected": 17,
        "divided": ("ispunja-vanju", "kanto-nalnim"),
        "edits": (
            ("čl. 5", "iz Knjige 1.\nRegistra;", "iz Knjige 1. Registra;"),
            ("čl. 14", "\nLista iz stava (1)", "\fLista iz stava (1)"),
        ),
    },
    "pravilnik-o-sadrzaju-obliku-nacinu-vodjenja-i-cuvanju-andragoske-dokumentacije": {
        "title": "Pravilnik o sadržaju, obliku, načinu vođenja i čuvanju andragoške dokumentacije",
        "issue": "5/16", "item": "193.", "pages": (150, 160), "printed": "712-722", "expected": 26,
        "compounds": ("Zeničko-dobojskog",),
        "divided": ("doku-mentaciji", "obav-ljanje", "sred-njim", "upravlja-nja", "vjero-dostojan", "vjež-bama"),
        "gaps": (("čl. 23", "čl. 22"),),
        "edits": (   # paragraphs printed '1)' for '(1)'
            ("čl. 14", "\n2) Registar polaznika osnovnog obrazovanja odraslih uvezan", "\f2) Registar polaznika osnovnog obrazovanja odraslih uvezan"),
            ("čl. 14", "\n3) Na sredini", "\f3) Na sredini"),
            ("čl. 14", "\n4) Registar polaznika osnovnog", "\f4) Registar polaznika osnovnog"),
            ("čl. 14", "\n5) Prva unutrašnja", "\f5) Prva unutrašnja"),
            ("čl. 14", "\n6) Stranice registra", "\f6) Stranice registra"),
            ("čl. 14", "\n7) Polaznik se upisuje", "\f7) Polaznik se upisuje"),
            ("čl. 14", "\n8) Pored podataka", "\f8) Pored podataka"),
            ("čl. 17", "\n2) Registar polaznika srednjoškolskog", "\f2) Registar polaznika srednjoškolskog"),
            ("čl. 17", "\n3) Na sredini", "\f3) Na sredini"),
            ("čl. 17", "\n4) Prva unutrašnja", "\f4) Prva unutrašnja"),
            ("čl. 17", "\n5) Stranice registra", "\f5) Stranice registra"),
            ("čl. 17", "\n6) Polaznik se upisuje", "\f6) Polaznik se upisuje"),
            ("čl. 17", "\n7) Registar sadrži", "\f7) Registar sadrži"),
            ("čl. 16", "\n2) Pored podataka", "\f2) Pored podataka"),
            ("čl. 22", "\n2) Pored podataka", "\f2) Pored podataka"),
            ("čl. 14", "riječi:\n“Registar", "riječi: “Registar"),
            ("čl. 17", "riječi:\n“Registar", "riječi: “Registar"),
        ),
    },
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija-u-ustanovama-za-obrazovanje-odraslih": {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencija u ustanovama za obrazovanje odraslih",
        "issue": "5/16", "item": "194.", "pages": (160, 166), "printed": "722-728", "expected": 26,
        "divided": ("program-mima",),
    },
    "pravilnik-o-sadrzaju-i-postupku-izdavanja-javne-isprave-u-obrazovanju-odraslih": {
        "title": "Pravilnik o sadržaju i postupku izdavanja javne isprave u obrazovanju odraslih",
        "issue": "5/16", "item": "195.", "pages": (166, 170), "printed": "728-732", "expected": 19,
        "divided": ("jedin-stveni", "nomi-nativu", "prekva-lifikaciji", "vodi-telja"),
        "amendments": {"2/20": {"title": "2/20", "item": "77.", "pages": (65, 66), "translate": True,
                                "divided": ("dokume-ntaciju", "osposobljavanju/ usavršavanju")}},
        "edits": (
            ("čl. 14", "riječima\n„BOSNA I HERCEGOVINA, FEDERACIJA BOSNE\nI HERCEGOVINE, ZENIČKO-DOBOJSKI KANTON“\nštampani", "riječima „BOSNA I HERCEGOVINA, FEDERACIJA BOSNE I HERCEGOVINE, ZENIČKO-DOBOJSKI KANTON“ štampani"),
        ),
    },
    "pravilnik-o-akreditaciji-visokoskolskih-ustanova": {
        "title": "Pravilnik o akreditaciji visokoškolskih ustanova na području Zeničko-dobojskog kantona",
        "issue": "4/12", "item": "140.", "pages": (21, 25), "printed": "347-351", "expected": 23,
        "compounds": ("materijalno-tehničke",),
        "divided": (
            "akre-ditiranih", "do-stavljanje", "nače-lima", "neakadem-skim", "nedo-statke", "ocije-njeni", "pot-punosti", "pred-met", "prethod-nog", "sačinja-va", "sva-ke", "trenin-ga", "uče-snici", "vremen-ski",
        ),
        "drop": ("PREMIJER", "mr.sci.Fikret Plevljak dipl.ing.,s.r.", "PREMIJER", "mr.sci.Fikret Plevljak dipl.ing.,s.r."),
        "amendments": {"13/13": {"title": "13/13", "item": "493.", "pages": (145, 146), "divided": ("preci-ziraju", "osigu-rava")}},
    },
    "pravilnik-o-uvodjenju-novog-studijskog-programa": {
        "title": "Pravilnik o uvođenju novog studijskog programa",
        "issue": "10/19", "item": "200.", "pages": (101, 102), "printed": "1231-1232", "expected": 8,
        "edits": (("čl. 3", "(Prilog 3.\nPravilnika);", "(Prilog 3. Pravilnika);"),),
    },
    "pravilnik-o-sadrzaju-javnih-isprava-koje-izdaju-visokoskolske-ustanove": {
        "title": "Pravilnik o sadržaju javnih isprava koje izdaju visokoškolske ustanove na području Zeničko-dobojskog kantona",
        "issue": "10/11", "item": "265.", "pages": (28, 30), "printed": "838-840", "expected": 14,
        "compounds": ("indeks-upisnicu",),
        "divided": ("akade-mske", "podrazu-mijeva"),
    },
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-prvog-ciklusa-studija": {
        "title": "Pravilnik o sadržaju i načinu vođenja matičnih knjiga i knjiga evidencije o izdatim diplomama i dodacima diploma studenata prvog ciklusa studija na visokoškolskim ustanovama",
        "issue": "13/11", "item": "311.", "pages": (22, 23), "printed": "1108-1109", "expected": 13,
        "divided": ("mobil-nosti", "poda-cima", "prim-jedbe", "prizna-vanju"),
        "edits": (("čl. 6", "ocjena-ma nakon", "ocjenama nakon"),),
    },
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-drugog-ciklusa-studija": {
        "title": "Pravilnik o sadržaju i načinu vođenja matičnih knjiga i knjiga evidencije o izdatim diplomama i dodacima diploma studenata drugog ciklusa studija na visokoškolskim ustanovama",
        "issue": "6/10", "item": "251.", "pages": (60, 62), "printed": "564-566", "expected": 12,
    },
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-treceg-ciklusa-studija": {
        "title": "Pravilnik o sadržaju i načinu vođenja matičnih knjiga i knjiga evidencije o izdatim diplomama i dodacima diploma studenata trećeg ciklusa studija na visokoškolskim ustanovama",
        "issue": "9/15", "item": "358.", "pages": (76, 77), "printed": "874-875", "expected": 12,
    },
    "pravilnik-o-sastavu-i-radu-komisije-maticara": {
        "title": "Pravilnik o sastavu i radu komisije matičara",
        "issue": "3/12", "item": "124.", "pages": (51, 53), "printed": "311-313", "expected": 14,
        "divided": ("admini-strativne", "relevan-tnih"),
        "drop": ("Broj 3 - Strana 312 Ponedjeljak, 19.03.2012.",),
    },
    "pravilnik-o-polaganju-strucnog-ispita-i-strucnom-usavrsavanju-odgajatelja-i-strucnih-saradnika-u-predskolskom-odgoju": {
        "title": "Pravilnik o polaganju stručnog ispita i stručnom usavršavanju odgajatelja i stručnih saradnika u ustanovama predškolskog odgoja i obrazovanja",
        "issue": "8/11", "item": "181.", "pages": (1, 5), "printed": "583-587", "expected": 32,
        "divided": ("istra-živanja", "izu-zev", "odus-tane", "pod-aci", "postu-pak", "sasta-vni", "sredst-vima"),
    },
    "pravilnik-o-nacinu-vodjenja-pedagoske-i-ostale-evidencije-i-dokumentacije-u-predskolskoj-ustanovi": {
        "title": "Pravilnik o načinu vođenja pedagoške i ostale evidencije i dokumentacije u predškolskoj odgojno-obrazovnoj ustanovi",
        "issue": "8/11", "item": "182.", "pages": (5, 6), "printed": "587-588", "expected": 8,
        "divided": ("dokumen-tacija", "hronološ-kim", "pedago-ške", "sjed-nice"),
    },
    "pravilnik-o-strucnom-nadzoru-nad-radom-predskolskih-ustanova": {
        "title": "Pravilnik o stručnom nadzoru nad radom predškolskih ustanova",
        "issue": "8/11", "item": "183.", "pages": (27, 28), "printed": "609-610", "expected": 11,
        "divided": ("Zako-nom", "nesme-tano", "programi-ranju"),
    },
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-predskolskih-ustanova": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja Registra predškolskih ustanova",
        "issue": "8/11", "item": "184.", "pages": (30, 31), "printed": "612-613", "expected": 14,
        "divided": ("crn-om", "jed-nu", "pod-nosilac", "primje-njuju", "zahtj-evu"),
        "titles": (("čl. 3", "(Upis u Registar)."),),
    },
}

CHECK = (
    "Amendment check (2027-01-02, MH-3206): the gazette's yearly registers 2007 to 2025 (those of 2013 and 2014 have no text layer) and "
    "the text of the issues of 2010 to 30/26 on zdk.ba (each has a text layer but for some pages) were searched for amendments, "
    "repeals and successors by the words of the title; found: {found}.")
ADULT = ("The law it rests on, the Zakon o obrazovanju odraslih 5/14 with 13/18, is still in force, so it applies.")
HIGHER = ("The law it rests on, 6/09, was replaced by the Zakon o visokom obrazovanju 12/22, whose čl. 158 st. (1) keeps the earlier implementing "
          "rules until those of its čl. 150 are made; no successor was found, so it still applies.")
PRESCHOOL = ("The law it rests on, 7/10, was replaced by the Zakon o predškolskom odgoju i obrazovanju 12/26, whose čl. 83 st. (3) keeps the existing "
             "rules until the new ones are made (12 months, st. (2)); none was found to 30/26, so it still applies.")


def adult(number: str, basis: str) -> str:
    return (f"Issued by the Minister of Education on 27. 5. 2016, Broj {number}, under čl. {basis} of the Zakon o obrazovanju odraslih 5/14; "
            "in force on the day it was made and published on 31. 5. 2016.")


def preschool(number: str, basis: str) -> str:
    return (f"Issued by the Ministry of Education on 6. 5. 2011, Broj {number}, under čl. 56 and {basis} of the Zakon o predškolskom odgoju i "
            "obrazovanju 7/10; in force eight days after publication, on 5. 7. 2011.")


# per act: (what the amendment check found beyond the act itself, the notes)
NOTES = {
    "pravilnik-o-standardima-i-normativima-za-obrazovanje-odraslih": ("no later act", [
        "Issued by the Minister of Education with the Government's consent, Broj 10-02-6106-1/15, under čl. 10 st. (2) of the Zakon o obrazovanju "
        "odraslih 5/14. The signature is dated 22. 12. 2016, a misprint: the issue is of January 2016.", ADULT,
        "As printed: čl. 12 'prostora prostora'."]),
    "pravilnik-o-postupku-odobravanja-izvodjenja-formalnih-programa-obrazovanja-odraslih": ("no later act", [
        adult("10-02-6150-6/15", "21 st. (5)"), ADULT]),
    "pravilnik-o-postupku-utvrdjivanja-ispunjenosti-uvjeta-za-osnivanje-centra-za-obrazovanje-odraslih": ("no later act", [
        adult("10-02-6105-8/15", "11 st. (5)"), ADULT, "As printed: čl. 4 'člana (3)', without the article's number."]),
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-ustanova-za-obrazovanje-odraslih": (
        "only the 'Dopune' of 13/17 (item 479), which print the forms of the register and change no article", [
            adult("10-02-6105-3/15", "13 st. (2)"), ADULT,
            "As printed: the last sentence of čl. 14 st. (2), on what the list holds, stands as an unnumbered paragraph."]),
    "pravilnik-o-sadrzaju-obliku-nacinu-vodjenja-i-cuvanju-andragoske-dokumentacije": (
        "only the 'Dopune' of 13/17 (item 480) and 14/17 (item 536), which print forms and change no article", [
            adult("10-02-6105-7/15", "33 st. (2)"),
            ADULT + " Its basis, čl. 33 st. (2), was deleted by 13/18, but čl. 34 st. (2) as amended gives the Ministry the same power for the "
            "andragogical documentation and the records.",
            "As printed: no čl. 23 (čl. 24 follows čl. 22), so 26 articles numbered to 27; the paragraphs of čl. 14 and 17 are numbered '1)' to '8)' "
            "and '1)' to '7)', the second of čl. 16 and 22 '2)', instead of '(1)', '(2)'; čl. 27 st. (2) lists the forms of 'članovima 3., 6., 8., 10., … 19., 10. i 22.'."]),
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija-u-ustanovama-za-obrazovanje-odraslih": (
        "only the 'Dopune' of 15/17 (item 569) and 3/18, which print forms and change no article", [
            adult("10-02-6105-4/2015", "34 st. (2)"), ADULT, "As printed: čl. 20 'programmima', 'Evidencijaa', 'Ministartsvu'."]),
    "pravilnik-o-sadrzaju-i-postupku-izdavanja-javne-isprave-u-obrazovanju-odraslih": (
        "2/20, applied here; the 'Dopune' of 8/18 and 10/19 (item 202) print forms and change no article", [
            adult("10-02-6105-2/15", "9 st. (4)"), ADULT,
            "2/20 (item 77, p. 173, in force on 17. 1. 2020, the day it was made) as applied: new čl. 11a, 17a and 17b (printed '11.a)', '17.a)', "
            "'17.b)') on the certificate of the programme 'Osnovna andragoška obuka'.",
            "As printed: čl. 12 and 17 leave the numbers of the forms blank; čl. 17 st. (1) 'člana 1.sStava (2)'; čl. 13 '(4)' stands in the "
            "middle of the sentence that begins in st. (3)."]),
    "pravilnik-o-akreditaciji-visokoskolskih-ustanova": ("13/13, applied here", [
        "Issued by the Minister of Education on 16. 3. 2012, Broj 10-38-28172/11, under čl. 30, 31 and 147 st. (1) tač. f) of the Zakon o visokom "
        "obrazovanju 6/09; in force on 5. 4. 2012.", "The law it rests on, 6/09, was replaced by the Zakon o visokom obrazovanju 12/22. Its čl. 32 st. (5) asks the Ministry for a rulebook on "
        "accreditation, but čl. 158 st. (1) keeps the earlier implementing rules until those of čl. 150 are made, and čl. 150 does not list this one. "
        "No successor and no repeal was found, so it is taken as applied; how far it holds beside čl. 32 is for the extraction and the search.",
        "13/13 (item 493, pp. 1047-1048, Broj 10-38-25370/13, in force on 28. 12. 2013) as applied: čl. 8 st. (5) and (6) replaced, new st. (7) and (8); "
        "čl. 9 replaced (the founder pays the commission); čl. 17 st. (4) replaced (an appeal to the Agency within 15 days where 4/12 allowed none), "
        "new st. (5).",
        "As printed: 'podniejla' (čl. 8 st. (5)). The signature of the preceding act, printed in the middle of čl. 3, is left out."]),
    "pravilnik-o-uvodjenju-novog-studijskog-programa": ("no later act", [
        "Issued by the Ministry of Education on 7. 6. 2019, Broj 10-38-9537-1/19, under čl. 118 st. 3 of the Zakon o visokom obrazovanju 6/09; in force "
        "on 28. 6. 2019, the eighth day after publication.", HIGHER,
        "The annexes (Prilog 1 to 5: the forms of the study of justification, the curriculum, the syllabus and the financial analysis, with their "
        "instructions) are printed after the signature and left out. As printed: čl. 3 st. (1) d) and e) both name Prilog 4."]),
    "pravilnik-o-sadrzaju-javnih-isprava-koje-izdaju-visokoskolske-ustanove": ("no later act", [
        "Issued by the Minister of Education on 12. 7. 2011, Broj 10-02-1952/11, under čl. 39 of the Zakon o visokom obrazovanju 6/09; in force on 9. 8. 2011. "
        "It replaced the rulebook of 13/04 on documentation, records and public documents as far as that concerned these documents (čl. 13).", HIGHER]),
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-prvog-ciklusa-studija": ("no later act", [
        "Issued by the Minister of Education on 26. 8. 2011, Broj 10-38-14605/11, under čl. 38 st. (3) of the Zakon o visokom obrazovanju 6/09; in force on "
        "22. 9. 2011. It replaced the rulebook of 14/06 (čl. 12).", HIGHER, "The forms printed after the signature are left out."]),
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-drugog-ciklusa-studija": ("no later act", [
        "Issued by the Minister of Education on 10. 5. 2010, Broj 10-02-12539/10, under čl. 38 st. 3 of the Zakon o visokom obrazovanju 6/09; in force on "
        "18. 6. 2010.", HIGHER, "As printed: čl. 4 has no paragraph (2). The forms printed after the signature are left out."]),
    "pravilnik-o-maticnim-knjigama-i-evidenciji-o-izdatim-diplomama-treceg-ciklusa-studija": ("no later act", [
        "Issued by the Minister of Education on 17. 9. 2015, Broj 02-38-15657/15, under čl. 38 st. 3 of the Zakon o visokom obrazovanju 6/09; in force on "
        "30. 10. 2015.", HIGHER,
        "As printed: the paragraphs of čl. 6 are numbered (5) to (7). The forms printed after the signature are left out."]),
    "pravilnik-o-sastavu-i-radu-komisije-maticara": ("no later act", [
        "Issued by the Minister of Education on 9. 2. 2012, Broj 10-38-3109/12, under čl. 18 st. 4 of the Zakon o visokom obrazovanju 6/09; in force on "
        "20. 3. 2012. It replaced the rulebook of 13/10 (čl. 13).", HIGHER]),
    "pravilnik-o-polaganju-strucnog-ispita-i-strucnom-usavrsavanju-odgajatelja-i-strucnih-saradnika-u-predskolskom-odgoju": ("no later act", [
        preschool("10-38-12072/11", "34 st. 2"), PRESCHOOL,
        "As printed: the third item of čl. 5 is lettered a) again. The forms 1 to 7 after the signature are left out."]),
    "pravilnik-o-nacinu-vodjenja-pedagoske-i-ostale-evidencije-i-dokumentacije-u-predskolskoj-ustanovi": ("no later act", [
        preschool("10-38-12074/11", "44"), PRESCHOOL, "The forms 1 to 3 after the signature are left out."]),
    "pravilnik-o-strucnom-nadzoru-nad-radom-predskolskih-ustanova": ("no later act", [
        preschool("10-38-12075/11", "31 st. (2)") + " Applied from the school year 2011/2012 (čl. 11).", PRESCHOOL,
        "The methodology for grading directors, part of the rulebook by čl. 7 st. (2) and printed after the signature as a form of points, is left out. "
        "As printed: čl. 6 'Zakonom. o'."]),
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-predskolskih-ustanova": ("no later act", [
        preschool("10-38-12073/11", "17 st. (2)"), PRESCHOOL,
        "As printed: čl. 6 numbers its only paragraph '(1)'; čl. 12 'slobodn prostor'. The form of the register after the signature is left out."]),
}
