"""Notes of the meta.json files of zp_police_pay.py (MH-1818), kept apart from the recipe for their length."""

CHECK = ("the text of the issues 2018 to 15/26 of Narodne novine Županije Posavske in the Government's share (the letters the fonts draw "
         "wrong mapped back) was searched for the act; ")
NOTES = {
    "decree": [
        "**Not an official consolidated text.** The decree as published in Narodne novine Županije Posavske 11/14 (31. 12. 2014; "
        "Government's 148th session, 15. 12. 2014, Broj 01-02-736/14; in force the day after publication, applied from 1. 1. 2015) with "
        "the amending decrees 7/15 (Broj 01-02-423/15), 16/19 (31. 12. 2019, Broj 01-02-671/19; applied from 1. 1. 2020), 4/22 "
        "(1. 4. 2022, Broj 01-02-169/22; in force on adoption, 24. 3. 2022, applied from 1. 3. 2022) and 8/23 (30. 6. 2023, Broj "
        "01-02-363/23; in force on adoption, 29. 6. 2023), and the correction 8/15 (24. 11. 2015, p. 685, Broj 01-02-511/15), applied by "
        "the edit list in scripts/corpus/amendments/. Every inserted text is found in the amending decree's text.",
        "Amendment check (2026-12-25): " + CHECK + "found: 16/19, 4/22 and 8/23, applied here, and no other. For 2015 to 2017 the check "
        "rests on the citations in later acts: 16/19 cites the decree as '11/14, 7/15 i 8/15', the collective agreement 7/25 as '11/14, "
        "7/15, 8/15, 16/19, 4/22 i 8/23'. Not checked: issues after 15/26.",
        "**Beside the police law of 2025.** The decree was made under the police officials law 8/07, which 17/25 (in force 28. 12. 2025) "
        "repealed. 17/25 čl. 139 st. (1) ended the bylaws contrary to it and st. (2) gives twelve months, to 28. 12. 2026, to align the "
        "others, the Law applying until then. The decree is still applied: 9/26 decides the leave allowance under its čl. 9 st. (2). "
        "Provisions read as ended by čl. 139 st. (1): `corpus/notes/canton-posavski.md`. They stay in the text here.",
        "The gazette prints no čl. 6: čl. 5 is followed by the heading '1. Naknada za prijevoz na posao i sa posla' and čl. 7. Read from the "
        "text layer of the issue's PDF only; the numbering is kept.",
        "16/19 prints the paragraphs of čl. 7 as '1)' to '5)'. 8/23 prints the new čl. 8 st. (3) without its number; the number is supplied. "
        "7/15 deleted čl. 16 st. (2); st. (1) keeps its number. The correction 8/15 replaced the '15' and '20' years of čl. 18 st. (1) by 20 and 30.",
        "`section` repeats the last printed subheading, so čl. 8 stands under '1. Naknada za prijevoz …' and čl. 19 and 20 under '9. Jubilarna "
        "nagrada', as in the gazette, which prints none for them. The table of čl. 3 has one row per line, cells separated by ' | '.",
        "Words and references as printed: 'odsudstva', 'vriheme', 'izvod', 'malinga oboljenja', 'infakrt', 'paralizira', 'na jedna dijelove' "
        "(čl. 11 st. (5)); čl. 12 st. (3) 'stavka 1.'; čl. 14 e) cites 'točke (2)' of an article whose items are letters; čl. 11 st. (3) b) "
        "cites 'članka 14. (2)', though čl. 14 has no numbered paragraphs.",
    ],
    "agreement": [
        "The agreement as published in Narodne novine Županije Posavske 7/25 (9. 6. 2025; signed 30. 5. 2025 by the Government and the "
        "Sindikat djelatnika MUP-a ŽP, Broj 01-02-370-1/25; in force on signing, applied from 1. 6. 2025, čl. 78). Čl. 74: 36 months, and "
        "at most 90 days after that.",
        "**It replaced the agreement 10/19** that MH-1818 names. Before it: 13/17, 10/19 and 4/22, the last extended for twelve months "
        "from 1. 6. 2024 by an agreement in 8/24. They no longer apply and are not ingested.",
        "Amendment check (2026-12-25): " + CHECK + "no amendment, correction or cancellation of 7/25 is published there; later issues cite it "
        "as '7/25'. Not checked: issues after 15/26.",
        "The preamble cites the Zakon o radu (26/16, 89/18, 44/22, 39/24) čl. 137 (1) and 138 (3). The agreement covers police officers only; čl. 5 sends "
        "civil servants and employees to their own agreement.",
        "Read as printed: čl. 16 st. (3) lets the break be used 'u prva dva sata i posljednja dva sata' of the working time, where such rules "
        "usually forbid it (possibly a dropped 'ne'); čl. 31 st. (3) 'boda za obračun plaće'; čl. 46 st. (1) one sentence run together; "
        "the bands of čl. 23 st. (1) share their end years. The list there is printed with '−' dashes.",
    ],
}
