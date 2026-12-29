"""Notes of the acts that usk_officials_property.py ingests (MH-2922); the recipe adds the notes on the text."""

LAW = "canton-unsko-sanski/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu"

VERSIONS = (
    "Versions of the law and the days they applied, reckoned from each act's own final article and the masthead's date: 7/21 "
    "(25. 2. 2021, čl. 28: eighth day) from 5. 3. 2021; 1/22 (18. 1. 2022, čl. 12: the day after publication) from 19. 1. 2022; "
    "10/23 (5. 6. 2023, čl. 2: eighth day) from 13. 6. 2023; 20/24 (26. 7. 2024, čl. 16: eighth day) from 3. 8. 2024. "
    "The consolidated text 17/22 (2. 6. 2022) changes nothing of its own. In corpus/: 7/21 in the folder '…-7-21', 1/22 in the "
    "wording of 17/22 in '…-17-22', the text in force without a suffix. 10/23 changed čl. 5 st. (3) alone, which 20/24 left as it "
    "is: from 13. 6. 2023 to 2. 8. 2024 the law was the text '…-17-22' with čl. 5 st. (3) of the text in force.")
CHECK = (
    "Amendment check (2026-12-29): the text of every issue of the gazette from 21/24 to 29/26 (ids 659 to 668 and 673 to 739, an unbroken run; "
    "ids 669 to 672 are older scans) names no later amendment and no new law, and acts of 2026 cite '17/22, 10/23 i 20/24'. Issues up to "
    "28/26 were also searched in MH-2856. The Assembly's programme of work for 2025 (2/25, id 681) planned a new law on this subject: "
    "check again.")
COURT = (
    "Constitutional Court of the Federation of BiH, judgment U-23/24 of 21. 10. 2025, on the request of one third of the Assembly's members: the "
    "amending law 20/24 is in accordance with the Constitution of the Federation (published in 31/25, id 710, item 1856 in Bosnian and "
    "1857 in Croatian). The operative part: 'Utvrđuje se da je Zakon o izmjenama i dopunama Zakona o prijavljivanju i postupku provjere "
    "podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu („Službeni glasnik Unsko-sanskog kantona“, broj: 20/24) u skladu "
    "sa Ustavom Federacije Bosne i Hercegovine.' The Court answered the objections that the shortened procedure was not allowed and that "
    "officials are treated unequally; it did not review the law against a law on personal data. No provision changed.")
FORM = (
    "The form of the declaration, 'sastavni dio i prilog ovog Zakona' (čl. 17 st. (1) before 20/24), is not printed after the law in "
    "7/21 or in 17/22.")
ESTABLISHED = (
    "The consolidated text was established on 16. 5. 2022 by the Assembly's Komisija za Ustavna, zakonodavno - pravna i pitanja "
    "evropskih integracija (17/22, item 759, title '-prečišćeni tekst-'), from 7/21 and 1/22.")
DIFFERENCES = (
    "Compared word for word with 7/21 and 1/22; 17/22 departs from them, besides spacing and commas, in: čl. 11a st. (3) 'dodatni rok' (1/22: 'rok'); "
    "čl. 5 st. (3) 'VII stepena … ili diploma prvog' (1/22: 'VII stepen … ili diploma visokog obrazovanja prvog'); čl. 6 st. (4) 'dosje' (7/21: "
    "'dosije'); čl. 20 st. (4) 'sa izuzetkom' (7/21: 's izuzetkom'); čl. 28 and 29, which are its own. The final articles of 7/21 "
    "(čl. 28) and 1/22 (čl. 12) are not in it.")
STALE = (
    "References the renumbering of čl. 4 left behind: 1/22 deleted item c) (holders of judicial office) and moved the later items, but "
    "the items on 'obavljanje javne funkcije' and 'nosioci javnih funkcija' still say 'tačke a) do d)', so that they now "
    "end with the 'ostali nosioci' (d), who in 7/21 were item e). 'Poslovni udjel' is defined for 'stava (1) tačke f)', "
    "which is now the institution; čl. 4 has no paragraph (1).")

