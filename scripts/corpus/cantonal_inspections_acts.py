"""Issues, settings and notes of the acts that cantonal_inspections.py ingests (MH-3211)."""
ZDK = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
TK = "https://skupstinatk.gov.ba/Dokumenti/sl_novine/"
BPK = "https://bpkg.gov.ba/media/images/"

# (act, issue): "pages" are the PDF pages that print the act, first and last; "day" is the masthead's date line (Goražde)
ISSUES = {
    ("usk", "3/21"): {
        "url": "https://www.sluzbeniglasnikusk.com/do.php?form=download&id=530", "file": "unsko-sanski_3-2021.pdf",
        "pages": (1, 46), "date": "2021-01-18", "masthead": "Ponedjeljak, 18. januar 2021. … Godina XXV - Broj 3",
        "sha256": "a3af65af9bfc304d228d93f3a15a2b2a211086bbbcb41dd41593d28bbf573ad6"},
    ("zp", "9/13"): {
        "url": "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx", "file": "nn-zp-2013-09.pdf",
        "drive": ("2010-2019", "2013", "Narodne Novine NN Broj 9-13.pdf"),
        "pages": (35, 62), "date": "2013-11-20", "masthead": "Godina 18 Broj 9 Orašje, 20. studeni 2013. godine",
        "sha256": "afbb50794b55cf0f973658648131b92c2b5092b429bc7a78aa8db4f4b9bd44c7"},
    ("tk", "12/20"): {
        "url": TK + "2020/Sluzbene%20noviniTKbr12avgust2020.pdf", "file": "tuzlanski_12-2020.pdf",
        "pages": (1, 25), "date": "2020-08-07",
        "masthead": "ГОДИНА 27 • ТУЗЛА, ПЕТАК, 07. АВГУСТ 2020. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 12",
        "sha256": "1588ac9c2ba6af1f4af6f40553391b87a166cf39be410d45bd8be9882c1708f0"},
    ("tk", "1/22"): {
        "url": TK + "2022/SluzbenenovineTKbr.1-22.pdf", "file": "tuzlanski_1-2022.pdf", "pages": (1, 6),
        "sha256": "bb61e65096e241205dc56ff54e1de8a307311ac2e4d0f341639014b01ff3e56c"},
    ("tk", "5/22"): {
        "url": TK + "2022/SluzbennovineTKBR5-2022.pdf", "file": "tuzlanski_5-2022.pdf", "pages": (12, 13),
        "sha256": "de557ba6a7a423701c2b2d9e7e6f33417ae7aec33d5527ef95b48acb94702dd9"},
    ("tk", "11/22"): {
        "url": TK + "2022/Sluzbenenovine11-22%D1%98uni2022WEB.pdf", "file": "tuzlanski_11-2022.pdf", "pages": (6, 7),
        "sha256": "17be3f9c4b27c68c7fefebee9e725a6a2153dfd9bdab3d779e8752ea4dc29e7d"},
    ("zdk", "6/11"): {
        "url": ZDK + "7241", "file": "slzdk-06-2011-bs.pdf", "pages": (1, 20), "date": "2011-05-13",
        "masthead": "Godina XVI - Broj 6 ZENICA, petak, 13.05.2011.",
        "sha256": "88532eeadcf0d22536be98440ac49b295494f93c6d3bcc64da86baf2dc41b698"},
    ("zdk", "15/21"): {
        "url": ZDK + "7617", "file": "slzdk-15-2021-bs.pdf", "pages": (1, 2),
        "sha256": "723269a2057b0276bb50855a151378109d101885914cf1754b9be52da977faa5"},
    ("zdk", "18/24"): {
        "url": ZDK + "7761", "file": "slzdk-18-2024-bs.pdf", "pages": (1, 4),
        "sha256": "d9bb9912f9f4c2cf03b1658e094edbdaf25531f54f3b3ad52b7daae7f1caf082"},
    ("zdk", "10/25"): {
        "url": ZDK + "7799", "file": "slzdk-10-2025-bs.pdf", "pages": (1, 2),
        "sha256": "074c93587b6fe53a6ac21a3e82191ac805cd9865222c34a0c5f3a2a25412b5ee"},
    ("bpk", "13/15"): {
        "url": BPK + "2011/07/novine-13-151.pdf", "file": "sluzbene-novine-bpk-13-2015.pdf", "pages": (7, 60),
        "date": "2015-12-31", "day": "31. decembar/prosinac 2015.",
        "masthead": "Godina XVIII–Broj 13, 31.decembar/prosinac 2015.",
        "sha256": "3d987065e080f7fa160a201182a747581717c75908ac5c65ff470df38f9096b0"},
    ("bpk", "5/22"): {
        "url": "https://www.bpkg.gov.ba/dokumenti/novine-05-22.pdf", "file": "sluzbene-novine-bpk-05-2022.pdf",
        "pages": (1, 3), "day": "03. јун/липањ 2022.",
        "sha256": "c9fe8d9636257372330aecb6b8c54d5905af00170b2984b3906da1f8692f3849"},
    ("bpk", "5/23"): {
        "url": "https://www.bpkg.gov.ba/media/images/2023/05/Broj-5.pdf", "file": "sluzbene-novine-bpk-05-2023.pdf",
        "pages": (1, 3), "day": "05. мај/свибањ 2023.",
        "sha256": "d7548f5942fdad56160eeb60f7f5cdcd5aa4dc4a6631420828fc4eab246db9ae"},
}

