"""Notes of the acts that cantonal_gatherings.py ingests (MH-1977); the recipe adds the notes on the text."""

USK_SOURCE = ("Source: the canton's gazette archive (www.sluzbeniglasnikusk.com, id 642, whole issue with a text layer). "
              "Amendment check (2026-12-25): the text of the issues 5/24 to 29/26 (ids 643 to 739; "
              "669 to 672 are older scans without a text layer) was searched for "
              "'okupljanj' and 'javnim priredbama'; no act amends the law.")
ZDK_SOURCE = ("Source: the canton's gazette on zdk.ba (fileId 7717, whole issue, Bosnian edition, text layer). Amendment check "
              "(2026-12-25): the registers of 2023 to 2025 and the text of the issues of 2023 to 29/26 were searched for "
              "'mirnom okupljanju', 'javnom okupljanju' and 'javnim priredbama'; no act amends the law.")

NOTES = {
    "ug": [
        "As published in 4/24 (item 123; in force on the eighth day after publication, čl. 35). With the Zakon o javnim "
        "priredbama of the same issue it replaced the Zakon o javnom okupljanju 8/10: this law ended its čl. 1 to 17 and 27 "
        "to 32 (čl. 34), the other its čl. 18 to 26.",
        USK_SOURCE,
        "As printed: čl. 31 st. (1) c) cites čl. 19 st. (1) for the organiser's duties, which stand in čl. 20; čl. 32 st. (1) "
        "cites 'član 20. stav (1)', but čl. 20 has no numbered paragraph; čl. 34 has no title.",
    ],
    "up": [
        "As published in 4/24 (item 122; in force on the eighth day after publication, čl. 27). It ended čl. 18 to 26 of the "
        "Zakon o javnom okupljanju 8/10 (čl. 26); the Zakon o slobodi mirnog okupljanja of the same issue ended the rest.",
        USK_SOURCE,
        "As printed: čl. 12 st. (2) cites 'stava (2) tačke b)' of its own article, where the interruption stands in st. (1) b); "
        "čl. 21 st. (1) d) cites čl. 11 st. (2) for the duties that stand in čl. 11 st. (1); čl. 21 st. (1) a) ends without a "
        "semicolon. 'Naročito opravdani razlozi' (čl. 2 e) is defined and not used.",
    ],
    "zg": [
        "As published in 18/23 (item 628; in force on the eighth day after publication, čl. 34). It ended the Zakon o javnom "
        "okupljanju 10/16 (čl. 33).",
        ZDK_SOURCE,
        "As printed: the second paragraph of čl. 12 is numbered '(1)', like the first; 'Zeničko- dobojskog' (čl. 5) and "
        "'kontakt- telefon' (čl. 11) have a space after the hyphen; čl. 33 has 'Zeničko dobojskog'.",
    ],
    "zp": [
        "As published in 18/23 (item 629; in force on the eighth day after publication, čl. 22). The Zakon o javnom okupljanju "
        "10/16, which also covered public events, was ended by čl. 33 of the Zakon o mirnom okupljanju of the same issue; "
        "this law only sends pending procedures to it (čl. 21).",
        ZDK_SOURCE,
        "Correction: the number of čl. 14 st. (2) is printed '/2)' and written '(2)'. As printed: 'postuku' (čl. 3); "
        "'Zeničko- dobojskog' (čl. 22); 'naročito opravdani razlozi' (čl. 2 c) is defined and not used.",
    ],
    "tg": [
        "No consolidated text: the law as published in 1/12 (item 1, Croatian edition; in force on the eighth day after "
        "publication, čl. 45) with the Zakon o izmjenama i dopunama 11/15 (7. 10. 2015, item 593, Bosnian edition; in force the "
        "day after publication, čl. 8) applied. Each edit is in scripts/corpus/amendments/ and was checked against the amending "
        "act: every inserted text was found word for word in it. It ended the law 4/04 (čl. 44).",
        "Source: the cantonal Ministry of Interior (muptk.ba) posts each act as a PDF of the gazette pages that print it. "
        "Inserted text keeps the language of the issue that printed it, so one article may mix 'članak' and 'član'. Amendment "
        "check (2026-12-25): the Assembly's registers of 2011 to 2025 and the text of 1/26 to 14/26 were "
        "searched for 'okupljanj'; no other act amends the law.",
        "Decisions: 11/15 čl. 2 adds a st. (2) to čl. 13 and does not number the sentence before it, which stays unnumbered. "
        "11/15 čl. 4 st. (1) replaces 'bolnica' by 'zdravstvenih ustanova' in čl. 14 b). 11/15 čl. 5 puts 'Gradsko odnosno' "
        "before 'Općinsko' in čl. 15; čl. 43 is not changed and names only the 'općinsko vijeće'. 11/15 čl. 7 inserts its "
        "citation after 'čl. 11. stav (1),' (printed 'stavak (1)' in 1/12).",
        "Correction: the number of čl. 3 st. (2) is printed '2)' and written '(2)', as čl. 4 st. (2) cites it. As printed: "
        "after 11/15 items g) of čl. 14, i) of čl. 26 and k) of čl. 38 st. (1) follow items that end with a full stop; čl. 16 "
        "st. (2) cites 'članka 17. stavak (1)', but čl. 17 numbers no paragraph; 'okuljanja' (čl. 41 b).",
    ],
}
