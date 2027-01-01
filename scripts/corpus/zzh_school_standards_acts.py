"""The three acts zzh_school_standards.py ingests (MH-3187): where each is printed, what was read on its pages, its notes."""

# First parts of the compounds the acts divide at a line end ('odgojno-' / 'obrazovni'); no other word is divided there.
HYPHENS = ("odgojno-", "govorno-", "edukacijsko-", "tjelesno-", "wc-", "brdsko-", "znanstveno-")

ARCHIVE = "https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx"
MINISTRY = "https://mozkszzh.gov.ba/wp-content/uploads/2023/10/"
SOURCE = ("Source: the whole issue from the Assembly's archive of the gazette (skupstina-zzh.ba), open to guests for issues older than 365 "
          "days; text layer, read by zzh_gazette.rows and assembled by scripts/corpus/zzh_school_standards.py; the words compared "
          "with a second reading of the same pages (pypdf). Header, enacting clause and signature are left out. ")
CHECK = ("Amendment check (2027-01-01, MH-3187): the text of the gazette's issues of 2009 to 2025 in the archive, searched for the "
         "act's name, and the yearly indexes to 2020: no later act changes, replaces or repeals it. Issues of 2026 need a "
         "subscription and were not read. ")
APPLIES = ("Whether it still applies: it rests on the school laws of 6/04, replaced by the laws of 20/17, whose transitional articles ({0}) "
           "keep earlier by-laws in use until new ones are made, unless contrary to the law. ")
KI = ("Annex: one paragraph per row, 'standard | coefficient'; words divided at a line end in the table are joined. The annex is not "
      "printed in 15/08, which only refers to it. ")

