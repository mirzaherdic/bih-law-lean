"""Issues and acts that usk_education_bylaws.py reads (MH-3210)."""
import usk_education as usk

NEW = usk.WRONG_CODE_POINTS_4_21          # the issues of 2019 to 2021
# the issue of 2005: a Central European font read as Windows-1252
OLD = ("èæðÈÆÐ", "čćđČĆĐ")

# a line of another act's signature, printed twice within čl. 2 of 21/21
STAMP = "Po ovlaštenju premijera Kantona ministar Ministarstva za građenje, prostorno uređenje i zaštitu okoliša Adnan Alagić, dipl.ing.građ."

# number: archive id, file, SHA-256, day and the masthead's words
ISSUES = {
    "7/05": {"id": 247, "file": "sl_glasnik_2005/sl_gl_7.pdf", "date": "2005-05-09", "masthead": "Godina IX - Broj 7, 9. maj 2005.", "translate": OLD,
             "sha256": "536563af017d87732d10db3c887e8374ca621cacc6374a26b4ba638dd9164fc0"},
    "6/09": {"id": 165, "file": "sl_glasnik_2009/br_6_2009.pdf", "date": "2009-05-06", "masthead": "Godina XIII - Broj 6, 6. maja 2009.",
             "sha256": "9e1cc8f36adc25aaf7e60fdafe6a26dde3c4e719daab1696a347c1ff3517a98f"},
    "15/09": {"id": 174, "file": "sl_glasnik_2009/br_15_2009.pdf", "date": "2009-09-15", "masthead": "Godina XIII - Broj 15; running header '15. septembra 2009.'",
              "sha256": "5c8e6045b0e8cb0840b618777940ca83c898b07afdee32e3c3c727ca6021930e"},
    "7/19": {"id": 466, "file": "5ca745632eaa2_7.pdf", "date": "2019-04-05", "masthead": "Petak , 5. april 2019. … Godina XXIII - Broj 7", "translate": NEW,
             "sha256": "938074286f1764ebbcd7b52aa7087148f205f7e08e8b4ae57a593faf3d9bf300"},
    "16/20": {"id": 510, "file": "5efae161eaf98_16.pdf", "date": "2020-06-29", "masthead": "Ponedjeljak, 29. juni 2020. … Godina XXIV - Broj 16", "translate": NEW,
              "sha256": "3bc7070b582406aa51064d9973a401f5003c19d13bdac50442f49399602e7549"},
    "13/21": {"id": 540, "file": "609a60043e77f_13.pdf", "date": "2021-05-11", "masthead": "Utorak, 11. maj 2021. … Godina XXV - Broj 13", "translate": NEW,
              "sha256": "334e72972decd7ae98f5679e85eb0a1ad8144efd3477492c48572a2f08a39c37"},
    "18/21": {"id": 545, "file": "60daf7ac4a408_18.pdf", "date": "2021-06-28", "masthead": "Ponedjeljak, 28. juni 2021. … Godina XXV - Broj 18", "translate": NEW,
              "sha256": "a8d8eb4d479ec56e7363c34fa2dee782d63c5096aa2d916147b7ef5eb5513bfc"},
    "20/21": {"id": 547, "file": "60e42f0987959_20.pdf", "date": "2021-07-06", "masthead": "Utorak, 6. juli 2021. … Godina XXV - Broj 20", "translate": NEW,
              "sha256": "18d5bf572e86bfcc81d7a4b602fc179b0368d60526b00e511ec3397c8a011ddd"},
    "21/21": {"id": 548, "file": "60f94801a774c_21.pdf", "date": "2021-07-22", "masthead": "Četvrtak, 22. juli 2021. … Godina XXV - Broj 21", "translate": NEW,
              "sha256": "6703ba108620c4c27d19646984107ed4c62ae3bab4d8d24a5ffc7d423e677923"},
    "31/21": {"id": 558, "file": "61979503ac9be_31.pdf", "date": "2021-11-19", "masthead": "Petak, 19. novembar 2021. … Godina XXV - Broj 31", "translate": NEW,
              "sha256": "e9bbf837d50544ea47c6181fed659c2134179d4195df9aeb514d0aad8fe31898"},
    "21/22": {"id": 585, "file": "62d16752395c1_21.pdf", "date": "2022-07-15", "masthead": "Petak, 15. jula 2022. … Godina XXVI – Broj 21",
              "sha256": "2b379278c382ceb8df882d4c300a2703a98ea1ab6426c266f3b5987a04cc8bed"},
    "25/22": {"id": 589, "file": "6307f631ece70_25.pdf", "date": "2022-08-25", "masthead": "Četvrtak, 25. augusta 2022. … Godina XXVI – Broj 25",
              "sha256": "26f4c57b5d24237beafc68284b3904063904aa32f257ec7e6654c781f0b9d8df"},
    "33/22": {"id": 604, "file": "6383d500bafc2_33.pdf", "date": "2022-11-18", "masthead": "Petak, 18. novembra 2022. … Godina XXVI – Broj 33",
              "sha256": "51504b67d38bce5487fcaad0674f07a69dd915aa832be51c15e100c998bc324f"},
    "12/23": {"id": 620, "file": "64ac08ed587da_12.pdf", "date": "2023-07-10", "masthead": "Ponedjeljak, 10. jula 2023. … Godina XXVII – Broj 12",
              "sha256": "77be73cb61fe5c6ed42eaa3e758a69ade1bdeaa04562a5a1ace6e444caac70b2"},
    "21/24": {"id": 659, "file": "66b2827ef23b8_21.pdf", "date": "2024-08-06", "masthead": "Utorak, 6. augusta 2024. … Godina XXVIII – Broj 21",
              "sha256": "ec51f35a6e9abc19b0a20737f22a4e2b5582712158b9218c97595419d4bd6aa2"},
    "7/25": {"id": 686, "file": "67ed7e832916f_07.pdf", "date": "2025-04-02", "masthead": "Srijeda, 2. aprila 2025. … Godina XXIX – Broj 7",
             "sha256": "d8c4c440dba49c2eb4864e0bc57158d2fefbfb325ef3b91fba59c2db4c1f3bfe"},
    "13/25": {"id": 692, "file": "6834d008a5377_13.pdf", "date": "2025-05-26", "masthead": "26. maj 2025. … Broj 13",
              "sha256": "59b70cc63a807169e1f38b61c96176ecb7b8071789a60584ad47ae5b9152441b"},
    "19/26": {"id": 729, "file": "6a6fd4c4a6b45_19.pdf", "date": "2026-07-31", "masthead": "Petak, 31. jula 2026. … Godina XXX – Broj 19",
              "sha256": "be841d991108d4b1168621e9d7f150d3eb98d3dc477e5f1a7c8237c75ddd0551"},
    "29/26": {"id": 739, "file": "6b2e9cf620fd9_29.pdf", "date": "2026-12-23", "masthead": "Srijeda, 23. decembra 2026. … Godina XXX – Broj 29",
              "sha256": "890d2252d4fb493653176e9ce6bf4378e34ccc68b139ab3fb49420d060a99113"},
}

