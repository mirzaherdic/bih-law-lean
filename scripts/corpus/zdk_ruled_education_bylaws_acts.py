"""The three acts zdk_ruled_education_bylaws.py ingests (MH-3206): where each is printed, its layout, its notes."""

# issue: fileId, date, SHA-256 of the Bosnian edition's PDF, masthead
ISSUES = {
    "2/11": (7233, "2011-02-18", "477c36992a22cac5b76c1bf790ebc30c27ef3d0f5d101d75ba69eef992bf840a",
             "Godina XVI Broj 2 ZENICA, petak, 18.02.2011."),
    "4/13": (7315, "2013-04-12", "24fdd0a57c80bd9624da6d9bbb92183d9da4cd8c6dd5566dc28a49cf16f575f7",
             "Godina XVIII - Broj 4 ZENICA, petak, 12.04.2013."),
    "4/18": (7455, "2018-03-28", "a2b4adfd9a6005bac44fd7d48f1f15e4538e038d891fd35662313e35f1e4190e",
             "Godina XXIII - Broj 4 ZENICA, srijeda, 28.03.2018.god."),
}

SOURCE = ("Source: the whole issue of Službene novine Zeničko-dobojskog kantona on zdk.ba (Bosnian edition, text layer), read by "
          "scripts/corpus/zdk_ruled_education_bylaws.py; the letters kept are those of the pages. Running heads, the enacting clause, the "
          "title and the signature are left out. Tables: one line per row, the cells parted by ' | '. ")
CHECK = ("Amendment check (2027-01-02, MH-3206): the gazette's yearly registers 2007 to 2025 (those of 2013 and 2014 have no text layer) and "
         "the text of the issues of 2010 to 30/26 on zdk.ba (each has a text layer but for some pages), searched for the act's name: "
         "no later act amends, replaces or repeals it.")

PRESCHOOL_PAGES = (83, 94)
PLAIN = (88, 95)   # pages of the preschool standards printed across the page
# the signature each act ends at, and the gazette's item number it stands under
ITEMS = {"Broj: 02- 38-6796/13": "109.", "Broj : 10-02-2963/18": "99.", "Broj: 10-38-32121/10": "62."}

