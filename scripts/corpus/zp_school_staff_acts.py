"""The gazette issues and acts read by zp_school_staff.py (MH-3198), with the places where a layout needs a hand."""

ISSUES = {
    "5/99": {"file": "nn-zp-1999-05.doc", "folder": "1996-1999/1999", "name": "Broj 5-99.doc", "date": "1999-09-22",
             "masthead": "Godina 4 Broj 5 Orašje, 22. rujna 1999. godine",
             "sha256": "3a2e02232478cbe7a457475d49fc76bd1f2adecc047a4fa5c0db2e69ae5a37f2"},
    "7/99": {"file": "nn-zp-1999-07.doc", "folder": "1996-1999/1999", "name": "Broj 7-99.doc", "date": "1999-11-30",
             "masthead": "Godina 4 Broj 7 Orašje, 30. studenog 1999. godine",
             "sha256": "c3005ccc3029cd222cf97f093ecfacc6c732e8217fa9e88288272831f1a6bcfe"},
    "2/05": {"file": "nn-zp-2005-02.doc", "folder": "2000-2009/2005", "name": "Broj 2-05.doc", "date": "2005-03-07",
             "masthead": "Godina 10 Broj 2 Orašje, 07. ožujka 2005. godine",
             "sha256": "93e52d2ab649c3b8beb3f9a71c70164413ecd02961d4b97f9da26990ffe301c9"},
    "2/06": {"file": "nn-zp-2006-02.doc", "folder": "2000-2009/2006", "name": "Broj 2-06.doc",
             "sha256": "70d39c834a8d6fdc9d63782a5b5279583802266e934eaf93bfb670a191056e62"},
    "3/07": {"file": "nn-zp-2007-03.doc", "folder": "2000-2009/2007", "name": "Broj 3-07.doc",
             "sha256": "98cf93095f8bc6da884c4ce102a0a766533c0dd5171126c204e059ff560b125c"},
    # the share writes the 'Ž' of this name as 'Z' with a combining caron
    "2/10": {"file": "nn-zp-2010-02.pdf", "folder": "2010-2019/2010", "name": "Godina 15 NN Z\u030cP 2-10.pdf",
             "sha256": "d72be3c262a79fdec1b42c000278df3fe6ce0d1311ea878984a9da92aa153a99"},
    "6/16": {"file": "nn-zp-2016-06.pdf", "folder": "2010-2019/2016", "name": "Narodne novine ŽP broj 6_.pdf",
             "sha256": "7276e695a58c650814fb61ab2a9d073e626791eba3f7343b343c596a6b34c3e1"},
    "7/17": {"file": "nn-zp-2017-07.pdf", "folder": "2010-2019/2017", "name": "Narodne novine ŽP broj 7_.pdf",
             "sha256": "59ef55ae651efacbac9b3f9366296fbc1a0070bc3ed0a3098dc1f2c98cd94429"},
    "16/22": {"file": "nn-zp-2022-16.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 16_ .pdf", "date": "2022-10-21",
              "masthead": "Godina 27 Broj 16 Orašje, 21. listopada 2022. godine",
              "sha256": "c921cb2dc80806d85e86ff30486bdc46c6ab8a1a71e27b1a3f9da62fa88b9d46"},
    "18/22": {"file": "nn-zp-2022-18.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 18_ .pdf", "date": "2022-12-08",
              "masthead": "Godina 27 Broj 18 Orašje, 8. prosinca 2022. godine",
              "sha256": "b7b18f9bd917f7b94e97b9c53fe7ec82a5fe319cbd270b1fc065dafc0dff1859"},
    "19/22": {"file": "nn-zp-2022-19.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 19_ .pdf", "date": "2022-12-23",
              "masthead": "Godina 27 Broj 19 Orašje, 23. prosinca 2022. godine",
              "sha256": "8cc756f86074d8917dc3ed6048c66f0126e3984a644afa4dd1f8e59c3370c8ec"},
    "3/23": {"file": "nn-zp-2023-03.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 3_.pdf",
             "sha256": "9756fc7fdcfb880dad4a3d8d34f1d6069fdb623196a999df857ac1de61c165e7"},
    "9/23": {"file": "nn-zp-2023-09.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 9_.pdf",
             "sha256": "7166f32a8a5860fe5545b357a88fa3f1a110f7c80f07d55ceecdc4bfa0f719fe"},
    "10/23": {"file": "nn-zp-2023-10.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 10_.pdf",
              "sha256": "041f1a8e5438d198b6b484c42fa668eb5b764e3ae5b1f10865ca7fee64672c04"},
    "4/24": {"file": "nn-zp-2024-04.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 4.pdf",
             "sha256": "f17b7dd513d83234529b9682266bac93a1aba7cce71ae7e5a6fa0c482cdd2e5a"},
    "5/24": {"file": "nn-zp-2024-05.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 5.pdf",
             "sha256": "b22bf07976d855a2113d17cdc5ec21ea9326b55e74df6da09aa68643d213244d"},
    "11/24": {"file": "nn-zp-2024-11.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 11.pdf",
              "sha256": "82cfc17af4ca4d4ff87c65abbeef37e41384f801b7cdc52949079750a9a49e33"},
    "12/24": {"file": "nn-zp-2024-12.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 12.pdf",
              "sha256": "583be71fbd7f8589d252e3434ade82cf8d90011354d5fb25505f05ef3886496e"},
    "14/24": {"file": "nn-zp-2024-14.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 14.pdf",
              "sha256": "8c6c1e002c928b98af24758bd89d5d18a209d7343728e7a0c0a699c7b001c66f"},
    "16/24": {"file": "nn-zp-2024-16.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 16.pdf",
              "sha256": "e7b4c4f0e007cdfa3565f4c0d990f3e0803dcdd687f94e36eb675626634572f2"},
    "4/25": {"file": "nn-zp-2025-04.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 4.pdf",
             "sha256": "13550829d7f8d19bcbeb55c45a5c3e846af04df4e271e63e92da83bf3ca7763b"},
    "9/25": {"file": "nn-zp-2025-09.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 9.pdf",
             "sha256": "1f2107417e559e3ea52ef9f47bd886c0c9911325816dcae7516472f836fa054d"},
    "1/26": {"file": "nn-zp-2026-01.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 1.pdf",
             "sha256": "1eaed29b45b8cd4999e7d71099786ed5c491f8b8bc3ee895a67bf189ce7cc815"},
    "10/26": {"file": "nn-zp-2026-10.pdf", "folder": "2026", "name": "Narodne novine ŽP br.10.pdf",
              "sha256": "97851ec1adb071a1c69afa5f34b61640d7bb38074c69cec1585c55572a155d0e"},
}