ACTS = {
    "primary": {
        "slug": "pedagoski-standard-osnovnoskolskog-sustava-odgoja-i-obrazovanja",
        "title": "Pedagoški standard osnovnoškolskog sustava odgoja i obrazovanja",
        "issue": "1/09", "date": "2009-01-21", "archive": (2009, 1), "file": "nn-zzh-1-2009.pdf",
        "sha256": "aa88542ca38dfe025f1669c5de26189f02fe72bfc30a744e01fabf912f2cb829",
        "masthead": "GODIŠTE XIV, BROJ 1., ŠIROKI BRIJEG, 21. SIJEČNJA 2009.",
        "start": (2, 1), "title_end": "ODGOJA I OBRAZOVANJA", "signature": "Broj:01-1817/08-2",
        "annex_end": "s ovim Standardom 2017. godine", "articles": 51,
        "breaks": ("Oprema na razini učionice:",),
        "sections": ("Razredni odjel s posebnim programom", "Higijensko – tehnički zahtjevi", "Vježbaonice"),
        "urls": [ARCHIVE, MINISTRY + "Pedagoski-standard-osnovnoskolskog-sustava-odgoja-i-obrazovanja.pdf"],
        "notes": [
            ("The Standard the Government of Županija Zapadnohercegovačka adopted at its 58th session on 14. "
             "1. 2009 under čl. 6 of the primary school law then in force (6/04, 8/04, 8/08) and published in "
             "1/09 of 21. 1. 2009 (item 2, pp. 2–16; signed 'Broj:01-1817/08-2'). It put the Standard of the "
             "same name of 15/08 (31. 10. 2008, item 531, 50 articles) out of force (čl. 50) and differs from "
             "it in: čl. 6 st. (1) nine classes, I to IX (15/08: eight); čl. 33 st. (6) 'radna površina od 30 "
             "m²' for 'radni prostor'; the new čl. 50; the annex."),
            ("In force on the eighth day after publication (29. 1. 2009), with later dates for some provisions"
             " (čl. 51): čl. 20 and 29 on 1. 1. 2011; čl. 11 st. 7 and čl. 14 st. 2 and 3 on 1. 1. 2013; čl. 6"
             " st. 4 on 1. 1. 2015; čl. 3 st. 2, čl. 6 st. 3 and čl. 21 to 26 on 1. 1. 2017."),
            APPLIES.format("čl. 103 st. 3") + ("Čl. 103 st. 2 of the law orders the Government to adopt a new standard within six months; none "
             "was found. The Ministry posts this text of 1/09 among its by-laws (a copy traced to outlines, "
             "title 'narodne novine 01-09.pdf', not read word for word)."),
            SOURCE + ("Page 16 is set in the order of the page, not of the file. Three titles printed in plain type "
             "instead of italics are sections ('Razredni odjel s posebnim programom', 'Higijensko – tehnički "
             "zahtjevi', 'Vježbaonice'), and so is the number of čl. 37 an article's. Line-end hyphens are all"
             " kept: they are the hyphens of compounds."),
            KI + ("Printed so and kept: in the annex 'Ki = 0*' for the coefficient 4 (the secondary standard has "
             "'Ki = 4'); čl. 11 st. (6) and čl. 30 st. (5) without a full stop; čl. 22 '4.0 PROSTORI'; čl. 29 "
             "st. (3) 'teorije glazbe povijesti glazbe'; čl. 50 'Zapadnohercgovačke'."),
            CHECK,
        ],
    },
    "secondary": {
        "slug": "pedagoski-standard-srednjoskolskog-sustava-odgoja-i-obrazovanja",
        "title": "Pedagoški standard srednjoškolskog sustava odgoja i obrazovanja",
        "issue": "1/09", "date": "2009-01-21", "archive": (2009, 1), "file": "nn-zzh-1-2009.pdf",
        "sha256": "aa88542ca38dfe025f1669c5de26189f02fe72bfc30a744e01fabf912f2cb829",
        "masthead": "GODIŠTE XIV, BROJ 1., ŠIROKI BRIJEG, 21. SIJEČNJA 2009.",
        "start": (17, 0), "title_end": "ODGOJA I OBRAZOVANJA", "signature": "Broj: 01-14/09-58",
        "annex_end": "za usklađivanje je 2015. godine", "articles": 66,
        "lettered": range(22, 31),   # articles 23 to 31 have sub-titles 'a) …' to 'i) …'
        "sections": ("Srednja škola – prostorni i tehnički uvjeti", "Prostorni uvjeti za izvođenje strukovnih programa",
                     "Mjerila za prostore u srednjim školama"),
        "fixes": {"strop¬nih": "stropnih", "prostora¸": "prostora,", ",– učionica": ",\n- učionica", "(1)Ovim": "(1) Ovim"},
        "urls": [ARCHIVE, MINISTRY + "Pedagoski-standard-srednjoskolskog-sustava-odgoja-i-obrazovanja.pdf"],
        "notes": [
            ("The Standard the Government of Županija Zapadnohercegovačka adopted at its 58th session on 14. "
             "1. 2009 under čl. 2a of the secondary school law then in force (6/04, 8/04, 8/08) and published "
             "in 1/09 of 21. 1. 2009 (item 3, pp. 17–31; Broj: 01-14/09-58). It put the Standard of the same "
             "name of 15/08 (31. 10. 2008, item 532, 65 articles) out of force (čl. 65) and repeats its text; "
             "new are čl. 65 and the annex."),
            ("In force on the eighth day after publication (29. 1. 2009), with later dates for some provisions"
             " (čl. 66): čl. 45 on 1. 1. 2010; čl. 13 st. 1 on 1. 1. 2015; čl. 4 st. 1, čl. 18 to 41 and čl. "
             "54 to 58 on 1. 1. 2017."),
            APPLIES.format("čl. 112 st. 3") + ("Čl. 112 st. 2 of the law orders the Government to adopt a new standard within six months; none "
             "was found. The vocational education law 2/25 orders a decision of its own on the standards of "
             "vocational schools. The Ministry posts this text of 1/09 among its by-laws (a copy traced to "
             "outlines, not read word for word)."),
            SOURCE + ("Sections are the titles in italics, three titles in plain type ('Srednja škola – prostorni i "
             "tehnički uvjeti', 'Prostorni uvjeti za izvođenje strukovnih programa', 'Mjerila za prostore u "
             "srednjim školama') and the lettered sub-titles 'a) …' to 'i) …' over čl. 23 to 31. Line-end "
             "hyphens are all kept: they are the hyphens of compounds."),
            ("Corrected from the print: 'strop¬nih' read 'stropnih' (čl. 31 st. (7), čl. 57 st. (5)); a "
             "cedilla for a comma after 'prostora' (čl. 52 st. (5) a)); in čl. 21 st. (1) a) the item "
             "'učionica za strani jezik', printed on the line of the item before it, starts a line of its own."),
            KI + ("Printed so and kept: the annex's paragraphs are numbered (1) and (3); 'od petnaest godina … "
             "odnosno do kraja 2017. godine'; '(3) Krajnji je rok … je 2017. godine'; čl. 65 "
             "'Zapadnohercgovačke'."),
            CHECK,
        ],
    },
    "preschool": {
        "slug": "pravilnik-o-pedagoskim-standardima-predskolskog-odgoja-i-naobrazbe",
        "title": "Pravilnik o pedagoškim standardima predškolskog odgoja i naobrazbe",
        "issue": "8/07", "date": "2007-06-29", "archive": (2007, 8), "file": "nn-zzh-8-2007.pdf",
        "sha256": "8659e8b4b57ebdb647a1c5e6f71608fb0955ef92544978850d724f1d56d6d4e3", "masthead": "GODIŠTE XII, BROJ 8, ŠIROKI BRIJEG, 29. LIPNJA 2007.",
        "start": (40, 0), "title_end": "PREDŠKOLSKOG ODGOJA I NAOBRAZBE", "signature": "Broj: 01- VIII- 350/07",
        "articles": 18, "breaks": ("Uvjeti i norme za rad",), "fixes": {"djeceku - harica": "djece - kuharica"},
        "urls": [ARCHIVE, MINISTRY + "Pravilnik-o-pedagoskim-standardima-predskolskog-odgoja-i-naobrazbe-NN-ZZH-8-17.pdf"],
        "notes": [
            ("The rulebook the Assembly of Županija Zapadnohercegovačka adopted at its continued 8th session "
             "on 27. 6. 2007 (Broj: 01-VIII-350/07) under the preschool law 7/98 and published in 8/07 of 29. "
             "6. 2007 (item 209, from p. 221). In force on the eighth day after publication (7. 7. 2007; čl. "
             "18); it ended all earlier rules on the standards (čl. 17). The preschool law, still in force, "
             "calls it 'Pedagoški standard' (čl. 5, 49)."),
            ("The Ministry posts it under the file name 'NN-ZZH-8-17': that is a misprint for 8/07. The file "
             "holds these pages of 8/07, and 8/17 has no act on the subject."),
            SOURCE + ("Dotted leaders between a job and its number are ' | '. The bold lines inside čl. 4 are "
             "paragraphs of their own."),
            ("Corrected from the print: in čl. 11 b) two lines are printed over each other ('do 100 djeceku - "
             "harica i servirka' is read 'do 100 djece - kuharica i servirka | 2'). Printed so and kept: čl. 4"
             " 'flanelograf s aplikacijama i za dječje radove' and 'pokretni,' as two items; 'slikovnice koje "
             "su pravila djeca'; čl. 5 'od 16 do20'; čl. 7 '(1, njegovatelj i 1, odgojitelj' without a closing"
             " bracket; čl. 12 '- Osim navedenog …' with a dash of its own."),
            CHECK,
        ],
    },
}
