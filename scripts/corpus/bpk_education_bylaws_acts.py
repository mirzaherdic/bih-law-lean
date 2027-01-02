"""The acts of bpk_education_bylaws.py (MH-3208): issues, pages, titles and notes."""

_URL = "https://bpkg.gov.ba/media/images/"

# Each issue: its file on bpkg.gov.ba, its date and masthead, and the SHA-256 of the file read.
ISSUES = {
    "1/16": (_URL + "2011/07/novine-1-161.pdf", "2016-01-15", "Година XIX– Брoj 1, 15. јануар/сијечањ 2016.",
             "c290baf83d30850999e7964bb3969c8056154e95555efefd01a951258ddedd26"),
    "11/19": (_URL + "2011/07/novine-11-19.pdf", "2019-08-05", "Godina XXII–Broj 11, 05. august/kolovoz 2019.",
              "eaf76d953ed767a1c46a45bbf049dd9cc9dd6ed3c20f9a8c76bedd54f70cf285"),
    "1/20": (_URL + "2011/07/novine-01-20.pdf", "2020-01-16", "Godina XXIII–Broj 1, 16. januar/siječanj 2020.",
             "cf033781a5e02fbcadfa87376db93179c0e1ea77d02a8f29d4a1a3e955deefa1"),
    "3/21": (_URL + "2021/04/novine-03-21.pdf", "2021-03-26", "Godina XXIV–Broj 3, 26. mart/ožujak 2021.",
             "55678c6da8682c30bd10ef6d584cf00ce5dd032d2274dfb1b36cf7700b36b377"),
    "4/24": (_URL + "2011/07/Broj-4.pdf", "2024-04-30", "Година XXVII Број 4, 30. април/травањ 2024.",
             "be7a2062e64eee58a00d817d2fcf4e2f1d1c1e895a913f97fa61e120579a3be9"),
    "5/26": (_URL + "2011/07/novine-5-26.pdf", "2026-05-19", "Godina XXIX Broj 5, 19. maj/svibanj 2026.",
             "ce615eb2e212c444330c219bbf3f6e272ca0ec950b619b4c7b585dd167675101"),
    "8/26": (_URL + "2026/07/novine-8-26.pdf", "2026-07-06", "Godina XXIX Broj 8, 6. jul/srpanj 2026.",
             "c0eef1d1260c1549082be5dff63abdff7123115e1db2a6df024e4653b6dcfea9"),
    "12/26": (_URL + "2011/07/novine-12-26.pdf", "2026-10-28", "Година XXIX– Брoj 12, 28. октобар/листопад 2026.",
              "5679eefa42df350f470cd3349a6b6a1aee9b161f15c33ac26820f6c7cf5bbff4"),
}

# The amending acts: the issue, the pages (1-based) and the line each starts at.
AMENDING = {
    "3/21": {"issue": "3/21", "pages": (158, 159), "title": "Izmjene 3/21", "start": r"V \(PETOG\) STEPENA", "latin": True},
    "4/24": {"issue": "4/24", "pages": (236, 239), "title": "Измјене 4/24", "start": r"О ИЗМЈЕНАМА И ДОПУНАМА$",
             "fixes": (("штам-пају", "штампају"),)},
    "8/26": {"issue": "8/26", "pages": (188, 189), "title": "Izmjene 8/26", "start": r"O IZMJENI PRAVILNIKA O$", "latin": True},
}

COMMON_NOTES = [
    "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde that the Government of the canton posts on "
    "bpkg.gov.ba ('Službene novine BPK Goražde', https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/, one PDF "
    "per issue). The recipe scripts/corpus/bpk_education_bylaws.py checks each file's SHA-256.",
    "Text as extracted: the issue's text layer; masthead, running lines, the enacting clause above the title and the signature are "
    "left out; line-end hyphens decided word by word; misprints kept. Letters of the other script that look the same (a Cyrillic "
    "'ј' in a Latin word) are read in the script of the word. All letters and digits of the act as published were compared with "
    "the page lines before any joining: none is missing or added. Unnumbered lines under a numbered paragraph stay in it.",
    "Amendment check (2027-01-01): the gazette's issues of 2015 to 16/26 on bpkg.gov.ba (the last one posted) were searched, in "
    "Latin and Cyrillic, for rulebooks and corrections on adult education, the fifth degree and higher education: 51 issues "
    "whole, the others by their contents pages. 4/16 and 7/16 are mostly scans without a text layer and could not be searched.",
]