NOTES = {
    "li": [
        "**Not an official consolidated text**: the official consolidated text 17/22 (item 759) with the Zakon o izmjeni 10/23 (item 430; Broj "
        "01/1-2-45-73/23, 11. 5. 2023) and the Zakon o izmjenama i dopunama 20/24 (item 885; Broj 01/1-2-45-346/24, 2. 7. 2024) applied. "
        "20/24 čl. 15 orders a new consolidated text within 30 days; none was found.",
        VERSIONS, COURT, CHECK, ESTABLISHED, DIFFERENCES,
        "How 20/24 was read: čl. 12 and its new čl. 21 print no title, so the title '(Zastarjevanje)' is dropped with the old text (the "
        "article no longer sets time limits). čl. 13 inserts st. (2) and (3) in čl. 22a and makes the former (2), (3), (4) into (5), (6), (7): "
        "there is **no st. (4)**; the gap is the amending law's. čl. 14 inserts a čl. 28, so čl. 28 and 29 of the consolidated text are čl. 29 and 30. In čl. "
        "4 d) the added words are set before the item's semicolon, without the full stop 20/24 prints in the quotation. 20/24's own čl. 15 and 16 are not in the text.",
        "čl. 10: 20/24 adds a 'stav (2)' to an article with one unnumbered paragraph; that paragraph stays without a number and is st. (1).",
        STALE + " 20/24 added 'ostala imenovana lica' as item g), which 'tačke a) do d)' does not cover either, though čl. 1 st. (1) counts them "
        "among the 'nosioci javnih funkcija'.",
        "To compare in a candidate search: čl. 1 st. (3) (relatives only of the same household) against čl. 11a st. (4) (relatives 'bez obzira "
        "da li sa njima žive u zajedničkom domaćinstvu') and čl. 8 st. (3); čl. 28 st. (3) (no declaration by the day of entry into force: the fine of čl. 22a st. (1) "
        "a), for delay) against čl. 22a st. (1) b) to e) (higher fines for no declaration); čl. 22a st. (5) (repeated delay).",
        "As printed: 'u daljem tekstu )Kanton)' (čl. 4 a); 'Institucije u kojoj' (čl. 6 st. (6)); 'obaveznici' (čl. 19 st. (4)); 'infomacije' (čl. 24).",
    ],
    "li17": [
        "**No longer the text in force**: Official consolidated text (prečišćeni tekst) of 7/21 and 1/22, changed by 10/23 and 20/24. Kept for the time "
        "it applied. The number in the title was added by the project.",
        VERSIONS, ESTABLISHED, DIFFERENCES, FORM, STALE,
        "As printed: 'u daljem tekstu )Kanton)' (čl. 4 a); '10.000KM' (čl. 22a st. (1) b); 'obaveznici' (čl. 19 st. (4)); 'infomacije' (čl. 24).",
    ],
    "li7": [
        "**No longer the text in force**: the law as published in 7/21 (item 239; Broj 01-02-1-283/20, adopted 17. 12. 2020), before 1/22 "
        "changed it. Kept for the time it applied. The number in the title was added by the project.",
        VERSIONS,
        "What only this version has: the duty also of judges, prosecutors, 'javni uposlenici' and all civil servants and employees (čl. 1 st. (1), "
        "čl. 4 c) and e)), no definition of 'bliski srodnik', an Office still to be founded by a law (čl. 5), and no penal provisions.",
        FORM,
        "As printed: 'obaveznici' (čl. 19 st. (4)); 'infomacije' (čl. 24); 'poslovni udjel' is defined for 'stava (1) tačke f)' (čl. 4 i), though the "
        "property is item h) and čl. 4 has no paragraph (1). The PDF draws č, ž, đ in some fonts as other letters; the recipe corrects them.",
    ],
    "di": [
        "No consolidated text: the Government's decree 20/22 (22. 6. 2022, item 918; Broj 03-017-4604/2022, 2. 6. 2022; in force the day after "
        "publication, 23. 6. 2022) with the amending decree 15/24 (3. 6. 2024, item 588; Broj 03-02-51-682/2024, 16. 5. 2024; in force the day "
        "after publication, 4. 6. 2024) applied. The text before 15/24 is in the folder '…-20-22'.",
        f"Made under čl. 23 of the law ({LAW}). It cites the law's articles as they stood in 7/21 and 1/22 and was not changed after 20/24: "
        "čl. 8 st. (1) still calls the form a part of the law, which 20/24 čl. 9 ended.",
        CHECK.replace("names no later amendment and no new law, and acts of 2026 cite '17/22, 10/23 i 20/24'", "names no later amendment of the decree"),
        "How 15/24 was read: its new čl. 3 and 26 print no title, so '(Registar)' and '(Prekršajni nalog)' are dropped with the old text; čl. 32 is "
        "deleted and čl. 33 becomes čl. 32. čl. 14: 'bravama, ili sefovima' as the instruction gives it. Its own čl. 11 (transitional: "
        "'Postupci započeti do dana stupanja na snagu ove Uredbe završit će se u skladu sa odredbama ove Uredbe.') is not in the text.",
        "Left by 15/24: čl. 11 still speaks of a number in the Register, and čl. 12 st. (2) of the 'registarska rubrika', though the Register is now electronic. "
        "The abbreviation 'Ured' is explained in čl. 3 only since 15/24.",
        "The same issue 20/22 has the Government's decree founding the Office (item 917), not ingested.",
        "As printed: 'reizbora nosioca javne funkcija' (čl. 9 st. (2)). Correction: the number of čl. 16 st. (4) is printed '( 4)' and "
        "written '(4)'.",
    ],
    "di20": [
        "**No longer the text in force**: the decree as published in 20/22 (22. 6. 2022, item 918; Broj 03-017-4604/2022, 2. 6. 2022), which applied "
        "from 23. 6. 2022 to 3. 6. 2024, before the amending decree 15/24. Kept for that time. The number in the title was added by the project.",
        "Correction: the number of čl. 16 st. (4) is printed '( 4)' and written '(4)'.",
    ],
}

CONSOLIDATION = {
    "li17": {
        "status": "official",
        "by": "Assembly of Unsko-sanski kanton (its Komisija za Ustavna, zakonodavno-pravna i pitanja evropskih integracija)",
        "by_bs": "Komisija za Ustavna, zakonodavno-pravna i pitanja evropskih integracija Skupštine Unsko-sanskog kantona",
        "label": "-prečišćeni tekst-",
        "evidence": "The consolidated text was established on 16. 5. 2022 by the Assembly's Komisija za Ustavna, zakonodavno - pravna i pitanja "
                    "evropskih integracija",
    },
}
