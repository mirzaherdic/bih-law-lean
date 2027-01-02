"""Notes of the acts ingested by rs_child_protection.py (MH-3039)."""

LISTS = ("Amendment check: the contents lists of Službeni glasnik Republike Srpske from {} to 124/26 (gazette_toc.py, MH-3039) show no {} act on it; "
         "not conclusive: {}. An act of another title that changes it would not show.")
LAW = ("Text: gazette pages the RS Institute for Social Protection posts on https://zszrs.org/dokumenti/дјечија-заштита/ (source_urls), read from "
       "their text layer. ")
FORMS = ("The forms (Прилог) are entries after the articles, one paragraph per printed line; a blank is written '___' whatever its printed length, and the "
         "labels set side by side on one line are separate paragraphs.")

NOTES = {
    "zakon-o-djecjoj-zastiti": [
        "Not an official consolidated text: none exists on an official site that could be reached. The text is the Закон о дјечјој заштити of 114/17 "
        "(22 December 2017, in force 1 January 2018, čl. 62; it repealed the law of 15/96) with 122/18 (29 December 2018, in force 1 January 2019), "
        "107/19 (19 December 2019, in force 1 January 2020), 119/21 (29 December 2021, in force 1 January 2022), 112/23 (22 December 2023, in force "
        "1 January 2024) and 45/25 (30 May 2025, in force on the eighth day) applied by hand-written edits.",
        "Constitutional Court of RS, decision U-6/24 of 29 January 2025, 9/25 (7 February 2025): čl. 6 st. 2 of the amending law 112/23 is not in "
        "accordance with the Constitution. That paragraph was čl. 29 st. 2 of this law (refund for the self-employed at the minimum contribution base); it "
        "is removed, and 45/25 čl. 3 then added new st. 2 to 4 'after st. 1'.",
        LAW + "112/23 draws its Cyrillic letters as outlines: its words are the National Assembly's adopted text (House of Peoples, vijecenarodars.net), read "
        "against renderings of the gazette pages and corrected to them (scripts/corpus/transcribed/rs-zakon-o-djecjoj-zastiti-112-23.txt). The gazette "
        "pages of 107/19 and 119/21 were compared word by word with the adopted texts: they differ only in punctuation and small technical edits; the gazette is followed.",
        "Applied to the letter, with what that leaves. 107/19 čl. 3 and 119/21 čl. 3 leave 'од ст. 2. и 3. овог члана става 2' in čl. 15 st. 4. "
        "107/19 čl. 4 renumbered čl. 24 st. 5 to st. 6, but st. 7 still says 'из става 5'. 107/19 čl. 2 took the number (1) from čl. 10, which čl. 29, 36в, 37 and "
        "38 still cite as 'став 1'. čl. 59 still names 'члан 31. став 3' and 'члан 33. став 3' for the rulebooks, now čl. 31 st. 5 and čl. 33 st. 7. "
        "119/21 čl. 32 deleted čl. 59 st. 2 and left the number of st. 1. 119/21 čl. 29 and 30 deleted čl. 53 and 56 without renumbering. "
        "čl. 36в tač. 6 'да други родитељ …' does not fit the opening words 'под условом да:', as published.",
        "Kept as published: 'назапослених' (čl. 36а st. 2). A letter in an article number is written in Latin here: čl. 31а is 'čl. 31a', 33в 'čl. 33v', 36г 'čl. 36g'. "
        "'овог закона' in the transitional čl. 58 to 58г does not say which law it means. Section 8а is printed before čl. 36а; čl. 37, which the "
        "law of 114/17 printed under section 8, stands under it by its place.",
        "Corrected: page headers inside a sentence and word gaps of the text layer ('задо- … вољавању', 'по родице'), 'родитељуњеговатељу' (a compound cut at a line end). "
        "A full stop missing before the closing quotation mark of an inserted text is added.",
        "The law leaves the amounts to a Government decision each year (čl. 21): for 2026 115/25, amended by 36/26 and 56/26; not in corpus/. "
        "The National Assembly's decision that a general interest exists for retroactive effect of 45/25 is in the same issue 45/25; not in corpus/.",
        LISTS.format("1/18", "other amending", "55/18, 110/18, 113/20, 3/21, 116/22, 74/24, 104/24"),
    ],
    "zakon-o-podrsci-nezaposlenom-roditelju-cetvoro-i-vise-djece-u-republici-srpskoj": [
        "Not an official consolidated text. The text is the law of 132/22 (30 December 2022, in force 1 January 2023, čl. 18) with 1/26 (12 January 2026, in force on the "
        "eighth day) applied by hand-written edits.",
        "Text of 132/22: the whole gazette issue, posted by the RS Statistics Institute (rzs.rs.ba), compared word by word with the National Assembly's adopted text "
        "(House of Peoples): one word and punctuation differ, the gazette is followed.",
        "**Text of 1/26: the adopted text only** (House of Peoples, acts of the 17th regular session, 24 December 2025, Cyrillic DOCX; the Latin copy has the same words). "
        "The gazette page was not found; that the law is in 1/26 of 12 January 2026 is from the contents list on online.slglasnik.org. A correction the gazette made to the text would not show.",
        "Applied to the letter, with what that leaves. 1/26 čl. 1 adds 'у Републици Српској или Брчко Дистрикту БиХ' after 'основном школовању' in čl. 6 st. 1 tač. 3 "
        "and does not delete the 'у Републици Српској' that follows. 1/26 čl. 2 adds new items 7 and 8 after item 6 of čl. 7 st. 1 and does not mention the old item 7, so the "
        "paragraph has two items numbered 7: the new one (after item 6) and the old one (last). 'овог закона' in čl. 7 st. 5 is as adopted.",
        "The monthly amount is set by a Government decision (čl. 8 st. 1): 7/23, amended by 64/26; not in corpus/.",
        LISTS.format("2023", "other amending", "74/24, 104/24"),
    ],
    "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-do-tri-godine-zivota-za-pojacanom-njegom": [
        "Rulebook of the Minister of Health and Social Protection (no. 11/05-020-3/18, 5 July 2018) under Закон о дјечјој заштити čl. 31 st. 3 (now st. 5; "
        "corpus/rs/zakon-o-djecjoj-zastiti), 70/18 of 31 July 2018, in force on the eighth day (čl. 8).",
        LAW + FORMS, "Kept as published: čl. 5 st. 1 cites 'члана 3. став 2' for the request and its documents, which čl. 4 regulates.", LISTS.format("2018", "amending", "55/18, 110/18, 113/20, 3/21, 116/22, 74/24, 104/24"),
    ],
    "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-sa-smetnjama-u-razvoju-za-pojacanom-njegom": [
        "Rulebook of the Minister of Health and Social Protection (no. 11/05-020-2/18, 5 July 2018) under Закон о дјечјој заштити čl. 33 st. 3 (now st. 7; "
        "corpus/rs/zakon-o-djecjoj-zastiti), 70/18 of 31 July 2018, in force on the eighth day (čl. 8).",
        LAW + FORMS, "Kept as published: čl. 5 st. 1 cites 'члана 3. став 2' for the request and its documents, which čl. 4 regulates, and čl. 7 cites čl. 5 for the opinion, "
        "which čl. 6 regulates.", LISTS.format("2018", "amending", "55/18, 110/18, 113/20, 3/21, 116/22, 74/24, 104/24"),
    ],
    "pravilnik-o-vodjenju-evidencija-u-djecjoj-zastiti": [
        "Rulebook of the Minister of Health and Social Protection (no. 11/05-020-22/18, 18 July 2018) under Закон о дјечјој заштити čl. 50 st. 6 "
        "(corpus/rs/zakon-o-djecjoj-zastiti), 74/18 of 9 August 2018, in force on the eighth day (čl. 12).",
        "Text: **transcribed by eye from a scan** without a text layer and reread once against the page images; the RS Institute for Social Protection posts it (source_urls; scripts/corpus/transcribed/"
        "rs-pravilnik-o-vodjenju-evidencija-u-djecjoj-zastiti-74-18.txt); no second copy was found to compare it with.",
        "Прилог 1 to 3 are entries after the articles, one paragraph per printed line; in Прилог 3 a table is its title and its header row, the cells joined by ' | '. "
        "Its rows are empty in the print.",
        "Kept as published: 'имејла-дреса'. The rulebook still gives the social work centres (Центар) the first-instance tasks, which 107/19 moved to the units of the Fund.",
        LISTS.format("2018", "amending", "55/18, 110/18, 113/20, 3/21, 116/22, 74/24, 104/24"),
    ],
    "pravilnik-o-postupku-utvrdjivanja-potrebe-za-posebnom-njegom-djeteta-koju-pruza-roditelj-njegovatelj": [
        "Rulebook of the Minister of Health and Social Protection (no. 11/05-020-4/20, 19 February 2020) under Закон о дјечјој заштити čl. 36г st. 2 "
        "(corpus/rs/zakon-o-djecjoj-zastiti), 14/20 of 24 February 2020 (the date of the contents list), in force on the eighth day (čl. 11).",
        LAW + FORMS, "Corrected: 'родитељањеговатеља' (a compound cut at a line end).", LISTS.format("2020", "amending", "113/20, 3/21, 116/22, 74/24, 104/24"),
    ],
    "zakon-o-privremenom-izdrzavanju-djece-republike-srpske": [
        "Text: gazette pages 11 and 12 of 29/26 (7 April 2026), posted by the RS Institute for Social Protection (source_urls), read from their text layer. The "
        "copy of the same pages on the site of the Public Fund for Child Protection (jfdz.org, page 53) has the same words.",
        "In force on the 90th day after publication (čl. 23): 6 July 2026, the day the Fund also gives as the first day for claims (jfdz.org, page 52).",
        "Kept as published: čl. 9 st. 6 names the minister of health and social protection, čl. 20 'Министарство' without having defined it; the Fund is "
        "'Јавна установа Јавни фонд за дјечију заштиту' (čl. 2 st. 2).",
        "Amendment check: the contents lists of Službeni glasnik Republike Srpske of 2026 to 126/26 (gazette_toc.py, MH-3255) show no amending act on it. An act of "
        "another title that changes it would not show.",
    ],
}
