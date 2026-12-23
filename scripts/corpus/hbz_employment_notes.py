"""The meta.json notes of scripts/corpus/hbz_employment.py (MH-828, MH-885, MH-898, MH-974), read on the issues' pages."""

CHECK = (
    "Amendment check (MH-828, 2026-12-22): the text layers of every free issue from {first} to 10/25 were searched for an "
    "act amending, correcting or repealing the law, and for the numbers later acts cite it by ({cited}). The issues of 2026 "
    "need a subscription and were not read. Decisions of the Constitutional Court of the Federation were not searched.")

NOTES = {
    "zakon-o-placama-i-naknadama-policijskih-sluzbenika-kantona-10": [
        "Original text: Narodne novine Hercegbosanske županije 8/22 of 14. 7. 2022 (item 304, pp. 758-764; Assembly session "
        "of 20. 6. 2022, 'Broj: 01-02-20.2/22'); in force '8 dana od dana objave' (čl. 35: 22. 7. 2022). Amended by the Zakon "
        "o izmjenama i dopunama 1/24 of 23. 1. 2024 (item 2, pp. 7-10; session of 22. 12. 2023, 'Broj: 01-02-56.2/23'; in "
        "force on the eighth day after publication, its čl. 18: 31. 1. 2024). No official consolidated text: 1/24 is applied "
        "here (scripts/corpus/amend.py).",
        "How 1/24 was read: its čl. 6 replaces čl. 10 'stavci (1) i (2)' and prints the second as '(5)': it is numbered (2) "
        "here, the paragraph it replaces, since čl. 10 keeps a st. (5) of its own. Its čl. 7 replaces the whole čl. 14 and "
        "numbers its two paragraphs '(l)' and '(6)': kept as printed. Its čl. 13 st. (2) adds a 'stavak (5)' after st. (4) of "
        "čl. 20, which already had a st. (5) that 1/24 neither renumbers nor deletes: both stand, the inserted one first. Its "
        "čl. 12 puts 'policijski službenik' for 'uposlenik' in čl. 19 'u odgovarajućem padežu' (five places). Its čl. 5 "
        "deletes 'prijedlog' from the heading row of the table of čl. 9.",
        "Printed as in the gazette (not corrected): the first paragraph of čl. 10, 11, 12, 18, 19, 20, 22, 25 and 30 "
        "numbered '(l)' (also čl. 14 and 23 as 1/24 prints them) and čl. 10 '(4 )', not read as numbers (coverage '¶'); "
        "'Ministarstvo]', 'Pravilnik]', '(Osnovna plaća]', '0snovna', 'Osnovna plaću' (1/24), 'bit kaznit će se', 'statičkom', "
        "'BIH'. Čl. 9's table is one line per row, its cells joined by spaces.",
        "References that do not fit: čl. 6 st. (6) (1/24) takes the base 'iz članka 6.' where the base is set in čl. 8; čl. 20 "
        "st. (5) (8/22) cites an 'Uredba' the law does not define; čl. 34 st. (1) a) ends the pay provisions of the Zakon o "
        "policijskim službenicima 4/07, 8/08, 7/18, which 11/23 has since repealed as a whole.",
        CHECK.format(first="9/22", cited="'8/22' until 1/24, then '8/22 i 1/24', the last in 8/25"),
    ],
    "zakon-o-placama-i-naknadama-korisnika-proracuna-hercegbosanske-zupanije": [
        "Original text: Narodne novine Hercegbosanske županije 8/22 of 14. 7. 2022 (item 305, pp. 764-776; Assembly session "
        "of 20. 6. 2022, 'Broj: 01-02-21.3/22'); in force on the eighth day after publication (čl. 65: 22. 7. 2022), applying "
        "from 1. 8. 2022 (čl. 65). Corrected by the Ispravak in 9/22 of 8. 9. 2022 (item 376, p. 875; unsigned, no day of "
        "application): in čl. 23 st. (1) grade VI 'broj „2,60” zamjenjuje se brojem „1,85”'. Amended by the Zakon o izmjenama i dopunama 1/24 of 23. 1. 2024 (item 1, pp. 5-7; session of "
        "22. 12. 2023, 'Broj: 01-02-60.2/23'; in force on the eighth day after publication, its čl. 12: 31. 1. 2024). No "
        "official consolidated text: 1/24 is applied here (scripts/corpus/amend.py).",
        "How 1/24 was read: its čl. 2 says 'mijenja se stavak 5.' of čl. 5 and then 'dosadašnji stavak 5. postaje stavak 6.': "
        "read as an insertion, the former st. 5 (payments are final) kept as st. 6. Its čl. 6 and 7 delete the definitions of "
        "the immediate family in čl. 28 st. 2 and čl. 36 st. 2 (now čl. 2 st. 1 m)) and renumber the later paragraphs. Its "
        "čl. 10 and 11 add an 'alineja 6.' to čl. 59 st. 1 and an 'alineja 4.' to čl. 60 st. 1. The paragraphs it wrote keep "
        "its numbers as printed: '(1).', '(2).', '(5).' and, in čl. 36, '(1.)'.",
        "Tables: the pay grades of čl. 10, 21, 22, 23, 46 and 47 are one line per row, 'grade | post | coefficient'; several "
        "posts of one row follow each other as printed, without a separator of their own.",
        "Printed as in the gazette (not corrected): 'stavka i.' for 1. (čl. 8), '(1) izabrani' (čl. 9), '[ zvršnih' (čl. 10), "
        "'1.' for the grade I., '{tijela državne službe)', 'Jedinice', 'držani' (čl. 21), '25% posto' and no st. (4) (čl. 27), "
        "'statičkom' (čl. 29), 'stražom' (čl. 38), 'ad hoc-' (čl. 39), 'joslove', '(nastave,' (čl. 46), a second 'III.' inside "
        "row III (čl. 47), 'platni razred I sve' (čl. 49), '1)' for (1) (čl. 50), 'HercegSbosanske' (čl. 62), 'Zakona o državni "
        "službenicima', 'zastupniku dužnost' and 't)' for f), printed in the line of item e) (čl. 64), 'osmog dana (8)' (čl. "
        "65), 'tijeiima' (čl. 1), 'rade u dane' (1/24, čl. 59 and 60).",
        "References that do not fit: čl. 33 st. (4) cites the per diem 'iz članka 36.' where the per diem is set in čl. 33 "
        "itself; čl. 60 st. (1) cites 'članak 25' for the salary of the post; čl. 45 st. (2) and čl. 49 st. (1) take the "
        "setting of school staff salaries from čl. 19, which is written for the officials of čl. 10.",
        CHECK.replace("MH-828", "MH-885").format(first="9/22", cited="'8/22' and '8/22 i 9/22' until 1/24, then "
                     "'8/22, Isp 9/22 i 1/24', the last in 10/25; some print '8/22 i 1/24' and leave the correction out")
        + " Pages printed as scans inside those issues (statutes, financial plans) have no text layer and were not read.",
    ],
    "zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji": [
        "Original text: Narodne novine Hercegbosanske županije 1/14 of 13. 1. 2014 (item 4, pp. 4-32; Assembly session of 30. "
        "12. 2013, 'Broj: 01-02-82.2/13'); in force on the eighth day after publication (čl. 119: 21. 1. 2014). Amended by "
        "5/16 of 14. 6. 2016 (item 141; in force 22. 6. 2016), 1/22 of 7. 1. 2022 (item 5; in force 15. 1. 2022) and 10/22 of "
        "13. 9. 2022 (item 378; in force 21. 9. 2022). The Ministry of Internal Affairs' list cites the last as '20/22': there "
        "is no 20/22 (2022 has 13 issues). No official consolidated text: the three laws are applied here "
        "(scripts/corpus/amend.py).",
        "Application ended for čl. 53, čl. 54 and čl. 58 st. 2 and 3: the Zakon o plaćama i naknadama korisnika Proračuna "
        "Hercegbosanske županije (8/22, item 305), čl. 64 st. (1) a): 'Početkom primjene ovog Zakona prestaje primjena … "
        "odredbe članka 53., članka 54., članka 58. stavak 2. i 3.', applying from 1. 8. 2022 (its čl. 65). That law is "
        "canton-10/zakon-o-placama-i-naknadama-korisnika-proracuna-hercegbosanske-zupanije (MH-885); it ends the application "
        "and does not delete the text, so the provisions stay here and their norms carry the condition.",
        "How the amending laws were read: 5/16 čl. 1 moves the right to strike from čl. 25 st. 1 i) to a new j) and makes j) "
        "k). 5/16 čl. 6 gives the unlabelled first item of čl. 58 st. 1 the label a) and reletters the rest. 5/16 čl. 8 set the "
        "deadline of čl. 117 st. 1 to '31. prosinca 2016. godine'; 1/22 čl. 4 cites those words as '01. prosinca 2016. godine' "
        "and puts back 'u roku od šest mjeseci od dana stupanja na snagu ovog Zakona', which does not say whether 'ovog "
        "Zakona' is 1/14 or 1/22.",
        "The law numbers its paragraphs '1.' and cites them 'stavak 1.'. Printed as in the gazette (not corrected): čl. 10 "
        "numbers its paragraphs 1, 3, 4; čl. 40 prints '1.' twice, so its paragraphs are numbered 1, 1, 2, 3 while čl. 40 and "
        "42 cite them as if numbered 1 to 4; čl. 25 st. 1 labels its last item '1)' for l); čl. 27 prints its st. 2 as '(2)' "
        "inside item d) of st. 1; čl. 56 has an unnumbered paragraph after st. 1; čl. 29 st. 3, 65 st. 3 and 90 st. 2 open "
        "without their first word 'O' ('3. svim promjenama'); a stray 'v' after čl. 62 and before the title of čl. 109; 's iz "
        "zetkom' (čl. 44), 'godne', 'po remenih', 'gaje' (čl. 14), 'daje' (čl. 89), 'prouzrokovan)e' (čl. 69), "
        "'novinamaHercegbosanske' (čl. 109), 'ove-točke' (čl. 27), 'stavak l.' (čl. 53).",
        CHECK.format(first="2/14", cited="'1/14', '1/14 i 5/16', '1/14, 5/16 i 1/22', then '1/14, 5/16, 1/22 i 10/22', the last "
                     "in 8/25; some acts of 2024 and 2025 print '8/22' for '1/22'"),
    ],
    "zakon-o-radu": [
        "Original text: Narodne novine Hercegbosanske županije 10/22 of 13. 9. 2022 (item 380, pp. 881-913; Assembly session of "
        "29. 7. 2022, 'Broj: 01-02-33.2/22'); in force on the eighth day after publication (čl. 179: 21. 9. 2022). As published: no "
        "amending act was found. It ends the Zakon o radu 13/98, 7/05 (čl. 178); proceedings begun before it are finished under "
        "the earlier law (čl. 169), which is not in corpus/.",
        "Its čl. 171 ends čl. 122-136 when a special law on the representativeness of trade unions and employers' associations is "
        "adopted, and čl. 150-155 when a special law on the peaceful settlement of labour disputes is. It does not say whether a "
        "federal law counts: the FBiH laws 103/21 and 49/21, older than this law, are not in corpus/. The provisions are kept and their norms "
        "carry the condition.",
        "Lists are printed 'a.' and '1.'; čl. 159 numbers neither of its paragraphs and cites the first as 'stavka 1.'. Čl. 167-179 "
        "have no titles.",
        "Printed as in the gazette (not corrected): 'gaje' and 'daje' for 'ga je', 'da je' (čl. 55, 106), 'i si.' for 'i sl.' (čl. 81, "
        "108), 'rada.,' at the end of čl. 55 st. (3), 'utvrdit' (čl. 57), 'Vlade' for 'Vlada' (čl. 20 st. (5), 78 st. (1)), 'radni radnog "
        "učinka', 'pravilnikom radu' (čl. 75), '15godina' (čl. 94), 'pojavljuje županije' (čl. 138), 'Zakona o radu Federaciji BiH' (čl. 43), "
        "'to do' for 'i to do' (čl. 168 item 24); items 36 and 65 of čl. 168 st. (1) each hold a second offence with no number of its own.",
        "References and texts that do not fit: čl. 46 (weekly rest) st. (3) and (4) repeat čl. 42 st. (3) and (4) on the night work of "
        "minors, and čl. 168 st. (1) item 29 cites čl. 46 st. 3 for the denial of rest; čl. 71 st. (3) cites čl. 22 st. 4 where the change into a contract of "
        "indefinite duration is in st. 6, and čl. 23 cites st. 4 for the interruptions of st. 6; čl. 152 st. (2) and (3) cite 'stavka 2.' for st. 1; čl. 168 "
        "st. (1) item 49 cites čl. 74 st. 3 for the severance of st. 4, items 67, 69 and 70 cite čl. 173, 174 and 175 for čl. 172, 173 "
        "and 174; čl. 27 st. (4) speaks of 'Glave' where the law has parts I to XXIII; čl. 158 calls 'Ekonomsko-socijalno' the "
        "council čl. 78 calls 'Gospodarsko-socijalno vijeće'.",
        "Amendment check (MH-898, 2026-12-22): the text layers of every free issue file from 10/22 to 10/25 (copies of the archive "
        "downloaded earlier the same day) were searched for the law's title with a word of amending, correcting or repealing, and "
        "the contents pages of every issue, all in the text layer, also of those whose other pages are mostly scans (12/22, 2/23, "
        "2/24, 1/25, 9/25), were searched for laws and corrections: none concerns this law, and acts cite it as '10/22' to 9/25. The issues of 2026 need a "
        "subscription and were not read; the list of regulations of the Ministry of Labour, with entries to August 2026, names the "
        "law as '10/22' alone (2026-12-22). Decisions "
        "of the Constitutional Court of the Federation were not searched.",
    ],
    "uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-hercegbosanskoj-zupaniji": [
        "Original text: Narodne novine Hercegbosanske županije 4/23 of 19. 4. 2023 (item 119, pp. 304-308; Government session of 29. 3. 2023, "
        "'Broj: 01-02-103-1/23'); in force on the day after publication (čl. 22: 20. 4. 2023). As published: no amending act was found. Adopted "
        "under čl. 20 st. (5) of the cantonal Zakon o radu 10/22 (`canton-10/zakon-o-radu`), whose 90 days ended on 20. 12. 2022. The Ministry "
        "of Labour's copy of the act (the same five pages and the application form) has the same letters and digits in every article.",
        "The application form (čl. 7 st. (1): 'obrazac koji je sastavni dio ove Uredbe') is not printed with the Decree in 4/23 but, as a page image, "
        "in 5/23 of 30. 5. 2023 (item 216, p. 463, 'PRIJAVNI OBRAZAC sastavni dio UREDBE', under the Ministry of Labour, Health, Social Welfare and "
        "Displaced Persons). It is not ingested: it asks for names, sex, date and place of birth, address, telephone, e-mail, the post and the employer, "
        "education and the unique personal number (JMBG), and a signed statement 'pod punom moralnom, materijalnom i kaznenom odgovornosti' that the "
        "answers are true.",
        "Printed as in the gazette (not corrected): 'čiji jev osnivač' (čl. 1 st. (1)), 'i si.' for 'i sl.' (čl. 1 st. (2), 15 st. (2)), '(2 Rok' with no "
        "closing bracket (čl. 6: the paragraph is cited on the article), 'za upošljavanje' (čl. 4 st. (3)), 'prijem' for 'prijema' (čl. 5 d)), "
        "'ne vođenju' (čl. 6 st. (1) k)), 'o dana' for 'od dana' and 'iz stavka (1) ove uredbe' for 'ovog članka' (čl. 13 st. (2)), 'poslove-putem' "
        "(čl. 18, a dash set without spaces at a line end); čl. 21 numbers its only paragraph '(1)'.",
        "Amendment check (MH-974, 2026-12-23): all 52 files (issues and notices) after 4/23, the notices of 4/23 included, to 10/25 in the archive "
        "were downloaded and their text layers searched for the Decree's title, for decrees of the Government and for corrections: only the form "
        "in 5/23 concerns it. The contents pages of every issue are in the text layer, also where most other pages are scans; the scanned pages "
        "were not read. The issues of 2026 need a subscription and were not read; the list of regulations of the Ministry of Labour, with "
        "entries to August 2026, names the Decree as '4/23' alone (2026-12-23). The judgments of the Constitutional Court of the Federation printed in those issues concern other acts; "
        "its other decisions were not searched.",
    ],
}
