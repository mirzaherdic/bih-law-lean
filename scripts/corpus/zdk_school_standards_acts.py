"""The eleven acts zdk_school_standards.py ingests (MH-3204): where each is printed, its oddities, its notes."""

JURISDICTION = "canton-zenicko-dobojski"
GAZETTE = "Službene novine Zeničko-dobojskog kantona"
URL = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId={}"
LISTING = "https://zdk.ba/preuzimanja/sluzbene-novine"

# issue: fileId, date, SHA-256 of the Bosnian edition's PDF, masthead
ISSUES = {
    "3/20": (7547, "2020-02-21", "e795745d9fc6f3c0fb82cd565c2486bf35eb4cc2295193dad2b1423b0c2d8f5e",
             "Godina XXV - Broj 3 ZENICA, petak, 21.02.2020.god."),
    "10/21": (7607, "2021-07-05", "6d945fcdb87aea78abdf80980eec77f70fb0d1d4266b948932736e7af91b98fc",
              "Godina XXVI - Broj 10 ZENICA, ponedeljak, 05.07.2021.god."),
    "7/24": (7739, "2024-04-11", "41d527b8d0c2bfc7d7d752d95124b9912bf2569d559df61825f3727a7be6a00a",
             "Godina XXIX - Broj 7 ZENICA, četvrtak,11.04.2024.god."),
    "18/24": (7761, "2024-09-26", "d9bb9912f9f4c2cf03b1658e094edbdaf25531f54f3b3ad52b7daae7f1caf082",
              "Godina XXIX - Broj 18 ZENICA, četvrtak, 26.09.2024.god."),
    "20/24": (7765, "2024-10-15", "e5d4ccdb496f1fc0b00808abdba46417ade554ab8154d013482ac545d692601c",
              "Godina XXIX - Broj 20 ZENICA, utorak, 15.10.2024.god."),
    "22/24": (7769, "2024-11-26", "c1114187acff4f4447ef89032d56984431708ddebcc250106c5e6c81a0822e59",
              "Godina XXIX - Broj 22 ZENICA, utorak, 26.11.2024.god."),
    "8/25": (7795, "2025-06-18", "e810150f2c77fd2b49c92f5c14746ad704832954a001fc86787bb3ab10349830",
             "Godina XXX - Broj 8 ZENICA, srijeda, 18.06.2025.god."),
    "22/26": (7878, "2026-10-26", "aaaa2ce972122389622bcfc431ba5b22df11b3bfbea50ee3512d7aa78a64a0d8",
              "Godina XXXI - Broj 22 ZENICA, ponedjeljak, 26.10.2026.god."),
}

SOURCE = ("Source: the whole issue of Službene novine Zeničko-dobojskog kantona on zdk.ba (one PDF per issue, Bosnian edition, text "
          "layer), read by scripts/corpus/zdk_school_standards.py; the letters kept are, in order, the letters of the pages. Running "
          "heads, the enacting clause, the title and the signature are left out. ")
TABLES = ("Tables: one line per row, the cells parted by ' | ', an empty cell left empty; a boxed list of tasks keeps its title line and "
          "its items. ")
CHECK = ("Amendment check (2027-01-01, MH-3204): the text of the issues of 2018 to 30/26 and the gazette's yearly registers 2015 to "
         "2025, searched for the act's name: {}.")
NONE = CHECK.format("no later act amends, replaces or repeals it")

