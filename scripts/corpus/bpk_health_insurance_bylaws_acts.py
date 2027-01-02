"""The acts of bpk_health_insurance_bylaws.py (MH-3399): files, titles and notes."""

_ZZO = "https://www.zzobpk.ba/wp-content/uploads/"

# The files read: address and SHA-256.
FILES = {
    "6/21": (_ZZO + "2022/12/novine-06-21.pdf", "f704118b3f06d8aee66879503a5761f7707dd5f08991f394b9e238c388fda2a5"),
    "6/22": (_ZZO + "2022/12/novine-06-22.pdf", "913672a59a76ae9d0cbce6fd8d1644d6ddcdf744bdb9f99d4561d19bc3113440"),
    "5/24": (_ZZO + "2024/05/novine-05-24.pdf", "d9b666f0693dae7d66bdff40fe9174a4fc86abfa008d71fadaf3c53a280764c7"),
    "01-33-2912/21": (_ZZO + "2021/07/uputstvo-ortop.pom_.pdf", "fa1cd549df989e2f20a4ae14a13a3a755c23e84cb2da39d59e4573f00237459b"),
    "08-02-3-248/26": (_ZZO + "2026/02/Odluka-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad-NOVA-VERZIJA.pdf",
                       "3c07e44d6df4052ce04dfa18cdd14e5b8a1cee07f685af96caff89a786469dbf"),
    "08-02-3-655/26": (_ZZO + "2026/04/Pravilnik-sanitetsko-vozilo-Novi.pdf",
                       "18624e4598e9ded226533e1ceaeaa06bcf5066df1148974acae29d0043d2e5c9"),
    "14-1961-4/18": (_ZZO + "2018/06/odluka-naknada-putni-tr.pdf", "731ff7ace63bdede1f8aa2070c1ac72916dcd7e80cb0c99ae1687476faad916f"),
    "14-2861-2/16": (_ZZO + "2018/06/doc00573620180614112502.pdf", "1a4d9fb9f28f1762ce0eb29e11048f58090699ef1b8d98930dfa50f7a9c7b280"),
    "08-04-2205-6/21": (_ZZO + "2025/07/uputstvo-o-izmjeni-uputstva-14-2861-2-1.pdf",
                        "2d5c80d9bad567ef2f997f2915b53790fd83c426445e5932b0eff7d46fd61ea9"),
    "14-1974/18": (_ZZO + "2018/06/uputstvo-o-ref.troskova.pdf", "be4fe030c76eff1ac4bda79f3c99c3d8189adeb7d54dbe36ca6b0ce12c57ebf5"),
    "14-3113-4/19": (_ZZO + "2023/05/doc02957920230511114814.pdf", "087290d558123a028bde81308f7950e2a494642bfedd954768d9af7c4cfdaa73"),
    "08-04-4-/25": (_ZZO + "2025/01/odluka-o-koristenju-zdravstvene-zastite-osiguranih-osoba-iz-FBIH-na-teritoriji-drugog-entiteta.pdf",
                    "52e7e5b2e5b1803c693c0bb1842935344d86d6584e59a636ff64bc4e6980424c"),
    "08-04-4-1917/24": (_ZZO + "2024/12/odluka-o-koristenju-hitne-zdravstvene-zastite-studenata-za-vrijeme-skolovanja-u-inostranstvu-1-1.pdf",
                        "4d6ed915f4e7007fd6a0a268762408847a00a43bb864193c67b0c6250b8597d4"),
    "01-02-94/20": (_ZZO + "2020/04/Uputstvo-medicinska-rehabilitacija.pdf",
                    "a40cfa618da5742c77537e4c743ff8598da9dfd157864f5db52c8b9f6e6ad4b0"),
    "08-04-249-1-4/20": (_ZZO + "2022/12/Odluka-za-obavezno-zdravstveno-osiguranje-lica-po-clanu-27..pdf",
                         "afc6683b6d28eb4a5cb79c39073664a9764077e823b4bac6e724f8270525393f"),
    "08-04-5545-3/22": (_ZZO + "2022/12/doc02753720221228115421.pdf", "e2f4e84cf95ce619dd2474eff8d79d80044d52b7e3c25cd4f13c5c3324d37264"),
    "08-04-2205-2/26": (_ZZO + "2026/12/4.-Odluka-bezglutenskog-brasna.pdf",
                        "89cd6d672613aeeef72b3aac5120322b05cdebc27599770cae1d0dd403be8f13"),
    "08-04-2205-3/26": (_ZZO + "2026/12/5.-Odluka-nabavke-bioloske-terapije.pdf",
                        "10ec70336b94896f4fbaedd89425937c949362add46fcb1df451d8edf34f2836"),
    "08-04-2205-4/26": (_ZZO + "2026/12/6.-Odluka-transmitere-i-senzor.pdf",
                        "3e9700a43dbeba34697c0ba5be8f1657fc5f8638b854451ed2f210a85a78f0d2"),
    "08-04-2205-5/26": (_ZZO + "2026/12/7.-Odluka-Prenatalni-test-za-trudnice.pdf",
                        "6aa7502960dd6e30225a06659ff6179383e1eb45517d175863b2eee666f99f5d"),
    "08-04-2205-6/26": (_ZZO + "2026/12/8.-Odluka-Clexan-ampule.pdf", "d78511820c7e3fe31a471b07ba6399a711ebdd74997afbd9c3425ed5b98f73ec"),
}

