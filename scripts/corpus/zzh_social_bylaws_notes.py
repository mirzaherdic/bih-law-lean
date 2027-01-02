"""Issues, acts and notes of zzh_social_bylaws.py (MH-3309)."""

GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
# date of the issue (masthead), SHA-256
ISSUES = {
    "8/08": ("2008-06-16", "35e7d54057767c0694f6718ff02c17bf0fe7892bbd7d219f9b911d7d5beb14cf"),
    "12/09": ("2009-07-31", "7da0b09aeed5c820d93657eef5f672383c3dbb38e169919b76cfbbc63683b274"),
    "2/18": ("2018-02-07", "4266fb8503989c46d6029ab843bbd27c8b72a9bc137ccf2d7be5773260ff3683"),
    "8/20": ("2020-04-03", "3f4827b2e85447d8062fdd7cd1e54dda0f98fe9d234c70d1d255d779c422177b"),
    "14/20": ("2020-06-09", "c11e82e57b72748f7727af4a98615126140dab7355cf7077ff531e105630f583"),
    "17/20": ("2020-06-30", "3cf0656c6a2b0c5bb4db521a8d4d3759789f0f36cce2bdbbeaa7131e24d5e83c"),
    "25/20": ("2020-10-09", "e4fb08d0f398349c4d8d6629edd36e9cd7682b8051fa1bdaaa6e709fb885021f"),
    "3/21": ("2021-02-23", "4e6ba34d49be85c6392701416320b8b311dbf76c9bebec00a901cf281662969d"),
    "9/21": ("2021-04-28", "0d7899be8bcd361ae0f89ae1184d103c2a1523a0c9fdc0dd1261cc6494dbf290"),
    "19/21": ("2021-08-02", "cc4b561caa10fb9041809355f35b6d80ab0a8d69a5a4b10ca99d1cdf418b6145"),
    "25/21": ("2021-10-29", "07620077ed5794ac358e018e0b083c7b2153c3d877dd381ba3cdf20df7c62214"),
    "6/22": ("2022-02-25", "2f72eaaf792c3028d0c1e6844ad9038fb7de2d2b134b26905f03b2f9354a4706"),
    "11/22": ("2022-04-15", "ab00a3dc380b9eaf7406ae0f05356dd610836b22ebba5d2d8c5c8cea5ad30554"),
    "12/22": ("2022-04-26", "50f5b2bca2ddf683455ec2220275cdd602f27e12220895ec00f712fe36c7c9a1"),
    "24/22": ("2022-08-25", "9da1ffb4c76f96236ed7cea548864798ef07dc09609a7bb369f57beeca6bf1fc"),
    "8/23": ("2023-03-02", "48bae19ec41e98cffd85f6c9ac291d293448adbc8bb3601e975a6bd658508880"),
    "9/23": ("2023-03-17", "a9ea67c985f252d50a93e37cf2cf84a20ea4cc3b0dd2c2dcd8d6eb498cb6bbc5"),
    "25/23": ("2023-07-25", "2e2811b6fe250c8791bf4e2799cc87bf4fdab0a26b5f3f78592dd757d9918a20"),
    "3/24": ("2024-01-30", "e0ce0dbe6b35cf1139530c583a00ac0e34fe1574cf6e70ee2a4d7105026b0f77"),
    "13/24": ("2024-06-25", "c687dfe5f9f3922077310927371bd3ae9f282809acd8579e5a91e4e2cc98539e"),
    "3/25": ("2025-02-11", "d557e2c00d6c9805b6e83816479495799287b48f08b149327e512be972e23cff"),
    "15/25": ("2025-07-09", "5a7be94718e59fee86f4730cc462dd442343c613f7b313c42b45d488eac70975"),
}
SOURCE = (f"Source: whole issues of {GAZETTE} from the Assembly's archive (skupstina-zzh.ba), open to guests for issues older than 365 "
          "days; text layer, every article read on 2. 1. 2027.")
NOT_AMENDED = ("As published; no amending act was found in the contents of the archive's issues from 2020 to 27/25 or in Paragraf's "
               "register of contents (19/2020 to 25/2026).")