ACTS = {
    "pravilnik-o-nacinu-provjere-i-verifikacije-poslodavaca-kod-kojih-se-obavlja-praktican-rad": {
        "title": "Правилник о начину провјере и верификације послодаваца код којих се обавља практичан рад, садржини и начину "
                 "вођења јединственог регистра послодаваца",
        "issue": "1/16", "item": 101, "pages": (187, 191), "start": r"О НАЧИНУ ПРОВЈЕРЕ И$", "last": 14, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 1/16 (item 101, Broj: "
            "10-38-4073/15 of 31. 12. 2015; in force on adoption, čl. 14). In Cyrillic.",
            "No act ending or amending it was found; 1/20, which replaced four of the rulebooks printed with it in 1/16, does "
            "not name it.",
        ]},
    "pravilnik-o-uslovima-i-nacinu-obuke-odraslih-u-cilju-odgovora-na-hitne-potrebe-trzista-rada": {
        "title": "Правилник о условима и начину обуке одраслих у циљу одговора на хитне потребе тржишта рада",
        "issue": "1/16", "item": 102, "pages": (191, 195), "start": r"О УСЛОВИМА И НАЧИНУ ОБУКЕ$", "last": 16, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 1/16 (item 102, Broj: "
            "10-38-4074/15 of 31. 12. 2015; in force on the eighth day after publication, čl. 16). In Cyrillic.",
            "No act ending or amending it was found. Its čl. 13 refers to the documentation rulebook by title only (1/16, "
            "since replaced by 1/20, 11/23 and 4/24).",
        ]},
    "pravilnik-o-postupku-odobravanja-izvodjenja-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o postupku odobravanja izvođenja programa obrazovanja odraslih", "latin": True,
        "issue": "1/20", "item": 81, "pages": (80, 85), "joined": ("Zakona.",), "start": r"O POSTUPKU ODOBRAVANJA$", "last": 20, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 1/20 (item 81, Broj: "
            "10-38-3519/19 of 31. 10. 2019; in force on adoption, čl. 20). It ends the rulebook 1/16, 4/18 (čl. 19).",
            "Kept as printed: čl. 14 st. (1) cites the commission 'iz člana 10. stav (5)'; it is in čl. 13 st. (5).",
        ]},
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-organizatora-obrazovanja-odraslih": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra organizatora obrazovanja odraslih",
        "latin": True,
        "issue": "1/20", "item": 82, "pages": (85, 88), "joined": ("1. koji je", "2. koji je", "Registra vrši se"), "start": r"O POSTUPKU UTVRĐIVANJA$", "last": 12, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 1/20 (item 82, Broj: "
            "10-38-3518/19 of 31. 10. 2019; in force on the eighth day after publication, čl. 12). It ends the rulebook 1/16, "
            "4/18 (čl. 11).",
            "Not ingested: obrazac 1. and 2. (čl. 7; PDF pages 89–94); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-standardima-i-normativima-te-nacinu-i-postupku-utvrdjivanja-ispunjenosti-uvjeta-za-izvodjenje-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o standardima i normativima, te načinu i postupku utvrđivanja ispunjenosti uvjeta za izvođenje "
                 "programa obrazovanja odraslih", "latin": True,
        "issue": "1/20", "item": 84, "pages": (128, 135), "fixes": (("an-gažman", "angažman"),), "start": r"O STANDARDIMA I$", "last": 22, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 1/20 (item 84, Broj: "
            "10-38-3517/19 of 31. 10. 2019; in force on adoption, čl. 22). It ends the rulebook 4/18 (čl. 21), which had "
            "ended that of 1/16.",
            "Kept as printed: in čl. 15 st. (3) the label 'c)' stands in the middle of the word 'osnivanja' of item b), so "
            "items b) and c) are one item of the sense; čl. 6 st. (1) c) runs two items together.",
        ]},
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-i-cuvanja-andragoske-dokumentacije-i-evidencije": {
        "title": "Правилник о садржају и начину вођења и чувања андрагошке документације и евиденције",
        "issue": "4/24", "item": 528, "pages": (240, 259), "joined": ("(ЈМБ);", "2024. године."),
        "numerals": ("čl. 9",), "fixes": (("практичне наста ве", "практичне наставе"),),
        "parts": ("УПРАВЉАЊЕ ПОДАЦИМА И ЧУВАЊЕ", "ЗАВРШНЕ ОДРЕДБЕ"), "start": r"О САДРЖАЈУ И НАЧИНУ ВОЂЕЊА$", "last": 40, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 4/24 (item 528, Broj: "
            "10-34-1358/24 of 3. 4. 2024; in force on the day after publication, čl. 40). In Cyrillic; the gazette prints the "
            "word 'ПРИЈЕДЛОГ' above the title. It ends the rulebook 11/23 (item 961; čl. 39), which had ended that of 1/20 "
            "(item 86), which had ended that of 1/16.",
            "Kept as printed: čl. 9 numbers its paragraphs '1)' to '10)'; words run together ('процесаи', 'иостављен', "
            "'програмао бразовања', 'директоракојим').",
            "Not ingested: the forms ОО1 to ОО11 (PDF pages 260–307); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-sadrzaju-i-postupku-izdavanja-javne-isprave-u-obrazovanju-odraslih": {
        "title": "Pravilnik o sadržaju i postupku izdavanja javne isprave u obrazovanju odraslih", "latin": True,
        "compounds": ("BOSANSKO-PODRINJSKI",), "divided": ("razred-ne",),
        "issue": "3/21", "item": 272, "amendment": "4/24", "pages": (121, 129), "joined": ("GORAŽDE”.", "–PODRINJSKI KANTON", "PODRINJSKI KANTON", "I HERCEGOVINE”", "BOSNE I HERCEGOVINE”", "“BOSANSKO–PODRINJSKI KANTON GORAŽDE” i"), "start": r"O SADRŽAJU I POSTUPKU$", "last": 19, "notes": [
            "Not an official consolidated text: none was found. The act as the Ministarstvo za obrazovanje, mlade, nauku, "
            "kulturu i sport published it in 3/21 (item 272, Broj: 10-34-3027/20 of 9. 11. 2020; in force on adoption, čl. "
            "19) with the rulebook on its amendments 4/24 (item 527, Broj: 10-34-1357/24 of 3. 4. 2024, in force on adoption) "
            "applied edit by edit "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pravilnik-o-sadrzaju-i-postupku-izdavanja-javne-isprave-u-obrazovanju-odraslih.json): "
            "čl. 9 st. (6), čl. 10 st. (6), čl. 12, 13, 14 and 17, new čl. 16a (printed '16.а'). Every text an edit inserts "
            "was checked against the gazette. It ends the rulebook 1/16 (čl. 18).",
            "Script: the base is in Latin, 4/24 in Cyrillic, so its words stand in Cyrillic inside the Latin text.",
            "The transitional rule of 4/24, old forms until the end of 2024, is in its čl. 7 and so in čl. 17 st. (2).",
            "Kept as printed: čl. 11 st. (4) gives the size of the certificate as '210 x 297 cm' (the other articles: mm).",
            "Not ingested: the forms IO-1 to IO-9 (PDF pages 130–138 of 3/21); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-osnovnom-obrazovanju-odraslih": {
        "title": "Pravilnik o osnovnom obrazovanju odraslih", "latin": True, "headings": ("Popravni ispiti",), "joined": ("Obavljanje svih poslova oko održavanja",),
        "issue": "5/26", "item": 542, "pages": (223, 235), "compounds": ("pedagoško-stručnog",), "start": r"O OSNOVNOM OBRAZOVANJU$", "last": 41,
        "amendment": "8/26", "notes": [
            "Not an official consolidated text: none was found. The act as the Ministarstvo za obrazovanje, mlade, nauku, "
            "kulturu i sport published it in 5/26 (item 542, Broj: 10-34-1906/26 of 8. 5. 2026; in force on adoption, čl. 41) "
            "with the rulebook on its amendment 8/26 (item 779, Broj: 10-34-1906-2/26 of 10. 6. 2026) applied "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pravilnik-o-osnovnom-obrazovanju-odraslih.json): čl. 7 st. "
            "(5). The inserted text was checked against the gazette. In Latin (Croatian).",
            "Kept as printed: čl. 24 st. (1) begins without its first word ('(1) ispitu se vodi zapisnik').",
            "Not ingested: the curriculum for the primary education of adults; the decision introducing it (5/26, item 541) "
            "gives only the address of the Pedagoški zavod's site.",
        ]},
    "pravilnik-o-uvjetima-i-postupku-sticanja-v-petog-stupnja-obrazovanja": {
        "title": "Pravilnik o uvjetima i postupku sticanja V (petog) stupnja obrazovanja", "latin": True,
        "issue": "11/19", "item": 478, "pages": (221, 244), "joined": ("(petog) stupnja", "(1) ovog članka u roku"), "start": r"O UVJETIMA I POSTUPKU$", "last": 42, "absent": (11,),
        "divided": ("kompetencija-ma", "čuva-ju"), "compounds": ("stručno-teorijski",),
        "fixes": (("Bosanski/Hr vatski", "Bosanski/Hrvatski"),),
        "amendment": "3/21", "notes": [
            "Not an official consolidated text: none was found. The act as the Ministarstvo za obrazovanje, mlade, nauku, "
            "kulturu i sport published it in 11/19 (item 478, Broj: 10-38-2159-1/19 of 25. 6. 2019; in force on adoption, čl. "
            "42) with the rulebook on its amendment 3/21 (item 274, Broj: 10-34-578/21 of 5. 3. 2021) applied "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pravilnik-o-uvjetima-i-postupku-sticanja-v-petog-stupnja-obrazovanja.json): "
            "čl. 40 st. (2) deleted. In Latin (Croatian).",
            "The gazette prints no čl. 11: čl. 12 follows čl. 10.",
            "Kept as printed: čl. 10 st. (4) a) 'roj mjesta' and čl. 34 st. (1) 'polaganju završnog ispita' lack their first "
            "letters or word.",
            "The forms that čl. 40 st. (1) calls a part of the act are not printed in 11/19.",
        ]},
    "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Правилник о акредитацији високошколских установа и студијских програма",
        "issue": "12/26", "item": 1208, "pages": (205, 225), "joined": ("Закон), Препорукама", "(2) овог члана, Министарство", "(10) студијских"), "fixes": (("стру чњак", "стручњак"),), "start": r"О АКРЕДИТАЦИЈИ$", "last": 40, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1208, Broj: "
            "10-34-3890/26 of 22. 10. 2026; in force on adoption, čl. 40). In Cyrillic. It ends the rulebook 5/25 (čl. 39).",
            "Kept as printed: čl. 31 st. (4) cites 'става (2) овог Правилника' (of the article).",
        ]},
    "pravilnik-o-nacinu-vodjenja-maticnih-knjiga-i-evidencija-o-izdatim-diplomama-i-dodacima-diploma": {
        "title": "Правилник о начину вођења матичних књига и евиденција о издатим дипломама и додацима диплома",
        "issue": "12/26", "item": 1209, "pages": (225, 230), "parts": ("ДОКУМЕНТАЦИЈА",), "start": r"О НАЧИНУ ВОЂЕЊА МАТИЧНИХ$", "last": 20, "repeated": ("(1) Матична књига води се",), "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1209, Broj: "
            "10-34-3891/26 of 22. 10. 2026; in force on adoption, čl. 20). In Cyrillic. It ends the rulebook 9/22 (čl. 20).",
            "Kept as printed: čl. 7 numbers its first two paragraphs '(1)'; the division before čl. 4 has no numeral "
            "('ДОКУМЕНТАЦИЈА', between I and III).",
            "Not ingested: the forms ВО1 to ВО5 (PDF pages 231–251); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-sadrzaju-javnih-isprava-koje-izdaju-visokoskolske-ustanove": {
        "title": "Правилник о садржају јавних исправа које издају високошколске установе са подручја Босанско-подрињског "
                 "кантона Горажде",
        "issue": "12/26", "item": 1210, "pages": (252, 255), "start": r"О САДРЖАЈУ ЈАВНИХ ИСПРАВА$", "last": 17, "outline": ("čl. 7",),
        "fixes": (("ЕЦ ТС", "ЕЦТС"),), "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1210, Broj: "
            "10-34-3892/26 of 22. 10. 2026; in force on adoption, čl. 17). In Cyrillic. It ends the rulebook 9/22 (čl. 17).",
            "Čl. 7: the fields of the diploma supplement are printed on in two columns; each numbered field is given a line "
            "here.",
            "Not ingested: the forms (PDF pages 256–269); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-visokoskolskih-ustanova": {
        "title": "Правилник о садржају и начину вођења регистра високошколских установа на подручју Босанско-подрињског "
                 "кантона Горажде", "parts": ("ПРЕЛАЗНЕ И ЗАВРШНЕ ОДРЕДБЕ",),
        "issue": "12/26", "item": 1211, "pages": (270, 273), "start": r"О САДРЖАЈУ И НАЧИНУ ВОЂЕЊА$", "last": 13, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1211, Broj: "
            "10-34-3893/26 of 22. 10. 2026; in force on adoption, čl. 13). In Cyrillic. It ends the rulebook 11/24 (čl. 13).",
            "Not ingested: the forms of the register (PDF pages 274–280); the forms are pictures without a text layer.",
        ]},
    "pravilnik-o-sastavu-i-radu-komisije-maticara": {
        "title": "Правилник о саставу и раду комисије матичара",
        "issue": "12/26", "item": 1212, "pages": (281, 283), "start": r"о саставу и раду", "last": 11, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1212, Broj: "
            "10-34-3894/26 of 22. 10. 2026; in force on adoption, čl. 11). In Cyrillic.",
        ]},
    "pravilnik-o-kriterijima-i-postupku-licenciranja-visokoskolske-ustanove": {
        "title": "Правилник о критеријима и поступку лиценцирања високошколске установе",
        "issue": "12/26", "item": 1213, "pages": (283, 284), "start": r"о критеријима и поступку", "last": 7, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1213, Broj: "
            "10-34-3895/26 of 22. 10. 2026; in force on adoption, čl. 7). In Cyrillic.",
        ]},
    "pravilnik-o-postupku-licenciranja-studijskih-programa": {
        "title": "Правилник о поступку лиценцирања студијских програма првог, другог и трећег циклуса студија високошколских "
                 "установа на подручју Босанско-подрињског кантона Горажде",
        "issue": "12/26", "item": 1214, "pages": (284, 300), "joined": ("(име и презиме",), "compounds": ("умјетничко-наставно",), "start": r"о поступку лиценцирања", "last": 26, "notes": [
            "As the Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport published it in 12/26 (item 1214, Broj: "
            "10-34-3896/26 of 22. 10. 2026; in force on adoption, čl. 26). In Cyrillic.",
            "Kept as printed: čl. 22 st. (2) cites 'чланом 1. став (2)' where čl. 21 is meant; čl. 10 st. (9) cites st. (13) of an "
            "article with 12 paragraphs; misprints in čl. 17 and 23.",
            "Not ingested: Prilog broj 1, the form of the statement in čl. 17 (PDF page 294); the forms are pictures without "
            "a text layer.",
        ]},
}