ACTS = {
    "usk": {
        "canton": "canton-unsko-sanski", "slug": "zakon-o-inspekcijama-unsko-sanskog-kantona", "expected": 176,
        "title": "Zakon o inspekcijama Unsko-sanskog kantona", "issue": "3/21",
        "title_lines": ("ZAKON", "O INSPEKCIJAMA UNSKO-SANSKOG", "KANTONA"), "end": "Broj:",
        "joins": (("rješenja, veterinarsko", "- sanitarne"), ("(član 108. stavovi", "(2) i (3)).")),
        "fixes": (("radno- pravnog", "radno-pravnog"),),
        # chapter II of part five covers all its headings by inspection
        "retitled": (("čl. 42", "čl. 42", "INSPEKCIJA KANTONALNA", "INSPEKCIJA / KANTONALNA"),
                     ("čl. 43", "čl. 63", "DJELOKRUG / ", "DJELOKRUG / POGLAVLJE II. DJELOKRUG RADA INSPEKCIJA / "))},
    "zp": {
        "canton": "canton-posavski", "slug": "zakon-o-inspekcijama-zupanije-posavske", "expected": 157, "by_position": True,
        "title": "Zakon o inspekcijama Županije Posavske", "issue": "9/13",
        "title_lines": ("ZAKON", "o inspekcijama Županije Posavske"), "end": "Bosna Hercegovina",
        "joins": (("vršenju inspekcijskog nadzora", "(članak 61. stavak 1.)"), ("predmet prekršaja", "(članak 116. stavak 2.)")),
        "sections": (
            "Prava i obveze subjekta nadzora", "Postupak inspekcijskog nadzora", "Upravne i druge mjere",
            "Upravna mjera privremene zabrane rada",
            "Upravna mjera privremenog oduzimanja, stavljanja pod nadzor, prodaje i uništenja predmeta prekršaja",
            "Dostava pismena u inspekcijskom nadzoru", "Pravni lijekovi protiv rješenja i zaključaka inspektora",
            "Izvršenje upravnih mjera"),
        "untitled": tuple(f"čl. {n}" for n in (
            61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 74, 75, 78, 79, 82, 83, 89, 93, 94, 97,
            101, 107, 109, 110, 111, 112, 113, 115, 116, 117, 118, 119, 124, 127, 128, 129, 133, 139, 141, 142, 146, 147, 155))},
    "tk": {
        "canton": "canton-tuzlanski", "slug": "zakon-o-inspekcijama-tuzlanskog-kantona", "expected": 175,
        "title": "Zakon o inspekcijama Tuzlanskog kantona", "issue": "12/20",
        "title_lines": ("З А К О Н", "О ИНСПЕКЦИЈАМА ТУЗЛАНСКОГ КАНТОНА"), "end": "Босна и Херцеговина",
        "joins": (("55. и 62.", "Закона о прекршајима"), ("мјера (члан", "16. став (2)),")),
        # the numbered headings by inspection stand under part V
        "retitled": (("čl. 41", "čl. 63", "", "V. ИНСПЕКЦИЈЕ И ЊИХОВ ДЈЕЛОКРУГ / "),
                     ("čl. 51", "čl. 51", "ТУРИСТИЧКО- УГОСТИТЕЉСКА", "ТУРИСТИЧКО-УГОСТИТЕЉСКА")),
        "published_in": ("1/22", "5/22", "11/22"),
        "amendments": {
            "1/22": {"title_lines": ("Z A K O N", "O IZMJENAMA I DOPUNAMA ZAKONA O", "INSPEKCIJAMA TUZLANSKOG KANTONA"),
                     "end": "Bosna i Hercegovina"},
            "11/22": {"title_lines": ("З А К О Н", "о измјени и допунама Закона о инспекцијама Тузланског кантона"),
                      "end": "БОСНА И ХЕРЦЕГОВИНА"}}},
    "zdk": {
        "canton": "canton-zenicko-dobojski", "slug": "zakon-o-inspekcijama-zenicko-dobojskog-kantona", "expected": 123,
        "title": "Zakon o inspekcijama Zeničko-dobojskog kantona", "issue": "6/11", "divides": True,
        "title_lines": ("Z A K O N", "O INSPEKCIJAMA ZENIČKO-DOBOJSKOG", "KANTONA"), "end": "Broj:",
        "amendments": {
            "15/21": {"title_lines": ("Z A K O N", "O IZMJENAMA ZAKONA O INSPEKCIJAMA", "ZENIČKO-DOBOJSKOG KANTONA"), "end": "Broj:",
                      "compounds": ("turističko-ugostiteljska",)},
            "18/24": {"title_lines": ("Z A K O N", "O IZMJENAMA I DOPUNAMA ZAKONA", "O INSPEKCIJAMA ZENIČKO-DOBOJSKOG", "KANTONA"), "end": "Broj:"},
            "10/25": {"title_lines": ("Z A K O N", "O IZMJENAMA I DOPUNAMA ZAKONA", "O INSPEKCIJAMA ZENIČKO-DOBOJSKOG", "KANTONA"), "end": "Broj:"}}},
    "bpk": {
        "canton": "canton-bosansko-podrinjski", "slug": "zakon-o-inspekcijama-u-bosansko-podrinjskom-kantonu-gorazde",
        "expected": 181, "title": "Zakon o inspekcijama u Bosansko-podrinjskom kantonu Goražde", "issue": "13/15", "divides": True,
        "title_lines": ("Z A K O N", "O INSPEKCIJAMA U BOSANSKO-", "PODRINJSKOM KANTONU", "GORAŽDE"), "end": "Broj:",
        "joins": (("(Potvrda o uspješnosti u radu", "- certifikat)"),),
        "amendments": {
            "5/22": {"title_lines": ("З А К О Н", "О ДОПУНИ ЗАКОНА О", "ИНСПЕКЦИЈАМА У БОСАНСКО-", "ПОДРИЊСКОМ КАНТОНУ", "ГОРАЖДЕ"), "end": "Број:"},
            "5/23": {"title_lines": ("З А К О Н", "О ДОПУНИ ЗАКОНА О", "ИНСПЕКЦИЈАМА У БОСАНСКО-", "ПОДРИЊСКОМ КАНТОНУ", "ГОРАЖДЕ"), "end": "Број:"}}},
}