ACTS = {
    "standards-primary": {
        "slug": "pedagoski-standardi-za-osnovnu-skolu", "title": "Pedagoški standardi za osnovnu školu",
        "issue": "18/24", "pages": (64, 84), "start": "DIO PRVI", "end": "Broj: 10-34-8879-03/24", "edges": (51, 297.5), "articles": 54,
        "amended": [("22/24", 83, 84), ("22/24", 87, 88)],
        "odd": ["čl. 40 items abcefghij", "čl. 46 items abcdfghi"],
        "notes": [
            "No official consolidated text. The base is the act as the Ministry of Education, Science, Culture and Sport of the canton "
            "adopted it with the Government's consent under čl. 12 st. (6) of the Zakon o osnovnoj školi 3/18 (Broj: 10-34-8879-03/24, 12. 8. "
            "2024) and published it in 18/24 (item 866, pp. 1643–1663), in force on 27. 9. 2024; it replaced the standards of 9/04, 11/13, "
            "18/22 and 14/23. Applied by scripts/corpus/amend.py from "
            "scripts/corpus/amendments/canton-zenicko-dobojski-pedagoski-standardi-za-osnovnu-skolu.json: the amending standards in 22/24 (item "
            "1044, p. 2096, Broj: 10-34-8879-1-03/24, in force on 27. 11. 2024) and the correction of printing errors in the same "
            "issue (item 1046, p. 2100).",
            "22/24 as applied: čl. 6 new st. (4) (groups); čl. 7 st. (3), the table of teaching hours, replaced (class I 16 hours for 14, "
            "II and III 18 for 17; new names of subjects); čl. 8 replaced; čl. 17 new st. (3); čl. 49 st. (4) replaced. The printed new "
            "čl. 6 st. (4) ends without a full stop inside the quotation mark; the full stop after the mark is not taken.",
            "The correction as applied: in čl. 37 the items 'q)' and 'r)' are 'r)' and 's)', so no item q) is printed; the tables of "
            "čl. 42 and čl. 43, printed in each other's place in 18/24, are exchanged. The correction letters the list it puts into čl. 43 "
            "from g) to l) (18/24 had it, in čl. 42, from a) to f)): kept as the correction prints it.",
            SOURCE + TABLES + "Printed so and kept: čl. 40 has no item d) and čl. 46 no item e); čl. 2 st. (2) 'osnov cjelokupnog'; čl. 7 "
            "st. (3) row 9 names its subjects one under another without commas; čl. 27 st. (4) 'na nivou školu'; čl. 37 the item before the "
            "last without a semicolon.",
            CHECK.format("only the two texts of 22/24 change it (22/26 changes the secondary standards alone)"),
        ],
    },
    "standards-secondary": {
        "slug": "pedagoski-standardi-za-srednju-skolu", "title": "Pedagoški standardi za srednju školu",
        "issue": "18/24", "pages": (84, 105), "start": "DIO PRVI", "end": "Broj: 10-34-8878-1/24", "edges": (51, 297.5), "articles": 56,
        "odd": ["čl. 6 paragraphs [2] of 2", "čl. 40 items abcdefghijklmnospqd", "čl. 46 items ghijkl", "čl. 52 items ghijkl"],
        "amended": [("22/24", 84, 88), ("22/26", 69, 75)],
        "notes": [
            "No official consolidated text. The base is the act as the Ministry of Education, Science, Culture and Sport of the canton "
            "adopted it with the Government's consent under čl. 15 st. (3) of the Zakon o srednjoj školi 9/17 (Broj: 10-34-8878-1/24, 12. 8. "
            "2024) and published it in 18/24 (item 867, pp. 1664–1684), in force on 27. 9. 2024; it replaced the standards of 9/04, 10/06, "
            "11/13, 18/22 and 14/23. Applied by scripts/corpus/amend.py from "
            "scripts/corpus/amendments/canton-zenicko-dobojski-pedagoski-standardi-za-srednju-skolu.json: the amending standards in 22/24 (item "
            "1045, p. 2097, Broj: 10-34-8878-1-1-03/24, in force on 27. 11. 2024), the correction of printing errors in the same issue "
            "(p. 2100) and the amending standards in 22/26 (item 964, p. 2575, Broj: 10-34-11931-04-03/26, in force on 27. 10. 2026).",
            "22/24 as applied: čl. 6 replaced (optional subjects 14 to 26 pupils for 20 to 30; its first paragraph now numbered); "
            "čl. 7 st. (3), the table of teaching hours, replaced; čl. 8, row 5 'vannastavna' for 'slobodna'; čl. 16 new st. (3). The "
            "correction: čl. 25 '(1)' struck before item k); čl. 40 the last items 's), p), q), d) s)' are 'p), r), s), t)'; čl. 46 the items 'g)' "
            "to 'l)' are 'a)' to 'f)'.",
            "22/26 as applied (schools with a swimming pool): čl. 4 new st. (2), st. (2) to (4) now (3) to (5); čl. 33 replaced; new čl. 36a; čl. "
            "37 new st. (5); new čl. 51a to 51k. The new articles after čl. 51 stand in its division 'POGLAVLJE III. LOŽAČ', as 22/26 names "
            "no other. Printed so and kept: čl. 51g '(Profil i stručna kontrolora)', 'namjenskom softverskog sistema'; čl. 51i 'Poslove domar'; "
            "the rows of the table in čl. 51a numbered '(1)' to '(5)'.",
            SOURCE + TABLES + "Printed so and kept: čl. 52 st. (3) letters its items g) to l) (the correction leaves it); čl. 16 st. (1) "
            "'položenim stručnim ispit'. In čl. 10 the text after the table is a paragraph without a number.",
            CHECK.format("only 22/24 (amendment and correction) and 22/26 change it"),
        ],
    },
    "criteria": {
        "slug": "kriteriji-o-nacinu-bodovanja-kandidata-prilikom-zasnivanja-radnog-odnosa-u-skolama",
        "title": "Kriteriji o načinu bodovanja kandidata prilikom zasnivanja radnog odnosa nastavnika, stručnih saradnika i odgajatelja i "
                 "ostalih radnika u osnovnim i srednjim školama i đačkim domovima na području Zeničko-dobojskog kantona",
        "issue": "8/25", "pages": (129, 133), "start": "Član 1.", "end": "Broj:10-34-10904-03/25", "edges": (51, 297.5), "articles": 10,
        "divided": ("objav-ljenih",),
        "notes": [
            "Criteria of the Ministry of Education, Science, Culture and Sport of the canton under čl. 18 st. (1) of the Zakon o kantonalnim "
            "ministarstvima 10/15, 8/22, with čl. 72 st. (2) of the Zakon o osnovnoj školi 3/18 and čl. 116 st. (2) of the Zakon o srednjoj "
            "školi 9/17 (Broj:10-34-10904-03/25, 29. 5. 2025; the union's cantonal committee is named as agreeing), 8/25, item 587. In "
            "force on 19. 6. 2025; they replaced the criteria of 10/22 (čl. 10).",
            SOURCE + "Dotted leaders before a number of points are written ' | '. One word divided at a line end is joined (čl. 2 "
            "'objavljenih'). Čl. 3: the list a) to i) of the points, which st. (1) announces, is printed after st. (3) and stands there; "
            "its unlettered lines are kept as lines of the list. Printed so and kept: čl. 2 'Zeničko dobojskog', čl. 2 st. (2) 'Zakona o "
            "dopunskim pravima boraca' beside 'branilaca', čl. 3 'F BiH', čl. 4 'kanditata'.",
            NONE,
        ],
    },
    "discipline": {
        "slug": "pravilnik-o-disciplinskoj-odgovornosti-radnika-u-osnovnim-i-srednjim-skolama-i-djackom-domu",
        "title": "Pravilnik o disciplinskoj odgovornosti radnika u osnovnim i srednjim školama i đačkom domu na području "
                 "Zeničko-dobojskog kantona",
        "issue": "3/20", "pages": (27, 33), "start": "DIO PRVI", "end": "Broj: 10-38-18726/19.", "edges": (42.6, 289), "articles": 25,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 77 st. (3) of the Zakon o osnovnoj "
            "školi 3/18 and čl. 121 st. (6) of the Zakon o srednjoj školi 9/17 (Broj: 10-38-18726/19., 27. 12. 2019), 3/20, item 110, from p. "
            "216. In force on 22. 2. 2020.",
            SOURCE + "The title of čl. 7 is printed in plain type.",
            NONE,
        ],
    },
    "exam": {
        "slug": "pravilnik-o-polaganju-strucnog-ispita-i-kontinuiranom-strucnom-usavrsavanju-nastavnika",
        "title": "Pravilnik o polaganju stručnog ispita i kontinuiranom stručnom usavršavanju nastavnika, stručnih saradnika i saradnika "
                 "osnovnih i srednjih škola i odgajatelja u domovima učenika",
        "issue": "7/24", "pages": (46, 52), "start": "Član 1.", "end": "Broj: 10-02-6160/24", "edges": (51, 297.5), "articles": 27,
        "odd": ["čl. 20 paragraphs [1, 2, 3] of 4"],
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 84 and čl. 117 st. (2) al. v) of the "
            "Zakon o osnovnoj školi 3/18 and čl. 128 and čl. 172 st. (1) al. g) of the Zakon o srednjoj školi 9/17 (Broj: 10-02-6160/24, 4. "
            "3. 2024), 7/24, item 309, from p. 643. In force on 12. 4. 2024; it replaced the rulebook of the same name of 3/20.",
            "Not entered: the forms SI1 to SI5 printed after the signature (from p. 650). Form SI1, the record of the training, also holds "
            "the plan and programme of the training (čl. 2 st. (2)): read it in the issue before saying what the programme asks for.",
            SOURCE + "Printed so and kept: the divisions are numbered I., II. and V.; čl. 20 numbers the items of its list (1) to (3) after an "
            "unnumbered opening sentence; čl. 11 st. (3) b) 'iz oblasti pedagogije dagogije "
            "i psihologije' (the Croatian edition of the issue has the same).",
            NONE,
        ],
    },
    "directors-primary": {
        "slug": "pravilnik-o-izboru-i-imenovanju-direktora-osnovne-skole", "title": "Pravilnik o izboru i imenovanju direktora osnovne škole",
        "issue": "10/21", "pages": (82, 87), "start": "Član 1.", "end": "Broj: 10-02-3939-1-03/21", "edges": (51, 297.5), "articles": 18,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 97 st. (3) and čl. 117 st. (2) tač. ac) "
            "of the Zakon o osnovnoj školi 3/18 (Broj: 10-02-3939-1-03/21, 8. 6. 2021), 10/21 of 5. 7. 2021, item 295, from p. 1117. Čl. 18: in "
            "force on the day it is made; it ended the rulebook of 2/08 and 1/12.",
            SOURCE + "The act has no divisions.",
            NONE,
        ],
    },
    "directors-secondary": {
        "slug": "pravilnik-o-izboru-imenovanju-i-razrjesenju-direktora-srednje-skole",
        "title": "Pravilnik o izboru, imenovanju i razrješenju direktora srednje škole",
        "issue": "10/21", "pages": (87, 93), "start": "Član 1.", "end": "Broj: 10-02-3940-1-03/21.", "edges": (51, 297.5), "articles": 18,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 140 st. (3) and čl. 173 st. (2) tač. aa) "
            "of the Zakon o srednjoj školi 9/17 (Broj: 10-02-3940-1-03/21., 8. 6. 2021), 10/21 of 5. 7. 2021, item 296, from p. 1122. Čl. 18: in "
            "force on the day it is made; it ended the rulebook of 2/08 and 1/12.",
            SOURCE + "The act has no divisions. Printed so and kept: čl. 11 e) 'Federacije Bosne i Hercegovine Bosne i Hercegovine'; čl. 14 "
            "'na radno u školi'; čl. 15 and 16 'važeg'.",
            NONE,
        ],
    },
    "supervision-primary": {
        "slug": "pravilnik-o-pedagosko-strucnom-nadzoru-u-osnovnoj-skoli", "title": "Pravilnik o pedagoško-stručnom nadzoru u osnovnoj školi",
        "issue": "20/24", "pages": (26, 29), "start": "Član 1.", "end": "Broj: 10-02-9641/24", "edges": (51, 297.5), "articles": 11,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 90 st. (6) and čl. 100 st. (8) of the "
            "Zakon o osnovnoj školi 3/18 (Broj: 10-02-9641/24, 23. 9. 2024), 20/24, item 939, from p. 1793. In force on 16. 10. 2024.",
            "Not entered: the two methodologies with their scoring lists printed after the signature (Obrazac 1, the head; Obrazac 2, the "
            "assistant head; čl. 7 st. (5)), PDF pages 31 to 34.",
            SOURCE,
            NONE,
        ],
    },
    "supervision-secondary": {
        "slug": "pravilnik-o-pedagosko-strucnom-nadzoru-u-srednjoj-skoli", "title": "Pravilnik o pedagoško-stručnom nadzoru u srednjoj školi",
        "issue": "20/24", "pages": (34, 37), "start": "Član 1.", "end": "Broj: 10-02-9643/24", "edges": (51, 297.5), "articles": 11,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 133 st. (6) of the Zakon o srednjoj "
            "školi 9/17 (Broj: 10-02-9643/24, 23. 9. 2024), 20/24, item 940, from p. 1801. In force on 16. 10. 2024; it replaced the rulebook for "
            "primary and secondary schools and pupils' homes of 10/05, 10/06, 11/11 and 9/18 (čl. 10).",
            "Not entered: the two methodologies with their scoring lists printed after the signature (Obrazac 1, the head of a school or "
            "pupils' home; Obrazac 2, the assistant head; čl. 7 st. (5)), PDF pages 39 to 42.",
            SOURCE + "The number of čl. 4 is printed in plain type. Printed so and kept: čl. 8 st. (3) 'direktor srednje srednje škole'.",
            NONE,
        ],
    },
    "assessment-primary": {
        "slug": "pravilnik-o-pracenju-vrednovanju-napredovanju-i-sticanju-strucnih-zvanja-u-osnovnoj-skoli",
        "title": "Pravilnik o praćenju, vrednovanju, napredovanju i sticanju stručnih zvanja nastavnika, stručnih saradnika i saradnika u "
                 "osnovnoj školi",
        "issue": "20/24", "pages": (42, 47), "start": "Član 1.", "end": "Broj: 10-02-9640/24", "edges": (51, 297.5), "articles": 17,
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 86 st. (3) of the Zakon o osnovnoj "
            "školi 3/18 (Broj: 10-02-9640/24, 23. 9. 2024), 20/24, item 941, from p. 1809. In force on 16. 10. 2024.",
            "Not entered: the methodologies for each profession with their scoring lists (the forms 'OŠ…a' and 'OŠ…b' of čl. 6) printed after "
            "the signature, PDF pages 49 to 101.",
            SOURCE,
            NONE,
        ],
    },
    "assessment-secondary": {
        "slug": "pravilnik-o-pracenju-vrednovanju-napredovanju-i-sticanju-strucnih-zvanja-u-srednjoj-skoli",
        "title": "Pravilnik o praćenju, vrednovanju, napredovanju i sticanju stručnih zvanja nastavnika, stručnih saradnika i saradnika u "
                 "srednjoj školi",
        "issue": "20/24", "pages": (101, 106), "start": "Član 1.", "end": "Broj:10-02-9642/24", "edges": (51, 297.5), "articles": 18,
        "odd": ["čl. 9 items ijklmnop", "čl. 10 items fghij"],
        "notes": [
            "Rulebook of the Ministry of Education, Science, Culture and Sport of the canton under čl. 130 st. (3) of the Zakon o srednjoj "
            "školi 9/17 (Broj: 10-02-9642/24, 23. 9. 2024), 20/24, item 942. In force on 16. 10. 2024; it replaced the rulebook for primary "
            "and secondary schools of 13/08 and 6/14 (čl. 17).",
            "Not entered: the methodologies for each profession with their scoring lists (the forms 'SŠ…a' and 'SŠ…b' of čl. 6) printed after "
            "the signature, PDF pages 108 to 154.",
            SOURCE + "Printed so and kept: čl. 3 numbers its last item '9. lj)'; čl. 9 st. (3) letters its items i) to p) and čl. 10 st. (3) "
            "f) to j); čl. 9 sets a paragraph number in the middle of two sentences, so '(4) … kroz' goes on in '(5) savjetodavno-instruktivni "
            "rad …' and '(7) … stručnih' in '(8) saradnika …' (the primary rulebook prints each as one paragraph): cite the printed numbers; "
            "čl. 12 has one paragraph, numbered (1); čl. 5 'rukovodeći organa'; čl. 11 st. (2) 'suradnik'.",
            NONE,
        ],
    },
}