ACTS = {
    "higher-standards": {
        "slug": "odluka-o-standardima-i-normativima-za-obavljanje-djelatnosti-visokog-obrazovanja",
        "title": "Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja na području Zeničko-dobojskog kantona",
        "issue": "4/13", "pages": (19, 27), "start": "DIO PRVI", "end": "Broj: 02- 38-6796/13", "edges": (42, 289), "articles": 39,
        "divided": ("viso-koškolskih", "prekre-tnica", "diplomama/kvalifika-cijama", "Zeničko-doboj-skog", "usta-nove,", "smje-rnica",
                    "unuta-rnje", "stepe-na", "sara-dnika", "nasta-vnim", "grupa-cijama", "visokoško-lske", "specifi-čnostima",
                    "predsta-vničkog", "admini-strativnog", "odgovara-jući", "inventa-rnim", "visoko-školska", "usta-nove",
                    "invali-dnih", "neo-phodnim", "pro-storom", "knjižničara/knji-žničara"), "notes": [
            "Issued by the Government of the canton on 25. 3. 2013 (104th session), Broj 02-38-6796/13, under čl. 148 of the Zakon o visokom "
            "obrazovanju 6/09, and published in 4/13 (item 109, pp. 170-178); in force on 13. 4. 2013, applied from the academic year 2013/2014. It "
            "replaced the standards of 7/06 (čl. 38).",
            "The law it rests on, 6/09, was replaced by the Zakon o visokom obrazovanju 12/22, whose čl. 151 gives the Government 12 months for "
            "new standards. Its čl. 158 st. (1) keeps the earlier implementing rules until those of čl. 150 are made and does not name čl. 151. No new "
            "standards and no repeal were found, and 2/24 still cites these, so they are taken as applied.",
            SOURCE + "As printed: no Poglavlje III (IV follows II); in the table of čl. 27 the row of consultations has no cell for laboratory "
            "assistants; čl. 14 st. (2) 'Rednib roj'.",
            CHECK,
        ],
    },
    "scientific-titles": {
        "slug": "pravilnik-o-minimalnim-uslovima-za-izbor-u-naucna-zvanja",
        "title": "Pravilnik o minimalnim uslovima za izbor u naučna zvanja",
        "issue": "4/18", "pages": (56, 63), "start": "Član 1.", "end": "Broj : 10-02-2963/18", "edges": (43, 289), "articles": 11,
        "divided": ("odgova-rajućoj", "kompe-tentnosti", "vrije-dnosti"),
        "edits": [   # a hyphen of an earlier line end left inside a line
            ("čl. 6", "odgovara- jućoj", "odgovarajućoj"), ("čl. 8", "naučno- istraživačkog", "naučno-istraživačkog"),
            ("čl. 9", "međunarod- nom", "međunarodnom"), ("čl. 10", "rezu-ltata", "rezultata"),
        ], "notes": [
            "Issued by the Minister of Education, Science, Culture and Sport of the canton on 7. 3. 2018, Broj 10-02-2963/18, under čl. 34 st. (2) of "
            "the Zakon o naučnoistraživačkoj djelatnosti 11/17 and čl. 12 st. (1) of the state framework law on science 43/09, and published in "
            "4/18 (item 99, pp. 379-386); in force on 28. 3. 2018. It governs scientific titles in research institutions, not the teaching titles of "
            "the law on higher education; the law it rests on is in force.",
            SOURCE + "In the table of čl. 7 the first two cells (group, its mark) stand only in the group's first row; the rows that continue a "
            "group on a new page begin with two empty cells. As printed: 'Rl0', 'Rll', 'Rl2' with the letter l for the digit 1 in the tables of "
            "čl. 9; 'R21 R22' without a plus sign; in st. (1) the sentence on scientific advisers is lettered c) under b) and the social "
            "sciences d); words run together ('sena', 'saradnikau', 'Pravilnikstupa', 'novinamaZeničko').",
            CHECK,
        ],
    },
    "preschool-standards": {
        "slug": "pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje",
        "title": "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
        "issue": "2/11", "pages": PRESCHOOL_PAGES, "start": "I UVODNE", "end": "Broj: 10-38-32121/10", "edges": (42, 289), "articles": 10,
        "divided": ("podru-čju", "pose-bnog", "osigu-rati", "zada-taka", "partne-rstva", "namje-štajem"), "tables": [[
            "Red. broj | OBLIK ORGANIZOVANJA | BROJ DJECE U ODGOJNOJ GRUPI",
            " |  | Optimalno | Minimalno | Maksimalno",
            "1. | JASLICE",
            " | Odgojna grupa dobi od 6 mjeseci do 1 godine | 10 | 8 | 12",
            " | Odgojna grupa dobi od 1 -2 godine | 12 | 10 | 16",
            " | Odgojna grupa dobi od 2 -3 godine | 16 | 13 | 21",
            " | Mješovita grupa | 10 | 8 | 14",
            "2. | VRTIĆ",
            " | 2.1. odgojna grupa uzrasta u četvrtoj godini | 18 | 16 | 24",
            " | 2.2. odgojna grupa uzrasta u petoj godini | 23 | 18 | 26",
            " | 2.4. mješovita odgojna grupa uzrasta od 3 godine do polaska u školu | 25 | 20 | 26",
            " | 2.5. odgojna grupa djece pred polazak u školu | 25 | 20 | 26",
            "3. | SPECIJALIZIRANI RAZVOJNI PROGRAMI",
            " | 3.1. odgojna grupa djece istog uzrasta | 14 | 12 | 18",
            " | 3.2. odgojna grupa djece različitog uzrasta | 12 | 10 | 16",
        ], [
            "Redni broj | VRSTA I OBLIK ORGANIZOVANJA | BROJ ODGAJATELJA I ZDRAVSTVENIH RADNIKA PO ODGOJNOJ GRUPI",
            " |  | Odgajatelj | Zdravstveni radnik",
            "1. | A) Odgojne grupe djece uzrasta od 6 mjeseci do 3 godine",
            " | 1.1.Odgojna grupa djece iste starosti ili mješovita grupa – cjelodnevni boravak (u trajanju od 8 – 11 sati) | 1 | 1",
            " | 1.2. Odgojna grupa djece istog ili mješovitog uzrasta – poludnevni boravak (u trajanju od 3 – 5 sati) | 1 | -",
            "2. | B) Odgojne grupe djece starije od 3 godine",
            " | 2.1. Odgojna grupa djece u cjelodnevnom boravku(u trajanju od 8 – 11 sati) | 2 | -",
            " | 2.2. Odgojna grupa djece u poludnevnom boravku (u trajanju od 3 – 5 sati) | 1 | -",
            " | 2.3. Grupa djece pred polazak u školu | 1 | -",
            "3. | C) Specijalizirani razvojni programi",
            " | 3.1.Programi čiji je rad organizovan na jednom mjestu u trajanju od 25 sati sedmično | 1 | -",
            " | 3.2. Programi koji se organizuju u više organizacionih jedinica u trajanju do 20 sati | 1 | -",
        ]],
        "edits": [
            ("čl. II", "Programska orijentacija\na) ",
             "Programska orijentacija\fa) "),
            ("čl. III", "Stručna biblioteka: Literatura:\f- ped",
             "Stručna biblioteka:\fLiteratura:\n- ped"),
            ("čl. III", "3 godine/ Mlađa jaslička grupa:\f",
             "3 godine/\fMlađa jaslička grupa:\n"),
            ("čl. III", "Starija jaslička grupa:\f",
             "Starija jaslička grupa:\n"),
            ("čl. III", "Dječiji vrtići\f",
             "Dječiji vrtići\n"),
            ("čl. III", "Sredstva za igru i slobodne aktivnosti:\f",
             "Sredstva za igru i slobodne aktivnosti:\n"),
            ("čl. IV", "istom vrstom teškoće u razvoju dob: najviše: broj djece:\n-1 do 2 godine „ 3 djeteta\n-2 do 4 godine „ 5 djece\n-4 do 6 godina „ 6 djece",
             "istom vrstom teškoće u razvoju\ndob: | najviše: | broj djece:\n-1 do 2 godine | „ | 3 djeteta\n-2 do 4 godine | „ | 5 djece\n-4 do 6 godina | „ | 6 djece"),
            ("čl. IV", "problema u razvoju\fdob: najviše: broj djece:\n-1 do 2 godine „ 2 djeteta\n-2 do 5 godina „ 3 djeteta",
             "problema u razvoju\ndob: | najviše: | broj djece:\n-1 do 2 godine | „ | 2 djeteta\n-2 do 5 godina | „ | 3 djeteta"),
            ("čl. VI", "10 odgojnih grupa pedagog,pedagog-psiholog, socijalni pedagog | 0,5",
             "10 odgojnih grupa | pedagog,pedagog-psiholog, socijalni pedagog | 0,5"),
            ("čl. VI", "20 odgojnih grupa pedagog,pedagog-psiholog, socijalni pedagog | 1",
             "20 odgojnih grupa | pedagog,pedagog-psiholog, socijalni pedagog | 1"),
            ("čl. VI", "20 odgojnih grupa pedagog,pedagog-psiholog,socijalni pedagog(po grupi)",
             "20 odgojnih grupa | pedagog,pedagog-psiholog,socijalni pedagog(po grupi)"),
            ("čl. VI", "grupu psiholog",
             "grupu | psiholog"),
            ("čl. VI", "grupu ljekar",
             "grupu | ljekar"),
            ("čl. VI", "grupu stomatolog",
             "grupu | stomatolog"),
            ("čl. VI", "grupu logoped",
             "grupu | logoped"),
            ("čl. VI", "grupu defektolog | 0,03 Stručni",
             "grupu | defektolog | 0,03\fStručni"),
            ("čl. VII", "(direktor)\f",
             "(direktor)\n"),
            ("čl. VII", "(koordinator)\f",
             "(koordinator)\n"),
            ("čl. VII", "Poslovi vozača od 500 do 1000 djece | 1 uposlenik od 1000",
             "Poslovi vozača\nod 500 do 1000 djece | 1 uposlenik\nod 1000"),
            ("čl. VII", "distribucije hrane u predškolskoj ustanovi do 100 djece 1 kuharica 1 pomoćna kuharica na svakih",
             "distribucije hrane\nu predškolskoj ustanovi do 100 djece | 1 kuharica | 1 pomoćna kuharica\nna svakih"),
            ("čl. VII", "Poslovi spremačice: Pored",
             "Poslovi spremačice:\nPored"),
            ("čl. VII", "didaktičkih sredstava. na 300 m² | 1 spremačica U sredinama",
             "didaktičkih sredstava.\nna 300 m² | 1 spremačica\nU sredinama"),
            ("čl. VIII", "Poslovi zdravstvenog djelatnika u okviru radne sedmice Broj sati",
             "Poslovi zdravstvenog djelatnika u okviru radne sedmice | Broj sati"),
            ("čl. VIII", "Poslovi odgajatelja u okviru radne sedmice Broj sati",
             "Poslovi odgajatelja u okviru radne sedmice | Broj sati"),
            ("čl. VIII", "Poslovi stručnog saradnika (psihologa,) Broj sati",
             "Poslovi stručnog saradnika (psihologa,) | Broj sati"),
            ("čl. VIII", "Poslovi stručnog saradnika (defektologa) Broj sati",
             "Poslovi stručnog saradnika (defektologa) | Broj sati"),
            ("čl. VIII", "Poslovi direktora Broj sati",
             "Poslovi direktora | Broj sati"),
            ("čl. VIII", "Poslovi koordinatora Broj sati",
             "Poslovi koordinatora | Broj sati"),
            ("čl. VIII", "Poslovi administrativno – finansijskog uposlenika Broj sati",
             "Poslovi administrativno – finansijskog uposlenika | Broj sati"),
            ("čl. VIII", "Broj sati Neposredan odgojno – obrazovni rad s djecom | 30 Ostali",
             "Broj sati\nNeposredan odgojno – obrazovni rad s djecom | 30\nOstali"),
            ("čl. VIII", "programa Broj sati Programi sa: (3) (4) Neposredni odgojno obrazovni rad 15 | 20 Ostali radni zadaci Pripreme za",
             "programa | Broj sati\nProgrami sa: | (3) | (4)\nNeposredni odgojno obrazovni rad | 15 | 20\nOstali radni zadaci\nPripreme za"),
            ("čl. VIII", "s roditeljima 3 | 3",
             "s roditeljima | 3 | 3"),
            ("čl. VIII", "i analiza 0,5 | 0,7",
             "i analiza | 0,5 | 0,7"),
            ("čl. VIII", "usavršavanje 1,0 | 1,3",
             "usavršavanje | 1,0 | 1,3"),
            ("čl. VIII", "poslovi 0,5 | 1\n",
             "poslovi | 0,5 | 1\n"),
            ("čl. VIII", "Ukupno: 20 | 26",
             "Ukupno: | 20 | 26"),
            ("čl. VIII", "socijalnog pedagoga) Broj sati\n",
             "socijalnog pedagoga) | Broj sati\n"),
            ("čl. VIII", "institucijama, kao | 1 ostali poslovi po nalogu direktora ustanove.",
             "institucijama, kao ostali poslovi po nalogu direktora ustanove. | 1"),
            ("čl. X", "pedagoške standarde i\fnormative", "pedagoške standarde i normative"),
        ],
        "notes": [
            "Issued by the Ministry of Education, Science, Culture and Sport of the canton on 31. 12. 2010, Broj 10-38-32121/10, under čl. 52 of the "
            "framework law on preschool education (Službeni glasnik BiH 88/07) and čl. 28 and 56 of the Zakon o predškolskom odgoju i obrazovanju "
            "7/10, and published in 2/11 (item 62, pp. 132-143); in force on 19. 2. 2011. They replaced the standards of 5/98.",
            "The law 7/10 was replaced by the Zakon o predškolskom odgoju i obrazovanju 12/26, whose čl. 83 st. (3) keeps the existing rules until "
            "the new ones are made (12 months, st. (2)). No new standards were found to 30/26, and 6/26 still cites these, so they still apply.",
            "The act has ten chapters and no articles: each chapter is the entry 'čl. I' to 'čl. X'; the titles and numbers inside a chapter "
            "(1.1., 1.2., 6.1., 7.1.) are paragraphs, as printed: chapters II and III number their sections from 1.1. again.",
            SOURCE + "Cells of the two ruled tables (čl. IV, V) that hold several rows are set out row by row, by the height of the "
            "figures on the page; in čl. VI to VIII the figure at the end of a row stands after ' | '. As printed: no row 2.3. in čl. IV; the "
            "director's list ends with 'ostali poslovi.' without a figure; 'u učunju i učešču'.",
            CHECK,
        ],
    },
}