PRIMARY = "pravilnik-o-vrsti-strucne-spreme-ucitelja-i-strucnih-suradnika-u-osnovnoj-skoli"
SECONDARY = "pravilnik-o-strucnoj-spremi-i-pedagosko-psiholoskom-obrazovanju-nastavnika-u-srednjem-skolstvu"
ASSESSMENT = ("pravilnik-o-postupku-nacinu-i-uvjetima-ocjenjivanja-i-napredovanja-ucitelja-nastavnika-i-strucnih-suradnika-"
              "u-osnovnoj-i-srednjoj-skoli")
EXAM = ("pravilnik-o-ostvarivanju-pripravnickog-staza-nacinu-i-uvjetima-polaganja-strucnog-ispita-uposlenika-"
        "u-odgojno-obrazovnim-ustanovama")
NORM = ("pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-po-nastavnim-predmetima-i-nacinu-utvrdjivanja-broja-izvrsitelja-"
        "u-srednjoj-skoli")
SUPERVISION = "pravilnik-o-obavljanju-strucno-pedagoskog-nadzora-nad-radom-osnovnih-i-srednjih-skola"

_P = ["o vrsti stručne spreme učitelja i stručnih", "suradnika u osnovnoj školi"]
_P2 = ["učitelja i stručnih suradnika u osnovnoj školi"]
_X = "o ostvarivanju pripravničkog staža, načinu i uvjetima polaganja stručnog ispita uposlenika u odgojno-obrazovnim ustanovama"

