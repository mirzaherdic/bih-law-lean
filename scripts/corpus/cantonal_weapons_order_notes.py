"""Notes of the acts that cantonal_weapons_order.py ingests (MH-1625); the recipe adds the notes on the text."""

EDIT_NOTE = ("Each edit is in scripts/corpus/amendments/ and was checked against the amending act: every inserted text was "
             "found word for word in it, except where the edit's note says otherwise.")
USK_SOURCE = ("Source: the canton's gazette archive (www.sluzbeniglasnikusk.com, whole issues with a text layer). "
              "Amendment check (2026-12-24): the text of the archive's readable issues to 28/26 was searched for the "
              "law's title. Not searched: the files without a text layer (mostly ids 311 to 374).")
ZDK_SOURCE = ("Source: the canton's gazette on zdk.ba (whole issues, Bosnian edition, text layer). Amendment check "
              "(2026-12-24): the text of the issues to 29/26 was searched for the law's title.")
TK_SOURCE = ("Source: the cantonal Ministry of Interior (muptk.ba) posts each act as a PDF of the gazette pages that print "
             "it. Službene novine Tuzlanskog kantona prints each issue in one of the three official languages in turn: "
             "inserted text keeps the language and script of the issue that printed it, so one article may mix them.")
ZDK_BASE = ("Not an official consolidated text as a whole: the base is the consolidated text (prečišćeni tekst) that the "
            "Assembly's Legislative Commission established, ")

NOTES = {
    "uw": [
        "No consolidated text: the law as published in 15/21 (item 463; in force the day after publication, čl. 93) with "
        "the Zakon o izmjenama i dopuni 16/22 (item 742; in force the day after publication) applied. " + EDIT_NOTE,
        USK_SOURCE + " Later issues cite the law as '15/21, 16/22'; no later amendment was found. It ended the law 11/07, "
        "11/08 (čl. 92).",
        "As printed: 16/22 deletes items without renumbering the others, so čl. 2 a) has no 18), čl. 6 c) no 10), čl. 76 "
        "st. (1) no c), čl. 78 st. (1) no e), and čl. 78 st. (2) still names e). The definition of 'ručno borbeno "
        "oružje' stands without a number after čl. 2 a) 22). 16/22 changes the fines of čl. 74 to 76 but not those of "
        "čl. 77 and 78.",
        "The issue draws 'č', 'ž' and 'đ' as other letters in some fonts; they are corrected as in usk_education.py.",
    ],
    "uo": [
        "As published in 15/10 (item 399); in force on the eighth day after publication (čl. 20). It ended the law 8/02 "
        "(čl. 19).",
        USK_SOURCE + " No amendment was found; amendments planned in the work programmes of 2013, 2020 and 2022 to 2025 "
        "were not found published. Issue id 523 cites the law as '12/10': 12/10 does not hold it.",
        "As printed: the items of čl. 8 st. (5) are lettered a), b), a), b); čl. 12 has an unnumbered opening line before "
        "st. (1); čl. 13's heading reads 'ogovorno lice'.",
    ],
    "zw": [
        ZDK_BASE + "published in 9/13 (item 266) and covering 19/09, 4/11 and 6/13; the amending laws 1/14 (item 4; "
        "applies from 7. 1. 2014) and 13/18 (item 345) are applied. " + EDIT_NOTE,
        ZDK_SOURCE + " No amendment after 13/18 was found; the Government planned a new "
        "law in its programmes of 2021 to 2024, not found published.",
        "Decisions on 13/18: its čl. 2 quotes the added words with a closing full stop, which is left out where the item's "
        "own comma follows; its čl. 11 and 12 delete 'i municije' without saying how often, read as every occurrence in "
        "the items named. Čl. 42 st. (3) still refers to čl. 11a st. (4), which 13/18 replaced.",
        "As printed: čl. 12 st. (6) ends with a line of its own; čl. 6a lists the categories under unlettered lines.",
    ],
    "zo": [
        ZDK_BASE + "published in 12/16 (item 534) and covering 8/00, 15/03, 11/07, 8/08 and 4/16; the amending laws 6/17 "
        "(item 156) and 10/21 (item 252; in force the day after publication) are applied. " + EDIT_NOTE,
        ZDK_SOURCE + " No amendment after 10/21 was found.",
        "The law numbers no paragraphs and cites them by position. As printed: čl. 6 reads '18. i 22., 27. i 28.' after "
        "6/17 čl. 3, which adds the words after '22.' and leaves the 'i' before it; 'i si.)' in čl. 3 item 20.",
    ],
    "tw": [
        "No consolidated text: the law as published in 3/25 (item 169, Croatian edition; in force on the thirtieth day "
        "after publication, čl. 91) with the Zakon o izmjenama i dopunama 10/26 (item 693, Serbian edition, Cyrillic; in "
        "force on the eighth day after publication) applied. " + EDIT_NOTE,
        TK_SOURCE + " Amendment check: MH-741 read the contents of 9/26 to 14/26 (the latest issue posted on "
        "2026-12-21), and the Ministry's page lists 3/25 and 10/26 only. Not checked: issues after 14/26.",
        "10/26 has two provisions of its own that are not part of this text: čl. 13 (the new čl. 13 st. (2) does not apply "
        "to persons who met the health condition before 10/26 came into force) and čl. 14 (the three years of čl. 47 "
        "st. (3) run from the day 10/26 came into force for earlier cases).",
        "It ended the law 17/15, 5/16, 17/17, 8/20, 19/21 and 19/22 (čl. 90).",
        "As printed: čl. 4 st. (2) had an unnumbered second sentence, which went with the paragraph 10/26 replaced; "
        "čl. 74 to 78 end some items with ',' or '.'.",
    ],
    "to": [
        "No consolidated text: the law as published in 9/01 (item 282) with the Ispravka 11/01 (čl. 7 st. 3) and the "
        "amending laws 11/07 (item 352), 14/11 (item 491) and 5/21 (item 298, Croatian edition) applied. " + EDIT_NOTE,
        TK_SOURCE + " 11/01 is read from an archived copy of the Assembly's file. 9/01, 11/01 and 11/07 are set in a YU "
        "font and were decoded; 5/21 was read by glyph id. Amendment check: the Ministry's page lists these issues and "
        "MH-741 read the contents of 9/26 to 14/26; no other amendment was found; the Assembly's registers of 2001 to 2025 list the same acts. Not checked: "
        "issues after 14/26.",
        "Decisions: 14/11 čl. 3 prints a second paragraph after the closing quotation mark of the new čl. 7, read as its "
        "st. 2. 5/21 čl. 1 adds '/grad', '/gradski' and '/gradonačelnik' 'u odgovarajućim padežima': the case forms are "
        "ours (marked 'inflected'). 5/21 čl. 2 deletes 'za prekršaje' in čl. 3 st. 2: both occurrences.",
        "The law numbers no paragraphs and cites them by position. As printed: items 28, 30 and 33 of čl. 3 end with a "
        "full stop though items follow; čl. 12 still names the 'sud za prekršaje'.",
    ],
}