VETERANS = "Made under the Zakon o dopunskim pravima branitelja i članova njihovih obitelji (3/20)"
FORMS = ("The printed forms follow the articles, one paragraph per line of the form; `___` is a blank to fill in. The head of a table's column may stand "
         "before or after the name of its row ('postrojba', 'vrijeme').")

ACTS = {
    "odluka-o-utvrdjivanju-osnovice-i-visine-za-naknade-iz-zakona-o-socijalnoj-zastiti": {
        "title": "Odluka o utvrđivanju osnovice i visine za naknade iz Zakona o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti "
                 "obitelji s djecom",
        "issues": ("8/08", "2/18", "6/22", "11/22", "24/22", "9/23", "3/24", "3/25"), "pages": range(25, 26), "roman": True,
        "cut": "O UTVRĐIVANJU OSNOVICE I VISINE ZA NAKNADE IZ ZAKONA O SOCIJALNOJ",
        "domains": ("Pensions and social security",),
        "notes": [
            "**Not an official consolidated text.** The Government's decision of 14. 5. 2008 (Broj: 01-662/08, item 225) with seven amending decisions applied by hand.",
            "**Its parts are points 'I.' to 'VII.'**, not articles; they are written 'čl. I' to 'čl. VII', and amendments call them 'točka'.",
            "**The base of the permanent money support (point II), by the day it applies from**: 80 KM 1. 1. 2008 (8/08); 100 KM 1. 1. 2018 (2/18); 150 KM 1. 1. 2022 "
            "(6/22); 180 KM 1. 3. 2023 (9/23 čl. 2); 200 KM 1. 1. 2024 (3/24); 250 KM 1. 1. 2025 (3/25). Paragraf's register of contents shows no later amendment to 25/26 (4. 12. 2026).",
            "**Point IV** (support of a mother not in employment): 100 KM for six months (8/08), 250 KM (2/18, for children born after 1. 1. 2018), 350 KM for twelve months (11/22, for "
            "procedures begun after 9/22 entered into force). Points IV and V ended on 1. 9. 2022 (24/22 čl. 2–4), when the Zakon o zaštiti obitelji s djecom began to apply.",
            "2/18 čl. 4 st. (2) speaks of the support 'iz točke III.'; the support of a mother not in employment stands in point IV.",
            "Point III sets 240 KM as the base of the benefit while waiting for employment; the law's čl. 58 sets that benefit at 50% of the base of čl. 26 st. 1 (point II). Not examined here.",
            "Nothing in this decision sets the base of the disability benefit of civilian war victims (law čl. 136).",
            SOURCE,
        ]},
    "pravilnik-o-opcim-tehnickim-i-strucnim-uvjetima-za-osnivanje-i-rad-domova-socijalne-skrbi": {
        "title": "Pravilnik o općim, tehničkim i stručnim uvjetima za osnivanje i rad domova socijalne skrbi",
        "issues": ("12/09",), "pages": range(27, 47), "count": 79, "by_position": True,
        "cut": "O OPĆIM, TEHNIČKIM I STRUČNIM UVJETIMA ZA OSNIVANJE I RAD",
        "domains": ("Pensions and social security",),
        "annex": "canton-zapadnohercegovacki-prilog-i-12-09.txt",
        "inline": ("1. Usluge", "2. Usluge", "3. Usluge", "4. Usluge", "5. Usluge", "5. Usluga", "6. Usluge", "6. Usluga", "vremena", "1. njega", "2. briga", "3. socijalni rad",
                   "4. psihosocijalna", "5. fizikalna", "6. radna terapija", "7. radne aktivnosti", "8. skrb tijekom", "9. pratnja"),
        "notes": [
            "Ministry of Health, Labour and Social Welfare, Broj: 08-283/09, item 352, made under čl. 83 of the social protection law 16/01; in force from the day it was made (čl. 79).",
            "**No change under 8/26 was found.** The law's čl. 84 st. (3), as 8/26 wrote it, has the minister set the special conditions in a rulebook; Paragraf's register of contents to 25/26 (4. 12. 2026) lists none, and the archive's "
            "issues from 2020 to 27/25 no amendment. The contents of the issues between 12/09 and 2019 were only partly read.",
            "**Paragraphs are not numbered** and are cited by position ('stavka 1. ovog članka'): `paragraphs_by_position`. The bold titles of the services in čl. 42 and čl. 63 are lines of the paragraph before them or of the list, not paragraphs of their own; so are the light ones in čl. 23.",
            "**Prilog I** (the staffing standards of čl. 15, pp. 46–51) is copied by hand from the gazette's tables as `Prilog I.1` to `Prilog I.4`: a row a paragraph, its cells joined by ' | ', and where a row has several kinds of staff a line for "
            "each with its own number. All its letters and figures were counted against the pages. Čl. 15 speaks of its points 1 to 13; four are printed, the tables for children without parental care and for neglected children not among them. "
            "The table for adults with physical or mental impairments stands under point 3 with no number. In Prilog I.4 the cells of a column are set apart from their rows: the washer ('1 na 50 do 100') agrees with čl. 74, the storekeeper's '1 na 50' follows only from the order.",
            "**Cross-references are off, as printed**: čl. 21 and 22 cite 'članak 26.' and čl. 32 to 34 'članak 36.' and '37.' where čl. 20, 30 and 31 are meant; čl. 28 cites 30 and 31 (24 and 25); čl. 44 cites 'članak 98.'; čl. 41 prints 'odredbe članka i članka' with no number.",
            SOURCE,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-zdravstveno-osiguranje-branitelja-i-clanova-njihovih-obitelji": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na zdravstveno osiguranje branitelja i članova njihovih obitelji",
        "issues": ("8/20",), "pages": range(6, 9), "count": 13, "cut": "o kriterijima i postupku ostvarivanja prava na zdravstveno osiguranje",
        "domains": ("Health care and health insurance", "Pensions and social security"),
        "notes": [f"{VETERANS} čl. 14. Ministry of Croatian Veterans, Broj: 09-01-41-81/20, 3. 4. 2020, item 182.",
                  "Čl. 8 st. (1) has the offices act on proof 'iz članka 6.'; the grounds on which the right ends are in čl. 7.",
                  "Čl. 6 st. (1) cites the FBiH Zakon o upravnom postupku čl. 200 with 2/98 and 48/99 only.", NOT_AMENDED, SOURCE]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-pri-lijecenju-i-za-stanje-socijalne-potrebe": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć pri liječenju i jednokratnu novčanu pomoć za stanje socijalne potrebe",
        "issues": ("8/20",), "pages": range(8, 16), "count": 22, "cut": "O KRITERIJIMA I POSTUPKU OSTVARIVANJA PRAVA NA JEDNOKRATNU NOVČANU",
        "forms": (("Obrazac 1", "Zahtjev za jednokratnu pomoć za RVI", (12,)), ("Obrazac 2", "Zahtjev za jednokratnu pomoć (obitelji)", (13,)),
                  ("Obrazac 3", "Zahtjev za jednokratnu pomoć dobitnika ratnih priznanja i odlikovanja", (14,)),
                  ("Obrazac 4", "Zahtjev za jednokratnu pomoć razvojačeni branitelji", (15,))),
        "domains": ("Pensions and social security",),
        "notes": [f"{VETERANS} čl. 16 and 31. Ministry of Croatian Veterans, Broj: 09-01-41-80/20, 3. 4. 2020, item 183. It ended the rulebook 6/07 (čl. 21).",
                  "Čl. 7 c) and d), čl. 15 and some list items print no full stop; '1.000,00 km' is so printed (KM).",
                  FORMS, NOT_AMENDED, SOURCE]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-za-pokrivanje-troskova-sahrane-12-22": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć za pokrivanje troškova sahrane (12/22)",
        "issues": ("12/22",), "pages": range(15, 19), "count": 10, "cut": "o kriterijima i postupku ostvarivanja prava na jednokratnu",
        "forms": (("Obrazac 1", "Zahtjev za jednokratnu novčanu pomoć za pokrivanje troškova sahrane", (17, 18)),),
        "domains": ("Pensions and social security",),
        "notes": [f"{VETERANS} čl. 28. Ministry of Croatian Veterans, Broj: 09-01-41-98/22, 21. 4. 2022, item 287. It ended the rulebook of 14/20 (čl. 9), and dropped the unmarried disabled veterans from it.",
                  "**The items of čl. 6 st. (1) are printed d) to i)**, with no a) to c): kept so. In čl. 3 'osoba' stands for 'osobe'; in čl. 7 st. (3) 'o dana' for 'od dana'.",
                  FORMS, NOT_AMENDED, SOURCE]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-za-pokrivanje-troskova-sahrane-14-20": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć za pokrivanje troškova sahrane (14/20)",
        "issues": ("14/20",), "pages": range(15, 19), "count": 9, "cut": "o kriterijima i postupku ostvarivanja prava na jednokratnu",
        "forms": (("Obrazac 1", "Zahtjev za jednokratnu novčanu pomoć za pokrivanje troškova sahrane", (17, 18)),),
        "domains": ("Pensions and social security",),
        "notes": [f"{VETERANS} čl. 28. Ministry of Croatian Veterans, Broj: 09-01-41-102/20, 5. 5. 2020, item 252.",
                  "**Ended on 27. 4. 2022** by the rulebook of the same title in 12/22 (its čl. 9 and 10).", FORMS, SOURCE]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-subvencioniranje-troskova-smjestaja-u-javne-ustanove": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na subvencioniranje troškova smještaja u sve javne ustanove koje se bave "
                 "smještajem starih i iznemoglih osoba pripadnika braniteljske populacije",
        "issues": ("14/20",), "pages": range(19, 22), "count": 11, "cut": "o kriterijima i postupku ostvarivanja prava na subvencioniranje",
        "forms": (("Obrazac 1", "Zahtjev za subvencioniranje troškova smještaja u Javne ustanove", (21,)),),
        "domains": ("Pensions and social security",),
        "notes": [f"{VETERANS} čl. 34. Ministry of Croatian Veterans, Broj: 09-01-41-112/20, 19. 5. 2020, item 253.",
                  "Čl. 2 st. (1) prints 'u u Javne ustanove': kept so.", FORMS, NOT_AMENDED, SOURCE]},
    "pravilnik-za-utvrdjivanje-prava-na-jednokratnu-bespovratnu-dodjelu-novcanih-sredstava-za-pomoc-u-rjesavanju-stambenih-potreba-pripadnika-braniteljske-populacije": {
        "title": "Pravilnik za utvrđivanje prava na jednokratnu bespovratnu dodjelu novčanih sredstava za pomoć u rješavanju stambenih potreba pripadnika "
                 "braniteljske populacije Domovinskog rata na području Županije Zapadnohercegovačke",
        "issues": ("14/20",), "pages": range(22, 27), "count": 25, "cut": "ZA UTVRĐIVANJE PRAVA NA JEDNOKRATNU BESPOVRATNU",
        "domains": ("Pensions and social security",),
        "notes": [f"{VETERANS} čl. 21 to 23. Ministry of Croatian Veterans, Broj: 09-01-41-111/20, 19. 5. 2020, item 254. It ended the rulebook 18/13 (čl. 24).",
                  "Its preamble cites čl. 35 of the law (the subsistence benefit); housing is in čl. 21 to 23.",
                  "Čl. 6 st. (1) says 'prije stupanja na snagu ovog Zakona' (the law 3/20), not 'Pravilnika'.",
                  "Čl. 7 leaves the special criteria and their points to a further act of the Ministry; none was found in the archive's contents or in Paragraf's register.",
                  "Čl. 13 st. (2) b) prints 'za poboljšanje uvjeta stanovanja' inside the item; čl. 25 prints 'stupa narednog dana'.", NOT_AMENDED, SOURCE]},
}

_COEFFICIENTS = (  # issue, pages, item, number, day of the decision, period, coefficient, persons, the title's last words
    ("15/25", 3, 511, "01-735-1/25-75", "30. 6. 2025", "July to December 2025", "1,60", True, "za razdoblje srpanj-prosinac 2025. godine"),
    ("3/25", 9, 65, "01-114-1/25-60", "6. 2. 2025", "January to June 2025", "1,60", True, "za razdoblje siječanj-lipanj 2025. godine"),
    ("13/24", 4, 434, "01-719-1/24-40", "19. 6. 2024", "July to December 2024", "1,40", True, "za razdoblje srpanj-prosinac 2024. godine"),
    ("3/24", 8, 48, "01-72-1/24-28", "25. 1. 2024", "January to June 2024", "1,40", True, "za razdoblje siječanj - lipanj 2024. godine"),
    ("25/23", 3, 611, "01-774-1/23-12", "12. 7. 2023", "August to December 2023", "1,20", True, "za period kolovoz - prosinac 2023. godine"),
    ("8/23", 66, 98, "", "27. 2. 2023", "February to July 2023", "1,20", True, "za period veljača-srpanj 2023. godine"),
    ("25/21", 6, 462, "01-991-1/21-103", "14. 10. 2021", "October to December 2021", "1", False, "za razdoblje listopad-prosinac 2021. godine (IV. kvartal 2021. godine)"),
    ("19/21", 5, 382, "01-757-1/21-97", "23. 7. 2021", "July to September 2021", "1", False, "za razdoblje srpanj-rujan 2021. godine (III. kvartal 2021. godine)"),
    ("9/21", 7, 243, "01-426-1/21-87", "15. 4. 2021", "April to June 2021", "1", False, "za razdoblje travanj-lipanj 2021. godine (II. kvartal 2021. godine)"),
    ("3/21", 3, 39, "01-75-1/21-80", "28. 1. 2021", "January to March 2021", "1", False, "za razdoblje siječanj-ožujak 2021. godine (I. kvartal 2021. godine)"),
    ("25/20", 3, 410, "01-999-1/20-67", "2. 10. 2020", "October to December 2020", "1", False, "za razdoblje listopad-prosinac 2020. godine (IV. kvartal 2020. godine)"),
    ("17/20", 28, 288, "01-715-1/20-59", "25. 6. 2020", "July to September 2020", "1", False, "za razdoblje srpanj – rujan 2020. godine (III. kvartal 2020. godine)"),
)
for _issue, _page, _item, _number, _day, _period, _value, _spouses, _tail in _COEFFICIENTS:
    _above = " The law (čl. 37 st. (2), čl. 42 st. (2)) speaks only of a coefficient that lowers the benefit. Not examined here." if _value != "1" else ""
    ACTS["odluka-o-utvrdjivanju-koeficijenta-za-obracun-egzistencijalne-naknade-" + _issue.replace("/", "-")] = {
        "title": "Odluka o utvrđivanju koeficijenta za obračun i isplatu mjesečne novčane egzistencijalne naknade razvojačenim braniteljima "
                 + ("i supružnicima umrlih razvojačenih branitelja " if _spouses else "") + f"{_tail} ({_issue})",
        "issues": (_issue,), "pages": range(_page, _page + 2), "count": 4, "cut": "O UTVRĐIVANJU KOEFICIJENTA",
        "domains": ("Pensions and social security",),
        "notes": [
            f"Made under the Zakon o dopunskim pravima branitelja i članova njihovih obitelji čl. 42 st. (3). Government, {_day}"
            + (f", Broj: {_number}" if _number else "") + f", item {_item}.",
            f"**Coefficient {_value}, for {_period} only**; on the law's 5 KM per month of service (čl. 37 st. (1)).{_above}",
            "**The decisions for 2026** (1/26 for January to June, 15/26 for July to December; titles in Paragraf's register) were not open to guests on 2. 1. 2027: "
            "state no coefficient for 2026 from this act. No decision was found for the months before July 2020, for 2022, or for January 2023.",
            NOT_AMENDED, SOURCE,
        ]}
