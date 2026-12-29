"""Notes for meta.json of the acts of zp_k10_legal_aid.py (MH-2889)."""

ZP_CHECK = ("Amendment check (MH-2828, 2026-12-29): the text of the issues of Narodne novine Županije Posavske in the Government's share "
            "was searched; no act amends, corrects or repeals it.")
K10_CHECK = ("Amendment check (MH-2828, 2026-12-29): the text of the issues of Narodne novine Hercegbosanske županije to 2025 was searched; "
             "no act amends, corrects or repeals it. The issues of 2026 are for subscribers and were not read.")
ZP_FONT = ("Source of the words: the text layer of the issue (made by Word, no scan); its fonts draw č, ž, đ on wrong code points "
           "('ĉ', 'ţ', 'Ċ'), mapped back here. Words the page prints without a space between them are kept.")
K10_LAYER = ("Source of the words: the text layer of the issue (made by InDesign, no scan). The slips below are therefore printed by the gazette, whose "
             "copy seems to have been a recognised scan; words divided at line ends are joined.")

NOTES = {
    "zp-law": [
        "As published in 6/20 (9. 6. 2020, pp. 234-241; adopted by the Assembly on 27. 5. 2020, Broj: 01-02-27/20); in force on the eighth day after "
        "publication (čl. 46: 17. 6. 2020). Čl. 45 ended the Zakon o pružanju pravne pomoći 3/10, 1/12, 2/13, which is not ingested.",
        ZP_CHECK, ZP_FONT,
        "Kept as printed: čl. 17 st. (1) opens '(1) zahtjevu za pružanje', without the 'O' the sentence needs (the file holds no such letter); čl. 28 "
        "st. (2) 'osim ako korisnik nije imenovao drugog zastupnika' (the sense asks for 'je imenovao'); čl. 3 'osoba slabog imovinskog stanja' where "
        "čl. 11 and 13 say 'lošeg'; čl. 12 'ispravama izdanim od Zavoda kojima je utvrđen status'; no full stop after čl. 24 st. (1).",
        "Čl. 17 st. (1) cites the FBiH Zakon o upravnom postupku as '2/98 i 48/99'.",
    ],
    "zp-rules": [
        "As published in 1/22 (28. 1. 2022, pp. 59-68; made by the minister of justice and administration under čl. 44 of the law 6/20, Odžak, 25. 1. "
        "2022, Broj: 03-02-22/22); in force on the day after publication (čl. 40: 29. 1. 2022). The preamble calls the law 'Zakon o pružanju "
        "pravne pomoći', the name of the law 6/20 ended.",
        ZP_CHECK, ZP_FONT,
        "Entries after the articles: the four forms ('Obrazac 1' to 'Obrazac 4'), one paragraph per printed line or instruction; '___' stands for a "
        "blank drawn with underscores, blanks drawn as rules are not in the text.",
        "Kept as printed: čl. 25 st. (2) opens '(2) izdanim predmetima', without the 'O' the sentence needs; words run together: 'jeravnatelj' (čl. 2), "
        "'obiteljskogkućanstvapodnositelja' (čl. 4), 'Zavodusukladno' (čl. 6), 'formatakoji' (čl. 10), 'evidentiranjepodataka' (čl. 11), "
        "'olovkomoznaka', 'svakaosoba' (čl. 12), 'knjižnicusukladno' (čl. 38), 'ćeŽupanijski' (čl. 39); 'besplatne prave pomoći' (Obrazac 2).",
    ],
    "k10-law": [
        "As published in 9/16 (15. 12. 2016, item 298, pp. 637-647; adopted by the Assembly on 28. 10. 2016, Broj: 01-02-53.2/16); in force on the "
        "eighth day after publication (čl. 58: 23. 12. 2016). It repeals no earlier law.",
        K10_CHECK, K10_LAYER,
        "Numbers as printed: two chapters are 'VII' (čl. 27-33 and čl. 34-36, the second without a full stop) and none is VIII; both paragraphs of čl. 28 are "
        "'(1)'; the first of čl. 22 is '(l)', with a letter. Čl. 2 st. (4) is set at the column's edge and read as a paragraph.",
        "Kept as printed: 'ostvaraje' (čl. 2), 'općtem' (čl. 3), 'infomiranje' (čl. 5), 'daje u mogućnosti', 'odvjetmčkih' (čl. 14), 'POSTUPAK OSTVARIVANJA BESPLATNE "
        "PRAVNE POMOĆ' (chapter V), 'pnižanje' (title of čl. 17), 'pravnim tijekovima' for 'lijekovima' (čl. 20), 'Bosne 1 Hercegovine' (čl. 26), 'dragim' (čl. 33), "
        "'podužima' (čl. 38), 'osimu slučaju' (čl. 41), 'svm' (čl. 47), 'u roku od 90. dana' (čl. 57).",
        "Čl. 16 st. (5) ('U drugim opravdanim slučajevima.') is a paragraph of its own, with no verb: it reads as a further case of st. (1).",
    ],
    "k10-rules": [
        "As published in 4/17 (22. 3. 2017, item 143, pp. 217-275; made by the minister of justice and administration under čl. 8 and 17 of the law 9/16, Livno, "
        "20. 2. 2017, Broj: 04-01-02-37/17); in force on the eighth day after publication (čl. 39: 30. 3. 2017).",
        K10_CHECK, K10_LAYER,
        "Entries after the articles: the forms of the request and of the statements ('Obrazac 1', '2', '3', '3a', '4', pp. 222-228), one paragraph per printed line or "
        "instruction; '___' stands for a blank. **Not ingested**: forms 5 to 18 (pp. 229-275), the title pages, column heads and explanations of the registers "
        "and the file covers, printed as tables turned on their side.",
        "Numbers as printed: čl. 26 has st. (1), (3), (4), (5) and no (2); čl. 12 numbers no paragraph; the heading of čl. 10 is 'Član 10.'.",
        "Kept as printed: 'uređuje se obrasci' (čl. 1), 'zab i ljeska' (čl. 19), '1 la', 'Obrzac', 'la', 'lb' for 1a, 1b (čl. 26), the sign of the enforcement register '„1”', probably "
        "for 'I' (čl. 26, 35), 'vanpamičnom' (čl. 37), 'ispave' (Obrazac 2), 'Županijsko zavoda' (Obrazac 3). The text mixes Bosnian and Croatian forms.",
    ],
}