# The acts that change them, by the name the edit lists use.
AMENDING = {
    "6/22": {"file": "6/22"},
    "5/24": {"file": "5/24"},
    "08-04-2205-6/21": {"file": "08-04-2205-6/21", "transcription": "uputstvo-o-izmjeni-uputstva-o-refundaciji-08-04-2205-6-21"},
    "08-04-5545-3/22": {"file": "08-04-5545-3/22", "transcription": "odluka-o-izmjeni-odluke-clan-27-08-04-5545-3-22"},
}

LIST_TEXT = "lista-pomagala-6-21"
LIST_NOTES = [
    "The list (pp. 1334-1346) is the entry 'Lista', a table: one paragraph per device, its cells joined by ' | ' in the order of the "
    "first paragraph (number, code, name, specialist who proposes, age, quantity, period in months, the institute's share in KM, doctor "
    "who prescribes). Where a device has several age groups, each further group is a line of its own with age, quantity and period; the "
    "share and the doctor are one cell for all groups. Rows 67 and 68 (glasses): a line with a dioptre kind, its share and, where the "
    "table begins a new age group, that group; 'do 7' covers the first two lines, 'od 8 do 18' the last two. Row 36: one quantity for both "
    "ages. Row 84: the specialists' cell is shared with row 83. Empty cells are empty in the gazette. Divisions ('I - PROTEZE') are "
    "rows with an empty first cell, as printed.",
    "Kept as printed in the list: '24.' as the prescribing doctor of row 24, no doctor in row 47, codes '2.00.', '17.10.', "
    "'17.11.', '10.61' to '10.66', 'do 18' after 'do 12' (row 62), 'Ratardatio', 'IV iV'.",
]

_GAZETTE = "Službene novine Bosansko-podrinjskog kantona Goražde"
_CHECK = ("Search (2027-01-02): the text of the gazette's issues of 2016 to 16/26 on bpkg.gov.ba, in Latin and Cyrillic, and the "
          "institute's pages 'Odluke', 'Pravilnici i uputstva' and 'Liste'.")
# By whether the act is in the gazette.
COMMON_NOTES = {
    True: [_CHECK + " No other act that changes, corrects or ends this one was found.",
           "Source: the gazette pages the institute posts, with a text layer; running lines, enacting clause and signature left out, words "
           "divided at a line end joined, misprints kept. All letters and digits were compared with the page lines."],
    False: [_CHECK + " The act is in no issue, and no act that changes or ends it was found apart from those named above. An act "
            "kept off the site would not be seen this way.",
            "Recipe: scripts/corpus/bpk_health_insurance_bylaws.py (MH-3399). Heading, enacting clause and signature left out; misprints kept."],
}

_SCAN = "Text: transcribed by hand from the scan the institute posts, which has no text layer (scripts/corpus/transcribed/)."


def _own(number: str, date: str) -> str:
    return f"not published in a gazette (broj {number} od {date}; posted by the Zavod zdravstvenog osiguranja BPK Goražde)"


def _quarter(number: str, subject: str, last: int, notes: list[str], until: str = "31. 3. 2027") -> dict:
    return {
        "title": f"Odluka Upravnog odbora Zavoda zdravstvenog osiguranja Bosansko-podrinjskog kantona Goražde broj {number} ({subject})",
        "gazette": _own(number, "21. 12. 2026."), "file": number, "start": r"^Član 1\.", "end": r"^Predsjednik Upravnog odbora", "last": last,
        "notes": [
            f"Decision of the management board (1st session, 21. 12. 2026) under čl. 103 of the FBiH health insurance law; in force on adoption, "
            f"applied from 1. 1. to {until}. The act has no title of its own: the subject in brackets, and the full number, are "
            "from the institute's page 'Odluke'; the file prints 'Broj:08-04-4-2205- /26'.",
            *notes],
    }