# the tables of 21/22, one row to a line
STANDARDS_ROWS = (
    ("oblast Broj studenata po studijskim linijama I godinu studija I ciklus II ciklus Oblast medicinskih, tehničkih, prirodno-matematičkih i biotehničkih nauka 15-60 7 Oblast društvenih nauka 20-60 7 Oblast humanističkih nauka 15-40 7 Oblast umjetnosti 15-30 5",
     "oblast Broj studenata po studijskim linijama I godinu studija I ciklus II ciklus\nOblast medicinskih, tehničkih, prirodno-matematičkih i biotehničkih nauka 15-60 7\nOblast društvenih nauka 20-60 7\nOblast humanističkih nauka 15-40 7\nOblast umjetnosti 15-30 5"),
    ("nastavnoj grupi I Auditorne", "nastavnoj grupi\nI Auditorne"), ("seminarske vježbe 25 II\na)", "seminarske vježbe 25\nII\na)"),
    ("glavnog predmeta 10 IV\n", "glavnog predmeta 10\nIV\n"), ("metodike nastave 5 V a)", "metodike nastave 5\nV\na)"),
    ("preko nastavne norme uz naznaku nastavnih predmeta iz kojih član akademskog osoblja realizuje nastavu.\nRješenje",
     "preko nastavne norme uz naznaku nastavnih predmeta iz kojih član akademskog osoblja realizuje nastavu. Rješenje"),
    ("6 10 - 4 Naučno", "6 10 -\n4 Naučno"), ("5. NNV,\nkomisije", "5. NNV, komisije"),
    ("po jednom radniku Organizacione", "po jednom radniku\nOrganizacione"), ("umjetnosti 450 m2 Organizacione", "umjetnosti 450 m2\nOrganizacione"),
    ("600 m2 Ostale", "600 m2\nOstale"), ("Referent-evidentičar Do 300 studenata 1 - 301", "Referent-evidentičar\nDo 300 studenata 1 -\n301"),
    ("700 studenata 1 1 701", "700 studenata 1 1\n701"), ("1200 studenata 1 2 Preko", "1200 studenata 1 2\nPreko"),
    ("(VŠ ili SSS) Do 1000 korisnika 1 - Od", "(VŠ ili SSS)\nDo 1000 korisnika 1 -\nOd"), ("2000 korisnika 1 1 Preko", "2000 korisnika 1 1\nPreko"),
)