# "titles": the title lines in each issue, in its own lines (all but the word PRAVILNIK); "pages": the PDF pages read;
# "numbered": paragraphs are printed '(1)'; "sublines": beginnings of lines inside a list that are no item
ACTS = {
    PRIMARY: {
        "title": "Pravilnik o vrsti stručne spreme učitelja i stručnih suradnika u osnovnoj školi", "expected": 12,
        "issues": {
            "18/22": {"pages": (94, 99), "titles": [*_P, "- pročišćeni tekst -"]},
            "10/23": {"pages": (49, 49), "titles": ["o izmjenama i dopunama Pravilnika o vrsti", "stručne spreme učitelja i stručnih suradnika u", "osnovnoj školi"]},
            "5/24": {"pages": (22, 22), "titles": ["o dopuni Pravilnika o vrsti stručne spreme", *_P2]},
            "12/24": {"pages": (30, 31), "titles": ["o dopunama Pravilnika o vrsti stručne spreme", *_P2]},
            "14/24": {"pages": (102, 102), "titles": ["PRAVILNIKA o dopuni Pravilnika o vrsti stručne", "spreme učitelja i stručnih suradnika u osnovnoj", "školi"],
                      "end": "Ministrica:"},
            "16/24": {"pages": (48, 48), "titles": ["o izmjeni i dopuni Pravilnika o vrsti stručne", "spreme učitelja i stručnih suradnika u osnovnoj", "školi"]},
            "4/25": {"pages": (11, 11), "titles": ["o dopunama Pravilnika o vrsti stručne spreme", *_P2]},
            "9/25": {"pages": (44, 44), "titles": ["o dopunama Pravilnika o vrsti stručne spreme", *_P2]},
            "10/26": {"pages": (82, 83), "titles": ["o izmjeni Pravilnika o vrsti stručne spreme", *_P2]}}},
    SECONDARY: {
        "title": "Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju nastavnika u srednjem školstvu", "expected": 21,
        "sublines": ["Moduli: ", "Modul: ", "Kirurgija (svi moduli)", "Interne bolesti (svi moduli)"],
        "issues": {
            "19/22": {"pages": (31, 55), "titles": ["o stručnoj spremi i pedagoško-psihološkom", "obrazovanju nastavnika u srednjem školstvu", "- Pročišćeni tekst -"]},
            "9/23": {"pages": (34, 34), "titles": ["o dopunama Pravilnika o stručnoj spremi i", "pedagoško-psihološkom obrazovanju nastavnika u", "srednjem školstvu"]},
            "11/24": {"pages": (49, 49), "titles": ["o dopunama Pravilnika o stručnoj spremi i", "pedagoško-psihološkom obrazovanju nastavnika u", "srednjem školstvu"]},
            "9/25": {"pages": (43, 44), "titles": ["o izmjeni i dopunama Pravilnika o stručnoj", "spremi i pedagoško-psihološkom obrazovanju", "nastavnika u srednjem školstvu"]},
            "10/26": {"pages": (83, 84), "titles": ["o izmjenama i dopuni Pravilnika o stručnoj", "spremi i pedagoško-psihološkom obrazovanju", "nastavnika u srednjem školstvu"]}}},
    ASSESSMENT: {
        "title": "Pravilnik o postupku, načinu i uvjetima ocjenjivanja i napredovanja učitelja, nastavnika i stručnih suradnika u osnovnoj i srednjoj školi",
        "expected": 32, "numbered": True,
        "issues": {
            "16/22": {"pages": (41, 48), "titles": ["o postupku, načinu i uvjetima ocjenjivanja i", "napredovanja učitelja, nastavnika i stručnih", "suradnika u osnovnoj i srednjoj školi"]},
            "4/24": {"pages": (84, 85), "titles": ["o izmjenama i dopunama Pravilnika o postupku,", "načinu i uvjetima ocjenjivanja i napredovanja", "učitelja, nastavnika i stručnih suradnika u",
                                                   "osnovnoj i srednjoj školi"]},
            "1/26": {"pages": (37, 38), "titles": ["o izmjenama Pravilnika o postupku, načinu i", "uvjetima ocjenjivanja i napredovanja učitelja,", "nastavnika i stručnih suradnika u osnovnoj i",
                                                   "srednjoj školi"]}}},
    EXAM: {
        "title": "Pravilnik " + _X, "expected": 46,
        "issues": {
            "2/05": {"titles": [_X]},
            "3/07": {"titles": ["o dopuni Pravilnika " + _X]},
            "2/10": {"pages": (43, 43), "titles": ["o dopuni Pravilnika o ostvarivanju pripravničkog", "staža, načinu i uvjetima polaganja stručnog ispita", "uposlenika u odgojno-obrazovnim ustanovama"]},
            "6/16": {"pages": (135, 135), "titles": ["o dopunama Pravilnika o ostvarivanju", "pripravničkog staža, načinu i uvjetima polaganja", "stručnog ispita uposlenika u odgojno-obrazovnim", "ustanovama"]},
            "7/17": {"pages": (76, 76), "titles": ["o izmjenama Pravilnika o ostvarivanju", "pripravničkog staža, načinu i uvjetima polaganja", "stručnog", "ispita uposlenika u odgojno – obrazovnim", "ustanovama"]},
            "3/23": {"pages": (31, 32), "titles": ["o izmjenama i dopunama Pravilnika o", "ostvarivanju pripravničkog staža, načinu i", "uvjetima polaganja stručnog ispita uposlenika u", "odgojno-obrazovnim ustanovama"]}}},
    NORM: {
        "title": "Pravilnik o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja u srednjoj školi",
        "expected": 21,
        "issues": {
            "7/99": {"titles": ["o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvr/ivanja broja izvršitelja u srednjoj školi"]},
            "2/06": {"titles": ["o izmjenama Pravilnika o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja u srednjoj školi"]}}},
    SUPERVISION: {
        "title": "Pravilnik o obavljanju stručno-pedagoškog nadzora nad radom osnovnih i srednjih škola", "expected": 16,
        "issues": {"5/99": {"titles": ["o obavljanju stručno-pedagoškog nadzora nad radom osnovnih i srednjih škola"]}}},
}