ACTS = {
    "odluka-o-obimu-prava-osiguranih-lica-na-koristenje-ortopedskih-i-drugih-pomagala": {
        "title": "Odluka o obimu prava osiguranih lica na korištenje ortopedskih i drugih pomagala koja se obezbjeđuju na teret sredstava "
                 "Zavoda zdravstvenog osiguranja Bosansko-podrinjskog kantona Goražde",
        "gazette": f"{_GAZETTE} 6/21, 6/22, 5/24", "file": "6/21", "amended_by": ["6/22", "5/24"], "list": True,
        "published": {"issue": "6/21", "date": "2021-06-17", "source": "the issue's running line ('17. jun/lipanj 2021.')"},
        "start": r"^I – OSNOVNE ODREDBE", "end": r"^Broj:03-33-892/21", "last": 15,
        "parts": ("I – OSNOVNE ODREDBE", "II – NAČIN OSTVARIVANJA PRAVA NA POMAGALO", "III – PRELAZNE I ZAVRŠNE ODREDBE"),
        "fixes": [
            ("ko-\nrištenja", "korištenja"), ("orto-\npedskih", "ortopedskih"), ("stavom\n1. ovog", "stavom 1. ovog"),
            ("02.12.\n2016.godine", "02.12.2016.godine"), ("snagu 8.\n(osmog)", "snagu 8. (osmog)"),
            ("licu od strane\nZavoda.", "licu od strane Zavoda."), ("stomatologijespecijalista", "stomatologije-specijalista"),
            ("zdravstvenogo siguranja", "zdravstvenog osiguranja"), ("nasnagu", "na snagu"),
            ("II – NAČIN OSTVARIVANJA PRAVA\nNA POMAGALO", "II – NAČIN OSTVARIVANJA PRAVA NA POMAGALO"),
        ],
        "notes": [
            "The Government's decision 03-33-892/21 of 28. 5. 2021 (6/21, item 431, p. 1330), with the institute's two decisions that review "
            "its list applied by scripts/corpus/amend.py: 6/22 (item 589, 16. 6. 2022, in force on adoption) and 5/24 (item 612, 6. 5. 2024, "
            "applied from its publication). Not an official consolidated text.",
            "The reviews: čl. 2 of the decision lets the institute 'evaluate' the list at least once a year. Both were made by the institute's "
            "management board, not by the Government, and change amounts and wording.",
            "6/22 čl. 1 and 5/24 čl. 1 and the closing articles are not part of the text. 5/24 čl. 3, 4 … name the old amount with 'KM', "
            "which the list has only in its heading; the sign is not added.",
            "No article titles; the paragraphs are not numbered and are cited by position. Kept as printed: 'Ove Odluke', 'Ovog člana', 'redstava'. "
            "Two misplaced spaces are set right ('zdravstvenogo siguranja', čl. 12; 'nasnagu', čl. 15).",
        ]},
    "uputstvo-o-nacinu-i-postupku-za-odobravanje-izdavanja-ortopedskih-i-drugih-pomagala": {
        "title": "Uputstvo o načinu i postupku za odobravanje izdavanja ortopedskih i drugih pomagala koja se obezbjeđuju u Zavodu zdravstvenog "
                 "osiguranja Bosansko – podrinjskog kantona Goražde",
        "gazette": _own("01-33-2912/21", "5. 7. 2021."), "file": "01-33-2912/21", "start": r"^OPŠTE ODREDBE", "end": r"^Broj: D I R E K T O R", "last": 21,
        "parts": ("OPŠTE ODREDBE", "NAČIN I USLOVI OSTVARIVANJA PRAVA NA POMAGALA"),
        "fixes": [("tekstu:\nOdluka).", "tekstu: Odluka)."), ("iz člana 3.\nUputstva", "iz člana 3. Uputstva"), ("stavom\n1. ovog", "stavom 1. ovog"),
                  ("tekstu: Potvrda) Potvrda iz stava", "tekstu: Potvrda)\nPotvrda iz stava")],
        "notes": [
            "Instruction of the institute's director under čl. 13 of the decision on devices (6/21); in force on the day it was signed "
            "(čl. 21). Number and date are from the institute's page: the file leaves them blank.",
            "The two forms (čl. 5) are not in the file. It was written for the list of 6/21 before the reviews 6/22 and 5/24.",
        ]},
    "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad-na-teret-sredstava-zavoda-zdravstvenog-osiguranja": {
        "title": "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja "
                 "Bosansko-podrinjskog kantona Goražde",
        "gazette": _own("08-02-3-248/26", "3. 2. 2026."), "file": "08-02-3-248/26", "start": r"^Član 1\.", "end": r"^Dostava:", "last": 17,
        "fixes": [("januara\n2026.", "januara 2026.")],
        "notes": [
            "Rulebook of the management board (20th session, 3. 2. 2026) under čl. 46 st. (5), 47 st. (3) and 57 st. (3) of the FBiH health "
            "insurance law. It was adopted on 3. 2. 2026 and says it is in force from 1. 1. 2026 (čl. 17).",
            "It ends the decision 14-2906/09 of 31. 8. 2009 (čl. 16), which still governs the cases named in čl. 15; that decision was not found.",
            "The file's name calls it a decision ('Odluka'); the act calls itself a rulebook. The copy is not signed.",
            "Kept as printed: 'se valorizuje osnovica' (čl. 4 st. (1)), 'upititi' (čl. 6 st. (5)), 'ostvaruje … ostvaruje' (čl. 9 st. (2)). "
            "Unnumbered lines after a numbered paragraph (čl. 3, 6) stay in it.",
        ]},
    "pravilnik-o-uslovima-nacinu-koristenja-i-visini-naknade-troskova-prijevoza-sanitetskim-vozilom": {
        "title": "Pravilnik o uslovima, načinu korištenja i visini naknade troškova prijevoza sanitetskim vozilom",
        "gazette": _own("08-02-3-655/26", "1. 4. 2026."), "file": "08-02-3-655/26", "start": r"^DIO PRVI", "end": r"^Dostavljeno:", "last": 13,
        "parts": ("DIO PRVI - OSNOVNE ODREDBE", "DIO DRUGI - PRAVO NA SANITETSKI PRIJEVOZ", "DIO TREĆI - POSTUPAK OSTVARIVANJA PRAVA NA SANITETSKI PRIJEVOZ",
                  "DIO ČETVRTI – NAKNADA TROŠKOVA", "DIO PETI – ZAVRŠNE ODREDBE"),
        "fixes": [("(l) Ovim Pravilnikom", "(1) Ovim Pravilnikom")], "letters": [("(l) Ovim Pravilnikom", "(1) Ovim Pravilnikom")], "bullets": True,
        "notes": [
            "Rulebook of the management board (21st session, 1. 4. 2026) under čl. 50 st. (3) of the FBiH health insurance law; in force on "
            "adoption, applied from 1. 4. 2026 (čl. 13). Its number is from the institute's page: the file leaves it blank.",
            "It ends the rulebook 08-04-4-441/25 of 4. 3. 2025 and its amendment of 3. 2. 2026 (čl. 11); neither was found.",
            "The form PRS-1 (čl. 12) is not in the file. čl. 1 prints its first paragraph number as '(l)', read as '(1)'.",
            "Kept as printed: 'u visini 15% od cijene jedne litre goriva' (čl. 7 st. (2)); the two items there have a bullet, written '-'.",
        ]},
    "odluka-o-visini-uvjetima-i-nacinu-koristenja-naknade-za-putne-troskove": {
        "title": "Odluka o visini, uvjetima i načinu korištenja naknade za putne troškove",
        "gazette": _own("14-1961-4/18", "7. 6. 2018."), "file": "14-1961-4/18", "transcription": "odluka-o-naknadi-za-putne-troskove-14-1961-4-18", "last": 10,
        "notes": [
            "Decision of the management board (7th session, 7. 6. 2018) under čl. 50 st. 3 of the FBiH health insurance law; in force on "
            "adoption (čl. 10). It ends the decision 14-1756-2/18 of 22. 5. 2018 (čl. 9).", _SCAN,
            "Kept as printed: 'osigurane osoba', 'su upućena', 'iz člana 8.ove Odluke'.",
        ]},
    "uputstvo-o-nacinu-ostvarivanja-prava-na-refundaciju-troskova-na-ime-koristenja-zdravstvene-zastite": {
        "title": "Uputstvo o načinu ostvarivanja prava na refundaciju troškova na ime korištenja zdravstvene zaštite",
        "gazette": "not published in a gazette (broj 14-2861-2/16 od 8. 9. 2016., 08-04-2205-6/21 od 3. 6. 2021.; posted by the Zavod "
                   "zdravstvenog osiguranja BPK Goražde)",
        "file": "14-2861-2/16", "transcription": "uputstvo-o-refundaciji-troskova-14-2861-2-16", "last": 6, "amended_by": ["08-04-2205-6/21"],
        "notes": [
            "Instruction of the management board (5th session, 8. 9. 2016) under čl. 99 and 103 of the FBiH health insurance law, with its change "
            "08-04-2205-6/21 of 3. 6. 2021 (in force on adoption) applied by scripts/corpus/amend.py. Not an official consolidated text.",
            "The change deletes words and nothing else. What it leaves standing is kept as it is: 'Kantona, .' (čl. 2), 'zaštite, a .' and "
            "'nemaju paralelu i , a koji' (čl. 3, first and second item).",
            _SCAN + " The same for the change.",
            "čl. 3, third item, refers to 'člana 4. stav 1. alineja 2.', where there are no items; the second item of čl. 3 itself is about such medicines.",
        ]},
    "uputstvo-o-refundaciji-troskova-lijekova-za-osigurane-osobe-koje-boluju-od-malignih-bolesti": {
        "title": "Uputstvo o refundaciji troškova lijekova za osigurane osobe koje boluju od malignih bolesti",
        "gazette": _own("14-1974/18", "8. 6. 2018."), "file": "14-1974/18",
        "transcription": "uputstvo-o-refundaciji-troskova-lijekova-maligne-bolesti-14-1974-18", "last": 8,
        "notes": [
            "Instruction of 8. 6. 2018; in force on adoption (čl. 8). The heading names the management board ('UPRAVNI ODBOR'), the enacting "
            "clause and the signature the director, under čl. 27 of the institute's statute.", _SCAN,
            "Kept as printed: 'osigurane osoba' (čl. 1, no full stop at its end), 'Orginal', 'dosatvljaju'.",
        ]},
    "odluka-o-utvrdjivanju-kriterija-i-nacinu-ostvarivanja-prava-osiguranih-lica-na-lijecenje-u-inostranstvu": {
        "title": "Odluka o utvrđivanju kriterija i načinu ostvarivanja prava osiguranih lica na liječenje u inostranstvu",
        "gazette": _own("14-3113-4/19", "20. 9. 2019."), "file": "14-3113-4/19", "transcription": "odluka-o-lijecenju-u-inostranstvu-14-3113-4-19", "last": 5,
        "notes": [
            "Decision of the management board of 20. 9. 2019 under čl. 38a st. 3 of the FBiH rulebook on the manner of exercising rights from "
            "compulsory health insurance (31/02, 20/19); in force on adoption, applied from 1. 10. 2019 (čl. 5). The copy bears no signature.",
            _SCAN, "Kept as printed: 'se utvrđuju se' (čl. 1), 'iscrpljenje' (čl. 3); the last document of čl. 3 has no dash of its own.",
        ]},
    "odluka-o-nacinu-i-postupku-koristenja-zdravstvene-zastite-osiguranih-lica-iz-federacije-bih-na-teritoriji-drugog-entiteta-odnosno-distrikta-brcko-bih": {
        "title": "Odluka o načinu i postupku korištenja zdravstvene zaštite osiguranih lica iz Federacije BiH, na teritoriji drugog entiteta "
                 "odnosno distrikta Brčko BiH",
        "gazette": _own("08-04-4-…/25", "8. 1. 2025."), "file": "08-04-4-/25", "start": r"^Član 1\.", "end": r"^PREDSJEDNIK UPRAVNOG ODBORA", "last": 8,
        "notes": [
            "Decision of the management board (1st telephone session, 8. 1. 2025) under čl. 99 of the FBiH health insurance law, made after the "
            "agreement on care outside one's entity was terminated by the statement 01/004-3780/24 of 23. 9. 2024; in force on adoption (čl. 8). "
            "The file leaves part of its number blank ('08-04-4- /25').",
            "čl. 4 cites 'člana 2. stav 1. tačka a)'; čl. 2 has one item, with a dash.",
        ]},
    "odluka-o-koristenju-hitne-zdravstvene-zastite-studenata-za-vrijeme-skolovanja-u-inostranstvu-odnosno-na-razmjeni-studenata": {
        "title": "Odluka o korištenju hitne zdravstvene zaštite studenata za vrijeme školovanja u inostranstvu, odnosno na razmjeni studenata",
        "gazette": _own("08-04-4-1917/24", "18. 12. 2024."), "file": "08-04-4-1917/24", "start": r"^Član 1\.", "end": r"^PREDSJEDNIK UPRAVNOG ODBORA", "last": 3,
        "notes": ["Decision of the management board (3rd session, 17. 12. 2024; dated 18. 12. 2024) under the treaties on social insurance and the FBiH "
                  "rulebook 31/02; in force on adoption (čl. 3)."]},
    "uputstvo-o-utvrdjivanju-prava-osiguranih-osoba-na-medicinsku-rehabilitaciju-kao-nastavak-bolnickog-lijecenja": {
        "title": "Uputstvo o utvrđivanju prava osiguranih osoba na medicinsku rehabilitaciju kao nastavak bolničkog liječenja, uvjetima i "
                 "postupku za ostvarivanje tog prava",
        "gazette": _own("01-02-94/20", "8. 1. 2020."), "file": "01-02-94/20", "transcription": "uputstvo-o-medicinskoj-rehabilitaciji-01-02-94-20", "last": 15,
        "notes": [
            "Instruction of the institute's director of 8. 1. 2020 under the FBiH decision on the basic package of health rights (21/09) and čl. 27 "
            "of the institute's statute; in force on adoption (čl. 15). It ends the instruction 14-I-1767/18 of 25. 5. 2018 (čl. 14).", _SCAN,
            "Paragraphs numbered '1.', '2.' in čl. 2, 6, 9 and 10. Kept as printed: 'transplatacija', 'kongentalna'; the line 'priložena sljedeća "
            "medicinska dokumentacija' (čl. 2) continues the third item.",
        ]},
    "odluka-o-utvrdjivanju-osnovice-i-stope-doprinosa-za-obavezno-zdravstveno-osiguranje-lica-po-clanu-27-zakona-o-zdravstvenom-osiguranju": {
        "title": "Odluka o utvrđivanju osnovice i stope doprinosa za obavezno zdravstveno osiguranje lica po članu 27. Zakona o zdravstvenom osiguranju",
        "gazette": "not published in a gazette (broj 08-04-249-1-4/20 od 24. 1. 2020., 08-04-5545-3/22 od 12. 10. 2022.; posted by the Zavod "
                   "zdravstvenog osiguranja BPK Goražde)",
        "file": "08-04-249-1-4/20", "transcription": "odluka-o-osnovici-i-stopi-doprinosa-clan-27-08-04-249-1-4-20", "last": 5,
        "amended_by": ["08-04-5545-3/22"],
        "notes": [
            "Decision of the management board (3rd session, 24. 1. 2020), applied from 1. 2. 2020 until the canton's Assembly decides on bases and "
            "rates (čl. 3), with its change 08-04-5545-3/22 of 12. 10. 2022 (an account number; in force on adoption) applied by "
            "scripts/corpus/amend.py. Not an official consolidated text. No article says when it enters into force.",
            "It ends the decision 14-1598-9a)/14 of 13. 5. 2014 (čl. 5). No decision of the Assembly on bases and rates was found in the "
            "issues of 2016 to 16/26.", _SCAN + " The same for the change.",
        ]},
    "odluka-08-04-2205-2-26-refundacija-bezglutenskog-brasna": _quarter("08-04-2205-2/26", "celijakija – bezglutensko brašno", 7, [
        "čl. 2, 4 and 5 cite articles of the decision as 'tačka', and čl. 3 cites čl. 1 'ovog Zaključka'; kept as printed."]),
    "odluka-08-04-2205-3-26-nabavka-bioloske-terapije": _quarter("08-04-2205-3/26", "biološka terapija", 2, [
        "The period is one month, unlike the other four decisions of the day ('od 01.01. do 31.01.2027. godine', čl. 2)."], "31. 1. 2027"),
    "odluka-08-04-2205-4-26-transmiteri-i-senzori-za-mjerenje-secera": _quarter("08-04-2205-4/26", "senzori za glukozu", 4, [
        "Kept as printed: 'kontinuairano' (čl. 1)."]),
    "odluka-08-04-2205-5-26-prenatalni-test": _quarter("08-04-2205-5/26", "prenatalni test", 3, []),
    "odluka-08-04-2205-6-26-clexane-ampule": _quarter("08-04-2205-6/26", "Clexane", 3, []),
}