ACTS = {
    "pravilnik-o-pracenju-napredovanju-i-ocjenjivanju-znanja-ucenika-osnovne-i-srednje-skole": {
        "title": "Pravilnik o praćenju, napredovanju i ocjenjivanju znanja učenika osnovne i srednje škole",
        "issue": "7/05", "item": "572.", "expected": 31,
        "divided": "samopro-cjenu",
        "relines": ((" mogućnosti Uspjeh učenika", " mogućnosti\nUspjeh učenika"), ("- član Predsjednik ispitne", "- član\nPredsjednik ispitne")), "by_position": True},
    "pravilnik-o-ocjenjivanju-ucenika-srednjih-strucnih-i-tehnickih-skola-po-modularnim-nastavnim-planovima-i-programima": {
        "title": "Pravilnik o ocjenjivanju učenika/ca srednjih stručnih i tehničkih škola koje rade po modularnim nastavnim planovima i programima",
        "issue": "6/09", "item": "159.", "expected": 24, "hanging": True, "titles": ("Ocjenjivanje modula",),
        "joins": (("modula Nastavnik/ca je obavezan/na da", "modula\nNastavnik/ca je obavezan/na da"), ("karakter i 2. traje", "karakter i\n2. traje"),
                  ("stava 2.\n1. ovog", "stava\n2. 1. ovog"), ("odboru. izrečena", "odboru.\nizrečena")),
        "relines": (("učenik/ ca ako", "učenik/ca ako"), ("učenika/ ce imaju", "učenika/ce imaju"), ("učeniku/ ci utvrđuju", "učeniku/ci utvrđuju"))},
    "pravilnik-o-sadrzaju-i-nacinu-polaganja-mature-u-srednjim-tehnickim-i-srodnim-skolama-i-zavrsnog-ispita-u-srednjim-strucnim-skolama": {
        "title": "Pravilnik o sadržaju i načinu polaganja mature u srednjim tehničkim i srodnim školama i završnog ispita u srednjim stručnim školama (tradicionalni i modularni program)",
        "issue": "16/20", "item": "566.", "expected": 51,
        "breaks": ("(Organizacija ispita za polaganje",),
        "relines": (("40 bodova d)", "40 bodova\nd)"), ("20 bodova UKUPNO", "20 bodova\nUKUPNO"), ("10 bodova Ukupno", "10 bodova\nUkupno"),
                    ("5 bodova d)", "5 bodova\nd)"), ("5 bodova Ukupno", "5 bodova\nUkupno"))},
    "pravilnik-o-sadrzaju-i-nacinu-polaganja-mature-u-gimnaziji": {
        "title": "Pravilnik o sadržaju i načinu polaganja mature u gimnaziji",
        "issue": "16/20", "item": "567.", "expected": 32},
    "pravilnik-o-vodjenju-evidencije-o-neprihvatljivim-oblicima-ponasanja-i-zastiti-ucenika": {
        "title": "Pravilnik o vođenju evidencije o neprihvatljivim oblicima ponašanja i zaštiti učenika",
        "issue": "13/21", "item": "424.", "expected": 13,
        "relines": (("51. i 52.\nZakona", "51. i 52. Zakona"), ("Prilogu\n2. koji", "Prilogu 2. koji")), "annexes": "behaviour_annexes"},
    "pravilnik-o-nacinu-i-obliku-provodjenja-odgojno-obrazovne-podrske-i-strucnog-tretmana": {
        "title": "Pravilnik o načinu i obliku provođenja odgojno obrazovne podrške i stručnog tretmana",
        "issue": "20/21", "item": "615.", "expected": 37,
        "relines": (("odgojno\n- obrazovni rad", "odgojno - obrazovni rad"),)},
    "pravilnik-o-procjeni-pracenju-i-upucivanju-djece-s-teskocama-ili-invaliditetom": {
        "title": "Pravilnik o procjeni, praćenju i upućivanju djece s teškoćama ili invaliditetom",
        "issue": "13/25", "item": "706.", "expected": 32,
        "relines": (("stava (1) i\n(2) ovoga", "stava (1) i (2) ovoga"),
                    ("su: a. defektolog/edukator-rehabilitator, b. logoped, c. psiholog, d. socijalni", "su:\na. defektolog/edukator-rehabilitator,\nb. logoped,\nc. psiholog,\nd. socijalni"),
                    ("8396/ file/PRIRU%C4%8CNIK%20ZA%20IZ\nRADU,%20PRA%C4%86ENJE%20I%\n20EVALUACIJU%20LI%C4%8CNO%\n20USMJERENOG%20PLANA%20POD\nR%C5%A0KE",
                     "8396/file/PRIRU%C4%8CNIK%20ZA%20IZRADU,%20PRA%C4%86ENJE%20I%20EVALUACIJU%20LI%C4%8CNO%20USMJERENOG%20PLANA%20PODR%C5%A0KE"),)},
    "pravilnik-o-organizovanju-i-izvodjenju-prakticne-nastave-u-skolama-srednjeg-strucnog-obrazovanja-i-kod-poslovnih-subjekata": {
        "title": "Pravilnik o organizovanju i izvođenju praktične nastave u školama srednjeg stručnog obrazovanja i kod poslovnih subjekata",
        "issue": "18/21", "item": "519.", "expected": 40,
        "patterns": (("\uf0b7", "•"),), "drop": ("M i n i s t a r",),
        "relines": ((" • u drugoj", "\n• u drugoj"), (" • u ostalim", "\n• u ostalim"), ("obaveza.\nUkoliko", "obaveza. Ukoliko"))},
    "pravilnik-o-izvodjenju-ferijalne-prakse-ucenika-srednjih-skola-kod-poslovnih-subjekata": {
        "title": "Pravilnik o izvođenju ferijalne prakse učenika srednjih škola kod poslovnih subjekata",
        "issue": "21/21", "item": "747.", "expected": 18,
        "drop": (STAMP, STAMP), "fixes": (("\n4) Poslovni subjekt svoju", "\n(4) Poslovni subjekt svoju"),)},
    "pravilnik-o-odobravanju-radnih-sveski-dnevnika-rada-i-radnih-listova-i-nastavnih-sredstava-za-osnovne-i-srednje-skole": {
        "title": "Pravilnik o odobravanju radnih sveski, dnevnika rada i radnih listova i nastavnih sredstava za osnovne i srednje škole",
        "issue": "15/09", "item": "356.", "expected": 25,
        "patterns": ((r"^\(l\)", "(1)"), (r"\bstava l\.", "stava 1."), (r"\blzdavač", "Izdavač"), (r"\blzdavanj", "Izdavanj"))},
    "standardi-i-kriteriji-za-strucnu-procjenu-rukopisa-radne-sveske-dnevnika-rada-i-radnih-listova": {
        "title": "Standardi i kriteriji za stručnu procjenu rukopisa radne sveske, dnevnika rada i radnih listova za osnovne i srednje škole",
        "issue": "15/09", "item": "357.", "expected": 3, "ids": ("I", "II", "III"), "start": "(l) Recenzent treba stručno ocijeniti", "end": r"^358\.", "split": "chapters",
        "patterns": ((r"^\(l\)", "(1)"),), "divided": "tehno-loškog",
        "relines": tuple((f" {w}", f"\n{w}") for w in ("U ovom dijelu recenzent treba ukazati", "Ocjenjivač je dužan utvrditi", "Rukopis koji se usvoji", "Budući da se etički"))
                   + (("rukopisa U ovom", "rukopisa\nU ovom"),)},
    "kriteriji-za-finansiranje-osnovnih-skola": {
        "title": "Kriteriji za finansiranje osnovnih škola na području Unsko-sanskog kantona",
        "issue": "31/21", "item": "1177.", "expected": 32,
        "relines": ((".\nCijena za materijalne", ". Cijena za materijalne"),)},
    "kriteriji-za-finansiranje-srednjih-skola": {
        "title": "Kriteriji za finansiranje srednjih škola na području Unsko-sanskog kantona",
        "issue": "31/21", "item": "1178.", "expected": 31,
        "relines": (("škole\n- 1 izvršilac", "škole - 1 izvršilac"),)},
    "standardi-i-normativi-za-obavljanje-djelatnosti-visokog-obrazovanja": {
        "title": "Standardi i normativi za obavljanje djelatnosti visokog obrazovanja na području Unsko-sanskog kantona",
        "issue": "21/22", "item": "1026.", "expected": 42, "relines": STANDARDS_ROWS,
        "amendments": {"33/22": "1376.", "12/23": "584.", "21/24": "942."}},
    "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa",
        "issue": "7/25", "item": "419.", "expected": 42,
        "breaks": ("Modeli (re)akreditacije na području", "Postupak (re)akreditacije obuhvata", "Komisija stručnjaka za institucionalnu",
                   "Komisija za institucionalnu", "Komisija za (re)akreditaciju studijskog", "Agencija, na osnovu izvještaja"),
        "divided": "visokošk-olske",
        "relines": ((".\nStudijski program je fleksibilan", ". Studijski program je fleksibilan"), (".\nU slučaju razlika", ". U slučaju razlika"),
                    ("člana 44.\nZakona", "člana 44. Zakona"))},
    "pravilnik-o-postupku-osnivanja-visokoskolskih-ustanova-i-vodjenju-registra": {
        "title": "Pravilnik o postupku osnivanja visokoškolskih ustanova i vođenju registra visokoškolskih ustanova i studijskih programa u Unsko-sanskom kantonu",
        "issue": "19/26", "item": "888.", "expected": 51,
        "relines": (("člana 16.\nPravilnika", "člana 16. Pravilnika"), ("članom\n57. Zakona", "članom 57. Zakona"),
                    ("obrazovanja\n- licenca", "obrazovanja - licenca"), ("programa\n(ECTS);", "programa (ECTS);"))},
    "pravilnik-o-koristenju-akademskih-titula-i-sticanju-naucnih-i-strucnih-zvanja": {
        "title": "Pravilnik o korištenju akademskih titula i sticanju naučnih i stručnih zvanja na visokoškolskim ustanovama u Unsko-sanskom kantonu",
        "issue": "7/19", "item": "239.", "expected": 13,
        "breaks": ("(Sticanje prava na akademsku titulu",), "amendments": {"29/26": "1576."}},
    "pravilnik-o-vodjenju-baze-podataka-o-obrazovanju-odraslih": {
        "title": "Pravilnik o vođenju baze podataka o obrazovanju odraslih", "issue": "25/22", "item": "1084.", "expected": 8},
    "pravilnik-o-evidenciji-o-odrzanoj-nastavi-i-provodjenju-ispita-u-obrazovanju-odraslih": {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencije o održanoj nastavi, organizaciji i trajanju nastave, provođenju ispita u obrazovanju odraslih",
        "issue": "25/22", "item": "1085.", "expected": 12},
    "pravilnik-o-uslovima-i-nacinu-obuke-odraslih-u-cilju-odgovora-na-hitne-potrebe-trzista-rada": {
        "title": "Pravilnik o uslovima i načinu obuke odraslih u cilju odgovora na hitne potrebe tržišta rada", "issue": "25/22", "item": "1086.", "expected": 11},
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-poslodavaca-kod-kojih-se-obavlja-praktican-rad": {
        "title": "Pravilnik o sadržaju i načinu vođenja registra poslodavaca kod kojih se obavlja praktičan rad", "issue": "25/22", "item": "1087.", "expected": 14},
    "pravilnik-o-standardima-i-normativima-za-osnivanje-organizatora-obrazovanja-odraslih": {
        "title": "Pravilnik o standardima i normativima, te postupak utvrđivanja ispunjenosti uslova za osnivanje organizatora obrazovanja odraslih",
        "issue": "25/22", "item": "1088.", "expected": 37},
    "pravilnik-o-registru-organizatora-obrazovanja-odraslih": {
        "title": "Pravilnik o Registru organizatora obrazovanja odraslih", "issue": "25/22", "item": "1089.", "expected": 14},
    "pravilnik-o-andragoskoj-dokumentaciji-i-evidenciji-i-izdavanju-javnih-isprava": {
        "title": "Pravilnik o sadržaju, oblicima i načinu vođenja i čuvanja andragoške dokumentacije i evidencije i izdavanju javnih isprava",
        "issue": "25/22", "item": "1090.", "expected": 34,
        "divided": "obrazo-vanja", "relines": (("od 1.\n1. 2023. godine", "od 1. 1. 2023. godine"),)},
    "pravilnik-o-provjeri-ispunjenosti-uslova-za-rad-i-realizaciju-novih-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o procesu i načinu provjere ispunjenosti uslova za rad i realizaciju novih programa obrazovanja odraslih",
        "issue": "25/22", "item": "1091.", "expected": 9},
    "pravilnik-o-formi-i-sadrzaju-javnih-isprava-u-obrazovanju-odraslih": {
        "title": "Pravilnik o formi i sadržaju javnih isprava u obrazovanju odraslih", "issue": "25/22", "item": "1092.", "expected": 18,
        "patterns": (("ј", "j"),),
        "relines": (("UNSKO-SANSKI\nKANTON", "UNSKO-SANSKI KANTON"), ("UNSKO-\nSANSKI KANTON", "UNSKO-SANSKI KANTON"),
                    ("tj.\nRazredna", "tj. Razredna"), ("IO-\n8.", "IO-8."), ("zaštita\n- hemijska", "zaštita - hemijska"))},
}
