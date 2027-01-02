"""The issues and acts of bpk_school_rulebooks.py (MH-3207). Not here: the rulebook and the criteria on directors of primary schools
(2/17), which the primary education law's 8/23 čl. 10 ended."""
# issue: (URL, date, masthead, SHA-256)
ISSUES = {
    "4/21": ("https://bpkg.gov.ba/media/images/2024/12/novine-4-21.pdf", "2021-04-19",
             "Godina XXIV–Broj 4, 19. april/travanj 2021.",
             "e0c267e60dda0445817bfe514c3ecbec7cdef98a50682e2a72f3345feb0cbeaa"),
    "2/17": ("https://www.bpkg.gov.ba/dokumenti/sluzbene_novine/2017/novine-02-17.pdf", "2017-01-17",
             "Godina XX–Broj 2, 17. januar/siječanj 2017.",
             "cb9bda11ec27ab7bb660a3070b4ac87075c976405ae90cd089a5df5063763d1c"),
    "10/16": ("https://bpkg.gov.ba/media/images/2016/08/novine-10-16bos.pdf", "2016-08-03",
             "Godina XIX–Broj 10, 03. august/kolovoz 2016.",
             "01d1a2e1033153c98ecf177744db80952c4a5dfcbc2e3e243ceaa7e5158a0873"),
    "10/23": ("https://bpkg.gov.ba/media/images/2011/07/Broj-10.pdf", "2023-08-29",
             "Godina XXVI–Broj 10, 29. avgust/kolovoz 2023.",
             "9f871cacb2f4fad85c355e9262b6bd7ad92e10258e38e7c42cbb3d88cd0e8bce"),
    "6/25": ("https://bpkg.gov.ba/media/images/2025/06/Broj-6.pdf", "2025-06-04",
             "Godina XXVIII–Broj 6, 4. jun/lipanj 2025.",
             "7cbbb169f34ca63259772ebee307764bf25f8f1c79b2a458fa6e7d03ab135790"),
    "3/24": ("https://bpkg.gov.ba/media/images/2011/07/Broj-3.pdf", "2024-04-02",
             "Godina XXVII–Broj 3, 2. april/travanj 2024.",
             "0650ae9e514be46a6a620e92414b632386bc638c4418c0bebb99d752258cf92c"),
    "8/24": ("https://bpkg.gov.ba/media/images/2024/09/novine-08-24.pdf", "2024-09-11",
             "Godina XXVII–Broj 8, 11. septembar/rujan 2024.",
             "222292e806c88280317b7f92755fc4f0522657850b0dcaa0d77f14ff42d4b603"),
    "5/21": ("https://bpkg.gov.ba/media/images/2011/07/novine-05-21-compress.pdf", "2021-05-07",
             "Година XXIV–Број 5, '16. мај/свибањ 2021.' on the first page, '07. мај/свибањ 2021.' at the head of the others",
             "0741942d4c5bf1a21a9dcd196dabfb2074de7cf133c4f05de1f8c231479db178"),
    "12/21": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-12-21_compressed.pdf", "2021-12-31",
              "Godina XXIV–Broj 12, 31. decembar/prosinac 2021.",
              "c8d13ee4816700e9e19819a47ca8c037aa24068d52e2bfa505cea3d66a0885d6"),
    "2/25": ("https://bpkg.gov.ba/media/images/2025/02/novine-2-25.pdf", "2025-02-17",
             "Godina XXVIII–Broj 2, 17. februar/veljača 2025.",
             "7412ae2ac999dac4169cebe28da9765cbade91d73a54b0d26a52c1745a608595"),
    "7/25": ("https://bpkg.gov.ba/media/images/2011/07/Broj-7-2.pdf", "2025-07-14",
             "Година XXVIII–Број 7, 14. јул/српањ 2025.",
             "952d9fc9102407fcb764ddcb25568e76e4a52795a956773482a693f1e73431e6"),
    "10/25": ("https://bpkg.gov.ba/media/images/2025/10/novine-10-25.pdf", "2025-10-28",
             "Година XXVIII–Број 10, 28. октобар/листопад 2025.",
             "7bef62dd223b6e9d04d93bd7c402b2b38cdae95bd83f873433b823d804b68844"),
    "12/24": ("https://bpkg.gov.ba/media/images/2025/01/Broj-12-2.pdf", "2024-12-27",
             "Godina XXVII–Broj 12, 27. decembar/prosinac 2024.",
             "a0ca3f88bd0cb6b0469e9922f527ce66d1d74984f9f975cdbd7f3e124e00e861"),
    "4/25": ("https://bpkg.gov.ba/media/images/2011/07/novine-4-25.pdf", "2025-04-14",
             "Година XXVIII–Број 4, 14. април/травањ 2025.",
             "66440c51f1d8b2f1dbb09643e16797c7ce4f64fe2274949145699cebde9e74b8"),
    "8/25": ("https://bpkg.gov.ba/media/images/2011/07/Broj-8-1.pdf", "2025-07-31",
             "Godina XXVIII–Broj 8, 31. juli/srpanj 2025.",
             "d1e6e9db49b0bc313c10658ccdb367928fc501547cf66c9e64b0724fd301c7a4"),
    "11/25": ("https://bpkg.gov.ba/media/images/2025/11/novine-11-25.pdf", "2025-11-17",
             "Godina XXVIII–Broj 11, 17. novembar/studeni 2025.",
             "4018f1444dc944560b8547edd7755f06e0d6c3830113ee1131ecd9538eb564ea"),
    "8/26": ("https://bpkg.gov.ba/media/images/2026/07/novine-8-26.pdf", "2026-07-06",
             "Godina XXIX–Broj 8, 6. jul/srpanj 2026.",
             "c0eef1d1260c1549082be5dff63abdff7123115e1db2a6df024e4653b6dcfea9"),
}
# An amending act: its issue (and a word), the line its title ends with, its PDF pages.
AMENDING = {
    "10/23 zvanja": {"title_end": "kantona Goražde", "pages": (194, 195), "which": 0},
    "6/25 zvanja": {"title_end": "Goražde", "pages": (147, 148)},
    "3/24 nadzor": {"title_end": "i srednjim školama", "pages": (279, 279)},
    "2/25 ocjenjivanje": {"title_end": "učenika srednjih škola", "pages": (85, 87)},
    "12/21 matura": {"title_end": "završnog ispita u srednjoj školi", "pages": (420, 421)},      # a correction
    "7/25 matura": {"title_end": "у средњој школи", "pages": (154, 154)},
    "10/25 vanredni": {"title_end": "УЧЕНИКА/ПОЛАЗНИКА", "pages": (136, 137)},
    "12/24 osnovna": {"title_end": "EVIDENCIJE U OSNOVNOJ ŠKOLI", "pages": (130, 131)},
    "8/25 osnovna": {"title_end": "U OSNOVNOJ ŠKOLI", "pages": (102, 102)},
    "8/26 osnovna": {"title_end": "U OSNOVNOJ ŠKOLI", "pages": (189, 189)},
    "12/24 srednja": {"title_end": "EVIDENCIJE U SREDNJOJ ŠKOLI", "pages": (134, 134)},
    "4/25 srednja": {"title_end": "ЕВИДЕНЦИЈЕ У СРЕДЊОЈ ШКОЛИ", "pages": (251, 252)},
    "7/25 srednja": {"title_end": "У СРЕДЊОЈ ШКОЛИ", "pages": (154, 155)},
    "11/25 srednja": {"title_end": "I EVIDENCIJE U SREDNJOJ ŠKOLI", "pages": (46, 46)},
}
L = "Bosanski/hrvatski/ srpski jezik"
# The two tables of the criteria 6/25 (čl. 11 and 15), one row per school.
ENTRANCE = (
    "VRSTA ŠKOLE | Provjera znanja iz predmeta | Maksimalan broj bodova",
    "GIMNAZIJA, EKONOMSKA I SRODNA ŠKOLA | Bosanski/hrvatski/srpski jezik 15 | Matematika 15 | UKUPNO: 30",
    "TURISTIČKA ŠKOLA | Strani jezik 15 | Turistička geografija 15 | UKUPNO: 30",
    f"UGOSTITELJSKO-TURISTIČKA KONOBAR-TEHNOLOG | {L} 15 | Strani jezik 15 | UKUPNO: 30",
    f"UGOSTITELJSKO-TURISTIČKA KUHAR-TEHNOLOG POSLASTIČAR - TEHNOLOG | {L} 15 | Hemija 15 | UKUPNO: 30",
    f"ADMINISTRATIVNO- PRAVNA ŠKOLA | {L} 15 | Strani jezik 15 | UKUPNO: 30",
    "MEDICINSKA, POLJOPRIVREDNA, ŠUMARSKA, BIOTEHNIČKA I SRODNA ŠKOLA | Hemija 15 | Biologija 15 | UKUPNO: 30",
    "HEMIJSKA TEHNIČKA I SRODNA ŠKOLA | Hemija 15 | Fizika 15 | UKUPNO: 30",
    f"TEKSTILNA TEHNIČKA I SRODNA ŠKOLA | {L} 15 | Hemija 15 | UKUPNO: 30",
    "MAŠINSKA, ELEKTROTEHNIČKA, PROMETNA, GRAĐEVINSKA I SRODNA ŠKOLA | Matematika 15 | Fizika 15 | UKUPNO: 30",
)
SUBJECTS = (
    "STRUČNA ŠKOLA- STRUKA | NAZIV PREDMETA", "Mašinska | Matematika | Fizika", "Elektrotehnička | Matematika | Fizika",
    "Drvnoprerađivačka | Matematika | Fizika", "Saobraćajna | Matematika | Fizika", "Građevinska | Matematika | Fizika",
    "Šumarska | Biologija | Hemija", "Poljoprivredna | Biologija | Hemija", "Prehrambena | Biologija | Hemija",
    "Trgovinska | Bosanski/ hrvatski/ srpski jezik | Strani jezik", "Ugostiteljska | Bosanski/ hrvatski/ srpski jezik | Strani jezik",
    "Ugostiteljsko-turistička | Bosanski/ hrvatski/ srpski jezik | Hemija", "Hemijska | Hemija | Fizika",
    "Administrativna | Bosanski/ hrvatski/ srpski jezik | Strani", "Tekstilna | Bosanski/hrvatski / srpski jezik | Hemija",
    "Uslužne djelatnosti | Bosanski/ hrvatski/ srpski jezik | Hemija",
)
ACTS = {
    "zakon-o-priznavanju-inozemnih-visokoskolskih-obrazovnih-kvalifikacija": {
        "title": "Zakon o priznavanju inozemnih visokoškolskih obrazovnih kvalifikacija", "rank": "law",
        "issue": "4/21", "pages": (1, 11), "title_end": "OBRAZOVNIH KVALIFIKACIJA", "expected": 25,
        "spaces": (("2", "UN ESCO", "UNESCO"), ("4", "SF RJ", "SFRJ"), ("14", "F BiH", "FBiH"))},
    "pravilnik-o-pracenju-ocjenjivanju-rada-i-sticanju-strucnih-zvanja-nastavnika-strucnih-saradnika-i-saradnika": {
        "title": "Pravilnik o praćenju, ocjenjivanju rada i sticanju stručnih zvanja nastavnika, stručnih saradnika i saradnika u "
                 "osnovnim i srednjim školama te odgajatelja u ustanovama za predškolski odgoj i obrazovanje Bosansko-podrinjskog "
                 "kantona Goražde",
        "issue": "2/17", "pages": (23, 30), "title_end": "kantona Goražde", "expected": 25, "unprinted": {"2": "Ocjenjivanje u smislu"},
        "amendments": ("10/23 zvanja", "6/25 zvanja")},
    "pravilnik-o-opcem-strucnom-nadzoru-u-predskolskim-ustanovama-osnovnim-i-srednjim-skolama": {
        "title": "Pravilnik o općem stručnom nadzoru u predškolskim ustanovama, osnovnim i srednjim školama",
        "issue": "2/17", "pages": (370, 379), "title_end": "osnovnim i srednjim školama", "expected": 10},
    "pravilnik-o-pedagosko-strucnom-nadzoru-u-predskolskim-ustanovama-osnovnim-i-srednjim-skolama": {
        "title": "Pravilnik o pedagoško – stručnom nadzoru u predškolskim ustanovama, osnovnim i srednjim školama",
        "issue": "2/17", "pages": (380, 382), "title_end": "i srednjim školama", "expected": 11, "amendments": ("3/24 nadzor",)},
    "pravilnik-o-polaganju-strucnog-ispita-odgajatelja-nastavnika-i-strucnih-saradnika": {
        "title": "Pravilnik o polaganju stručnog ispita odgajatelja, nastavnika i stručnih saradnika",
        "issue": "10/16", "pages": (248, 252), "title_end": "I STRUČNIH SARADNIKA", "by_position": True, "expected": 18},
    "pravilnik-o-disciplinskoj-odgovornosti-radnika-u-srednjim-skolama": {
        "title": "Pravilnik o disciplinskoj odgovornosti radnika u srednjim školama na području Bosansko – podrinjskog kantona Goražde",
        "issue": "8/24", "pages": (545, 557), "title_end": "GORAŽDE", "expected": 29},
    "pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-devetogodisnjoj-osnovnoj-skoli-i-osnovnoj-muzickoj-skoli": {
        "title": "Pravilnik o načinu praćenja i ocjenjivanja učenika u devetogodišnjoj osnovnoj školi i osnovnoj muzičkoj školi",
        "issue": "10/16", "pages": (222, 229), "title_end": "školi i osnovnoj muzičkoj školi", "titles": ("V ZAVRŠNE ODREDBE",),
        "lines": (("21", "Ocjena nedovoljan"), ("34", "Ocjena nedovoljan")), "expected": 45},
    "pravilnik-o-pracenju-provjeravanju-i-ocjenjivanju-ucenika-srednjih-skola": {
        "title": "Правилник о праћењу, провјеравању и оцјењивању ученика средњих школа (Pravilnik o praćenju, provjeravanju i "
                 "ocjenjivanju učenika srednjih škola)",
        "issue": "5/21", "pages": (123, 141), "title_end": "СРЕДЊИХ ШКОЛА",
        "lines": (("38", "(5) – "), ("38", "(4) – "), ("38", "(3) – "), ("38", "(2) – "), ("38", "(1) – ")), "open": (("38", "(3) Приједлог"),),
        "expected": 49, "amendments": ("2/25 ocjenjivanje",)},
    "pravilnik-o-polaganju-mature-i-zavrsnog-ispita-u-srednjoj-skoli": {
        "title": "Правилник о полагању матуре и завршног испита у средњој школи (Pravilnik o polaganju mature i završnog ispita u "
                 "srednjoj školi)",
        "issue": "5/21", "pages": (186, 204), "title_end": "У СРЕДЊОЈ ШКОЛИ", "joined": (("54", "(1) и (3), члана 33."),), "expected": 59, "amendments": ("12/21 matura", "7/25 matura")},
    "kriterijumi-za-prijem-ucenika-u-prvi-razred-srednjih-skola": {
        "title": "Kriterijumi za prijem učenika u prvi razred srednjih škola Bosansko-podrinjskog kantona Goražde",
        "issue": "6/25", "pages": (186, 191), "title_end": "GORAŽDE", "titles": ("OPĆE ODREDBE",),
        "lines": (("10", "Bodovanje se vrši"), ("16", "Za jedno od osvojenih"), ("16", "Ukupan broj bodova")), "by_position": True,
        "tables": {188: (80, 335, "end", ENTRANCE[:6]), 189: (495, 672, "start", ENTRANCE[6:]), 190: (455, 672, "start", SUBJECTS)}, "expected": 21},
    "pravilnik-o-obrazovanju-vanrednih-ucenika-polaznika": {
        "title": "Pravilnik o obrazovanju vanrednih učenika/polaznika",
        "issue": "10/23", "pages": (183, 193), "title_end": "UČENIKA/POLAZNIKA", "lines": (("39", "Izazivanja rasne"),), "by_position": True, "expected": 46, "amendments": ("10/25 vanredni",)},
    "pravilnik-o-vodjenju-pedagoske-dokumentacije-i-evidencije-u-osnovnoj-skoli": {
        "title": "Pravilnik o vođenju pedagoške dokumentacije i evidencije u osnovnoj školi",
        "issue": "8/24", "pages": (329, 350), "title_end": "OSNOVNOJ ŠKOLI", "expected": 63,
        "open": (("11", "(2) Nakon utvrđivanja"),), "joined": (("11", "(2) tačka a) i tačka b) alineja 1)"),),
        "amendments": ("12/24 osnovna", "8/25 osnovna", "8/26 osnovna")},
    "pravilnik-o-vodjenju-pedagoske-dokumentacije-i-evidencije-u-srednjoj-skoli": {
        "title": "Pravilnik o vođenju pedagoške dokumentacije i evidencije u srednjoj školi",
        "issue": "8/24", "pages": (117, 137), "title_end": "U SREDNJOJ ŠKOLI", "expected": 58, "open": (("11", "(12 Za rokove"),), "compounds": ("EMIS-a",),
        "amendments": ("12/24 srednja", "4/25 srednja", "7/25 srednja", "11/25 srednja")},
}