NOTES = {
    "usk": [
        "Original text: 3/21 of 18. 1. 2021 (item 18; adopted at the Assembly's 14th regular session, Broj: 01-02-1-284/20 of 17. 12. "
        "2020); in force on the eighth day after publication (čl. 176: 26. 1. 2021). It ends the Zakon o kantonalnim inspekcijama "
        "Unsko-sanskog kantona (12/11, 3/13; čl. 175), which was not read.",
        "Divisions: chapter II of part five has one heading in capitals for each inspection (čl. 42 to 61) and two more (čl. 62 and 63); "
        "each stands in 'part' after the chapter. čl. 125 st. (2) has lettered points a) to c) with numbered items below them.",
        "Printed as published: čl. 175 without a closing full stop; čl. 167 st. (1) d) 'članom 76.;'; čl. 168 st. (1) prints one point, a), only.",
        "Amendment check (2027-01-02, MH-3211): the gazette archive (sluzbeniglasnikusk.com) has no issue after id 739 (29/26); the contents of "
        "every issue it gives were searched (MH-3011) and no later act on this law was found.",
    ],
    "zp": [
        "Original text: 9/13 of 20. 11. 2013 (from p. 581; adopted by the Assembly on 12. 11. 2013, Broj 01-02-91/13); in force on the eighth day after "
        "publication (čl. 157: 28. 11. 2013). Source: the issue in the gazette archive the Government links (a Proton Drive share, "
        "scripts/corpus/proton_drive.py).",
        "The law numbers no paragraph and cites them by position ('stavka 1. ovog članka'), so each paragraph is one entry and its points "
        "stay with it. Article titles are printed without brackets; 45 articles have none. The headings inside part VI, which the law prints "
        "without a number between two articles, are 'section'; čl. 54 to 60 stand before the first of them.",
        "Printed as published, not corrected: čl. 17 'oćinskom'; čl. 23 'vodoprivredu.veterinarstvo,građevinarstvo', 'tuirizam'; čl. 133 "
        "'subjetku'; čl. 145 'oneomoguči', 'nedležnu', 'kojo', 'članak.61.stavak 2. 3. 4. i 5.'. čl. 2 item 5) has a heading of its own and "
        "points a) to c) under it.",
        "Amendment check (2027-01-02, MH-3211): the yearly registers and the text of every issue in the archive to 14/26 were searched for acts on "
        "inspection (MH-3011), and 15/26 here: no amendment.",
    ],
    "tk": [
        "Original text: 12/20 of 7. 8. 2020 (Serbian edition, Cyrillic, item 735, p. 1183; adopted 27. 7. 2020, Broj: 01-02-359-14/18); in force on the "
        "eighth day after publication (čl. 175: 15. 8. 2020). It ends the law of the same title, consolidated text 10/12, 13/15 and 9/16 (čl. 174). "
        "Amended by 1/22 of 18. 2. 2022 (Croatian edition, item 1; adopted 31. 1. 2022, Broj: 01-02-586-10/21; čl. 17: eighth day, 26. 2. 2022) and "
        "11/22 of 16. 6. 2022 (Serbian edition, item 483; adopted 7. 6. 2022, Broj: 01-02-344-5/22; čl. 3: next day, 17. 6. 2022). 5/22 of 31. 3. 2022 "
        "(p. 508) corrects only the preamble of 1/22 (the session's date: 31. 1. 2022, not 31. 12. 2021), so it changes no text here.",
        "Each amendment keeps the language and script of the edition it was read in, so words of 1/22 stand in Croatian, in Latin script, inside "
        "the Serbian text (čl. 12, 24, 33, 34, 40, 45, 57 to 59, 63, 95a to 95d, 106 and 165): 'inspekcija za naobrazbu i znanost' is the "
        "inspection for education and science, 'ravnatelj Kantonalne uprave' the 'директор Кантоналне управе'. No other edition of 1/22 was read.",
        "How 1/22 and 11/22 were read: new points are set as quoted, without the separators of the list around them (1/22 puts a comma or a "
        "full stop after none or all of them: čl. 33 a), h), čl. 34, čl. 40 r), s)); the renumbered points keep their Cyrillic letters; 1/22 čl. 2 "
        "changes 'program' to 'plan' in čl. 24 st. (1) in the case of the place. čl. 34 s) of 1/22 stood from 26. 2. 2022 to 16. 6. 2022, when 11/22 "
        "put three inspectors for education in its place.",
        "Provisions of 11/22 that change no text, kept out of the articles: čl. 2: '(1) У року од 30 дана од дана ступања на снагу овог закона, "
        "Кантонална управа ускладиће Правилник о унутрашњој организацији и друге опште акте са одредбама овог закона, те унутар инспекције за "
        "образовање и науку извршити распоред инспектора за образовање и науку затечених у радном односу у моменту ступања на снагу овог закона на "
        "одговарајућа радна мјеста. (2) Након распоређивања инспектора у складу са ставом (1) овог члана, Кантонална управа ће покренути поступак "
        "попуњавања систематизованих упражњених радних мјеста унутар инспекције за образовање и науку, тако да свака позиција инспектора из области "
        "образовања и науке буде заступљена са минимално једним инспектором.'",
        "Printed as published: čl. 57a r) 'kantontonalnog'; čl. 59 g) 'medicinskih otpadom'; čl. 63 st. (3) 'до159.'.",
        "Amendment check (2027-01-02, MH-3211): the gazette's yearly registers for 2022 to 2025 and the issues 1/26 to 14/26, the latest on "
        "skupstinatk.gov.ba, were searched: 1/22, 5/22 and 11/22 only.",
    ],
    "zdk": [
        "Original text: 6/11 of 13. 5. 2011 (item 131, p. 433; 6th session, 4. 5. 2011, Broj: 01-02-11809/11); in force on the eighth day after publication "
        "(čl. 123: 21. 5. 2011). Amended by 15/21 of 4. 10. 2021 (item 435; 38th session, 29. 9. 2021; in force 12. 10. 2021), 18/24 of 26. 9. 2024 (item "
        "835; 30th session, 17. 9. 2024; in force 4. 10. 2024) and 10/25 of 9. 7. 2025 (item 665; 41st session, 30. 6. 2025; in force 17. 7. 2025), each on "
        "the eighth day after publication and without a transitional provision.",
        "How the amendments were read: 18/24 čl. 11 replaces 'po pismenom nalogu direktora' in čl. 49 st. (1) n) by 'uz prethodno pribavljen nalog "
        "nadležnog suda.'; the full stop inside the quotation was left out, because the sentence goes on, and the law prints 'Direktora'. čl. 19 "
        "deletes the words from 'osim u slučajevima' in čl. 90 st. (2) a) and b); the comma before them went too. New paragraphs and articles end as quoted, "
        "so čl. 25 st. (4), 29, 56 st. (7), 82 st. (1) and 84 st. (4) have no full stop. In čl. 116 st. (1) point i) keeps the full stop it had as the last one.",
        "Printed as published: čl. 19 c) 'kantonalno tržišno-turističko-ugostiteljski inspektor'; čl. 30a, whose title has a space before the bracket, 'djelatnosti "
        "koja podliježu'; čl. 56 st. (8) 'dostavi'. 15/21 merged the market and tourism inspections in čl. 17 and 19, but made the chief inspector in čl. 18 b) "
        "'glavni kantonalni tržišni inspektor'.",
        "Amendment check (2027-01-02, MH-3211): the text of the issues of 2007 to 30/26 on zdk.ba was searched for acts on this law: 15/21, 18/24 and 10/25 only.",
    ],
    "bpk": [
        "Original text: 13/15 of 31. 12. 2015 (item 688, p. 2143, Croatian; adopted 30. 12. 2015, Broj: 01-02-1011/15); in force on the eighth day "
        "after publication (čl. 181: 8. 1. 2016). It ends 'svi kantonalni zakoni koji reguliraju inspekcijski nadzor' (čl. 179). Amended by 5/22 of 3. 6. 2022 (item "
        "374, Serbian, Cyrillic; adopted 31. 5. 2022, Broj: 01-02-284/22; čl. 3: next day, 4. 6. 2022), which inserts čl. 124a, and 5/23 of 5. 5. 2023 (item 297, Serbian, "
        "Cyrillic; adopted 25. 4. 2023, Broj: 01-02-289/23; čl. 2: eighth day, 13. 5. 2023), which adds st. (3) to čl. 169. Both keep the script of their issue.",
        "1/25 is not an amendment: it prints the judgment of the Constitutional Court of the Federation U-55/23 of 13. 12. 2024, on another law, "
        "which quotes čl. 6 and 53 and the amendment in 5/23.",
        "Provision of 5/22 that changes no text, kept out of the articles: čl. 2: 'Директор Кантоналне управе дужан је у року од 30 (тридесет) дана од "
        "дана ступања на снагу овог Закона донијети пропис о начину печаћења и начинима других облика затварања пословних просторија у којима је "
        "одређена забрана рада, који ће се ускладити са одредбама овог Закона.'",
        "Numbering as printed: two parts are 'DIO DEVETI' (čl. 142 to 159 and 160 to 166); čl. 169 has an unnumbered paragraph before "
        "st. (1) to (3), and st. (1) cites 'stavka (1) ovog članka', by which it means that first one; čl. 35 st. (8) cites 'stavka 8.' for the special "
        "programme of st. (7). čl. 124.a of 5/22 is čl. 124a here; the sentence on the appeal under its st. (2) has no number.",
        "Printed as published: čl. 35 st. (5) 'stanju u oblastima' (without 'O'); čl. 123 st. (2) 'djelašnošću'; čl. 169 st. (2) 'spekcijski nadzor'; 'izviješće' beside 'izvješće'; "
        "čl. 32 'veterinsrsko-zdravstvenih'.",
        "Amendment check (2027-01-02, MH-3211): the full text of all 163 issues the gazette's page links, 13/15 to 16/26, was s"
        "earched for titles of acts on this law: 13/15, 5/22 and 5/23 only.",
    ],
}
