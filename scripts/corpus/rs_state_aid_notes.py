"""Sources, corrections of the extraction and notes of the RS state aid decrees (rs_state_aid.py, MH-2207)."""
from urllib.parse import quote

SITE = "https://web.archive.org/web/{}id_/http://{}szdp.gov.ba/data/dokumenti/pdf/{}"
MINISTRY = ("https://web.archive.org/web/{}id_/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mf/PAO/PublishingImages/Pages/default/{}")
AMENDMENTS = (
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2012–2026 (gazette_toc.py --gazette rs --match 'DRZAVN\\w* (POMO|POTPOR)' --match "
    "'DE MINIMIS' --match 'MALE VRIJEDNOSTI' --match 'EKONOMSKOG INTERESA', 2026-12-26) show no act that amends {}; issues that list no act and whose PDF "
    "was not conclusive: 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104.")
CYRILLIC = ("Source: the pages of Službeni glasnik Republike Srpske 111/20 (Cyrillic edition, text layer) as the State Aid Council (Savjet za državnu pomoć BiH) posted them "
            "on szdp.gov.ba, read in the Wayback Machine. The Ministry of Finance's copy (the second URL) has the same words, all of them. (MH-2207)")
LETTERS = ("Latin letters typed inside Cyrillic words are read as Cyrillic, and 'ех' before 'ante' or 'post' as Latin; words divided by a column break are joined "
           "(scripts/corpus/rs_state_aid.py).")
BASIS = ("Decree of the Government of Republika Srpska under čl. 43 st. 2 of the Zakon o Vladi RS, in connection with čl. 4 st. 3 and čl. 24 of the state Zakon o sistemu državne "
         "pomoći u BiH (10/12, 39/20); 29. 10. 2020 (Broj {}); in force on the eighth day after publication, 19. 11. 2020 ({}).")
TABLE = ("Назив даваоца помоћи\nПравни основ за додјелу помоћи\nНамјена/циљ (оправдани трошкови) за коју је помоћ одобрена\nКатегорија/облик "
         "(државна помоћ регионална, хоризонтална, вертикална, de minimis помоћ)\nИзнос државне помоћи / de minimis помоћи\nДатум додјеле помоћи")
TABLE_2 = TABLE.replace("одобрена", "одобрена2")
COLUMNS = ("Назив корисника\nИдентификациони број корисника\nСектор (дјелатност) корисника\nПравни основ за доношење акта за додјелу de minimis помоћи¹\n"
           "Назив акта по којем се додјељује de minimis помоћ\nБрој и датум акта којим се додјељује de minimis помоћ\nЦиљ/ намјена помоћи\n"
           "Износ додијељене de minimis помоћи\nИнструмент додјеле помоћи\nТрајање помоћи\nНапомена даваоца")
HEAD = "| Примарни (означити само један циљ) | Секундарни (означити највише два циља)"
GOALS = ["Регионални развој", "Истраживачки рад, развој и иновације", "Помоћ привредним субјектима у тешкоћама",
         "Реструктурирање привредних субјеката у тешкоћама", "Санација привредних субјеката у тешкоћама", "Заштита животне средине", "Запошљавање",
         "Обука/усавршавање", "Помоћ малим и средњим привредним субјектима", "Ризични капитал", "Култура",
         "Помоћ у вези са извозом (осигурање против ризика при извозу)"]
ACTS = [
    {"slug": "uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj",
     "title": "Уредба о намјени, критеријумима и условима за додјелу државне помоћи у Републици Српској",
     "issue": "111/20", "date": "2020-11-11", "raw": "sluzbeni-glasnik-rs-111-20-uredba-2143.pdf",
     "number": "2143", "next": "2144", "articles": 140, "headings": True, "annex_title": {},
     "title_lines": ["УРЕДБУ", "О НАМЈЕНИ, КРИТЕРИЈУМИМА И УСЛОВИМА ЗА", "ДОДЈЕЛУ ДРЖАВНЕ ПОМОЋИ У РЕПУБЛИЦИ СРПСКОЈ"],
     "urls": [SITE.format("20220709092303", "", "Uredba%20o%20namjeni%20i%20kriterijima%20u%20RS.pdf"),
              MINISTRY.format("20251107103647", quote("Уредба о намјени, критеријумима и условима за додјелу државне помоћи СГ РС 111-20.pdf"))],
     "fixes": [("енергетске ефикасности Државна помоћ за улагања", "енергетске ефикасности\nДржавна помоћ за улагања"),
               ("учествује у ризицима улагања тако што\nулаже", "учествује у ризицима улагања тако што улаже"),
               ("на берзи (тзв.\n“пословни", "на берзи (тзв. “пословни"), ("став 1. т. од\n1) до 5)", "став 1. т. од 1) до 5)"),
               ("став 1. т. 3) и\n4) ове уредбе може се додијелити", "став 1. т. 3) и 4) ове уредбе може се додијелити"), ("става 3. т.\n7), 8)", "става 3. т. 7), 8)"),
               # the subscript 2 of CO2 is not in the text layer, or stands on a line of its own (čl. 93, 106)
               ("4) за CO :", "4) за CO2:"), ("за транспорт CO до", "за транспорт CO2 до"), ("да би се\nCO убризгао", "да би се CO2 убризгао"),
               ("складиштења CO\n2\n).", "складиштења CO2).")],
     "notes": [
         BASIS.format("04/1-012-2-3091/20", "čl. 140"), CYRILLIC,
         "Repeals the decree of the same title, Službeni glasnik Republike Srpske 105/13 (čl. 139). That earlier decree begins on page 3 of the copy of 105/13 posted with the decree "
         "on notification; it is not ingested.",
         LETTERS + " The subscript of 'CO2' (čl. 93 st. 2 tač. 4, čl. 106 st. 1 tač. 5) is written on the line. The legend of the formula in čl. 14 st. 2 stands on one line, as printed.",
         "Kept as published: 'става 4. ове уредбе' (čl. 10 st. 5) and 'става 1. тачка 2) ове уредбе' (čl. 65 st. 2) for paragraphs of the same article.",
         AMENDMENTS.format("or repeals it")]},
    {"slug": "uredba-o-dodjeli-drzavne-pomoci-privrednim-subjektima-za-obavljanje-javnih-usluga-od-opsteg-ekonomskog-interesa",
     "title": "Уредба о додјели државне помоћи привредним субјектима за обављање јавних услуга од општег економског интереса",
     "issue": "111/20", "date": "2020-11-11", "raw": "sluzbeni-glasnik-rs-111-20-uredba-2144.pdf",
     "number": "2144", "next": "2145", "articles": 19, "headings": True, "annex_title": {},
     "title_lines": ["УРЕДБУ", "О ДОДЈЕЛИ ДРЖАВНЕ ПОМОЋИ ПРИВРЕДНИМ", "СУБЈЕКТИМА ЗА ОБАВЉАЊЕ ЈАВНИХ УСЛУГА ОД", "ОПШТЕГ ЕКОНОМСКОГ ИНТЕРЕСА"],
     "urls": [SITE.format("20220709092257", "", "Uredba%20o%20dodjeli%20DP.pdf"),
              MINISTRY.format("20251107114501", quote("Уредба о додјели државне помоћи привредним субјектима за обављање јавних услуга од општег економског интереса СГ РС 111-20.pdf"))],
     "fixes": [], "notes": [
         BASIS.format("04/1-012-2-3072/20", "čl. 19"), CYRILLIC,
         "Names no earlier decree that it repeals; the act lists show none on services of general economic interest.", LETTERS, AMENDMENTS.format("or repeals it")]},
    {"slug": "uredba-o-uslovima-i-postupku-za-dodjelu-drzavne-pomoci-male-vrijednosti-de-minimis-pomoc",
     "title": "Уредба о условима и поступку за додјелу државне помоћи мале вриједности - de minimis помоћ",
     "issue": "111/20", "date": "2020-11-11", "raw": "sluzbeni-glasnik-rs-111-20-uredba-2145.pdf",
     "number": "2145", "next": "На основу члана 43. став 3. Закона о Влади", "articles": 17, "headings": True, "annex_title": {},
     "title_lines": ["УРЕДБУ", "О УСЛОВИМА И ПОСТУПКУ ЗА ДОДЈЕЛУ ДРЖАВНЕ", "ПОМОЋИ МАЛЕ ВРИЈЕДНОСТИ - DE MINIMIS ПОМОЋ"],
     "urls": [SITE.format("20220709092300", "", "Uredba%20o%20de%20minimis%20DP.pdf"),
              MINISTRY.format("20251107103503", quote("Уредба о условима и поступку за додјелу државне помоћи мале вриједности СГ РС 111-20.pdf"))],
     "fixes": [
         # forms: one line per printed line or table row
         ("ИЗЈАВА\nо примљеним de minimis помоћима и другим државним помоћима На основу", "ИЗЈАВА о примљеним de minimis помоћима и другим државним помоћима\nНа основу"),
         ("Назив привредног субјекта Адреса сједишта Идентификациони (регистарски) број Изјављујем",
          "Назив привредног субјекта\nАдреса сједишта\nИдентификациони (регистарски) број\nИзјављујем"),
         ("или другу државну помоћ □ примио", "или другу државну помоћ\n□ примио"),
         ("(текућа година - 2)\n" + TABLE_2, "(текућа година - 2)\n" + TABLE_2.replace("\n", " | ").replace("одобрена2", "одобрена²")),
         ("(текућа година - 1)\n" + TABLE, "(текућа година - 1)\n" + TABLE.replace("\n", " | ")),
         ("(текућа година)\n" + TABLE, "(текућа година)\n" + TABLE.replace("\n", " | ")),
         ("Мјесто и датум: М. П. Подносилац Изјаве _______________ ________________________________ (потпис", "Мјесто и датум: ___\nМ. П.\nПодносилац Изјаве ___ (потпис"),
         ("ОБАВЈЕШТЕЊЕ\nо додијељеној de minimis помоћи На основу", "ОБАВЈЕШТЕЊЕ о додијељеној de minimis помоћи\nНа основу"),
         ("Назив Сједиште Идентификациони број Одговорна особа", "Назив\nСједиште\nИдентификациони број\nОдговорна особа"),
         ("Назив Сједиште Идентификациони број\n3.", "Назив\nСједиште\nИдентификациони број\n3."),
         ("програм и сл.) Додјељује ли се помоћ као индивидуална или путем програма (шеме) Намјена/циљ додјеле помоћи Инструмент додјеле Датум додјеле",
          "програм и сл.)\nДодјељује ли се помоћ као индивидуална или путем програма (шеме)\nНамјена/циљ додјеле помоћи\nИнструмент додјеле\nДатум додјеле"),
         ("Укупни износ Метода", "Укупни износ\nМетода"),
         ("Ставити ознаку X за потврду У сектору рибарства и аква-културе У сектору пољопривреде За дјелатност директно усмјерену извозу За условљавање "
          "употребе домаћих производа умјесто увезених За набавку", "Ставити ознаку X за потврду\nУ сектору рибарства и аква-културе\nУ сектору пољопривреде\n"
          "За дјелатност директно усмјерену извозу\nЗа условљавање употребе домаћих производа умјесто увезених\nЗа набавку"),
         ("ОДГОВОРНА ОСОБА\nМ. П. даваоца de minimis помоћи Мјесто и датум: ___________________________________ ________________ (потпис",
          "ОДГОВОРНА ОСОБА даваоца de minimis помоћи\nМ. П.\nМјесто и датум: ___\n___ (потпис"),
         ("ПРИЛОГ 3.\nНазив даваоца:______________________ Идентификациони број: __________________\nЕВИДЕНЦИЈА\nо додијељеним de minimis помоћима\n",
          "ПРИЛОГ 3.\nЕВИДЕНЦИЈА о додијељеним de minimis помоћима\nНазив даваоца: ___\nИдентификациони број: ___\n"),
         (COLUMNS, COLUMNS.replace("\n", " | ").replace("/ ", "/")),
         ("1234567891112", "1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 11 | 12")],
     "notes": [
         BASIS.format("04/1-012-2-3087/20", "čl. 17"), CYRILLIC,
         "Names no earlier decree that it repeals; the act lists show none on de minimis aid.", LETTERS,
         "The three forms are the entries 'Prilog 1' (statement of the undertaking), 'Prilog 2' (notice of aid granted) and 'Prilog 3' (register): one paragraph per printed line or table "
         "row, cells joined by ' | ', '___' for a blank. Prilog 3 numbers its eleven columns 1 to 9, 11 and 12, as printed.",
         "Kept as published: 'из става 2. ове уредбе' for a paragraph of the same article (čl. 9 st. 3); the forms call the decree 'Уредба о условима и поступку за додјелу помоћи мале "
         "вриједности' without 'државне'.",
         AMENDMENTS.format("or repeals it")]},
    {"slug": "uredba-o-nacinu-i-postupku-prijavljivanja-drzavne-pomoci-u-republici-srpskoj",
     "title": "Уредба о начину и поступку пријављивања државне помоћи у Републици Српској",
     "issue": "105/13", "date": "2013-12-06", "raw": "sluzbeni-glasnik-rs-105-13-uredba-1915.pdf",
     "number": "1915", "next": "1916", "articles": 11, "headings": False, "annex_title": {},
     "title_lines": ["УРЕДБУ", "О НАЧИНУ И ПОСТУПКУ ПРИЈАВЉИВАЊА ДРЖАВНЕ", "ПОМОЋИ У РЕПУБЛИЦИ СРПСКОЈ"],
     "urls": [SITE.format("20220701091343", "", "Uredba%20o%20nacinu%20i%20postupku%20prijavljivanja%20DP%20u%20RS%20-%20SRP.pdf"),
              SITE.format("20220124102243", "www.", "Uredba%20o%20nacinu%20i%20postupku%20prijavljivanja%20u%20RS%20-%20Bos.pdf")],
     "fixes": [
         # the form: one line per printed line or table row; a question's follow-up stands under its answers
         ("у Републици Српској, □ Помоћ", "у Републици Српској,\n□ Помоћ"),
         ("средстава, □ Не доноси", "средстава,\n□ Не доноси"), ("/-цима, □ Нема", "/-цима,\n□ Нема"), ("селективности, □", "селективности,\n□"),
         ("Примарни Секундарни (означити (означити највише само један циљ) два циља) Регионални развој □ □ Истраживачки рад, развој и иновације □ □ "
          "Помоћ привредним субјектима у тешкоћама □ □ Реструктурирање привредних субјеката у тешкоћама □ □ Санација привредних субјеката у тешкоћама □ □ "
          "Заштита животне средине □ □ Запошљавање □ □ Обука/усавршавање □ □ Помоћ малим и средњим привредним субјектима □ □ Ризични капитал □ □ "
          "Култура □ □ Помоћ у вези са извозом (осигурање против ризика при извозу) □ □ Друго (молимо да наведете)",
          HEAD + "\n" + "\n".join(f"{goal} | □ | □" for goal in GOALS) + "\nДруго (молимо да наведете)"),
         ("4.2. Секторски/вертикални циљ\nПримарни Секундарни (означити (означити највише само један циљ) два циља)", "4.2. Секторски/вертикални циљ\n" + HEAD),
         ("- Сектор саобраћаја □ □", "- Сектор саобраћаја | □ | □"), ("- Угаљ □ □", "- Угаљ | □ | □"), ("- Челик □ □", "- Челик | □ | □"),
         ("- Не Уколико се односи, да", "- Не\nУколико се односи, да"), ("- Не Уколико се уводи,", "- Не\nУколико се уводи,"),
         ("- Не Уколико се односи, прецизно", "- Не\nУколико се односи, прецизно"),
         ("Тип корисника □ сви пословни субјекти, □ само велика предузећа, □ мала и средња предузећа, □ само средња предузећа, □ само мала предузећа, "
          "□ само микропредузећа, □ друго.", "Тип корисника\n□ сви пословни субјекти,\n□ само велика предузећа,\n□ мала и средња предузећа,\n"
          "□ само средња предузећа,\n□ само мала предузећа,\n□ само микропредузећа,\n□ друго."),
         ("Процјена броја корисника □ мање од 10, □ 11-50, □ 51-100, □ 101-500, □ 501-1.000, □ више",
          "Процјена броја корисника\n□ мање од 10,\n□ 11-50,\n□ 51-100,\n□ 101-500,\n□ 501-1.000,\n□ више"),
         ("програму/ шеми", "програму/шеми"), ("- Не Уколико је могуће", "- Не\nУколико је могуће"), ("- Не Уколико садржи", "- Не\nУколико садржи")],
     "notes": [
         "Decree of the Government of Republika Srpska under čl. 43 st. 2 of the Zakon o Vladi RS, in connection with čl. 4, 13, 14 and 24 of the state Zakon o sistemu državne pomoći u BiH (10/12); "
         "2. 12. 2013 (Broj 04/1-012-2-2516/13); in force on the eighth day after publication, 14. 12. 2013 (čl. 11).",
         "Source: pages 1–3 of Službeni glasnik Republike Srpske 105/13, Cyrillic edition ('Језик српског народа', text layer), as the State Aid Council posted them on szdp.gov.ba, read in the "
         "Wayback Machine. The second URL is the Bosnian edition of the same pages, compared word by word: the wording differs ('uvjete' for 'uslove', 'općine' for 'opštine'), the content does "
         "not. The Council also posted a Croatian edition. (MH-2207)",
         "Names no earlier decree that it repeals.", LETTERS,
         "The form is the entry 'Prilog 1': one paragraph per printed line or table row, cells joined by ' | '. čl. 4 st. 1 says the form is the one of the state decision in Službeni glasnik BiH 64/13.",
         AMENDMENTS.format("or repeals it")]},
    {"slug": "uredba-o-metodologiji-izrade-godisnjeg-izvjestaja-i-popisa-dodijeljene-drzavne-pomoci-u-republici-srpskoj",
     "title": "Uredba o metodologiji izrade Godišnjeg izvještaja i Popisa dodijeljene državne pomoći u Republici Srpskoj",
     "issue": "54/14", "date": "2014-06-26", "raw": "sluzbeni-glasnik-rs-54-14-uredba-798-bos.pdf",
     "number": "798", "next": "Na osnovu člana 21. stav 3. Zakona o osnovnom", "articles": 9, "headings": False, "annex_title": {},
     "title_lines": ["UREDBU", "O METODOLOGIJI IZRADE GODIŠNJEG IZVJEŠTAJA", "I POPISA DODIJELJENE DRŽAVNE POMOĆI U", "REPUBLICI SRPSKOJ"],
     "urls": [SITE.format("20220124111209", "www.", "Uredba%20o%20metodologiji%20izrade%20izvjestaja%20B.pdf")],
     "fixes": [], "notes": [
         "Decree of the Government of Republika Srpska under čl. 43 st. 2 of the Zakon o Vladi RS, in connection with čl. 4, 13, 14 and 24 of the state Zakon o sistemu državne pomoći u BiH (10/12); "
         "28. 5. 2014 (Broj 04/1-012-2-1087/14); in force on the eighth day after publication, 4. 7. 2014 (čl. 9).",
         "Language: this is the BOSNIAN edition of Službeni glasnik Republike Srpske 54/14 ('Jezik bošnjačkog naroda', pages 1–2, text layer), as the State Aid Council posted it on szdp.gov.ba, read in "
         "the Wayback Machine. The Council's site also linked the Cyrillic edition ('Izv.iz Sl.gl.RS 54-2014 …pdf'), and the Ministry of Finance a copy; the archive holds only error pages for both. The "
         "Croatian edition is there too. The other RS decrees on state aid are in Cyrillic in the corpus. (MH-2207)",
         "Repeals the Uredba o načinu vođenja i metodologiji popisa programa državne pomoći u Republici Srpskoj, Službeni glasnik Republike Srpske 45/12 (čl. 8).",
         "The form of čl. 4 st. 2 ('Obrazac za praćenje državne pomoći', in the Prilog) is not on the two pages of the copy and was not found.",
         "Kept as published: 'Ministrastvo' (čl. 7). The ligature 'fi' is written with two letters.",
         AMENDMENTS.format("or repeals it")]},
]