# See zp_school_staff.fixed. Each place was read in its sentence.
FIXES = {
    (SECONDARY, "19/22"): [("join", "obrazovanju nastavnika u srednjem školstvu („Narodne novine Županije Posavske“, broj 6/11)")],
    (ASSESSMENT, "16/22"): [("join", "a) do g) ovoga"), ("join", "e) ovoga Pravilnika, bodovan")],
    (EXAM, "2/05"): [("respace", "I SPITA", "ISPITA"), ("join", "organizaciju i zakonito provođenje"), ("join", "ispit u iznosu kojeg"),
           ("join", "- usmeni ispit,"), ("join", "- obavlja ili pismeni prikaz"), ("join", "- praktične nastave ili vježbe"),
           ("join", "- izvođenje aktivnosti s djecom")],
    (NORM, "7/99"): [("rows", "VRSTA POSLA", "U tjednima kad nema nastave, nastavnik izvodi dio ostalih poslova utvrđenih člankom 8. ovoga pravilnika.", [
        "VRSTA POSLA | SATI TJEDNO",
        "NASTAVA",
        "- izvedba (članak 4.) | 18 | 19 | 20 | 26 | 30-36 | 36",
        "- priprema i praćenje nastave (članak 5.) | 12 | 11 | 10 | 6 | 3 | -",
        "Ukupno: | 30 | 30 | 30 | 32 | 33-39 | 36",
        "RAZREDNIŠTVO I DRUGI ODGOJNO OBRAZOVNI TE OSTALI POSLOVI (Članak 6., 7., 8. i 9.) | 10 | 10 | 10 | 8 | 7-1 | 4",
        "Ukupno sati tjedno: | 40 | 40 | 40 | 40 | 40 | 40",
    ])],
    (NORM, "2/06"): [("rows", "Čitanje rada IV. stupanj", "c) četiri sata na ime dežurstva po jednom pismenom ispitu u okviru mature, a dva sata po jednom pismenom ispitu u okviru završnog ispita,", [
        "Čitanje rada IV. stupanj | Čitanje rada III. stupanj | Obrana maturskog, završnog rada | Hrvatski jezik | Matematika ili Njemački jezik | Usmeni iz izbornog predmeta | Usmeni iz strukovnih sadržaja",
        "pismeni | usmeni | pismeni | usmeni",
        "60 + 25 + 25 | 24 + 18 + 18 | 20 po članu | 15 + 9 + 9 | 20 po članu | 12 + 6 + 6 | 20 po članu | 20. po članu | 20 po članu",
    ])],
}
